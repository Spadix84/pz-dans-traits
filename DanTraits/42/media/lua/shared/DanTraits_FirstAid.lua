-- Project Zomboid Vitality Project: training First Aid (2026-11-19).
--
-- What a character knows about medicine goes by First Aid, and the game gives
-- few ways to raise it short of being hurt. Two more, each with a cost:
--
-- Practice on a corpse (right-click one; client/DanTraits_FirstAidMenu.lua,
-- ISVitalityPracticeAction). A human or zombie body, not a skeleton, not an
-- animal; each body takes each practice once (kept in the corpse's mod data).
--   stitch   needs a needle and thread (one length of thread is used) or a
--            suture needle (used up). FA.STITCH.xp experience.
--   dissect  needs a scalpel or a sharp knife (it may lose a point of
--            condition). FA.DISSECT.xp experience.
-- The body's age scales the experience: fresh (under FA.FRESH_H hours) in
-- full, stale (under FA.STALE_H) x FA.STALE_K and a turned stomach, rotten
-- x FA.ROTTEN_K and a worse one. The cost is mood: unhappiness and stress,
-- more for every practice already done that day (FA.WEAR each); blood on the
-- hands and arms; and for a character with Fear of Blood, panic and a chance
-- of fainting over the body.
--
-- Study (the Pharmacist's Handbook, DanTraits.PharmacyHandbook; its own item,
-- not a book the reading system knows; ISVitalityStudyAction). A sitting gives
-- FA.STUDY.xp experience and teaches the next combination of medicines the
-- character does not yet know for good (DanTraits_MedMix.lua's order), up to
-- FA.STUDY.perDay sittings a day. It costs boredom, a little mood and
-- tiredness. An Illiterate character cannot.
--
-- The third way is DanTraits_MedMix.lua's: a combination lived through is
-- learned, with a little experience.
--
-- Sandbox FirstAidPractice off: neither option is offered.
-- Mod data: faDay / faN (practices today), faStudyDay / faStudyN (sittings today).
-- A corpse's mod data: DanTraitsPractice = { stitch = true, dissect = true }.
require "DanTraits"
require "DanTraits_MedMix"

local FA = {
    FRESH_H  = 24,
    STALE_H  = 72,
    STALE_K  = 0.5,
    ROTTEN_K = 0.25,
    STALE_SICK  = 15,      -- food sickness (0..100) added by a stale body
    ROTTEN_SICK = 30,      -- ...and by a rotten one
    WEAR     = 0.5,        -- each practice already done today adds this share to the mood cost
    STITCH   = { xp = 12, unhappy = 6, stress = 0.05, panic = 25, faint = 0.15, time = 900 },
    DISSECT  = { xp = 30, unhappy = 12, stress = 0.1, panic = 50, faint = 0.4, time = 2400, blunt = 3 },   -- blunt: 1 in this many
    STUDY    = { xp = 20, boredom = 15, unhappy = 4, fatigue = 0.02, perDay = 3, time = 1800 },
    HANDBOOK = "DanTraits.PharmacyHandbook",
    FEAR     = "base:hemophobic",
    ILLITERATE = "base:illiterate",
}
DanTraits_FirstAidConst = FA

local function on() return DanTraits_SandboxOn("FirstAidPractice") end
DanTraits_PracticeOn = on

local function spec(kind) return kind == "dissect" and FA.DISSECT or FA.STITCH end

-- The corpse ---------------------------------------------------------------------------

-- "fresh" | "stale" | "rotten", or nil and why not ("animal", "skeleton")
function DanTraits_PracticeCorpse(corpse)
    if not corpse then return nil, "gone" end
    local animal, skeleton, died = false, false, nil
    pcall(function() animal = corpse:isAnimal() end)
    if animal then return nil, "animal" end
    pcall(function() skeleton = corpse:isSkeleton() end)
    if skeleton then return nil, "skeleton" end
    pcall(function() died = corpse:getDeathTime() end)
    local age = math.max(0, DanTraits_WorldHours() - (tonumber(died) or DanTraits_WorldHours()))
    if age < FA.FRESH_H then return "fresh" end
    if age < FA.STALE_H then return "stale" end
    return "rotten"
end

local function marks(corpse)
    local md = nil
    pcall(function() md = corpse:getModData() end)
    if not md then return {} end
    md.DanTraitsPractice = md.DanTraitsPractice or {}
    return md.DanTraitsPractice
end

function DanTraits_PracticeUsed(corpse, kind)
    local md = nil
    pcall(function() md = corpse:getModData() end)
    return md ~= nil and md.DanTraitsPractice ~= nil and md.DanTraitsPractice[kind] == true
end

-- The tools ------------------------------------------------------------------------------

-- what the practice would use, from anywhere on the character: for a stitch
-- { suture } or { needle, thread }, for a dissection { blade }; nil without them
function DanTraits_PracticeTools(player, kind)
    local inv = player:getInventory()
    local found = nil
    pcall(function()
        if kind == "dissect" then
            local blade = inv:getFirstTypeRecurse("Scalpel")
            if not blade and ItemTag and ItemTag.SHARP_KNIFE then
                local knife = inv:getFirstTagRecurse(ItemTag.SHARP_KNIFE)
                if knife and not knife:isBroken() then blade = knife end
            end
            if blade then found = { blade = blade } end
            return
        end
        local needle = inv:getFirstTypeRecurse("Needle")
        if not needle and ItemTag and ItemTag.SEWING_NEEDLE then needle = inv:getFirstTagRecurse(ItemTag.SEWING_NEEDLE) end
        if needle then
            local all = inv:getAllTypeRecurse("Thread")
            for i = 0, all:size() - 1 do
                local thread = all:get(i)
                if DanTraits_ItemUses(thread) > 0 then found = { needle = needle, thread = thread } return end
            end
        end
        local suture = inv:getFirstTypeRecurse("SutureNeedle")
        if suture then found = { suture = suture } end
    end)
    return found
end

-- true, or false and the reason (the menu's Tooltip_DanTraits_PracticeNo_<reason>)
function DanTraits_PracticeCan(player, corpse, kind)
    if not on() then return false, "off" end
    local state, why = DanTraits_PracticeCorpse(corpse)
    if not state then return false, why end
    if DanTraits_PracticeUsed(corpse, kind) then return false, "used" end
    if not DanTraits_PracticeTools(player, kind) then return false, "tools_" .. kind end
    return true
end

-- The practice ------------------------------------------------------------------------------

local function today(d, dayKey, countKey)
    local day = DanTraits_WorldDay()
    if d[dayKey] ~= day then d[dayKey], d[countKey] = day, 0 end
    return d[countKey] or 0
end

local BLOOD_PARTS = { stitch = { "Hand_L", "Hand_R" }, dissect = { "Hand_L", "Hand_R", "ForeArm_L", "ForeArm_R", "Torso_Upper" } }

-- the practice is done: the tools are used, the body is marked, the cost is
-- paid. Returns the experience it was worth (the action awards it), 0 when it
-- could not be done after all.
function DanTraits_PracticeDone(player, corpse, kind)
    if not DanTraits_PracticeCan(player, corpse, kind) then return 0 end
    local tools = DanTraits_PracticeTools(player, kind)
    local s = spec(kind)
    local d = DanTraits_Data(player)
    local state = DanTraits_PracticeCorpse(corpse)
    marks(corpse)[kind] = true
    pcall(function()
        if tools.thread then
            tools.thread:UseAndSync()
        elseif tools.suture then
            tools.suture:Use()
        elseif tools.blade and ZombRand(s.blunt) == 0 then
            tools.blade:setCondition(tools.blade:getCondition() - 1)
        end
    end)
    -- the mood: worse for every practice already done today
    local done = today(d, "faDay", "faN")
    d.faN = done + 1
    local wear = 1 + FA.WEAR * done
    local stats = player:getStats()
    DanTraits_StatAdd(stats, CharacterStat.UNHAPPINESS, s.unhappy * wear)
    DanTraits_StatAdd(stats, CharacterStat.STRESS, s.stress * wear)
    -- Fear of Blood: panic, and a chance of fainting over the body (Seen It All eases it)
    if DanTraits_HasVanillaTrait(player, FA.FEAR) then
        DanTraits_StatAdd(stats, CharacterStat.PANIC, s.panic)
        local chance = tonumber(DanTraits_RunHooks("fearFaint", s.faint, player)) or s.faint
        if DanTraits_PassOut and DanTraits_Roll(chance) then DanTraits_PassOut(player, 1, "UI_DanTraits_FaintBlood") end
    end
    -- an old body turns the stomach
    local k = 1
    if state == "stale" then
        k = FA.STALE_K
        DanTraits_StatAdd(stats, CharacterStat.FOOD_SICKNESS, FA.STALE_SICK)
    elseif state == "rotten" then
        k = FA.ROTTEN_K
        DanTraits_StatAdd(stats, CharacterStat.FOOD_SICKNESS, FA.ROTTEN_SICK)
    end
    -- blood to the wrists, or the elbows
    if BloodBodyPartType then
        for _, part in ipairs(BLOOD_PARTS[kind] or {}) do
            pcall(function() player:addBlood(BloodBodyPartType[part], false, false, true) end)
        end
    end
    return s.xp * k
end

-- The handbook -------------------------------------------------------------------------------

function DanTraits_IsHandbook(item) return DanTraits_IsItem(item, FA.HANDBOOK) end

-- true, or false and the reason ("off", "illiterate", "enough": the day's sittings are done)
function DanTraits_StudyCan(player)
    if not on() then return false, "off" end
    if DanTraits_HasVanillaTrait(player, FA.ILLITERATE) then return false, "illiterate" end
    local d = DanTraits_Data(player)
    if today(d, "faStudyDay", "faStudyN") >= FA.STUDY.perDay then return false, "enough" end
    return true
end

-- a sitting is done: the cost, and the next combination learned. Returns the
-- experience (the action awards it) and the rule taught, if any.
function DanTraits_StudyDone(player)
    if not DanTraits_StudyCan(player) then return 0, nil end
    local d = DanTraits_Data(player)
    d.faStudyN = today(d, "faStudyDay", "faStudyN") + 1
    local s = FA.STUDY
    local stats = player:getStats()
    DanTraits_StatAdd(stats, CharacterStat.BOREDOM, s.boredom)
    DanTraits_StatAdd(stats, CharacterStat.UNHAPPINESS, s.unhappy)
    DanTraits_StatAdd(stats, CharacterStat.FATIGUE, s.fatigue)
    local rule = DanTraits_MedMixOn() and DanTraits_MedMixNextUnknown(player) or nil
    if rule then
        DanTraits_MedMixLearn(player, rule, true)
        DanTraits_NotifyGood(player, "UI_DanTraits_MedMixLearned_" .. rule)
    end
    return s.xp, rule
end
