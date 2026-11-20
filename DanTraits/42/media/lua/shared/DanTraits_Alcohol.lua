-- Project Zomboid Vitality Project: drink relief tied to the Drunk moodle.
-- Not a trait: every character has it (sandbox option DrinkReliefEnabled; off:
-- vanilla's full pill dose from any drink, no pain floor, no panic decay; the
-- definition of drunk below is not affected).
--
-- Vanilla (B42) hands any alcoholic drink to BodyDamage.JustDrankBoozeFluid,
-- which raises intoxication by the amount drunk and then calls the same
-- BetaBlockers, PainMeds and BetaAntiDepress methods a pill does (and
-- SleepingTablet at a fiftieth of a tablet). Those ignore the dose: the
-- beta-blocker timer (6600 ticks), the painkiller timer (5400 ticks) and the
-- antidepressant timer (6600 ticks) are set in full, and the per-tick update
-- takes a flat 0.6 panic and 0.023 pain off while they run. One sip of
-- whiskey is a full dose of all three.
--
-- Here the drink action is wrapped to put those three timers back the way
-- they were (real pills taken earlier keep working; the sip's drowsiness is
-- vanilla's and is left alone), and the relief comes from
-- the Drunk moodle instead: the body's pain reduction is floored by level
-- (ALC_PAIN_CUT), and panic decays each tick at a share of the beta-blocker
-- rate (a quarter per level). The floor is bookkept so it steps down as the
-- character sobers up and never eats a painkilling fluid's own reduction.
--
-- Being drunk also lifts the mood, which vanilla ties only to the volume
-- drunk (a fluid's UnhappyChange, the same for beer as for whiskey, and no
-- stress relief at all): each minute awake, unhappiness, stress and boredom
-- drain by Drunk level (ALC_MOOD, ALC_STRESS, ALC_BOREDOM). Tipsy takes the
-- edge off; three hours plastered or worse clears a severe mood. It is the
-- reason to get properly drunk, and the hangover is the price. A floor another
-- system holds (a depressive episode) runs after this and takes back its own.
--
-- And being drunk lasts: the game sobers a character up in real time, a full
-- meter in about eight real minutes (3.3 game hours on a one-hour day). Here
-- a full meter takes eight game hours on any day length (sandbox SoberHours;
-- 0 is the game's rate; not tied to DrinkReliefEnabled). The numbers and the
-- pace other files scale a drink's costs by are in DanTraits_Util.lua
-- (DanTraits_SOBER, DanTraits_SoberPace).
--
-- The one definition of "drunk" for the rest of the mod lives in
-- DanTraits_Util.lua, where every file can read it at load: DanTraits_DRINK
-- (the named thresholds Dependent, Hangover, MDD and Diabetes read),
-- DanTraits_DRUNK_LEVELS (where the Drunk moodle's levels start) and
-- DanTraits_Intoxication(player). This file reads the moodle level
-- (DanTraits_DrunkLevel), which Smoker uses too.
--
-- ISDrinkFluidAction.updateEat is wrapped through DanTraits_Wrap with the tag
-- "alcohol-relief"; DanTraits_Diabetes.lua adds its own layer ("drink-intake")
-- on the same method, and the two chain, so both always run.
require "DanTraits"

local fraction = DanTraits_StatFraction

local ALC_PAIN_CUT   = { 20, 40, 60, 80 }    -- pain reduction floor by Drunk level 1..4
local ALC_PANIC_RATE = 0.6                   -- vanilla beta blocker: panic per 30fps tick, level 4 gets all of it
local ALC_MOOD       = { 0.05, 0.12, 0.3, 0.5 }           -- unhappiness (0..100) off per minute awake, by Drunk level
local ALC_STRESS     = { 0.0005, 0.001, 0.0025, 0.004 }   -- stress (0..1) off per minute awake
local ALC_BOREDOM    = { 0.1, 0.2, 0.4, 0.6 }             -- boredom (0..100) off per minute awake

-- Drunk moodle level 0..4; from intoxication (DanTraits_DRUNK_LEVELS) if the moodle cannot be read
local function drunkLevel(player)
    return DanTraits_MoodleLevel(player, "DRUNK", CharacterStat.INTOXICATION, DanTraits_DRUNK_LEVELS)
end
DanTraits_DrunkLevel = drunkLevel

-- Undo the vanilla dose ------------------------------------------------------
local function snapshotMeds(player)
    local snap
    pcall(function()
        snap = { beta = player:getBetaEffect(), betaDelta = player:getBetaDelta(),
                 pain = player:getPainEffect(), painDelta = player:getPainDelta(),
                 depress = player:getDepressEffect(), depressDelta = player:getDepressDelta() }
    end)
    return snap
end

local function restoreMeds(player, snap)
    pcall(function()
        player:setBetaEffect(snap.beta)
        player:setBetaDelta(snap.betaDelta)
        player:setPainEffect(snap.pain)
        player:setPainDelta(snap.painDelta)
        player:setDepressEffect(snap.depress)
        player:setDepressDelta(snap.depressDelta)
    end)
end

local function isAlcoholic(container)
    local alcoholic = true   -- if the fluid cannot be read, restoring is harmless for a soft drink anyway
    pcall(function() alcoholic = container:getProperties():getAlcohol() > 0 end)
    return alcoholic
end

-- ISDrinkFluidAction:updateEat is the one place the drink reaches the
-- character (DrinkFluid), on the client in single player and on the server
-- in multiplayer; the timers are read before it and put back after.
local function wrapDrinkAction()
    DanTraits_Wrap(ISDrinkFluidAction, "updateEat", "alcohol-relief", function(original, self, ...)
        local snap = self.character and snapshotMeds(self.character)
        -- read before the sip: the last one empties the container, and an
        -- empty container reports no alcohol (found in game: finishing a
        -- shot left full beta-blocker and painkiller timers)
        local alcoholic = snap and isAlcoholic(self.fluidContainer)
        local result = original(self, ...)
        if alcoholic and DanTraits_SandboxOn("DrinkReliefEnabled") then restoreMeds(self.character, snap) end
        -- the `alcoholDrunk` hook (Delicate Stomach) is run once per drink by the
        -- Diabetes layer, which sums the sips; from here it would be once per tick
        return result
    end)
end
wrapDrinkAction()
Events.OnGameStart.Add(wrapDrinkAction)

-- Sobering up: the game's rate, set to ours ------------------------------------
-- The game takes drunkReductionValue x GameTime.getMultiplier off intoxication
-- each tick: 0.8 a tick at 60 ticks a second, so 2 x (real minutes in a day) of
-- it go by in a game minute. A full meter (100) in `hours` game hours is
-- 100 / (60 x hours) a game minute, which makes the value 100 / (120 x hours x
-- minutes per day). The field is not saved and a new character starts with the
-- game's, so it is set every minute; the game does the sobering itself.
local function soberRate()
    local hours = DanTraits_SoberHours()
    if hours <= 0 then return DanTraits_SOBER.rate end
    local perDay = 60
    pcall(function() perDay = getGameTime():getMinutesPerDay() or 60 end)
    if not perDay or perDay <= 0 then perDay = 60 end
    return 100 / (120 * hours * perDay)
end

local function setSoberRate(player)
    local rate = soberRate()
    pcall(function() player:getBodyDamage():setDrunkReductionValue(rate) end)
end

-- Pain: floor the body's pain reduction by level -----------------------------
-- painReduction is subtracted from wound pain every tick and decays slowly on
-- its own. d.alcPainCut is our share of it; whatever is above that came from
-- somewhere else (a medicinal fluid) and is left to decay as vanilla intends.
local function updateAlcoholMinute(player, d)
    setSoberRate(player)
    local level = drunkLevel(player)
    if level > 0 and DanTraits_SandboxOn("DrinkReliefEnabled") and not DanTraits_Asleep(player) then
        local stats = player:getStats()
        DanTraits_StatAdd(stats, CharacterStat.UNHAPPINESS, -(ALC_MOOD[level] or 0))
        DanTraits_StatAdd(stats, CharacterStat.STRESS, -(ALC_STRESS[level] or 0))
        DanTraits_StatAdd(stats, CharacterStat.BOREDOM, -(ALC_BOREDOM[level] or 0))
    end
    local target = DanTraits_SandboxOn("DrinkReliefEnabled") and ALC_PAIN_CUT[level] or 0   -- off: the floor steps down and stays 0
    local applied = d.alcPainCut or 0
    if target == 0 and applied == 0 then return end
    pcall(function()
        local bd = player:getBodyDamage()
        local other = math.max(0, (bd:getPainReduction() or 0) - applied)
        bd:setPainReduction(other + target)
        d.alcPainCut = target
    end)
end

-- Panic: decay each tick at (level / 4) of the beta-blocker rate ------------
local function updateAlcoholFrame(player)
    if not DanTraits_SandboxOn("DrinkReliefEnabled") then return end
    local level = drunkLevel(player)
    if level <= 0 or DanTraits_Asleep(player) then return end
    DanTraits_PanicDecay(player:getStats(), ALC_PANIC_RATE * (level / 4))
end

DanTraits_Every("minute", "Alcohol", updateAlcoholMinute, 40)
-- frames only while drunk (read when the frame set is built, once a game minute: a
-- drink's first minute of panic decay can come a minute late)
DanTraits_Every("frame", "Alcohol", updateAlcoholFrame, 40, { active = function(player)
    return DanTraits_SandboxOn("DrinkReliefEnabled") and drunkLevel(player) > 0
end })
