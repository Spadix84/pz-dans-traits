-- Project Zomboid Vitality Project: what a food counts as, on its tooltip.
--
-- Nourishment (DanTraits_Nourishment.lua) scores a week of eating by the
-- kinds of food in it. A food's tooltip gets one line saying which kinds it
-- is ("Counts as: vegetables, meat"; a dish by what went into it), so a
-- character can tell what a tin or a stew will do for them. Food that counts
-- as nothing (sweets, crisps, seasoning, rotten food) gets no line. Sandbox
-- Nourishment off: no lines.
require "DanShared_Tooltip"
require "DanTraits"

local GREY = { 0.75, 0.82, 0.7 }

function DanTraits_NourishInfoLines(player, item)
    if not player or not item or not DanTraits_NourishOn or not DanTraits_NourishOn() then return nil end
    if not instanceof(item, "Food") then return nil end
    local kinds = DanTraits_FoodKinds(item)
    local names = {}
    for _, kind in ipairs(DanTraits_FOOD_KINDS) do
        if kinds[kind] then names[#names + 1] = getText("Tooltip_DanTraits_NuKind_" .. kind) end
    end
    if #names == 0 then return nil end
    return { { getText("Tooltip_DanTraits_NuCounts", table.concat(names, ", ")), GREY[1], GREY[2], GREY[3] } }
end

DanShared_Tooltip.add("nourish", 27, DanTraits_NourishInfoLines)
