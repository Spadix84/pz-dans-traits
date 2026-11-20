-- Project Zomboid Vitality Project: insulin on a food's or a drink's tooltip.
-- A Type 1 character with First Aid 3 or more, or who has read Living With
-- Type 1, sees under a food's tooltip (or a sugary drink's: the whole bottle,
-- carton or mug) how fast its sugar hits and how many
-- insulin doses cover it (DanTraits_DiaFoodLines in DanTraits_Diabetes.lua
-- decides the words). A glucose meter's tooltip gets its last reading the
-- same way, with the advice it gave then (DanTraits_DiaMeterLines).
--
-- The lines are a source of the shared strip under the tooltip
-- (DanShared_Tooltip), in the meter-blue of the mod's diabetes items. Until
-- 2026-11-19 this file drew a strip of its own in the same place, which
-- painted over the shared one whenever both had something to say (a food's
-- cooking and nourishment lines, a meter's battery). The strip keeps the
-- lines for a quarter of a second, which is what the top tier's four-hour
-- forecast (DanTraits_DiaParts) needs: render is every frame.
require "DanShared_Tooltip"
require "DanTraits"

local BLUE = { 0.55, 0.8, 1 }

function DanTraits_InsulinInfoLines(player, item)
    if not player or not item or not DanTraits_DiaFoodLines then return nil end
    local lines = DanTraits_DiaFoodLines(player, item)
    if not lines and DanTraits_DiaMeterLines then lines = DanTraits_DiaMeterLines(item) end
    if not lines or #lines == 0 then return nil end
    local out = {}
    for i, text in ipairs(lines) do out[i] = { text, BLUE[1], BLUE[2], BLUE[3] } end
    return out
end

DanShared_Tooltip.add("insulin", 26, DanTraits_InsulinInfoLines)
