-- Project Zomboid Vitality Project: Nourishment (2026-11-19).
--
-- Not a trait: every character has it (sandbox Nourishment; off: nothing is
-- counted, every reader is neutral and the record is dropped, so switching it
-- back on starts from the baseline). Vitality's diet score
-- (DanTraits_Vitality.lua) asks how good each meal was, over two or three
-- days: fresh beats tinned beats junk. This asks a different question over a
-- week: what KINDS of food has the body had? A character living on fresh
-- venison eats well by Vitality and still gets no fruit or vegetables.
--
-- Every food eaten is counted by its kinds (DanTraits_FoodKinds: fruit, veg,
-- meat, fish, eggdairy, legume, grain; a dish by what went into it) in
-- hunger points (a food that takes 25 off the hunger bar is 25 points), into
-- the day it was eaten. Three scores, each 0..1, over a week (the seven
-- finished days, or today so far and the six before it, whichever is better):
--   produce   fruit and vegetables against NU.PRODUCE_DAY points a day. Tinned
--             and jarred count the same as fresh.
--   protein   meat, fish, eggs and dairy, beans and nuts against NU.PROTEIN_DAY.
--   variety   how many of the seven kinds were eaten at all (NU.KIND_MIN
--             points or more in the week): NU.KINDS_FULL of them is full.
-- One day counts for at most NU.DAY_CAP days' worth, so a feast does not
-- cover a week. The days before the character existed count as NU.BASELINE:
-- nobody starts short or Well Nourished, and it takes four or five days of
-- nothing to show.
-- A multivitamin (DanTraits.Multivitamins, on the medication list) taken in
-- the day makes that day's produce count as at least NU.VITAMIN of a day.
-- Fluids are not counted (milk and juice from a bottle are not food items).
--
-- What it does. Each of produce and protein has a "lack" (0 while the score
-- is NU.LACK_FROM or more, 1 at nothing):
--   short of produce   illness catches easier (illnessCatch), deep wounds
--                      close slower (woundHeal)
--   short of protein   muscles recover slower after training
--                      (fitnessRecovery), red cells rebuild slower
--                      (bloodCellRebuild), deep wounds close slower
--   short of either    a low mood (an unhappiness floor) and tiring sooner
--   little variety     a smaller low mood: the same thing again
-- and all three at NU.WELL or more is Well Nourished: illness catches a
-- little less, wounds and muscles mend a little faster. Nothing here ever
-- touches health.
--
-- The moodle (Nourishment, DanTraits_Moodles.lua reads nuMoodle): Poorly
-- Nourished at a lack of NU.TIER[1], Malnourished at NU.TIER[2]; the good
-- side Well Nourished. The health panel says which is short, by First Aid.
--
-- Mod data: nuStart (the first day counted), nuDays (a list, newest first,
-- of { day, k = { kind = points }, v = a multivitamin that day }), and the
-- last answers nuProduce / nuProtein / nuVariety / nuMoodle.
-- Console: nourish | nourish set <produce> <protein> <variety> | nourish reset
require "DanTraits"

local clamp01 = DanTraits_Clamp01

local NU = {
    DAYS        = 7,
    PRODUCE_DAY = 15,     -- hunger points of fruit and vegetables a day for a full score
    PROTEIN_DAY = 20,     -- ...of protein foods
    DAY_CAP     = 2,      -- one day counts for at most this many days' worth
    KIND_MIN    = 3,      -- points of a kind in the week before it counts as eaten
    KINDS_FULL  = 5,      -- kinds eaten in the week for full variety
    BASELINE    = 0.75,   -- how the days before the character's first count (under WELL: nobody starts Well Nourished)
    VITAMIN     = 0.6,    -- a multivitamin: the day's produce is at least this share of a day
    LACK_FROM   = 0.4,    -- a score under this is a lack: 0 here, 1 at nothing
    WELL        = 0.8,    -- all three at this or more: Well Nourished
    TIER        = { 0.25, 0.75 },   -- the worse lack: Poorly Nourished, Malnourished
    PRODUCE     = { fruit = true, veg = true },
    PROTEIN     = { meat = true, fish = true, eggdairy = true, legume = true },
    -- at a full lack
    ILL_CATCH   = 0.4,    -- illness catches x (1 + this), short of produce
    WOUND_HEAL  = 0.25,   -- deep wounds close x (1 - this), short of either
    FIT_RECOVER = 0.3,    -- muscles recover x (1 - this), short of protein
    BLOOD_CELLS = 0.3,    -- red cells rebuild x (1 - this), short of protein
    MOOD_FLOOR  = 20,     -- unhappiness floor, short of either
    BORED_FLOOR = 10,     -- unhappiness floor at no variety at all
    FATIGUE     = 0.0003, -- tiredness a minute awake, short of either
    -- Well Nourished
    WELL_CATCH  = 0.85,   -- illness catches x this
    WELL_HEAL   = 1.1,    -- deep wounds, muscles x this
}
DanTraits_NourishConst = NU

local function on() return DanTraits_SandboxOn("Nourishment") end
DanTraits_NourishOn = on

local function nuData(player)
    local d = DanTraits_Data(player)
    if d.nuStart == nil then d.nuStart = DanTraits_WorldDay() end
    d.nuDays = d.nuDays or {}
    return d
end

-- today's entry, made when asked for; days older than the window are dropped
local function todayOf(d)
    local day = DanTraits_WorldDay()
    local first = d.nuDays[1]
    if not first or first.day ~= day then
        table.insert(d.nuDays, 1, { day = day, k = {} })
        for i = #d.nuDays, 1, -1 do
            if day - d.nuDays[i].day > NU.DAYS then table.remove(d.nuDays, i) end
        end
        first = d.nuDays[1]
    end
    return first
end

local function sumOf(entry, kinds)
    local total = 0
    for kind in pairs(kinds) do total = total + (entry.k[kind] or 0) end
    return total
end

-- the three scores now. Each of produce and protein is the better of two
-- weeks: the seven finished days, or today so far with the six before it. So
-- steady eating reads steady all day, and a good day counts as soon as it is
-- better than the day it pushes out.
local function scores(d)
    local today = DanTraits_WorldDay()
    local byDay = {}
    for _, entry in ipairs(d.nuDays) do byDay[entry.day] = entry end
    local produce, protein = { 0, 0 }, { 0, 0 }   -- [1] the finished week, [2] the week ending today
    local before = 0
    local kinds = {}
    for back = 0, NU.DAYS do
        local day = today - back
        local entry = byDay[day]
        local p, q = 0, 0
        if day < d.nuStart then
            -- before the character existed: they ate as people do
            before = before + 1
            p, q = NU.BASELINE, NU.BASELINE
        elseif entry then
            p = sumOf(entry, NU.PRODUCE) / NU.PRODUCE_DAY
            if entry.v then p = math.max(p, NU.VITAMIN) end
            p = math.min(NU.DAY_CAP, p)
            q = math.min(NU.DAY_CAP, sumOf(entry, NU.PROTEIN) / NU.PROTEIN_DAY)
            for kind, points in pairs(entry.k) do kinds[kind] = (kinds[kind] or 0) + points end
        end
        if back >= 1 then produce[1], protein[1] = produce[1] + p, protein[1] + q end
        if back < NU.DAYS then produce[2], protein[2] = produce[2] + p, protein[2] + q end
    end
    local eaten = 0
    for _, points in pairs(kinds) do
        if points >= NU.KIND_MIN then eaten = eaten + 1 end
    end
    local variety = math.max(clamp01(eaten / NU.KINDS_FULL), NU.BASELINE * math.min(1, before / NU.DAYS))
    return clamp01(math.max(produce[1], produce[2]) / NU.DAYS), clamp01(math.max(protein[1], protein[2]) / NU.DAYS), variety
end

local function lackOf(score) return clamp01((NU.LACK_FROM - score) / NU.LACK_FROM) end

-- what the other systems and the panel read: the scores, the lacks, the moodle
-- level (1 Poorly Nourished, 2 Malnourished, -1 Well Nourished), or nil when off
function DanTraits_NourishState(player)
    if not player or not on() then return nil end
    local d = player:getModData().DanTraits
    if not d or d.nuProduce == nil then return nil end
    local produce, protein, variety = d.nuProduce, d.nuProtein, d.nuVariety
    local lackProduce, lackProtein = lackOf(produce), lackOf(protein)
    local worst = math.max(lackProduce, lackProtein)
    local level = DanTraits_TierOf(worst, NU.TIER)
    local well = produce >= NU.WELL and protein >= NU.WELL and variety >= NU.WELL
    if level == 0 and well then level = -1 end
    return { produce = produce, protein = protein, variety = variety, lackProduce = lackProduce, lackProtein = lackProtein,
             lackVariety = lackOf(variety), lack = worst, well = well, level = level }
end

-- Eating -------------------------------------------------------------------------------

DanTraits_AddHook("eat", function(_, player, item, fraction)
    if not player or not item or not on() then return nil end
    fraction = clamp01(fraction or 1)
    local points = 0
    pcall(function() points = math.abs(item:getHungChange() or 0) * 100 * fraction end)
    if points <= 0 then return nil end
    local kinds = DanTraits_FoodKinds(item)
    local entry = todayOf(nuData(player))
    for kind, share in pairs(kinds) do
        entry.k[kind] = (entry.k[kind] or 0) + points * share
    end
    return nil
end)

-- Every minute ---------------------------------------------------------------------------

local function updateNourishMinute(player, d)
    if not on() then
        -- the record goes too: switched back on weeks later, the days it was off
        -- would count as days of eating nothing. It starts again from the baseline.
        d.nuProduce, d.nuProtein, d.nuVariety, d.nuMoodle = nil, nil, nil, nil
        d.nuStart, d.nuDays = nil, nil
        return
    end
    d = nuData(player)
    local entry = todayOf(d)
    if DanTraits_MedInBody and DanTraits_MedInBody(player, "multivitamin") then entry.v = true end
    d.nuProduce, d.nuProtein, d.nuVariety = scores(d)
    local s = DanTraits_NourishState(player)
    d.nuMoodle = s.level
    -- the mood and the tiredness of going short; never health
    local floor = math.max(NU.MOOD_FLOOR * s.lack, NU.BORED_FLOOR * s.lackVariety)
    local stats = player:getStats()
    if floor > 0 then DanTraits_FloorUp(stats, CharacterStat.UNHAPPINESS, floor, 1) end
    if s.lack > 0 and not DanTraits_Asleep(player) then DanTraits_StatAdd(stats, CharacterStat.FATIGUE, NU.FATIGUE * s.lack) end
end

-- The seams -----------------------------------------------------------------------------------

-- value x (what the state says), nil when it says nothing
local function scaled(fn)
    return function(value, player)
        local s = DanTraits_NourishState(player)
        if not s then return nil end
        local k = fn(s)
        if k == 1 then return nil end
        return value * k
    end
end

DanTraits_AddHook("illnessCatch", scaled(function(s)
    if s.well then return NU.WELL_CATCH end
    return 1 + NU.ILL_CATCH * s.lackProduce
end))
DanTraits_AddHook("woundHeal", scaled(function(s)
    if s.well then return NU.WELL_HEAL end
    return 1 - NU.WOUND_HEAL * s.lack
end))
DanTraits_AddHook("fitnessRecovery", scaled(function(s)
    if s.well then return NU.WELL_HEAL end
    return 1 - NU.FIT_RECOVER * s.lackProtein
end))
DanTraits_AddHook("bloodCellRebuild", scaled(function(s)
    return 1 - NU.BLOOD_CELLS * s.lackProtein
end))

-- Console ---------------------------------------------------------------------------------------
DanTraits_ExtraCommands = DanTraits_ExtraCommands or {}
DanTraits_ExtraCommands.nourish = function(player, args)
    local d = nuData(player)
    if args[1] == "reset" then
        d.nuStart, d.nuDays = DanTraits_WorldDay(), {}
        return "nourishment reset: starting from today"
    end
    if args[1] == "set" then
        -- seven days of eating that gives these scores (0..1 each; variety as a share of the kinds)
        local produce, protein = clamp01(tonumber(args[2]) or 0), clamp01(tonumber(args[3]) or 0)
        local variety = clamp01(tonumber(args[4]) or 1)
        local today = DanTraits_WorldDay()
        d.nuStart, d.nuDays = today - NU.DAYS - 1, {}
        for back = 0, NU.DAYS - 1 do
            d.nuDays[#d.nuDays + 1] = { day = today - back, k = { veg = produce * NU.PRODUCE_DAY, meat = protein * NU.PROTEIN_DAY } }
        end
        -- more kinds, on today's plate: points moved from the vegetables or the meat, so the scores stay as asked
        local k = d.nuDays[1].k
        local more = { { "grain" }, { "fruit", "veg" }, { "fish", "meat" }, { "eggdairy", "meat" }, { "legume", "meat" } }
        local n = math.floor(variety * NU.KINDS_FULL + 0.5) - 2
        for i = 1, math.min(n, #more) do
            local kind, from = more[i][1], more[i][2]
            if not from then
                k[kind] = NU.KIND_MIN
            elseif (k[from] or 0) >= NU.KIND_MIN * 2 then
                k[from], k[kind] = k[from] - NU.KIND_MIN, NU.KIND_MIN
            end
        end
    end
    d.nuProduce, d.nuProtein, d.nuVariety = scores(d)
    return string.format("produce %.2f, protein %.2f, variety %.2f (nourish set <produce> <protein> <variety> | nourish reset)",
        d.nuProduce, d.nuProtein, d.nuVariety)
end

DanTraits_Every("minute", "Nourishment", updateNourishMinute, 46)
