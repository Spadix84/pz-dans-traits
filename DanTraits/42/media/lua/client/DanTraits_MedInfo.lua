-- Project Zomboid Vitality Project: what a character knows about a medicine,
-- on its tooltip and in the Medication window, by First Aid (2026-11-19).
--
-- The bottle's own tooltip is the label and nothing more: what it is, what it
-- treats, the dose, how many. Everything else is knowledge, drawn as lines
-- under it (DanShared_Tooltip), a short line each:
--   always       how it works, for a character who has the condition (their
--                own prescription) and for the medicines anyone uses (a
--                painkiller, a cold remedy);
--   First Aid 2  how it works, for everyone else; side effects and what too
--                many does;
--   First Aid 4  what it does to anyone who takes it (DanTraits_Meds.lua's
--                `taking`);
--   First Aid 6  what it does without the condition (`off`), a habit, and
--                that it should not be mixed with some other medicines;
--   First Aid 8  what it must not be mixed with, a line a rule
--                (DanTraits_MedMix.lua).
-- A rule the character knows another way (been through it, the handbook,
-- their own two prescriptions) shows whatever their First Aid, and when
-- taking this now would set a known rule off there is one more line in red.
-- That is what the character remembers. With the Pharmacist's Handbook at
-- hand (DanTraits_HandbookAtHand: on them and not in a bag, or within a
-- square) they look it up: every line shows, whatever their First Aid.
-- The lines about `taking`, `off` and a habit need sandbox MedOffLabel, the
-- mixing lines sandbox MedMix.
--
-- MI.DRUGS: drug id -> { any = { tone, text key suffix }, off = { tone, suffix },
-- habit = suffix, name = the item its name is read from }. Tones: good, mixed,
-- bad. The words are Tooltip_DanTraits_MedWorks_<id>, _MedRisk_<id>,
-- _MedAny_<suffix>, _MedOff_<suffix>, _MedHabit_<suffix>, _MedMix_<rule>;
-- a text is cut into lines at <br>.
--
-- The Medication window (DanTraits_HealthPanel.lua) asks DanTraits_MedInfoWindow
-- for the rest of its page: what is in the body and whether it is clashing,
-- the same lines for every medicine carried, and the combinations known.
-- The MedClash moodle says only that something is wrong; once a minute its
-- description is set to name the cause when the character can.
require "DanShared_Tooltip"
require "DanTraits"

local MI = {
    RISK_FA = 2,
    ANY_FA  = 4,
    OFF_FA  = 6,
    BOOK_FA = 10,     -- the handbook at hand reads as this
    COLOUR = {
        plain = { 0.82, 0.82, 0.82 },
        risk  = { 0.9, 0.72, 0.45 },
        good  = { 0.45, 0.85, 0.45 },
        mixed = { 0.9, 0.8, 0.45 },
        bad   = { 0.95, 0.55, 0.4 },
        clash = { 1, 0.35, 0.3 },
        head  = { 1, 1, 1 },
    },
    DRUGS = {
        beta           = { name = "Base.PillsBeta", any = { "good", "beta" } },
        anticonvulsant = { name = "DanTraits.Anticonvulsants", off = { "mixed", "anticonvulsant" } },
        metformin      = { name = "DanTraits.Metformin", off = { "mixed", "metformin" } },
        antidepressant = { name = "Base.PillsAntiDep", off = { "bad", "antidepressant" } },
        diazepam       = { name = "DanTraits.Diazepam", any = { "good", "diazepam" }, habit = "diazepam" },
        iron           = { name = "DanTraits.IronPills", off = { "good", "iron" } },
        prednisone     = { name = "DanTraits.Prednisone", any = { "good", "prednisone" }, off = { "bad", "prednisone" } },
        baclofen       = { name = "DanTraits.Baclofen", any = { "mixed", "baclofen" } },
        amantadine     = { name = "DanTraits.Amantadine", any = { "good", "amantadine" }, off = { "mixed", "amantadine" } },
        inhaler        = { name = "DanTraits.Inhaler", off = { "bad", "inhaler" } },
        nicotinegum    = { name = "DanTraits.NicotineGum", off = { "mixed", "nicotinegum" } },
        sumatriptan    = { name = "DanTraits.Sumatriptan", off = { "bad", "sumatriptan" } },
        nitroglycerin  = { name = "DanTraits.Nitroglycerin", off = { "bad", "nitroglycerin" } },
        allopurinol    = { name = "DanTraits.Allopurinol" },
        colchicine     = { name = "DanTraits.Colchicine", off = { "bad", "colchicine" } },
        levothyroxine  = { name = "DanTraits.Levothyroxine", off = { "mixed", "levothyroxine" } },
        antihistamine  = { name = "DanTraits.Antihistamines", any = { "good", "drowsy" } },
        bismuth        = { name = "DanTraits.BismuthLiquid" },
        dimenhydrinate = { name = "DanTraits.Dimenhydrinate", any = { "good", "drowsy" } },
        promethazine   = { name = "DanTraits.Promethazine", any = { "good", "drowsy" } },
        nightcold      = { name = "DanTraits.NightColdLiquid", any = { "good", "drowsy" } },
        daycold        = { name = "DanTraits.DayColdCapsules", any = { "mixed", "daycold" } },
        coughsyrup     = { name = "DanTraits.CoughSyrup" },
        painkillers    = { name = "Base.Pills" },
        sleepingtablets = { name = "Base.PillsSleepingTablets" },
        caffeinepills  = { name = "Base.PillsVitamins" },
        insulin        = { name = "DanTraits.InsulinPen", off = { "bad", "insulin" } },
        multivitamin   = { name = "DanTraits.Multivitamins" },
    },
}
DanTraits_MedInfoConst = MI
DanTraits_MedInfoDrugs = MI.DRUGS   -- tests

local function firstAid(player)
    local level = 0
    pcall(function() level = player:getPerkLevel(Perks.Doctor) or 0 end)
    return tonumber(level) or 0
end

-- the drug is prescribed for something this character has: the list's `needs`,
-- and the two the list does not carry (insulin is Diabetes's own, the gum Smoker's)
local function needs(player, id)
    if id == "insulin" then return DanTraits_IsDiabetic ~= nil and DanTraits_IsDiabetic(player) == true end
    if id == "nicotinegum" then
        return DanTraits_HasTrait(player, "smoker") or DanTraits_HasVanillaTrait(player, "base:smoker")
    end
    return DanTraits_MedNeeds ~= nil and DanTraits_MedNeeds(player, id) == true
end

-- a medicine anyone uses: nobody's prescription
local function general(id)
    if id == "insulin" or id == "nicotinegum" then return false end
    local drug = DanTraits_Drugs and DanTraits_Drugs[id]
    return drug ~= nil and drug.needs == nil
end

-- a text as tooltip lines, cut at <br>
local function add(out, text, tone)
    local c = MI.COLOUR[tone] or MI.COLOUR.plain
    text = tostring(text or "")
    local from = 1
    while true do
        local s, e = string.find(text, "<br>", from, true)
        local part = s and string.sub(text, from, s - 1) or string.sub(text, from)
        if part ~= "" then out[#out + 1] = { part, c[1], c[2], c[3] } end
        if not s then break end
        from = e + 1
    end
end

local function offLabelOn() return DanTraits_MedOffLabelOn ~= nil and DanTraits_MedOffLabelOn() end
local function mixOn() return DanTraits_MedMixOn ~= nil and DanTraits_MedMixOn() end

-- what this character knows about a drug, as lines; `live` adds the line
-- about taking it now (the tooltip, not the window's notes)
local function drugLines(player, id, live)
    local info = MI.DRUGS[id]
    if not info then return nil end
    local level = firstAid(player)
    if DanTraits_HandbookAtHand and DanTraits_HandbookAtHand(player) then level = MI.BOOK_FA end
    local mine = needs(player, id)
    local out = {}
    if mine or general(id) or level >= MI.RISK_FA then add(out, getText("Tooltip_DanTraits_MedWorks_" .. id), "plain") end
    if level >= MI.RISK_FA then add(out, getText("Tooltip_DanTraits_MedRisk_" .. id), "risk") end
    if offLabelOn() then
        if info.any and level >= MI.ANY_FA then add(out, getText("Tooltip_DanTraits_MedAny_" .. info.any[2]), info.any[1]) end
        if level >= MI.OFF_FA then
            if info.off and not mine then add(out, getText("Tooltip_DanTraits_MedOff_" .. info.off[2]), info.off[1]) end
            if info.habit then add(out, getText("Tooltip_DanTraits_MedHabit_" .. info.habit), "bad") end
        end
    end
    if mixOn() then
        local hint = false
        for _, rule in ipairs(DanTraits_MedMixRulesOf(id)) do
            local knows = DanTraits_MedMixKnows(player, rule)
            if knows >= 2 then
                add(out, getText("Tooltip_DanTraits_MedMix_" .. rule), "bad")
            elseif knows == 1 then
                hint = true
            end
        end
        if hint then add(out, getText("Tooltip_DanTraits_MedMixHint"), "bad") end
        if live then
            for _, rule in ipairs(DanTraits_MedMixWouldClash(player, id)) do
                if DanTraits_MedMixKnows(player, rule) >= 2 then
                    add(out, getText(rule == "load" and "Tooltip_DanTraits_MedMixLoadNow" or "Tooltip_DanTraits_MedMixNow"), "clash")
                    break
                end
            end
        end
    end
    return #out > 0 and out or nil
end

function DanTraits_MedInfoLines(player, item)
    if not player or not item or not DanTraits_DrugOfItem then return nil end
    local kind
    pcall(function() kind = item:getType() end)
    local id = kind and DanTraits_DrugOfItem(kind)
    if not id then return nil end
    return drugLines(player, id, true)
end

-- The Medication window -------------------------------------------------------------------

local function nameOf(id)
    local info = MI.DRUGS[id]
    local name = nil
    if info and info.name then pcall(function() name = getItemNameFromFullType(info.name) end) end
    return name or id
end

local function sortedIds(set)
    local ids = {}
    for id in pairs(set) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

-- the drugs among what the character carries, bags included
local function carried(player)
    local set = {}
    pcall(function()
        local found = player:getInventory():getAllEvalRecurse(function(item)
            return DanTraits_DrugOfItem(item:getType()) ~= nil
        end)
        for i = 0, found:size() - 1 do set[DanTraits_DrugOfItem(found:get(i):getType())] = true end
    end)
    return set
end

-- the rest of the window's page: { text, colour, indent (0, 1, 2) }
function DanTraits_MedInfoWindow(player)
    local out = {}
    if not player or not DanTraits_Drugs then return out end
    local C = MI.COLOUR
    local function line(text, colour, indent) out[#out + 1] = { text, colour, indent or 0 } end
    -- in the body now, and whether it is sitting badly
    local inBody = {}
    for id in pairs(DanTraits_Drugs) do
        if MI.DRUGS[id] and DanTraits_MedInSystem(player, id) then inBody[id] = true end
    end
    local ids = sortedIds(inBody)
    local running = mixOn() and DanTraits_MedMixRunning(player) or {}
    if #ids > 0 or #running > 0 then
        line(getText("UI_DanTraits_health_MedInBody"), C.head)
        for _, id in ipairs(ids) do line(nameOf(id), C.plain, 1) end
        local vague = false
        for _, r in ipairs(running) do
            if r.known then line(getText("UI_DanTraits_health_MedMix_" .. r.id), C.clash, 1) else vague = true end
        end
        if vague then line(getText("UI_DanTraits_health_MedMixVague"), C.clash, 1) end
    end
    -- what the character knows about what they carry
    local notes = sortedIds(carried(player))
    if #notes > 0 then
        line(getText("UI_DanTraits_health_MedNotes"), C.head)
        for _, id in ipairs(notes) do
            line(nameOf(id), C.head, 1)
            local lines = drugLines(player, id, false)
            if lines then
                for _, l in ipairs(lines) do line(l[1], { l[2], l[3], l[4] }, 2) end
            else
                line(getText("UI_DanTraits_health_MedNoNotes"), C.plain, 2)
            end
        end
    end
    -- the combinations known in full
    if mixOn() then
        local first = true
        for _, rule in ipairs(DanTraits_MedMixConst.ORDER) do
            if DanTraits_MedMixKnows(player, rule) >= 2 then
                if first then line(getText("UI_DanTraits_health_MedMixKnown"), C.head) first = false end
                line(getText("UI_DanTraits_health_MedMix_" .. rule), C.plain, 1)
            end
        end
    end
    return out
end

-- The moodle's words ----------------------------------------------------------------------

-- once a minute: the MedClash moodle's description names the cause when the character can
local function updateMoodleText()
    if not MF or not MF.getMoodle or not DanTraits_MedMixMoodle then return end
    for playerNum = 0, 3 do
        local player = getSpecificPlayer(playerNum)
        local d = player and player:getModData().DanTraits
        if d and d.medMix then
            pcall(function()
                local level, rule = DanTraits_MedMixMoodle(player, d)
                if level <= 0 or not rule then return end
                local moodle = MF.getMoodle("MedClash", playerNum)
                if not moodle then return end
                local known = DanTraits_MedMixCanName(player, rule)
                moodle:setDescription(2, level, getText(known and ("UI_DanTraits_health_MedMix_" .. rule)
                    or ("Moodles_MedClash_Bad_desc_lvl" .. level)))
            end)
        end
    end
end
DanTraits_MedInfoMoodleText = updateMoodleText

if Events and Events.EveryOneMinute then Events.EveryOneMinute.Add(updateMoodleText) end

DanShared_Tooltip.add("medinfo", 24, DanTraits_MedInfoLines)
