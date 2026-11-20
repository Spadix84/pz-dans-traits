-- Project Zomboid Vitality Project: the shared medication system.
--
-- One list of drugs (DanTraits_Drugs). Each trait asks this file how well a
-- character is covered instead of keeping its own pill bookkeeping, and the
-- tracking UI to come reads everything from here.
--
-- Daily drugs (beta blockers, anticonvulsants, metformin, baclofen,
-- amantadine) track two numbers:
--   level  what is in your system: every pill adds one, it halves every
--          halfH hours. Covered while it is at least onAt.
--   built  0..1, how well the drug works: it climbs for each minute you are
--          covered (full after buildDays) and slides back while you are not
--          (to nothing after fadeDays). The trait reads this as the effect.
-- So the first pill helps a little, a few days of regular doses give the full
-- effect, and a missed dose dents it instead of dropping you off a cliff.
-- A character who starts with the trait starts built up (DanTraits_MedStart).
--
-- Rescue drugs (diazepam, sumatriptan, nitroglycerin) and course drugs (prednisone, taken through an MS
-- flare) work at once: the effect is 1 while covered.
-- Regimen drugs keep their model in their trait file and lend it to this one
-- through state() (antidepressants: Depression's three-day streak). Supplements
-- (iron) only get the side effect roll here.
--
-- Daily drugs, and the antidepressant, also have a schedule (everyH: once a
-- day or every 12 hours) and the bottle they come in (item, for the name).
-- Every dose notes the time it went down (lastH, world hours), so the health
-- panel can say when each was last taken, and a character on one for a trait
-- they have gets the Medication moodle: due from DUE_EARLY_H before the
-- interval is up, missed once it has worn off and the effect is slipping.
--
-- Side effects: the first dose on each game day rolls the side effect chance
-- (sandbox MedSideEffectChance, percent, default 3; 0 turns them off). A hit
-- runs that drug's mild side effect for sideH hours. Too much (level above
-- overAt) runs its overdose effect for as long as the level stays up.
--
-- A drug can also do something every minute it is in the system, for anyone
-- who takes it (taking: prednisone's hunger, baclofen's drowsiness while
-- awake, amantadine's dry mouth), and say when it wears off (lapse, for those
-- with the trait in lapseTrait, or any of them when it is a list).
--
-- Effects are a small vocabulary, applied every minute while they run:
--   fatigue  tiredness added a minute      stress   stress added a minute
--   hunger   hunger added a minute         thirst   thirst added a minute
--   sick     food sickness floor (0..100; 30 shows the game's nausea moodle)
--   regen    endurance recovery x this     faint    chance a minute of fainting (awake)
-- overH: hours an overdose keeps running after the level falls back under
-- overAt (the quick-clearing drugs; the slow ones stay over long enough).
--   heart    (overdose) strain on the heart: Heart Condition's chest pain twice as likely
--
-- Vanilla beta blockers: their own effect (a large, short panic drop) is put
-- back the way it was after the pill, so they only do what this list says.
-- That panic drop belongs to diazepam now.
-- Vanilla antidepressants, the same (2026-11-19, with MedOffLabel on): the
-- game's lift in mood for anyone who swallows one is undone for a character
-- without Depression (Depression cancels its own, DanTraits_MDD.lua). An
-- antidepressant does nothing for a mood that is not depression.
--
-- What a drug does to a body, whoever takes it (2026-11-19, sandbox
-- MedOffLabel; off: none of this section runs). Two more places for effects:
--   taking  as before, for anyone it is in (now with the words below too);
--   off     only for a character WITHOUT the condition (none of the traits in
--           `needs`): what the drug does to someone who does not need it.
--           off.days: it creeps in over that many days of cover and fades as
--           slowly (s.off, 0..1: levothyroxine, prednisone's cost); without
--           it the block is at full strength while the drug is in.
-- More words, for both blocks. The first group are factors other systems ask
-- for (DanTraits_MedFactor(player, word), 1 when nothing says otherwise; the
-- hooks that use them are in DanTraits_MedsOff.lua):
--   panicRise   panic builds x this          fatigueRise  tiredness builds x this, awake
--   hungerRise  hunger builds x this         sleepWake    light wakes you x this
--   stiffFade   stiffness fades x this       woundHeal    a deep wound closes x this
--   infection   a wound infection grows x this (and is fought / this)
--   bloodCells  red cells rebuild x this     illCatch     every chance to catch an illness x this
--   fluCatch    the chance of the flu x this fluPace      the flu's course runs x this
--   angerFall   anger falls x this           regen        endurance recovery x this
-- and two that add up across drugs (DanTraits_MedSum):
--   steady      hands: + steadier, - shakier (fine work, the reload)
--   weight      kilos a day (down to MedsOff's floor)
-- heart (true: strain, as an overdose's) counts in an off block from half strength.
-- A drug with `habit` (diazepam) is counted by the day: after habit.days days
-- in a row, going habit.afterH hours without one starts a withdrawal of
-- habit.hours (habit.fx, the same words). Another dose ends it and keeps the
-- habit.
-- A drug with no level of its own gets one from rawHalfH / rawOnAt (the
-- antidepressant: its regimen stays Depression's; the level is for everyone
-- else), so this file knows it is in the body.
--
-- What a drug is, for the combinations (2026-11-19, DanTraits_MedMix.lua):
--   class       { name = weight }: the families the drug belongs to (sedative,
--               stimulant, pressure, serotonin, ...). The rules there are over
--               classes, so a new drug joins them by its tag.
--   classOwn    x the weight for a character who needs the drug (0.5 unless
--               given: a prescription the body is used to counts half)
--   classByOff  the weight follows the off block's strength (levothyroxine is
--               a stimulant only in a body that did not need it)
--   noLoad      never counts towards the pill load (the gum)
--
-- Mod data: meds[id] = { lvl, built, day (last game day dosed), lastH (world
-- hours at the last dose; nil on a save from before it was kept), sideMin
-- (minutes of side effect left), over (overdose running), overMin (minutes
-- of it left), off (0..1, the off block's strength), streak / hDay (days in a
-- row, and the last of them), wdMin (minutes of withdrawal left) }.
-- Old saves: the traits' own levels (hcBeta, epMeds, diaMedMinutes, msPred,
-- msBac, msAman) are carried across as each turns up.
-- Console: meds | meds take <id> | meds side <id>
require "DanTraits"

local notify = DanTraits_Notify

local SIDE_CHANCE_DEFAULT = 3          -- percent, on each day a drug is taken
local DUE_EARLY_H         = 2          -- a scheduled dose is due this many hours before its interval is up
local DZ_PANIC_RATE       = 0.6        -- diazepam: panic per 30fps tick, the vanilla beta blocker rate

-- The drug list. items: lower-case item types (getType) that are a dose.
-- treats: trait ids (or what it is for), for the tooltip and the UI. kind: daily | rescue | course | regimen | supplement.
-- everyH: hours between scheduled doses; item: the full type its name is read from.
DanTraits_Drugs = {
    beta = {
        items = { "pillsbeta" }, treats = { "heart" }, kind = "daily", everyH = 24, item = "Base.PillsBeta",
        halfH = 24, onAt = 0.5, overAt = 3, buildDays = 3, fadeDays = 3,   -- once a day, like metformin
        -- propranolol: the body's alarm is blunted and the hands are steadier, for anyone
        -- (the stamina cost is Heart Condition's hook, which already counts for anyone)
        -- steady 0.5: a rough stitch or bad splint x0.5, the reload x1.25 (MedsOff's MO_RELOAD)
        taking = { panicRise = 0.75, steady = 0.5 },
        needs = { "heart" },   -- no off block: who it is a prescription for (the combinations, the pill load)
        class = { pressure = 1, betablock = 1 },
        side = { regen = 0.8 }, sideH = 8,
        over = { fatigue = 0.0005, faint = 0.002 },
        lapse = "UI_DanTraits_HeartBetaLapse", lapseTrait = "heart",
    },
    anticonvulsant = {
        items = { "anticonvulsants" }, treats = { "epilepsy" }, kind = "daily", everyH = 12, item = "DanTraits.Anticonvulsants",
        halfH = 12, onAt = 0.5, overAt = 3, buildDays = 5, fadeDays = 3,
        -- without epilepsy: a mood stabiliser of sorts (calmer, slower to anger), drowsy and clumsy
        needs = { "epilepsy" },
        off = { days = 2, stress = -0.0003, angerFall = 1.3, fatigue = 0.0002, steady = -0.1 },
        class = { sedative = 1 },
        side = { fatigue = 0.0003 }, sideH = 8,
        over = { fatigue = 0.0012, regen = 0.7 },
        lapse = "UI_DanTraits_EpilepsyMedsLapse", lapseTrait = "epilepsy",
    },
    metformin = {
        items = { "metformin" }, treats = { "diabetes2" }, kind = "daily", everyH = 24, item = "DanTraits.Metformin",
        halfH = 24, onAt = 0.5, overAt = 3, buildDays = 2, fadeDays = 2,
        -- without diabetes: less appetite, and the weight slowly comes off
        needs = { "diabetes1", "diabetes2" },
        off = { days = 2, hungerRise = 0.92, weight = -0.03 },
        class = { biguanide = 1 },
        side = { sick = 30 }, sideH = 8,
        over = { sick = 50 },
    },
    antidepressant = {
        items = { "pillsantidep" }, treats = { "spiraling" }, kind = "regimen", everyH = 24, item = "Base.PillsAntiDep",
        -- without Depression: no lift (the game's own is put back the way it was
        -- after the pill, as the beta blocker's is: the pill hooks below), only
        -- lighter sleep and less appetite
        rawHalfH = 24, rawOnAt = 0.5,
        needs = { "spiraling" },
        off = { sleepWake = 1.3, hungerRise = 0.92 },
        class = { ssri = 1 },
        side = { sick = 30 }, sideH = 8,
        state = function(player)
            if not DanTraits_MddBenefit or not DanTraits_HasTrait(player, "spiraling") then return nil end
            local d = DanTraits_Data(player)
            return d.mddMedDays or 0, DanTraits_MddBenefit(player)
        end,
    },
    diazepam = {
        items = { "diazepam" }, treats = { "panic" }, kind = "rescue",
        halfH = 1.5, onAt = 0.5, overAt = 2.5,
        -- a sedative and a muscle relaxant for anyone; and a habit: five days in a
        -- row, then a day and a half without, and three days of withdrawal
        taking = { sleepWake = 0.6, stiffFade = 1.5 },
        class = { sedative = 1 },
        habit = { days = 5, afterH = 36, hours = 72, fx = { stress = 0.0008, sleepWake = 1.5, panicRise = 1.3 } },
        side = { fatigue = 0.0004 }, sideH = 6,
        overH = 3,   -- the overdose lasts at least this long after the level falls back
        over = { fatigue = 0.0015, regen = 0.7 },
    },
    iron = {
        items = { "ironpills" }, treats = { "anemia" }, kind = "supplement",
        -- a level, so the list knows a pill is in: without anaemia, blood lost comes back faster
        -- (Anaemic's own rebuild already reads the iron the pill gave)
        halfH = 24, onAt = 0.5,
        needs = { "anemia" },
        off = { bloodCells = 1.5 },
        side = { sick = 30 }, sideH = 4,
    },
    -- Multiple Sclerosis (DanTraits_MS.lua reads the effect)
    prednisone = {
        items = { "prednisone" }, treats = { "ms", "arthritis" }, kind = "course",
        halfH = 24, onAt = 0.5, overAt = 3,
        -- a steroid: aches ease and there is a lift, for anyone. Without a flare to
        -- treat, days of it also wear the body's defences down and keep you up
        taking = { hunger = 0.0002, stiffFade = 1.5, fatigueRise = 0.9 },
        needs = { "ms", "arthritis" },
        off = { days = 3, illCatch = 1.4, woundHeal = 0.8, infection = 1.25, sleepWake = 1.3 },
        class = { steroid = 1 },
        side = { stress = 0.001 }, sideH = 8,   -- the game eases stress itself: this nets about 0.05 an hour
        over = { stress = 0.001, hunger = 0.0004 },
        lapse = "UI_DanTraits_MSPredLapse", lapseTrait = { "ms", "arthritis" },
    },
    -- also the muscle relaxant for anyone (DanTraits_Relaxant.lua reads the
    -- cover): a sore back, a pulled muscle, stiffness. An old cyclobenzaprine
    -- bottle (no longer found, 2026-10-24) is a dose of it.
    baclofen = {
        items = { "baclofen", "cyclobenzaprine" }, treats = { "ms" }, kind = "daily", everyH = 12, item = "DanTraits.Baclofen",
        halfH = 12, onAt = 0.5, overAt = 3, buildDays = 2, fadeDays = 2,
        taking = { fatigue = 0.0001 },
        needs = { "ms" },
        class = { sedative = 1 },
        side = { regen = 0.85 }, sideH = 8,
        over = { fatigue = 0.0015, regen = 0.6 },
        lapse = "UI_DanTraits_MSBacLapse", lapseTrait = "ms",
    },
    amantadine = {
        items = { "amantadine" }, treats = { "ms" }, kind = "daily", everyH = 12, item = "DanTraits.Amantadine",
        halfH = 12, onAt = 0.5, overAt = 3, buildDays = 3, fadeDays = 3,
        -- it was a flu antiviral first: the flu is much harder to catch on it and
        -- runs its course faster, for anyone. Without MS: a mild stimulant, and it keeps you up
        taking = { thirst = 0.0001, fluCatch = 0.3, fluPace = 1.5 },
        needs = { "ms" },
        off = { fatigueRise = 0.92, sleepWake = 1.3 },
        side = { sick = 30 }, sideH = 6,
        over = { stress = 0.0015 },
        lapse = "UI_DanTraits_MSAmanLapse", lapseTrait = "ms",
    },
    -- Everything else that is taken. The trait files still do what each one is
    -- for (the inhaler's relief, the gum's craving, the game's own painkiller,
    -- sleeping and caffeine effects); the list adds the level, side effects and
    -- too many at once. The inhaler action doses anyone who uses it.
    inhaler = {
        items = { "inhaler" }, treats = { "asthma" }, kind = "rescue",
        halfH = 0.5, onAt = 0.5, overAt = 4,   -- five puffs close together
        -- healthy airways have nothing to open: shaky hands and a racing pulse
        needs = { "asthma" },
        off = { steady = -0.15, stress = 0.0005 },
        class = { stimulant = 1, bronchodilator = 1 },
        overH = 1,   -- the overdose lasts at least this long after the level falls back
        over = { stress = 0.002, heart = true },
    },
    nicotinegum = {
        items = { "nicotinegum" }, treats = { "smoker" }, kind = "rescue",
        halfH = 1, onAt = 0.5, overAt = 3,
        noLoad = true,
        side = { sick = 30 }, sideH = 2,
        overH = 2,   -- the overdose lasts at least this long after the level falls back
        over = { sick = 50 },
    },
    -- Migraines (DanTraits_Migraine.lua reads the cover and runs the day after)
    sumatriptan = {
        items = { "sumatriptan" }, treats = { "migraine" }, kind = "rescue",
        halfH = 2, onAt = 0.5, overAt = 2.5,   -- three close together
        -- it only works on a migraine: without one, heavy limbs and a tight chest
        needs = { "migraine" },
        off = { fatigue = 0.0003, regen = 0.9 },
        class = { serotonin = 1 },
        overH = 4,   -- the overdose lasts at least this long after the level falls back
        over = { stress = 0.002, heart = true },   -- chest tightness
    },
    nitroglycerin = {
        items = { "nitroglycerin" }, treats = { "heart" }, kind = "rescue",
        halfH = 1, onAt = 0.5, overAt = 1.5,   -- two within an hour (Heart Condition does the rest on the pill hook)
        -- a healthy heart's blood pressure drops: light-headed, and now and then the
        -- floor (the headache is Heart Condition's pill hook, for anyone)
        needs = { "heart" },
        off = { faint = 0.004, fatigue = 0.0003 },
        class = { pressure = 1 },
        overH = 1,   -- the overdose lasts at least this long after the level falls back
        over = { faint = 0.05, fatigue = 0.0005 },   -- the blood pressure drops
    },
    -- the Age 2.0 conditions (2026-10-31): Gout, Underactive Thyroid, Hay Fever
    allopurinol = {
        items = { "allopurinol" }, treats = { "gout" }, kind = "daily", everyH = 24, item = "DanTraits.Allopurinol",
        halfH = 24, onAt = 0.5, overAt = 3, buildDays = 3, fadeDays = 3,
        needs = { "gout" },
        side = { sick = 25 }, sideH = 6,
        over = { sick = 50 },
        lapse = "UI_DanTraits_GoutAlloLapse", lapseTrait = "gout",
    },
    colchicine = {
        items = { "colchicine" }, treats = { "gout" }, kind = "rescue",
        halfH = 12, onAt = 0.5, overAt = 2.5,
        -- with no gout to quiet it is only the gut that feels it
        needs = { "gout" },
        off = { sick = 25, thirst = 0.0003 },
        side = { sick = 40 }, sideH = 6,
        overH = 6,
        over = { sick = 70 },
    },
    levothyroxine = {
        items = { "levothyroxine" }, treats = { "thyroid" }, kind = "daily", everyH = 24, item = "DanTraits.Levothyroxine",
        halfH = 24, onAt = 0.5, overAt = 3, buildDays = 7, fadeDays = 7,
        -- a working thyroid pushed over: days of it and the body runs fast. Less
        -- tired and the weight comes off; ravenous, on edge, shaky, sleepless, the heart strained
        needs = { "thyroid" },
        off = { days = 5, fatigueRise = 0.85, hungerRise = 1.25, weight = -0.1, stress = 0.0004,
                sleepWake = 1.4, steady = -0.15, heart = true },
        class = { stimulant = 1 }, classByOff = true,   -- replacement for a thyroid that needs it
        side = { stress = 0.0005 }, sideH = 6,
        over = { stress = 0.001, heart = true },
        lapse = "UI_DanTraits_ThyroidLapse", lapseTrait = "thyroid",
    },
    antihistamine = {
        items = { "antihistamines" }, treats = { "hayfever" }, kind = "rescue",
        halfH = 8, onAt = 0.5, overAt = 3,
        taking = { fatigue = 0.0002, sleepWake = 0.7 },   -- drowsy while it works: it was sold as a sleep aid too
        needs = { "hayfever" },
        class = { sedative = 1 },
        overH = 4,
        over = { fatigue = 0.0008 },
    },
    -- symptom relief for the catchable illnesses (2026-11-02; DanTraits_Illness.lua
    -- reads the cover through DanTraits_IllnessRelief, DanTraits_Fever.lua the
    -- fever reducers): all on a 1993 shelf. They ease, they do not cure.
    bismuth = {   -- bismuth subsalicylate, the pink stomach liquid
        items = { "bismuthliquid" }, treats = { "nausea" }, kind = "rescue",
        halfH = 4, onAt = 0.5, overAt = 4,
        class = { nsaid = 1 },   -- a salicylate, as aspirin is
        overH = 4,
        over = { sick = 40, stress = 0.001 },   -- salicylate: queasy, ringing, on edge
    },
    dimenhydrinate = {   -- the motion sickness tablet
        items = { "dimenhydrinate" }, treats = { "nausea" }, kind = "rescue",
        halfH = 6, onAt = 0.5, overAt = 3,
        taking = { fatigue = 0.0003, sleepWake = 0.7 },   -- drowsy while it works, and harder to wake
        class = { sedative = 1 },
        side = { thirst = 0.0002 }, sideH = 6,   -- a dry mouth
        overH = 4,
        over = { fatigue = 0.0012, faint = 0.002 },
    },
    promethazine = {   -- prescription: the strongest, and very drowsy
        items = { "promethazine" }, treats = { "nausea" }, kind = "rescue",
        halfH = 10, onAt = 0.5, overAt = 2.5,
        taking = { fatigue = 0.0006, sleepWake = 0.5 },
        class = { sedative = 1 },
        overH = 6,
        over = { fatigue = 0.0015, faint = 0.003 },
    },
    nightcold = {   -- night-time cold and flu liquid: acetaminophen, dextromethorphan, doxylamine (and a quarter alcohol)
        items = { "nightcoldliquid" }, treats = { "cold" }, kind = "rescue",
        halfH = 6, onAt = 0.5, overAt = 3,
        taking = { fatigue = 0.0006, sleepWake = 0.6 },   -- made to put you to sleep
        class = { sedative = 1, serotonin = 1 },   -- the doxylamine, the dextromethorphan
        overH = 6,
        over = { fatigue = 0.0015, sick = 40 },   -- acetaminophen: too much is the liver
    },
    daycold = {   -- daytime cold and flu capsules: acetaminophen, dextromethorphan, pseudoephedrine
        items = { "daycoldcapsules" }, treats = { "cold" }, kind = "rescue",
        halfH = 5, onAt = 0.5, overAt = 3,
        taking = { fatigueRise = 0.9, hungerRise = 0.9, sleepWake = 1.3 },   -- the decongestant is a stimulant, cold or no cold
        class = { stimulant = 1, serotonin = 1 },
        side = { stress = 0.0005 }, sideH = 4,   -- the decongestant: jittery
        overH = 4,
        over = { stress = 0.002, heart = true, sick = 40 },
    },
    coughsyrup = {   -- DM cough syrup: dextromethorphan, guaifenesin
        items = { "coughsyrup" }, treats = { "cold" }, kind = "rescue",
        halfH = 5, onAt = 0.5, overAt = 3,
        class = { serotonin = 1 },
        overH = 4,
        over = { fatigue = 0.001, stress = 0.001 },   -- dizzy and strange
    },
    painkillers = {
        items = { "pills" }, treats = { "pain" }, kind = "rescue",
        halfH = 2, onAt = 0.5, overAt = 3.5,   -- four or more at once
        class = { nsaid = 1 },
        side = { sick = 30 }, sideH = 4,
        overH = 4,   -- the overdose lasts at least this long after the level falls back
        over = { sick = 60 },
    },
    sleepingtablets = {
        items = { "pillssleepingtablets" }, treats = { "sleep" }, kind = "rescue",
        halfH = 8, onAt = 0.5, overAt = 2.5,
        class = { sedative = 1 },
        side = { fatigue = 0.0003 }, sideH = 8,   -- taken at bedtime: groggy into the next day
        overH = 6,   -- the overdose lasts at least this long after the level falls back
        over = { fatigue = 0.0015, faint = 0.003 },
    },
    caffeinepills = {
        items = { "pillsvitamins" }, treats = { "tired" }, kind = "rescue",
        halfH = 5, onAt = 0.5, overAt = 3,
        class = { stimulant = 1 },
        overH = 3,   -- the overdose lasts at least this long after the level falls back
        over = { stress = 0.002, heart = true },
    },
    -- a multivitamin (2026-11-19; the game's own vitamin bottle is caffeine pills
    -- now): Nourishment reads it being in the body (DanTraits_Nourishment.lua),
    -- a day's fruit and vegetables covered in part. Not a medicine to the pill load.
    multivitamin = {
        items = { "multivitamins" }, treats = { "nutrition" }, kind = "supplement",
        halfH = 24, onAt = 0.5, overAt = 3,
        noLoad = true,
        overH = 4,
        over = { sick = 30 },
    },
    -- insulin: Diabetes keeps the doses (a low blood sugar is its overdose);
    -- listed so the tracking UI can show the doses on board
    insulin = {
        items = { "insulinpen", "insulinvial" }, treats = { "diabetes1", "diabetes2" }, kind = "regimen",
        state = function(player)
            local d = DanTraits_Data(player)
            local doses = 0
            for _, shot in ipairs(d.diaInsulin or {}) do doses = doses + (shot.dose or 0) end
            return doses, 0
        end,
    },
}

-- lower-case item type -> drug id
local byItem = {}
for id, drug in pairs(DanTraits_Drugs) do
    for _, item in ipairs(drug.items or {}) do byItem[item] = id end
end

function DanTraits_DrugOfItem(kind)
    return byItem[string.lower(tostring(kind or ""))]
end

local function medsOf(d)
    d.meds = d.meds or {}
    return d.meds
end

local function stateOf(d, id)
    local m = medsOf(d)
    m[id] = m[id] or { lvl = 0, built = 0 }
    return m[id]
end

local hoursNow = DanTraits_WorldHours
local today = DanTraits_WorldDay

local function sideChance() return math.max(0, DanTraits_SandboxNum("MedSideEffectChance", SIDE_CHANCE_DEFAULT)) end

-- Old saves kept their own levels; carry each across the first time it turns
-- up, so nobody loses cover on update (a protecting level counts as fully
-- built up). Checked every time: the MS levels came later than the rest.
local OLD_KEYS = { hcBeta = "beta", epMeds = "anticonvulsant", msPred = "prednisone", msBac = "baclofen", msAman = "amantadine" }

local function migrate(d)
    local function carry(id, lvl)
        if not lvl or lvl <= 0 then return end
        local s = stateOf(d, id)
        s.lvl = math.max(s.lvl, lvl)
        if lvl >= DanTraits_Drugs[id].onAt then s.built = 1 end
    end
    for key, id in pairs(OLD_KEYS) do
        if d[key] ~= nil then
            carry(id, tonumber(d[key]))
            d[key] = nil
        end
    end
    if d.diaMedMinutes ~= nil then
        if d.diaMedMinutes > 0 then carry("metformin", d.diaMedMinutes / 1440) end
        d.diaMedMinutes = nil
    end
    -- cyclobenzaprine was folded into baclofen (2026-10-24): what is in the system carries across
    if d.meds and d.meds.cyclobenzaprine then
        local lvl = tonumber(d.meds.cyclobenzaprine.lvl) or 0
        d.meds.cyclobenzaprine = nil
        if lvl > 0 then
            local s = stateOf(d, "baclofen")
            s.lvl = math.max(s.lvl or 0, lvl)
        end
    end
end

-- Reading ---------------------------------------------------------------------

-- what is in the system now, and how built up (0..1)
function DanTraits_MedState(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug or not player then return 0, 0 end
    if drug.state then
        -- nil: the regimen is not this character's (an antidepressant without
        -- Depression), so the level this file keeps is the answer
        local lvl, built = drug.state(player)
        if lvl ~= nil or not drug.rawHalfH then return lvl or 0, built or 0 end
    end
    local d = DanTraits_Data(player)
    migrate(d)
    local s = medsOf(d)[id]
    if not s then return 0, 0 end
    return s.lvl or 0, s.built or 0
end

-- enough in the system to count as a dose that is working
function DanTraits_MedCovered(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug or not drug.onAt then return false end
    local lvl = DanTraits_MedState(player, id)
    return lvl >= drug.onAt
end

-- the good side of a drug's moodle, the same rule for every drug that shows
-- one: 0 not in the system, 1 in the system but still building up (the
-- paler green), 2 fully built up (the full green). A rescue drug has no
-- build-up, so it is 2 whenever it is in the system.
function DanTraits_MedMoodle(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug or not DanTraits_MedCovered(player, id) then return 0 end
    if drug.buildDays then
        local _, built = DanTraits_MedState(player, id)
        if built < 1 then return 1 end
    end
    return 2
end

-- Off-label: what a drug does to a body, whoever takes it ---------------------------
local OFF_HEART_AT = 0.5   -- an off block's heart strain counts from this strength

local function offLabelOn() return DanTraits_SandboxOn("MedOffLabel") end
DanTraits_MedOffLabelOn = offLabelOn

-- the character has the condition the drug is for (any trait in `needs`)
local function needsIt(player, drug)
    for _, key in ipairs(drug.needs or {}) do
        if DanTraits_HasTrait(player, key) then return true end
    end
    return false
end
function DanTraits_MedNeeds(player, id)
    local drug = DanTraits_Drugs[id]
    return drug ~= nil and player ~= nil and needsIt(player, drug)
end

-- in the body by the level this file keeps (a regimen drug's own state aside)
local function inBody(drug, s)
    local at = drug.onAt or drug.rawOnAt
    return at ~= nil and (s.lvl or 0) >= at
end

-- in the body now, by the level this file keeps (the combinations read it)
function DanTraits_MedInBody(player, id)
    local drug = DanTraits_Drugs[id]
    local d = player and player:getModData().DanTraits
    local s = d and d.meds and d.meds[id]
    return drug ~= nil and s ~= nil and inBody(drug, s)
end

-- 0..1: how strongly a drug's off block is running for this character
function DanTraits_MedOffStrength(player, id)
    local d = player and player:getModData().DanTraits
    local s = d and d.meds and d.meds[id]
    if not s or not offLabelOn() then return 0 end
    return s.off or 0
end

-- every drug's say on one word, as (kind, value, strength): kind "taking" or
-- "off" (strength 0..1) or "habit" (a withdrawal running)
local function eachWord(player, word, fn)
    local d = player and player:getModData().DanTraits
    if not d then return end
    if d.meds and offLabelOn() then
        for id, s in pairs(d.meds) do
            local drug = DanTraits_Drugs[id]
            if drug then
                if drug.taking and drug.taking[word] ~= nil and inBody(drug, s) then fn(drug.taking[word], 1) end
                if drug.off and drug.off[word] ~= nil and (s.off or 0) > 0 then fn(drug.off[word], s.off) end
                if drug.habit and drug.habit.fx[word] ~= nil and (s.wdMin or 0) > 0 then fn(drug.habit.fx[word], 1) end
            end
        end
    end
    -- a combination running (DanTraits_MedMix.lua) speaks the same words
    if d.medMix and DanTraits_MedMixEach then DanTraits_MedMixEach(player, d, word, fn) end
end

-- a factor word: every drug's multiplier, each scaled by its strength (1: nothing to say)
function DanTraits_MedFactor(player, word)
    local k = 1
    eachWord(player, word, function(value, strength) k = k * (1 + (value - 1) * strength) end)
    return k
end

-- a summed word (steady, weight)
function DanTraits_MedSum(player, word)
    local sum = 0
    eachWord(player, word, function(value, strength) sum = sum + value * strength end)
    return sum
end

-- a withdrawal running (the habit's drug id), or nil
function DanTraits_MedWithdrawal(player)
    local d = player and player:getModData().DanTraits
    if not d or not d.meds then return nil end
    for id, s in pairs(d.meds) do
        if (s.wdMin or 0) > 0 then return id end
    end
    return nil
end

-- a stimulant overdose running (the inhaler, caffeine pills), or a drug that
-- pushes a healthy body's heart (levothyroxine without the condition): Heart Condition reads it
function DanTraits_MedHeartStrain(player)
    local d = player and DanTraits_Data(player)
    if not d then return false end
    for id, s in pairs(d.meds or {}) do
        local drug = DanTraits_Drugs[id]
        if s.over and drug and drug.over and drug.over.heart then return true end
        if drug and drug.off and drug.off.heart and (s.off or 0) >= OFF_HEART_AT and offLabelOn() then return true end
    end
    -- stimulants adding up (DanTraits_MedMix.lua)
    if DanTraits_MedMixHeart and DanTraits_MedMixHeart(player, d) then return true end
    return false
end

-- 0..1: how well the drug is working right now
function DanTraits_MedEffect(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug then return 0 end
    -- no build-up (rescue and course drugs): it works fully while it is in the system
    if not drug.buildDays and not drug.state then return DanTraits_MedCovered(player, id) and 1 or 0 end
    local _, built = DanTraits_MedState(player, id)
    return built
end

-- Scheduled doses ----------------------------------------------------------------

-- the character has the trait (or any of the traits): who gets a drug's lapse notice, and whose schedule it is on
local function hasLapseTrait(player, lapseTrait)
    if not lapseTrait then return true end
    if type(lapseTrait) == "table" then
        for _, key in ipairs(lapseTrait) do if DanTraits_HasTrait(player, key) then return true end end
        return false
    end
    return DanTraits_HasTrait(player, lapseTrait)
end

-- hours since the last dose went down, or nil (never taken, or a save from before it was noted)
function DanTraits_MedSince(player, id)
    local d = player and DanTraits_Data(player)
    local s = d and d.meds and d.meds[id]
    if not s or not s.lastH then return nil end
    return math.max(0, hoursNow() - s.lastH)
end

-- in the system: a regimen drug by its own state (the coverage left), the rest by onAt
local function inSystem(drug, lvl)
    if drug.onAt then return lvl >= drug.onAt end
    return lvl > 0
end

-- hours until the next scheduled dose is due (0 once it is), or nil when the last one was not noted
function DanTraits_MedNextIn(player, id)
    local drug = DanTraits_Drugs[id]
    local since = DanTraits_MedSince(player, id)
    if not drug or not drug.everyH or not since then return nil end
    return math.max(0, drug.everyH - DUE_EARLY_H - since)
end

-- in the system now, by the drug's own measure
function DanTraits_MedInSystem(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug then return false end
    -- a regimen that is not this character's (an antidepressant without Depression) is in
    -- for as long as its raw level says, the line its off block runs to; "any trace at all"
    -- listed one pill for most of a week
    if drug.rawOnAt and drug.state and drug.state(player) == nil then return DanTraits_MedInBody(player, id) end
    return inSystem(drug, (DanTraits_MedState(player, id)))
end

-- 0 nothing to do, 1 the next dose is due, 2 it has worn off while the effect
-- is still there to lose (once that is all gone you are off it: nothing)
function DanTraits_MedDue(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug or not drug.everyH or not player then return 0 end
    local lvl, built = DanTraits_MedState(player, id)
    if not inSystem(drug, lvl) then return built > 0 and 2 or 0 end
    local nextIn = DanTraits_MedNextIn(player, id)
    if nextIn and nextIn <= 0 then return 1 end
    return 0
end

-- the scheduled drugs for the traits this character has, by id
function DanTraits_MedSchedule(player)
    local out = {}
    if not player then return out end
    for id, drug in pairs(DanTraits_Drugs) do
        if drug.everyH and hasLapseTrait(player, drug.treats) then out[#out + 1] = id end
    end
    table.sort(out)
    return out
end

-- the Medication moodle: the worst of the character's scheduled drugs
function DanTraits_MedDueLevel(player)
    local worst = 0
    for _, id in ipairs(DanTraits_MedSchedule(player)) do worst = math.max(worst, DanTraits_MedDue(player, id)) end
    return worst
end

-- Dosing ------------------------------------------------------------------------

local function rollSide(player, d, id)
    local drug = DanTraits_Drugs[id]
    if not drug.side then return end
    local s = stateOf(d, id)
    local day = today()
    if s.day == day then return end
    s.day = day
    local chance = tonumber(DanTraits_RunHooks("medSideChance", sideChance() / 100, player, id)) or 0   -- Cast Iron
    if DanTraits_Roll(chance) then
        s.sideMin = (drug.sideH or 8) * 60
        notify(player, "UI_DanTraits_MedSide_" .. id)
    end
end

-- a dose of a drug (amount in pills, default 1); returns the new level
function DanTraits_MedTake(player, id, amount)
    local drug = DanTraits_Drugs[id]
    if not drug or not player then return 0 end
    local d = DanTraits_Data(player)
    migrate(d)
    rollSide(player, d, id)
    local s = stateOf(d, id)
    s.lastH = hoursNow()
    if drug.habit then
        -- the habit counts days in a row; a dose answers a withdrawal and keeps the habit
        local day = today()
        if s.hDay ~= day then
            s.streak = (s.hDay == day - 1) and (s.streak or 0) + 1 or 1
            s.hDay = day
        end
        if (s.wdMin or 0) > 0 then
            s.wdMin = nil
            s.streak = math.max(s.streak or 0, drug.habit.days)
        end
    end
    if DanTraits_FrameWake then DanTraits_FrameWake(player) end   -- a pill can put a system onto the frames (diazepam, a stamina side effect)
    if not (drug.halfH or drug.rawHalfH) then return 0 end
    -- how much of the dose gets in (DanTraits_MedMix.lua: iron in the gut blocks levothyroxine)
    local dose = tonumber(DanTraits_RunHooks("medDose", amount or 1, player, id, d)) or (amount or 1)
    s.lvl = (s.lvl or 0) + dose
    s.dose, s.blocked = dose, nil   -- what got in, for a blocker swallowed soon after
    return s.lvl
end

-- a new character who has been on this drug for years: dosed this morning, fully built up
function DanTraits_MedStart(player, id)
    local drug = DanTraits_Drugs[id]
    if not drug or not drug.halfH or not player then return end
    local d = DanTraits_Data(player)
    migrate(d)
    local s = stateOf(d, id)
    s.lvl = math.max(s.lvl or 0, 1)
    s.built = 1
    s.day = today()
    s.lastH = hoursNow()
end

-- Every minute -------------------------------------------------------------------

-- k: the strength the block runs at (an off block creeping in), 1 when not given
local function applyEffect(player, d, fx, awakeOnly, k)
    k = k or 1
    local stats = player:getStats()
    if fx.fatigue and not (awakeOnly and DanTraits_Asleep(player)) then DanTraits_StatAdd(stats, CharacterStat.FATIGUE, fx.fatigue * k) end
    if fx.stress then DanTraits_StatAdd(stats, CharacterStat.STRESS, fx.stress * k) end
    if fx.hunger then DanTraits_StatAdd(stats, CharacterStat.HUNGER, fx.hunger * k) end
    if fx.thirst then DanTraits_StatAdd(stats, CharacterStat.THIRST, fx.thirst * k) end
    if fx.sick then pcall(function() DanTraits_FloorUp(stats, CharacterStat.FOOD_SICKNESS, fx.sick * k, 1) end) end
    if fx.faint and DanTraits_PassOut and not DanTraits_Asleep(player) and not (DanTraits_IsPassedOut and DanTraits_IsPassedOut(player))
        and DanTraits_Roll(fx.faint * k) then
        DanTraits_PassOut(player, DanTraits_RandRange(2, 5), "UI_DanTraits_ComeTo", false)
    end
end

DanTraits_MedApplyFx = applyEffect   -- the combinations add their minute with the same words

-- the off block: its strength for a character without the condition (at once,
-- or creeping in over off.days of cover and out again as slowly), then what it
-- adds this minute. Nothing for a character who needs the drug.
local function updateOff(player, d, drug, s)
    local off = drug.off
    if not off or not offLabelOn() or needsIt(player, drug) then s.off = nil return end
    local on = inBody(drug, s)
    if off.days then
        local step = 1 / (off.days * 1440)
        local e = (s.off or 0) + (on and step or -step)
        s.off = e > 0 and math.min(1, e) or nil
    else
        s.off = on and 1 or nil
    end
    if s.off then applyEffect(player, d, off, true, s.off) end
end

-- the habit: days in a row, then too long without, and the withdrawal runs its hours
local function updateHabit(player, d, id, drug, s)
    local habit = drug.habit
    if not habit then return end
    if not offLabelOn() then s.wdMin = nil return end
    if (s.wdMin or 0) > 0 then
        s.wdMin = s.wdMin - 1
        applyEffect(player, d, habit.fx, true)
        if s.wdMin <= 0 then
            s.wdMin, s.streak, s.hDay = nil, nil, nil
            DanTraits_NotifyGood(player, "UI_DanTraits_MedWithdrawOver_" .. id)
        end
        return
    end
    if (s.streak or 0) <= 0 or not s.lastH then return end
    if hoursNow() - s.lastH < habit.afterH then return end
    if s.streak >= habit.days then
        s.wdMin = habit.hours * 60
        notify(player, "UI_DanTraits_MedWithdraw_" .. id)
        if DanTraits_FrameWake then DanTraits_FrameWake(player) end
    else
        s.streak, s.hDay = nil, nil   -- not long enough to be a habit: forgotten
    end
end

local function updateDrug(player, d, id, drug, s)
    local was = drug.onAt and (s.lvl or 0) >= drug.onAt
    local half = drug.halfH or drug.rawHalfH
    if half and (s.lvl or 0) > 0 then
        -- a daily or course drug's half-life is the body's (Age: the old clear it
        -- slower, a dose holds longer); a rescue drug is left alone
        local halfH = half
        if drug.kind == "daily" or drug.kind == "course" then
            local h = tonumber(DanTraits_RunHooks("medHalfLife", halfH, player, id, drug))
            if h and h > 0 then halfH = h end
        end
        s.lvl = s.lvl * 0.5 ^ (1 / (halfH * 60))
        if s.lvl < 0.01 then s.lvl = 0 end
    end
    local covered = drug.onAt and (s.lvl or 0) >= drug.onAt
    if was and not covered and drug.lapse and hasLapseTrait(player, drug.lapseTrait) then
        notify(player, drug.lapse)
    end
    if covered and drug.taking then applyEffect(player, d, drug.taking, true) end
    updateOff(player, d, drug, s)
    updateHabit(player, d, id, drug, s)
    if drug.buildDays then
        if (s.lvl or 0) >= drug.onAt then
            s.built = math.min(1, (s.built or 0) + 1 / (drug.buildDays * 1440))
        elseif (s.built or 0) > 0 then
            s.built = math.max(0, s.built - 1 / ((drug.fadeDays or drug.buildDays) * 1440))
        end
    end
    if (s.sideMin or 0) > 0 then
        s.sideMin = s.sideMin - 1
        if sideChance() > 0 then applyEffect(player, d, drug.side) end
        if s.sideMin <= 0 then s.sideMin = nil end
    end
    -- too many: runs while the level is over, and for overH hours after it falls
    -- back (a quick-clearing drug would otherwise be over in minutes)
    local overAt = drug.overAt and tonumber(DanTraits_RunHooks("medOverAt", drug.overAt, player, id)) or drug.overAt   -- Cast Iron
    local above = drug.over and overAt and (s.lvl or 0) > overAt
    if above then
        if drug.overH then s.overMin = drug.overH * 60 end
    elseif (s.overMin or 0) > 0 then
        s.overMin = s.overMin - 1
        if s.overMin <= 0 then s.overMin = nil end
    end
    local over = above or (s.overMin or 0) > 0
    if over and not s.over then notify(player, "UI_DanTraits_MedOver_" .. id) end
    s.over = over or nil
    if over then applyEffect(player, d, drug.over) end
end

local function updateMedsMinute(player, d)
    migrate(d)
    if not d.meds then return end
    for id, s in pairs(d.meds) do
        local drug = DanTraits_Drugs[id]
        if drug then updateDrug(player, d, id, drug, s) end
    end
end

-- the endurance recovery cuts of whatever side or overdose effect is running
DanTraits_AddHook("enduranceRegen", function(delta, player, d)
    if not d or not d.meds then return nil end
    local k = 1
    for id, s in pairs(d.meds) do
        local drug = DanTraits_Drugs[id]
        if drug then
            if (s.sideMin or 0) > 0 and drug.side and drug.side.regen and sideChance() > 0 then k = k * drug.side.regen end
            if s.over and drug.over and drug.over.regen then k = k * drug.over.regen end
        end
    end
    k = k * DanTraits_MedFactor(player, "regen")   -- a drug taken without the condition (sumatriptan)
    if k == 1 then return nil end
    return delta * k
end)

-- Diazepam: the vanilla beta blocker's panic drop, while it is in the system
local function updateMedsFrame(player, d)
    if not d or not d.meds or not d.meds.diazepam then return end
    if not DanTraits_MedCovered(player, "diazepam") or DanTraits_Asleep(player) then return end
    DanTraits_PanicDecay(player:getStats(), DZ_PANIC_RATE)
end

-- Pills ----------------------------------------------------------------------------

-- vanilla beta blockers: keep the timers as they were before the pill (the
-- pill action reaches us before and after the vanilla effect)
local betaBefore = {}
local depressBefore = {}   -- the same for the antidepressant's lift

DanTraits_AddHook("prePill", function(_, player, kind)
    local k = string.lower(tostring(kind or ""))
    if k == "pillsbeta" then
        pcall(function() betaBefore[player] = { player:getBetaEffect(), player:getBetaDelta() } end)
    elseif k == "pillsantidep" then
        pcall(function() depressBefore[player] = { player:getDepressEffect(), player:getDepressDelta() } end)
    end
    return nil
end)

DanTraits_AddHook("pill", function(_, player, kind)
    local id = DanTraits_DrugOfItem(kind)
    if not id then return nil end
    if id == "beta" then
        local snap = betaBefore[player]
        betaBefore[player] = nil
        if snap then
            pcall(function()
                player:setBetaEffect(snap[1])
                player:setBetaDelta(snap[2])
            end)
        end
    elseif id == "antidepressant" then
        local snap = depressBefore[player]
        depressBefore[player] = nil
        if snap and offLabelOn() and not needsIt(player, DanTraits_Drugs[id]) then
            pcall(function()
                player:setDepressEffect(snap[1])
                player:setDepressDelta(snap[2])
            end)
        end
    end
    DanTraits_MedTake(player, id, 1)
    return nil
end)

-- Item scripts ----------------------------------------------------------------------
-- Vanilla bottles of the daily drugs hold 30 pills like ours, and every
-- medicine the system knows says what it treats and what it can do to you.
local VANILLA_ITEMS = {
    { "Base.PillsBeta", "Tooltip_DanTraits_PillsBeta", 30 },
    { "Base.PillsAntiDep", "Tooltip_DanTraits_PillsAntiDep", 30 },
    { "Base.Pills", "Tooltip_DanTraits_Painkillers" },
    { "Base.PillsSleepingTablets", "Tooltip_DanTraits_SleepingTablets" },
    { "Base.PillsVitamins", "Tooltip_DanTraits_Vitamins" },
}

function DanTraits_MedPatchScripts()
    local sm
    pcall(function() sm = getScriptManager() end)
    if not sm then pcall(function() sm = ScriptManager.instance end) end
    if not sm then return end
    for _, v in ipairs(VANILLA_ITEMS) do
        pcall(function()
            local item = sm:getItem(v[1])
            if not item then return end
            item:DoParam("Tooltip = " .. v[2])
            -- the game counts a bottle's pills as 1 / UseDelta rounded down, so
            -- 1/30 itself (0.0333...4 as a float) gives 29: cut it to four places
            if v[3] then item:DoParam("UseDelta = " .. string.format("%.4f", math.floor(10000 / v[3]) / 10000)) end
        end)
    end
end

-- Bottles turn up partly used (vanilla does the same for foraged ones): a
-- fresh spawn of one of the mod's medicines keeps 30% to 100% of its doses.
-- Two part bottles of the same kind merge with vanilla's own Merge option,
-- as any drainable without cantBeConsolided does.
local SPAWN_TYPES = {
    ["DanTraits.Anticonvulsants"] = true, ["DanTraits.Metformin"] = true, ["DanTraits.IronPills"] = true,
    ["DanTraits.Diazepam"] = true, ["DanTraits.NicotineGum"] = true, ["DanTraits.Inhaler"] = true,
    ["DanTraits.Sumatriptan"] = true, ["DanTraits.Nitroglycerin"] = true,
    ["DanTraits.Allopurinol"] = true, ["DanTraits.Colchicine"] = true, ["DanTraits.Levothyroxine"] = true,
    ["DanTraits.Antihistamines"] = true,
    ["DanTraits.BismuthLiquid"] = true, ["DanTraits.Dimenhydrinate"] = true, ["DanTraits.Promethazine"] = true,
    ["DanTraits.NightColdLiquid"] = true, ["DanTraits.DayColdCapsules"] = true, ["DanTraits.CoughSyrup"] = true,
    ["DanTraits.Multivitamins"] = true,
}

function DanTraits_MedRandomFill(item)
    local done = false
    pcall(function()
        local md = item:getModData()
        if md.DanTraitsFilled then done = true return end
        md.DanTraitsFilled = true
    end)
    if done then return false end
    -- setUsedDelta takes the fraction left, as vanilla's own random fills use it
    local frac = (30 + ZombRand(71)) / 100
    pcall(function() item:setUsedDelta(frac) end)
    return true
end

-- Boxes of medicine (media/scripts/DanTraits_boxes.txt, written by Dan's Vanilla
-- Fixes' tools/gen_boxes.py: twelve of one medicine to a box, full ones only).
-- The game's own unpackBox gives the bottles back; what comes out is then
-- marked as filled, so a loot respawn in the cupboard it is put away in does
-- not take it for a fresh spawn and empty it part way.
function DanTraits_UnpackMedBox(craftRecipeData, character)
    RecipeCodeOnCreate.unpackBox(craftRecipeData, character)
    pcall(function()
        local made = craftRecipeData:getAllCreatedItems()
        for i = 0, made:size() - 1 do
            made:get(i):getModData().DanTraitsFilled = true
        end
    end)
end

local function onMedsFillContainer(roomName, containerType, container)
    if not container or not instanceof(container, "ItemContainer") then return end   -- the game sometimes passes a loot-table entry
    pcall(function()
        local items = container:getItems()
        for i = 0, items:size() - 1 do
            local item = items:get(i)
            if item and SPAWN_TYPES[item:getFullType()] then DanTraits_MedRandomFill(item) end
        end
    end)
end

-- Console --------------------------------------------------------------------------
DanTraits_ExtraCommands = DanTraits_ExtraCommands or {}
DanTraits_ExtraCommands.meds = function(player, args)
    if args[1] == "take" and DanTraits_Drugs[args[2] or ""] then
        return args[2] .. " level " .. tostring(DanTraits_MedTake(player, args[2], 1))
    end
    if args[1] == "side" and DanTraits_Drugs[args[2] or ""] then
        local d = DanTraits_Data(player)
        stateOf(d, args[2]).sideMin = (DanTraits_Drugs[args[2]].sideH or 8) * 60
        notify(player, "UI_DanTraits_MedSide_" .. args[2])
        return args[2] .. " side effect started"
    end
    local out = {}
    for id in pairs(DanTraits_Drugs) do
        local lvl, built = DanTraits_MedState(player, id)
        if lvl > 0 or built > 0 then
            local drug, s = DanTraits_Drugs[id], (DanTraits_Data(player).meds or {})[id] or {}
            local how = drug.buildDays and string.format("%d%%", math.floor(built * 100 + 0.5)) or (drug.state and "regimen" or "at once")
            out[#out + 1] = string.format("%s %.2f (%s%s)", id, lvl, how, s.over and ", TOO MANY" or "")
        end
    end
    table.sort(out)
    if #out == 0 then return "no medication in the system (meds take <id> | meds side <id>)" end
    return table.concat(out, ", ")
end

DanTraits_Every("minute", "Meds", updateMedsMinute, 30)
DanTraits_Every("frame", "Meds", updateMedsFrame, 40, { active = function(player, d)   -- frames only under diazepam
    return d ~= nil and d.meds ~= nil and d.meds.diazepam ~= nil and DanTraits_MedCovered(player, "diazepam")
end })
Events.OnGameBoot.Add(DanTraits_MedPatchScripts)
Events.OnFillContainer.Add(onMedsFillContainer)
