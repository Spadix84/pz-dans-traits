-- Project Zomboid Vitality Project: the one food classifier.
--
-- The game has no grain, meat, junk or caffeine tag on an item, so the traits
-- that care what was eaten (Vitality's diet grade, Gluten Intolerance,
-- Diabetes, Vegetarian, Anaemic, Caffeine Dependent) each used to carry a name
-- list of their own, with the same words in two or three of them ("cookie",
-- "cake", "burger", "chocolate") and a different safe-list in each. This file
-- is the one list. It requires nothing and is loaded by DanTraits.lua right
-- after DanTraits_Util, so a trait file that requires "DanTraits" reads
-- `local foodTags = DanTraits_FoodTags` at the top and asks for the tag it needs.
--
--   DanTraits_FoodTags(item)  a table of tags for the item (a Food; anything
--                             that fails to answer counts as plain):
--     junk        packaged snacks, candy, soda, by name (false for the safe
--                 names) or by the Candy and Chocolate food types
--     junkSafe    the name is on the junk safe-list, so not junk even if packaged
--     wheat       wheat by name, or a wheat ingredient in an evolved dish
--     fastCarb    sugar that hits fast (diabetes), by name or the candy types
--     meat        flesh by food type, by name, or a meat ingredient in a dish
--     iron        0..1, how much of a full meat portion of iron it carries (1
--                 for meat, fish, game and insects by type or name, else 0)
--     egg         an egg           greens   vegetables, herbs, beans
--     dairy       milk, cheese, butter, cream, yogurt, ice cream by name, or a
--                 dairy ingredient in a dish (Lactose Intolerance); fluids are
--                 not items here: Lactose reads the fluid's name
--     caffeine    caffeine in one whole item (0 for none): by name, or for a
--                 hot drink (the game's mug of coffee, tea or cocoa is a food
--                 item with the jar, bag or tin as an ingredient, not a fluid)
--                 the sum of what went in; fluids and pills are not items
--                 here: Caffeine keeps its per-litre and pill tables
--     canned      "canned" or "dried" in the name
--     rotten burnt packaged fresh cooked   the item's own state, read when asked
--     ingredients how many things went into an evolved dish
--
-- The name and food-type tags depend only on the item's type, so they are
-- worked out once per getFullType() and remembered; the tags that vary per
-- instance (state, dish contents) are read from the item the first time a
-- consumer asks for them, so a consumer that wants one tag makes exactly the
-- game calls it always did. An item that has no full type (a test double) is
-- classified each time, not remembered. Every game call is inside pcall.
--
-- The table below is the UNION of the six old lists. Where the same word means
-- different things to different traits each tag is decided on its own: a word
-- carries only the tags it earns, and a safe word cancels one tag, never the
-- others (rice cake is not wheat but is still junk sugar). The conflicts:
--   burger        wheat AND meat: the bun and the patty, so both traits get it
--   jerky         junk AND meat: a packaged snack that is also flesh
--   pie           wheat and fast carb, not junk (a slice of fruit pie is food)
--   cereal        wheat and fast carb, not junk
--   beer          wheat only, not junk and not a fast carb
--   chocolate     junk, fast carb; its caffeine is a PREFIX rule (a type that
--                 starts with "chocolate"), as it always was, so a chocolate
--                 cake or ice cream cone adds sugar but no caffeine
--   crappie       meat (a fish), and wheat-safe because it contains "pie"
--   graham        meat-safe because it contains "ham"; graham crackers are
--                 still wheat by "cracker"
--   eggplant      not an egg (Anaemic used to count it as one: "egg" is inside
--                 the word) and not meat
--   rice          not wheat; ricecake is still a cake for junk and sugar
--   oatmeal, oatsraw, granolabar   not wheat, as whole names only
--   chips         not wheat (crisps, corn chips) but junk; chipsbowl is not junk
--   chamomile     not meat ("ham"); turkeyegg an egg, not meat; gummy fish and worms candy,
--                 not a fish and no iron; soupopen and the poppies (bagel, pods,
--                 seed) not junk ("pop"); jellybeans and coffee beans not greens
--                 (checked against the game's 722 food items, review 2026-10-16)
-- Food types come from a second small table (FOOD_TYPES, whole lowercase
-- name): meat, egg and greens, and the Candy and Chocolate types are junk and
-- fast sugar whatever the name (Allsorts, Jujubes, licorice). Dish ingredients (an evolved dish lists its parts as "Base.Steak")
-- contribute meat, wheat and dairy only: junk, sugar and iron stay the dish's own.

local FOOD_WORDS = {
    -- candy, snacks and soda: junk, and mostly fast sugar
    candy = { junk = true, fastCarb = true }, lollipop = { junk = true, fastCarb = true },
    marshmallow = { junk = true, fastCarb = true }, caramel = { junk = true, fastCarb = true },
    toffee = { junk = true, fastCarb = true }, fudge = { junk = true, fastCarb = true },
    sugar = { junk = true, fastCarb = true }, chocolate = { junk = true, fastCarb = true },
    soda = { junk = true, fastCarb = true }, cola = { junk = true, fastCarb = true },
    icecream = { junk = true, fastCarb = true, dairy = true },
    chips = { junk = true }, crisps = { junk = true }, pop = { junk = true }, gum = { junk = true },
    doughnut = { junk = true }, tvdinner = { junk = true }, twinkie = { junk = true }, hostess = { junk = true },
    poptart = { junk = true }, candycane = { junk = true }, gummy = { junk = true },
    jerky = { junk = true, meat = true },
    -- baked goods: wheat, and the sweet ones fast sugar (cookies, cake and donuts junk too;
    -- every word that contains "cake", cupcakes and pancakes included, picks up junk from it)
    cookie = { junk = true, wheat = true, fastCarb = true }, cake = { junk = true, wheat = true, fastCarb = true },
    donut = { junk = true, wheat = true, fastCarb = true }, cupcake = { junk = true, wheat = true, fastCarb = true },
    muffin = { wheat = true, fastCarb = true }, pie = { wheat = true, fastCarb = true },
    gingerbread = { wheat = true, fastCarb = true }, pancake = { junk = true, wheat = true, fastCarb = true },
    waffle = { wheat = true, fastCarb = true }, cereal = { wheat = true, fastCarb = true },
    -- wheat: bread, pasta, dough
    bread = { wheat = true }, bagel = { wheat = true }, baguette = { wheat = true }, croissant = { wheat = true },
    pasta = { wheat = true }, macaroni = { wheat = true }, spaghetti = { wheat = true },
    ramen = { wheat = true }, noodle = { wheat = true }, cracker = { wheat = true }, dough = { wheat = true },
    sandwich = { wheat = true }, beer = { wheat = true }, biscuit = { wheat = true },
    pretzel = { wheat = true }, flour = { wheat = true }, toast = { wheat = true }, buns = { wheat = true },
    pizza = { wheat = true, dairy = true }, lasagn = { wheat = true, dairy = true }, macandcheese = { wheat = true, dairy = true },
    steambun = { wheat = true }, pastry = { wheat = true }, tortilla = { wheat = true }, burrito = { wheat = true },
    dumpling = { wheat = true },
    burger = { wheat = true, meat = true },
    -- sugar that hits fast
    honey = { fastCarb = true }, jam = { fastCarb = true }, marmalade = { fastCarb = true },
    syrup = { fastCarb = true }, cone = { fastCarb = true }, juice = { fastCarb = true },
    apple = { fastCarb = true }, banana = { fastCarb = true }, orange = { fastCarb = true },
    grape = { fastCarb = true }, berr = { fastCarb = true }, cherr = { fastCarb = true },
    peach = { fastCarb = true }, pear = { fastCarb = true }, melon = { fastCarb = true },
    mango = { fastCarb = true }, pineapple = { fastCarb = true }, lemon = { fastCarb = true },
    lime = { fastCarb = true }, raisin = { fastCarb = true }, fruit = { fastCarb = true },
    milk = { fastCarb = true, dairy = true }, yogurt = { fastCarb = true, dairy = true }, pudding = { fastCarb = true, dairy = true },
    custard = { fastCarb = true, dairy = true }, jelly = { fastCarb = true }, granola = { fastCarb = true },
    -- meat: the ones that carry iron too, then the rest of the flesh, fish, insects and pet food
    meat = { meat = true, iron = 1 }, beef = { meat = true, iron = 1 }, pork = { meat = true, iron = 1 },
    chicken = { meat = true, iron = 1 }, fish = { meat = true, iron = 1 }, venison = { meat = true, iron = 1 },
    rabbit = { meat = true, iron = 1 },
    steak = { meat = true }, bacon = { meat = true }, ham = { meat = true }, turkey = { meat = true },
    sausage = { meat = true }, salami = { meat = true }, pepperoni = { meat = true }, bologna = { meat = true },
    hotdog = { meat = true }, salmon = { meat = true }, trout = { meat = true }, tuna = { meat = true },
    sardine = { meat = true }, shrimp = { meat = true }, crab = { meat = true }, lobster = { meat = true },
    oyster = { meat = true }, squid = { meat = true }, squirrel = { meat = true }, frog = { meat = true },
    mouse = { meat = true }, deadrat = { meat = true }, ratking = { meat = true }, bird = { meat = true },
    crappie = { meat = true }, bass = { meat = true }, perch = { meat = true }, pike = { meat = true },
    dogfood = { meat = true }, catfood = { meat = true }, liver = { meat = true }, kidney = { meat = true },
    ribs = { meat = true }, lamb = { meat = true }, mutton = { meat = true }, duck = { meat = true },
    goose = { meat = true }, worm = { meat = true }, cricket = { meat = true }, grasshopper = { meat = true },
    cockroach = { meat = true }, maggot = { meat = true }, termite = { meat = true }, centipede = { meat = true },
    millipede = { meat = true }, slug = { meat = true }, snail = { meat = true }, cicada = { meat = true },
    beetle = { meat = true }, larva = { meat = true },
    -- iron only (Anaemic's own words), eggs and greens
    game = { iron = 1 }, poultry = { iron = 1 }, seafood = { iron = 1 }, insect = { iron = 1 },
    egg = { egg = true },
    vegetables = { greens = true }, greens = { greens = true }, herb = { greens = true },
    beans = { greens = true }, leafy = { greens = true },
    -- dairy only (Lactose Intolerance's words)
    cheese = { dairy = true }, butter = { dairy = true }, cream = { dairy = true }, dairy = { dairy = true },
}

-- a word in the name that cancels one tag (never the others)
local FOOD_SAFE = {
    sugarcane = { junk = true }, chipsbowl = { junk = true },
    crappie = { wheat = true }, poppies = { wheat = true }, piece = { wheat = true }, chips = { wheat = true },
    cornflour = { wheat = true }, rice = { wheat = true },
    graham = { meat = true }, kidneybean = { meat = true }, gooseberr = { meat = true }, crabapple = { meat = true },
    grated = { meat = true }, eggplant = { meat = true, egg = true },
    chamomile = { meat = true }, turkeyegg = { meat = true }, gummy = { meat = true, iron = true },
    soupopen = { junk = true }, popp = { junk = true },
    jellybean = { greens = true }, coffeebean = { greens = true },
    peanutbutter = { dairy = true }, butternut = { dairy = true }, coconutmilk = { dairy = true },
}

-- whole-name rules: a number sets a tag, false cancels it
local FOOD_EXACT = {
    oatmeal = { wheat = false }, oatsraw = { wheat = false }, granolabar = { wheat = false },
    coffee2 = { caffeine = 600 }, chocolatecoveredcoffeebeans = { caffeine = 300 },
    cocoapowder = { caffeine = 30 }, teabag2 = { caffeine = 40 },
}

-- the type starts with this (an exact rule for the same name wins)
local FOOD_PREFIX = {
    chocolate = { caffeine = 15 },
}

-- caffeine per addition of an ingredient to a hot drink (the HotDrink evolved
-- recipe: a mug of water plus coffee, a tea bag or cocoa). Each addition takes
-- 5 hunger of the ingredient, so it is that share of the whole item's caffeine
-- above: a sixth of a jar of coffee (600), one whole tea bag (40), a sixth of
-- a tin of cocoa (30). The game lists the ingredients as "Base.Coffee2".
local DISH_CAFFEINE = {
    coffee2 = 100, teabag2 = 40, cocoapowder = 5,
}

-- the game's food type, whole lowercase name
local FOOD_TYPES = {
    meat = { meat = true, iron = 1 }, beef = { meat = true, iron = 1 }, poultry = { meat = true, iron = 1 },
    fish = { meat = true, iron = 1 }, seafood = { meat = true, iron = 1 }, game = { meat = true, iron = 1 },
    venison = { meat = true, iron = 1 }, insect = { meat = true, iron = 1 },
    pork = { iron = 1 }, rabbit = { iron = 1 }, chicken = { iron = 1 },
    sausage = { meat = true }, bacon = { meat = true }, roe = { meat = true }, dogfood = { meat = true },
    catfood = { meat = true }, stock = { meat = true },
    egg = { egg = true },
    vegetables = { greens = true }, greens = { greens = true }, herb = { greens = true },
    beans = { greens = true }, leafy = { greens = true },
    candy = { junk = true, fastCarb = true }, chocolate = { junk = true, fastCarb = true },
}

local NONE = {}
local typeMemo = {}   -- getFullType() -> { tags = the name tags, ft = the food-type tags once asked }
local nameMemo = {}   -- lowercase name -> the name tags (dish ingredients)

-- the tags a name earns
local function scanName(name)
    local hit, safe = {}, {}
    for word, tags in pairs(FOOD_WORDS) do
        if string.find(name, word, 1, true) then
            for tag, v in pairs(tags) do hit[tag] = v end
        end
    end
    for word, tags in pairs(FOOD_SAFE) do
        if string.find(name, word, 1, true) then
            for tag in pairs(tags) do safe[tag] = true end
        end
    end
    for prefix, tags in pairs(FOOD_PREFIX) do
        if string.find(name, prefix, 1, true) == 1 then
            for tag, v in pairs(tags) do hit[tag] = v end
        end
    end
    local exact = FOOD_EXACT[name]
    if exact then
        for tag, v in pairs(exact) do
            if v == false then safe[tag] = true else hit[tag] = v end
        end
    end
    return {
        junk = (hit.junk and not safe.junk) == true, junkSafe = safe.junk == true,
        wheat = (hit.wheat and not safe.wheat) == true, fastCarb = hit.fastCarb == true,
        meat = (hit.meat and not safe.meat) == true, egg = (hit.egg and not safe.egg) == true,
        greens = (hit.greens and not safe.greens) == true, iron = (not safe.iron and hit.iron) or 0, caffeine = hit.caffeine or 0,
        dairy = (hit.dairy and not safe.dairy) == true,
        canned = string.find(name, "canned", 1, true) ~= nil or string.find(name, "dried", 1, true) ~= nil,
    }
end

local function tagsForName(name)
    local t = nameMemo[name]
    if not t then t = scanName(name); nameMemo[name] = t end
    return t
end

local function flag(item, method)
    local ok, res = pcall(function() return item[method](item) end)
    return ok and res == true
end

-- fn(shortName) for every ingredient of an evolved dish ("Base.Steak" -> "steak")
local function forEachIngredient(item, fn)
    local extras
    pcall(function() if item:haveExtraItems() then extras = item:getExtraItems() end end)
    if not extras then return end
    pcall(function()
        for i = 0, extras:size() - 1 do
            local full = string.lower(tostring(extras:get(i)))
            fn(full:match("%.(.*)$") or full)
        end
    end)
end

-- does any ingredient of an evolved dish have this name tag
local function ingredientHas(item, tag)
    local found = false
    forEachIngredient(item, function(short) if tagsForName(short)[tag] then found = true end end)
    return found
end

-- the caffeine of what went into a hot drink (0 for a plain dish)
local function ingredientCaffeine(item)
    local total = 0
    forEachIngredient(item, function(short) total = total + (DISH_CAFFEINE[short] or 0) end)
    return total
end

-- the food-type tags of the item, asked of the game once per remembered type
local function typeTags(item, entry)
    if not entry.ft then
        local ft
        pcall(function() ft = item:getFoodType() end)
        entry.ft = (ft ~= nil and FOOD_TYPES[string.lower(tostring(ft))]) or NONE
    end
    return entry.ft
end

-- the tags read on first use; (item, entry) -> value, never nil
local LAZY = {
    junk = function(item, entry) return entry.tags.junk or (not entry.tags.junkSafe and typeTags(item, entry).junk == true) end,
    fastCarb = function(item, entry) return entry.tags.fastCarb or typeTags(item, entry).fastCarb == true end,
    wheat = function(item, entry) return entry.tags.wheat or ingredientHas(item, "wheat") end,
    dairy = function(item, entry) return entry.tags.dairy or ingredientHas(item, "dairy") end,
    meat = function(item, entry) return entry.tags.meat or typeTags(item, entry).meat == true or ingredientHas(item, "meat") end,
    iron = function(item, entry)
        if entry.tags.iron > 0 then return entry.tags.iron end
        return typeTags(item, entry).iron or 0
    end,
    caffeine = function(item, entry)
        if entry.tags.caffeine > 0 then return entry.tags.caffeine end
        return ingredientCaffeine(item)
    end,
    egg = function(item, entry) return entry.tags.egg or typeTags(item, entry).egg == true end,
    greens = function(item, entry) return entry.tags.greens or typeTags(item, entry).greens == true end,
    rotten = function(item) return flag(item, "isRotten") end,
    burnt = function(item) return flag(item, "isBurnt") end,
    packaged = function(item) return flag(item, "isPackaged") end,
    fresh = function(item) return flag(item, "isFresh") end,
    cooked = function(item) return flag(item, "isCooked") end,
    ingredients = function(item)
        local n = 0
        pcall(function() if item:haveExtraItems() then n = item:getExtraItems():size() end end)
        return n
    end,
}

function DanTraits_FoodTags(item)
    local key
    pcall(function() key = item:getFullType() end)
    if key ~= nil then key = tostring(key) end
    local entry = key and typeMemo[key]
    if not entry then
        local name = ""
        pcall(function() name = string.lower(tostring(item:getType() or "")) end)
        entry = { tags = scanName(name) }
        if key then typeMemo[key] = entry end
    end
    local st = entry.tags
    return setmetatable({
        junkSafe = st.junkSafe, canned = st.canned,
    }, { __index = function(t, k)
        local get = LAZY[k]
        if not get then return nil end
        local v = get(item, entry)
        rawset(t, k, v)
        return v
    end })
end

-- Food kinds ------------------------------------------------------------------------
-- What a food counts as for Nourishment (DanTraits_Nourishment.lua): which of
-- seven kinds it is, and for an evolved dish what went into it.
--   fruit   veg   meat   fish   eggdairy (eggs, cheese, milk, yoghurt)
--   legume (beans, lentils, tofu, nuts, seeds)   grain (bread, pasta, rice, oats)
--   DanTraits_FoodKinds(item)  { kind = share }, the shares adding up to 1 (an
--                              empty table for a food that is none of them)
-- By name (KIND_WORDS, a word in the lowercase type; KIND_SAFE cancels a kind
-- for a name it would wrongly catch) and by the game's food type (KIND_TYPES).
-- Meat and eggs come from the tags above; a fish is not also meat. An evolved
-- dish counts what it is made on (a sandwich's bread, a rice bowl's rice) and
-- each ingredient once, by name, and shares itself equally among them: a stew
-- of two vegetables and a meat is two thirds veg, one third meat. Junk
-- (sweets, crisps, cake, by the junk tag) and rotten food count as nothing:
-- a carrot cake is not a vegetable; jerky is the one junk that still counts
-- (it is meat). Herbs and seasonings are not counted.
local KIND_WORDS = {
    veg = { "carrot", "cabbage", "potato", "tomato", "onion", "broccoli", "lettuce", "greenpea", "peas", "bellpepper", "leek",
            "radish", "eggplant", "zucchini", "cucumber", "spinach", "kale", "turnip", "cauliflower", "squash", "pumpkin",
            "mushroom", "avocado", "daikon", "sugarbeet", "sprout", "olive", "pickle", "seaweed", "salad", "vegetable", "corn",
            "guacamole", "salsa", "dandelion", "nettle", "fries", "tatodots" },
    fruit = { "apple", "banana", "berr", "cherr", "grape", "lemon", "lime", "mango", "orange", "peach", "pear", "melon",
              "apricot", "plantain", "rosehip", "fruit", "raisin" },
    fish = { "fish", "salmon", "trout", "tuna", "sardine", "shrimp", "crab", "lobster", "oyster", "squid", "bass", "perch",
             "pike", "crappie", "walleye", "sauger", "muskellunge", "aligatorgar", "freshwaterdrum", "bluegill", "mussel",
             "sushi", "maki", "cannedroe" },
    eggdairy = { "cheese", "milk", "yogurt", "yoghurt", "omelet" },
    legume = { "bean", "lentil", "chickpea", "splitpea", "edamame", "tofu", "peanut", "acorn", "sunflowerseed", "pumpkinseed",
               "flaxseed", "seedpaste" },
    grain = { "rice", "oat", "cereal", "tortilla", "taco", "cornbread", "cornmeal", "barley", "rye", "onigiri", "granola",
              "perogi", "springroll" },
    meat = { "brain" },   -- the rest of the flesh is the meat tag's
}

-- a word in the name that cancels a kind (never the others)
local KIND_SAFE = {
    corndog = { veg = true }, cornedbeef = { veg = true }, acorn = { veg = true }, popcorn = { veg = true },
    cornbread = { veg = true }, cornflour = { veg = true }, fruitsalad = { veg = true }, splitpea = { veg = true },
    pumpkinseed = { veg = true }, grapeleaves = { fruit = true }, crabapple = { fish = true },
    jellybean = { legume = true }, coffeebean = { legume = true }, vinegar = { grain = true },
    seed = { veg = true, grain = true },   -- a packet of carrot seeds is not a carrot, nor seed barley bread
    sheaf = { grain = true }, cornmeal = { veg = true }, chickpea = { veg = true },
    oilolive = { veg = true }, oilvegetable = { veg = true },
    lemongrass = { fruit = true }, jam = { fruit = true }, lemonbar = { fruit = true },
    dung = { meat = true }, feather = { meat = true }, buns = { meat = true },
}

-- the game's food type, whole lowercase name
local KIND_TYPES = {
    vegetables = "veg", vegetable = "veg", greens = "veg", mushroom = "veg", hotpepper = "veg",
    fruits = "fruit", berry = "fruit", citrus = "fruit",
    fish = "fish", seafood = "fish", roe = "fish",
    meat = "meat", beef = "meat", poultry = "meat", game = "meat", venison = "meat", insect = "meat", sausage = "meat",
    bacon = "meat", pork = "meat", rabbit = "meat", chicken = "meat", dogfood = "meat", catfood = "meat", stock = "meat",
    egg = "eggdairy", cheese = "eggdairy", milk = "eggdairy",
    bean = "legume", nut = "legume", seed = "legume",
    rice = "grain", bread = "grain", pasta = "grain",
}

DanTraits_FOOD_KINDS = { "fruit", "veg", "meat", "fish", "eggdairy", "legume", "grain" }

local kindMemo = {}   -- lowercase name -> { kind = true }

-- the kinds a name earns (meat, eggs and wheat from the name tags above)
local function kindsForName(name)
    local hit = kindMemo[name]
    if hit then return hit end
    hit = {}
    for kind, words in pairs(KIND_WORDS) do
        for _, word in ipairs(words) do
            if string.find(name, word, 1, true) then hit[kind] = true break end
        end
    end
    local tags = tagsForName(name)
    if tags.egg then hit.eggdairy = true end
    if tags.wheat then hit.grain = true end
    if tags.meat and not hit.fish then hit.meat = true end
    for word, kinds in pairs(KIND_SAFE) do
        if string.find(name, word, 1, true) then
            for kind in pairs(kinds) do hit[kind] = nil end
        end
    end
    if hit.fish then hit.meat = nil end
    kindMemo[name] = hit
    return hit
end

-- a safe word in the name cancels this kind
local function safeFor(name, kind)
    for word, kinds in pairs(KIND_SAFE) do
        if kinds[kind] and string.find(name, word, 1, true) then return true end
    end
    return false
end

function DanTraits_FoodKinds(item)
    local out = {}
    local tags = DanTraits_FoodTags(item)
    local name = ""
    pcall(function() name = string.lower(tostring(item:getType() or "")) end)
    if tags.rotten or (tags.junk and not string.find(name, "jerky", 1, true)) then return out end
    local counts, total = {}, 0
    local function count(kind)
        counts[kind] = (counts[kind] or 0) + 1
        total = total + 1
    end
    -- the item itself: its name, and its food type where the name says nothing of that kind
    local own = {}
    for kind in pairs(kindsForName(name)) do own[kind] = true end
    local ft
    pcall(function() ft = item:getFoodType() end)
    local byType = ft ~= nil and KIND_TYPES[string.lower(tostring(ft))] or nil
    -- (not the meat tag: that one also answers for a dish's ingredients, counted below)
    if byType and not safeFor(name, byType) and not (byType == "veg" and own.legume) and not (byType == "meat" and own.fish) then
        own[byType] = true
    end
    for _, kind in ipairs(DanTraits_FOOD_KINDS) do
        if own[kind] then count(kind) end
    end
    -- and what went into it
    forEachIngredient(item, function(short)
        local kinds = kindsForName(short)
        for _, kind in ipairs(DanTraits_FOOD_KINDS) do
            if kinds[kind] then count(kind) end
        end
    end)
    for kind, n in pairs(counts) do out[kind] = n / total end
    return out
end
