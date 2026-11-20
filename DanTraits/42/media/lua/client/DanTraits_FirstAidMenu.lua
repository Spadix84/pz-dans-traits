-- Training First Aid, in the menus (DanTraits_FirstAid.lua):
--   right-click a corpse    First Aid Practice > Practise Stitching / Dissect,
--                           each greyed with the reason when it cannot be done
--                           (no tools, already done on this body, a skeleton);
--   right-click the         Study (First Aid), greyed once the day's sittings
--   Pharmacist's Handbook   are done or for an Illiterate character.
-- The corpse is the one vanilla's own menu picked (ISWorldObjectContextMenu's
-- fetchVars.body, set before the event fires). Animal carcasses get nothing.
require "DanTraits"
require "TimedActions/ISVitalityPracticeAction"
require "TimedActions/ISVitalityStudyAction"

local M = {}
DanTraits_FirstAidMenu = M

local RED = " <RGB:1,0.35,0.3> "

local function tip(option, text)
    local tooltip = ISInventoryPaneContextMenu.addToolTip()
    tooltip.description = text
    option.toolTip = tooltip
end

function M.onPractice(playerObj, corpse, kind)
    local tools = DanTraits_PracticeTools(playerObj, kind)
    if not tools then return end
    if not luautils.walkAdj(playerObj, corpse:getSquare()) then return end
    for _, item in pairs(tools) do ISInventoryPaneContextMenu.transferIfNeeded(playerObj, item) end
    ISTimedActionQueue.add(ISVitalityPracticeAction:new(playerObj, corpse, kind))
end

function M.onWorldMenu(playerNum, context, worldobjects, test)
    if test or not DanTraits_PracticeOn or not DanTraits_PracticeOn() then return end
    local corpse = ISWorldObjectContextMenu.fetchVars and ISWorldObjectContextMenu.fetchVars.body
    if not corpse then return end
    local playerObj = getSpecificPlayer(playerNum)
    if not playerObj or playerObj:getVehicle() then return end
    local state, why = DanTraits_PracticeCorpse(corpse)
    if not state and why ~= "skeleton" then return end
    local parent = context:addOption(getText("ContextMenu_DanTraits_Practice"), worldobjects, nil)
    local sub = ISContextMenu:getNew(context)
    context:addSubMenu(parent, sub)
    for _, kind in ipairs({ "stitch", "dissect" }) do
        local can, reason = DanTraits_PracticeCan(playerObj, corpse, kind)
        local option = sub:addOption(getText("ContextMenu_DanTraits_Practice_" .. kind), playerObj, M.onPractice, corpse, kind)
        local text = getText("Tooltip_DanTraits_Practice_" .. kind)
        if state and state ~= "fresh" then text = text .. " <LINE> " .. getText("Tooltip_DanTraits_Practice_" .. state) end
        if not can then
            option.notAvailable = true
            text = text .. " <LINE> " .. RED .. getText("Tooltip_DanTraits_PracticeNo_" .. tostring(reason))
        end
        tip(option, text)
    end
end

function M.onStudy(playerObj, item)
    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, item)
    ISTimedActionQueue.add(ISVitalityStudyAction:new(playerObj, item))
end

function M.onInventoryMenu(playerNum, context, items)
    if not DanTraits_PracticeOn or not DanTraits_PracticeOn() then return end
    local playerObj = getSpecificPlayer(playerNum)
    if not playerObj then return end
    local book = nil
    for _, entry in ipairs(items) do
        local item = entry
        if not instanceof(entry, "InventoryItem") then item = entry.items[1] end
        if DanTraits_IsHandbook(item) then book = item break end
    end
    if not book then return end
    local can, reason = DanTraits_StudyCan(playerObj)
    local option = context:addOption(getText("ContextMenu_DanTraits_Study"), playerObj, M.onStudy, book)
    option.itemForTexture = book
    local text = getText("Tooltip_DanTraits_Study")
    if not can then
        option.notAvailable = true
        text = text .. " <LINE> " .. RED .. getText("Tooltip_DanTraits_StudyNo_" .. tostring(reason))
    end
    tip(option, text)
end

Events.OnFillWorldObjectContextMenu.Add(M.onWorldMenu)
Events.OnFillInventoryObjectContextMenu.Add(M.onInventoryMenu)
