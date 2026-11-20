-- The extra lines under an item's tooltip, shared by Vitality (the reading
-- lines) and Dan's Vanilla Fixes (item info, the collection line). Both mods
-- ship this same file at the same path, so with both on the game loads one
-- copy; the global and the wrap flag keep it to one strip even if it ran
-- twice. Keep the two copies identical (tests/test_iteminfo.lua checks).
--
-- A feature registers a source: DanShared_Tooltip.add(id, order, fn(player, item)
-- -> { { text, r, g, b }, ... } or nil). Every source's lines go in one strip
-- drawn under vanilla's tooltip, lowest order first, so two features never
-- draw over each other. The Java tooltip is drawn from the item, so the strip
-- sits below it; near the bottom of the screen it can run off.
require "ISUI/ISToolTipInv"

DanShared_Tooltip = DanShared_Tooltip or { sources = {} }
local T = DanShared_Tooltip

local PAD_X, PAD_Y = 5, 4

function T.add(id, order, fn)
    for i, s in ipairs(T.sources) do
        if s.id == id then table.remove(T.sources, i) break end
    end
    T.sources[#T.sources + 1] = { id = id, order = order, fn = fn }
    table.sort(T.sources, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.id < b.id
    end)
end

-- every source's lines for this item, or nil. Other mods show this tooltip for
-- things that are not inventory items; every source calls item methods, and a
-- call that fails inside pcall still logs a stack trace each frame, so those
-- get no strip.
function T.lines(player, item)
    if not player or not item or not instanceof(item, "InventoryItem") then return nil end
    local all = {}
    for _, s in ipairs(T.sources) do
        local ok, lines = pcall(s.fn, player, item)
        if ok and type(lines) == "table" then
            for _, line in ipairs(lines) do all[#all + 1] = line end
        end
    end
    return #all > 0 and all or nil
end

-- The tooltip's player, without a closure a frame.
local function tooltipPlayer(self)
    local tip = self.tooltip
    if tip then
        local ok, p = pcall(tip.getCharacter, tip)
        if ok and p then return p end
    end
    return getSpecificPlayer(0)
end

-- Render is every frame and a source may walk the inventory, run a forecast or
-- build a dozen translated lines, so the lines (and the strip's width) are
-- worked out at most STRIP_MS apart for the item a tooltip shows, kept on the
-- tooltip itself (split screen has one each). A different item or player asks
-- again at once. Without the game's clock (the tests) nothing is kept.
local STRIP_MS = 250

local function measure(lines)
    local tm = getTextManager()
    local width = 0
    for _, line in ipairs(lines) do
        width = math.max(width, tm:MeasureStringX(UIFont.Small, line[1]) + PAD_X * 2)
    end
    return width
end

-- the lines for this tooltip's item and how wide they are, or nil
function T.stripFor(self, player)
    local now = getTimestampMs and getTimestampMs() or nil
    local kept = self.danStrip
    if kept and now and kept.item == self.item and kept.player == player and now >= kept.at and now - kept.at < STRIP_MS then
        return kept.lines, kept.width
    end
    local ok, lines = pcall(T.lines, player, self.item)
    if not ok then lines = nil end
    local width = 0
    if lines then
        local okW, w = pcall(measure, lines)
        if okW then width = w else lines = nil end
    end
    if now then
        kept = kept or {}
        kept.item, kept.player, kept.at, kept.lines, kept.width = self.item, player, now, lines, width
        self.danStrip = kept
    end
    return lines, width
end

local function drawLines(self, lines, stripW)
    local font = UIFont.Small
    local width = math.max(self.width, stripW)
    local lineH = getTextManager():getFontHeight(font)
    local top = self.height
    local extra = lineH * #lines + PAD_Y * 2
    self:drawRect(0, top, width, extra, self.backgroundColor.a, self.backgroundColor.r, self.backgroundColor.g, self.backgroundColor.b)
    self:drawRectBorder(0, top - 1, width, extra + 1, self.borderColor.a, self.borderColor.r, self.borderColor.g, self.borderColor.b)
    local y = top + PAD_Y
    for _, line in ipairs(lines) do
        self:drawText(line[1], PAD_X, y, line[2], line[3], line[4], 1, font)
        y = y + lineH
    end
end

if not ISToolTipInv.danSharedTooltipWrapped then
    ISToolTipInv.danSharedTooltipWrapped = true
    local vanillaRender = ISToolTipInv.render
    function ISToolTipInv:render()
        vanillaRender(self)
        if not self.item or (ISContextMenu.instance and ISContextMenu.instance.visibleCheck) then return end
        -- through the table, so whichever copy of this file loaded last answers
        local lines, width = DanShared_Tooltip.stripFor(self, tooltipPlayer(self))
        if lines then pcall(drawLines, self, lines, width) end
    end
end
