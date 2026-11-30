# Project Zomboid Vitality Project

A Project Zomboid (Build 42) mod (internal id `DanTraits`, kept for save compatibility): realistic, balanced traits that add complications to work around, plus a Vitality system that makes fresh food, exercise and sleep matter for everyone. On the Workshop as [Vitality Project (Traits and Health Overhaul)](https://steamcommunity.com/sharedfiles/filedetails/?id=3811016852).

## The mods

This repository holds the Vitality Project and eleven smaller mods from the same project, each doing one job and each working on its own. With the Vitality Project loaded they add pages to its Guide tab.

| Mod | What it does | Where |
|---|---|---|
| **Vitality Project** | Traits as conditions to live with, Age, Vitality, burnout, blood, illness, medication, fitness, cooking, laundry, reading, a Guide tab | [Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3811016852), `DanTraits/`, [API for modders](DanTraits/API.md) |
| **Map Legend** | A symbol and colour key on the world map; click a row to draw with it | [Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3831306437), [`MapLegend/`](MapLegend/), [API](MapLegend/API.md) |
| **Dan's Vanilla Fixes** | Cold packs and coolers that work, item info in tooltips, rarity colours, a collection checklist, a box for everything you stockpile, placed items that stay put, full cigarette packs | [`DansVanillaFixes/`](DansVanillaFixes/), not yet on the Workshop |
| **Base Unloader** | Puts a loot run away for you: rules, zones, a base inventory; and the Armory, which kits you up from the base to a saved loadout | [`BaseUnloader/`](BaseUnloader/), not yet on the Workshop |
| **Vitality Cartridges** | Five games for the SpiffBoy handheld console, each reaching the character | [`VitalityCartridges/`](VitalityCartridges/), needs SpiffBoy, not yet on the Workshop |
| **Vitality Challenges** | Pile-Up, Nomad and The Last Broadcast in the Challenges menu | [`VitalityChallenges/`](VitalityChallenges/), not yet on the Workshop |
| **Vitality Appliances** | A countertop Slow Cooker with nine Kentucky recipes (its meals count as home cooking here) and a Brick Smoker built outdoors for smoked and smoke-dried meat and fish | [`VitalityAppliances/`](VitalityAppliances/), [API](VitalityAppliances/API.md), not yet on the Workshop under this name |
| **Dan's Storage** | Shelves made for one thing, each showing how full it is: a water jug rack, a gas can shelf and a propane shelf | [`DansStorage/`](DansStorage/), in development |
| **Historical Weather** | Knox County's real weather, day by day, from 9 July 1993 to 9 July 1995 (NOAA's Barbourville, KY record) | [`HistoricalWeather/`](HistoricalWeather/), in development |
| **Dan's Weapons** | Improvised weapons with their own models, made from household things and junk with no skill, bound with duct tape or whatever will tie a knot: Hockey Stick Cleaver, Bread Knife Glaive, Cutlery Mace, Lock in a Sock, Sock Flail, Millwall Brick, Hose Cosh, Doorknob Cudgel, Trophy Maul, and four from sports sticks the game has no recipe for: Loaded Lacrosse Stick, Glass-Edged Paddle, Dart Cue, Bundled Irons | [`DansWeapons/`](DansWeapons/), Workshop page ready in `workshop/weapons/`, not yet uploaded |
| **Dan's Climate Control** | Buildings that hold heat: heating and air conditioning with a thermostat while the grid is up, then fires, a space heater, a window air conditioner, and a furnace and central air you can install yourself | [`DansClimate/`](DansClimate/), needs ZombieBuddy (it has a Java part), in development |
| **Dan's Security** | A 1993 security system for a base: wall cameras, a computer that watches them, and an alarm when something moves | [`DansSecurity/`](DansSecurity/), in development |

Other mods can build on the Vitality Project, Map Legend and Vitality Appliances: each ships an `API.md` and a `*_API.lua` loaded with `pcall(require, ...)` (the appliances have one each, `SlowCooker_API.lua` and `Smoker_API.lua`), so a mod runs with or without them.

## Traits

Costs are trait points: negative traits give you points, positive ones cost them. Every trait is listed in one line here and explained in bullets below.

| Trait | Cost | In one line |
|---|---|---|
| [Multiple Sclerosis](#multiple-sclerosis--16) | -16 | Heat is the enemy, and your energy is a daily budget of spoons. |
| [Hunted by Sprinters](#hunted-by-sprinters--16) | -16 | Hunted, and every one of them runs. |
| [Arthritis](#arthritis--12) | -12 | Stiff joints, flares in the cold and damp, a grip that slips. |
| [Asthma](#asthma--10) | -10 | Irritated airways that build to an attack zombies can hear. |
| [Diabetes Type 1](#diabetes-type-1--10-and-type-2--5) | -10 | A hidden blood sugar model with an insulin pen and a meter. |
| [Heart Condition](#heart-condition--12) | -12 | Strain builds into chest pain; push through it and your heart gives out. |
| [Hemophilia](#hemophilia--10) | -10 | Bleeds never stop on their own; stitches are what stop them. |
| [Migraines](#migraines--10) | -10 | Hours of pain and nausea from personal triggers. |
| [Brittle](#brittle--8) | -8 | Solid hits can fracture a limb. |
| [Major Depressive Disorder](#major-depressive-disorder--8) | -8 | Episodes that hold mood down for days. |
| [A Really Bad Day](#a-really-bad-day--8) | -8 | Drunk, sick, an infected cut, no clothes, house on fire. |
| [Wounded](#wounded--10) | -10 | A broken left arm, four fresh wounds and one bandage. |
| [Robbed](#robbed--10) | -10 | Shot, with the bullet still in; naked; the house stripped bare. |
| [Hunted](#hunted--8) | -8 | A horde on your house a few hours in, a helicopter, a pack at dawn for three days. |
| [Swarmed](#swarmed--8) | -8 | Four times the zombies in the map cell you start in. |
| [Epilepsy](#epilepsy--6) | -6 | Seizures with an aura; anticonvulsants cut them. |
| [Fear of Blood](#fear-of-blood--6-vanilla-re-priced) | -6 | Vanilla's, one point more: slower first aid, and fainting at the sight of a wound. |
| [In Their 50s](#age-in-their-20s-5-30s-40s-and-50s--6) | -6 | Three levels in the main skill, two in the rest of the trade; a body that recovers, heals and trains slower. |
| [High Strung](#high-strung--6) | -6 | Burnout builds 1.5x as fast. |
| [Alcoholic](#alcoholic--6) | -6 | Withdrawal after a day dry; gained by drinking, lost by a sober month. |
| [Diabetes Type 2](#diabetes-type-1--10-and-type-2--5) | -5 | The same sugar model with the body's own insulin and metformin. |
| [Smoker](#smoker--5) | -5 | The mod's own Smoker: cravings by habit, withdrawal, damaged lungs; quit or relapse. |
| [Gout](#gout--8) | -8 | Rich food and drink build to a flare: a foot on fire for days, slow walking, no running. Allopurinol, colchicine. 40s and 50s. |
| [Essential Tremor](#essential-tremor--3) | -3 | Shaky hands: rough stitches, slips, slow reloads and reading; a drink or beta blockers steady them. |
| [Underactive Thyroid](#underactive-thyroid--3) | -3 | Tired, low, cold and gaining weight until the daily levothyroxine. 40s and 50s. |
| [Hay Fever](#hay-fever--2) | -2 | March to August: sneezing fits zombies hear; antihistamines. |
| [Carpal Tunnel](#carpal-tunnel--2) | -2 | Hours of the same hand work bring numb, clumsy hands; rest, a splint, a change of job. |
| [Hot-Headed](#age-in-their-20s-5-30s-40s-and-50s--6) | -3 | A craving's irritability is half again as strong, and anger fades slower. 20s. |
| [Restless](#age-in-their-20s-5-30s-40s-and-50s--6) | -3 | Days in one place weigh twice as heavy; new ground lifts twice as high. 20s. |
| [Straight Edge](#straight-edge--3) | -3 | Refuses alcohol and tobacco, and so their relief from burnout. |
| [Can't Switch Off](#cant-switch-off--4) | -4 | Burnout eases 0.67x as fast; a full day off needs five comforts. |
| [Anaemic](#anaemic--4) | -4 | Needs iron; short of it you tire, chill and rebuild blood slowly. |
| [Germaphobe](#germaphobe--8) | -8 | Dirty skin and clothes build stress; clean is a relief. |
| [Sensory Issues](#sensory-issues--8) | -8 | Scratchy clothes, grime, noise, crowds, sun and smells add up to overload; safe and disliked foods. |
| [Gluten Intolerance](#gluten-intolerance--4) | -4 | Wheat brings a gut flare. |
| [Vegetarian](#vegetarian--4) | -4 | Refuses meat, fish and anything cooked with them. |
| [Lingering Soreness](#lingering-soreness--3) | -3 | Muscles take much longer to recover after training. |
| [Injury Prone](#injury-prone--3) | -3 | Twice the pulled-muscle risk; a pull lasts 54 hours. |
| [Exercise Averse](#exercise-averse--3) | -3 | Never Pumped; training bores and saddens; half the plan bonus. |
| [Caffeine Dependent](#caffeine-dependent--2) | -2 | Half a day without coffee or tea brings a headache. |
| [Hallucinations](#hallucinations--2) | -2 | Phantom zombies, sounds, whispers and panic. |
| [Tinnitus](#tinnitus--2) | -2 | Your own gunfire deafens you for a while. |
| [Homebody](#homebody--2) | -2 | Home does twice the good; a day away is missed, badly. |
| [Sensitive Skin](#sensitive-skin--2) | -2 | Damp, musty or never-washed clothes itch, and so does dryer-sheet perfume. |
| [Sweaty](#sweaty--2) | -2 | Clothes go stale nearly twice as fast. |
| [ADHD](#adhd--2) | -2 | Bored faster and drifts off mid-task, but sticks with a job long enough and hyperfocuses; coffee helps, somewhere new thrills. |
| [In Their 40s](#age-in-their-20s-5-30s-40s-and-50s--6) | 0 | Two levels in the main skill, one in the rest of the trade; a body a little slower to recover. |
| [Inflexible](#inflexible--2) | -2 | Stretching does half; stiffness lingers; stiff joints ache more. |
| [Lactose Intolerance](#lactose-intolerance--1) | -1 | Dairy brings a mild gut flare. |
| [Cat's Eyes](#cats-eyes-1-vanilla-re-priced) | 1 | Vanilla night vision, two points cheaper; light wakes you more easily. |
| [Early Riser](#early-riser-1) | +1 | Starts rested; every night scores a little better. |
| [Gym Regular](#gym-regular-1) | +1 | Every exercise starts with a Fitness Instructor's head start. |
| [Hollow Legs](#hollow-legs-1) | +1 | Drink hits less; hangovers milder and shorter. |
| [Meal Prepper](#meal-prepper-1) | +1 | Starts on a good diet; variety counts over five days. |
| [Night Shift](#night-shift-1) | +1 | Daylight hardly wakes you. |
| [Endorphin Junkie](#endorphin-junkie-1) | +1 | Pumped twice as long and twice as strong; restless two days without. |
| [Newbie Gains](#newbie-gains-2) | +2 | Strength and Fitness experience +30% for the first three levels above your start. |
| [Outdoorsman](#outdoorsman-2-vanilla) | 2 | Vanilla weather resistance; burns half as fast. |
| [Slob](#slob-2) | +2 | Stale or musty clothes are no bother, and fresh ones no joy. |
| [Thick Skull](#thick-skull-2) | +2 | Concussed half as often and less badly; knockouts and faints half as long. |
| [Natural](#age-in-their-20s-5-30s-40s-and-50s--6) | +3 | Weapon skills, Aiming and Reloading train a quarter faster. 20s. |
| [Good Clotter](#good-clotter-3) | +3 | Bleeds run down twice as fast and lose less blood. |
| [Cool Customer](#cool-customer-3) | +3 | Clothes stay fresh twice as long. |
| [Nomad](#nomad-3) | +3 | No home, nothing missed; sleeps as well under the sky. |
| [Regimented](#regimented-3) | +3 | Twice the plan bonus; one missed day a week forgiven. |
| [Natural Runner](#natural-runner-3) | +3 | Jogging is easy on the legs and counts double; running XP +25%. |
| [Unwinds Easily](#unwinds-easily-4) | +4 | Burnout eases 1.5x as fast. |
| [Homemaker](#homemaker-4) | +4 | Washes cleaner by hand with half the wear; loves line-dried clothes. |
| [Iron Gut](#iron-gut-4-vanilla-re-priced) | 4 | Vanilla's lower food illness chance, two points dearer: rotten and burnt food does half the harm. |
| [Keen Cook](#keen-cook-4-vanilla-re-priced) | 4 | Vanilla's, a point dearer: +1 Short Blade at the start. |
| [Well Conditioned](#well-conditioned-4) | +4 | Muscles recover x1.5 and are Ready sooner; pulls heal twice as fast. |
| [Weightlifter](#weightlifter-4) | +4 | Weights give +20% XP; improvised weights no riskier. |
| [Blacksmith Knowledge](#blacksmith-knowledge-7-vanilla-re-priced) | 7 | Vanilla's, a point dearer: +1 Short Blunt at the start. |
| [Steady Hands](#steady-hands-5) | +5 | Quick hands (transfers x0.5); stitches and splints go right more often; quicker with a gun. |
| [Deep Sleeper](#deep-sleeper-6) | +6 | Needs less sleep; light rarely wakes you. |
| [In Their 20s](#age-in-their-20s-5-30s-40s-and-50s--6) | +5 | Two levels off the main skill, one off the rest; learns fast, recovers fast, a head that panics, angers and gets hooked. |
| [Level Headed](#level-headed-8) | +8 | Burnout builds half as fast. |
| [Fast Recovery](#fast-recovery-8) | +8 | Wounds close half as fast again; blood comes back faster. |
| [Grit](#grit-8) | +8 | Feels pain a third less. |
| [Renaissance Faire Geek](#renaissance-faire-geek-10) | +10 | +1 Spear, Long Blade, Axe and Blacksmithing. |
| [Resilient](#resilient-10-vanilla-re-priced) | 10 | Vanilla's disease resistance, six points dearer: a 10% chance (by default, and once) to beat the Knox infection. |

### Negative traits

#### Multiple Sclerosis (-16)

Heat is the enemy, and no medicine helps with it. Your energy is a budget.

- **Heat load.** Follows the warm air (24 to 34 C) and your body temperature (exercise, too many clothes). Builds over about half an hour; fades over twenty minutes once cool, twice as fast wet. A drink straight from a tap, well or river takes some off; bottles do not.
- **Warm:** tire sooner, endurance comes back slower.
- **Hot:** stiff, sore, clumsy hands (the game's stiffness on hands and forearms). Swings can throw the weapon, 5% rising to 15%. Pain rises to about 60.
- **Overheated:** severe pain, and a 5% chance a minute the hands give out and drop what they hold. Not while asleep or in a vehicle.
- **Cooling off** clears it within about half an hour. MS takes back its own stiffness and pain.
- **Flares** about once a month, likelier with fever, stress or hours spent at the wall. Three to six days of the heat hitting half as hard again, stiff legs, weak hands and exhaustion.
- **Spoons.** You wake with a day's energy (12 spoons; sandbox option, 0 turns it off). The night sets the refill: hours, how rested you woke, waking, light, fever. A bad night gives fewer, never under a third. A flare caps it at eight.
- **Spending.** Every minute costs by effort (idle a spoon every two and a half hours, sprinting about three an hour), more in the heat, in a flare, in pain, panicking, hungry or uncomfortable. Reading or writing costs a fifth and counts as rest.
- **Running low.** At half, a warning. At three or fewer, stiff legs and slow stamina. At none, the wall: heavy tiredness, legs like a flare's, stamina at a crawl, a swing that can throw the weapon, and every hour you push on borrowed from tomorrow (up to six) with a likelier flare.
- **Getting some back.** Sitting still, not hungry, not laden, gives half a spoon an hour, up to two a day. A nap gives up to four. A coffee hides the wall for an hour, then it lands. You are told the count each morning.
- **Pills** (new items, on the [medication system](#medication)): prednisone makes a flare pass three times as fast from the first pill (hunger while you take it); baclofen builds up over two days to halve the stiffness (mild drowsiness); amantadine builds up over three days to add two spoons to every morning (dry mouth). Starts on baclofen and amantadine, built up, with a bottle of each.
- **A fit body helps a little.** Stiffness, pain and fatigue (the spoons spent) ease by up to 20% at Fitness and Strength 10 / 10 while the training is kept up, and 10% more while Loosened Up from stretching ([fitness](#fitness)). They never go away.
- **Also:** -1 Fitness and -1 Strength; not with Athletic, Fit, Strong or Stout at the start (earned in play as usual). Warms up a tenth faster than anyone else. Discomfort (the Uncomfortable moodle) adds stress and spends spoons half as fast again at full discomfort.
- **Moodles:** MS Heat, MS Flare, Spoons.

#### A Really Bad Day (-8)

A CDDA-style start.

- You begin drunk, sick, with an infected laceration on the left forearm, no clothes, and the house on fire.
- The cut is already infected and won't heal until it is treated: about a day and a half before it spreads into the body. Disinfectant pushes it back; once it has spread, only antibiotics do (see [Wound infection](#wound-infection)).
- Disinfectant and a bandage wait in a container in another house 15 to 40 tiles away. No marker; the trait text only says next door.
- Not with Hemophilia, Straight Edge or Robbed.
- Not balanced yet; see Status and known issues.

#### Wounded (-10)

A start you nurse your way out of. Sibling of A Really Bad Day; the two stack.

- You begin with a fractured left upper arm (fracture time 70 to 84, the top of Brittle's range: about a fortnight even splinted) and four fresh wounds on random body parts: one deep wound on an arm or leg, one laceration and two scratches anywhere, the neck included. Never the fractured arm, never two on one part.
- One bandage in your inventory. The deep wound bleeds at the blood system's rate until it is dressed or stitched; a laceration on the neck bleeds three times as fast as one on a limb. Which wound gets the bandage is the first decision.
- Every open wound takes the hourly [wound infection](#wound-infection) roll, so disinfectant is the second thing to find. A splint (plank or branch plus ripped sheet) is the first thing to make; painkillers cover the rest.
- The left arm on purpose: a one-handed weapon in the right hand still works.
- Not with Hemophilia.
- Console `wounded` replays the opening on the current character.

#### Robbed (-10)

Robbed, shot and left for dead. The third of the crippled starts.

- A bullet wound on an arm, a leg or the torso (never the head, neck or groin): a deep wound with the bullet still in, which bleeds at the deep-wound rate, a third of it through a bandage, until tweezers get the bullet out and the wound is stitched (see [Blood](#blood)).
- The rag you tied round it yourself is a ripped-sheet bandage already on the wound with 1.5 life left (a fresh bandage has 4). With the bullet in, the blood through it soaks it in a few minutes, and spent it still halves the bleed: left alone you are pale in about twenty minutes, in shock in about fifty and dead in about an hour. A fresh bandage buys a quarter of an hour more each; tweezers and stitches end it.
- Nothing on and nothing in your pockets: worn clothes and the whole inventory are gone. The stripping runs before the starting kits are dealt, so with Starting Medication on a Type 1 diabetic still has insulin, an asthmatic an inhaler: the robbers were not after your pills.
- The house you wake in is stripped: every container in the building is emptied when the game starts and kept empty for 48 hours against the game's first-look fill. The fridge, freezer and stove keep their food. The building is told by its definition, so in a row house the neighbour's shelves through the party wall are left alone.
- Not with A Really Bad Day or Hemophilia. Stacks with Wounded, if you must.
- Console `robbed` replays the opening on the current character; `robbed house` also empties the building you stand in.

#### Hunted (-8)

They followed you here. The fourth of the crippled starts, and the one you run from.

- Two and three quarter hours after waking, 45 zombies in two groups are created at the farthest loaded distance from the house you woke in (the game keeps about 50 tiles around you loaded, so 50 to 65 tiles out, beyond sight; up to 200 when more is loaded) and pathed to it, with a notice. A shambler covers that in a quarter of an hour, so they arrive around hour three: time to loot the house and pack a bag, not to board windows.
- For four hours after that the house calls: a world sound there every ten minutes, radius 120, so the neighbourhood's zombies converge on it too.
- At four hours the helicopter flies over, the game's own event, wherever you are by then.
- At 06:00 on the first three mornings after the horde is loose, 15 zombies are created at the farthest loaded distance from wherever you are (150 tiles down to 40) and pathed to you. Sleep somewhere new each night and keep moving; after the third morning it is over.
- Singleplayer only: zombies are the server's to create, so the trait is disabled in multiplayer.
- Console `hunted` reports the state; `hunted now` sets the horde on where you stand, `hunted dawn` the dawn pack, `hunted heli` the flyover.

#### Hunted by Sprinters (-16)

Hunted at twice the points: the same clock, and every zombie it sends runs.

- The horde on the house (45, from the loaded edge at 2.75 hours), the four hours of the house calling, the helicopter and the three dawn packs of 15 are all as in Hunted, but each zombie the trait sends is a sprinter. A sprinter covers the 50 to 65 tiles in seconds, so the notice is the arrival: be gone from the house before hour two and three quarters.
- They are made as real zombies on loaded, open ground and pathed to the house (at dawn, to you), since the game's horde call only queues zombies to be made later at the world's speed. The sprint is set as they are made: one that falls out of loaded range, or a save reloaded with it on the map, comes back at the world's speed. The neighbourhood the house calls in keeps the world's speed.
- Not with Hunted. Singleplayer only. The `hunted` console commands send sprinters for this character.

#### Swarmed (-8)

The neighbourhood you wake in is crawling: the map cell you start in (256 tiles a side) holds four times the zombies it would.

- The game keeps no count of a cell that a mod can read, so it is measured. A minute after waking the cell is surveyed in 32-tile blocks: the blocks around you that are loaded are counted, and the rest of the cell is taken to be as crowded as they are. Each block then gets three more zombies for every one there, at least 60 more over the whole cell, added to the game's own population in small groups.
- None land within 12 tiles of where you woke or in that building, so the first moments are the usual ones; what is outside is not.
- The extra zombies are ordinary ones from then on: they wander, follow noise, migrate and stay dead. Respawn refills a cell to the plain population only.
- Stacks with Hunted and the other crippled starts. Singleplayer only: zombies are the server's to create, so the trait is disabled in multiplayer.
- Console `swarmed` reports the cell and how many were added; `swarmed now` fills the cell you stand in again.

#### Arthritis (-12)

Stiff joints and an unreliable grip.

- Slower to move and swing. A Stiff Joints moodle shows how much the weather is in the joints.
- Flares in the cold and damp (humidity, rain outdoors). The cold is read from the joints' own skin temperature, the game's thermoregulator, which clothing, wind and wet feed: gloves and a coat keep a flare off. Only with no reading does the air decide.
- Relief: painkillers halve the weather's share of a flare while they are in your system (about two hours a pill); prednisone cuts it to about a third (x0.35) while you take it. The stronger counts, they do not stack, and neither touches the everyday stiffness. A new character starts with a bottle of painkillers and a quarter bottle of prednisone, 5 pills (Starting Medication).
- A swing can slip: 1% calm, more when panicked, hurt, tired or flaring. A slipped swing lands at a third of the weapon's damage.
- Past half a flare one slip in three throws the weapon to the ground instead (a dosed full flare sits exactly at half, and is safe). The sandbox option Arthritis Drops Weapons turns that off.
- **A fit body helps a little.** The joints ease by up to 20% at Fitness and Strength 10 / 10 while the training is kept up, and 10% more while Loosened Up from stretching ([fitness](#fitness)). Inflexible makes them worse.
- Not with Athletic, Fit, Strong or Stout at the start (earned in play as usual).
- Cannot be taken in the 20s; flares sooner in the 40s.

#### Diabetes Type 1 (-10) and Type 2 (-5)

A hidden blood sugar model. You read it with a meter, not a number on screen.

- **Sugar** rises with the carbohydrates you eat and drink, and for Type 1 about 10 an hour with nothing on board. Insulin, exercise, alcohol, sleep and (above 180) the kidneys bring it down; insulin is the only treatment that does.
- **The moodle** (Blood Sugar) says the sugar is out of range, not which way. The glucose meter and a test strip say which.
- **Low:** shaky, tired, anxious, and a bad low puts you on the floor. Steady Hands stops working; Epilepsy seizures are likelier.
- **High:** thirst, and wound infections are likelier and climb faster. Over 350: nausea, and after two hours up there, health drains (a spike after a meal costs nothing; hours of it do).
- **Type 1:** no insulin of your own. Insulin pens and insulin vials (40 doses each) are the treatment; a vial needs an insulin syringe, kept and reused. Starts with three pens, a syringe, a meter and strips (the syringe, meter and strips even with Starting Medication off).
- **Animal insulin:** butchering a cow, pig, sheep or deer gives a Pancreas; piglets, lambs, fawns, rabbits and raccoons a Small Pancreas (rats, mice and birds none). Extract Insulin turns a fresh, raw one (or four small) into a vial, with a sharp knife, vinegar, a rag and 0.2 l of rubbing alcohol, vodka or whiskey, at First Aid 2. Taught by the magazine **The Insulin Papers**, or known at First Aid 8. A pancreas is fresh for two days.
- **Sandbox:** Insulin Loot (%) scales pens, vials and syringes. Untreated Diabetes: Days to Fatal (1 by default) is how long above 350 it takes for the health floor (15%) to sink to nothing; 0 keeps the floor for good.
- **Knowing your doses (Type 1):** one dose covers about 12.5 g of carbohydrate. With First Aid 3 a food's tooltip (or a sugary drink's, for the whole bottle or mug) says whether its sugar hits fast or slowly and gives a wide range of doses; First Aid 6 narrows the range, and the meter adds how much insulin is still working; First Aid 9 gives the exact doses for your body, and the meter says what it takes to get back to 110 (more doses, or grams of fast sugar), and a food that would spike you past 350 even with its doses says to eat it half, a third or a quarter at a time. The meter's tooltip keeps its last reading and advice. The magazine **Living With Type 1** (new item: hospital magazine racks, medical offices, pharmacies, bookstore and library medical shelves) teaches the First Aid 9 knowledge at any level.
- **Type 2:** the body's own insulin, limited by weight (and by age: more resistance in the 40s, a little less in the 20s). Metformin builds up over two days. Starts on it with a bottle, a meter and strips.

#### Heart Condition (-12)

A weak heart that is pushed too hard. Strain builds, chest pain follows, and a heart attack if you push through it.

- **Strain** (0 to 1) builds every minute from endurance spent, sprinting and running, how winded you are, panic from half way up, carrying more than you can and cold air; it drains at rest (from full to nothing in about 12 minutes standing still). Age (x0.8 / x1.25 / x1.5), a smoking habit, caffeine, a Run Down body, a stimulant overdose and every heart attack survived (+20% each, for good) make it build faster. Shown on the Chest Pain moodle from 0.4 (Heart Working Hard) and 0.75 (Heart Pounding).
- **Chest pain** at full strain: 15 to 30 minutes of pain, endurance recovery at a third, no running or sprinting (the Restricted Movement moodle on an attempt), swings cost half as much again. Twice as fast to pass at rest. Strain falls back to 0.8, so a second bout needs more pushing, not a fresh start.
- **Pushing on through it** (spending endurance at Endurance moodle 2 or worse, trying to run or sprint, or swinging) risks a heart attack each minute (8%, 4% on beta blockers): down for 5 to 15 minutes, 15 health lost, endurance emptied. A second attack within a day drops health to the floor.
- **The week after**, in three stages (Weak Heart moodle): endurance comes back at x0.5 / x0.65 / x0.8, swings, sprinting and running spend x1.5 / x1.3 / x1.15, melee weapons do x0.5 / x0.65 / x0.8 damage, and pushing on through chest pain is x2 / x1.5 / x1.25 as likely to bring another attack. You are told as each stage passes.
- **Beta blockers** (vanilla's pills, on the [medication system](#medication)), one a day, build up over three days to halve the strain build and the heart attack chance; while built up, endurance comes back a tenth slower (anyone on them). You are told when they wear off. Starts on them built up half way, with one bottle.
- **Nitroglycerin** (new item, 25 tablets, where prescriptions are and in a found Pill Caddy): one under the tongue ends chest pain within a minute and halves the strain, then half an hour of headache. Two within an hour drops your blood pressure: faints. Starts with a bottle.
- Not with Athletic (Fit is allowed).
- Moodles: Chest Pain (strain, pain, pushing; green while beta blockers work) and Weak Heart (the week after). Console: `heart`, `heart strain <0..1>`, `heart angina`, `heart attack`, `heart nitro`.

#### Brittle (-8)

- A solid hit (a weapon or a zombie, 2 damage or more) has a 20% chance to fracture one of six limbs.
- Falls and car crashes are judged the way Concussion judges them: nothing under its floor (a hop
  off a fence, a bump at 11 km/h), rising to 40% in a crash certain to concuss (a wall at 70 km/h
  is 40%, a fence at 50 about 22%, a second-floor drop about 7%).
- Likelier in the 40s.

#### Asthma (-10)

Airway irritation that builds through four tiers to an attack.

- **What irritates:** cold air, corpses nearby, exertion (spending endurance when it is already low), panic, smoke, and a wound infection's fever. A mask halves the environmental share.
- **Tier 1:** a warning. **Tier 2:** endurance recovers at half speed, the odd quiet cough. **Tier 3:** no recovery and coughing. **Tier 4, the attack:** endurance drains to empty and health to a 15% floor, you cough loud enough to pull zombies, and an attack that empties you can black you out.
- At rest, irritation eases over about four hours (twice as fast asleep) once the attack has ended; during one it barely eases on its own. The rescue inhaler (new item) ends it at once. Inhalers turn up half as often again as they used to; the sandbox option Inhaler Loot sets the rate.
- Smoking, and a smoker's lungs, make it worse.
- Bleaching clothes indoors irritates the airway too (0.08 a garment; a dust mask halves it, a gas mask stops it).
- Moodle: Airway Irritation.

#### Hemophilia (-10)

- Bleeds never run down on their own while unbandaged: the bleeding clock is held where it is. A bandage runs it down as usual, and the clock is remembered under the dressing, so changing a bandage carries on from where the old one got to instead of starting the bleed over. Open wounds bleed again until bandaged, unless a bandage already ran their clock to nothing.
- With [Blood](#blood) on: bleeds lose half as much again, and a bandage only slows one to a quarter. A soaked bandage, or one over a shard, is never worse than anyone else's open wound, so change it. Stitches stop a deep wound; a scratch stops only under a bandage.
- With Blood off: every unbandaged bleed costs extra health instead.
- Not with Good Clotter, Fast Recovery, A Really Bad Day, Wounded or Robbed.

#### Major Depressive Disorder (-8)

Episodes that hold mood down for days.

- Pain and stress drag mood; a bad night makes an episode likelier.
- An episode holds a mood floor by its severity, with a refractory window after.
- What lifts it: drink (briefly), cigarettes, comfort food, a piece of nicotine gum (a little), exercise, time outdoors, and a real antidepressant regimen.
- Antidepressants: a pill a day, a 3-day build-up, side effects, and discontinuation if you stop. Vanilla's instant lift is gone for this trait.
- Moodles: Depression, and Antidepressants (green while a pill is covering you, paler until the three days are up).

#### Migraines (-10)

Attacks that cost you hours.

- **Triggers:** bad sleep, thirst, stress, hangovers, caffeine withdrawal, fever, heat (hot air or an overheated body), corpses close by, a storm on the way (in the twelve hours before it is forecast to start), and bright daylight.
- **Personal triggers:** of the eight lifestyle ones, each character draws three that count double; the other five count half. You are not told which. Once a strong trigger has brought on two attacks, your character works it out and says so, and the Notes tab of the character window lists it with how many are still to find.
- **The attack:** an aura first, then hours of pain and nausea (Queasy untreated). Daylight outdoors adds the most pain and halves the recovery; a lit room adds some and slows it; a dark room speeds it. Sunglasses halve the pain the light adds. Your vision blurs for the attack (Short Sighted's blur, its shorter sight and worse aim with it). Sleep shortens it, less in a lit room. A refractory day follows.
- **Painkillers** barely touch an attack: a third of their usual relief, a tenth off the time.
- **Sumatriptan** (uncommon) is what works. Taken in the aura the attack is half as bad; taken during one it is over within two hours with the pain and nausea halved. Once per attack. The day after you are heavy and a little clumsy (a 3% grip slip a swing; moodle: Heavy-Limbed). Starts with a pack down to its last two tablets.
- Moodles: Migraine, Heavy-Limbed the day after sumatriptan (for anyone who takes it), and Light Too Bright during an attack (too bright, the light hurts, blinding: how much the light is adding; sunglasses take it down).

#### Epilepsy (-6)

- Seizures about one in eight days when rested and well. Tiredness, alcohol withdrawal, a hangover, fever, concussion, stress, dehydration, a diabetic low and bright sun make them likelier.
- An aura five to ten minutes ahead (never under 30 real seconds). Then you drop what you hold and are out for 2 to 5 minutes, which can concuss. Then an hour of headache and low mood.
- Asleep, a seizure wakes you and spoils the night instead.
- Anticonvulsants (new item, on the [medication system](#medication)), one every 12 hours, build up over five days to cut seizures to a tenth. You are told when they wear off. Starts on them, built up, with a bottle.
- Moodle: Seizure (the aura before, the hour after), with a good side while the pills work.

#### Fear of Blood (-6, vanilla, re-priced)

- Vanilla's trait, untouched; the mod charges one point more for what it adds (shown beside the cost, "-1 Vitality", and in the description).
- Vanilla's panic at your own bleeding and stress when bloody stay.
- Treating a wound takes a quarter longer.
- Stitching (25%), pulling out a bullet (35%) or glass (20%), or dressing a bleeding wound (10%) can make you faint: about eight seconds, woken by anything that wounds you. So can losing blood fast.
- Still cannot perform first aid on others.
- Washing or bleaching a bloody garment is stressful (+5% stress each).

#### Anaemic (-4)

- Iron drains over about five days. Fresh meat, fish, greens, eggs and iron pills (new item) top it up.
- Short of iron: endurance recovers slower, you tire sooner and catch cold more easily.
- After blood loss, red cells rebuild at half speed, slower still short of iron, and rebuilding them spends iron.
- Wound infections climb faster.
- Moodle: Low Iron.

#### Gluten Intolerance (-4)

- Wheat (bread, pasta, baked goods, beer and dishes made with them) brings on a flare after a short onset.
- The flare ramps up: cramps, nausea, low mood. It takes about ten hours to clear; a second meal during one adds to it.
- Moodle: Gut Flare.

#### Smoker (-5)

The mod's own Smoker since Age 2.0 (2026-10-31). The game's Smoker is left alone and hidden on the creation screen; the sandbox option *Show Vanilla Smoker* brings it back beside this one, tagged "vanilla", and a character can take one or the other. A character from an older save with the game's Smoker and a habit behind it is switched over once, with a notice.

- A cigarette holds the craving off for an hour and a half (a drag for its share); then it builds with the habit (the stat's range in four hours at full pace; half that pace for a Smoker taken at creation, faster the heavier the habit, faster drunk). Withdrawal brings irritability (the vanilla Angry moodle, which now has [effects of its own](#anger)), stress, a low mood, hunger and restless sleep.
- A cigarette relieves only the craving it answers, and clears it, lit however it is lit (I Don't Need A Lighter's stove, fire and car-lighter smoking count too). To anyone else it is a buzz that fades as tolerance builds (and the game's nausea, which a Smoker never feels).
- Damaged lungs recover endurance slower and cough, worse on exertion and in the morning. How much smoke is on the lungs at the start depends on age: a 20s Smoker starts nearly clean, a 50s one with over half gone.
- Anyone who smokes regularly gains the trait; three weeks without tobacco loses it. After that, drink and stress bring cravings back, and a smoke is a coin flip to relapse.
- Smoking speeds up caffeine clearance, lets a wound infection climb faster and slows a deep wound's healing.
- Rare nicotine gum (new item) eases quitting.
- Moodle: Nicotine Craving. The sandbox option Nicotine Craving Moodle hides it, so the craving has to be read from irritability and stress.
- [Burnout](#burnout): withdrawal adds burnout, and a cigarette eases only a quarter as much as it does for anyone else.
- In the 20s the habit takes hold x1.3 faster and cravings come x1.25 sooner ([Age](#age-in-their-20s-5-30s-40s-and-50s--6)).
- Not with Athletic (as the game's Smoker) or Straight Edge; the game's Smoker and this one exclude each other.

#### Gout (-8)

The 40s and 50s. A urate meter rich food and drink fill and plain food and water drain.

- **The meter** rises with every protein- or fat-heavy meal (the Cooking overhaul's reading of the dish, by the portion), with drink (by how drunk you are, every minute), with thirst and with crash dieting (a day on Cut). It drains on its own over about four days, faster with water.
- **Allopurinol** (new daily bottle) cuts every rise to x0.4 and speeds the drain x1.6 at full effect, reached after three days. It is the only real control.
- **A flare** can start once the meter is past 0.7: a chance adding up to one in ten a day at a full meter (every ten days eating like a king, a month or more eating carefully, nearly never on allopurinol). One foot for three to five days: severe pain, the leg stiff so walking is slow, no running or sprinting. A second flare within a month has a one-in-four chance of taking the knee too.
- **Colchicine** (new, rarer bottle) in the first 12 hours ends a flare within a day; later it halves what is left. Painkillers take the pain down a step while they last.
- Starts with a bottle of each of allopurinol (already in the system) and painkillers. Moodle: Gout Flare (urate high / treated / raw). Console `gout [flare|end|urate n]`.

#### Essential Tremor (-3)

- Hands that shake, more on caffeine, tired, stressed or in cold air. A drink steadies them for an hour (and that is a trap for the Dependent); beta blockers (the game's, the real first-line drug) damp them while they last.
- Stitches come out rough and splints go wrong more often, weapons slip from the hand a little more, reloading and racking run slower, reading takes longer. The game's aiming is Java and cannot be reached, so the gun hand pays through the reload.
- Not with Steady Hands. Starts with a bottle of beta blockers. Moodle: Shaky Hands / Tremor.

#### Underactive Thyroid (-3)

The 40s and 50s. The purest "find your medication" condition.

- Untreated: tiredness builds faster, the mood sits low, the cold bites (both worse under 12 C), and weight comes on easier.
- **Levothyroxine** (new daily bottle): one a day, a week to build up, and all of it is gone; running out brings it back over a week.
- Starts with a full bottle, already in the system. Moodle: Sluggish / Underactive Thyroid.

#### Hay Fever (-2)

- March to August the pollen is out, peaking in May and June: worst on dry, windy days, washed out by rain, a third as bad indoors.
- Sneezing fits (zombies hear them, and they interrupt whatever you were doing), more the heavier the pollen.
- **Antihistamines** (new bottle, common in bathrooms) take it away for hours and make you drowsy while they do. From autumn to spring nothing happens.
- Starts with a bottle. Moodle: Hay Fever / Streaming. Console `hayfever [sneeze|load n]`.

#### Carpal Tunnel (-2)

Annoying, never crippling.

- Long runs of the same hand work (crafting, building, sawing, chopping, washing, repairs, vehicle parts) build a wrist load: fifteen minutes of one task before it starts, then two hours to the halfway line. A change of task starts the run over, so alternating work never builds it. Rest drains it, twice as fast asleep, twice as fast again with a splint on a forearm.
- Past the line a numb, tingling spell: inventory transfers, crafting, stitching, pulling glass or bullets and splinting take a fifth longer, bad splints and rough stitches come half again as often, and with the load high the numb hands wake you at night. No weapon penalty and no pain beyond the nag.
- Moodle: Tingling Hands / Numb Hands. Console `carpal [load n]`.

#### Vegetarian (-4)

- Meat, fish, insects and anything cooked with them are refused: the eat action will not start.
- Judged by food type, by name and by a dish's ingredients.

#### Germaphobe (-8)

- Dirty or bloody skin (the four worst parts count, not the average), dirty or bloody clothes, and the blood on the weapon in your hands (a dripping one reads 0.5 on its own) build stress and hold mood down.
- Getting clean is a real relief.
- Wounds are a fifth less likely to take an infection.
- Moodle: Filthy.

#### Sensory Issues (-8)

- Six senses feed one sensory load (0 to 100), every minute awake:
  - **Touch:** wool against the skin (jumpers, wooly hats, a balaclava, anything named wool or knit), denim a little, tight headgear (helmets, gas and face masks), damp, musty, never-washed or dryer-sheet clothes (laundry's itch, the one Sensitive Skin feels) and being wet through. Every garment's tooltip says how it feels: Soft (green: cotton, silk, satin, fleece, flannel, velvet, cashmere), or Scratchy, Rough (denim) or Tight (red); shoes and leather say nothing. Shown with laundry on or off.
  - **Grime:** blood and dirt on the skin and clothes, a bloody weapon in hand (Germaphobe's reading).
  - **Sound:** the loudest sound heard lately (gunshots, alarms, horns, banging; it fades by half a minute), ringing ears, a running engine, thunder. Deaf hears none of it, Hard of Hearing half, Keen Hearing more; ear muffs cut it by 60%, shooting ear protectors by 80%, and noise-cancelling headphones shut it out completely.
  - **Crowds:** zombies in sight (one or two hardly register, ten is the most) and any right on top of you. The heaviest sense.
  - **Light:** bright sun outdoors; sunglasses cut it.
  - **Smell:** corpses close by.
- The load climbs toward what the senses add up to and drains slowly while things are quiet (0.75 a minute at the least): faster indoors with nothing in sight, at home, in the dark, sitting down, in a bath (x3) or a shower (x2) with Take A Bath And Shower, and fastest asleep. A bath's soaking is not a touch trigger until that mod says you are dry. The input also adds stress every minute.
- **On Edge** (30): stress held at 25%. **Overwhelmed** (60): stress 50%, unhappiness 25, stamina back at 80%, and every timed action you start takes a fifth longer. **Overloaded** (90, until under 50): stress 75%, unhappiness 40, stamina at 60%, actions take 40% longer, and one of two: a **meltdown** (panic held at 40 and anger at half, with everything [anger](#anger) does; a one-in-ten chance a minute of throwing down what you hold, and a one-in-five chance of an outburst that zombies 20 tiles off hear) or a **shutdown** (stamina back at half, no sprinting, bored and low).
- **Worn thin:** each overload makes the next one come sooner until you sleep a night (four hours in one go): the triggers count 15% more per overload, up to three.
- **Food:** two safe and two disliked texture groups out of eight (crunchy, mushy, slimy, chewy, mixed dishes, strong-tasting, plain, sweet), told at the start, listed in the Notes tab of the character window and shown on food tooltips. At least one safe group keeps (crunchy, mushy, plain or sweet). A disliked group wins over a safe one, and a cooked dish of three or more things is mixed. Safe food takes 20 off the load and lifts the mood; disliked food stresses, upsets, adds load and may be gagged on halfway. Overloaded, only safe food goes down. A food in neither group, eaten calmly three whole times, becomes a safe food of its own.
- **Stims:** right-click a yo-yo, a puzzle cube, dice, a rubber band, a key ring, a toy (Fidget with it) or a plush or doll (Hold it close): 30 off the load and some stress, half that again within the hour. You can keep walking while you do it; running or aiming stops it.
- **Noise-cancelling headphones** (new item, for anyone): worn on the head, they make you deaf while worn: you hear nothing at all, zombies included, and Sensory Issues takes no noise. Take them off and your hearing comes straight back (a character who is deaf anyway stays deaf). Found in electronics and music stores, army electronics and therapists' desks, a fifth as often as ordinary headphones.
- An overload is a migraine trigger, the load makes MS spoons cost up to half as much again, and falling asleep overwhelmed scores the night 15% lower.
- Moodle: Sensory Load (On Edge, Overwhelmed, Meltdown, Shutdown). Console: `sensory`, `sensory load <n>`, `sensory foods`, `sensory reroll`.

#### Alcoholic (-6)

- Withdrawal after a day without a drink: craving, low mood, irritability (the vanilla Angry moodle, which has [effects of its own](#anger)) and poor sleep, then pain, nausea, the shakes and a worse temper. Heavy drinkers get hallucinations and seizures, and a seizure can concuss.
- The deeper the habit, the sooner and harder it comes. Feeling tipsy ends the craving at a normal habit.
- Anyone who drinks too often gains the trait. A month without alcohol loses it, and any drink after that is a coin flip to relapse.
- The habit is tolerance too: more drink to feel it, hangovers a little milder.
- Moodle: Alcohol Withdrawal (craving, the shakes, delirium).
- [Burnout](#burnout): being sober adds burnout by stage (craving, shakes, delirium), and a drink eases only a quarter as much as it does for anyone else.

#### High Strung (-6)

- Every fight stays with you: [burnout](#burnout) builds 1.5x as fast.
- Not with Level Headed.

#### Can't Switch Off (-4)

- Everything that eases [burnout](#burnout) works 0.67x as fast, and a full day off needs five different comforts, not four.
- Not with Unwinds Easily.

#### Caffeine Dependent (-2)

- Half a day without caffeine brings a headache, tiredness and low mood. A week dry breaks the habit.
- Coffee, tea and caffeine pills end a craving. A brewed mug counts by what went into it.
- A can of cola or a bar of chocolate is too little to end one but puts it off: six hours for a can, three for a bar.
- Moodle: Caffeine Withdrawal.

#### Hallucinations (-2)

- Episodes roll every ten minutes: a phantom zombie (a harmless sprinter that fades), sounds, thumps, whispers, breaking glass, footsteps, or a bout of panic with the startle sting.
- Likelier with stress, tiredness and night, and with a sleep debt, a concussion, alcohol withdrawal or a fever.
- A concussed or feverish character gets a whisper, not a panic bout.
- Sounds are audio only: they do not attract real zombies.
- No moodle, on purpose. It would give the episodes away.

#### Tinnitus (-2)

- A burst of your own gunfire (by the gun's loudness: half a dozen pistol shots, three from a shotgun) puts vanilla Hard of Hearing on for half an hour or more and Keen Hearing off while it lasts. More shooting adds time.
- The ringing makes light sleep lighter.
- Not with Hard of Hearing or Deaf.
- Moodle: Tinnitus.

#### Homebody (-2)

- Home does twice the good: at home boredom, stress and low moods ease twice as fast, a night slept there scores +0.1 and books go a fifth faster.
- A day away and you miss it: over the next day the unhappiness floor climbs to 30, stress climbs with it, and a night slept away scores -0.1. Walking back in lifts it at once.
- Not with Nomad.
- Clothes line-dried at home: Line-Dried lifts twice as much.
- Moodle: Home.

#### Sensitive Skin (-2)

- Clothes against the skin (shoes aside) itch when they are damp, musty, have never been washed or were dried with a dryer sheet: discomfort to 20 with one, 10 more with each other (a musty one counts twice), up to 50. Not while you are panicking (the second Panic moodle or above): from game version 42.23 a fight pushes discomfort out of mind, and the itch comes back when it is over.
- The clothes you start in count as washed; anything found does not until it has been through a wash. Its tooltip says so.
- Needs laundry on.

#### Sweaty (-2)

- Clothes go stale from wear, work and heat x1.75 as fast: stale in about three quiet days, a day and a half of summer looting.
- Not with Cool Customer. Needs laundry on.

#### ADHD (-2)

- Boredom builds 50% faster, whatever is causing it. It falls as fast as ever.
- **Skill books are a slog:** reading one adds boredom every minute (0.3 a minute, 0.45 with the 50%), so a long session wants breaks. Novels, magazines and comics are fine.
- **Drifting off:** a running timed action has a small chance each minute to stop (about once every two and a half hours of steady work, twice as likely fully bored), and the rest of the queue goes with it, like any interruption. Never while panicked or hyperfocused, never twice within an hour, and never walking, climbing, getting in or out of a car, resting or using a stim.
- **Hyperfocus:** 20 minutes of steady work (anything but a skill book) and you lock in. Actions you start take 15% less time, experience is 10% higher, boredom can't rise and slowly eases, and you don't drift off; it even carries you through a skill book. Walking between jobs neither builds nor breaks it; three minutes with nothing to do, panic or sleep end it, and drifting off before you lock in starts the count again. Moodle: Hyperfocus (Getting Into It from 10 minutes, then Hyperfocused).
- **Coffee helps:** any caffeine (coffee, tea, cola, chocolate) clears your head. A mug of coffee brings the boredom down to 1.25x, halves the chance of drifting off and locks you in 5 minutes sooner, wearing off by half every five hours.
- **Somewhere new:** the first time you walk into a building takes 15 boredom and 3 unhappiness off, at most once every half hour (a building you pass through in that time stays new for later). Home is a bit dull: [Home](#home) eases boredom half as much. Not with Homebody.
- Console: `adhd`, `adhd distract`, `adhd focus`.

#### Lactose Intolerance (-1)

- Dairy, and milk from a carton, brings a mild flare: cramps, queasiness, low mood, gone in about six hours.
- Moodle: Gut Flare, topping out at the second level.

#### Straight Edge (-3)

- Refuses alcohol (drinks and alcoholic food) and tobacco (cigarettes, cigars, pipes, packs, chewing tobacco), and so their relief, from [burnout](#burnout) too. Covers I Don't Need A Lighter's stove, fire and car-lighter smoking too.
- Not with Alcoholic, Smoker, Hollow Legs or A Really Bad Day.

#### Lingering Soreness (-3)

- Muscles recover at 0.6 the rate, and a recovered group is only Ready 30 hours after it was trained (20 for anyone else).
- Not with Well Conditioned. Needs Fitness Training on.

#### Injury Prone (-3)

- Twice as likely to pull a muscle, and a pull lasts 54 hours instead of 36.
- Needs Fitness Training on and Pulled Muscles on.

#### Exercise Averse (-3)

- Never Pumped. Every minute of training (not hard work or stretching) adds 0.15 boredom and 0.05 unhappiness.
- The on-plan bonus is halved (+7.5%).
- Not with Endorphin Junkie. Needs Fitness Training on.

#### Inflexible (-2)

- Stretching keeps half its boost (recovery x1.5 while at it, x1.125 Loosened Up; stiffness fades x1.5, then x1.125).
- The rest of the time stiffness fades at 0.7 the rate.
- With Arthritis: the joints are worse (x1.1), and Loosened Up eases them less (x0.85 instead of x0.7).
- Needs Fitness Training on.

### Positive traits

#### Renaissance Faire Geek (+10)

- +1 Spear, Long Blade, Axe and Blacksmithing.

#### Resilient (10, vanilla, re-priced)

- Vanilla's trait, untouched: less prone to disease and slower to turn. The mod charges six points more ("+6 Vitality" beside the cost) for what it adds, and the roll belongs to a Resilient chosen at creation, not one another mod hands out in play.
- A 10% chance to beat the Knox infection (sandbox option Resilient: Knox Survival Chance, 10 by default); a Run Down body (Vitality) has down to half of it. Once only: a second infection runs its course in six hours, with a notice. The roll is hidden: you get sick like anyone else, and if you are lucky the fever breaks partway through and the infection is gone. Every new infection rolls again.

#### Grit (+8)

- Pain is felt a third less: the moodle and everything pain drives (aim, mood, sleep). Painkillers still work as vanilla.

#### Fast Recovery (+8)

- The mod's own Fast Healer: scratches and cuts close half as fast again, and so does an unstitched deep wound. Not with Fast Healer or Slow Healer (the same effect). A character the old version granted Fast Healer to has it taken off once.
- After a bleed, blood volume and red cells come back half as fast again.
- Not with Hemophilia.

#### Deep Sleeper (+6)

- Needs less sleep: tiredness builds x0.7 awake (vanilla Wakeful's figure) and Vitality's five-hour night is a full one. Not with Wakeful, Sleepyhead or Restless Sleeper. A character the old version granted Wakeful to has it taken off once.
- Light rarely wakes you and costs half the rest; the dark does more good.

#### Steady Hands (+5)

- Quick hands: inventory transfers, drops, pick-ups and grabs take half the time (the same x0.5 the game gives Dexterous). Not with Dexterous (the same effect), All Thumbs or Essential Tremor. A character the old version granted Dexterous to has it taken off once.
- Splints you set go wrong and stitches you put in come out rough half as often. Your fresh stitches tear half as often.
- Stitching, pulling glass or bullets, and splinting take a quarter less time.
- Reloading and racking run a quarter faster (an ammo strap stacks), and a weapon goes to and from the belt a quarter faster.
- Not while your hands shake (alcohol withdrawal, a diabetic low).

#### Iron Gut (4, vanilla, re-priced)

- Vanilla's trait, untouched: less chance of food illness. The mod charges two points more ("+2 Vitality") for the old Iron Stomach's effects:
- Rotten and burnt food does half the harm.
- Food sickness climbs half as fast.
- A character with Iron Stomach from an older save gets Iron Gut in its place.

#### Keen Cook (4, vanilla, re-priced)

- Vanilla's trait, untouched (its recipes, +2 Cooking and +1 Butchering). The mod charges a point more ("+1 Vitality") and gives +1 Short Blade (knife work) at the start, shown on the creation screen's skills list as "(+1 trait)".

#### Blacksmith Knowledge (7, vanilla, re-priced)

- Vanilla's trait, untouched (its forging recipes, +2 Metalworking and +1 Maintenance). The mod charges a point more ("+1 Vitality") and gives +1 Short Blunt (hammer work) at the start.

#### Level Headed (+8)

- Takes the fighting in stride: [burnout](#burnout) builds half as fast.
- Not with High Strung.

#### Unwinds Easily (+4)

- [Burnout](#burnout) eases 1.5x as fast: sleep, calm hours, comforts, a drink, a smoke.
- Not with Can't Switch Off.

#### Homemaker (+4)

- A hand wash gets clothes as clean as a washboard would (25%, 10% with soap) and takes the odour out without soap; a washboard gets them twice as clean (12.5%, 5%).
- Washing wears fabric half as much, a machine or bleach included.
- Line-Dried lifts half as much again.
- Not with Slob. Needs laundry on.

#### Cool Customer (+3)

- Clothes go stale from wear, work and heat at half the rate: fresh about twice as long. Clothes worn damp still sour.
- Not with Sweaty. Needs laundry on.

#### Good Clotter (+3)

- Bleeds run down on their own twice as fast (not while glass or a bullet is still in).
- With [Blood](#blood) on, a bleed loses a quarter less blood; without it, the shorter bleed costs less health.
- Not with Hemophilia.

#### Thick Skull (+2)

- A knock to the head concusses half as often and a quarter less badly, on top of a helmet.
- Concussions heal half as fast again.
- Faints, knockouts and shock last half as long, and so does the day after a sumatriptan (the old Bounces Back, folded in; any age).

#### Slob (+2)

- Stale and musty clothes cost no mood, and fresh ones give none: the laundry moodle is not shown. Musty clothes over a wound still count for infection.
- Not with Germaphobe or Homemaker. Needs laundry on.

#### Outdoorsman (2, vanilla)

- Vanilla's trait, untouched: less affected by harsh weather. The mod adds (and says so in the description):
- Takes twice as long to get sunburnt.

#### Cat's Eyes (1, vanilla, re-priced)

- Vanilla's trait, untouched: better vision at night. The mod charges two points less ("-2 Vitality") because of the line below.
- Light wakes you more easily; see [Sleep and light](#sleep-and-light).

#### Early Riser (+1)

- Starts well rested; every night scores a little better.
- Not with Night Shift.

#### Gym Regular (+1)

- Every exercise starts at regularity 50, a Fitness Instructor's head start (65 in the 20s).
- Vitality's exercise score starts neutral instead of empty.
- Knows the Upper/Lower training plan without its magazine.
- Not with Newbie Gains.

#### Hollow Legs (+1)

- Every drink goes to your head a fifth less, so it takes more to dull pain too.
- Hangovers are milder (x0.6) and shorter (x0.7).
- Not with Straight Edge.

#### Meal Prepper (+1)

- Starts on a good diet.
- Vitality counts food variety over five days instead of three.

#### Night Shift (+1)

- Between 6 AM and 8 PM light wakes you a quarter as easily and costs a quarter of the rest.
- Not with Early Riser.

#### Nomad (+3)

- No place is home and none is missed: the Home system does nothing for you.
- A night slept with no building around (outdoors, a tent, a car) scores +0.1.
- Stale and musty clothes bother you half as much.
- Not with Homebody or Settled.

#### Endorphin Junkie (+1)

- Pumped lasts six hours instead of three, and eases stress, low mood and boredom twice as much.
- Two days without being Pumped and you are Restless (the Pumped moodle's bad side): boredom and stress creep up to a floor (30, 0.15) until you work out.
- Not with Exercise Averse or Newbie Gains. Needs Fitness Training on.

#### Newbie Gains (+2)

- An untrained body answers fast: every Strength and Fitness gain is +30% (exercise, running, carrying, the game's own).
- Each skill keeps it until it is three levels above where the character started (10 at most); a notice says when it is over, and the fitness window shows the levels to go.
- Counts with the other training boosts under their x2 cap, so it helps an ordinary routine most and a maxed-out one not at all.
- Not with Athletic, Fit, Strong or Stout, nor with the trained habits: Well Conditioned, Weightlifter, Regimented, Gym Regular, Endorphin Junkie (Natural Runner is fine). Needs Fitness Training on.

#### Regimented (+3)

- The on-plan bonus doubles: experience and recovery +30%.
- One missed target day in any seven does not break the plan.
- Not with Newbie Gains. Needs Fitness Training on.

#### Natural Runner (+3)

- A minute of jogging counts as two toward plans, the day's log and Pumped, and loads the legs half as much.
- Fitness experience while running or sprinting +25%.
- Needs Fitness Training on.

#### Well Conditioned (+4)

- Muscles recover x1.5, and a recovered group is Ready 14 hours after it was trained (20 for anyone else).
- A pulled muscle heals twice as fast.
- Not with Lingering Soreness or Newbie Gains. Needs Fitness Training on.

#### Weightlifter (+4)

- Barbell, dumbbell and improvised-weight exercises give +20% experience.
- Improvised weights are no likelier to pull a muscle than real ones.
- Not with Newbie Gains. Needs Fitness Training on.

### Age: In Their 20s (+5), 30s, 40s and 50s (-6)

Every character is in their 20s, 30s, 40s or 50s and carries one Age trait. The young start barely trained and learn fast, and their bodies forgive everything; the old arrive knowing their trade and recover slowly. The 30s are the game as it is. The creation screen asks for the age first: until one of the four is chosen nothing else is offered and Next is greyed. In Their 30s and In Their 40s cost nothing, the 20s cost 5 points and the 50s give 6 (Age 2.0, 2026-10-31; the 20s cost 6 and the 40s gave 2 before). The whole system, with every number, is in [docs/age.md](docs/age.md).

- **Profession:** the levels in the profession's main skill move by age: -2 / 0 / +2 / +3. Every skill tied for the top boost moves. Each other skill the profession boosts moves -1 / 0 / +1 / +2. Nothing goes under 0, and the profession's XP rate is kept, so a 20s Carpenter at Carpentry 1 still trains it at +125%. Fitness and Strength never move; the Unemployed get Maintenance (nothing to lose young). The creation screen shows the levels in blue, and the lost ones greyed.
- **Every day (20s / 40s / 50s against the 30s):**
  - Endurance recovery x1.25 / x0.92 / x0.85.
  - Fitness and Strength experience x1.5 / x0.9 / x0.8.
  - Scratches, cuts and unstitched deep wounds heal x1.5 / x0.9 / x0.8.
  - Stiffness fades x1.5 / x0.85 / x0.7.
  - Night wakes count x0.8 / x1.15 / x1.3 in the sleep score.
  - Red cells rebuild x1.15 / x0.8 / x0.65; a concussion heals x1.2 / x0.75 / x0.6; hangovers x0.85 / x1.25 / x1.5.
  - **Learning:** in the 20s every skill trains x1.15, anything under level 3 x1.3, the weapon skills x1.15 (they multiply: a fresh weapon skill x1.72); the 50s train new skills x0.9; the profession's own skills train x1.1 / x1.15 in the 40s / 50s.
  - **The head (the 20s only):** panic builds x1.15; smoking and drinking habits take hold x1.3 faster; cravings come x1.25 sooner (a Smoker's withdrawal, an Alcoholic's dry hours, a coffee drinker's twelve hours become under ten); a craving's irritability is x1.25; depressive episodes x1.3 and psychotic ones x1.25 as often.
  - **The metabolism:** hunger builds x1.15 / x0.95 / x0.9; caffeine, drink, food sickness and daily or course medication clear x1.2 / x0.9 / x0.8.
- **What an age cannot take** (one table, `DanTraits_AgeRules`; the description says "Age: 30s, 40s, 50s"): the 20s cannot take Arthritis, Brittle, Type 2 Diabetes, Gout, Underactive Thyroid or Hard of Hearing. The 50s are locked out of nothing.
- **Age pricing:** a trait can cost more or fewer points in a band, shown beside its cost (red dearer, green cheaper). Strong and Athletic +2 / +4 in the 40s / 50s, Stout +1 / +2, Fit -1 in the 20s then +1 / +2; Fast Learner -1 in the 20s and +1 in the 50s; Slow Learner gives a point fewer in the 20s and the 50s; Hearty Appetite gives a point fewer in the 20s and one more in the 50s. The conditions the 20s band softens give fewer points young: Multiple Sclerosis and Heart Condition 3 fewer, Asthma and Hemophilia 2, Anaemic 1. Gym Regular, Meal Prepper and Early Riser cost 2 in the 40s and 3 in the 50s.
- **In Their 20s:** Handy gives none of its starting levels and trains those skills x1.5 instead; Gym Regular starts at 65; a Heart Condition acts up less (x0.8); a Smoker starts with nearly clean lungs.
- **In Their 40s and 50s:** Handy gives +1 Carpentry more; Arthritis flares sooner (x1.3 / x1.6); Brittle bones snap more often (x1.25 / x1.5); a Heart Condition acts up more (x1.25 / x1.5); Type 2 resistance is higher; a Smoker starts with a third / over half of the lungs gone.
- **Traits only one age can take:**
  - 20s: **Quick Study (+4)**, skills under level 5 gain experience x1.4; **Natural (+3)**, the weapon skills, Aiming and Reloading train x1.25; **Hot-Headed (-3)**, a craving's irritability x1.5 and anger fades x0.7; **Restless (-3)**, Itchy Feet builds and bites twice as hard (not with Homebody); **Bottomless Pit (-6)**, hunger a third faster again and going hungry drags the mood down. (Green, every occupation skill a level lower, is retired: the band does that now.)
  - 40s: **Pace Yourself (+4)**, a tenth of the stamina a swing or sprint spends comes back; **Settled (-4)**, sleeps badly off a house bed and the first night in any new one.
  - 40s and 50s: **Reading Glasses (-2)**, reading is slow and needs good light without glasses on; **Bad Back (-8)**, a heavy load builds back pain and stiff legs (slower walking), a sore back under load can be thrown out (four hours of severe pain and no running), and a trained core eases it; **Bad Knees (-5)**, running, sprinting, climbing and stomping build knee pain, walking never rests it, sitting rests it twice as fast and a sofa or armchair three times; **Old Hand (+4)**, every skill the occupation boosts gains experience x1.25; **Delicate Stomach (-2)**, junk food and a drink on an empty stomach bring a queasy stomach.
  - 50s: **Old Injury (-3)**, one limb always a little stiff, worse and sore in the cold and damp; **Set in Their Ways (-4)**, skills outside the occupation gain experience x0.85; **Seen It All (+3)**, panic builds a fifth slower, Fear of Blood faints and filth stress halved; **Cast Iron (+2)**, medication side effects half as often and the overdose line a pill higher; **Old Bones Know Rain (+1)**, tomorrow's storm or freezing night announced the morning before.
- **What each age wants** (sandbox option *Age Wants*, one switch for the lot): the 20s get **itchy feet** after three days in the same patch of map (bored faster, a little low; somewhere new lifts them at once) and are **slow to wake** for an hour after a night that ends before seven unless there is coffee; the 40s get a touch of mood from a morning coffee and a meal at the usual hour; the 50s keep a **routine** (the same bed, a meal at yesterday's hour, a morning drink: three broken days in a row put them out of it, low and sleeping worse, until two kept days), **feel the cold** (the joints' weather x1.2 under 15 C, a low mood out in the cold, a cold night sleeps worse unless a hot water bottle was in the bed) and get more from **comfort** (stiffness fades x1.2 asleep in a house bed, a comfy chair rests Bad Knees x1.2). The health panel names your age and the want that is up.
- **Sandbox:** turn age off, set the default decade, the wants switch, the profession levels per decade (the 20s' can go negative: -2 by default).

## For everyone

These run for every character, trait or not. Most have a switch on the Vitality Project sandbox page.

### Vitality

Diet, exercise and sleep roll into one slow score.

- **Diet:** fresh, varied food lifts it; junk and neglect drag it. Variety counts over three days.
- **Exercise:** training (the fitness regularity the exercise menu builds) or a day of hard activity (running, fighting, chopping, heavy work, read from the body's metabolic rate). Activity alone keeps you at neutral; training takes you higher.
- **Sleep:** the night's score, below.
- **Fit and Thriving:** faster endurance recovery, mood and stress relief, faster healing, cold resistance, resistance to wound infection. Thriving alone adds a kilo of base carry weight and 1.5x Fitness and Strength experience.
- **Run Down and Sluggish:** the reverse, except that health is never drained; Run Down alone loses the kilo.
- The conditions above read it too, and so does how fast the body clears an infection, a concussion, an unstitched wound and a smoker's lungs.
- A night scores on hours slept (7 is full) and how rested you woke, less for waking in the night. A shorter sleep that cleared the tiredness you went to bed with counts as full hours.
- A bad night sets a same-day Slept Badly moodle. A new character starts neutral and cannot fall below it for the first day.
- Moodle: Vitality.

### Sleep and light

The light on your square while asleep sets how deep the sleep is.

- **Dark:** tiredness drains faster, the night scores better.
- **Lit:** tiredness drains slower, the night scores worse, and anything brighter than reading light can wake you (up to about half the hours fully lit). Close the curtains, turn off the lights.
- Exhaustion, drink and sleeping pills sleep through it.
- Light wakes some people more easily: Restless Sleeper, Night Owl, Cat's Eyes, anyone within six hours of a coffee, and during a depressive episode or a migraine. Restless Sleeper's two halves of a night, up to three hours apart, score as one.
- Desensitized characters have nightmares.
- A bad night makes a depressive episode likelier; sleeping with the light on makes a migraine likelier and stops sleep shortening an attack as much.

### Home

Where you sleep most nights becomes home, and home does you good. Vanilla gives you no reason to be at your base; this is one.

- Each night (not a nap, not in a car) is filed where you fell asleep: the building, or the spot in the open. Three of the last seven nights in one place make it home, with a notice. Sleep more of them somewhere new and home moves there (ties go to the newer place); nothing has to be claimed. A night away neither adds to it nor undoes it.
- **At home** (the building plus four tiles, or twenty tiles of a camp), awake: boredom (0.3 a minute), unhappiness (0.08) and stress (0.0004) ease, a night slept there scores up to +0.05, and books read up to a tenth faster. Half strength at three nights, full at seven.
- **Away** two days and you miss it: over the next day the Missing Home, then Homesick, moodle rises and an unhappiness floor of 15 comes up with it. Walking back in lifts it at once, with 15 unhappiness and a tenth of stress off, and a notice.
- Homebody doubles the good and misses home after a day, harder; Nomad has none of it. Sandbox option Home turns it all off.
- Moodle: Home (Settling In, At Home; Missing Home, Homesick).

### Burnout

Fighting wears on you over days. Stress empties itself in an afternoon; burnout is the memory of the week. (The code calls it strain: `DanTraits_Strain.lua`, the `Strain*` sandbox keys.) It never makes you fight worse: it slows what the fighting teaches, so grinding stops paying and going home does. Design and tuning: `plans/strain.md`, `plans/strain_sim.py`.

- **Builds with** kills (0.2 each, more as the day goes on: kill k since you last slept costs 0.2 x (1 + k/150); from a car a third; from a distance less, in full within 3 tiles down to 0.4 at 12 or more), minutes panicking (0.1), new wounds (scratch 1, laceration 2, deep wound 3), being knocked down (1.5), a bite (50), health under 25 (50, once a day), fever and sepsis, food sickness, pain, withdrawal for an Alcoholic or Smoker, and a hangover (2).
- **Eases with** calm hours (0.25 an hour awake, two hours after the last fight, anywhere), a night's sleep (4 in a bed, 2 rough, by the night's quality), comforts (a wash or bath, fresh clothes, a Good Meal 2-4 by tier, an hour of reading, Pumped: 2 each, the second the same day half, then nothing; x1.5 at home, x2 for a Homebody; four different ones in a day make the day's comforts x1.25), being drunk (2 an hour, up to 8 a day) and a smoke (0.75, up to 3). A fever halves what rest and sleep take off.
- Rough numbers: a supply run of 25 kills is +6, a busy day of 70 is +21, a horde day of 150 is +55 to +60; a full day off at home is about -29, a lazy one or a calm day out about -8, a shower, fresh clothes and a read at home after a busy day about -15. So a busy day with a good evening still leaves about +7: five in a row reach the upper half of Frayed and two days off clear it. A horde day puts you in Worn Down by itself.
- **Tiers** (moodle: Burnout): At Ease (under 10: combat experience x1.1), Frayed (25), Worn Down (50: unhappiness held at 15), Burnt Out (75: at 30), Breaking Point (100).
- **Experience:** combat skills (weapons, Aiming, Reloading, Strength, Fitness) x1 at 25, x0.75 at 50, x0.4 at 75, x0.15 at 100. Other skills take half that penalty, only over 50.
- **Breaking Point:** burnout holds at 100 until the first safe moment (ten minutes without a fight, no zombie within 12 tiles); then you sit down where you are for about half a minute and can do nothing else. Walking away or a zombie within 4 tiles stops it, and it comes again. Finished, burnout drops to 60.
- The first week counts three quarters (both sandbox options). Desensitized takes 0.6 of combat burnout.
- **Hardened:** you get used to it. Combat burnout (kills, panic, wounds, knockdowns) falls with your lifetime kills, up to 40% less at 2,000, and with the days survived, up to 20% less at 90; the two multiply (0.48 at both). The health panel shows the tier and which way it is going from Frayed, or while it is getting worse, and how hardened you are once that is 5% or more.
- Sandbox: Burnout, Burnout Gained %, Burnout Eased %, Lowest Combat Experience % (15), Burnout Grace Days (7), Burnout During Grace % (75), Breaking Point.
- **What else it touches:** Major Depressive Disorder episodes, Hallucinations, migraine attacks, MS flares and seizures all come more often the higher burnout is (x1.33 Frayed, x2 Burnt Out). Burnt Out brings an ex-smoker's cravings back and holds Vitality under Thriving; At Ease lifts it a little. A sensory meltdown or shutdown adds 5. Panic counts only with a zombie within 15 tiles.
- **Trait links:** Endorphin Junkie's Pumped eases twice as much; Homemaker's fresh clothes twice as much, and Line-Dried is a comfort of its own; Keen Cook's meals count a tier up; in a depressive episode every comfort but a meal or a workout does half; a Nomad gets the home bonus in any bed slept in twice of the last seven nights.
- Console: `strain`, `strain set <n>`, `strain kill [n]`, `strain comfort <kind>`.

### Blood

Bleeding drains blood instead of health.

- **How fast:** by how bad the bleed is (the game's own bleeding clock), where it is (neck three times, head, thigh and groin half as much again, chest and belly a little more, hands and feet less), and the dressing: a bandage slows it to a tenth, a shard or bullet left in bleeds through the bandage, stitches stop it, [clotting powder](#wound-care) cuts it to a quarter.
- **15% lost, Pale:** endurance recovers slower.
- **30%, Light-headed:** no sprinting, anxious.
- **40%, Shock:** endurance capped, health draining, and you can pass out for 5 to 15 game minutes.
- **45%, Bleeding Out:** passing out more often. **Half your blood is death.**
- **Recovery:** volume comes back in about a day if you drink, and makes you thirsty. Red cells take about a week, faster fed, asleep and with good Vitality; while short you tire sooner.
- The wound itself still hurts until it is dressed and stitched, as in vanilla.
- Moodle: Blood Loss. The sandbox option Blood Loss turns it off (vanilla bleeding).

### Wound infection

Replaces vanilla's one-roll infection.

- **Each hour** a wound may take an infection: likelier for a deep wound or bite than a scratch, much more with a shard or bullet left in, open or under a spent bandage, or under dirty or bloody clothes. Far less once disinfected, and not at all while disinfectant or garlic is on it (or under a fresh alcohol bandage).
- Prone to Illness and Resilient count, and so do Diabetes (high sugar), Vitality, iron and smoking.
- **Incubation:** 8 to 16 hours unseen. Cleaning the wound then ends it.
- **Growth:** the wound's infection level (the health panel, the pain) climbs about 2 a day, and the wound stops healing. Disinfectant and garlic still push it back.
- **Level 5, spread:** disinfectant and garlic stop working and only antibiotics do. The fever (temperature, the Sick moodle, tiredness, thirst) follows hours to a day or two later. Past that, sepsis drains health, faster the worse it gets. Untreated it kills in a couple of days.
- **Antibiotics** are the game's own pills, one a dose. Each tops up a level in the blood that halves every six hours; while it is high enough the infection falls back. A dose every eight hours keeps it there; ten doses finish a course (a box holds 12). Stop early once it is gone and it has a coin flip to come back. Vanilla's one-pill cure is gone.
- A fever makes for a bad night, brings on migraines, raises blood sugar and irritates asthma. Sepsis brings delirium.
- Zombie infection is untouched, except for [Resilient](#resilient-10-vanilla-re-priced)'s chance to beat it.
- Moodle: Infection. A sandbox option turns it off.

### Catchable illness

Anyone can catch a cold, the flu, pneumonia, strep throat, a stomach bug or food poisoning (design: `plans/illness.md`).

- **Common cold (viral):** getting wet and cold fills the game's own cold meter; full, it is a chance of a cold a day or so later rather than the game's instant one, and now and then one comes from nowhere (twice as often November to March). Sneezing and coughing (zombies hear them; a tissue muffles them), tiredness, a low fever in a bad one; three days to a week.
- **Flu (viral):** goes round November to March; once you have had it you are immune for the season. A high fever, aches, stamina held under half, a cough zombies hear; five to ten days. Worse for Asthma, Heart Condition, Smoker, Diabetes and the 50s.
- **Pneumonia (bacterial):** a cold or the flu going to the chest, far likelier running or sprinting, soaked, chilled, smoking or with Asthma. A high fever, stamina held low, a rattling cough, and at its worst health drains. Two to three weeks untreated, under a week on antibiotics. On top of the flu the two fevers stack past what the body can take: get antibiotics.
- **Strep throat (bacterial):** most often while a cold runs. A very sore throat and a fever for a week or more; two or three days on antibiotics.
- **Stomach bug (viral):** eating with dirty or bloody hands. Nausea, cramps, thirst and a low fever for one to three days. Wash your hands.
- **Food poisoning (bacterial):** rotten, raw or stale food, 6 to 24 hours later, on top of the game's own queasiness. Sickness, cramps, a fever and hard thirst for a day or two: drink, or the game's Dying of Thirst costs health. Iron Gut halves the chance, Weak Stomach adds half.
- **Getting over it:** sleep (best at home) speeds the course, running and sprinting slow it. Antibiotics shorten the bacterial ones (pneumonia, strep, food poisoning) and do nothing for the viral ones (a cold, the flu, a stomach bug). After a cold or the stomach bug you are immune for weeks.
- **Catching it:** Prone to Illness, Resilient, Vitality, age (less in your 20s, more in your 40s and 50s), sleep debt, hunger and stress all count; smokers catch more colds.
- **One fever:** an illness's fever and an infected wound's add up (the worst in full, the rest at half). Past the top, the fever itself drains health, so two bad ones together can kill. An illness's fever also lets a wound infection grow faster. Every system that reacts to a fever (sleep, migraines, seizures, MS, the heart, blood sugar, asthma, hallucinations, burnout) reacts to an illness's too.
- **Medicine eases the symptoms, not the illness:** Pink Stomach Relief (bismuth: nausea, cramps, the runs), Motion Sickness Tablets (dimenhydrinate: nausea, drowsy), Promethazine (prescription: most of the nausea, very drowsy), Night-Time Cold and Flu Liquid (fewer coughs and sneezes, a lower fever, puts you to sleep), Daytime Cold and Flu Capsules (the same without the sleep), DM Cough Syrup (fewer coughs). Antihistamines help a cold a little. Painkillers and the two cold medicines bring a fever down, but not the danger of one past the top. In the loot only while Catchable Illness is on.
- **Herbs help a little, for 3 hours** (eaten, or in a mug of tea or a dish): Lemongrass, ginger or mint for nausea, chamomile for cramps, Common Mallow, thyme or honey for the cough, Black Sage or honey for aches and a sore throat. Gentler than the medicine, and the only help on a primitive run.
- **The health panel** tells you what you have by First Aid: the signs, a guess, the name and how it is going, then how long it has left (see [What First Aid tells you](#what-first-aid-tells-you)).
- Sandbox (Health page): Catchable Illness (off by default: turn it on to opt in), Illness Frequency, and each illness on its own. Off: the game's own cold and food sickness.

### Wound care

- **Bandages** wear out over about a day, faster wet and faster still as blood soaks through. Spent, a bandage only halves a bleed and invites infection, and you are told to change it.
- **Unstitched deep wounds** heal at about a third of the speed, and hard use of the limb can open them again.
- **Fresh stitches** can tear: swinging a weapon with a stitched arm, sprinting or running on a stitched leg, less on the torso, less under a bandage. They hold better as they heal and are sound once the game's stitch time passes 40. Torn, the wound is open and bleeding again.
- **Stitching is a First Aid roll:** 45% rough at level 0, 5% less a level, never under 3%; a suture needle or needle holder takes it to 0.6 of that, Steady Hands halves it. Rough stitches knit at half speed, tear twice as easily, ache, and let infection in like an open wound until they are sound. A stitcher at level 3 or more can tell. Take them out and stitch again.
- **Splinting is a First Aid roll:** half the time badly set at level 0, 6% less a level, never under 2%. Set badly, the bone heals at half speed and hurts; only a setter at level 3 or more can tell. Take it off and set it again.
- Moving on a broken leg with no splint makes the break worse.
- A sandbox option turns it off.
- **Clotting powder** (new item, 5 uses; medicine cabinets, first aid kits, doctors' and medics' bags, pet shops, salons, army medical): right-click a bleeding part in the health panel with the dressing off. A scratch or cut stops bleeding; a deep wound's bleed is halved and then cut to a quarter for 12 hours (it still needs stitches), and a bandage over it soaks that much slower. It stings, less with First Aid. Barely helps with a shard or bullet still in (x0.6); a hemophiliac's bleed only halves and never stops. The clot breaks if the wound tears or opens again. Fear of Blood can faint at it, like a bandage. Not switched off with wound care.

### What First Aid tells you

The health panel's wound list is written for the examiner's First Aid level: your own, or the doctor's for a patient, read live.

- **0 to 2:** what anyone can see. Scratched, cut, a bad cut, bitten, bleeding, something stuck in it, a dressing, "might be broken", and an infection only once it is red and swollen. No severities.
- **3 to 5:** the game's own detail, plus infected, a dressing wearing thin, a badly set bone and rough stitches.
- **6 to 8:** how far an infection has got and how stitches are holding.
- **9 and 10:** an infection that has not shown yet, and how far a break has healed.
- **Illness** (a section under Blood): at 0 to 2 the signs, at 3 to 5 a guess (a stomach bug and food poisoning look the same), at 6 to 8 the name, viral or bacterial, the day and the fever to a tenth of a degree, at 9 and 10 how long it has left and what is still brewing.
- Wraps whichever list drawing is installed, so it works over mods that replace it (NestedHealthInfo), and leaves the debug view alone.

### Concussion

- **Causes:** a hard landing (from about the second floor up), a car crash (by the speed the car loses: nothing under about 25 km/h lost, so running down a zombie at speed is nothing; a wall at 50 a good chance; certain and severe from 70), being hit by a car, or a weapon hit that takes health off the head. A helmet makes it less likely and less bad.
- **Dazed:** a headache, drowsy.
- **Concussed:** sick to the stomach too, bright daylight makes the headache worse, slower to get your breath back, and running or fighting can bring on a dizzy fall; a quarter of the time it knocks you out briefly.
- **Badly concussed:** knocked out on the spot for 5 to 15 game minutes.
- **Healing:** rest heals it, sleep twice as fast; running and fighting stop it healing. A second knock lands on top of the first.
- **The headache after:** a chance (half, plus half the severity) of a post-concussion headache one to two and a half days later, often after the concussion has cleared. It builds over six hours to a pain worse than the knock's own, holds, and fades over its last twelve hours, lasting a day to two by severity. Sleep gets through it half as fast again; daylight makes it worse; painkillers dull it.
- It brings on migraine attacks and makes light wake you more easily. Shown on the head in the health panel.
- Moodle: Concussion. A sandbox option turns it off.

### Passing out

Shock, a concussion and Fear of Blood can all put you on the floor.

- You fall, end up sitting, the screen goes black, and you can do nothing until you come round, for game minutes but never under eight real seconds. The time controls stay yours throughout: fast-forward, play and pause all work while you are out. After those eight seconds the game fast-forwards for you (the second fast-forward, once, if you have not picked a speed yourself), and it goes back to normal when you come round. You come round sitting on the floor and get up yourself. Zombies can still get to you.
- In a vehicle there is no fall: you slump in the seat, and a driver's engine cuts out so the car rolls to a stop.
- A faint is shallow: anything wounding you jolts you awake. A concussion knockout is not.

### Sunburn

- Outdoors in sunshine (day, no rain, less under cloud, nothing at 5 C and full from 20 C, full from 11 to 3 and gone by 7 morning and evening), every body part no clothing covers builds exposure. About three hours of midday summer sun burns bare skin; "your skin feels hot" comes first.
- A burnt part hurts, on that part, for a day, easing over the last six hours. The game adds the parts up: one burnt hand is a nuisance, a whole body burnt is agony for most of the day.
- It makes for a worse night, and the health panel shows Sunburnt on the part. Shade or indoors lets exposure fade.
- Skin toughens: each burn makes the next take longer, and the tan fades over a month. Outdoorsman skin takes twice as long to burn.
- **Sun block** (new item, as common as toothpaste; 8 coats) keeps the sun off all bare skin for 8 hours a coat. You are told when it wears off.
- Moodle: Sunburn, with a good side while sun block is on. A sandbox option turns it off.

### Dehydration

- Vanilla thirst only costs health at the top end. Hours at Thirsty or worse (twice as fast Parched, three times Dying of Thirst) now build a load: a headache, tiredness and slower endurance recovery.
- It drains in about two hours once you have drunk.
- Moodle: Dehydration. A sandbox option turns it off.

### Anger

The vanilla Angry moodle does nothing in the base game. Here it costs you, from Annoyed up; Irritated is only the warning. A smoker's withdrawal raises it (up to Annoyed at full withdrawal; Angry in the 20s or with Hot-Headed), and so does an Alcoholic's (up to Annoyed while craving and Angry once the shakes start, at the deepest habit; a drink or sleep takes it back off). Anger from another mod counts the same.

- **Rough:** every melee hit has an extra chance to wear the weapon: half as much again at Annoyed, double at Angry, two and a half times at Furious. Anger never takes a weapon's last point. Furious swings cost extra endurance.
- **Loud:** from Angry up the character curses out loud now and then (about once an hour, more often and louder at Furious), and zombies nearby hear it. Never asleep, and never within three minutes of a cough.
- **Can't concentrate:** reading takes longer: x1.15 Annoyed, x1.3 Angry, x1.5 Furious.
- **Sloppy fine work:** splints set badly and stitches come out rough more often (x1.25, x1.5, x2), and installing or removing a vehicle part is 5, 10 or 20 points less likely to succeed and as much more likely to damage the part. The mechanics window shows the angry chance.
- The moodle's descriptions say so. The sandbox option Anger Has Effects turns it off.

### Hangovers

- Drink past a light buzz and a hangover waits for you to sober up, or to wake: at least six hours of headache, low mood, thirst and tiredness, longer and with nausea after a heavy night.
- It follows how much you drank, not how long the drunk lasts: what used to be two hours properly drunk at the game's own sobering speed (nearer five at this mod's slower one) is a full-strength one, and even a small one is felt (never under two fifths strength).
- Endurance comes back slower while it lasts (up to 40% slower), and bright daylight outdoors makes the headache worse.
- Painkillers only dull it: one taken while hungover works for half as long.
- A drink hides it and stops the clock, and counts toward the next one.
- Alcoholics carry the habit as tolerance: more drink to feel it, withdrawal sooner and harder, hangovers a little milder.
- Moodle: Hangover. A sandbox option turns it off.

### Drink relief

- Vanilla treats any sip of alcohol as a full dose of beta blockers and painkillers, however small. That is undone.
- Relief follows the Drunk moodle instead: pain reduction of 20, 40, 60 or 80 by level, and panic that settles at a quarter, half, three quarters or the full beta-blocker rate.
- Being drunk lifts the mood too: unhappiness, stress and boredom drain while you are awake, faster the drunker you are. Tipsy takes the edge off (3 unhappiness an hour); blind drunk takes 30 an hour, so an evening of it clears even a severe mood. The hangover is the price. A depressive episode keeps its own floor.
- A sandbox option turns it off.
- **Being drunk lasts.** The game sobers you up in real time: a full Drunk meter is gone in about eight real minutes, 3.3 game hours on a one-hour day and less on longer days. Here a full meter takes eight game hours on any day length, so a few drinks last the evening and a bottle lasts the night (and some of the morning). The sandbox option Sobering Up (hours) sets it; 0 is the game's own speed. What a drink costs (the hangover, an Alcoholic's habit, gout's meter, a diabetic's sugar drop, a depressive episode's severity) is scaled to match, so it follows how much you drank, not how long it lasts.

### Medication

One list of drugs that every trait reads (`DanTraits_Meds.lua`).

- **Daily drugs** (beta blockers, anticonvulsants, metformin, baclofen, amantadine) have a level in your system that every pill tops up and a half-life drains, and a build-up: a little after the first pill, fully after a few days of regular doses. A missed dose lets them fade slowly, not all at once.
- **Rescue drugs** (diazepam, sumatriptan, prednisone) work at once while they are in your system.
- **Everything else** that is taken is on the list too (inhaler, nicotine gum, painkillers, sleeping tablets, caffeine pills, the insulin pen's doses): each keeps what it does and gains a level, a side-effect roll and a too-many effect. Four painkillers at once bring strong nausea, too many sleeping tablets a blackout risk, five inhaler puffs or four caffeine pills the shakes (and chest pain twice as likely for Heart Condition).
- **Side effects:** on each day a drug is taken, a small chance (3%, sandbox option Medication Side Effect Chance) of its mild side effect for a few hours. Stomach ones bring on the game's nausea moodle. Some act on anyone the whole time: prednisone's hunger, baclofen's drowsiness, amantadine's dry mouth.
- **Wearing off:** a drug's moodle (beta blockers, anticonvulsants) is paler green while it builds up and full green once it has, and goes out when the drug leaves your system. You are told when a protecting drug lapses.
- **Medication reminder:** a character on a daily drug for one of their traits (beta blockers, anticonvulsants, metformin, baclofen, amantadine, antidepressants) gets a Medication moodle: **Medication Due** from two hours before the next dose (once-a-day drugs every 24 hours, the others every 12), **Missed Medication** once it has worn off and the effect is slipping. Gone once the effect has faded completely. Sandbox option Medication Reminder Moodle turns it off.
- **Medication window:** a pill bottle button beside Fitness on the health panel (your own; "Medication" on hover) opens a Medication window that lists those drugs with when each was last taken and when the next is due (green), due now (orange) or worn off (red), kept up to date while it is open.
- **Starting Medication** (sandbox option, on): a character who starts with a condition starts on its drug, built up, with the medication. Off, they find their own.
- **Diazepam** (new item): the panic drop vanilla beta blockers used to give, for about an hour and a half.
- **Medication affects everyone** (sandbox option, on): a medicine does what the drug really does to whoever takes it. Off, a medicine only does what it is for.
  - *For anyone it is in:* beta blockers, panic builds a quarter slower and the hands are steadier (a rough stitch or a badly set splint is half as likely, reloading is a quarter faster); diazepam, harder to wake and stiffness fades half as fast again; prednisone, stiffness fades half as fast again and tiredness builds a tenth slower; amantadine, the flu is caught less than a third as often and passes half as fast again; antihistamines, motion sickness tablets, promethazine and night-time cold liquid, harder to wake; daytime cold capsules, a tenth less tired and hungry but lighter sleep.
  - *Without the condition:* prednisone, over three days illness catches 40% easier, deep wounds close a fifth slower, infection grows a quarter faster, lighter sleep; levothyroxine, over five days less tired and losing weight (about 3 kg a month), but a quarter hungrier, on edge, shaky, sleepless and the heart strained; metformin, a little less appetite and slowly losing weight (about 1 kg a month); anticonvulsants, calmer and slower to anger but drowsy and clumsy; amantadine, a little less tired, lighter sleep; iron, lost blood rebuilt half as fast again; antidepressants, no lift in mood (the game's own is taken away: they do nothing for a mood that is not depression), lighter sleep and less appetite; sumatriptan, tired and stamina slow; nitroglycerin, light-headed with a chance of fainting; colchicine, nausea and thirst; an inhaler, shaky and jittery.
  - *A diazepam habit:* five days in a row, then a day and a half without, and three days of withdrawal follow (on edge, sleepless, quick to panic). A dose ends it and keeps the habit.
  - *Insulin without diabetes:* anyone can inject (the menu warns). One dose is hardly felt, two are a real low, three or more the worst of it: shaking hands, blackouts, health down to the same floor a diabetic's low stops at. Sugar brings it back. Metformin can be taken by anyone too.
  - *Nicotine gum without the habit:* a light head, a sour stomach, and the meter that makes a Smoker fills. An ex-smoker's gum is as safe as before.
  - *What your character knows:* First Aid 4 puts what a medicine does to anyone on its tooltip, First Aid 6 what it does without the condition.
- **Medicines that do not mix** (sandbox option Medicines Clash, on). Each rule builds to full strength over a quarter of an hour to two hours while it holds and fades as slowly.
  - *Sedatives add up:* diazepam, sleeping tablets, promethazine, antihistamines, motion sickness tablets, night-time cold liquid, baclofen, anticonvulsants, and alcohol from Drunk (very drunk counts twice). Two: heavy, clumsy, hard to wake. Three: blackouts and health slowly falls. Four: health falls fast and nothing wakes you; it can kill.
  - *Stimulants add up:* daytime cold capsules, caffeine pills, an inhaler, an adrenaline shot's rush, and levothyroxine in a body that did not need it. Two: on edge, quick to panic, shaky, sleepless, the heart strained. Three: a chance of a heart attack, for anyone.
  - *Blood pressure:* beta blockers, nitroglycerin, alcohol. Two of them: fainting.
  - *An antidepressant with sumatriptan, cough syrup or a cold medicine:* a fever, shaking, on edge.
  - *A steroid with painkillers, the pink stomach liquid or alcohol:* a sick stomach that bleeds (blood is lost with no wound to dress).
  - *Metformin with alcohol:* sick and exhausted.
  - *A beta blocker* halves what an inhaler does, and hides the first signs of a low blood sugar (the meter still reads true).
  - *Iron and levothyroxine* within four hours of each other: only a quarter of the levothyroxine gets in.
  - *The pill load:* more than three medicines in you at once that are not your own prescriptions. Over days: a sick stomach, tired, stamina slow. Two days to clear.
  - *Your own prescriptions:* in the adding-up rules a drug you need counts half, and the pairs do not run when both drugs are prescribed for conditions you have (Heart Condition's beta blocker and nitroglycerin; Depression's antidepressant and Migraines' sumatriptan; Asthma's inhaler and Heart Condition's beta blocker). A drink on top still counts.
  - *Hidden until known:* the Something Is Off moodle does not say what. First Aid 3 names a combination once it is running, First Aid 6 warns that a medicine should not be mixed, First Aid 8 says with what. A combination you have been through you know for good (and it is worth a little First Aid experience); the Pharmacist's Handbook teaches them one a sitting, and shows them all while it is at hand.
- **What a medicine's tooltip says.** The bottle shows the label only: what it is, what it treats, the dose, how many. Under it, a short line each:
  - *always:* how it works, when it is your own prescription or a medicine anyone uses (painkillers, sleeping tablets, cold and stomach remedies, diazepam, caffeine pills);
  - *First Aid 2:* how it works for everyone else, side effects, what too many does;
  - *First Aid 4:* what it does to anyone;
  - *First Aid 6:* what it does without the condition, and that it should not be mixed;
  - *First Aid 8:* what it must not be mixed with;
  - *in red:* "Clashes with something already in you", when taking it now would set off a combination you know.
  - *with the Pharmacist's Handbook at hand:* all of it, at any First Aid.
  - The Medication window also lists what is in your body, your notes on every medicine you carry, and the combinations you know.
- **Training First Aid** (sandbox option First Aid Practice, on).
  - *Practice on a corpse:* right-click a human or zombie body (not a skeleton), First Aid Practice. Practise Stitching needs a needle and thread (a length is used) or a suture needle (used up); Dissect needs a scalpel or a sharp knife (it may dull) and teaches two and a half times as much. Each once per body. A body over a day old teaches half and turns the stomach; over three days, a quarter. It lowers your mood, half as much again for each practice already done that day, and leaves blood on you. With Fear of Blood: panic, and you may faint.
  - *The Pharmacist's Handbook:* right-click, Study (First Aid). A sitting teaches First Aid and the next combination of medicines that must not be mixed. Three sittings a day; it is boring and tiring. An Illiterate character cannot.
- **The Pharmacist's Handbook** (new item, weight 5, rare: a doctor's desk is the likeliest place, then a medical office counter, the medical shelves of bookshops and libraries, clinics and pharmacies). The tome a pharmacist looks medicines up in.
  - *At hand,* any character who can read sees everything about a medicine on its tooltip and everything it must not be mixed with, whatever their First Aid, and can name a combination that is running.
  - *At hand means* in your main inventory, not in a bag (a bag would take the weight off), or within a step of you: on the floor, on a shelf, in a desk, in a bag you have put down.
  - *First Aid is what you remember; the handbook is looking it up.* Looking a thing up does not teach it. Studying does, a combination a sitting.
- **Baclofen as a muscle relaxant** (for anyone; cyclobenzaprine was folded into it, and an old bottle of it still works as baclofen): one tablet works for about 12 hours: stiffness fades twice as fast, a pulled muscle's pain and stiffness halve (it heals no sooner), a Bad Back's pain and stiffness halve (a third off thrown out). Mild drowsiness, far drowsier with a drink. Without MS, training on it gives 15% less experience and a pull is half as likely again; with MS it is the daily pill and training is as usual. Too many at once: limp and barely awake.
- **Adrenaline auto-injector** (new item, rare: likeliest in an ambulance or a doctor's bag, now and then in a bathroom cabinet or a handbag; one shot): for an emergency, anyone. For two hours no tiredness at all, full stamina that comes back half as fast again, but stress, shaking hands (a swing can drop the weapon) and, with a Heart Condition, strain three times as fast. Then the crash: the tiredness it held off comes back over half an hour with a quarter on top (and a little more), then six hours of comedown (stamina back at half speed, low mood, a headache, the shakes for the first hour); asleep it passes four times as fast. A 1 in 4 chance of a heart attack, sometime in the first 40 minutes, and each shot within a day adds another 1 in 4 (the fourth is certain). A shot during the crash only puts it off and makes the next one worse. Beta blockers blunt it: half the lift, half the risk. Moodle: Adrenaline.
- **Pill Caddy** (new item, uncommon): a belt-worn weekly organiser that holds medication only. Capacity 1 (Organized makes it 2). Found in medicine cabinets, bedside drawers, handbags, on pharmacy shelves and on the odd zombie, and a found one often has a bottle or two in it. A new character with a medical trait has a 1% chance to start with one.
- Daily drug bottles hold 30 pills, most of the mod's bottles spawn partly used (Prednisone, Baclofen and Amantadine full), and part bottles merge like vanilla's. Every tooltip says what the drug treats, how to take it and its side effects. Antidepressants keep Depression's own three-day regimen, with a moodle of their own: paler green while a pill's coverage runs, full green once the three days are up, gone when a day is missed.

### Laundry

Washing and drying clothes take some care (`DanTraits_Laundry*.lua`; design in [plans/laundry.md](plans/laundry.md)). It has its own sandbox page, Vitality: Laundry, and one switch turns it all off. Moved here from Dan's Vanilla Fixes, which no longer touches washing.

- **Hand washing has floors.** Without soap, blood and dirt only come down to 40% per patch; with soap or cleaning liquid, to 20%. Carry a **washboard** (new item: laundry rooms and cleaning shelves, or made from a plank with sheet metal and nails, or carved with Carving 2) and it is 25% and 10%, at half as long again. Only a washing machine gets clothes fully clean (and washes them fresh), whether or not you stay beside it while it runs. A garment with nothing to gain is not washed, and the character says why. Take A Bath And Shower's bath wash keeps the same floors.
- **Wringing leaves clothes damp** (50%, shoes 70%), so it saves time but not the drying.
- **Damp clothes go musty.** A garment that stays 30% wet or more for 6 hours turns musty; worn, the hours count half as fast again. Worn clothes dry at a quarter of the game's own pace (sandbox Drying on the Body; the game dries a soaked shirt on you in about 20 minutes), and every hour worn damp adds odour, so clothes straight out of the washer are best dried first. Musty clothes stay musty until washed. Ways to dry: a dryer, body heat, any container (the game's own, 20 points an hour), **by the fire** (right-click a lit campfire, fireplace, barbecue or stove, or a damp garment near one), or a **clothesline**.
- **Sweat makes clothes stale.** Worn clothes build up odour: slowly just worn, faster with hard work and heat. Underwear, shirts, trousers and socks go fastest, jackets and hats at half the rate, jewellery and bags not at all. A soapless hand wash takes odour down to 30, anything else all of it. Clean but stale clothes can be washed from a water source's menu: Freshen up clothes.
- **Fresh Clothes.** When everything you wear (shoes aside) is clean, dry and fresh, the good side of the moodle shows: unhappiness eases half a point an hour and stress a little. **Line-Dried** (half or more of it dried on a clothesline in daylight since its last wash) doubles that. Germaphobe gets twice the benefit.
- **Moodle: Stale Clothes, then Musty Clothes**, from the worst garment worn. Each lifts unhappiness a little, stopping at 20 (30 for musty); Germaphobe feels it twice as much, and stale clothes count as dirty for Germaphobe's clothing share. A musty garment over a wound counts as dirty clothing for infection.
- **Blood sets in.** Blood left 3 days on a garment leaves a stain (half of it, at most 20%) that no wash gets under, washing machine included. **Bleach** gets it out: Bleach stains out at a water source, 0.1 L a garment. Hard on fabric.
- **Washing wears fabric.** Each wash has a small chance to take a condition point off: 1% by hand, 3% on a washboard, 4% in a machine, 25% with bleach. Never a hole, never under 1.
- **Clotheslines.** The pulley clotheslines in yards each hold 15, and you can put one up yourself: right-click the ground with two long sticks, planks or saplings and two lengths of rope, twine, sheet strips, denim strips or wire carried (Put up a clothesline, east-west or north-south); one you put up can be taken down again. Clothes on a line dry with the weather: fast in sun, wind and warmth, slowly at night or in the cold, and rain soaks them again; under a roof, at a steady pace. Daylight also airs out a little staleness (never under 30).
- **Keeping clothes clean.** A worn **poncho** takes the blood and dirt for the parts it covers. The garbage bag poncho wears as it is used (a chance at a condition point each time blood or dirt lands on it, and each ten minutes of hard work or heat) and falls apart at nothing; besides the game's recipe there is a rough one (one bag and a knife or scissors, no skill). **Fabric protector** (new item, with cleaning supplies and in shoe shops) and **fabric wax** (made from two candles and an empty tin) treat a garment so only half the blood and dirt that lands on it stays and it gathers smell at half the rate (a quarter with a dryer sheet), for about five washes and a good few hours of fighting.
- **Dryer sheets.** A box of 20 (new item: laundry rooms and cleaning shelves). Right-click a dryer with the box on you to put one in with the load: everything that comes out dry goes stale half as fast once worn, until its next wash. One sheet a load; it waits in the dryer until a run, and the option is greyed while the dryer runs or has a sheet in. Clothes put away never go stale, sheet or not.
- Garment tooltips show the state: damp and how long before musty, stale or musty, a set-in stain, fabric protector left, dryer sheet, washes so far.
- **Load the washer in one click.** Right-click a washing machine (or a combo washer/dryer set to wash, or a stacked pair's washer): Put dirty clothes in the washer (N) walks over and moves every dirty or bloody garment you carry, bags included, into it. What you wear stays on. This one works with laundry off too.
- **Traits.** Sweaty (-2) and Cool Customer (+3) change how fast clothes go stale, Slob (+2) is not bothered either way, Homemaker (+4) washes better, and Sensitive Skin (-2) itches in damp, musty, unwashed or dryer-sheet clothes. Laundry reaches into other traits too: Nomad minds stale clothes half as much, a Homebody's clothes line-dried at home lift twice as much, bleaching indoors irritates Asthma, washing bloody clothes stresses Fear of Blood, and every garment scrubbed on a washboard strains a Bad Back. With laundry off, none of it does anything.

### Reading

Reading for pleasure is something to carry on a run (`DanTraits_Reading*.lua`; design and as-built notes in [plans/reading.md](plans/reading.md)). Its own sandbox page, Vitality: Reading, with one switch to turn it off. Skill books, recipe magazines, fliers and brochures stay vanilla. Built in Dan's Vanilla Fixes, moved here on 2026-10-15.

- **Every title is tagged.** Every vanilla novel, comic, magazine and newspaper has one of 18 genres, a page count and a hidden quality of one to five stars, from a table generated out of the game (`DanTraits/tools/gen_reading_data.py`). Books from other mods read as Popular Fiction, 120 pages, three stars.
- **Long reads.** A novel is 1.5 minutes a page (half a minute for picture media), scaled by the game's Minutes Per Page and by everything that changes vanilla's read time (Fast and Slow Reader, glasses, sitting). A 350-page novel is about nine hours, six with Fast Reader. The relief arrives page by page, not as a lump at the end, and the stress and unhappiness part of it climbs with the sitting: 0.4 of the rate on the first page, 1.3 after an hour without stopping (20 minutes for picture media), so an afternoon lost in a book does more than the same pages in snatches. Put it down and pick the same title up within 15 minutes and you are still in it.
- **Bookmarks.** Your place is kept per character and on the copy. Right-click **Read a chapter (~30 min)** reads a chapter's worth and stops.
- **Taste.** Each character likes one genre and dislikes another, found out about 30 pages in. A liked book does a quarter more, a disliked one half as much and brings a little boredom back.
- **Good Read moodle** on finishing a book: Good Read, Great Read (four or five stars, or a liked genre) or Loved It (both). About two days for a novel, half a day for a comic or magazine, with one bonus set by the genre that the moodle names: a stat that eases (panic, stress, low moods, boredom, stamina), a few skills' XP at +5%, or Serious Reading's faster pages. One at a time; a better finish takes over.
- **Real books.** About 200 real titles from before July 1993; a novel in loot has an 8% chance (sandbox) of being one from its genre.
- **Vitality's say.** At home a page does 15% more good by the home's strength (30% for a Homebody); concussed, half as much and a quarter slower; a Really Bad Day's first day gets a quarter more comfort from any book; in the 40s without reading glasses a page takes a tenth longer, in the 50s 15%.
- **This Is Your Life:** finished books and tastes found out go in its survivor journal.
- The tooltip shows the genre, how you feel about it once you know, pages read of the total, and your verdict once finished. With Dan's Vanilla Fixes on, its item info adds the time left to finish.

### Fitness

Training with a body that tires, recovers and rewards a routine (`DanTraits_Fitness*.lua`; design and as-built notes in [plans/fitness-overhaul.md](plans/fitness-overhaul.md)). Sandbox option Fitness Training turns it off; Pulled Muscles turns off just the strains; Training Experience (%) sets how fast Fitness and Strength grow (100 by default).

- **Sets in reps.** The fitness window asks for reps, not minutes (10 to 60; stretching still takes minutes). The set ends on its last rep or when you are exhausted (about 50 reps, 38 of the heavy ones), with a bar over the head counting them off.
- **Four muscle groups**: arms, chest, core, legs. Each rep loads the groups the exercise works, the same for a slow squat as a quick push-up: a set of 50 leaves a group at 0.83 of a full load. Jogging, carrying and hard work load them by the minute. Load wears off over about a day and a half awake, twice as fast asleep, faster with good Vitality and young, slower old.
- **Train it at the right time.** A group recovered and trained 20 to 96 hours ago is Ready: +25% experience. Come in Sore and it is -40%, Overworked -70%; past 45 minutes on one group in a session, half. The fitness window shows each group's state and the experience the exercise would give now.
- **Pulled muscle.** Training sore muscles, or one group for too long, can pull a muscle: pain, a stiff part, and that group cannot be trained for a day and a half. Improvised weights make it likelier, a weight bench less.
- **Pumped** after 15 minutes of training: three hours of stress, low mood and boredom easing, and it counts as exercise against depression. **Overtrained** after seven hard days in a row: less experience, worse nights, slower stamina, until two easy days. A hard day is 40 minutes of training plus 6 for each level of Fitness and Strength (100 minutes at 5 / 5, 160 at 10 / 10).
- **New exercises.** Curls, One-Arm Curls and Overhead Press with whatever heavy thing you carry, named for it (Log Curls, Car Battery One-Arm Curls): a log, a propane tank, a full bucket, a sandbag, a car battery, a paint can. The heavier, the more it builds. **Stretching**: no experience, twice the recovery while you do it, a progress bar over the head, and ten minutes leaves you Loosened Up (faster recovery, stiffness fades sooner, Arthritis and MS eased 10%). **Jogging**, a **loaded carry** and **hard work** count by themselves.
- **Weight bench**: within three tiles, barbell and dumbbell work is worth 15% more and strains less. Right-click a weight bench or treadmill: Work Out.
- **Training plans.** Pick one in the fitness window: Full Body for everyone; Upper/Lower, Push Pull Legs, First Five Miles, Strongman and Active Recovery from magazines (a Fitness Instructor knows them all). Do a day's job and you are On Plan: +15% experience and recovery, and a better Vitality exercise score. Miss a job and you are off it for the two days after, then back (Regimented forgives one miss a week). The window shows today's job, whether you are on plan (or why not, and when it comes back) and the last seven days, with a notice when you go on or off.
- **Magazines.** Five, in gym lockers, sports shelves and magazine racks. Each teaches its plan and adds to all experience for good: Strength +10% (the two Iron Monthly), Fitness +10% (Pavement, Limber), both +5% (Strongman Quarterly).
- **Traits:** Well Conditioned, Weightlifter, Natural Runner, Regimented, Endorphin Junkie, Newbie Gains, Lingering Soreness, Injury Prone, Exercise Averse, Inflexible (see the trait list).
- **Experience arithmetic.** Every system that changes what a gain is worth (training state, the plan, the magazines, Newbie Gains, age, Burnout, an ADHD hyperfocus) multiplies into one factor for that gain, and a penalty can never take more than the gain or drop you under the level you hold. Vitality's Thriving is an addition on top.
- **Your other traits:** a workout lowers blood sugar with either type of Diabetes, during it and for hours after; burpees set off Asthma like a run; heavy lifting and burpees strain a Heart Condition; 20 minutes on the legs in a day helps Brittle bones; improvised two-handed lifts load a Bad Back, and a Bad Back pulls more easily in the core.
- **Hot water bottle** (the game's own, found empty in bedside tables, closets, wardrobes and kitchen drawers): fill it with water and heat it on a stove, in a microwave or by a fire. It stays Hot for an hour and Warm to three, cold at four (in bed hot 1.5 hours and cold at six; outdoors below freezing hot half an hour and cold at two); its tooltip says how long. Right-click it, Hold on sore muscles, and pick a group: for up to 30 minutes that group recovers twice as fast Hot (1.5x Warm), its stiffness fades, a pulled muscle there heals about two hours sooner, a Bad Back eases on the core, and Arthritis's joints ache less while you hold it and for an hour after. Carried Hot or Warm while asleep, every group recovers a quarter faster (15% Warm) and a cold night (10C or below) scores a little better. Emptying it loses the heat.
- Moodles: Sore Muscles (Sore, Overworked, Pulled Muscle), Pumped (Loosened Up, Pumped; Restless for an Endorphin Junkie), Overtrained.

### Nourishment

What kinds of food the last week held (`DanTraits_Nourishment.lua`). Vitality's diet score asks how good each meal was; this asks what the body has had. For every character; sandbox option Nourishment turns it off.

- **Seven kinds:** fruit, vegetables, meat, fish, eggs and dairy, beans and nuts, grains. A food's tooltip says which it is ("Counts as: vegetables, meat"). A dish counts what went into it, shared equally. Sweets, crisps, cake and rotten food count as nothing (jerky is still meat); herbs and seasoning are not counted. Tinned and jarred food counts the same as fresh. Milk or juice drunk from a bottle is not counted.
- **Three scores over a week**, measured in hunger (a food that takes 25 off the hunger bar is 25 points):
  - *Fruit and vegetables:* 15 points a day for a full score.
  - *Protein* (meat, fish, eggs and dairy, beans and nuts): 20 points a day.
  - *Variety:* how many of the seven kinds you ate at all; five is full.
  - One day counts for at most two days' worth, so a feast does not cover a week.
- **A new character** starts as someone who ate normally: neither short nor Well Nourished. With no fruit or vegetables at all it starts to show on day four or five and is at its worst after a week.
- **Short of fruit and vegetables:** illness catches up to 40% easier, deep wounds close up to a quarter slower.
- **Short of protein:** muscles recover up to 30% slower after training, lost blood is rebuilt up to 30% slower, deep wounds close slower.
- **Short of either:** a low mood and tiring sooner. **Little variety:** a smaller low mood.
- **Well Nourished** (all three high): illness catches 15% less, wounds and muscles mend 10% faster.
- **It never harms health directly.**
- **Multivitamins** (new item, 30 tablets; bathroom cabinets, medical shelves, pharmacies): one a day counts as most (0.6) of a day's fruit and vegetables. Not protein. Enough to stop the lack, not enough to be Well Nourished.
- **Moodle:** Poorly Nourished, then Malnourished; Well Nourished on the good side.
- **Health panel** (your own, a Diet section): under First Aid 3 only that you are not eating right; from 3 what you are short of; from 6 the three scores as percentages.

### Cooking

A proper cooked meal does more than fill you (`DanTraits_Cooking.lua`; design and the vanilla facts in [plans/cooking-overhaul.md](plans/cooking-overhaul.md)). Sandbox option Cooking turns it off; the training buffs need [fitness](#fitness) on as well.

- **A proper meal** is 300 calories of one dish (bites within an hour add up). **Home-cooked**: two ingredients or more (a sandwich or salad stops here). **Hearty**: cooked, three ingredients, the cook at Cooking 3. **Chef's**: cooked, four ingredients or three and a spice, Cooking 7. Burnt, rotten or still raw: nothing; stale: a tier down. The cook's level goes on the dish as they add ingredients, so a good cook feeds everyone well. The tooltip shows the tier for you.
- **Good Meal.** Low mood and stress ease for 3, 4 or 5 hours by tier, a base plus a quarter, half or three quarters of what the dish itself lifted (spices and good ingredients count). A quarter more at home, half again for a Homebody; the same dish twice in a day does half. A dish with a texture Sensory Issues can't stand gives none. It counts as comfort food against depression while it glows.
- **Fuelled** for four hours: Fitness and Strength experience +5, 10 or 15%. And one more by what the dish is mostly: **protein**, muscles recover 10 / 20 / 30% faster for six hours; **carbs**, 5 / 10 / 15% of the stamina you spend comes back for three; **fat**, hunger rises 5 / 10 / 15% slower for four. Vanilla already gives +50% Strength experience while your protein is high, so protein here is recovery only.
- **Side stitch**: training or running while Stuffed or Full to Bursting can stiffen your side.
- **Diet goals** in the fitness window: **Bulk**, Strength +10% while you are putting on weight; **Cut**, Fitness +10% while you are losing it, and the weight comes off a quarter faster. Fuelled with a hard day's training in, weight drifts back toward 78 to 82 kg.
- All of fitness's experience boosts together top out at double (before the Training Experience option).
- Moodle: Good Meal (Good Meal, Great Meal; Side Stitch on the bad side).

### The Guide tab and What's New

The character window has a Guide tab for everyone (`DanTraits_Guide.lua`, pages in `DanTraits_GuideData.lua`): fourteen short pages on the systems above and how they fit together, overviews and need-to-know only, each with a picture when `media/ui/Guide/<id>.png` exists, then a page from each companion mod that is loaded (any mod can add one through the `DanTraits_GuideExtra` table, see [API.md](DanTraits/API.md)), and What's New last. The companion-mods page is built when the window opens, so it says which are installed and which are on the Workshop. The first time a game loads after an update, a What's New window shows the headline changes once per install (`~/Zomboid/Lua/DanTraits_whatsnew.txt` remembers the version; a tick box turns it off for good), with a button to the guide.

### Moodles

Every effect that lasts has one. They are drawn by [Moodle Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3396446795), which the mod requires.

- The older systems feed their own: Airway Irritation, Vitality, Slept Badly, Hangover, Migraine, Blood Loss, Infection, Concussion, Blood Sugar.
- The rest are fed from one place (`DanTraits_Moodles.lua`): Chest Pain, Seizure, Tinnitus, Gut Flare, Filthy, Sunburn, Dehydration, Caffeine Withdrawal, Alcohol Withdrawal, Nicotine Craving, Depression, Low Iron, Stiff Joints, MS Heat, MS Flare, Spoons.
- Three have a good side: beta blockers working, anticonvulsants working, and sun block on. The icon going out is the reminder to take the next one.
- Home has both sides: Settling In and At Home while you are there, Missing Home and Homesick while you are not.
- Stale Clothes and Musty Clothes come from [laundry](#laundry), Good Read from [reading](#reading), Sore Muscles, Pumped and Overtrained from [fitness](#fitness), Good Meal from [cooking](#cooking), Back Strain from Bad Back.
- Blood Sugar says the sugar is out of range but not which way; the meter is how you find out. Hallucinations has none; it would give the episodes away.

## Base Unloader

A separate mod in this repo (`BaseUnloader/`, its own Workshop item once uploaded) that puts a loot run away for you. Designed and built 2026-10-16, play-tested since; zones, tags, Off limits and the base inventory came later in October.

- Right-click the car (**Unload trunk to base**), any container, or items in a loot window (**Unload to base**), or your own items (**Put away what I am carrying**). A window opens: left, what is in the source grouped by type with where each type goes; right, every container in the base with its name, kind, room, floor, distance from you and how full it is, zone by zone, with each zone's tagged containers (blue stripe, under "Tagged") apart from the rest (under "Not tagged"). The base is the base zones you draw (**Base zones...** on the world right-click menu, or **Zones** in the window) within Zone Reach (40 tiles) of the source. Drawing uses the game's click-and-drag zone tool, but the zones are Base Unloader's own, never animal zones. Pieces with the same name are one zone, each side up to 60 tiles, and a zone takes in Floors Searched (3) above and below its floor. With no zone drawn nearby, the base is the building you are in or next to plus a margin, together with a circle round the source (sandbox: Building Margin 4, Nearby Radius 12).
- Drag a type onto a container to say that type lives there; the rule is remembered for the save, so the next run needs almost no dragging. Items dragged straight out of the vanilla inventory windows onto a container row do the same. Ctrl while dropping sends just those items, this run only. **Suggest** fills the gaps from what the base already holds (the container with most of that type, then the fridge or freezer for perishables, then the category, then a container of a suitable kind). Right-click a type to unassign it or its whole category; right-click a container to send everything unassigned there or clear its assignments.
- Hover a container row and it lights up in the world. Double-click it (or right-click, in the world too) to rename it; the loot window shows the name as well, since it is the game's own container name with a copy kept in the save.
- **Base inventory...** (world right-click menu) lists everything stored in all your base zones, containers, bags and floor, by type and container: search, sort by any column, hover to light the container up, double-click to walk there. Zones out of range keep their last count, shown grey with its age. Right-click items of one type and their menu says how many are at base ("At base: 12 (House 8, Shed 4)"); click that for the inventory searched for them. Containers named with Smarter Storage show that name. Ideas from Home Inventory Improved.
- **The Armory** (**Armory...** on the world right-click menu) is the same run the other way round: from the base onto you. **Save what I am carrying** writes a loadout from the character as it stands: the clothes in the order worn, what is in each hand, what hangs on which hotbar slot, and what is in the pockets and in each bag (a bag with something in it keeps its own list, so two pouches stay apart). The window lists the loadout by section (Worn, In the hands, On the hotbar, Pockets, then each bag) and says for every line where it stands now: on you, on you but to put right, at base, some short, none at base. **Kit up** then goes: fetch (one container per walk, nearest first, but the container with a bag to wear comes first so what follows can go straight into it; the best-kept of each type, clean clothes before dirty or bloody, a loose item before one out of a stored bag; a stored bag comes with what is in it; clothes go on where they are taken out), dress (the loadout's order), pack (each thing into the bag the loadout names), arm (hotbar, then hands), and, with **Put away what it does not ask for** ticked, stow: everything else on you goes back into the base where a run would put it (never favourites, never a bag still holding something the loadout wants). **Top up** only fills the pockets and the bags you have on; nothing is put on, taken off or put away. Editing: drag items from the game's inventory windows onto a section to add them (what cannot be worn is refused in Worn, what cannot hang in On the hotbar), Ctrl-drop onto a line to add an alternate ("any axe"), right-click a line for One more, One fewer, Set how many, No longer accept, Remove; **Update from me** writes the loadout again from the character. **Kit up** and **Top up** are also submenus on the world menu, one entry per loadout. The run is the Unloader's step machine: every step ends in the marker action and the next is planned from what is actually on the character and in the base, so an interruption pauses (**Resume kitting up**, **Forget the unfinished kit-up**); what a step could not do (no room, no slot, no path) is set aside for the rest of the run and told at the end, with what the base is short of. The game wipes a character's whole action queue when a queued action turns out invalid, so room is counted before each transfer is queued. One run at a time: starting either stops the other. Loadouts are per save (`store.loadouts`), not per character. Not done: loading magazines.
- **Start**: the character walks to the source, loads a trip's worth into worn bags (then hands) within the carry weight, walks round the base nearest-container first putting things down, and goes back for more until the source holds nothing with a home. Favourites and anything worn or held are never touched. A closed trunk lid is opened on the way. Each step is planned from what is actually in the source and the bags, so a zombie, a key press or a reload only pauses it: **Resume unloading** is on every right-click menu while a plan is saved, **Forget the unfinished run** drops it. If two steps in a row move nothing (a container that refuses the item) the run stops rather than loop.
- Files: `shared/BaseUnloader_Armory.lua` (loadouts and `BU.kitPlan`: pure, tested), `client/BaseUnloader_Kit.lua` (reading the character and the base, the kit-up run), `client/BaseUnloader_ArmoryUI.lua` (the Armory window), tested in `tests/test_armory.lua`; `shared/BaseUnloader_Core.lua` (keys, saved data in `ModData.getOrCreate("BaseUnloader")`, rules, grouping, suggestions, trip planning: pure, tested), `client/BaseUnloader_Scan.lua` (zone, container rows, names, places, item records, sources), `client/BaseUnloader_Run.lua` (the step machine over `luautils.walkToContainer` and `ISInventoryTransferAction`, one destination per step because walkToContainer clears the queue, a marker action ending each step), `client/BaseUnloader_UI.lua` (the window), `client/BaseUnloader_Zones.lua` (drawing base zones and the zone window), `client/BaseUnloader_Stock.lua` (the base inventory window), `client/BaseUnloader_Menu.lua` (the menus; the vehicle menu is a wrapped `ISVehicleMenu.FillMenuOutsideVehicle`). Deploy with `python deploy.py --unloader`; test with `python tests/run_tests.py baseunloader`. Singleplayer only for now (the saved data is not transmitted).

## Layout

```
DanTraits/API.md         what other mods may build on (DanTraits_API.lua, the VitalityProject table)
DanTraits/42/            the mod as the game sees it (mod.info, poster.png, media/...)
DanTraits/common/        empty; Build 42 expects it beside 42/
  media/lua/shared/      one file per trait + DanTraits.lua (core helpers, eat/pill hooks)
  media/lua/client/      context menus, moodles, the health panel, the Notes and Guide tabs,
                         What's New, telemetry for the companion app; DanTraits_ClientUtil.lua
                         holds the menu helpers the client files share
  media/scripts/         trait and item definitions
  media/ui/Guide/        the Guide tab's pictures, <page id>.png (optional; see DanTraits_GuideData.lua)
DanTraits/tools/         make_icons.py (draws the moodle, item and age trait icons), make_reading_icon.py
                         (Good Read), gen_reading_data.py (the reading table, from the game jar)
tests/                   offline tests (fengari) and the checks run_tests.py runs first: lint_kahlua.py,
                         check_api.py (Java method names against the jar), check_wraps.py (every wrapped
                         vanilla method exists), check_drivers.py (the clock-order comment in DanTraits.lua
                         matches the registrations), check_machines.py (every declared state machine has
                         its row in docs/state-machines.md); python tests/run_tests.py
docs/                    architecture.md (how the Vitality Project fits together), state-machines.md,
                         age.md, dynamic-traits.md
DansVanillaFixes/        Dan's Vanilla Fixes, a separate mod (python deploy.py --mod DansVanillaFixes)
BaseUnloader/            Base Unloader, a separate mod (python deploy.py --mod BaseUnloader)
MapLegend/               Map Legend, a separate mod (--mod MapLegend); MapLegend/API.md for other mods
VitalityCartridges/      cartridges for the SpiffBoy console mod (--mod VitalityCartridges; Common.lua is
                         what the five games share; tools/ has their SDK tests)
VitalityChallenges/      challenge scenarios (--mod VitalityChallenges; VitalityChallenges_Dev.lua is the
                         play-test scaffolding behind its TEST switch)
VitalityAppliances/      the Slow Cooker and the Brick Smoker (--mod VitalityAppliances; API.md for other mods)
DansClimate/             Dan's Climate Control (--mod DansClimate; java/ is its ZombieBuddy part, built by
                         tools/build.py before a deploy)
DansStorage/             Dan's Storage (--mod DansStorage; tools/build_pack.py packs its tiles)
HistoricalWeather/       Historical Weather (--mod HistoricalWeather; tools/build_data.py rebuilds its record)
DansWeapons/             Dan's Weapons (--mod DansWeapons; models and icons come from art/weapons/install.py)
DansSecurity/            Dan's Security (--mod DansSecurity; tools/build_pack.py packs its tiles)
art/                     the Blender and texture scripts behind the mods' own models and tiles
workshop/                the Steam Workshop page: description.txt (the text), workshop.txt (what the game
                         uploads), preview.png, changelog.txt, the charts; steam_desc.py rebuilds workshop.txt
                         from description.txt and counts it as Steam does; maplegend/ is Map Legend's page
deploy.py                copy a mod to ~/Zomboid/mods (--mod NAME; each mod also has a short flag, --patch,
                         --unloader, --legend, --cartridges, --challenges, --climate, --appliances,
                         --storage, --weather, --weapons, --security; --pull adds and updates only;
                         --workshop builds the upload folder)
```

Mod data is one table per player (`getModData().DanTraits`) with a prefix per system (`alc*`, `nic*`, `inf*`, ...); the companion app's Live tab groups it by that prefix. A renamed key is moved by `DanTraits_MigrateModData` in the core.

## Workflow

1. Edit in this repo.
2. `python tests/run_tests.py`
3. `python deploy.py` then restart the game (traits, items and Lua are read at boot). While the Workshop upload folder (`~/Zomboid/Workshop/DanTraits`) exists the game loads that copy instead of `~/Zomboid/mods/DanTraits`, so the deploy mirrors into both and they never differ.
4. The companion app (the `pz-companion` repo beside this one, `Companion.bat`) for a live readout at http://127.0.0.1:8642 with buttons to trigger any trait's events, the console log, and later Chronicle and music. The game writes the telemetry while the companion is running (it leaves a heartbeat file in `~/Zomboid/Lua`) or in debug mode (`-debug`); the command channel only works in debug mode, and nothing runs in multiplayer. Design: `plans/companion.md`.

To publish: edit `workshop/description.txt`, run `python workshop/steam_desc.py` (it rewrites `workshop.txt` and fails past 8000 characters as Steam counts them, a line break being two), then `python deploy.py --workshop` builds `~/Zomboid/Workshop/DanTraits` (workshop.txt, preview.png and `Contents/mods/DanTraits` without the dev tools), then upload it from the game's main menu, Workshop. After the first upload the game writes the item's `id=` into that workshop.txt; the build keeps it, so later uploads update the same item.

The game's Lua (Kahlua) allows 200 locals and 60 upvalues per function, the file's top level included, so new traits go in their own file (`require "DanTraits"` for the shared helpers). It also lacks `next`, `assert`, `xpcall`, `string.gmatch` and `string.rep`. The offline tests run on standard Lua and would not notice any of that, so `tests/lint_kahlua.py` (run first by `run_tests.py`) checks for it, and checks the translation files too: valid JSON, no duplicate keys, and no bare `%` (the game formats UI strings; write `%%` for a percent sign, `%1` for a placeholder). Calling a Java method an object doesn't have fails quietly inside `pcall` but dumps a stack trace to the log every time, and the tests' stand-ins can't notice, so `tests/check_api.py` (also run by `run_tests.py`) checks the method names called on body parts, body damage, players, stats, weapons, radio channels, vehicles, rooms and map symbols against the installed game's jar. Two more checks run with it: `tests/check_wraps.py` confirms every vanilla method the mods wrap (`DanTraits_Wrap`, `DanTraits_ScaleActionTime`) still exists in the installed game's Lua, which is what catches a game update renaming one; `tests/check_drivers.py` keeps the clock-order comment in `DanTraits.lua` honest against the `DanTraits_Every` registrations. A fifth, `tests/check_machines.py`, fails when a state machine declared with `DanTraits_Machine` has no row in `docs/state-machines.md`, or the page lists one that is gone.

## Status and known issues

Version 1.5.2 (2026-11-07), Build 42, singleplayer only (multiplayer is untested and not supported). What changed in each update is in [CHANGELOG.md](CHANGELOG.md); the Workshop page carries the short version.

- **Split-screen** co-op works: the clocks run for every local player, and since the 2026-10-29 review so do the damage, swing and hit events (bleeding, concussion, fractures, tinnitus, wound strain). The grants at game start (starting kits, the folded-in vanilla traits) still go to player 1 only. Multiplayer over a network is a separate matter (`plans/multiplayer.md`).
- **A Really Bad Day** is not balanced yet. Its glass shard killed even a character with no other traits, so for now the wound is an infected cut and the trait gives 8 points instead of 12, until a proper balance is found.
- **Invisible character** (seen once, in debug mode, after a heart-attack blackout and some console commands): the model vanished, reloading didn't fix it, and restarting the game did. Nothing in the mod touches visibility; the likeliest cause is debug mode's own invisibility toggle. If you see it, before reloading, run `print(getPlayer():isInvisible())` in the debug console and report the result and what you were doing.
- Other health overhauls (anything that replaces bleeding, infection or the health panel) will likely conflict.
- **Take A Bath And Shower** is supported: a bath or shower washes sun block off (`DanTraits_Bathing.lua`), Sensory Issues calms down three times as fast in a bath and twice in a shower (and being wet from it does not count against you), and laundry's hand-wash floors apply to the clothes you bathe in (the same file); both do nothing when it is not loaded. Its gradual body wash is what Germaphobe reads anyway, a wet body cools Multiple Sclerosis as it should, a hot bath warms an MS character (by design on both sides), and its bath salts keep their effects (a calming salt is the game's beta-blocker effect, a happy one its antidepressant effect, which an MDD character's own regimen overrides).
- **Project A-Life** (NPCs on zombie bodies) is supported: its NPCs and its zombie steering leave a Hallucinations phantom alone (`DanTraits_ALife.lua`, which does nothing when A-Life is not loaded). NPC wounds are ordinary wounds, so blood, infection and wound care apply to them, and an NPC's blow, shot or graze counts as a weapon hit for Concussion and Brittle (the game itself does not report those). A house alarm no longer floods the error log through A-Life's NPC hearing (the alarm is not a game object, so it reaches A-Life as a sound with no source).
- **Dynamic Traits and Expanded Moodles** loads alongside, with an adapter (`DanTraits_DTEM.lua`, which does nothing without it): since Age 2.0 this mod redefines no vanilla trait (its re-pricing of Keen Cook, Iron Gut, Resilient, Fear of Blood and Cat's Eyes is a flat delta drawn beside the cost, and Smoker is the mod's own trait), so DTEM may re-price those as it likes and nothing has to be put back; its Alcoholic, Addicted to Caffeine, Asthmatic and Brittle Knees are hidden at creation (this mod's stand in), and a character DTEM makes an alcoholic or caffeine addict in play gets this mod's trait instead; the Resilient it hands out in play brings no Knox roll (the roll belongs to a Resilient chosen at creation). Still a poor fit: both mods have withdrawal, pass-outs and fractures, so pick one for addictions. Details and the in-game checks still owed in [docs/dynamic-traits.md](docs/dynamic-traits.md).
- **Bandits** (and its add-ons) is supported: bandits, hostile or friendly, leave a Hallucinations phantom alone, and a bandit's hit counts as a weapon hit for Concussion (all of its damage on the head for a head hit) and Brittle (`DanTraits_Bandits.lua`, which does nothing when Bandits is not loaded). A bandit's head shot knocks a helmet off before the concussion roll, so the helmet does not help against that one.
- **Wound Expansion** (Kaoeutsu) is supported (`DanTraits_WoundExpansion.lua`, which does nothing without it; sandbox option Wound Expansion Compatibility): where both mods model the same thing this mod's version runs and Wound Expansion's stands down, each only while the system here is on: its concussion, its torn and poorly placed stitches, its septic fever, its necrosis and sickness from an infected wound, and its own infection roll. Its filthy wounds spoil the dressing over them and make infection likelier here, its torn bandages keep their halved life, its iodine counts as a day's cleaning, and its blood bag puts blood volume back. Everything else of its own (abrasions, punctures, avulsions, frostbite, sprains, dislocations, joint and nerve damage, internal bleeding and surgery, the tourniquet, the minigames) is left to it. Not yet play-tested with it loaded.
- **This Is Your Life** (the in-world character creator) is supported: its Personnel Assessment folder offers In Their 30s, shows only the ages until one is picked, hides the traits the chosen age cannot take, writes the age's extra cost under a trait's own, and holds Approve and Continue until an age is chosen, like the vanilla screen (`DanTraits_TIYL.lua`, which does nothing when This Is Your Life is not loaded). Its Quick Start and poster stories skip the trait screen, so those characters get the Default Age sandbox setting. Turning off its "Enable Custom Profession Screens" option brings back the vanilla trait screen, which works as normal.

## Requests

Ideas from the Reddit thread still under review (sumatriptan, personal migraine triggers, the Arthritis weak swing and the stitching roll from the same thread shipped in 1.1.0; the illnesses without a trait shipped in 1.5.2):

- **Fructose Intolerance**: a trait on the Gluten and Lactose pattern for fruit and sugary drinks.
- **A sleep mask**: an item that makes a lit room dark for the sleep system.
- **Evolving Traits World compatibility**: ETW hands out and removes Smoker at runtime; the nicotine meter should follow it.

## Bug reports

Open an issue on GitHub with your mod list, what happened, and `~/Zomboid/console.txt` from the session. Balance feedback is just as welcome.

## License

MIT, see [LICENSE](LICENSE).
