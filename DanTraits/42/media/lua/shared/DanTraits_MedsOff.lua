-- Project Zomboid Vitality Project: what a drug does to a body, whoever takes it.
--
-- The shared medication list (DanTraits_Meds.lua) says, per drug, what it does
-- for anyone it is in (`taking`) and what it does to a character who does not
-- have the condition it is for (`off`); it works out how strongly each is
-- running and answers DanTraits_MedFactor / DanTraits_MedSum. This file is
-- where those answers land: one hook per word, into the system that owns the
-- thing. Nothing here knows a drug by name.
--
--   panicRise    the panic pipeline (beta blockers; a diazepam withdrawal)
--   fatigueRise  the tiredness pipeline, awake (a steroid's lift, a decongestant, too much thyroid)
--   hungerRise   the hunger pipeline (appetite down: metformin, a decongestant; up: too much thyroid)
--   sleepWake    Sleep's wake chance (the drowsy ones sleep through; the wired ones do not)
--   stiffFade    Age's stiffness clock (a steroid, diazepam)
--   woundHeal    Wound Care's deep wounds (a steroid slows them)
--   infection    a wound infection's growth, and the body's fight against it
--   bloodCells   Blood's red cell rebuild (iron)
--   illCatch     Illness's resistance, every chance and the peak (a steroid)
--   fluCatch     ...the flu's alone, and fluPace its course (amantadine)
--   angerFall    Anger's cooling (an anticonvulsant)
--   steady       the hands, summed: + steadier, - shakier. Fine work (a splint
--                set badly, a rough stitch) x (1 - steady), and the reload and
--                rack speed x (1 + MO_RELOAD x steady)
--   weight       kilos a day, summed, down to MO_WEIGHT_FLOOR (up to MO_WEIGHT_CAP)
-- regen (endurance recovery) is in the list's own hook.
--
-- Sandbox MedOffLabel off: the factors all read 1 and the sums 0.
require "DanTraits"
require "DanTraits_Meds"
require "DanTraits_ReloadGuard"

local MO_RELOAD       = 0.5    -- reload and rack speed x (1 + this x steady)
local MO_WEIGHT_FLOOR = 65     -- kg: a drug takes weight off no further than this...
local MO_WEIGHT_CAP   = 110    -- ...and puts it on no further than this

local factor = DanTraits_MedFactor
local sum = DanTraits_MedSum

-- value x the drugs' factor for one word; nil when they have nothing to say
local function scales(word)
    return function(value, player)
        local k = factor(player, word)
        if k == 1 then return nil end
        return value * k
    end
end

DanTraits_AddHook("panicRise", scales("panicRise"))
DanTraits_AddHook("hungerRise", scales("hungerRise"))
DanTraits_AddHook("sleepWake", scales("sleepWake"))
DanTraits_AddHook("stiffFade", scales("stiffFade"))
DanTraits_AddHook("woundHeal", scales("woundHeal"))
DanTraits_AddHook("bloodCellRebuild", scales("bloodCells"))
DanTraits_AddHook("angerFall", scales("angerFall"))
DanTraits_AddHook("infectionGrowth", scales("infection"))

-- tiredness builds awake; asleep the game is taking it off
DanTraits_AddHook("fatigueRise", function(delta, player)
    if DanTraits_Asleep(player) then return nil end
    local k = factor(player, "fatigueRise")
    if k == 1 then return nil end
    return delta * k
end)

-- what feeds an infection starves the fight against it
DanTraits_AddHook("infectionFight", function(fight, player)
    local k = factor(player, "infection")
    if k == 1 or k <= 0 then return nil end
    return fight / k
end)

-- every chance to catch an illness (and how bad it peaks); the flu has its own on top
DanTraits_AddHook("illnessCatch", function(k, player, id)
    local f = factor(player, "illCatch")
    if id == "flu" then f = f * factor(player, "fluCatch") end
    if f == 1 then return nil end
    return k * f
end)

DanTraits_AddHook("illnessPace", function(k, player, id)
    if id ~= "flu" then return nil end
    local f = factor(player, "fluPace")
    if f == 1 then return nil end
    return k * f
end)

-- the hands: fine work, for whoever does it
local function fine(chance, setter)
    local s = sum(setter, "steady")
    if s == 0 then return nil end
    return chance * math.max(0, 1 - s)
end
DanTraits_AddHook("splintBadSet", fine)
DanTraits_AddHook("stitchPoor", fine)

-- ...and the gun hand: the reload speed the game works out for every reload
-- and rack, moved after it is set (the seam Steady Hands and Essential Tremor use)
local function wrapMedsOff()
    DanTraits_Wrap(ISReloadWeaponAction, "setReloadSpeed", "meds-reload", function(original, character, ...)
        local result = original(character, ...)
        local s = sum(character, "steady")
        if s ~= 0 then
            pcall(function()
                local speed = character:getVariableFloat("ReloadSpeed", 1.0)
                if type(speed) == "number" and speed > 0 then
                    character:setVariable("ReloadSpeed", speed * math.max(0.1, 1 + MO_RELOAD * s))
                end
            end)
        end
        return result
    end)
end
wrapMedsOff()
Events.OnGameStart.Add(wrapMedsOff)

-- weight: a slow drift while a drug that moves it is running
local function updateMedsOffMinute(player, d)
    if not d.meds then return end
    local kg = sum(player, "weight")
    if kg == 0 then return end
    pcall(function()
        local n = player:getNutrition()
        local w = tonumber(n:getWeight())
        if not w then return end
        if kg < 0 and w > MO_WEIGHT_FLOOR then n:setWeight(math.max(MO_WEIGHT_FLOOR, w + kg / 1440)) end
        if kg > 0 and w < MO_WEIGHT_CAP then n:setWeight(math.min(MO_WEIGHT_CAP, w + kg / 1440)) end
    end)
end

DanTraits_Every("minute", "MedsOff", updateMedsOffMinute, 31)   -- after the list's own minute (30) has set each strength
