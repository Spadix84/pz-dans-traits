-- Loot for Project Zomboid Vitality Project.
-- Each mod item spawns as itself, weighted like the other prescription
-- bottles: common wherever medicine is kept, rare in pockets and bags.
-- Weights are relative to the other entries in the same list (for scale:
-- beta blockers are 1 in a bathroom cabinet, 20 in a doctor's bag, 0.1 on a
-- zombie). Insulin also turns up in fridges, where people keep it. Sun block
-- is not medicine: it is nearly as common as toothpaste (8 in a bathroom cabinet,
-- 15 on a toiletry shelf), and turns up in lockers, camping gear and glove boxes.
-- The Pill Caddy is uncommon (0.5 in a bathroom cabinet) and a found one may
-- have medication in it (CADDY_CONTENTS, registered as the container's own
-- distribution).
-- A spec may carry `boost` (every weight x this) and `sandbox` (a percent
-- option on top: 100 is the default, 0 none). Inhalers: x1.5 since
-- 2026-10-07, and sandbox InhalerLoot.
require "Items/ProceduralDistributions"
require "Items/Distributions"

-- The prescription bottles (anticonvulsants and the MS pills) are found in
-- the same places: this spread, times each bottle's own commonness.
local PRESCRIPTION = {
    procedural = {
        BathroomCabinet = 0.8, BathroomCounter = 0.4, BathroomShelf = 0.4,
        MedicalCabinet = 2, MedicalClinicDrugs = 4, MedicalStorageDrugs = 6, HospitalRoomShelves = 4,
        DoctorTools = 5, NurseTools = 2, AmbulanceDriverTools = 1, StoreShelfMedical = 2,
        SafehouseMedical = 5, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
        DerelictHouseDrugs = 0.5, DrugShackDrugs = 0.5, ArmyStorageMedical = 2, TestingLab = 3,
        KitchenRandom = 0.05,
    },
    suburbs = {
        { { "all", "medicine", "items" }, 0.8 },
        { { "all", "inventoryfemale", "items" }, 0.08 },
        { { "all", "inventorymale", "items" }, 0.08 },
        { { "MedicalCache1", "MedicalBox", "items" }, 3 },
    },
    bags = { HandbagsAndPurses = 0.02 },
    clutter = { ClosetItems = 0.01 },
}

local function prescription(name, commonness)
    local spec = { name = name, procedural = {}, suburbs = {}, bags = {}, clutter = {} }
    for list, weight in pairs(PRESCRIPTION.procedural) do spec.procedural[list] = weight * commonness end
    for _, s in ipairs(PRESCRIPTION.suburbs) do spec.suburbs[#spec.suburbs + 1] = { s[1], s[2] * commonness } end
    for list, weight in pairs(PRESCRIPTION.bags) do spec.bags[list] = weight * commonness end
    for list, weight in pairs(PRESCRIPTION.clutter) do spec.clutter[list] = weight * commonness end
    return spec
end

-- Over-the-counter medicine (the illness medicines, 2026-11-02): the
-- antihistamines' spread, every other bathroom and every pharmacy shelf,
-- times each one's own commonness.
local OTC = {
    procedural = {
        BathroomCabinet = 3, BathroomCounter = 1.5, BathroomShelf = 1.5,
        MedicalCabinet = 3, MedicalClinicDrugs = 3, MedicalStorageDrugs = 6, HospitalRoomShelves = 2,
        DoctorTools = 3, NurseTools = 2, AmbulanceDriverTools = 1, StoreShelfMedical = 5,
        SafehouseMedical = 4, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
        DerelictHouseDrugs = 1, DrugShackDrugs = 0.5, ArmyStorageMedical = 2, TestingLab = 1,
        KitchenRandom = 0.2,
    },
    suburbs = {
        { { "all", "medicine", "items" }, 2 },
        { { "all", "inventoryfemale", "items" }, 0.2 },
        { { "all", "inventorymale", "items" }, 0.15 },
        { { "MedicalCache1", "MedicalBox", "items" }, 4 },
    },
    bags = { HandbagsAndPurses = 0.05 },
    clutter = { ClosetItems = 0.02, GloveBoxItems = 0.3 },
}

local function overTheCounter(name, commonness)
    local spec = { name = name, procedural = {}, suburbs = {}, bags = {}, clutter = {} }
    for list, weight in pairs(OTC.procedural) do spec.procedural[list] = weight * commonness end
    for _, s in ipairs(OTC.suburbs) do spec.suburbs[#spec.suburbs + 1] = { s[1], s[2] * commonness } end
    for list, weight in pairs(OTC.bags) do spec.bags[list] = weight * commonness end
    for list, weight in pairs(OTC.clutter) do spec.clutter[list] = weight * commonness end
    return spec
end

-- The six illness medicines only ease what Catchable Illness brings, so with
-- that sandbox option off (the 1.5.2 default) they are left out of the loot.
local function illnessOnly(spec)
    spec.needs = "IllnessEnabled"
    return spec
end

local ITEMS = {
    {
        name = "DanTraits.Inhaler",
        boost = 1.5,
        sandbox = "InhalerLoot",
        -- ProceduralDistributions.list[name].items
        procedural = {
            BathroomCabinet = 1, BathroomCounter = 0.5, BathroomShelf = 0.5,
            MedicalCabinet = 2, MedicalClinicDrugs = 4, MedicalClinicOutfit = 0.5,
            MedicalStorageDrugs = 8, MedicalStorageOutfit = 0.5, HospitalRoomShelves = 6,
            DoctorTools = 10, NurseTools = 2, AmbulanceDriverTools = 2, StoreShelfMedical = 2,
            SafehouseMedical = 10, SafehouseMedical_Mid = 5, SafehouseMedical_Late = 2,
            DerelictHouseDrugs = 2, DrugShackDrugs = 2,
            ArmyStorageMedical = 4, ArmyBunkerMedical = 0.5, TestingLab = 4,
            KitchenRandom = 0.05, PrisonCellRandom = 0.05,
        },
        -- SuburbsDistributions: path into the table, then weight
        suburbs = {
            { { "all", "medicine", "items" }, 1 },
            { { "all", "inventoryfemale", "items" }, 0.1 },   -- zombie pockets
            { { "all", "inventorymale", "items" }, 0.1 },
            { { "Bag_FannyPackFront", "items" }, 0.01 },
            { { "Bag_FannyPackBack", "items" }, 0.01 },
            { { "MedicalCache1", "MedicalBox", "items" }, 5 },
        },
        bags = { HandbagsAndPurses = 0.02 },      -- BagsAndContainers[name].items
        clutter = { ClosetItems = 0.01 },         -- ClutterTables[name] (flat item/weight list)
    },
    {
        name = "DanTraits.InsulinPen",
        sandbox = "InsulinLoot",   -- pens, vials and syringes alike
        procedural = {
            BathroomCabinet = 0.5, MedicalCabinet = 1.5, MedicalClinicDrugs = 4,
            MedicalStorageDrugs = 8, HospitalRoomShelves = 4, DoctorTools = 6, NurseTools = 2,
            AmbulanceDriverTools = 3, StoreShelfMedical = 1.5,
            SafehouseMedical = 6, SafehouseMedical_Mid = 3, SafehouseMedical_Late = 1,
            ArmyStorageMedical = 3, ArmyBunkerMedical = 0.5, TestingLab = 3,
            FridgeGeneric = 0.3, FridgeRich = 0.5, FridgeOther = 0.3, FridgeTrailerPark = 0.3,
            FridgeHoarder = 0.5, FridgeMedical = 6, FridgeOffice = 0.2, FridgeBreakRoom = 0.2,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.5 },
            { { "all", "inventoryfemale", "items" }, 0.05 },
            { { "all", "inventorymale", "items" }, 0.05 },
            { { "MedicalCache1", "MedicalBox", "items" }, 4 },
        },
        bags = { HandbagsAndPurses = 0.01 },
        clutter = {},
    },
    {
        -- vials are stock: hospital and pharmacy storage and the medical fridges,
        -- seldom a home's bathroom or kitchen fridge
        name = "DanTraits.InsulinVial",
        sandbox = "InsulinLoot",
        procedural = {
            BathroomCabinet = 0.2, MedicalClinicDrugs = 3, MedicalStorageDrugs = 8,
            HospitalRoomShelves = 2, DoctorTools = 2, StoreShelfMedical = 1,
            SafehouseMedical = 3, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            ArmyStorageMedical = 3, TestingLab = 3,
            FridgeMedical = 8, FridgeGeneric = 0.15, FridgeRich = 0.2, FridgeHoarder = 0.3,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.3 },
            { { "MedicalCache1", "MedicalBox", "items" }, 3 },
        },
        bags = {},
        clutter = {},
    },
    {
        -- syringes: wherever medicine is kept, and where drugs are
        name = "DanTraits.InsulinSyringe",
        sandbox = "InsulinLoot",
        procedural = {
            BathroomCabinet = 0.8, MedicalCabinet = 2, MedicalClinicDrugs = 4, MedicalStorageDrugs = 8,
            HospitalRoomShelves = 4, DoctorTools = 6, NurseTools = 4, AmbulanceDriverTools = 4,
            StoreShelfMedical = 2, SafehouseMedical = 5, SafehouseMedical_Mid = 3, SafehouseMedical_Late = 2,
            ArmyStorageMedical = 3, TestingLab = 3, DerelictHouseDrugs = 2, DrugShackDrugs = 4,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.8 },
            { { "all", "inventoryfemale", "items" }, 0.03 },
            { { "all", "inventorymale", "items" }, 0.03 },
            { { "MedicalCache1", "MedicalBox", "items" }, 4 },
        },
        bags = { HandbagsAndPurses = 0.02 },
        clutter = {},
    },
    {
        name = "DanTraits.GlucoseMeter",
        procedural = {
            BathroomCabinet = 0.5, BathroomCounter = 0.3, MedicalCabinet = 1, MedicalClinicDrugs = 2,
            MedicalStorageDrugs = 3, HospitalRoomShelves = 3, DoctorTools = 4, NurseTools = 2,
            AmbulanceDriverTools = 3, StoreShelfMedical = 2,
            SafehouseMedical = 3, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            ArmyStorageMedical = 1, TestingLab = 2, DerelictHouseDrugs = 0.5,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.3 },
            { { "MedicalCache1", "MedicalBox", "items" }, 2 },
        },
        bags = { HandbagsAndPurses = 0.01 },
        clutter = { ClosetItems = 0.01 },
    },
    {
        name = "DanTraits.TestStrips",
        procedural = {
            BathroomCabinet = 0.8, BathroomCounter = 0.3, MedicalCabinet = 1.5, MedicalClinicDrugs = 4,
            MedicalStorageDrugs = 6, HospitalRoomShelves = 4, DoctorTools = 4, NurseTools = 2,
            AmbulanceDriverTools = 3, StoreShelfMedical = 3,
            SafehouseMedical = 4, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            ArmyStorageMedical = 2, TestingLab = 3, DerelictHouseDrugs = 0.5,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.5 },
            { { "all", "inventoryfemale", "items" }, 0.05 },
            { { "all", "inventorymale", "items" }, 0.05 },
            { { "MedicalCache1", "MedicalBox", "items" }, 3 },
        },
        bags = { HandbagsAndPurses = 0.02 },
        clutter = { ClosetItems = 0.01 },
    },
    {
        name = "DanTraits.Metformin",
        procedural = {
            BathroomCabinet = 1, BathroomCounter = 0.5, BathroomShelf = 0.5,
            MedicalCabinet = 2, MedicalClinicDrugs = 4, MedicalStorageDrugs = 8, HospitalRoomShelves = 4,
            DoctorTools = 6, NurseTools = 2, AmbulanceDriverTools = 1, StoreShelfMedical = 3,
            SafehouseMedical = 6, SafehouseMedical_Mid = 3, SafehouseMedical_Late = 1,
            DerelictHouseDrugs = 1, DrugShackDrugs = 1, ArmyStorageMedical = 2, TestingLab = 3,
            KitchenRandom = 0.05,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 1 },
            { { "all", "inventoryfemale", "items" }, 0.1 },
            { { "all", "inventorymale", "items" }, 0.1 },
            { { "MedicalCache1", "MedicalBox", "items" }, 4 },
        },
        bags = { HandbagsAndPurses = 0.02 },
        clutter = { ClosetItems = 0.01 },
    },
    prescription("DanTraits.Anticonvulsants", 1),   -- Epilepsy: like metformin, a little rarer
    prescription("DanTraits.Prednisone", 1.25),     -- MS: an everyday steroid, more common than most prescriptions
    prescription("DanTraits.Baclofen", 1.3),        -- MS, and the muscle relaxant for anyone (took in cyclobenzaprine's share, 2026-10-24)
    prescription("DanTraits.Amantadine", 0.75),     -- MS: a little rarer
    prescription("DanTraits.Sumatriptan", 0.8),     -- Migraines: new in the early 90s, a little rarer
    prescription("DanTraits.Nitroglycerin", 0.9),   -- Heart Condition: an old, common heart tablet
    prescription("DanTraits.Allopurinol", 0.9),     -- Gout: a common daily prescription (Age 2.0, 2026-10-31)
    prescription("DanTraits.Colchicine", 0.4),      -- Gout: the flare pill, rarer
    prescription("DanTraits.Levothyroxine", 1.0),   -- Underactive Thyroid: one of the commonest prescriptions there is
    -- the illness medicines (2026-11-02): cold medicine and the pink stuff in most houses in 1993
    illnessOnly(overTheCounter("DanTraits.NightColdLiquid", 1.2)),
    illnessOnly(overTheCounter("DanTraits.DayColdCapsules", 1.0)),
    illnessOnly(overTheCounter("DanTraits.CoughSyrup", 1.2)),
    illnessOnly(overTheCounter("DanTraits.BismuthLiquid", 1.2)),
    illnessOnly(overTheCounter("DanTraits.Dimenhydrinate", 0.6)),   -- motion sickness tablets: a travel kit, less often
    illnessOnly(prescription("DanTraits.Promethazine", 0.7)),       -- the prescription anti-nausea tablet
    {
        -- antihistamines: over the counter, in every other bathroom (Hay Fever)
        name = "DanTraits.Antihistamines",
        procedural = {
            BathroomCabinet = 3, BathroomCounter = 1.5, BathroomShelf = 1.5,
            MedicalCabinet = 3, MedicalClinicDrugs = 3, MedicalStorageDrugs = 6, HospitalRoomShelves = 2,
            DoctorTools = 3, NurseTools = 2, AmbulanceDriverTools = 1, StoreShelfMedical = 5,
            SafehouseMedical = 4, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            DerelictHouseDrugs = 1, DrugShackDrugs = 0.5, ArmyStorageMedical = 2, TestingLab = 1,
            KitchenRandom = 0.2,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 2 },
            { { "all", "inventoryfemale", "items" }, 0.2 },
            { { "all", "inventorymale", "items" }, 0.15 },
            { { "MedicalCache1", "MedicalBox", "items" }, 4 },
        },
        bags = { HandbagsAndPurses = 0.05 },
        clutter = { ClosetItems = 0.02, GloveBoxItems = 0.3 },
    },
    {
        -- anti-anxiety pills: the vanilla beta blocker's old job, found where
        -- prescriptions are, a little more often in a drug shack
        name = "DanTraits.Diazepam",
        procedural = {
            BathroomCabinet = 1, BathroomCounter = 0.5, BathroomShelf = 0.5,
            MedicalCabinet = 2, MedicalClinicDrugs = 4, MedicalStorageDrugs = 8, HospitalRoomShelves = 4,
            DoctorTools = 6, NurseTools = 2, AmbulanceDriverTools = 2, StoreShelfMedical = 3,
            SafehouseMedical = 5, SafehouseMedical_Mid = 3, SafehouseMedical_Late = 1,
            DerelictHouseDrugs = 2, DrugShackDrugs = 3, ArmyStorageMedical = 2, TestingLab = 2,
            KitchenRandom = 0.05, BedroomSidetable = 0.05,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 1 },
            { { "all", "inventoryfemale", "items" }, 0.1 },
            { { "all", "inventorymale", "items" }, 0.1 },
            { { "MedicalCache1", "MedicalBox", "items" }, 3 },
        },
        bags = { HandbagsAndPurses = 0.03 },
        clutter = { ClosetItems = 0.01 },
    },
    {
        -- the adrenaline auto-injector: rare, where emergencies are handled
        -- (ambulances, doctors' bags, hospitals), now and then where someone
        -- with an allergy kept one (a bathroom cabinet, a handbag)
        name = "DanTraits.AdrenalineInjector",
        procedural = {
            BathroomCabinet = 0.1, MedicalCabinet = 0.5, MedicalClinicDrugs = 1, MedicalStorageDrugs = 2,
            HospitalRoomShelves = 1, DoctorTools = 1.5, NurseTools = 1, AmbulanceDriverTools = 3,
            StoreShelfMedical = 0.5, SafehouseMedical = 1, SafehouseMedical_Mid = 0.5, ArmyStorageMedical = 1,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.2 },
            { { "MedicalCache1", "MedicalBox", "items" }, 0.5 },
        },
        bags = { HandbagsAndPurses = 0.01 },
        clutter = {},
    },
    {
        -- common, like the other toiletries (for scale: toothpaste is 10 in a
        -- bathroom cabinet and 20 on a shop's toiletry shelf, a comb 6)
        name = "DanTraits.Sunblock",
        procedural = {
            BathroomCabinet = 8, BathroomCounter = 8, BathroomCounterNoMeds = 8, BathroomShelf = 6,
            GigamartToiletries = 15, GasStoreToiletries = 12, PharmacyCosmetics = 10, GigamartCosmetics = 8,
            StoreShelfMedical = 4,
            PoolLockers = 15, GolfLockers = 8, BaseballLockers = 6, GymLockers = 4, FishingLockers = 6,
            SeasonalWorkerLockers = 8, RangerLockers = 6, SchoolLockers = 1, Locker = 1, LockerClassy = 2,
            CampingStoreGear = 10, CampingLockers = 8, CrateCamping = 6, FishingStoreGear = 6,
            SportStoreAccessories = 4,
            BedroomDresser = 1, BedroomSidetable = 1, DresserGeneric = 1,
        },
        suburbs = {
            { { "all", "inventoryfemale", "items" }, 0.2 },
            { { "all", "inventorymale", "items" }, 0.1 },
            { { "Bag_FannyPackFront", "items" }, 0.5 },
            { { "Bag_FannyPackBack", "items" }, 0.5 },
        },
        bags = { HandbagsAndPurses = 1 },
        clutter = { ClosetItems = 0.5, GloveBoxItems = 2 },
    },
    {
        -- clotting (styptic) powder: wherever bandages are kept, a little
        -- rarer than them, and where barbers, groomers and medics kept it
        -- (for scale: a bandage is 6 in a medicine cabinet, 30 over a first
        -- aid kit's list, disinfectant 4 there)
        name = "DanTraits.ClottingPowder",
        procedural = {
            BathroomCabinet = 0.5, MedicalCabinet = 3, StoreShelfMedical = 4,
            MedicalClinicTools = 4, MedicalStorageTools = 4, HospitalRoomShelves = 2,
            DoctorTools = 6, NurseTools = 4, AmbulanceDriverTools = 8,
            SafehouseMedical = 6, SafehouseMedical_Mid = 3, SafehouseMedical_Late = 1,
            ArmyStorageMedical = 6, ArmyBunkerMedical = 4,
            PetShopShelf = 4, CratePetSupplies = 4, SalonCounter = 2,
            HuntingLockers = 1, CampingStoreGear = 1,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 1 },
            { { "Bag_MedicalBag", "items" }, 10 },
            { { "MedicalCache1", "MedicalBox", "items" }, 4 },
        },
        bags = { FirstAidKit = 6 },
        clutter = {},
    },
    {
        name = "DanTraits.IronPills",
        procedural = {
            BathroomCabinet = 1.5, BathroomCounter = 0.5, BathroomShelf = 0.5,
            MedicalCabinet = 2, MedicalClinicDrugs = 3, MedicalStorageDrugs = 6, HospitalRoomShelves = 3,
            DoctorTools = 3, NurseTools = 2, StoreShelfMedical = 4,
            SafehouseMedical = 4, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            DerelictHouseDrugs = 1, ArmyStorageMedical = 1, TestingLab = 1,
            KitchenRandom = 0.1, CrateMedical = 2, GroceryBag = 0.05,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 1.5 },
            { { "all", "inventoryfemale", "items" }, 0.1 },
            { { "all", "inventorymale", "items" }, 0.05 },
            { { "MedicalCache1", "MedicalBox", "items" }, 3 },
        },
        bags = { HandbagsAndPurses = 0.03 },
        clutter = { ClosetItems = 0.01 },
    },
    {
        -- multivitamins (DanTraits_Nourishment.lua): a household thing, so more in
        -- bathrooms and kitchens and on shop shelves than in a hospital
        name = "DanTraits.Multivitamins",
        procedural = {
            BathroomCabinet = 3, BathroomCounter = 1, BathroomShelf = 1,
            MedicalCabinet = 2, MedicalClinicDrugs = 2, MedicalStorageDrugs = 3,
            StoreShelfMedical = 6, SafehouseMedical = 4, SafehouseMedical_Mid = 2, SafehouseMedical_Late = 1,
            KitchenRandom = 0.3, CrateMedical = 2, GroceryBag = 0.1,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 2 },
            { { "all", "inventoryfemale", "items" }, 0.1 },
            { { "all", "inventorymale", "items" }, 0.05 },
        },
        bags = { HandbagsAndPurses = 0.05 },
        clutter = {},
    },
    {
        -- not medicine here: it turns up rarely where the cigarettes are
        -- (for scale, a pack is 20 to 50 behind a tobacco counter, 4 on a bar)
        name = "DanTraits.NicotineGum",
        procedural = {
            StoreCounterTobacco = 1, GasStoreSpecial = 1, TobaccoStoreCigarettes = 2,
            BarCounterMisc = 0.2, MechanicShelfMisc = 0.1, JanitorMisc = 0.1,
            CarDealerDesk = 0.3, OfficeDeskStressed = 0.5, JackiesDesk = 0.2,
            SafehouseFood_Mid = 0.3, KitchenRandom = 0.03, BedroomSidetable = 0.05,
            SecurityDesk = 0.05, PrisonCellRandom = 0.05, StoreShelfMedical = 0.3,
        },
        suburbs = {
            { { "all", "inventoryfemale", "items" }, 0.005 },
            { { "all", "inventorymale", "items" }, 0.005 },
        },
        bags = { HandbagsAndPurses = 0.03 },
        clutter = { DeskItems = 0.1 },
    },
    {
        -- an uncommon find (about a tenth as often as a bottle of beta blockers,
        -- as often as a first aid kit): a weekly pill organiser in a medicine
        -- cabinet, a bedside drawer, a handbag, on the odd zombie's belt, or for
        -- sale on a pharmacy shelf. Found ones may have pills in them (CADDY_CONTENTS).
        name = "DanTraits.PillCaddy",
        procedural = {
            BathroomCabinet = 0.5, BathroomCounter = 0.3, BedroomSidetable = 0.2,
            MedicalCabinet = 1, MedicalClinicDrugs = 2, MedicalStorageDrugs = 1,
            StoreShelfMedical = 3, HospitalRoomShelves = 1, SafehouseMedical = 3,
        },
        suburbs = {
            { { "all", "medicine", "items" }, 0.5 },
            { { "all", "inventoryfemale", "items" }, 0.02 },   -- zombie pockets and belts
            { { "all", "inventorymale", "items" }, 0.02 },
        },
        bags = { HandbagsAndPurses = 0.1 },
        clutter = {},
    },
    {
        -- Living With Type 1: where health magazines are (vanilla's Magazine_Health
        -- is 10 to 20 in these lists, so about one in eight to ten of them), the
        -- medical shelves of bookstores and libraries, now and then a diabetic's
        -- bathroom or bedside.
        name = "DanTraits.InsulinMag",
        procedural = {
            HospitalMagazineRack = 2, MedicalOfficeDesk = 1.5, MedicalOfficeCounter = 1.5,
            WaitingRoomDesk = 1, StoreShelfMedical = 1, BookstoreMedical = 2, LibraryMedical = 2,
            LibraryMagazines = 0.5, MagazineRackMixed = 0.3, CrateMagazines = 0.3,
            BathroomShelf = 0.05, BedroomSidetable = 0.05,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    {
        -- The Insulin Papers: a medical history journal, as common as Living With
        -- Type 1 and in the same places, plus the labs
        name = "DanTraits.InsulinPapersMag",
        procedural = {
            HospitalMagazineRack = 2, MedicalOfficeDesk = 1.5, MedicalOfficeCounter = 1.5,
            WaitingRoomDesk = 1, StoreShelfMedical = 1, BookstoreMedical = 2, LibraryMedical = 2,
            LibraryMagazines = 0.5, MagazineRackMixed = 0.3, CrateMagazines = 0.3,
            BathroomShelf = 0.05, BedroomSidetable = 0.05, TestingLab = 1,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    {
        -- the Pharmacist's Handbook (DanTraits_FirstAid.lua): behind the pharmacy
        -- counter and in medical offices, the medical shelves of bookshops and
        -- libraries; rarer than the magazines
        name = "DanTraits.PharmacyHandbook",
        -- 2026-11-19: rare, not common (the user's word; the big Spiffo's 0.001 was
        -- tried the same day and was too rare to ever find). About a tenth to a
        -- quarter of what the medical magazines get. Likeliest on a doctor's own
        -- desk; a pharmacy has dozens of medical shelves, so each gets very little.
        procedural = {
            MedicalOfficeDesk = 0.5, MedicalOfficeCounter = 0.25, BookstoreMedical = 0.2, LibraryMedical = 0.2,
            MedicalClinicDrugs = 0.1, MedicalStorageDrugs = 0.1, StoreShelfMedical = 0.02,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    -- laundry (DanTraits_Laundry*.lua): the washboard where cleaning things are kept
    -- (bleach is 10 in a laundry room, for scale), fabric protector a little rarer
    -- than bleach in the same places, and in shoe shops
    {
        name = "DanTraits.Washboard",
        procedural = {
            LaundryCleaning = 4, GigamartHousewares = 1, GigamartCleaning = 0.5, JanitorCleaning = 0.5,
            StoreCounterCleaning = 0.3, StoreKitchenCleaning = 0.3, KitchenRandom = 0.05,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    {
        name = "DanTraits.FabricProtector",
        procedural = {
            LaundryCleaning = 4, GigamartCleaning = 4, JanitorCleaning = 2, StoreCounterCleaning = 1,
            StoreKitchenCleaning = 1, ClothingStoresShoes = 2, CampingStoreGear = 1, KitchenRandom = 0.1,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    -- dryer sheets: as common as bleach in a laundry room, stocked on cleaning shelves
    {
        name = "DanTraits.DryerSheets",
        procedural = {
            LaundryCleaning = 10, GigamartCleaning = 6, StoreCounterCleaning = 2, StoreKitchenCleaning = 1,
            GigamartHousewares = 1, JanitorCleaning = 0.5, KitchenRandom = 0.2,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
    -- noise-cancelling headphones: a premium thing in 1993, a fifth as common as
    -- ordinary headphones in an electronics store, and with the army's headsets
    -- and a therapist's desk
    {
        name = "DanTraits.NCHeadphones",
        procedural = {
            ElectronicStoreMusic = 4, ArmyStorageElectronics = 3, UniversityDesk_Therapy = 2,
            BandPracticeInstruments = 1, MusicStoreCDs = 1, CrateElectronics = 1,
            OfficeDeskHomeClassy = 0.3, LivingRoomShelfClassy = 0.2,
        },
        suburbs = {},
        bags = {},
        clutter = {},
    },
}

-- The five fitness magazines (DanTraits_FitnessData.lua): each this spread, so
-- the five together are as common in a gym locker as vanilla's health magazine
-- (10 there); fewer on sports shelves and magazine racks, now and then on a
-- living-room shelf.
local FITNESS_MAG_SPREAD = {
    GymLockers = 2, FitnessTrainer = 3, BoxingLockers = 1, PoolLockers = 1, ClosetSportsEquipment = 1,
    CrateSports = 1, SchoolGymSportsGear = 0.5, LibrarySports = 1, MagazineRackMixed = 0.5,
    CrateMagazines = 0.5, LibraryMagazines = 0.3, LivingRoomShelf = 0.02,
}
for _, name in ipairs({ "FitMagUpperLower", "FitMagPPL", "FitMagRun", "FitMagStrongman", "FitMagLimber" }) do
    local procedural = {}
    for list, weight in pairs(FITNESS_MAG_SPREAD) do procedural[list] = weight end
    ITEMS[#ITEMS + 1] = { name = "DanTraits." .. name, procedural = procedural, suburbs = {}, bags = {}, clutter = {} }
end

-- What a found Pill Caddy holds. The game rolls a container item's contents
-- from SuburbsDistributions[item type] (vanilla's Bag_ALICEpack_Army and
-- friends, FirstAidKit), so the caddy gets an entry under its type. Two
-- rolls at these odds: most caddies have a bottle or two, some are empty, a
-- shop one is usually empty (it is new stock, so the pharmacy shelf list
-- is not the one this reads; the game rolls contents by the item, not the
-- shelf). Most bottles come part-used as looted bottles do (SPAWN_TYPES in
-- DanTraits_Meds.lua); the three MS bottles come full.
local CADDY_CONTENTS = {
    rolls = 2,
    items = {
        "Base.Pills", 10,
        "Base.PillsVitamins", 6,
        "Base.PillsAntiDep", 4,
        "Base.PillsBeta", 4,
        "Base.PillsSleepingTablets", 4,
        "Base.Antibiotics", 2,
        "DanTraits.Anticonvulsants", 3,
        "DanTraits.Metformin", 3,
        "DanTraits.IronPills", 3,
        "DanTraits.Multivitamins", 4,
        "DanTraits.Diazepam", 2,
        "DanTraits.NicotineGum", 2,
        "DanTraits.Sumatriptan", 2,
        "DanTraits.Nitroglycerin", 2,
        "DanTraits.Prednisone", 1,
        "DanTraits.Baclofen", 2,
        "DanTraits.Amantadine", 1,
    },
}

-- Set an item's weight in one flat (name, weight, name, weight...) list: added
-- when it is not there, changed when it is, taken out at 0. Found by name each
-- time, never by a remembered place: other mods add to these lists too.
local function append(list, name, weight)
    if type(list) ~= "table" then return false end
    for i = #list - 1, 1, -2 do
        if list[i] == name then
            if weight > 0 then
                list[i + 1] = weight
            else
                table.remove(list, i + 1)
                table.remove(list, i)
            end
            return true
        end
    end
    if weight > 0 then
        table.insert(list, name)
        table.insert(list, weight)
    end
    return true
end

local function walk(root, path)
    local node = root
    for _, key in ipairs(path) do
        if type(node) ~= "table" then return nil end
        node = node[key]
    end
    return node
end

-- a spec's weights x its boost and its sandbox percent; 0 when the boolean
-- option it needs is off
local function lootScale(spec)
    if spec.needs and not DanTraits_SandboxOn(spec.needs) then return 0 end
    local k = spec.boost or 1
    if spec.sandbox then
        local pct = DanTraits_SandboxNum(spec.sandbox)   -- DanTraits_Util.lua (shared loads before server)
        if pct then k = k * math.max(0, pct) / 100 end
    end
    return k
end

local function addLoot(spec, again)
    local k = lootScale(spec)
    if again and k == spec.applied then return false end   -- as it was merged: nothing to put right
    local was = spec.applied
    spec.applied = k
    if k <= 0 and not (was and was > 0) then return again == true end   -- none wanted, none there
    local added, missing = 0, {}
    for name, weight in pairs(spec.procedural) do
        local entry = ProceduralDistributions and ProceduralDistributions.list and ProceduralDistributions.list[name]
        if entry and append(entry.items, spec.name, weight * k) then added = added + 1 else missing[#missing + 1] = name end
    end
    for _, s in ipairs(spec.suburbs) do
        local path, weight = s[1], s[2]
        if append(walk(SuburbsDistributions, path), spec.name, weight * k) then added = added + 1 else missing[#missing + 1] = table.concat(path, ".") end
    end
    for name, weight in pairs(spec.bags) do
        local entry = BagsAndContainers and BagsAndContainers[name]
        if entry and append(entry.items, spec.name, weight * k) then added = added + 1 else missing[#missing + 1] = "BagsAndContainers." .. name end
    end
    for name, weight in pairs(spec.clutter) do
        if append(ClutterTables and ClutterTables[name], spec.name, weight * k) then added = added + 1 else missing[#missing + 1] = "ClutterTables." .. name end
    end
    if again then return true end
    if not (isDebugEnabled and isDebugEnabled()) then return end
    print("[DanTraits] " .. spec.name .. " added to " .. added .. " loot lists" .. (#missing > 0 and ("; not found: " .. table.concat(missing, ", ")) or ""))
end

local function addCaddyContents()
    if type(SuburbsDistributions) ~= "table" or SuburbsDistributions.PillCaddy then return end
    SuburbsDistributions.PillCaddy = CADDY_CONTENTS
end

local function addAllLoot()
    for _, spec in ipairs(ITEMS) do addLoot(spec) end
    addCaddyContents()
end

-- The loot lists are merged before a continued save's sandbox options are read
-- (IsoWorld.init: the merge events, then SandboxOptions.load, then the loot is
-- parsed), so on Continue the options above were still the defaults. Catchable
-- Illness defaults to off, so its six medicines stopped spawning from a save's
-- second session on, and the Inhaler and Insulin Loot percents went back to 100.
-- Once the save's own options are in (OnInitGlobalModData) each spec is looked at
-- again; where its scale differs the weights are put right (added, changed or
-- taken out) and the game parses the lists once more. With the defaults nothing
-- differs and nothing is parsed twice.
local function fixLoot()
    local changed = false
    for _, spec in ipairs(ITEMS) do
        if spec.applied ~= nil and addLoot(spec, true) then changed = true end
    end
    if changed and ItemPickerJava and ItemPickerJava.Parse then ItemPickerJava.Parse() end
    return changed
end

Events.OnPreDistributionMerge.Add(addAllLoot)
Events.OnInitGlobalModData.Add(fixLoot)
