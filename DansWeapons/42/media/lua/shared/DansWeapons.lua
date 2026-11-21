-- Dan's Weapons: the little code the weapons need. The items, models and recipes are
-- scripts (media/scripts/DansWeapons_*.txt); this is what they name:
--
--   OnBreak.<weapon>        each item's OnBreak: what is left when it breaks
--   DansWeapons.assemble    the make recipes' OnCreate: remember what went in, and name it
--   DansWeapons.dismantle   the reclaim recipes' OnCreate: the same parts back, with their wear
--
-- All three run wherever the game runs them (the server in multiplayer), so this is shared.

DansWeapons = DansWeapons or {}

-- the game's own table of break handlers (media/lua/shared/Items/OnBreak.lua); whichever
-- file loads first makes it
OnBreak = OnBreak or {}

local function set(...)
    local out = {}
    for _, kind in ipairs({ ... }) do out[kind] = true end
    return out
end

-- what a sock can be weighted with (three golf balls count as one filling)
local FILLINGS = set("Base.Padlock", "Base.CombinationPadlock", "Base.PoolBall", "Base.Baseball",
                     "Base.Doorknob", "Base.GolfBall")
local SOCKS = set("Base.Socks_Ankle", "Base.Socks_Ankle_White", "Base.Socks_Ankle_Black",
                  "Base.Socks_Long", "Base.Socks_Long_White", "Base.Socks_Long_Black", "Base.Socks_Heavy")

-- What each weapon is made of, for breaking and for taking apart.
--
-- A recipe may take one of several things for the same part (any kitchen knife, any hockey
-- stick). The item remembers which in its mod data (DW_head, DW_shaft, and DW_headCount
-- when more than one went in); `head` and `shaft` are what a weapon with nothing
-- remembered is taken to be made of, and what the reclaim recipe's script hands out.
--
--   head       what did the hitting; it comes back with the head's condition (or, for a
--              thing with no condition of its own like the padlock, as it was: whole = true);
--              headCount when the weapon always has more than one (the cudgel's two knobs)
--   heads      the other things the recipe takes for the head
--   shaft      what a reclaim recipe gives back for the handle, with the shaft's condition
--   shafts     the other things the recipe takes for the handle
--   broken     what is left in the hands when it breaks, and brokenDead: with no condition
--              left (the game's way for a knife's or an axe's handle) rather than a random
--              one; brokenFor names another by the shaft that went in. With no `broken` the
--              weapon stays in the hands, broken, to be taped up again.
--   splinters  wood on the ground when it breaks
--   scatter    more bits on the ground: { type, how many }
--   spill      how many of the head land on the ground when it breaks (the cosh's filling)
--   keeps      the handle outlives the head: `broken` is the handle itself, handed back with
--              the wear it had when the weapon was made (DW_wear), and the weapon's own
--              condition is the head's alone (the paddle and its glass)
--   bundle     the weapon is several of its shaft and no head: it starts as worn as they
--              are between them (the three golf clubs)
--   nameWith   a text with one gap, for a weapon whose head is not the usual one
--              ("Kitchen Knife Glaive"); nameFor names a text by the part that went in
DansWeapons.PARTS = {
    ["Base.HockeyStickCleaver"] = { head = "Base.MeatCleaver", shaft = "Base.IceHockeyStick",
                                    shafts = set("Base.IceHockeyStick", "Base.FieldHockeyStick", "Base.LaCrosseStick"),
                                    broken = "Base.LongStick_Broken", splinters = true,
                                    brokenFor = { ["Base.FieldHockeyStick"] = "Base.FieldHockeyStick_Broken" },
                                    nameFor = { ["Base.LaCrosseStick"] = "IGUI_DansWeapons_LacrosseStickCleaver" } },
    ["Base.BreadKnifeGlaive"]   = { head = "Base.BreadKnife", shaft = "Base.LongHandle",
                                    heads = set("Base.BreadKnife", "Base.KitchenKnife", "Base.SteakKnife",
                                                "Base.KnifeFillet", "Base.KnifeSushi"),
                                    broken = "Base.LongHandle_Broken", splinters = true,
                                    nameWith = "IGUI_DansWeapons_Glaive" },
    -- the cutlery is bent past saving, bar a fork and a knife
    ["Base.CutleryMace"]        = { broken = "Base.Handle", brokenDead = true, splinters = true,
                                    scatter = { { "Base.Fork", 1 }, { "Base.ButterKnife", 1 } } },
    -- the sock tears and what was in it drops out
    ["Base.LockInASock"]        = { head = "Base.Padlock", whole = true, heads = FILLINGS,
                                    shaft = "Base.Socks_Long", shafts = SOCKS,
                                    broken = "Base.RippedSheets", brokenDead = true,
                                    nameWith = "IGUI_DansWeapons_InASock" },
    ["Base.SockFlail"]          = { head = "Base.Padlock", whole = true, heads = FILLINGS,
                                    broken = "Base.SmallHandle", brokenDead = true },
    -- the binding gives and it comes apart: one paper is still fit to read
    ["Base.MillwallBrick"]      = { scatter = { { "Base.Newspaper", 1 } } },
    -- the wood splits at the spindle and the knobs fall off
    ["Base.DoorknobCudgel"]     = { head = "Base.Doorknob", headCount = 2, whole = true, shaft = "Base.Handle",
                                    shafts = set("Base.Handle", "Base.ChairLeg", "Base.RollingPin"),
                                    broken = "Base.Handle", brokenDead = true, splinters = true },
    -- the hose splits and some of the filling pours out
    ["Base.HoseCosh"]           = { head = "Base.Nails", headCount = 10, whole = true, spill = 4,
                                    heads = set("Base.Nails", "Base.Screws", "Base.NutsBolts"),
                                    shaft = "Base.RubberHose" },
    ["Base.TrophyMaul"]         = { head = "Base.TrophyGold", whole = true,
                                    heads = set("Base.TrophyGold", "Base.TrophySilver", "Base.TrophyBronze"),
                                    shaft = "Base.LongHandle", shafts = set("Base.LongHandle", "Base.TableLeg"),
                                    broken = "Base.LongHandle_Broken", splinters = true,
                                    brokenFor = { ["Base.TableLeg"] = "Base.TableLeg_Broken" } },
    -- the pocket tears, the weight drops out and the stick snaps (as the game's lacrosse
    -- stick does, to a broken long stick)
    ["Base.LoadedLacrosseStick"] = { head = "Base.Padlock", whole = true, heads = FILLINGS,
                                     shaft = "Base.LaCrosseStick",
                                     broken = "Base.LongStick_Broken", splinters = true },
    -- the last of the glass goes: shards on the ground and the paddle is a paddle again
    ["Base.GlassEdgedPaddle"]   = { broken = "Base.CanoePadel", keeps = true,
                                    scatter = { { "Base.BrokenGlass", 2 } } },
    -- the cue snaps (as the game's pool cue does) and the darts drop
    ["Base.DartCue"]            = { head = "Base.Dart", headCount = 3, whole = true, shaft = "Base.Poolcue",
                                    broken = "Base.LongStick_Broken", splinters = true },
    -- the bindings work loose: it stays in the hands, to be bound up again
    ["Base.BundledIrons"]       = { shaft = "Base.Golfclub", bundle = true },
}

-- A handle that outlives its head. The game's handler puts it where the weapon was (in the
-- same hands) but with a condition picked at random, its way for a left-over; this gives
-- it the wear it had when the weapon was made, found as the one of its kind that was not
-- in that container before.
local function handBack(item, player, kind, wear)
    local cont = wear and item:getContainer()
    local had = {}
    if cont then
        local was = cont:getItemsFromFullType(kind)
        for i = 0, was:size() - 1 do had[was:get(i):getID()] = true end
    end
    OnBreak.HandleHandler(item, player, kind, false)
    if not cont then return end
    local now = cont:getItemsFromFullType(kind)
    for i = 0, now:size() - 1 do
        local it = now:get(i)
        if not had[it:getID()] then
            it:setConditionNoSound(math.max(1, math.min(wear, it:getConditionMax())))
            it:syncItemFields()
        end
    end
end

-- As the game's knife spears break: splinters on the ground, the head back (at the feet
-- of whatever was hit, not stuck in it), and what is left of the handle in the hands.
function DansWeapons.breakWeapon(item, player)
    if not item then return end
    local parts = DansWeapons.PARTS[item:getFullType()]
    if not parts then return end
    local md = item:getModData()
    local head = md.DW_head or parts.head
    if parts.splinters then OnBreak.GroundHandler(item, player, "Base.Splinters") end
    if parts.scatter then
        for _, bit in ipairs(parts.scatter) do
            for _ = 1, bit[2] do OnBreak.GroundHandler(item, player, bit[1]) end
        end
    end
    if parts.spill then
        for _ = 1, parts.spill do OnBreak.GroundHandler(item, player, head) end
    elseif head then
        OnBreak.HeadHandler(item, player, head, false, nil, nil, parts.whole == true)
        for _ = 2, md.DW_headCount or parts.headCount or 1 do OnBreak.GroundHandler(item, player, head) end
    end
    local broken = (parts.brokenFor and parts.brokenFor[md.DW_shaft]) or parts.broken
    if broken and parts.keeps then
        handBack(item, player, broken, md.DW_wear)
    elseif broken then
        OnBreak.HandleHandler(item, player, broken, parts.brokenDead == true)
    end
end

for kind in pairs(DansWeapons.PARTS) do
    OnBreak[kind:sub(6)] = function(item, player) DansWeapons.breakWeapon(item, player) end
end

-- the item of ours among a recipe's items, and what it is made of
local function ours(items)
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        local parts = DansWeapons.PARTS[it:getFullType()]
        if parts then return it, parts end
    end
end

-- Making one: remember which head and which handle went in, so breaking it or taking it
-- apart gives those back, and name it after an unusual one. A weapon of ours built on
-- (the sock under the flail) hands on what it remembered. A handle that will outlive the
-- weapon has its wear remembered, and a bundle starts as worn as what it is made of.
function DansWeapons.assemble(craftRecipeData, character)
    local weapon, parts = ours(craftRecipeData:getAllCreatedItems())
    if not weapon then return end
    local md = weapon:getModData()
    local used = craftRecipeData:getAllInputItems()
    local heads = 0
    local shafts, wear = 0, 0
    for i = 0, used:size() - 1 do
        local it = used:get(i)
        local kind = it:getFullType()
        if parts.keeps and kind == parts.broken then
            md.DW_wear = it:getCondition()
        elseif parts.bundle and kind == parts.shaft then
            shafts = shafts + 1
            wear = wear + it:getCondition() / it:getConditionMax()
        end
        if DansWeapons.PARTS[kind] then
            local was = it:getModData()
            md.DW_head, md.DW_headCount, md.DW_edge = was.DW_head, was.DW_headCount, was.DW_edge
        elseif parts.heads and parts.heads[kind] then
            md.DW_head = kind
            heads = heads + 1
            if it:hasSharpness() then md.DW_edge = it:getSharpness() end
        elseif parts.shafts and parts.shafts[kind] then
            md.DW_shaft = kind
        end
    end
    if heads > 1 then md.DW_headCount = heads end
    if shafts > 0 then
        local max = weapon:getConditionMax()
        weapon:setConditionNoSound(math.max(1, math.floor(max * wear / shafts + 0.5)))
        weapon:syncItemFields()   -- the game has already sent the new item to its player
    end

    local name = parts.nameFor and (parts.nameFor[md.DW_head] or parts.nameFor[md.DW_shaft])
    if name then
        name = getText(name)
    elseif parts.nameWith and md.DW_head and md.DW_head ~= parts.head then
        name = getText(parts.nameWith, getItemNameFromFullType(md.DW_head))
    end
    if name then
        weapon:setName(name)
        weapon:setCustomName(true)
    end
    if isServer() then syncItemModData(character, weapon) end
end

-- One thing a recipe made for another kind, in the same container. The game has already
-- put what the recipe's script names in the inventory by the time a recipe's function
-- runs. (With no room it is on the floor instead, and is left as it is.)
local function swap(it, kind)
    local cont = it:getContainer()
    local new = cont and instanceItem(kind)
    if not new then return it end
    cont:AddItem(new)
    cont:Remove(it)
    if isServer() then
        sendRemoveItemFromContainer(cont, it)
        sendAddItemToContainer(cont, new)
    end
    return new
end

-- Taking one apart: the head gets the head's condition and edge, the shaft the shaft's.
-- The game's dismantleSpear does the same but only knows its long stick. The recipe's
-- script hands out the usual parts; whatever else went in is put in their place.
function DansWeapons.dismantle(craftRecipeData, character)
    local weapon, parts = ours(craftRecipeData:getAllConsumedItems())
    if not weapon then return end
    local md = weapon:getModData()
    local head, shaft = md.DW_head or parts.head, md.DW_shaft or parts.shaft
    local made = craftRecipeData:getAllCreatedItems()
    local heads = 0
    for i = 0, made:size() - 1 do
        local it = made:get(i)
        local kind = it:getFullType()
        if kind == parts.shaft then
            if shaft ~= kind then it = swap(it, shaft) end
            -- a stick's wear is the weapon's; a sock or a hose has none to speak of
            if instanceof(it, "HandWeapon") then it:setConditionFrom(weapon) end
        elseif kind == parts.head then
            heads = heads + 1
            if head ~= kind then it = swap(it, head) end
            if not parts.whole then
                if weapon:hasHeadCondition() then
                    it:setConditionFromHeadCondition(weapon)
                else
                    it:setConditionFrom(weapon)
                end
                if it:hasSharpness() then
                    if weapon:hasSharpness() then
                        it:setSharpnessFrom(weapon)
                    elseif md.DW_edge then
                        it:setSharpness(md.DW_edge)   -- the edge it went in with
                    end
                end
            end
        end
        it:copyBloodLevelFrom(weapon)
    end
    -- more went in than the script hands back (three golf balls for the one padlock, and
    -- all ten of the cosh's filling)
    local inv = character and character:getInventory()
    for _ = heads + 1, inv and (md.DW_headCount or parts.headCount) or 0 do
        local it = instanceItem(head)
        if it then
            inv:AddItem(it)
            if isServer() then sendAddItemToContainer(inv, it) end
        end
    end
end
