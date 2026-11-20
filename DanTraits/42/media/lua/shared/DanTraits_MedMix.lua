-- Project Zomboid Vitality Project: medicines that do not mix (2026-11-19).
--
-- What stops a character from swallowing every pill that does some good:
-- some of them clash. The shared medication list (DanTraits_Meds.lua) tags
-- each drug with the families it belongs to (`class`); the rules here are over
-- those families, so a new drug joins them by its tag. Three things outside
-- the list count too: alcohol (from the Drunk moodle's second level), an
-- adrenaline shot's rush, and insulin on board.
--
-- The rules (MX.RULES; MX.ORDER is the order they are taught in):
--   sedation   stack   sedatives add up. Score 2: heavy, clumsy, hard to wake;
--                      3: blackouts and the breathing slows (health); 4: it can kill
--   racing     stack   stimulants add up. 2: wired, shaky, the heart strained;
--                      3: a chance a minute of a heart attack, for anyone
--   pressure   stack   things that drop the blood pressure. 2: fainting; 3: worse
--   serotonin  pair    an antidepressant with a triptan or dextromethorphan:
--                      fever, shaking, on edge
--   stomach    pair    a steroid with a painkiller, bismuth or drink: a sick
--                      stomach that bleeds (blood volume, DanTraits_Blood.lua)
--   metformin  pair    metformin with drink: sick and exhausted
--   airway     quiet   a beta blocker halves what an inhaler does
--   masked     quiet   a beta blocker hides the first warning signs of a low
--                      blood sugar (the meter still reads true)
--   absorb     dose    iron within four hours of levothyroxine: a quarter of
--                      the levothyroxine gets in
--   load       load    more than MX.LOAD.free medicines in the body at once
--                      that are not your own prescriptions: over days, a sick
--                      stomach, tired, stamina slow (the liver)
--
-- A stack sums the weights of everything present in its class against the
-- rule's `at` steps, and holds only with a medicine among them (drink alone,
-- however much, is not a clash). A drug the character needs counts half (classOwn; a body
-- used to it), levothyroxine by how far it has pushed a healthy body
-- (classByOff). A pair runs when something from each side is in; where the
-- rule is ownExempt it does not run for a character who needs both (prescribed
-- together). Alcohol counts double as a sedative at the Drunk moodle's top.
--
-- A rule that runs has a strength k (0..1): it climbs over rampH while the
-- rule holds and falls as slowly after, and scales everything the stage does.
-- Effects use the list's words (fatigue, stress, sick, faint; the factors and
-- sums through DanTraits_MedFactor / DanTraits_MedSum, so MedsOff's hooks carry
-- them) and four of this file's own:
--   health  general health off a minute      attack  chance a minute of a heart attack
--   bleed   blood volume off a minute        fever   a fever (DanTraits_Fever.lua's source "medmix")
-- heart = true strains the heart as an overdose does (DanTraits_MedHeartStrain).
--
-- Knowledge (DanTraits_MedMixKnows: 0 nothing, 1 "should not be mixed", 2 the
-- rule in full): First Aid 6 gives 1 and First Aid 8 gives 2; a rule the
-- character has been through (it ran to half strength or more, then cleared)
-- is known for good, with MX.LEARN_XP First Aid experience the first time;
-- the Pharmacist's Handbook teaches them one at a time (DanTraits_FirstAid.lua);
-- and a character with both conditions an `owners` rule is about knows it
-- from the start. Until the cause is known the moodle (MedClash) only says
-- that something is wrong; First Aid 3 names it once it is running.
-- That is memory (DanTraits_MedMixRemembers). With the Pharmacist's Handbook
-- at hand (DanTraits_HandbookAtHand, DanTraits_FirstAid.lua) every rule reads
-- 2 while it is there: looked up, not learned.
--
-- Sandbox MedMix off: nothing here runs.
-- Mod data: medMix[rule] = { k, stage, peak, told }, medKnown[rule] = true,
-- medMixAttackH (world hours: no second heart attack before).
-- Console: medmix | medmix learn <rule> | medmix forget
require "DanTraits"
require "DanTraits_Meds"
require "DanTraits_Fever"

local notify = DanTraits_Notify
local hoursNow = DanTraits_WorldHours

local MX = {
    HINT_FA    = 6,      -- First Aid: "should not be mixed" from here
    FULL_FA    = 8,      -- ...and every rule in full from here
    NAME_FA    = 3,      -- a combination that is running is named from here
    SHOW_AT    = 0.25,   -- a rule shows (the moodle, the notice) from this strength
    LEARN_AT   = 0.5,    -- been through it: the rule peaked at this or more
    LEARN_XP   = 15,     -- First Aid experience for a rule learned the hard way
    ATTACK_GAP = 24,     -- hours before stimulants can bring on another heart attack
    DRUNK_FROM = 2,      -- the Drunk moodle level alcohol counts from
    DRUNK_DEEP = 4,      -- ...and counts double as a sedative from
    ORDER = { "sedation", "racing", "pressure", "serotonin", "stomach", "metformin", "airway", "masked", "absorb", "load" },
    RULES = {
        sedation = { kind = "stack", class = "sedative", at = { 2, 3, 4 }, rampH = 0.5, stages = {
            { sev = 1, fatigue = 0.0006, steady = -0.15, sleepWake = 0.5 },
            { sev = 2, fatigue = 0.0012, steady = -0.3, sleepWake = 0.15, faint = 0.01, health = 0.02 },
            { sev = 3, fatigue = 0.002, steady = -0.45, sleepWake = 0, faint = 0.05, health = 0.15 },
        } },
        racing = { kind = "stack", class = "stimulant", at = { 2, 3 }, rampH = 0.5, stages = {
            { sev = 1, stress = 0.001, panicRise = 1.3, steady = -0.15, sleepWake = 1.5, heart = true },
            { sev = 3, stress = 0.002, panicRise = 1.6, steady = -0.3, sleepWake = 2, heart = true, attack = 0.001 },
        } },
        pressure = { kind = "stack", class = "pressure", at = { 2, 3 }, rampH = 0.25, stages = {
            { sev = 1, faint = 0.006, fatigue = 0.0004 },
            { sev = 2, faint = 0.03, fatigue = 0.0008 },
        } },
        serotonin = { kind = "pair", a = { "ssri" }, b = { "serotonin" }, ownExempt = true, rampH = 2, stages = {
            { sev = 2, fever = 0.6, stress = 0.0015, steady = -0.25, panicRise = 1.3 },
        } },
        stomach = { kind = "pair", a = { "steroid" }, b = { "nsaid", "drink" }, rampH = 2, stages = {
            { sev = 2, sick = 40, bleed = 0.0005 },
        } },
        metformin = { kind = "pair", a = { "biguanide" }, b = { "drink" }, rampH = 1, stages = {
            { sev = 1, sick = 45, fatigue = 0.0008 },
        } },
        airway = { kind = "quiet", a = { "betablock" }, b = { "bronchodilator" }, ownExempt = true, relief = 0.5 },
        masked = { kind = "quiet", a = { "betablock" }, b = { "insulin" }, ownExempt = true, learnLow = 2 },
        absorb = { kind = "absorb", blocker = "iron", drug = "levothyroxine", withinH = 4, keep = 0.25,
                   owners = { { "anemia" }, { "thyroid" } } },
        load = { kind = "load", free = 3, days = 2, fadeDays = 2, tiers = { 0.15, 0.5, 0.85 },
                 fx = { fatigue = 0.0005, regen = 0.8 }, sick = { 20, 50 } },
    },
}
DanTraits_MedMixConst = MX

local function mixOn() return DanTraits_SandboxOn("MedMix") end
DanTraits_MedMixOn = mixOn

local function firstAid(player)
    local level = 0
    pcall(function() level = player:getPerkLevel(Perks.Doctor) or 0 end)
    return tonumber(level) or 0
end
DanTraits_FirstAidLevel = firstAid

-- First Aid experience from the minute drivers (a timed action uses the game's addXp)
local function giveXp(player, amount)
    pcall(function() player:getXp():AddXP(Perks.Doctor, amount) end)
end
DanTraits_FirstAidXp = giveXp

-- What is in the body ---------------------------------------------------------------

local function insulinOnBoard(d)
    local doses = 0
    for _, shot in ipairs(d.diaInsulin or {}) do doses = doses + (shot.dose or 0) end
    return doses > 0
end

-- the things outside the list: name -> fn(player, d) -> classes or nil, own
local OTHERS = {
    alcohol = function(player)
        local level = DanTraits_MoodleLevel(player, "DRUNK", CharacterStat.INTOXICATION, DanTraits_DRUNK_LEVELS)
        if level < MX.DRUNK_FROM then return nil end
        return { sedative = level >= MX.DRUNK_DEEP and 2 or 1, pressure = 1, drink = 1 }
    end,
    adrenaline = function(player)
        if DanTraits_AdrenalineRush and DanTraits_AdrenalineRush(player) then return { stimulant = 1 } end
        return nil
    end,
    insulin = function(player, d)
        if not insulinOnBoard(d) then return nil end
        return { insulin = 1 }, DanTraits_IsDiabetic ~= nil and DanTraits_IsDiabetic(player) == true
    end,
}
local OTHER_ORDER = { "alcohol", "adrenaline", "insulin" }

-- everything present: { id, classes, own, drug (nil for the others), off }. `extra`
-- (a drug id, or "insulin") is counted as if it had just been taken: the tooltip's question.
local function present(player, d, extra)
    local list = {}
    local function addDrug(id)
        local drug = DanTraits_Drugs[id]
        if not drug then return end
        local s = d.meds and d.meds[id]
        list[#list + 1] = { id = id, drug = drug, classes = drug.class or {}, own = DanTraits_MedNeeds(player, id),
                            off = s and s.off or 0 }
    end
    for id in pairs(d.meds or {}) do
        if id ~= extra and DanTraits_MedInBody(player, id) then addDrug(id) end
    end
    if extra and extra ~= "insulin" and DanTraits_Drugs[extra] then addDrug(extra) end   -- insulin is one of the others, below
    for _, name in ipairs(OTHER_ORDER) do
        local classes, own = OTHERS[name](player, d)
        if not classes and extra == name and name == "insulin" then
            classes, own = { insulin = 1 }, DanTraits_IsDiabetic ~= nil and DanTraits_IsDiabetic(player) == true
        end
        if classes then list[#list + 1] = { id = name, classes = classes, own = own == true } end
    end
    return list
end

-- what an entry weighs in a stack
local function weightOf(entry, class)
    local w = entry.classes[class]
    if not w then return 0 end
    local drug = entry.drug
    if drug then
        if drug.classByOff then return entry.own and 0 or w * (entry.off or 0) end
        if entry.own then return w * (drug.classOwn or 0.5) end
    end
    return w
end

local function hasAny(entry, classes)
    for _, class in ipairs(classes) do
        if entry.classes[class] then return true end
    end
    return false
end

-- a pair (or a quiet rule): something from each side, and not both the character's own where that excuses it
local function pairHolds(rule, list)
    for _, x in ipairs(list) do
        if hasAny(x, rule.a) then
            for _, y in ipairs(list) do
                if y ~= x and hasAny(y, rule.b) and not (rule.ownExempt and x.own and y.own) then return true end
            end
        end
    end
    return false
end

-- the medicines that count towards the load: in the body, not the character's own, not excused
local function loadCount(list)
    local n = 0
    for _, entry in ipairs(list) do
        if entry.drug and not entry.own and not entry.drug.noLoad then n = n + 1 end
    end
    return n
end

-- the stage each rule is at for what is present (0: not holding); the load answers how many over
local function stagesOf(list)
    local out = {}
    for _, id in ipairs(MX.ORDER) do
        local rule = MX.RULES[id]
        local stage = 0
        if rule.kind == "stack" then
            -- a medicine has to be part of it: drink or a shot on their own are not a
            -- clash (very drunk alone scores 2 as a sedative; that is the Drunk moodle's)
            local score, med = 0, false
            for _, entry in ipairs(list) do
                local w = weightOf(entry, rule.class)
                score = score + w
                if w > 0 and entry.drug then med = true end
            end
            if med then
                for i, at in ipairs(rule.at) do if score >= at then stage = i end end
            end
        elseif rule.kind == "pair" or rule.kind == "quiet" then
            stage = pairHolds(rule, list) and 1 or 0
        elseif rule.kind == "load" then
            stage = math.max(0, loadCount(list) - rule.free)
        end
        out[id] = stage
    end
    return out
end
DanTraits_MedMixStages = function(player, extra)   -- tests, the console
    return stagesOf(present(player, DanTraits_Data(player), extra))
end

-- Knowledge ---------------------------------------------------------------------------

local function ownsAll(player, owners)
    for _, side in ipairs(owners) do
        local has = false
        for _, key in ipairs(side) do if DanTraits_HasTrait(player, key) then has = true end end
        if not has then return false end
    end
    return true
end

-- what the character has in their head: 0 nothing, 1 "should not be mixed", 2 the rule in full
local function remembers(player, id)
    local rule = MX.RULES[id]
    if not rule or not player then return 0 end
    local d = player:getModData().DanTraits
    if d and d.medKnown and d.medKnown[id] then return 2 end
    if rule.owners and ownsAll(player, rule.owners) then return 2 end
    local level = firstAid(player)
    if level >= MX.FULL_FA then return 2 end
    if level >= MX.HINT_FA then return 1 end
    return 0
end
DanTraits_MedMixRemembers = remembers

-- ...and what they can say right now: that, or the handbook open beside them
function DanTraits_MedMixKnows(player, id)
    local known = remembers(player, id)
    if known < 2 and MX.RULES[id] and player and DanTraits_HandbookAtHand and DanTraits_HandbookAtHand(player) then
        return 2
    end
    return known
end

-- the character can put a name to a combination that is running
local function canName(player, id)
    return DanTraits_MedMixKnows(player, id) >= 2 or firstAid(player) >= MX.NAME_FA
end
DanTraits_MedMixCanName = canName

-- learned for good (the hard way, or from the handbook); true when it was news
function DanTraits_MedMixLearn(player, id, quiet)
    if not MX.RULES[id] or not player then return false end
    local d = DanTraits_Data(player)
    d.medKnown = d.medKnown or {}
    if d.medKnown[id] then return false end
    local news = remembers(player, id) < 2   -- the handbook beside them is not knowing it
    d.medKnown[id] = true
    if news and not quiet then
        DanTraits_NotifyGood(player, "UI_DanTraits_MedMixLearned_" .. id)
        giveXp(player, MX.LEARN_XP)
    end
    return news
end

-- the handbook: the next rule this character does not yet know for good, or nil
function DanTraits_MedMixNextUnknown(player)
    local d = DanTraits_Data(player)
    for _, id in ipairs(MX.ORDER) do
        if not (d.medKnown and d.medKnown[id]) then return id end
    end
    return nil
end

-- the rules a drug (or "insulin") has a part in, in teaching order; the load is nobody's
local rulesOf = {}
function DanTraits_MedMixRulesOf(id)
    if rulesOf[id] then return rulesOf[id] end
    local classes = id == "insulin" and { insulin = 1 } or ((DanTraits_Drugs[id] or {}).class or {})
    local entry = { classes = classes }
    local out = {}
    for _, name in ipairs(MX.ORDER) do
        local rule = MX.RULES[name]
        if rule.kind == "stack" then
            if classes[rule.class] then out[#out + 1] = name end
        elseif rule.kind == "pair" or rule.kind == "quiet" then
            if hasAny(entry, rule.a) or hasAny(entry, rule.b) then out[#out + 1] = name end
        elseif rule.kind == "absorb" then
            if id == rule.blocker or id == rule.drug then out[#out + 1] = name end
        end
    end
    rulesOf[id] = out
    return out
end

-- taking this now would start a rule, or push one a stage on: the rule ids, in order
function DanTraits_MedMixWouldClash(player, id)
    local out = {}
    if not player or not mixOn() then return out end
    local d = DanTraits_Data(player)
    local now, after = stagesOf(present(player, d)), stagesOf(present(player, d, id))
    for _, name in ipairs(MX.ORDER) do
        local rule = MX.RULES[name]
        if rule.kind == "absorb" then
            local other = (id == rule.drug and rule.blocker) or (id == rule.blocker and rule.drug) or nil
            local since = other and DanTraits_MedSince(player, other)
            if since and since < rule.withinH then out[#out + 1] = name end
        elseif (after[name] or 0) > (now[name] or 0) then
            out[#out + 1] = name
        end
    end
    return out
end

-- The rules that run ------------------------------------------------------------------

local function stageFx(rule, s)
    if rule.kind == "load" then return rule.fx end
    return rule.stages[math.max(1, math.min(#rule.stages, s.stage or 1))]
end

-- how bad a running rule is, 0..3, once it shows
local function severity(rule, s)
    if rule.kind == "load" then return DanTraits_TierOf(s.k, rule.tiers) end
    if (s.k or 0) < MX.SHOW_AT then return 0 end
    return stageFx(rule, s).sev or 1
end

-- the factor and sum words of every running rule, for DanTraits_Meds.lua's eachWord
function DanTraits_MedMixEach(player, d, word, fn)
    if not mixOn() then return end
    for id, s in pairs(d.medMix) do
        local rule = MX.RULES[id]
        if rule and (s.k or 0) > 0 then
            local value = stageFx(rule, s)[word]
            if type(value) == "number" then fn(value, s.k) end
        end
    end
end

function DanTraits_MedMixHeart(player, d)
    if not d or not d.medMix or not mixOn() then return false end
    for id, s in pairs(d.medMix) do
        local rule = MX.RULES[id]
        if rule and rule.kind ~= "load" and (s.k or 0) >= MX.SHOW_AT and stageFx(rule, s).heart then return true end
    end
    return false
end

-- the moodle: the worst running rule's severity, and which rule that is
function DanTraits_MedMixMoodle(player, d)
    if not d or not d.medMix or not mixOn() then return 0, nil end
    local worst, which = 0, nil
    for _, id in ipairs(MX.ORDER) do
        local s = d.medMix[id]
        if s then
            local sev = severity(MX.RULES[id], s)
            if sev > worst then worst, which = sev, id end
        end
    end
    return worst, which
end

-- every running rule that shows, in order: { id, severity, known (the cause can be named) }
function DanTraits_MedMixRunning(player)
    local out = {}
    local d = player and player:getModData().DanTraits
    if not d or not d.medMix or not mixOn() then return out end
    for _, id in ipairs(MX.ORDER) do
        local s = d.medMix[id]
        local sev = s and severity(MX.RULES[id], s) or 0
        if sev > 0 then out[#out + 1] = { id = id, severity = sev, known = canName(player, id) } end
    end
    return out
end

local function sumOf(d, word)
    local total = 0
    for id, s in pairs(d.medMix or {}) do
        local rule = MX.RULES[id]
        if rule and rule.kind ~= "load" and (s.k or 0) > 0 then
            total = total + (stageFx(rule, s)[word] or 0) * s.k
        end
    end
    return total
end

-- one rule, one minute: the strength moves, the stage's effects land, the notices go out
local function step(player, d, id, rule, stage)
    local s = d.medMix and d.medMix[id]
    if stage <= 0 and not s then return end
    d.medMix = d.medMix or {}
    s = s or { k = 0 }
    d.medMix[id] = s
    if rule.kind == "load" then
        local up = stage / (rule.days * 1440)
        s.k = math.max(0, math.min(1, s.k + (stage > 0 and up or -1 / (rule.fadeDays * 1440))))
    else
        local rate = 1 / (rule.rampH * 60)
        if stage > 0 then s.stage = stage end
        s.k = math.max(0, math.min(1, s.k + (stage > 0 and rate or -rate)))
    end
    s.peak = math.max(s.peak or 0, s.k)
    if s.k <= 0 then
        -- over: what the character went through, they know from now on
        d.medMix[id] = nil
        if (s.peak or 0) >= MX.LEARN_AT then DanTraits_MedMixLearn(player, id) end
        return
    end
    local fx = stageFx(rule, s)
    DanTraits_MedApplyFx(player, d, fx, true, s.k)
    if rule.kind == "load" then
        local floor = rule.sick[1] + (rule.sick[2] - rule.sick[1]) * s.k
        if s.k >= rule.tiers[1] then pcall(function() DanTraits_FloorUp(player:getStats(), CharacterStat.FOOD_SICKNESS, floor, 1) end) end
    end
    if fx.health then pcall(function() player:getBodyDamage():ReduceGeneralHealth(fx.health * s.k) end) end
    if fx.attack and DanTraits_HeartAttack and hoursNow() >= (d.medMixAttackH or 0) and DanTraits_Roll(fx.attack * s.k) then
        d.medMixAttackH = hoursNow() + MX.ATTACK_GAP
        DanTraits_HeartAttack(player)
    end
    -- the first time it shows: named when the character can name it
    if not s.told and severity(rule, s) > 0 then
        s.told = true
        notify(player, canName(player, id) and ("UI_DanTraits_MedMixOn_" .. id) or "UI_DanTraits_MedMixOnVague")
        if DanTraits_FrameWake then DanTraits_FrameWake(player) end   -- panic's pipeline reads the factors on the frames
    end
end

local function updateMixMinute(player, d)
    if not mixOn() then d.medMix = nil return end
    if not d.meds and not d.medMix then return end
    local stages = stagesOf(present(player, d))
    for _, id in ipairs(MX.ORDER) do
        local rule = MX.RULES[id]
        if rule.stages or rule.kind == "load" then step(player, d, id, rule, stages[id] or 0) end
    end
    if d.medMix then
        local any = false
        for _ in pairs(d.medMix) do any = true break end
        if not any then d.medMix = nil end
    end
end

-- The seams -----------------------------------------------------------------------------

-- a stomach bleed: blood volume a minute (DanTraits_Blood.lua)
DanTraits_AddHook("bloodInternal", function(loss, player, d)
    if not d or not d.medMix or not mixOn() then return nil end
    local bleed = sumOf(d, "bleed")
    if bleed <= 0 then return nil end
    return (tonumber(loss) or 0) + bleed
end)

-- the fever of a serotonin reaction, one more source for DanTraits_Fever.lua
if DanTraits_FeverSource then
    DanTraits_FeverSource("medmix", function(player, d)
        if not d or not d.medMix or not mixOn() then return 0 end
        return sumOf(d, "fever")
    end)
end

local function quietHolds(player, d, id)
    if not mixOn() or not d then return false end
    return pairHolds(MX.RULES[id], present(player, d))
end

-- a beta blocker works against an inhaler: a puff opens the airway half as far
DanTraits_AddHook("inhalerRelief", function(relief, player)
    local d = player and player:getModData().DanTraits
    if not quietHolds(player, d, "airway") then return nil end
    notify(player, "UI_DanTraits_MedMixAirway")
    DanTraits_MedMixLearn(player, "airway")
    return relief * MX.RULES.airway.relief
end)

-- ...and hides the first warning signs of a low blood sugar
DanTraits_AddHook("diaLowFelt", function(low, player, d)
    if not quietHolds(player, d, "masked") then return nil end
    if low >= MX.RULES.masked.learnLow then DanTraits_MedMixLearn(player, "masked") end
    return low - 1
end)

-- iron in the gut blocks levothyroxine, whichever went down first
DanTraits_AddHook("medDose", function(amount, player, id, d)
    if not mixOn() then return nil end
    local rule = MX.RULES.absorb
    if id == rule.drug then
        local since = DanTraits_MedSince(player, rule.blocker)
        if since and since < rule.withinH then return amount * rule.keep end
    elseif id == rule.blocker then
        local s = d and d.meds and d.meds[rule.drug]
        if s and s.lastH and s.dose and not s.blocked and hoursNow() - s.lastH < rule.withinH then
            -- most of the last dose never gets in: what it had added, as it stands now
            local half = DanTraits_Drugs[rule.drug].halfH
            local lose = s.dose * (1 - rule.keep) * 0.5 ^ ((hoursNow() - s.lastH) / half)
            s.lvl = math.max(0, (s.lvl or 0) - lose)
            s.blocked = true
        end
    end
    return nil
end)

-- Console ---------------------------------------------------------------------------------
DanTraits_ExtraCommands = DanTraits_ExtraCommands or {}
DanTraits_ExtraCommands.medmix = function(player, args)
    local d = DanTraits_Data(player)
    if args[1] == "learn" and MX.RULES[args[2] or ""] then
        DanTraits_MedMixLearn(player, args[2], true)
        return args[2] .. " known"
    end
    if args[1] == "forget" then d.medKnown = nil return "combinations forgotten" end
    local out = {}
    local stages = stagesOf(present(player, d))
    for _, id in ipairs(MX.ORDER) do
        local s = d.medMix and d.medMix[id]
        if s or (stages[id] or 0) > 0 then
            out[#out + 1] = string.format("%s stage %d k %.2f", id, stages[id] or 0, s and s.k or 0)
        end
    end
    if #out == 0 then return "no combination running (medmix learn <rule> | medmix forget)" end
    return table.concat(out, ", ")
end

DanTraits_Every("minute", "MedMix", updateMixMinute, 32)
