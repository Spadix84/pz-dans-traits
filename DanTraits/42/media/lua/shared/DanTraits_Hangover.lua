-- Project Zomboid Vitality Project: Hangovers.
-- Not a trait: every character has it (sandbox option HangoverEnabled; off: no
-- load builds and a hangover in progress ends). Drinking past a light buzz builds a
-- "load" (drunk-hours weighted by how drunk). When the character sobers up
-- with enough load behind them a hangover is set: if they are asleep it
-- waits for them to wake, and either way it lasts at least HO_BASE_HOURS
-- after they are up, more for a heavier night. Symptoms scale with
-- severity and fade over the last two hours: a headache (pain, a floor registered
-- through DanTraits_PainFloor), worse in bright daylight outdoors, a low mood,
-- thirst that keeps coming back, tiredness, endurance that comes back slower
-- (the enduranceRegen hook of the stat delta pipeline), and nausea after a
-- really heavy one. Painkillers only dull it: one taken while hungover works
-- for half as long (the prePill and pill hooks; a migraine attack has its own,
-- harsher rule and takes over when both are on). A drink while
-- hungover hides the symptoms and stops the clock, and counts toward the
-- next one. The night's sleep is scored lower too. Alcohol tolerance
-- (Alcoholic) blunts it a little. Hooks offered: hangoverSeverity (the
-- severity from the night's load, before the tolerance cut; Age, Hollow Legs)
-- and hangoverHours (how long a new one lasts; Hollow Legs).
-- Mod data: hoLoad, hoDrinking, hoPending, hoActive, hoSeverity, hoHoursLeft,
-- hoAsleep, hoFelt (the strength felt this minute: 0 while drinking or asleep).
require "DanTraits"

local notify = DanTraits_Notify
local traitData = DanTraits_Data
local fraction = DanTraits_StatFraction

local DRINK = DanTraits_DRINK   -- buzz: load builds above it; sober: below it a session ends (DanTraits_Util.lua)
local HO_LOAD_MIN       = 0.5     -- drunk-hours needed for any hangover at all
local HO_LOAD_FULL      = 2.0     -- drunk-hours for a full-severity one
local HO_SEV_MIN        = 0.4
local HO_BASE_HOURS     = 6       -- at least this long after waking (or sobering, if awake)
local HO_EXTRA_HOURS    = 6       -- added at full severity
local HO_FADE_HOURS     = 2       -- symptoms taper over the last two hours
local HO_TOLERANCE_CUT  = 0.3     -- severity x (1 - this x tolerance)
local HO_SLEEP_CUT      = 0.3     -- night quality x (1 - this x severity)
local HO_PAIN           = 35      -- pain floor at full strength (see DanTraits_PainFloor)
local HO_LIGHT_PAIN     = 10      -- more in bright daylight outdoors
local HO_ENDURANCE      = 0.4     -- endurance recovery x (1 - this x strength)
local HO_PILL_KEEP      = 0.5     -- painkillers while hungover: this share of their usual relief
local HO_MOOD           = 25      -- unhappiness floor
local HO_MOOD_RAMP      = 1
local HO_FATIGUE        = 0.0008  -- per minute
local HO_THIRST         = 0.0010  -- per minute
local HO_STRESS         = 0.0003  -- per minute
local HO_SICK           = 25      -- food sickness floor, only past HO_SICK_FROM severity
local HO_SICK_FROM      = 0.6
local HO_TIER           = { 0.25, 0.5, 0.75 }   -- Hungover | Rough | Wrecked

local function hoData(player)
    local d = traitData(player)
    d.hoLoad = d.hoLoad or 0
    return d
end

local clamp01 = DanTraits_Clamp01

-- 0..1 current symptom strength (severity x fade), for the moodle and other systems
local function hangoverStrength(d)
    if not d or not d.hoActive then return 0 end
    local fade = math.min(1, (d.hoHoursLeft or 0) / HO_FADE_HOURS)
    return (d.hoSeverity or 0) * fade
end
function DanTraits_HangoverStrength(player)
    local d = player and player:getModData().DanTraits
    return hangoverStrength(d)
end

local function updateMoodle(player, strength)
    DanTraits_BadMoodle(player, "Hangover", strength, HO_TIER)
end

local floorUp = DanTraits_FloorUp

local function startHangover(player, d)
    d.hoActive = true
    d.hoPending = false
    local hours = DanTraits_RunHooks("hangoverHours", HO_BASE_HOURS + HO_EXTRA_HOURS * d.hoSeverity, player)   -- Hollow Legs
    d.hoHoursLeft = math.max(d.hoHoursLeft or 0, hours)
    local tier = DanTraits_TierOf(d.hoSeverity, HO_TIER)
    notify(player, "UI_DanTraits_Hangover" .. math.max(1, tier))
end

local function armHangover(player, d, asleep)
    local tolerance = DanTraits_AlcoholTolerance and DanTraits_AlcoholTolerance(player) or 0
    local raw = DanTraits_RunHooks("hangoverSeverity", math.max(HO_SEV_MIN, d.hoLoad / HO_LOAD_FULL), player)   -- Age
    local severity = clamp01(raw * (1 - HO_TOLERANCE_CUT * tolerance))
    d.hoSeverity = math.max(d.hoActive and d.hoSeverity or 0, severity)
    d.hoLoad = 0
    if asleep then
        d.hoPending = true
    else
        startHangover(player, d)
    end
end

local function updateHangoverMinute(player, d)
    d = hoData(player)
    if not DanTraits_SandboxOn("HangoverEnabled") then   -- off: nothing builds, and any hangover in progress ends
        if d.hoActive or d.hoPending or d.hoDrinking or d.hoLoad > 0 then
            d.hoActive, d.hoPending, d.hoDrinking, d.hoLoad, d.hoHoursLeft, d.hoSeverity = false, false, false, 0, 0, 0
            d.hoFelt = 0
            updateMoodle(player, 0)
        end
        return
    end
    local stats = player:getStats()
    local intox = fraction(stats, CharacterStat.INTOXICATION)
    local asleep = DanTraits_Asleep(player)

    -- drinking: build the load; a drink mid-hangover pauses it
    local drinking = intox > DRINK.buzz
    if drinking then
        -- x the sober pace: the load is in drunk-hours at the game's sobering speed, so a
        -- drunk that lasts longer (SoberHours) is not a heavier night for the same drink
        d.hoLoad = d.hoLoad + (intox - DRINK.buzz) / (1 - DRINK.buzz) / 60 * DanTraits_SoberPace()
        d.hoDrinking = true
    elseif intox < DRINK.sober and d.hoDrinking then
        d.hoDrinking = false
        if d.hoLoad >= HO_LOAD_MIN then armHangover(player, d, asleep) else d.hoLoad = 0 end
    end

    -- waking up: a pending hangover starts; an active one gets its six hours back
    local wasAsleep = d.hoAsleep or false
    d.hoAsleep = asleep
    if wasAsleep and not asleep then
        if d.hoPending then
            startHangover(player, d)
        elseif d.hoActive then
            d.hoHoursLeft = math.max(d.hoHoursLeft or 0, HO_BASE_HOURS)
        end
    end

    if not d.hoActive then
        d.hoFelt = 0
        updateMoodle(player, 0)
        return
    end

    -- the clock only runs while up and sober-ish
    if not asleep and not drinking then
        d.hoHoursLeft = (d.hoHoursLeft or 0) - 1 / 60
        if d.hoHoursLeft <= 0 then
            d.hoActive, d.hoHoursLeft, d.hoSeverity, d.hoFelt = false, 0, 0, 0
            updateMoodle(player, 0)
            DanTraits_NotifyGood(player, "UI_DanTraits_HangoverOver")
            return
        end
    end

    local s = hangoverStrength(d)
    if drinking or asleep then s = 0 end   -- hair of the dog hides it; sleep is a break from it
    d.hoFelt = s
    updateMoodle(player, s)
    if s <= 0 then return end
    local pain = HO_PAIN
    if DanTraits_InBrightLight and DanTraits_InBrightLight(player) then pain = pain + HO_LIGHT_PAIN end
    DanTraits_PainFloor(player, d, "hangover", pain * s, HO_MOOD_RAMP)
    floorUp(stats, CharacterStat.UNHAPPINESS, HO_MOOD * s, HO_MOOD_RAMP)
    DanTraits_StatAdd(stats, CharacterStat.FATIGUE, HO_FATIGUE * s)
    DanTraits_StatAdd(stats, CharacterStat.THIRST, HO_THIRST * s)
    DanTraits_StatAdd(stats, CharacterStat.STRESS, HO_STRESS * s)
    if d.hoSeverity >= HO_SICK_FROM then
        floorUp(stats, CharacterStat.FOOD_SICKNESS, HO_SICK * s, HO_MOOD_RAMP)
    end
end

-- the night's sleep is worse for it
DanTraits_AddHook("nightQuality", function(quality, player, d)
    if not d or not (d.hoPending or d.hoActive or d.hoDrinking) then return nil end
    local severity = d.hoSeverity or 0
    if d.hoDrinking then severity = math.max(severity, clamp01((d.hoLoad or 0) / HO_LOAD_FULL)) end
    return quality * (1 - HO_SLEEP_CUT * severity)
end)

-- slower endurance recovery while it is felt (not drinking, not asleep)
DanTraits_AddHook("enduranceRegen", function(delta, player, d)
    local s = d and d.hoFelt or 0
    if s <= 0 then return nil end
    return delta * (1 - HO_ENDURANCE * s)
end)

-- painkillers while hungover: snapshot their timer before the pill, keep a share
-- of what it added after. A migraine attack does the same with its own share
-- (DanTraits_Migraine.lua); it takes over then, so the two never compound.
local painBefore = {}
DanTraits_AddHook("prePill", function(_, player, kind)
    if tostring(kind) ~= "Pills" then return nil end
    local d = player:getModData().DanTraits
    if not d or (d.hoFelt or 0) <= 0 or d.migActive then return nil end
    painBefore[player] = DanTraits_PainSnapshot(player)
    return nil
end)

DanTraits_AddHook("pill", function(_, player, kind)
    if tostring(kind) ~= "Pills" then return nil end
    DanTraits_PainKeepShare(player, painBefore[player], HO_PILL_KEEP)
    painBefore[player] = nil
    return nil
end)

DanTraits_Every("minute", "Hangover", updateHangoverMinute, 40)

-- declared state machine (DanTraits_Machine in core; docs/state-machines.md)
-- drinking, then a hangover pending while asleep, then the hangover itself
DanTraits_Machine("hangover", {
    states = { "none", "drinking", "pending", "hungover" },
    on = function() return DanTraits_SandboxOn("HangoverEnabled") end,
    of = function(player, d)
        if d.hoActive then return "hungover", { hoursLeft = d.hoHoursLeft or 0, severity = d.hoSeverity or 0 } end
        if d.hoPending then return "pending" end
        if d.hoDrinking then return "drinking" end
        return "none"
    end,
})
