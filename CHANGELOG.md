# Changelog

All notable changes to the Vitality Project. The Workshop page carries a shorter
version of each entry (`workshop/changelog.txt`); this file has the detail.

## Unreleased

### Changed

- **Tooltip lines are worked out four times a second, not every frame** (review 2026-11-19;
  `DanShared_Tooltip.lua`, both copies; open since the 2026-11-11 review). The strip under an
  item's tooltip asked every source on every frame the tooltip was up: reading, sensory,
  laundry, cooking, the new medicine notes (a dozen translated lines and two passes over
  everything in the body for "would this clash"), item info, the new "Counts as" line (the
  food classifier, ingredients and all), collection, rarity, placed. The lines and the
  strip's width are now kept on the tooltip for 250 ms (`DanShared_Tooltip.stripFor`); another
  item or another player's tooltip asks at once, and each tooltip keeps its own (split
  screen). `DanShared_Tooltip.lines` is unchanged for callers. test_iteminfo counts the asks.
  Not measured in game.
- **The Armory window words its lines once** (`BaseUnloader_ArmoryUI.lua`): each row's state
  text, its width and the cut label were worked out per row per frame (the cut is a loop of
  text measurements for a long name), and the status line was built and cut every frame. They
  are kept on the row and the window and redone when the list is refilled or the window's
  width changes. The same fix the Unloader's own window had on 2026-11-11.
- **The Armory window says what the base is short of first** (`BaseUnloader_ArmoryUI.lua`,
  `statusText`): the list came after the counts and the drag hint, which together are wider
  than the window opens, so it was cut off the end of the line. Found writing the guide.
- **Medicines that clash: no empty table a minute** (`DanTraits_MedMix.lua`, `step`): a
  character with nothing clashing had `d.medMix` made and thrown away every minute.

- **Burnout retuned so it builds (2026-11-16).** A live character's tally showed why it never
  left At Ease: 71 kills on day two added 4.7, panic 0.6, and a shower and fresh clothes took
  it back to 0; the simulator's standard days had assumed half an hour of panic and three
  wounds on a busy day, and play had 12 to 70 counted minutes and none. `ST.KILL` 0.1 -> 0.2,
  `ST.KILL_RAMP` 100 -> 150 (a 150-kill day is +45 from kills, not +53), `ST.CALM` 0.375 ->
  0.25 an hour, sandbox `StrainEarlyRate` default 50 -> 75. Sleep, comforts, tiers and the
  experience curve are unchanged. As played (70 kills, 40 minutes of panic, then a shower,
  fresh clothes and a read at home): +21.3 and -14.5, net +6.8 (a Homebody +3.8); every day
  that is Frayed on day 2 and Worn Down on day 7; five days on and two off peaks at 43 and
  clears. A horde day (150 kills) is +55 to +60, Worn Down by itself. A save keeps the
  `StrainEarlyRate` it was made with. `plans/strain_sim.py` has the numbers and new
  as-played days; `plans/strain.md` the write-up. Not yet run in game.
- **Being drunk lasts longer.** The game takes a flat 0.0042 off intoxication each tick of real
  time (`BodyDamage.drunkReductionValue` x `GameTime.getMultiplier`), so a full Drunk meter was
  gone in about eight real minutes: 3.3 game hours on a one-hour day, half that on a two-hour
  one. `DanTraits_Alcohol.lua` now sets that value every minute so a full meter takes eight game
  hours on any day length (new sandbox option **Sobering Up (hours)**, `SoberHours`, 0 to 24,
  default 8; 0 is the game's own speed; it is not tied to Drink Relief). Relief and the mood
  lift are unchanged by the minute, so a drink gives more of both. What a drink costs by the
  minute is multiplied by the new `DanTraits_SoberPace()` (the game's 3.3 hours over ours, 0.41
  at the default) so it stays what it was per drink: hangover load, an Alcoholic's habit gain,
  gout's meter, a diabetic's sugar drop while drunk, a depressive episode's severity from
  drinking. A Really Bad Day's starting drunk lasts longer with it. Numbers in
  `DanTraits_SOBER` (`DanTraits_Util.lua`). Not yet run in game.
- **Moodle Framework is now required.** `mod.info` carries `require=\MoodleFramework`, so the
  game will not enable the Vitality Project without it. Before, the mod loaded without it and
  all 48 moodles were skipped without a word, which left most conditions with nothing on
  screen. A save made without Moodle Framework needs it subscribed and enabled before it is
  loaded again. The Lua still checks for `MF` before each call (a server has none).
- **The Guide's companion mods page lists Vitality Appliances** in place of the Slow Cooker
  (`DanTraits_GuideData.companions`: id `VitalityAppliances`, the blurb covers the cooker and
  the Brick Smoker). A companion with more than one page of its own (it has two) reads
  "its own pages are further down" (`pagesOfMod` counts them). The home-cooking marks
  (`slowCookerHome`, `slowCookerDish`) are unchanged.

- **A new hook for other mods, `homeGood`:** x1 on how much good being at home does each
  minute (the boredom, unhappiness and stress it eases), with the player and their data
  (`DanTraits_Home.lua`, `VitalityProject.HOOKS`, `API.md`). Nothing in Vitality uses it.
  Dan's Climate Control does: home does a quarter more while the place is cosy and half
  in a full chill or stifling heat.

- **Home can be read by other mods** (`DanTraits_API.lua`, `API.md`). `VitalityProject.home(player)`
  gives where the character lives as the Home system sees it: `{ x, y, z, building, nights,
  strength, atHome, awayHours, homesick }`, or nil with Home off, for a Nomad, and until some
  place has become home. `VitalityProject.isHome(player, x, y)` says whether a spot is at
  that home. The `nightScored` hook (player, d, quality, hoursSlept, wakes, isNap), which the
  Home system already used, is now one of the promised names in `VitalityProject.HOOKS`.
  Nothing in Vitality behaves differently. PZ Chronicle uses all three so a diary can say a
  place has started to feel like home, whether tonight's bed is the one at home, and how
  last night went. Tested in `tests/test_home.lua` (section 13) and `tests/test_api.lua`.

### Fixed

- **Game 42.23.0 (pre-release, 2026-11-30): checked against the new build.** What was read: the
  blog post, the full patch notes, the changed game Lua (86 files by date) and the jar.
  `check_api.py` and `check_wraps.py` pass against it (every Java method the mods call, every
  vanilla function they wrap); every loot list, script callback and item the mods name is still
  there; none of the 137 boxed items gained a vanilla box; Dan's Climate's Java compiles against
  the new jar and the three methods it patches kept their signatures. The new unplug option is
  fridges and freezers only (`IsoObject.canUnplug`), so the slow cooker's generator correction
  and Climate's draw patch are untouched; a stove still costs 0.09 L/h. The new chamber-a-round
  action takes its time from `ISReloadWeaponAction.setReloadSpeed`, so Tremor, Steady Hands, the
  medicine penalties and the strap guard reach it with no change. The Collection picks up the
  new Eating Well magazine by itself. Not run in game on 42.23 yet.
  - **Mod storage.** 42.23 gives each mod a folder, `Zomboid/mod_storage/<mod id, lower case>`,
    and sends `getFileWriter` / `getFileReader` there when a mod calls them (reads fall back to
    `Zomboid/Lua`). All twelve mod ids pass the new naming rule. What's New, Map Legend's saved
    legend and the challenge record carry on unchanged: the old file is read until the first
    save, which lands in the new folder. The calls are left as they are (they work on 42.22 and
    42.23; the game logs one "use getModStorage()" notice per call site in debug).
  - **The companion bridge** was the one break: telemetry went to `mod_storage/dantraits` where
    the companion did not look, and the commands file, once the game had emptied its own copy,
    hid the one the companion kept appending to. Fixed in the companion (`../pz-companion`,
    new `exchange.py`): files a mod writes are read from whichever copy is newer, files a mod
    only reads are written to both places, and commands go to the folder the running game reads.
    Chronicle's export and the music mod's state file are found the same way.
- **Sensitive Skin: the itch waits out a panic** (`DanTraits_LaundryTraits.lua`,
  `updateSkinMinute`; `SKIN_PANIC_OFF = 2`). 42.23 caps discomfort while Panic is at its second
  moodle level or above and drains what is there (`BodyDamage.UpdateDiscomfort`). The itch
  raised discomfort to its floor every minute, which would have fought that through every
  fight. Now it does nothing at that Panic level and resumes after. On 42.22 the same rule
  applies (the game does not drain there, so what had built stays). test_laundrytraits.
- **Review 2026-11-19: the work since the last review, read through** (medication for everyone,
  the combinations, First Aid training, Nourishment, the boxes, the Armory, Dan's Security,
  Dan's Storage, Dan's Weapons, the forecast tab). Findings and what is left in
  `plans/review-2026-11-19.md`. Fixed, each with a test:
  - **The insulin lines painted over the other tooltip lines.** `DanTraits_InsulinInfo.lua`
    drew a strip of its own under the tooltip, in the same place as the shared one, so a Type 1
    character who knows their doses saw the dose lines on top of a food's cooking and (new)
    "Counts as" lines, and a meter's reading on top of its battery line. They are a source of
    the shared strip now (`DanShared_Tooltip.add("insulin", 26, ...)`, still in the meter blue);
    the file's own wrap of `ISToolTipInv.render` is gone. Laundry's lines had the same fix on
    2026-10-16. test_diabetes.
  - **Very drunk counted as a clash of medicines, for some characters.** At the top of the
    Drunk moodle drink weighs 2 as a sedative, which is the first step of the sedation rule on
    its own: Something Is Off, heavy limbs and hard to wake with no medicine taken. It only
    happened to a character who had ever swallowed a pill (the minute returned early without
    `d.meds`). A stack now holds only with a medicine among what adds up
    (`DanTraits_MedMix.lua`, `stagesOf`). Drunk and a sedative is the first stage as before,
    very drunk and one the second. test_medmix.
  - **One antidepressant was "in your body" for most of a week** in the Medication window for
    a character without Depression: `DanTraits_MedInSystem` counted any trace of the raw level,
    while everything the pill does stops when the level falls under a half (a day). It asks
    `DanTraits_MedInBody` for a regimen that is not the character's. test_medsoff.
  - **Nourishment switched off and on again** started from weeks of "nothing eaten": the days
    it was off had no record and counted as empty. The switch now drops the record
    (`nuStart`, `nuDays`), so it starts again from the baseline. test_nourishment.
  - **Dan's Security: a siren that could ring for ever.** The stop was sent to wherever the
    station's square said it was at that moment; a station whose chunk had unloaded while it
    rang has no square (or a recycled one), so the stop went nowhere and the client's siren
    kept playing. The place is kept when the alarm starts (`Server.ringAt`) and the stop goes
    there. Also: cameras that have unloaded are dropped from the list while no station is
    armed (they were kept until one was), and asking a computer whether it is armed no longer
    gives every loaded Desktop Computer an empty mod data table (`hasModData` first).
    test_security.
  - **Base Unloader, the Armory: two things for one place traded places until the step
    limit.** A loadout edited to hold two hats (or two things for one hotbar slot): the one
    fetched goes on, knocks the other off, the next step puts that one back, and so on for 400
    steps. An entry that was put right once in a run and is out of place again is set aside and
    told at the end (`again()` in `BaseUnloader_Kit.lua`). test_armory, which trades hats to
    its cap without the fix.
  - **The Armory window kept the character it was first opened for** after a death and a new
    character in the same session, and planned against the dead one. Opening it, and a run's
    change, now give it the player as they are. Not covered by a test (the window is not
    loaded offline beyond its file).

- **Item tooltips logged errors for things that are not items** (`DanShared_Tooltip.lua`, both
  copies; `DanTraits_InsulinInfo.lua`; 2026-11-16). Another mod can show the item tooltip for
  something that is not an inventory item. Every source then called an item method on it
  (`getFullType`, `getWorldItem`, `getID`), and although each call sat inside a `pcall`, Kahlua
  still writes a stack trace for a caught error: six a frame, 110 in 18 frames in one session's
  console log, with a hitch while the tooltip was up. `DanShared_Tooltip.lines` and the insulin
  tooltip now return early unless the item is an `InventoryItem`. Test in test_iteminfo; the
  harness's `instanceof` knows stand-in items.

- **Passing out locked the time controls** (`DanTraits_Faint.lua`). Time was meant to run fast
  once the eight real seconds had passed, but the mod called `setGameSpeed(3)` alone, and the
  game's `SpeedControls.SetCurrentGameSpeed` only records which button is lit and puts the real
  multiplier (`GameTime.multiplier`) back to 1; the buttons and keys set the multiplier
  themselves afterwards (5, 20, 40, as in `SpeedControlsHandler.lua`). So time never ran fast,
  no button was lit, and because the call was repeated on every frame the speed was under 3, a
  click on the first fast-forward was undone a frame later. Now the step and its multiplier
  are set together (3 and 20), once, when the floor passes and only if the game is at normal
  speed (a paused game gets it when it runs again; a speed already picked is kept). After that
  the speed is the player's: play, either fast-forward, the fastest and pause all stick, and
  the game's own drop to normal speed when a zombie is close is no longer fought. Coming round
  puts any fast speed back to normal, whoever set it. Single player only, as before.
- **Loot that depends on a sandbox option follows a continued save's own settings.** The game
  merges the loot lists before it reads a continued save's sandbox options (`IsoWorld.init`: the
  merge events, `SandboxOptions.load`, then `ItemPickerJava.Parse`), so
  `DanTraits_Distributions.lua` and `DansClimate_Distributions.lua` saw the defaults from a
  save's second session on: Catchable Illness (default off) dropped its six medicines, and
  Inhaler Loot, Insulin Loot and Climate Control's four percents read 100. Both files now look
  again at `OnInitGlobalModData`, put the weights right by name (added, changed or taken out)
  and call `ItemPickerJava.Parse()` once, only when something differs.
- **Vitality Appliances: the held age.** Food age is lazy in singleplayer, so keep-warm and
  keep-fresh call `updateAge()` before they read it; the mark is stamped with the appliance's
  run (`slowCookerAt`, `smokerAt`), so food taken out and put back later is re-marked, not
  rolled back; a smoker whose fuel ran out mid catch-up holds for the share it burned.
- **Arthritis:** the combat-speed slow compared a Lua double with the Java float the game hands
  back and never matched, so it was applied every frame; what the game holds is remembered.
  Morning stiffness starts in the minute pass at the wake itself (`artSleepMin`), not at
  `nightScored`.
- **Hemophilia:** `wounded` is read from the wound clocks as well as the flags (a bandage
  clears the flags), so a clock a bandage ran to nothing is kept and a change of dressing does
  not reopen it. Registered with the trait and a clear.
- **Hunted:** dawn packs are counted from the world night the horde was loosed (`htNight0`); a
  `htDone` latch ends the minute pass; machine `hunted` declared.
- **Robbed:** the house step runs from the ready step for any local player, so a respawn gets it.
- **MDD:** the at-home relief reads Home's own flag (`hmAtHome`); the place test was called with
  the wrong arguments and was always true. Registered with the trait and a clear.
- **A new hook, `nightDropped`:** Vitality runs it each awake minute while it is switched off;
  Home and Sleep drop the night keys only a scored night used to clear. Sleep no longer zeroes
  its tally before Spoons reads it on the wake minute. The Slept Badly notice is picked after
  `nightScored`, so it names the tier the moodle shows.
- **Reading:** `R.info` carries `id` (the title with its issue numbers) beside `key` (the table
  row); `read`, `marks` and the sitting go by `id`. Old records of magazines and comics, kept
  under the series key, are simply not matched again. The read plan is re-anchored to the
  bookmark when the action starts.
- **Laundry:** an empty line has no clock (`dtlLast` cleared), and only posts with a load go on
  the watch list; the poncho's per-part baseline is dropped while uncovered; the clothesline
  action picks its materials once.
- **Spiffo Pup:** the first minute of a power-on is not read (the game still shows the saved pup).
- **Climate Control:** the three build entities name `OnCreate = DansClimate.Central.onBuilt`
  (a built entity fires no `OnObjectAdded`); `Api.reset()` clears Java's statics as a save
  loads; a zone's area is re-read at each refresh; a unit whose square has no chunk is dropped
  from the lists untouched; a window unit with no window is switched off; the furnace's working
  tile is looked at each minute; `Units.tile` parses without a substring.
- **Base Unloader:** the item list draws a destination worked out in `fill()`, not by running
  the resolver per row per frame; container kind and room fit are memoised; `R.stop` clears the
  queue; a walk whose path failed gives up that stop.
- **Moodles:** `DanTraits_LevelMoodle` and `DanTraits_BadMoodle` return early when the moodle
  already shows that level.
- **Dan's Vanilla Fixes: a collected tape or CD is set Unwanted.** The checklist left tapes
  alone on the belief that Unwanted goes by item type and would grey every tape. It does
  not: `InventoryItem.isUnwanted(player)` asks the player about the media id for recorded
  media (then `literatureTitle`, then `collectibleKey`, and only then the item type). So
  ticking a title now calls `player:setUnwanted(mediaId, true)`, with the same rule as item
  types: unticking clears it only if the tick set it (`media[id]` is `WE_SET` or `WAS_SET`,
  was `true`). The character's data goes to `v = 2`; on the first read of a `v = 1` one,
  every tape already ticked is set Unwanted.
- **A cigarette lit off a stove, fire or car lighter clears the Smoker's craving.** I Don't
  Need A Lighter smokes those through its own actions (`IsStoveSmoking`, `IsCarSmoking`), whose
  `complete()` calls `Eat(item, 1)` without the eat action, so nothing of ours saw the
  cigarette: the game used it up and the craving, the quitting clock, the lungs and the
  habit stood still. Core now wraps those two `complete()`s into `DanTraits_OnEat` (the
  whole cigarette), with the same refusal check as the eat action, at load and again at game
  start. Its lighter path already went through the eat action.
- **Breaking Point no longer sticks after a save.** A save made while the character sat
  through a breakdown loaded with `stBreak = "active"` and no action to end it: strain never
  eased again, held at 100, Breaking Point moodle on for good. On load it is pending again,
  and once a minute an "active" with no breakdown action running goes back to pending.
- **Asthma eases through a fever.** Any fever counted as a trigger and stopped the easing
  outright; most illnesses carry one for their whole course, so an attack could not end
  without the inhaler. A fever now eats into the easing and only builds past it.
- **A wound that closes while an infection is incubating is clean.** It used to flash
  "infected", with its notice, for one minute.
- **Alcoholic taken off by the console or another mod takes its withdrawal with it** (the
  Steady cartridge kept shaking); **a full caffeine dose clears the withdrawal at once**, not
  a minute later.
- **Vitality switched off asleep, before any night was scored,** no longer turns the hours
  until it is switched back on into one long night.
- **Reading switched off with a genre buff running** takes the XP multiplier off at once.
- **The 50s' same-bed sliver** is paid once a day, as the meal and drink ones are, not once
  a save.
- **Base Unloader:** a step that fails pauses the run (plan kept, Resume offered) instead of
  leaving it "running" with nothing to move it on.

### Added

- **A box for everything you stockpile (2026-11-19).** The game boxes bandages, antibiotics,
  batteries and nails, and not pill bottles, soap, lighters, thread or most food. 137 vanilla
  items get a box in Dan's Vanilla Fixes and all 30 of Vitality's medicines get one in
  Vitality, the game's own way: a box is a plain item, a `craftRecipe` packs N of one item
  into it (Crafting, Packing; or right-click the stack) and another unpacks it (double-click
  the box). Vanilla, in six pack recipes: medicine (painkillers, antidepressants, beta
  blockers, sleeping pills, caffeine pills), medical supplies (alcohol wipes, sterilized
  bandages, splints, water purification tablets), household (soap, toothpaste, toothbrushes,
  toilet paper, sponges, towels, razors, matches, lighters, lighter fluid, garbage bags,
  pens, pencils, cigars, tobacco, rolling papers), supplies (glues, twine, thread, yarn,
  needles, fishing line and lures, nuts and bolts, hinges, doorknobs, buttons, electrical
  wire, welding rods, whetstones, coloured light bulbs), dry food (chips, chocolate, jerky,
  granola bars, tea, coffee, pasta, rice, dried beans, flour, sugar, salt, sauces, oils) and
  bottles (disinfectant, bleach, cleaning liquid, soda, spirits). Twelve to a box for most,
  six for the heavy, 20 or 24 for the tiny; a box weighs 85% of what is in it, as the
  game's do (12 bandages at 1.2 in a 1.0 box). Vitality: twelve of any one medicine
  (`DanTraitsPackMedBox`), insulin pens, vials and syringes, test strips, inhalers and the
  auto-injector included.
  - *Full ones only.* The game's `RecipeCodeOnTest.genericPacking` refuses what is worn,
    bloody, part eaten or not empty, and every pack recipe carries the game's `IsFull` input
    flag (as its cigarette carton does), which refuses a drainable that is not at full uses:
    a part-used bottle of pills or bar of soap does not go in. Two part bottles merge with
    the game's own Merge option, and a merged full one packs. Perishable food is not on the
    list (the tool refuses it: a box would make it fresh). A bottle of liquid has its own
    test, `DanBoxes.testBottle` (`shared/DansVanillaFixes_Boxes.lua`): as much in it as a new
    one, and nothing but what it is sold with.
  - *Vitality.* `DanTraits_UnpackMedBox` (`DanTraits_Meds.lua`) runs the game's unpack and
    marks each bottle `DanTraitsFilled`, so a loot respawn in the cupboard it is put away in
    does not take it for a fresh spawn and part empty it.
  - *Tooltip.* A box says what it holds ("Holds: 12 x Painkillers"; `DVF_ItemInfo.boxLines`;
    needs Dan's Vanilla Fixes, and reads Vitality's boxes through `DanTraits_BoxData`).
  - *One list.* `DansVanillaFixes/tools/gen_boxes.py` writes both mods' scripts
    (`DansVanillaFixes_boxes.txt`, `DanTraits_boxes.txt`), names and Lua tables from one
    table of rows; Vitality's medicines are found by rule (every First Aid drainable in
    `DanTraits.txt`), so a new medicine gets a box when the tool is run again, and
    `tests/test_boxes.lua` fails until it is. Each mod works without the other. The boxes
    are not in the loot tables: they are made, not found. Not yet run in the game; the
    bottles recipe is the one to try first (the game packs only beer and wine itself).

- **Nourishment (2026-11-19).** Vitality's diet score asks how good each meal was over two or
  three days (fresh beats tinned beats junk). Nothing asked what KINDS of food the body had
  had: a character on fresh venison alone scored a perfect diet. The new
  `DanTraits_Nourishment.lua` (minute order 46; for every character, sandbox **Nourishment**,
  on) counts a week by kind.
  - **Kinds.** `DanTraits_FoodKinds(item)` in `DanTraits_Food.lua` says which of seven kinds a
    food is (fruit, vegetables, meat, fish, eggs and dairy, beans and nuts, grains), by name
    and by the game's food type, checked against all 722 of the game's foods
    (`tests/test_food.lua` section 8). An evolved dish counts what it is made on and each
    ingredient, sharing itself among them. Junk and rotten food count as nothing (jerky is
    still meat); herbs and seasonings are not counted. Tinned and jarred count as fresh does.
  - **Three scores over a week**, in hunger points (a food that takes 25 off the hunger bar is
    25 points): **produce** against 15 points of fruit and vegetables a day, **protein**
    against 20 points a day, **variety** as how many of the seven kinds were eaten at all (five
    is full). One day counts for at most two days' worth. Each score is the better of the
    seven finished days and the week ending today, so steady eating reads steady.
  - **A new character** counts as having eaten an ordinary diet before (0.75 on each): nobody
    starts short or Well Nourished. On no fruit or vegetables at all it starts to show on day
    four or five and is at its worst after a week.
  - **Short of produce:** illness catches up to 40% easier (`illnessCatch`), deep wounds close
    up to 25% slower (`woundHeal`). **Short of protein:** muscles recover up to 30% slower
    after training (`fitnessRecovery`), red cells rebuild up to 30% slower
    (`bloodCellRebuild`), deep wounds slower too. **Either:** an unhappiness floor (20 at
    worst) and tiring sooner. **Little variety:** a smaller floor (10). **Well Nourished**
    (all three at 0.8 or more): illness x0.85, wounds and muscles x1.1. Health is never
    touched.
  - **Multivitamins** (new item, 30 tablets; the game's own vitamin bottle is caffeine pills
    now): one in the day makes that day's produce count as at least 0.6 of a day. On the
    medication list as a supplement; it is not part of the pill load. Bathroom cabinets,
    medical shelves, pharmacies, pill caddies.
  - **Shown:** a Nourishment moodle (Poorly Nourished, Malnourished; Well Nourished on the
    good side); a Diet section on your own health panel (under First Aid 3 only that you are
    not eating right, from 3 what is short, from 6 the three scores as percentages); and a
    line on every food's tooltip, "Counts as: vegetables, meat"
    (`client/DanTraits_NourishInfo.lua`).
  - Fluids are not counted (milk or juice from a bottle is not a food item).
  - Console: `nourish`, `nourish set <produce> <protein> <variety>`, `nourish reset`.
    `tests/test_nourishment.lua`.
- **Medicines that do not mix (2026-11-19).** With every medicine doing something for anyone,
  nothing stopped a character from taking all the useful ones every day. Now some clash. Each
  drug on the shared list carries the families it belongs to (`class`); the rules, in the new
  `DanTraits_MedMix.lua` (minute order 32), are over families, so a new drug joins them by its
  tag. Alcohol (from the Drunk moodle's second level), an adrenaline rush and insulin on board
  count too.
  - **Sedatives add up** (diazepam, sleeping tablets, promethazine, antihistamines, motion
    sickness tablets, night-time cold liquid, baclofen, anticonvulsants, alcohol; very drunk
    counts twice). Two: heavy, clumsy, light wakes you half as often. Three: blackouts and
    health slowly falls. Four: health falls at 9 an hour and nothing wakes you. It can kill.
  - **Stimulants add up** (daytime cold capsules, caffeine pills, an inhaler, an adrenaline
    rush, levothyroxine in a body that did not need it). Two: stress, panic builds x1.3, shaky,
    sleepless, the heart strained as an overdose strains it. Three: a chance a minute of a
    heart attack, for anyone, at most one a day.
  - **Blood pressure** (beta blockers, nitroglycerin, alcohol). Two: fainting. Three: worse.
  - **An antidepressant with a triptan or dextromethorphan** (sumatriptan, cough syrup, either
    cold medicine): a fever (a new source for `DanTraits_Fever.lua`), stress, shaky hands.
  - **A steroid with a painkiller, bismuth or alcohol:** a sick stomach that bleeds, through a
    new `bloodInternal` hook in `DanTraits_Blood.lua` (3% of the blood volume an hour at full).
  - **Metformin with alcohol:** sick and exhausted.
  - **A beta blocker halves what an inhaler does** (new `inhalerRelief` hook in Asthma) **and
    hides the first tier of a low blood sugar** (new `diaLowFelt` hook in Diabetes: no moodle
    and no notices until the second tier; the meter still reads true).
  - **Iron within four hours of levothyroxine**, either way round: a quarter of the
    levothyroxine dose gets in (new `medDose` hook in `DanTraits_MedTake`).
  - **The pill load:** more than three medicines in the body at once that are not the
    character's own prescriptions. One over for two days reaches full: a sick stomach, tired,
    stamina x0.8. It fades over two days.
  - **Prescriptions are respected.** In a stack a drug the character needs counts half, and
    levothyroxine counts nothing for a thyroid that needs it. The pairs marked `ownExempt`
    (serotonin, the inhaler, the low blood sugar) do not run for a character who needs both
    drugs. Heart Condition's beta blocker and nitroglycerin are safe together, but not with a
    drink on top. `needs` was added to beta blockers, baclofen, allopurinol and antihistamines
    for this.
  - **Strength.** A rule that holds climbs to full over its `rampH` (15 minutes to 2 hours)
    and falls as slowly, and scales everything it does, so a brief overlap costs little.
  - **Hidden until known** (`DanTraits_MedMixKnows`). The new **MedClash** moodle says only
    Something Is Off, Something Is Wrong or Something Is Very Wrong. First Aid 3 names a
    combination once it is running; First Aid 6 puts "should not be mixed" on a medicine's
    tooltip; First Aid 8 says with what. A combination a character has been through (half
    strength or more, then cleared) is known for good, with 15 First Aid experience the first
    time. A character with both conditions knows about the iron from the start.
  - Sandbox **Medicines Clash** (`MedMix`, on). Console: `medmix`, `medmix learn <rule>`,
    `medmix forget`. `tests/test_medmix.lua`.
- **Medicine tooltips cut down (2026-11-19).** Every medicine's tooltip was a block of eight
  or more lines. The bottle now carries the label and nothing else: what it is, what it
  treats, the dose, how many. The rest is knowledge, a short line each under the tooltip
  (`client/DanTraits_MedInfo.lua`, rewritten):
  - always: how it works, for a character who has the condition (their own prescription) and
    for the medicines anyone uses (painkillers, sleeping tablets, the cold and stomach
    remedies, diazepam, caffeine pills);
  - First Aid 2: how it works for everyone else, side effects and what too many does;
  - First Aid 4: what it does to anyone who takes it;
  - First Aid 6: what it does without the condition, the diazepam habit, and that it should
    not be mixed with some other medicines;
  - First Aid 8: what it must not be mixed with, a line a rule.
  - A rule known another way shows whatever the First Aid, and when taking the medicine now
    would set off a rule the character knows there is a red line: "Clashes with something
    already in you."
  - The **Medication window** (the pill bottle button on the health panel; its title is now
    Medication) gained three sections under the schedule: what is in your body and whether it
    is clashing, the notes on every medicine you carry (the tooltip's lines in one place), and
    the combinations you know in full.
  - The old hint lines (`MedHintAny`, `MedHintOff_*`) are gone. `tests/test_medinfo.lua`
    checks the tiers, every text key, and that no tooltip line is over 100 characters.
- **The Pharmacist's Handbook is a reference (2026-11-19).** The kind of tome a pharmacist
  keeps behind the counter: nobody reads it through, they look a medicine up. First Aid is
  now what a character remembers about medicine, and the handbook is looking it up.
  - **At hand** (`DanTraits_HandbookAtHand` in `DanTraits_FirstAid.lua`), a character who can
    read sees every line under a medicine's tooltip and every combination it must not be
    mixed with, whatever their First Aid (`DanTraits_MedInfo.lua` reads it as First Aid 10;
    `DanTraits_MedMixKnows` answers 2 for every rule), the Medication window lists every
    combination, and a combination that is running is named.
  - **At hand means** in the main inventory, not in a bag, or within one square of the
    character: on the floor or in a container there (a shelf, a desk, a bag put down). The
    search is kept for half a second.
  - **It weighs 5** (was 0.8). A bag would take most of that off, which is why a handbook in
    a bag you are wearing does not count: carry it in your arms or leave it at home.
  - **Looking it up teaches nothing.** `DanTraits_MedMixRemembers` is what is in the
    character's head; a sitting of study still moves one combination there for good, and a
    combination lived through is still news (and experience) with the handbook beside you.
  - **Rare, not common:** 0.5 on a doctor's desk, 0.25 on a medical office counter, 0.2 on
    the medical shelves of bookshops and libraries, 0.1 in clinic and medical storage drug
    cabinets, 0.02 on a pharmacy's medical shelves (there are dozens of those). It was 1 to 2
    as a study book. First Aid is the ordinary way to know medicine; the handbook is a find.
  - An Illiterate character gets nothing from it. Cases in `tests/test_firstaid.lua` and
    `tests/test_medinfo.lua`.
- **Training First Aid (2026-11-19).** What a character knows about medicine goes by First
  Aid, and the game gives few ways to raise it short of being hurt. Two more, each at a cost
  (`DanTraits_FirstAid.lua`, `ISVitalityPracticeAction`, `ISVitalityStudyAction`,
  `client/DanTraits_FirstAidMenu.lua`):
  - **Practice on a corpse** (right-click one: First Aid Practice). A human or zombie body,
    not a skeleton or an animal, each practice once per body. **Practise Stitching** needs a
    needle and thread (a length of thread is used) or a suture needle (used up): 12
    experience. **Dissect** needs a scalpel or a sharp knife (one time in three it loses a
    point of condition): 30 experience. A body over a day old gives half and turns the
    stomach, one over three days a quarter and worse. The cost is mood: unhappiness and
    stress, half as much again for every practice already done that day; blood on the hands
    and arms; and with Fear of Blood, panic and a chance of fainting over the body.
  - **The Pharmacist's Handbook** (new item: pharmacies' medical shelves, medical offices,
    the medical shelves of bookshops and libraries). Study (First Aid) is a sitting: 20
    experience and the next combination of medicines that must not be mixed, at the cost of
    boredom, a little mood and tiredness, three sittings a day. Ten sittings teach every
    combination. Not for an Illiterate character.
  - Sandbox **First Aid Practice** (`FirstAidPractice`, on). `tests/test_firstaid.lua`.
- **Medication affects everyone (2026-11-19).** A medicine used to do what it is for and, in
  anyone else, nothing but its side effect roll. Now each does what the drug really does to
  whoever takes it. The shared list (`DanTraits_Meds.lua`) has two places for it: `taking`
  (anyone the drug is in, as before, now with more words) and a new `off` block that runs only
  for a character without the condition (none of the traits in the drug's `needs`), at once or
  creeping in over `off.days` of cover and fading as slowly. The list answers
  `DanTraits_MedFactor(player, word)` and `DanTraits_MedSum(player, word)`; the new
  `DanTraits_MedsOff.lua` lands them in the systems that own each thing (the panic, tiredness
  and hunger pipelines, Sleep's wake chance, Age's stiffness clock, Wound Care, Infection,
  Blood, Anger, the reload speed, weight) and Illness gained two hooks for it, `illnessCatch`
  (every chance to catch one and its peak, with the illness id) and `illnessPace`.
  - For anyone: **beta blockers** panic builds x0.75 and the hands are steadier (a rough stitch
    or bad splint x0.5, reload x1.25); **diazepam** light wakes you x0.6 and stiffness fades
    x1.5; **prednisone** stiffness fades x1.5 and tiredness builds x0.9; **amantadine** the flu
    is caught x0.3 and runs x1.5; **antihistamines, motion sickness tablets, promethazine,
    night-time cold liquid** are harder to wake from (x0.7, x0.7, x0.5, x0.6); **daytime cold
    capsules** tiredness and hunger build x0.9, lighter sleep x1.3.
  - Without the condition: **prednisone** over three days, illness catches x1.4, deep wounds
    close x0.8, infection grows x1.25, lighter sleep; **levothyroxine** over five days,
    tiredness x0.85 and body weight falls 0.1 kg a day (to 65 kg), but hunger x1.25, stress, shaky hands,
    sleep x1.4 lighter and the heart strained (as an overdose strains it); **metformin** hunger
    x0.92 and body weight falls 0.03 kg a day (about 1 kg a month); **anticonvulsants** stress eases and anger cools x1.3, drowsy and
    clumsy; **amantadine** tiredness x0.92, lighter sleep; **iron** red cells rebuild x1.5;
    **antidepressants** no lift in mood any more (the game's own effect is put back the way
    it was after the pill, as the beta blocker's is), lighter sleep and less appetite;
    **sumatriptan** tired, stamina x0.9; **nitroglycerin** a faint chance and tiredness (the
    headache was already anyone's); **colchicine** nausea and thirst; **an inhaler** shaky and
    jittery. Allopurinol and cough syrup add nothing.
  - **A diazepam habit:** five days in a row, then 36 hours without, starts three days of
    withdrawal (stress, light wakes you x1.5, panic builds x1.3). A dose ends it and keeps the
    habit.
  - **Insulin for a non-diabetic:** no longer greyed out (each dose option carries a warning).
    They become a guest of the blood sugar model for as long as it lasts: a healthy body holds
    95 hard from above and weakly from below (`DIA.GUEST_*`), so one dose dips to about 73, two
    to about 50, three under 40 with everything a diabetic's low does (it does not kill by
    itself: health stops at the same floor). Sugar eaten counts. **Metformin** can be taken by
    anyone too.
  - **Nicotine gum to someone who has never had the habit** is a dose of nicotine (0.4 of a
    cigarette): the buzz, a sour stomach, and the meter that makes a Smoker fills. An
    ex-smoker's gum is unchanged.
  - **Tooltips by First Aid** (`client/DanTraits_MedInfo.lua`): what a drug does to anyone
    shows from First Aid 4 and what it does without the condition from 6, the second only to a
    character who does not have it (see "Medicine tooltips cut down" below).
  - Sandbox **Medication Affects Everyone** (`MedOffLabel`, on): off, a medicine only does what
    it is for and insulin and metformin are for diabetics only.
  - Iron pills now have a level in the system (a day's half-life), and an antidepressant has
    one for a character without Depression (`rawHalfH`); Depression's own regimen is unchanged.
  - `tests/test_medsoff.lua`, and new cases in `test_diabetes`, `test_smoker` and
    `test_client`. Not yet run in game.
- **The Washboard has its own model (2026-11-19).** It borrowed vanilla's wooden cutting board.
  Now it is a washboard: two uprights whose lower ends are its feet, three rails, a crimped
  zinc sheet of eleven flat-topped ridges (real folds, seen from both sides) and a header
  board printed "KNOX MFG. CO. / HOMEMAKER / No. 93 FAMILY SIZE" (made up). 228 triangles and
  a 256 px texture, built by `art/washboard` (`make_texture.py`, `build_washboard.py` in
  Blender, `install.py`) and written straight to `.X`, mirrored as the Pill Caddy's is so the
  print reads right in game. A ground model only, as the cutting board was (the item is
  carried, never held): `DanTraits_WashboardGround` in `scripts/DanTraits_models.txt`, built
  the way it lies (+Y up, its back on the floor, no world attachment). Sized against the
  cutting board (0.42 long against 0.36, read from the FBX as Blender reads it; how the game
  scales an FBX against an `.X` was not settled from the jar), so if it is too big or small
  in game the model's `scale` is the one number to change. New case in `test_laundry`. Not
  yet seen in game.
- **The Pill Caddy has its own model (2026-11-19).** It borrowed the pill bottle's. Now it is a
  seven-day organiser (a frosted tray, seven coloured lids lettered S M T W T F S in the icon's
  colours, a hinge ridge, thumb tabs) with a steel clip down its back, 248 triangles and a
  256 px texture, built by `art/pillcaddy` (`make_texture.py`, `build_pillcaddy.py` in Blender,
  `install.py`) and written straight to `.X`. It is in the space vanilla's belt items share,
  read from the walkie-talkie, the canteen and the body's `walkie_belt_left` / `_right`
  attachments: +Y up with the foot at the origin, +X out from the hip (the lids), the clip
  against the trousers. New `scripts/DanTraits_models.txt` (module Base):
  `DanTraits_PillCaddy` for the belt and the hand, with no attachment of its own, as the
  canteen has none, and `DanTraits_PillCaddyGround`, the same mesh laid lids up on its clip
  (`attachment world`, rotate 0 0 -90). The game's models are left-handed and Blender's are
  not (vanilla's canteen reads "2U" in Blender), so the file is written as the mirror of what
  the previews show, and the letters read right in game; `Mesh.mirrored` in
  `art/weapons/weapon_common.py`. Deployed; not yet seen in game, so where it sits on the belt
  and how it lies on the floor are unchecked.
- **Base Unloader 0.2.0: the Armory** (2026-11-11, the user's idea). The Unloader's run the
  other way round: from the base onto the character, to a saved loadout. **Armory...** on the
  world menu opens a window: left the loadouts of the save, right the one picked by section
  (Worn, In the hands, On the hotbar, Pockets, each bag) with where every line stands (on you,
  to put right, at base, short). **Save what I am carrying** writes a loadout from the
  character (`K.snapshot` -> `BU.loadoutFrom`); **Kit up** fetches, dresses, packs, arms and,
  when ticked, puts the rest away; **Top up** only fills pockets and worn bags; both are also
  submenus on the world menu, one entry per loadout. Loadouts are edited by dragging items
  from the inventory windows onto a section (Ctrl-drop on a line: an alternate) and by
  right-click. New files: `shared/BaseUnloader_Armory.lua` (loadouts, `BU.kitPlan`: pure),
  `client/BaseUnloader_Kit.lua` (the run), `client/BaseUnloader_ArmoryUI.lua` (the window);
  `BaseUnloader_Run.lua` shares its step helpers as `BU_Run.util`; the store gains
  `loadouts`, `kit` (an unfinished kit-up, for Resume) and `kitStow`. The run plans every
  step afresh from the character and the base (the Unloader's way), queues only actions it
  has checked (the game wipes the whole queue on one invalid action), and sets aside what a
  step could not do instead of retrying it. Starting either run stops the other. Tested
  offline in `tests/test_armory.lua` (whole kit-ups through a fake queue); not yet run in the
  game. Not done: loading magazines.

- **Dan's Vanilla Fixes: placed items stay put.** Items put down with Place Item (decorations)
  are left behind by the floor's Loot All (`ISInventoryPane:lootAll`, its lone-heavy-item
  equip too, and the button hides when only placed or Unwanted items are left), the floor's
  Take Same Type button and the world menu's Grab All / Grab Half (unless every item of that
  kind is placed: then they were picked out on purpose). Their names are faded in the floor
  list (a stack only when every copy is placed), the tooltip says "Placed: Loot All leaves
  it", and right-click on anything on the floor offers Keep in place / Let Loot All take it
  (singleplayer). Dragging, double-clicking or grabbing one on its own still takes it.
  Sandbox option Placed Items Stay (on).
  - No state of our own: the place cursor's `ISDropWorldItemAction` already sets the world
    item's `ignoreRemoveSandbox` (so the world-item cleanup spares it), it is saved, and a
    plain drop never sets it, so items placed before the update count too. The other path
    that sets it, dropping out of a car door (`ISDropVehicleItemAction`), marks the item
    `DVF_Loose` first; Place Item clears the mark. Picking an item up removes its world item
    and the flag with it. `DVF_Rarity.nameRow` (which text is a name) is shared by the fade
    and the rarity colours (`DansVanillaFixes_Placed.lua`, `DansVanillaFixes_PlacedClient.lua`).

- **Dan's Vanilla Fixes: the collection checklist takes all of the game's reading.** It had
  skill books and recipe magazines; five new tabs list the rest by title: Books (1,187 titles
  and the 16 RPG manuals), Magazines (167, the 56 catalogues, the TV guide, HottieZ and
  HunkZ), Comics (224), Newspapers (22 old papers and the 22 dated issues of the outbreak)
  and Fliers (with the brochures). Right-click a copy > Add to collection, or tick the row;
  the tooltip line works on every copy. The old Magazines tab reads Recipe Magazines.
  - A novel is one of a few item types and the game writes the title on each copy as it
    spawns (item mod data `literatureTitle`; `collectibleKey`, the whole name, on an old
    newspaper), so these are entries of a new kind, `title`, kept in the character's
    `DVF_Collection.titles` by the title's translation key. A magazine or a comic is kept
    by its name, not the issue (`C.seriesKey` drops `_month_year` and `#issue`).
  - Unwanted: the game keeps it for these by the string on the copy, so a ticked title is
    set Unwanted by that string where the list knows it (`entry.exact`: a book, a comic
    without issue numbers, a flier, a newspaper; `RPGmanual_` or `Catalog_` in front for
    those two) and only that title greys out. A dated magazine has no one string, so Add to
    collection sets Unwanted for the issue of each copy it was chosen on, and a tick in the
    window sets none; an issue of a ticked magazine that is not Unwanted yet still offers
    Add to collection. `DVF_Collection.marks` remembers every string the checklist set and
    the title it was for, so unticking clears those and leaves the player's own.
  - The titles live in registries inside the jar that Lua cannot read (the classes are not
    exposed and the registry ids are lower-cased), so `tools/gen_collection_titles.py` reads
    them out of the jar into `shared/DansVanillaFixes_CollectionTitles.lua`. Rerun it after a
    game update; `--check` says whether the file is out of date. A title the file does not
    have (a mod's, or a newer game's) gets a row the first time a copy is seen, and a ticked
    one keeps its name so the row comes back next session (`C.adopt`, `C.adoptStored`).
  - Vitality's real books are on it too. Its reading swaps some novels for real ones and
    writes its own key on the copy (`IGUI_DVF_BookTitle_<key>`, no translation), which the
    first build did not know, so a real paperback had no Add to collection. With Vitality
    loaded, its reading on and the real-book chance above 0, the 203 are rows in Books as
    "Title, by Author" (read softly from `DanTraits_ReadingData.real`), set Unwanted by that
    key. With the chance at 0 or reading off they are not listed, and a copy from before is
    adopted on sight, named from the table.
  - The window counts a tab once per change, not every frame.
  - Left off on purpose: seed packets, notebooks and paper, receipts, ID and business cards,
    letters, crossword and wordsearch magazines, the phone book, and schematics (each copy
    teaches a different recipe).
- **Declared state machines** (`DanTraits_Machine` in core). 22 systems name their phases
  next to their keys: none, pending, active; clear, aura, attack, refractory; and so on.
  Telemetry carries them as `machines` beside the raw mod data, the debug console lists them
  (`states`, `states all`), and other files can ask with `DanTraits_StateOf`. Keys and
  saves are unchanged. `docs/state-machines.md` maps every machine in the repo, declared or
  not, with the open defects the survey found. `tests/test_machines.lua` and
  `tests/check_machines.py` keep the code and the page in step.
- **Vanilla test commands for the companion's test bench** (`DanTraits_DebugCommands.lua`,
  debug mode only, single player): `skill <id|name|all> <0..10>` sets a skill and its XP bar;
  `time <H[:MM]>` and `time +<hours>` move the clock forward only, counting nights at 07:00
  and days at midnight as the game does, so world-hour timers never run backwards; `speed
  <0..4>`; `weather clear | storm | tropical | blizzard | rain | snow | fog | clouds | wind |
  natural` and `temp <C> | natural` hold the same admin climate values the game's admin panel
  sets. Telemetry now carries `world` (skills by category, clock, speed, weather and any
  overrides held), `traitKeys`, and body temperature in `stats`.

## Dan's Weapons 0.3.0 - unreleased (separate mod)

Asked 2026-11-20: "What can we do with lacrosse sticks field hocky sticks canoe paddles
etc?" The game has no recipe for a lacrosse stick, a canoe paddle, a pool cue or a golf
club, and as weapons they are close to useless (0.3 to 0.7, 0.5 to 1.3, 0.2 to 0.4, and
0.5 to 1.0 with condition 5). From a shortlist of six the user said "Build the top four"
(not built: Hockey Mace, Grater Racket).

- **Four more weapons, each with its own model and icon** (`art/weapons/lacrosse`,
  `glasspaddle`, `dartcue`, `bundledirons`; none needs a skill or a recipe learned; all
  two-handed):
  - **Loaded Lacrosse Stick** (`Base.LoadedLacrosseStick`, Long Blunt): a lacrosse stick,
    1 binding and one of the sock's weights (a padlock, combination padlock, pool ball,
    baseball or doorknob; three golf balls by a second recipe,
    `MakeGolfBallLacrosseStick`), in the hands, no tools. Damage 0.8 to 1.4, reach 1.5,
    swing 3.0 (the bare stick's is 2.0), condition 8 lowering 1 in 8, weight 1.4. Taken
    apart: the stick with its wear and what was in the pocket. Broken: the weight drops
    and a broken long stick is left, as the bare stick leaves.
  - **Glass-Edged Paddle** (`Base.GlassEdgedPaddle`, Long Blade): a canoe paddle that is
    not broken, 3 smashed bottles or pieces of broken glass, 2 uses of glue, wood glue,
    epoxy, adhesive tape or duct tape, on any surface. Damage 0.9 to 1.7, reach 1.5,
    draws blood, weight 2.6. **Its condition (8, lowering 1 in 5) is the glass's alone.**
    The paddle's wear is remembered on the item (`DW_wear`) and when the last glass goes
    two pieces of broken glass land on the ground and the paddle is back in the hands as
    worn as it was (`handBack` in `DansWeapons.lua`: the game's own handler places it, with
    a random condition, and the remembered one is then set on the paddle that was not in
    that container before). Not taken apart. This is the Bottle-Tooth Club the user passed
    on in 0.2.0, on a paddle. The double paddle is not taken (bare, it is already 0.8 to
    1.9).
  - **Dart Cue** (`Base.DartCue`, Spear, the mod's first): a pool cue, 3 darts, 1 binding,
    in the hands, no tools. Damage 0.7 to 1.2, reach 1.5, condition 6 lowering 1 in 4
    (the game's crafted spear: 1.0 to 1.4, condition 5 lowering 1 in 2), weight 1.3. The
    game's spear swing and sounds, and its `base:fishingspear` tag. Taken apart: the cue
    with its wear and the three darts. Broken: the darts drop, a broken long stick.
  - **Bundled Irons** (`Base.BundledIrons`, Long Blunt): 3 golf clubs, none broken, and
    3 bindings, in the hands, no tools. Damage 0.9 to 1.5, reach 1.35, swing 3.2,
    knockdown 2.5, weight 5.0, condition 10 lowering 1 in 15 (one club: 5, 1 in 15). It
    starts as worn as the three clubs are between them (`DansWeapons.assemble`; the
    game's `InheritCondition` on three items would take the last one's). Taken apart:
    three clubs, each as worn as the bundle. When it gives out it stays in the hands,
    broken, to be bound up again with tape.
- `DansWeapons.PARTS` gained `keeps` (the handle outlives the head and comes back with its
  remembered wear) and `bundle` (several of the shaft, no head). The recipes use the
  game's `NoBrokenItems` flag on the paddle and the clubs.
- 24 recipes, 13 items. The Workshop page (`workshop/weapons`, still not uploaded) covers
  all thirteen: description 7577 of 8000, `lineup.png` and `recipes.png` redrawn (three
  rows of cards), a Spear skill and the four cards in `make_images.py`.
- `tests/test_weapons.lua`: the four items against the game's numbers for the sticks they
  are made from, the eight recipes (eleven lines bind, one sticks glass on), making (the
  paddle's wear, the bundle's condition), breaking (the paddle handed back with its wear,
  another paddle being carried left alone) and taking apart. Deployed 2026-11-21. **Not
  run in game:** the four models in the hand and on the ground (they use the hockey stick
  cleaver's attachments), the dart cue's stab, the paddle coming back, the bundle's
  starting condition.

## Dan's Weapons 0.2.0 - unreleased (separate mod)

Asked for 2026-11-20: "expand on them and add more ... really utilize early junk items in
simple cheap crafting recipes". The user picked three of four small weapons and one of four
big ones from a shortlist, and all three ways of widening the first five.

- **Four more weapons, each with its own model and icon** (`art/weapons/millwallbrick`,
  `hosecosh`, `doorknobcudgel`, `trophymaul`; none needs a skill or a recipe learned):
  - **Millwall Brick** (`Base.MillwallBrick`, Short Blunt, one hand): 3 newspapers or
    magazines and 1 binding, in the hands, no tools. Damage 0.3 to 0.7 (the weakest thing in
    the mod, a chair leg's hit), reach 0.9, quick, condition 5 lowering 1 in 3. Paper: fire
    fuel, no metal. The papers are named one by one in the recipe (26 leisure magazines and
    the newspapers, old and new) because the game's `base:magazine` tag is on the skill and
    recipe magazines too.
  - **Hose Cosh** (`Base.HoseCosh`, Short Blunt, one hand): a rubber hose, 10 nails, screws
    or nuts and bolts, 1 binding, in the hands, no tools. Damage 0.6 to 1.0 and reach 1.0
    (a nightstick is 0.6 to 1.1 at 1.2), as quick as one, condition 12 lowering 1 in 20: the
    most durable thing in the mod. Taken apart: the hose and all ten.
  - **Doorknob Cudgel** (`Base.DoorknobCudgel`, Short Blunt, one hand): a handle, chair leg
    or rolling pin and 2 doorknobs, with a screwdriver. Damage 0.7 to 1.2 (a lead pipe's),
    reach 1.1, condition 10 lowering 1 in 10, weight 2.4. Taken apart with a screwdriver.
  - **Trophy Maul** (`Base.TrophyMaul`, Long Blunt, two hands): a gold, silver or bronze
    trophy, a long handle or a table leg, 3 bindings. Damage 1.0 to 1.6 (a nailed bat is 1.0
    to 1.5, a sledgehammer 2.0 to 3.0), reach 1.25, the slowest swing in the mod (3.5),
    knockdown 3, weight 4.0, condition 7 lowering 1 in 6. Bound with tape only (the
    shortlist said taped and wired; wire is not day-one junk).
  When the brick or the cosh gives out it stays in the hands, broken, to be repaired with
  tape (one paper, or four of the ten, on the ground); the cudgel drops both knobs and the
  maul its trophy.
- **Junk bindings.** Wherever a recipe asked for duct tape it now takes any of eight, the
  junk listed first: a rubber band, earbuds, dental floss, twine, a zip tie, adhesive tape,
  headphones, duct tape. The same counts (uses of a roll, or whole items). All seven
  recipes that bind something, the four new ones included.
- **More that goes in.** The cleaver goes on a field hockey or lacrosse stick too; the
  glaive takes a kitchen, steak, fillet or sushi knife; the mace takes a chair leg or a table
  leg and any six of forks, spoons and butter knives; the sock is any pair of socks, with a
  padlock, combination padlock, pool ball, baseball or doorknob, or three golf balls (a
  second recipe, `MakeGolfBallsInASock`). Batteries in a sock were on the shortlist and are
  left out: their charge would have to be carried through and back, or four flat ones would
  come out full.
- **A weapon remembers what it was made of** (`DansWeapons.assemble`, the make recipes'
  new `OnCreate`): `DW_head`, `DW_shaft`, `DW_headCount`, and `DW_edge` (a knife's
  sharpness) in the item's mod data. Breaking it drops that head and leaves that stick's
  broken half; taking it apart gives those parts back. The reclaim scripts still name the
  usual parts, and `DansWeapons.dismantle` swaps the remembered ones in: the game puts a
  recipe's items in the inventory before it calls the recipe's function
  (`ISHandcraftAction:performRecipe`), so the swap is a remove and an add in the same
  container (sent to clients on a server). The sock's reclaim now runs it too. A weapon
  with nothing remembered (made on 0.1.0, or spawned) is made of the usual parts. One made
  with an unusual part is renamed where the name would be wrong ("Kitchen Knife Glaive",
  "Pool Ball in a Sock", "Lacrosse Stick Cleaver"; `Translate/EN/IG_UI.json`); the model
  does not change.
- `DansWeapons.PARTS` gained `heads`, `shafts`, `headCount`, `brokenFor`, `spill`, `nameWith`
  and `nameFor`, and the `OnBreak.<weapon>` functions are made from it. Recipes renamed to
  fit ("Bind ...", "Put Weight in Sock", "Empty Weighted Sock").
- Workshop page (`workshop/weapons`, still not uploaded): nine weapons in the description
  (6609 of 8000), `lineup.png` and `recipes.png` redrawn (now as tall as the weapons need,
  five cards to a row), `make_images.py` checks the wider recipes.
- `tests/test_weapons.lua`: the nine items, sixteen recipes, the one list of bindings, that
  the script and the Lua agree on what each recipe takes, making (what is remembered and
  the names), breaking, and taking apart with the swap. Deployed 2026-11-20. **Not run in
  game:** the four new models in the hand, the junk bindings in the crafting window, the
  names, and the swap on taking apart.

## Dan's Weapons 0.1.0 - unreleased (separate mod)

- **A new mod, `DansWeapons/` (id `DansWeapons`): improvised weapons with their own
  models.** The first is the **Hockey Stick Cleaver** (`Base.HockeyStickCleaver`): a meat
  cleaver taped and wired to the far end of an ice hockey stick. Two-handed, bat swing,
  Axe skill (`base:improvised;base:axe`): damage 0.7 to 1.4 (a hand axe is 0.7 to 1.5),
  reach 1.45 (the bare stick 1.6, a fire axe 1.2), 2 hits, critical 15% x4, weight 2.5.
  Two conditions like the game's knife spears: the stick's 8 (lowers 1 in 6) and the
  cleaver's 10. Sharpenable, repaired with tape or glue, no tree felling, not in the loot.
  - **Make** (`MakeHockeyStickCleaver`, Weaponry, any surface, no skill): an ice hockey
    stick, a meat cleaver, 2 duct tape, 1 wire or electric wire, pliers kept. The stick's
    condition and the cleaver's condition and edge carry over.
  - **Take apart** (`ReclaimFromHockeyStickCleaver`, Assembly): the cleaver and the stick
    back, each with its own wear (`DansWeapons.dismantleHockeyStickCleaver`).
  - **Breaking** (`OnBreak.HockeyStickCleaver`): splinters, the cleaver dropped with the
    head's condition, a broken long stick in the hands.
  The model (168 triangles, one 256x256 texture) is scripted in `art/weapons/hockeycleaver/`
  and written straight to the game's `.X` format; the icon is drawn by `make_icon.py`;
  `art/weapons/install.py` copies both into the mod. The hand and ground attachments are
  the fire axe's and have not been settled in game. Test `tests/test_weapons.lua` (the
  test runner gained `readfile` for it); the lint and the API checks cover the mod;
  `deploy.py --mod DansWeapons`. Spawned and used in game 2026-11-16: it sat right in the
  hands.
- **Four more, from household things** (2026-11-16; none run in game yet). All Weaponry
  recipes with no skill and nothing to learn, and the three handle sizes are each a way
  into one:
  - **Bread Knife Glaive** (`Base.BreadKnifeGlaive`): a bread knife taped along the end of
    a **long handle**, broom or mop (2 duct tape, any surface). Two-handed Long Blade
    (`base:improvised;base:longblade`), 0.9 to 1.6 (a machete is 2.0 to 3.0), reach 1.5,
    2 hits, critical 20% x4, pole condition 8 (1 in 6) and knife condition 8, weight 2.2.
    Taken apart: the knife and a long handle. Broken: splinters, the knife, a broken long
    handle.
  - **Cutlery Mace** (`Base.CutleryMace`): 3 forks and 3 butter knives taped round the
    head of a **handle** or a rolling pin (3 duct tape, any surface). One-handed Short
    Blunt that draws blood, 0.6 to 1.1 (a nightstick), reach 1.1, condition 9 (1 in 8),
    weight 1.8. Broken: splinters, one fork, one butter knife, the handle at zero.
  - **Lock in a Sock** (`Base.LockInASock`): a padlock in a pair of long or heavy socks,
    made in the hands with no tools. One-handed Short Blunt, 0.5 to 1.0 (a hammer), reach
    0.95, swing time 2, one target, condition 5 (1 in 4), weight 0.5. Untied: the padlock
    and the socks. Broken: the padlock drops, a rag in the hand.
  - **Sock Flail** (`Base.SockFlail`): the lock in a sock taped over the end of a **small
    handle** (1 duct tape, in the hands; the sock's wear carries over). 0.7 to 1.3, reach
    1.15, swing time 3, condition 6 (1 in 5), weight 1.0. Broken: the padlock and the
    small handle.
  A weapon model is one rigid shape, so the sock is modelled mid-swing (pulled straight
  by the padlock, a slight sag) rather than hanging. `DansWeapons.lua` now has one table,
  `DansWeapons.PARTS` (head, shaft, what is left), behind every `OnBreak.<weapon>` and
  one `DansWeapons.dismantle` for the reclaim recipes (the hockey stick cleaver's moved
  to it). Art: `art/weapons/glaive`, `cutlerymace`, `sock` (two models, one texture), on
  new shared helpers (`weapon_common.py`: `ring`, `Mesh.loft` for round and bent shafts,
  `Mesh.plate` for thin sheets, `run`; `texture_common.py`; `icon_common.py`). The glaive
  uses the cleaver's hand attachment, the one-handed three the rolling pin's.
  `tests/test_weapons.lua` covers all five.
- **Played, and a Workshop page** (2026-11-16). All five were spawned and used in game and
  look and sit right in the hands. `workshop/weapons/` is the page, ready but not uploaded:
  `description.txt` (4,295 of Steam's 8,000 characters), `workshop.txt` (title "Dan's
  Weapons: Improvised Household Weapons", tags Build 42, Weapons, Items, Models, public),
  and three pictures drawn by `make_images.py`: `preview.png` (256x256, also the mod's new
  `42/poster.png`), `lineup.png` (the five from the side at one scale with damage, reach
  and weight read from the item script) and `recipes.png` (a card each: what it is made
  from, where, taken apart, when it breaks). The weapons in them are Blender renders of
  the mod's own `.X` files and textures (`render_weapons.py`, transparent, denoised); the
  script stops if a Make recipe no longer names what its card says. The page links the two
  big pictures by raw GitHub address, so they need the push. `deploy.py` has the
  `workshop` row: `python deploy.py --workshop DansWeapons` builds
  `~/Zomboid/Workshop/DansWeapons`. `art/weapons/.gitignore` keeps the inspection renders
  (`preview_*.png`, about 35 MB) out of git.

## Dan's Storage 0.1.0 - unreleased (separate mod)

- **A new mod, `DansStorage/` (id `DansStorage`): shelves made for one thing.** Each is
  plain galvanised steel, two tiles long, welded from the build menu under Furniture
  (Metalworking 3, a welding mask, no book), facing any of the four ways, and the
  furniture tools pick it up and put it down like the game's two-tile shelves. Each tile
  is its own container that takes only the shelf's items, and shows how full it is: bare,
  half while it holds some, full only when every place is taken (the game's own container
  overlays would say full from 7 items, so the mod sets the look itself after every
  transfer and once a game minute).
  - **Water Jug Rack:** water dispenser jugs (`Base.WaterDispenserBottle`), full or empty,
    lying on their sides, nine a tile.
  - **Gas Can Shelf:** petrol cans (`Base.PetrolCan`) and jerry cans (`Base.JerryCan`),
    standing on three sheet decks, nine a tile.
  - **Propane Shelf:** propane tanks (`Base.PropaneTank`), standing on two decks, six a
    tile.
  Tiles `storage_waterjugrack_01`, `storage_gascanshelf_01`, `storage_propaneshelf_01`
  (ids 1-3) in tile definitions file 6744; art in `art/storage/` (Blender, shared frame in
  `shelf_common.py`), packed by `DansStorage/tools/build_pack.py`. Test
  `tests/test_storageshelves.lua`; the lint and the API checks cover the mod;
  `deploy.py --mod DansStorage`.

## Vitality Appliances 1.0.0 - unreleased (separate mod)

- **The Slow Cooker and the Brick Smoker are one mod**, `VitalityAppliances/` (id
  `VitalityAppliances`), brought into this repository from `pz-slow-cooker` and `pz-smoker`.
  Each appliance keeps its Lua files, global table (`SlowCooker`, `Smoker`), API file, item
  types (module `Base`), tile sets (`appliances_slowcooker_01` 6742, `crafted_smoker_01`
  7318), texture pack and mod data, so saves and mods written against either carry over;
  `mod.info` lists both packs and both tile definitions and is `incompatible=` with the two
  old ids. The six translation files the two shared by name are merged key by key (no key
  was in both). One `API.md` holds both guides; a hard dependency is now
  `require=\VitalityAppliances`.
- **Two Guide pages** (`SlowCooker_Guide.lua`, `Smoker_Guide.lua`), both registered for mod
  `VitalityAppliances`.
- **Fixed: the Slow Cooker window called `next()`**, which the game's Lua does not have
  (`SlowCooker_Window.lua`, the Clear button's enabled state, every frame the window drew).
  It asks `chosenCount()` now. Found by `tests/lint_kahlua.py`, which the mod is now under,
  with `check_api.py` and `check_wraps.py`.
- In the repository: `deploy.py --mod VitalityAppliances` (`--appliances`) and `--workshop
  VitalityAppliances`; the Steam page and `make_images.py` (the preview and the mod icon, both
  appliances together) in `workshop/appliances/`; the art in `art/slowcooker/` and
  `art/smoker/` (the smoker's `build_pack.py` no longer writes the mod icon); the tests as
  `tests/test_slowcooker.lua` and `tests/test_bricksmoker.lua`.

## Map Legend 1.1.0 - 2026-11-07 (separate mod)

- **An API for other mods** (`MapLegend_API.lua`, `MapLegend/API.md`, `MapLegend.API_VERSION`
  1): `addPreset(name, text)` (a plain-text preset when no translation ships), `entries`,
  `meaning`, `meaningsFor`, `set`, `unset` (saved at once, the panel redrawn), and
  `on("changed", fn)` / `off`: the core's `ML.changed` now runs a listeners list after the
  panel's own redraw, each under pcall. `presetText` falls back to the given text, then the
  name. Loaded with `pcall(require, "MapLegend_API")`, so a mod runs with or without this one.
  `tests/test_maplegend_api.lua`.
- **A page in the Vitality Project's Guide tab** (`client/MapLegend_Guide.lua`): the legend,
  the editor and the one-legend-for-every-save rule, registered through `DanTraits_GuideExtra`
  and doing nothing without that mod.
- `MapLegend/README.md` for the folder; the Workshop page names the Guide page and the API.

## Map Legend 1.0.0 - 2026-10-31 (separate mod, first Workshop release)

- **Long legends scroll.** The mouse wheel over the legend scrolls its rows once there are more
  than fit (the top 60% of the map); a thin bar on the right shows where you are, and the line
  under the rows says "4-11 of 14: scroll for more" instead of "and N more". A legend that fits
  leaves the wheel to the map (`ML.clampScroll`; `rowAt` returns entry indexes, so hover, click
  and the outline follow the scroll).
- **Row tooltip.** Hovering a row shows, beside the legend, the whole meaning (the row cuts long
  ones short), the pen and how many are on the map, and what a click does ("Click to draw with
  it." / "Click again to stop drawing."). `ISToolTip`, owned by the panel, so it goes when the
  map closes.
- **Polish.** Enter in the editor's meaning box saves; the Presets box goes back to "Presets..."
  after a save or picking another entry; a row with none on the map shows its count dimmed;
  typed `<` and `>` are left out of tooltips, where the game reads them as markup
  (`ML.richSafe`).
- **Workshop:** `mod.info` 1.0.0 with a poster; `python deploy.py --workshop MapLegend` builds
  `~/Zomboid/Workshop/MapLegend` from `workshop/maplegend/` (workshop.txt, preview.png; the
  description is in description.txt, the pictures on the page are mock-ups drawn by
  `workshop/maplegend/make_images.py` from the game's own symbol icons). `deploy.py --workshop`
  takes a mod name now; plain `--workshop` is still the main mod.

## 1.5.2 - 2026-11-07

### New

- **Catchable illness** (`DanTraits_Illness.lua`, minute order 22.5; `plans/illness.md`;
  `tests/test_illness.lua`): a common cold, a stomach bug and food poisoning, for everyone, from
  one data table and one engine: caught (hidden 12-36 h, 12-48 h, 6-24 h), a course (3-7 days,
  1-3 days, 1-2 days) whose severity climbs to a peak rolled at onset and eases, then immunity
  (3-5 weeks, 4-8 weeks, none). The course runs x1.3 asleep (x1.5 asleep at home), x0.8 running or
  sprinting; antibiotics run a bacterial one x2.5 and do nothing for a viral one. **The cold takes
  over the game's:** its wet-and-cold meter (`catchACold`) catches one at 90 (a 75% chance, then
  the incubation) instead of at 100 at once, plus 0.04% an hour (x2 November to March); we set
  `hasACold` / `coldStrength` (20 to 70) from the course, so the game's sneezes and coughs and its
  moodle stay; a cold anything else starts is adopted. **Stomach bug:** a meal eaten with dirty or
  bloody hands (12% a full meal at the filthiest). **Food poisoning:** rotten 30% (cooked 15%), raw
  meat, fish or eggs 35%, stale 4% a portion (Iron Gut x0.5, Weak Stomach x1.5), on top of the
  game's own queasiness. Symptoms through the existing primitives: food sickness floors (50, 70),
  thirst (up to x3 and x5: drink, or the game's Dying of Thirst kills), cramps (pain floors 15,
  25), fevers (0.25 in a bad cold only, 0.15, 0.35), tiredness. Resistance x every chance: Prone
  to Illness 1.3, Resilient 0.7, Vitality, age (the Age table's new `illness` row: 20s 0.85, 40s
  1.15, 50s 1.35; `DanTraits_AgeIllness`), sleep debt, hunger and stress up to 1.3, 1.2, 1.2,
  Smoker 1.15 for the cold. An illness's fever also makes a wound infection grow x(1 + 0.5 fever)
  and clear x(1 - 0.5 fever). Sandbox (Health page): Catchable Illness (off by default for this
  release, until it has been played; the tooltip says so), Illness Frequency (0-300%),
  Common Cold, Stomach Bug, Food Poisoning. Console `ill [cold|stomach|food [now]] | ill clear`.
- **The flu, pneumonia and strep throat** (illness phase 2, `DanTraits_Illness.lua`): three more
  rows. The flu: 0.03% an hour November to March only, hidden 1-3 days, 5-10 days of fever 0.7,
  aches (pain 30) and endurance held under half; immune 120-150 days after. Pneumonia: while a
  cold or the flu runs, 0.04% or 0.1% an hour x its severity, x3 running or sprinting, x2 soaked,
  x1.5 chilled (body under 36 C), x1.5 Smoker, x1.5 Asthma; 10-21 days of fever 0.8, chest pain,
  endurance held to 0.4 and health 0.08 a minute at full severity (from 0.7), antibiotics x2.5. Strep
  throat: 0.05% an hour while a cold runs (0.005% otherwise), 7-10 days of fever 0.4 and a sore
  throat. The flu and pneumonia peak x1.3 for Asthma, Heart Condition, Smoker, Diabetes and the
  50s (`DanTraits_IllnessAtRisk`). The cold, the flu and pneumonia all drive the game's cold, the
  worst of them. The flu at its peak with pneumonia stacks to a dangerous fever (1.15); antibiotics
  bring it back under 1. New engine fields `endCap`, `health`/`healthFrom`, `risky`, `shows`, `gut`;
  the illnesses' aches are one pain floor, the worst. Sandbox: Flu, Pneumonia, Strep Throat.
  Health panel: their own signs and guesses (aches and chills; a rattling cough; a very sore
  throat).
- **One fever** (`DanTraits_Fever.lua`, minute order 23.2; `tests/test_fever.lua`): every fever is a
  source (`DanTraits_FeverSource`: wound infection and each illness); the total is the worst plus
  half the rest, and this is now the only writer of the game's `SICKNESS` (0.2 to 0.9, held up and
  down as Infection held it), the fever's tiredness and thirst. **Past a total of 1 the fever
  itself drains health** (0.1 to 0.8 a minute up to 1.5, one notice), so two bad fevers together
  can kill. The nine systems that react to a fever (Sleep, Migraine, Heart, Epilepsy, MS,
  Hallucinations, Asthma, Diabetes, Strain) read `DanTraits_Fever` instead of the infection's own,
  so an illness's fever does what an infection's did. The antibiotic level moved here
  (`DanTraits_AntibioticDose` / `DanTraits_AntibioticOn`, key `infAbx` kept, decaying at order
  22.9), shared by the infected wound and a bacterial illness; with wound infection off the game's
  pill still counts for illness. Fever reducers (the game's painkillers, the two cold medicines)
  take 40% off the felt fever (SICKNESS, the temperature, the readers) but not the danger past 1
  (`DanTraits_FeverRaw`). A save mid-fever hands Infection's held SICKNESS over once.
- **Six medicines, all on a 1993 shelf** (`DanTraits_Meds.lua` rescue drugs; items, icons, loot,
  take options): Pink Stomach Relief (bismuth subsalicylate liquid: nausea x0.6, cramps x0.6, the
  runs' thirst x0.7), Motion Sickness Tablets (dimenhydrinate: nausea x0.5, drowsy), Promethazine
  (prescription: nausea x0.25, very drowsy), Night-Time Cold and Flu Liquid (acetaminophen,
  dextromethorphan, doxylamine: the cold shown x0.5, fever reducer, puts you to sleep), Daytime
  Cold and Flu Capsules (acetaminophen, dextromethorphan, pseudoephedrine: the cold x0.6, fever
  reducer, jittery side effect), DM Cough Syrup (dextromethorphan, guaifenesin: the cold x0.5).
  Antihistamines ease a cold x0.8. They ease symptoms, never the course
  (`DanTraits_IllnessRelief`); each has a too-many effect. Over the counter they turn up like
  antihistamines (promethazine like the other prescriptions). In the loot only while Catchable Illness is on (`needs` on the loot spec, `lootScale` 0 when the boolean option is off; 2026-11-07).
- **Herbs ease illness too** (`DanTraits_Illness.lua`, `HERBS`): the game's own herbs, eaten or as
  a spice in a hot drink or a dish, give a gentler relief for 3 hours, the strongest of each kind
  counting: Lemongrass nausea x0.7, Ginger Root x0.8, pickled ginger and mint x0.85; Chamomile
  cramps x0.8; Common Mallow the cold x0.8, Thyme x0.9; Honey the cold and aches x0.9; Black Sage
  aches x0.8 (a new `ache` relief kind on every illness's pain floor, a sore throat included).
  The game's own effect still lands once, but the illness floors used to undo it within minutes,
  so a primitive run had no relief at all. A notice ("That helps, a little") when it touches
  something running; `ill` lists the herbs working.
- **The health panel's Illness section** (`DanTraits_HealthPanel.lua`), by First Aid: 0-2 the
  signs (a runny nose and a cough, an upset stomach, feverish), 3-5 a guess (a stomach bug and food
  poisoning are not told apart, so antibiotics are a gamble), 6-8 the name, viral or bacterial,
  the day and the way it is going, the fever to a tenth of a degree, 9-10 how long it has left and
  what is still brewing. Yourself and split-screen only.
- **Hunted by Sprinters (-16)** (`DanTraits_Hunted.lua`, `huntedsprint`): Hunted at twice the
  points, every zombie it sends a sprinter. Same clock (horde at 2.75 h, the house calling for 4 h,
  the helicopter at 4 h, three dawn packs of 15). `createHordeFromTo` only queues virtual zombies
  that are made real later at the world's speed, so this one makes them real at the same loaded
  spot (`addZombiesInOutfit`; the spot must be free to stand on, else the next nearer distance),
  sets each `sprint1-3` + `setSpeedTypeFromWalkType` (as the phantom charge does) and paths it to
  the house (dawn: to the player). The sprint is set once: a sprinter that unloads or is reloaded
  from a save comes back at the world's speed. Its own arrival notice. Mutually exclusive with
  Hunted (both script blocks say so); the minute system's gate takes either trait; the `hunted`
  console commands send sprinters for this character. Icon: the reticle gone red. test_hunted
  section 9.
- **Swarmed (-8)** (`DanTraits_Swarmed.lua`, `swarmed`, minute order 60, `DisabledInMultiplayer`;
  `tests/test_swarmed.lua`): the start cell (256 tiles a side) holds four times the zombies. The
  game keeps the population in native code with no per-cell count for Lua, so it is measured: a
  game minute after waking the cell is surveyed in 8 x 8 blocks of 32 tiles (a chunk-centre square
  per chunk tells loaded ground; `getCell():getZombieList()` the zombies). A block at least half
  loaded keeps its own count, scaled to the whole block; the rest take the loaded blocks' density.
  Each block gets three more per zombie (at least 60 over the cell), in groups of up to 4 through
  `createHordeInAreaTo` (virtual zombies, an 8-tile patch, walking a few tiles inside it; unlike
  `createHordeFromTo` it has no loaded-ground guard in the Java). Nothing lands within 12 tiles of
  where you woke or 3 of that building; a group with no room in its block goes elsewhere in the
  cell. Once, in mod data (swCell, swHome, swHouse, swDone, swSeen, swAdded). Console
  `swarmed [now]`. Icon: five red-eyed heads. Unverified in game: that the population manager
  takes zombies on unloaded ground, and how many zombies a fresh start has loaded a minute in.

- **The companion mods in the Guide, and a hook for any mod** (`DanTraits_Guide.lua`,
  `DanTraits_GuideData.lua`; `tests/test_guide.lua` section 5, `tests/test_companionguide.lua`).
  `DanTraits_GuideExtra` is a plain global list: a mod inserts `{ id, title, body, order?,
  picture?, mod? }` and needs no require and no check (without this mod the table sits unused);
  `DanTraits_GuideAddPage(page)` does the same with the checks up front. The extras come after
  this mod's pages, by order then title, and before What's New; a later page with the same id
  replaces the earlier one, a built-in id cannot be taken over; a page's picture is its own
  texture path (default `media/ui/Guide/<id>.png`, looked up across every loaded mod's media).
  The companion-mods page is built from `DanTraits_GuideData.companions` each time the window
  opens (`DanTraits_GuideModsPage`): each mod's blurb and a line saying Installed (and that its
  own page is further down when it registered one), On the Workshop with the item id, or Not
  yet on the Workshop (`getActivatedMods`), so it can no longer claim five Workshop items when
  one is up. The Slow Cooker is on it. Each companion ships a page: `DansVanillaFixes_Guide.lua`,
  `BaseUnloader_Guide.lua`, `MapLegend_Guide.lua`, `VitalityCartridges/Guide.lua`,
  `VitalityChallenges_Guide.lua`, and `SlowCooker_Guide.lua` in the Slow Cooker's repository.
- **An API for other mods** (`DanTraits_API.lua`, `DanTraits/API.md`; `tests/test_api.lua`). The
  global table `VitalityProject`, `API_VERSION` 1, loaded with `pcall(require, "DanTraits_API")`
  so a mod runs with or without this one: thin, guarded wrappers over the seams the companion
  mods and the Slow Cooker already lean on, each answering nil when its system is not loaded.
  Traits (`hasTrait`, `hasVanillaTrait`, `traits`), options, `data`, `isLocalPlayer`; the clocks
  (`every`, `onPlayerReady`, `later`), `addHook` / `runHooks` with the eighteen hook names kept
  across versions (`V.HOOKS`, with their arguments), `wrap`; `notify` and `story` (the
  `OnStoryEvent` event); `knockHead`, `passOut`, `painFloor`, `blood`; `vitality` (score, tier,
  name, effect), `homeCooked` and the `slowCookerHome` / `slowCookerDish` marks, `foodTags`;
  `burnout`, `comfort`, `strainAdd`, `strainEase`; `illness`, `catchIllness` (new
  `DanTraits_IllnessCatch(player, id, now)` in Illness), `fever`, `feverSource`, `relief`;
  `guidePage`. `tests/check_wraps.py` knows the API's wrap pass-through. Everything else stays
  internal and may move.
- **Home cooking from the Slow Cooker mod counts** (`DanTraits_Vitality.lua`, `homeCooked`,
  `VIT_HOME_WEIGHT` 1.5): anything served from its crock carries `slowCookerHome` in its mod
  data (the crock's own dish is `Base.CrockOfStew`) and a named recipe `slowCookerDish`; such
  a meal moves the diet score x1.5 and each named dish counts as a food type of its own for
  variety (`SlowCooker:<id>`). No dependency: without that mod nothing has the marks.
  `test_vitality` covers it.
- **Documentation.** A mods index at the top of the README (what each does, Workshop link or
  status, folder) and a README in each companion folder, for the Workshop pages' "Source on
  GitHub" links; `workshop/steam_desc.py` counts a Workshop description as Steam does (two per
  line break) and rebuilds `workshop.txt` from `description.txt`, so the two cannot drift and an
  upload never fails at the limit again; the Workshop page gained a "More from the same
  project" block (Map Legend now, the others as they are uploaded) and a modders' line, and
  lost the trait-matrix chart and the hot water bottle aside to stay under 8000;
  `plans/docs-2026-11-07.md` is the plan.

### Changed

- **Wound Damage off no longer costs a frame walk** (`DanTraits_Blood.lua`, `refundWoundDamage`).
  Arkantos Eli's third profile (2026-11-01, 1.5.1, standing still) put the mod at 137 ms per
  10 s, and his Hooks view showed where: `DanTraits_EachPart` once a frame at 0.1 ms a call, 132
  of the 137 ms. That is Blood giving the game's wound damage back part by part, which runs
  every frame only with the Wound Damage sandbox option off (his setting, not the default; the
  profile is clean with it on). The walk visited all seventeen parts with five guarded getters
  each whether or not any was hurt. Now a frame asks the game once whether there is any injury
  at all (`BodyDamage.HasInjury`: bites, scratches, cuts, deep wounds, bleeding, fractures,
  bullets, burns) and returns if not; with one, it walks only the parts a scan found wounded (an
  open wound clock or a bullet, bandaged or not, so a bandage coming off is paid back the same
  frame). The scan runs when an injury first shows, each minute tick while injured, and after a
  hit the game reports (`OnPlayerGetDamage` WEAPONHIT, FALLDOWN, CARHITDAMAGE, CARCRASHDAMAGE;
  zombie scratches report nothing). A second wound landing on another part between scans is
  picked up at the next one: at most a minute of the game's damage on that part, a few hundredths
  of its health. The per-frame multiplier and scaler reads lost their closures too. Unhurt, the
  frame now costs two sandbox reads and one game call; test_blood section 11c covers the gate,
  the scan triggers and the bandage case. Still a full walk, and still owed: the bleed refund
  (`undoGeneralHealthLoss`) walks every part on each BLEEDING report, which the game sends every
  update while a part bleeds unbandaged.

- **SpiffBoy's new console engine** (`DanTraits_SpiffBoy.lua`): SpiffBoy's 2026-10-31 update
  (its author's heads-up on the Workshop page) moved the running game off the window onto a
  `SpiffBoyConsoleInstance` (`window.instance`) that keeps running in a bag, on the floor, in a
  crate or a car; putting it away now closes the window (`forPlayer` gives nil) instead of hiding
  it. Read straight off the window, the pcall guards kept it from crashing but screen time never
  saw a game (no old-games relief scaling, no Strain "game" comfort, no Still Water calm) and the
  batch-2 cartridges stopped being fed once put away. The screen is now read through the shown
  window's instance, and the cartridges from every console `SpiffBoyConsoleInstance.hostedBy`
  lists (not one SpiffBoy has paused for room). Spiffo Walk counts steps only from a console the
  character carries (`anchor.kind == "player"`); one left on a shelf forgets the place, so the
  walk back is not counted either. The old engine (everything on the window) is still read.
  test_spiffboy section 12.
- **Brittle: any age again** (`DanTraits_AgeRules.lua`): Age 2.0 locked it out of the 20s; the
  row is gone, so the creation screen offers it to every age and its description loses the
  "Age: 30s, 40s, 50s" line. The band table's fracture rows stay (x1.25 in the 40s, x1.5 in
  the 50s). The Guide's Age page and `docs/age.md` say so.

### Fixed

- **Reload crash in the game's own script.** `ISReloadWeaponAction.setReloadSpeed` calls
  `strap:getClothingItemName()` without checking a strap is worn. A quick-reload tag (chest rig,
  ALICE belt, shoulder holster) with no ammo strap and a shotgun or a gun with no magazine ended
  there; `initVars` never set `ammoCount`, so `update()` then errored every frame and the gun
  never loaded. `DanTraits_ReloadGuard.lua` spots exactly that path and sets the plain speed (no
  strap, no bonus); it is the innermost wrap, so Steady Hands and Essential Tremor still apply.

- **Slow to wake no longer leaves you Drowsy all day (20s).** A night that ended before seven
  set tiredness to the Drowsy edge for the first hour and never gave it back: tiredness only
  falls in sleep, so the character stayed Drowsy until the next night. The grogginess is now
  lent, not spent (`awSlowAdd` in `DanTraits_AgeWants.lua`): it starts at the Drowsy edge and
  fades back to the character's own tiredness over the hour, and every bit is taken back at the
  end, at a coffee's worth of caffeine, back to sleep, with Age Wants off or out of the 20s. The
  game's own rise while awake is kept under it.
- **Clotting powder's option is back on the health panel with Replace Bandage loaded.** The
  "Pack with clotting powder" option found its menu by catching `ISContextMenu.get` for the
  length of the game's `doBodyPartContextMenu`; Replace Bandage wraps the same method and
  catches the same call through the getter it saved at load, so with its layer inside ours the
  call never reached us and the option was never added (no error, the menu just lacked it). The
  menu is now the player's own one, read by `getPlayerContextMenu` after the original has run,
  taken only when it was built for this call (its request position matches); the catch stays as
  a fallback (`DanTraits_ClotMenu.lua`; `tests/test_clotmenu.lua`).

## 1.5.1 - 2026-10-31

### Changed

- **The frame path, properly** (`DanTraits.lua`, `DanTraits_Util.lua`, every frame registration): the 1.5.0 trim did not show in the Workshop profile (252 ms per 10 s standing still, against 224 before; the `OnPlayerUpdate` row under `DanTraits_Attrib.lua` is the mod's whole per-frame work). The cost was the asking: seventeen frame systems, each through a guard, a pcall and the attribution wrapper every frame, for a dozen early returns, and the stamina pipeline running its fifteen hooks every frame. Each frame system now says when it needs frames (`opts.active` on `DanTraits_Every`: a held craving's anger, an angina or the weak weeks, a gout flare, a shutdown, diazepam, a weapon to restore after a slip, a crash to judge, Hot-Headed's slower fall, a drunk's panic decay; the stamina and panic pipelines while a hook's factor is not 1, which is read once instead of every frame); the answers are collected into a frame set per player once a game minute, right after the minute systems that set those flags, and after `DanTraits_FrameWake(player)` (an adrenaline shot, a pill, an asthma tier change, a sensory tier change, an angina starting, a crash, a weapon slip, a vehicle entered or left); and a frame runs that set and nothing else: with it empty, three game calls. Still every frame: Concussion (the head's health every 15 frames for the weapon hits, not every frame, and the movement snapshot only with a concussion in progress), Strain's knocked-down read, and with Wound Damage off Blood's refund of the game's wound damage. The movement snapshot is read on the first ask in a frame, not at the start of every frame. What can now come up to a game minute late: a drink's first minute of panic decay, a fresh wound's first minute of movement sampling (the body is sampled until the first minute has looked). The offline harness rebuilds the set before every test frame; test_driver checks the rebuild rules. A new console command, `frametime [n]`, times n runs of the frame handler and names the frame set, for a figure the profiler cannot give when it loads after this mod (its wrappers only see handlers registered after it). Measured with it in the game on 2026-10-31 (one machine, 2000 runs each): every system on as 1.5.0 ran them 35 µs a frame; the five a smoker in their 50s needed (the stamina pipeline, Concussion, AgeTraits, Smoker, Strain) 16.5 to 18 µs; an empty set 1.5 µs. Three trims after that reading: without the dashboard measuring, a system runs under one pcall with no attribution wrapper or guard between (about 2 µs a system a frame); Bad Knees looks the three climb states up once instead of three static calls a frame; Concussion asks for the vehicle once a minute and on the vehicle events, not every frame on foot.
- **Bandits: the phantom guard only while a phantom is out** (`DanTraits_Bandits.lua`, `DanTraits_Hallucinations.lua`): the guard that keeps a hallucinated charge out of Bandits' zombie lists sat on OnZombieUpdate from game start, a call per zombie per frame for nothing (a 90 s profile with Bandits loaded and no phantom: 218,000 calls, 169 ms, the mod's biggest row by far once the frame driver was fixed). Hallucinations now says how many phantoms are out after every spawn and release (`DanTraits_PhantomCount`, `DanTraits_PhantomsChanged`), and the guard joins the zombie update with the first and leaves with the last.
- **Smoker cravings eased** (`DanTraits_Smoker.lua`): they built from the first minute after a cigarette and a craving alone held anger at Angry (cursing out loud). A whole cigarette now gives `NIC_GRACE_H` 1.5 h before the craving builds (a drag its share, divided by the `cravingOnset` hook, so the 20s' grace is 1.2 h); `NIC_RISE_H` 3 -> 4 h to full at pace 1; `NIC_ANGER` 0.6 -> 0.4, so full withdrawal is Annoyed (Angry moodle 2) in the 30s-50s (0.5 Angry in the 20s, 0.6 with Hot-Headed, 0.75 Furious with both). A new 40s smoker: Angry moodle 1 at about 3.5 h after a cigarette (was 1 h), 2 at 6.5 h (was 2.5 h); a full-meter smoker 2.6 h and 4.4 h (were 34 min and 1.4 h).
- **Pace Yourself off the frame path** (`DanTraits_AgeTraits.lua`): a swing's refund is read from OnWeaponSwing (endurance at the start) and OnPlayerAttackFinished (what went by the end; the game charges it at the hit point between them), so the frame no longer reads endurance on every frame for a swing. Sprinting has no event: the frame reads endurance only while sprinting and not swinging, from the shared frame snapshot. A swing starts a fresh sprint baseline, so a swing mid-sprint is refunded once. Same tenth back.

## 1.5.0 - 2026-10-31

### New

- **What each age wants** (Age 2.0 step 7, 2026-10-31; `DanTraits_AgeWants.lua`; `tests/test_agewants.lua`).
  Seven small wants behind one sandbox switch, **Age Wants** (`AgeWants`, on; off: nothing ticks, no want
  moodle, no mood or stress moves, Restless does nothing; the bands' own effects are untouched). The
  20s: **Itchy Feet** (the map cell, 256 tiles square, is noted each minute; three days in one and the
  want builds over a day: boredom x(1 + 0.5 x want) through the `boredomRise` pipeline, a mood dip each
  waking minute; a cell never visited clears it, takes 10 unhappiness and 0.05 stress off and says so;
  Restless doubles the days, the boredom, the dip and the lift; a character who is not itchy gets
  nothing from fresh country) and the **late sleeper** (a night ending before 7:
  tiredness held at 0.62 for an hour unless half a mug of caffeine is in the system, the night's sleep
  debt x1.25). The 40s: **routine, lightly** (a coffee or tea before 11 and a meal, 0.2 hunger or more,
  within an hour of yesterday's main meal: 2 unhappiness off each, once a day). The 50s: **Creature of
  Habit** (the same bed as last night, a meal at yesterday's hour, a morning drink: a sliver of mood
  each; the day is scored when the night is, kept when two of three held; three broken days in a row
  bring Out of Routine, a mood sink each waking minute and the night 0.1 worse, until two kept days),
  **Feels the cold** (the joints' weather reading x1.2 under 15 C through `arthritisJoint`, the mood
  sinks out in air under 10 C, a cold night scores 0.05 worse unless the hot water bottle was in the
  bed) and **Comfort matters more** (stiffness fades x1.2 asleep in a bed in a house through
  `stiffFade`; a seat you could sleep on rests Bad Knees x1.2 through a new `kneeRest` hook). The
  health panel gets an Age line: the band, and the want that is up. Two moodles: Itchy Feet / Stir
  Crazy, Out of Routine.
- **Five conditions** (Age 2.0 step 6, 2026-10-31; `tests/test_diseases.lua`), each a file of its own with
  a moodle, a notice and (all but Carpal Tunnel) a starting bottle (Starting Medication), four new bottles in the shared medication
  system (`DanTraits_Meds.lua`: allopurinol daily 3 days to build, colchicine rescue, levothyroxine daily
  a week to build and fade, antihistamines rescue that make you drowsy while they work; found as
  prescriptions, antihistamines in every other bathroom) with a context-menu option each
  (`DanTraits_Client.lua`), icons from `make_icons.py`:
  - **Gout** (-8; the 40s and 50s; `DanTraits_Gout.lua`). A urate meter (`gtUrate`) rich meals (the
    Cooking macro protein or fat, by portion), drink (by intoxication a minute), thirst and a Cut diet
    raise; it drains over four days, faster with water; allopurinol cuts rises and hurries the drain
    (rises x0.4, drain x1.6 at full effect). Past 0.7 a flare can start (a chance adding to 0.1 a day at a full meter):
    one foot (the knee too, one in four, within a month of the last) for three to five days, pain 65
    on the part (severe), the leg's thigh and shin held stiff (slow walking), no running or sprinting
    (per frame, as Bad Back's thrown-out back). Colchicine in the first 12 hours ends it within a day,
    later halves what is left; painkillers take the pain x0.6. Moodle Gout Flare (urate high / treated
    / raw). Console `gout [flare|end|urate n]`.
  - **Essential Tremor** (-3; any age; not with Steady Hands; `DanTraits_Tremor.lua`). A shake
    (`etShake`: 0.4 base, +0.25 at a coffee's caffeine, +0.2 at full tiredness, +0.2 at full stress,
    +0.2 under 10 C; x0.5 for an hour after a drink raises intoxication; x(1 - 0.6 x beta blockers'
    effect)). Rough stitches and bad splints x(1 + shake), swing drop +1% x shake, reload speed
    x(1 - 0.25 x shake), reading x(1 + 0.2 x shake). The game's aiming is Java and has no seam. Moodle
    Tremor. Starts with vanilla Beta Blockers.
  - **Underactive Thyroid** (-3; the 40s and 50s; `DanTraits_Thyroid.lua`). Untreated = 1 minus
    levothyroxine's effect: tiredness builds x(1 + 0.15u) (the `fatigueRise` pipeline), unhappiness
    0.0004 of the range a waking minute x u, both worse below 12 C, weight drifts up 0.05 kg a day x u
    under 95 kg. Moodle Sluggish / Underactive Thyroid. Starts with a bottle, already in the system.
  - **Hay Fever** (-2; any age; `DanTraits_HayFever.lua`). Pollen by month (March 0.3 to May and June
    1 to August 0.4), x(0.7 to 1.3) by wind, x0.2 in rain, x0.3 indoors, x(1 - antihistamine effect);
    the load follows it (5% a minute). Sneezing fits (3% a waking minute at a full load) through the
    one shared cough (radius 12, zombies hear) and clear the action queue. Moodle Hay Fever /
    Streaming. Console `hayfever [sneeze|load n]`.
  - **Carpal Tunnel** (-2; any age; `DanTraits_CarpalTunnel.lua`). The action at the head of the queue
    each minute: a repetitive kind (crafting, building, sawing, chopping, washing, repairs, vehicle
    parts) the same as the minute before grows a run; from 15 minutes the load rises 0.004 a minute;
    rest eases 0.002 (x2 asleep, x2 with a splint on a forearm); a change of task resets the run. A
    numb spell from 0.5 until under 0.3: inventory transfers and crafting x1.2 (`adjustMaxTime`),
    stitching, glass, bullets and splints x1.2 (`getDuration`), bad splints and rough stitches x1.5,
    light wakes you x1.5 while the load is 0.7 or more. Moodle Tingling Hands / Numb Hands. Console
    `carpal [load n]`.
- **Natural (+3), Hot-Headed (-3), Restless (-3)**, the 20s' traits in Green's place (Age 2.0 step 5,
  2026-10-31, `DanTraits_AgeTraits.lua`, `DanTraits_Anger.lua`; `tests/test_agetraits.lua`,
  `test_anger.lua`). Natural: the weapon skills, Aiming and Reloading gain experience x1.25
  (`NT_XP`, on top of the band's x1.15; Burnout's parent-based combat check through
  `DanTraits_AgeIsCombatPerk`). Hot-Headed: the irritability a craving holds is x1.5 (`HH_RISE`, the
  `angerFloor` hook the Smoker and Dependent floors read) and anger falls x0.7 (`HH_FALL`, a new
  `angerFall` hook: `DanTraits_Anger.lua` now puts part of every fall back each frame for a character
  the hook speaks for, order 45, after the cravings' holds; rises untouched, nothing tracked for
  anyone else). Restless: the Itchy Feet want builds x2 and bites x2 (the effect lands with the wants
  suite in step 7); not with Homebody; does nothing with the Age Wants switch off. All three are 20s
  only (`DanTraits_AgeRules`). Icons in `make_icons.py` (a target, a steaming red face, a boot).
- **Vitality's own Smoker** (`DanTraits:smoker`, -5; Age 2.0 step 1, 2026-10-31, `DanTraits_Smoker.lua`;
  `tests/test_smoker.lua`). The nicotine system (habit meter, withdrawal, lungs, the cough, the Strain
  rows, Straight Edge's exclusion) now hangs off a trait of the mod's own instead of a re-costed
  vanilla Smoker. The craving is the file's: it owns the NICOTINE_WITHDRAWAL rise (`NIC_RISE_H` 3 h
  to full at pace 1, scaled by the habit as before: half pace for a Smoker taken at creation), clears
  the stat when a Smoker smokes (a whole cigarette all of it, a drag its share, and the game's
  smoke clock with it), and adds nothing else: the game's Stress moodle reads the withdrawal stat
  on top of stress for everyone (`Stats.getNicotineStress`), so the craving already shows and
  counts as stress, as it did for vanilla's Smoker (a pre-release review took off the stress and
  unhappiness the file had added on top). A vanilla Smoker the sandbox option shows never gains
  this mod's Smoker on top. The game still sees a non-smoker when they smoke and adds its nausea; that
  is taken straight back off, by tolerance, as a regular smoker's always was. The lungs a Smoker
  taken at creation starts with follow the age band (`LUNG_START_BAND`: 20s 0.05, 30s 0.15, 40s
  0.33, 50s 0.55; 0.35 with Age off). Vanilla's Smoker is hidden on the creation screen unless the
  new sandbox option **Show Vanilla Smoker** (`SmokerVanillaShown`, off) shows it, tagged
  "vanilla" on its row; the two exclude each other, and a vanilla Smoker is then a plain vanilla
  smoker to the mod. A save from before: a character with vanilla Smoker and the mod's smoker data
  (the habit meter, or the craving stat above zero) is converted once on load, vanilla off and ours
  on, with a notice (`UI_DanTraits_SmokerConverted`, `d.nicConverted`); one with vanilla Smoker
  and no data is left alone. The Smoker row of the age price table (the 20s gave one fewer) is gone
  with the trait key.

- **A Guide tab in the character window** (2026-10-30, `DanTraits_Guide.lua`, pages in
  `DanTraits_GuideData.lua`; `tests/test_guide.lua`). An in-game overview of every system and
  how they fit together, for everyone: fourteen pages (how it fits together, Vitality, sleep and
  home, burnout, blood and wounds, knocks and sun, medication, cooking, fitness, laundry,
  reading, the conditions at a glance, age, the companion mods) and What's New last. Left the
  page list, right the page as rich text; a page shows `media/ui/Guide/<id>.png` above its text
  when the file exists (drawn to fit the text column, at most 460 px wide, any aspect). The tab keeps the window modest: the page list as wide as its longest title, a text column of at least 260 px, 340 px tall (vanilla pixels, which Neat Rocco scales with its font factor like every other tab), and it nudges the window back on screen if it would hang off the edge, Neat Rocco's close button with it. Overviews and need-to-know only, in
  plain English (the data file is not translated; the tab name and buttons are). The old field
  guide (removed 2026-10-18 as bloated) is not revived: this is the two-paragraph version.
  Neat Rocco's tab bar gets a book icon. `DanTraits_OpenGuide(playerNum, pageId)` opens it.
- **What's New, once per update** (2026-10-30, `DanTraits_WhatsNew.lua`). The first game loaded
  after the mod's version changed (`getModInfoByID("DanTraits"):getModVersion()`) shows a window
  with the headline changes (`DanTraits_GuideData.whatsNew`), Open the guide and Close, and a
  "Don't show these again after an update" tick box. Closing it any way remembers the version in
  `~/Zomboid/Lua/DanTraits_whatsnew.txt`, so it is once per install, not per character or save;
  the tick box writes "never". Player 0 only, three seconds after the game starts.

- **Dynamic Traits and Expanded Moodles** (`DynamicTraits`, reported by chuchu on Steam; written
  2026-10-09, brought into master 2026-10-29): a compatibility adapter, `DanTraits_DTEM.lua`, that
  does nothing without DTEM. DTEM's Build 42 build re-declares the vanilla traits at boot, which
  threw away the six definitions this mod's script used to override; until Age 2.0 (2026-10-31) the
  adapter put them back. The script overrides no vanilla trait now (the price changes are flat
  deltas, `DanTraits_VanillaPrices.lua`, which apply whatever DTEM does to a definition), so that
  job is gone. DTEM's Alcoholic, Addicted to Caffeine, Asthmatic and Brittle Knees are hidden on the
  creation screen (`DanTraits_HideAtCreation` in core, read by the creation filter in
  `client/DanTraits_Client.lua`; ours stand in). When DTEM gives a character its Alcoholic or
  Addicted to Caffeine in play, ours takes its place within a minute, with a halo, and DTEM's
  counter starts over; when DTEM takes its own away, ours stays. One log line at boot says what
  was done. The findings (which DTEM folder a 42.21 game loads, how its traits are keyed, what its
  re-declaration does) are in `docs/dynamic-traits.md`.
  Not yet seen in the game.
- **Newbie Gains** (+2, 2026-10-29, `DanTraits:newbiegains`, `DanTraits_Fitness.lua`). Every
  Strength and Fitness gain x1.3 (`TR.ngXp`) in `onFitnessAddXP`, after the `fitnessXpAll` hook and
  before `FIT_XP_CAP`, so it counts under the x2 cap. Each skill's level the first minute the
  character is seen is kept in `d.ftNewbie`; the bonus holds until the skill is `TR.ngLevels` (3)
  above it, 10 at most, then a notice once per skill (`UI_DanTraits_FitNewbieOver_<perk>`). The
  fitness window's status line shows the levels to go (`DanTraits_FitNewbieLeft`). Exclusive with
  Athletic, Fit, Strong and Stout (one way, as MS) and with five positive fitness traits (both
  ways: Well Conditioned, Weightlifter, Regimented, Gym Regular, Endorphin Junkie; Natural Runner allowed).
  Icon `trait_newbiegains.png` (a light dumbbell under a green arrow, `make_icons.py`). Does nothing
  with `FitnessEnabled` off.
- **Wounded** (-10, 2026-10-30, `DanTraits:wounded`, `DanTraits_Wounded.lua`; `tests/test_wounded.lua`).
  A start to nurse your way out of, A Really Bad Day's sibling: on creation (once, `d.wdApplied`,
  hours survived 0) the left upper arm is fractured (`setFractureTime` 70 to 84, the top of
  Brittle's range: about a fortnight even splinted; the left so a one-handed weapon still works)
  and four wounds are placed on four different parts, never the fractured arm: one deep wound on a
  forearm, the right upper arm or a lower leg (`generateDeepWound`), one cut and two scratches
  anywhere (`setCut(true, false)`, `setScratched(true, false)`: the second argument is the game's
  Knox roll, off). One `Base.Bandage` in the inventory, a notice (`UI_DanTraits_WoundedWake`).
  Exclusive with Hemophilia (both ways); stacks with A Really Bad Day. Console `wounded` replays
  the opening. Icon `trait_wounded.png` (a bone broken through, bleeding).
- **Robbed** (-10, 2026-10-30, `DanTraits:robbed`, `DanTraits_Robbed.lua`; `tests/test_robbed.lua`).
  Robbed, shot and left for dead. A player-ready step at order 35 (`DanTraits_OnPlayerReady`,
  before the starting kits at 40, so the Starting Medication kit survives; once, `d.rbApplied`,
  hours survived 0): a deep wound on an arm, a leg or the torso with the bullet left in
  (`setHaveBullet(true, 0)`: it bleeds at the deep-wound rate x0.35 through a bandage until
  tweezers and stitches), a ripped-sheet bandage already on it with 1.5 life
  (`setBandaged(true, 1.5, false, "Base.RippedSheets")`; WoundCare soaks it in a few minutes,
  spent it still halves the bleed: pale in about 20 minutes, shock about 50, dead about an hour
  if nothing is done), worn clothes removed from the inventory and the inventory cleared, a notice
  (`UI_DanTraits_RobbedWake`). The house: at OnGameStart (once, `d.rbHouseDone`) the building
  the player stands in (`getBuildingDef` rectangle, kept as `d.rbHouse`) has every container on
  every floor emptied (`removeAllItems`, `setExplored(true)`), except fridge, freezer, stove,
  microwave and oven; a square counts only in a room whose building definition starts where the
  house's does (x2/y2 are one past the last tile; a row house's party wall). `OnFillContainer`
  empties a container the game fills later inside the house, for 48 hours. Exclusive with
  A Really Bad Day and Hemophilia (both ways). Console `robbed [house]`. Icon `trait_robbed.png`
  (the pistol, still smoking).
- **Hunted** (-8, 2026-10-30, `DanTraits:hunted`, `DanTraits_Hunted.lua`, minute order 60,
  `DisabledInMultiplayer`; `tests/test_hunted.lua`). They followed you here. Creation remembers the
  house (`d.htHome`, a notice). At 2.75 hours survived, two groups of 22 and 23 are created at the
  farthest loaded distance along two bearings 40 degrees apart (200, 175, ..., 50, 40 tiles; the
  game keeps about 50 tiles around the player loaded, IsoChunkMap 13 chunks of 8, so in practice
  50 to 65: beyond sight, a quarter of an hour's shamble) and pathed to the house
  (`createHordeFromTo`), with a notice; nothing loaded, the minute is retried, up to 30. For four
  hours after, a world sound at the house (`addSound`, radius 120) every ten minutes. At four
  hours the game's own helicopter (`testHelicopter`). At 06:00 on the first three mornings once
  the horde is loose (the game counts a night survived at 07:00, so morning n is `getNightsSurvived`
  n - 1), 15 zombies at the farthest loaded distance (150 down to 40) pathed to the player's
  position, with a notice. Everything once, in mod data. Does nothing on a client or server.
  Console `hunted [now|dawn|heli]`. Icon `trait_hunted.png` (a reticle). Guide, What's New and the
  conditions page name all three; the description's trait list has a "Crippled starts" line.
- **Strain** (2026-10-24, `DanTraits_Strain.lua` at minute order 45 plus the frame system
  `StrainKnock`, `ISStrainBreakdownAction`; design and tuning in `plans/strain.md` and
  `plans/strain_sim.py`; sandbox `StrainEnabled`, `StrainGain`, `StrainEase`, `StrainXpFloor`,
  `StrainEarlyDays`, `StrainEarlyRate`, `StrainBreakdown`). A slow 0-100 tank (`d.strain`) for everyone. Fills: a
  kill `0.1 x (1 + k/100)`, k the kills since the last night's sleep (`OnZombieDead`,
  `getAttackedBy`; from a vehicle a third, cost and count), a minute with panic over 40 `0.1`, a
  new scratch / laceration / deep wound `1 / 2 / 3` (a per-part scan each minute, so NPC mods'
  wounds count too), knocked down `1.5`, a bite `50`, overall health under 25 `50` once a day,
  an hour of full fever `0.25`, sepsis `0.5`, full food sickness `0.15`, full pain `0.15`, an
  Alcoholic sober `0.15 / 0.3 / 0.5` an hour by stage, a Smoker `0.1` an hour at full
  withdrawal, a hangover starting `2`. Drains: an hour awake two hours after the last fight
  `0.375` (anywhere), a night `4` in a bed or `2` rough x Vitality's quality (the `nightScored`
  hook; naps nothing; with Vitality off a sleep of 3 hours+ counts by its length), comforts
  `DanTraits_StrainComfort` once a day in full, the second half, then nothing, the same one
  within half an hour ignored, x1.5 at home (x2 Homebody), the fourth different one in a day
  makes the day's x1.25: a wash (`ISWashYourself`) or Take A Bath And Shower's bath `2`, into
  fresh clothes (Laundry's moodle going fresh) `2`, a Good Meal by tier `2 / 3 / 4`, an hour of
  reading `2`, Pumped starting `2`; Drunk 2+ `2` an hour, Drunk 1 `0.75`, up to `8` a day; a
  cigarette `0.75`, up to `3`; an Alcoholic's drink and a Smoker's cigarette a quarter. A fever
  halves calm hours and sleep. The first week x0.5 (`StrainEarlyDays` 7, `StrainEarlyRate` 50%); Desensitized x0.6 on combat strain.
  Tiers: At Ease (under 10), Frayed (25), Worn Down (50, unhappiness floor 15), Burnt Out (75,
  30), Breaking Point (100). Experience (`Events.AddXP`, taken back through
  `DanTraits_AgeXpAdjust`, Age's own top-ups skipped): weapon skills, Aiming, Reloading,
  Strength and Fitness x1.1 at ease, x1 to 25, x0.75 at 50, x0.4 at 75, x0.15 at 100 (never
  under `StrainXpFloor`); other skills half the penalty, only over 50. Breaking Point: strain
  holds at 100 (nothing eases it) until ten minutes without a fight and no zombie within 12
  tiles, then `ISStrainBreakdownAction` (sit down, about 30 seconds, a line said, unhappiness
  floor 50) ends with strain at 60; walking or a zombie within 4 tiles stops it and it comes
  again. Moodle: Strain. Health panel: a Strain section (the tier and the last hour's way,
  never the number). Console: `strain`, `strain set <n>`, `strain kill [n]`,
  `strain comfort <kind>`. API: `DanTraits_StrainAdd`, `DanTraits_StrainEase`,
  `DanTraits_StrainComfort`, `DanTraits_StrainLevel`, `DanTraits_StrainTier`,
  `DanTraits_StrainXpMult`.
- **Four strain traits:** Level Headed (+8, strain gained x0.5), High Strung (-6, x1.5),
  Unwinds Easily (+4, every drain x1.5), Can't Switch Off (-4, every drain x0.67, the variety
  bonus needs five). Each pair mutually exclusive.
- **Adrenaline auto-injector** (2026-10-24, `DanTraits_Adrenaline.lua` at minute order 35,
  item `DanTraits.AdrenalineInjector`, one use, its own "Inject adrenaline" option through
  `ISVitalityPillAction`, 40 ticks). For anyone. The rush, 120 minutes: tiredness taken off and
  held there (`adHold`), endurance filled, endurance recovery x1.5, stress floor 0.3 (ramp 0.02),
  `swingDrop` +3%, Heart Condition strain x3 (`HC_ADRENALINE`, read through
  `DanTraits_AdrenalineRush`). The heart: chance `min(1, 0.25 x shots in the last 24 hours)`,
  rolled at the jab and landing 5 to 40 minutes in (`adAttackIn`) as Heart Condition's own
  attack, now `DanTraits_HeartAttack` for anyone (the week of recovery already ran without the
  trait). Beta blockers, by how built up: the tiredness taken off, the missing endurance given
  back and the risk all x(1 - 0.5 x built). The crash: what the shot took off is owed
  (`adDebt`); at the end of the rush it comes back over 30 minutes as `debt x 1.25 + 0.15`
  (capped at 1), then 6 hours Crashing (endurance recovery x0.5, unhappiness floor 20, a pain
  floor of 10, `swingDrop` +3% for the first hour), 4x as fast asleep. A shot during the crash
  owes again what had still to come back. Moodle: Adrenaline (good: Adrenaline Rush, Wearing Off
  in the last 20 minutes; bad: Crashing while it comes back and shakes, then Comedown). Loot:
  rare, likeliest in an ambulance (3) or a doctor's bag (1.5), 0.1 in a bathroom cabinet, 0.01
  in a handbag. Console: `adrenaline`, `adrenaline shot | crash | clear`. Tests: test_adrenaline.

- **Strain, phase 2: the links** (2026-10-25). `DanTraits_StrainFactor` = 1 + 4/3 x strain/100
  (x2 at Burnt Out) multiplies MDD's episode chance, Hallucinations' episode chance, Migraine's
  attack chance, MS's flare rate and Epilepsy's seizure rate. A Burnt Out ex-smoker gets the cue
  cravings (Smoker). A sensory overload starting adds 5 (Sensory). New `vitalityTarget` hook in
  Vitality: Burnt Out caps the target at 0.79 (under Thriving), At Ease adds 0.05. Panic over 40
  costs strain only with a zombie within 15 tiles. Comforts: Pumped x2 for Endorphin Junkie,
  fresh clothes x2 for Homemaker plus Line-Dried (the laundry moodle at -2) as its own comfort,
  a Good Meal a tier up for Keen Cook (`base:cook`, `base:cook2`), x0.5 for everything but a
  meal or Pumped during a depressive episode; a Nomad's home bonus is any bed slept in twice of
  the last seven nights (Home's place helpers, `d.stNomadNights`).

- **SpiffBoy compatibility** (2026-10-25, `DanTraits_SpiffBoy.lua`, minute order 44; does
  nothing unless SpiffBoy, Workshop 3825220364, is loaded: it installs at game start when
  `SpiffBoyHandheldWindow` exists). SpiffBoy turns vanilla's `Base.VideoGame` into a playable
  handheld; every real second it is on screen and powered, its `SpiffBoy.Mood.applySecond` takes
  0.04 boredom and 0.02 unhappiness off. `DanTraits_ScreenTime(player)` reads its window
  (`SpiffBoyHandheldWindow.forPlayer`): nil (none, put away, closing, switched off), `"screen"`
  (the boot logo, a crash, a frozen or missing game, no cartridge) or `"game"`.
  Old games: each cartridge keeps the game hours played on it (`d.sbPlayed[itemType] = { h, at }`,
  the 40 most played kept), 2 rested off a day it is not played; `applySecond` is wrapped to scale
  SpiffBoy's own two constants (put back after, so its PlayingEasesMood switch still decides) by
  the freshness: 1 up to 3 hours, falling linearly to 0.3 at 20. ADHD: x1.5 for the first 1.5
  hours ("A new game. Nothing else exists"), both spans halved. Put away (its own `putAway`, as a
  hit does: powered, it stays running in the pocket) on Vitality's collapse and pass-out (new
  `passingOut` hook in `DanTraits_Faint.lua`, so seizures, shock and knockouts too) and asleep.
  Strain: an hour of a game is a comfort, `game = 2` (`ST.GAME_MIN` 60, `d.stGameMin`; added to
  `plans/strain_sim.py`). Concussion: screen time heals at x0.5 (`CC_SCREEN_HEAL`), and at
  moderate or worse, or in the headache that comes back, adds 5 head pain (`CC_SCREEN_PAIN`), told
  once (`d.ccScreen`). Migraine: in an attack the screen is a room lit at least 0.6 and never a dark
  one (`MIG_SCREEN_LIT`; recovery x0.85 in a dim room), told once (`d.migScreen`). Five new notices.
  Tests: test_spiffboy.

- **Still Water bridge** (2026-10-25, `DanTraits_SpiffBoy.lua`). Still Water is the breathing
  cartridge of the new Vitality Cartridges mod (`VitalityCartridges/`, `plans/still-water.md`);
  its game keeps `self.vitality = { active, calm }` and `DanTraits_StillWaterCalm(player)` reads
  it off the window's running game (`w.runtime.game`): 0 unless a session of that cartridge is
  on screen. A game minute at calm c: stress `-0.004 c`, panic `-2 c`; Sensory drains x(1 + c)
  (`S.CALM_BREATHE` 2 in `calmOf`); Strain counts minutes at calm 0.6 or more toward a new comfort
  `breathe = 2` every 15 (`ST.BREATHE_MIN`, `d.stBreatheMin`; in `plans/strain_sim.py`), and
  Still Water no longer counts toward `game`. `DanTraits_ScreenTime` also returns the cartridge.
  Tests: test_spiffboy, test_sensory.

- **Four more cartridges bridged** (2026-10-25, `DanTraits_SpiffBoy.lua`,
  `plans/cartridges-batch-2.md`). `gameOf(player, item)` reads a cartridge's `vitality` table
  while its game runs, shown or in the pocket, and the minute runs before the asleep put-away so
  pocket games keep going through sleep. **Steady**: `vitality.tremor` = 1 - product(1 - each) of
  intoxication x0.8, withdrawal shakes 0.7, a diabetic low, an MS flare 0.5, panic x0.5, an
  adrenaline rush 0.4, caffeine withdrawal x0.3 (Steady Hands x0.5 unless shakes or a low);
  `vitality.slow` the same of concussion, intoxication x0.6, tiredness x0.5, a hangover x0.4,
  sumatriptan's day after 0.3 (`DanTraits_SteadyTremor`, `DanTraits_SteadySlow`). **Spiffo
  Walk**: tiles walked on foot x1.5 a minute while it runs (`d.cwSteps`; none in a vehicle or over
  60 tiles a minute), the day; its `goalMet` (read before the new day is written) is the Strain
  comfort `walk` once a day (`d.cwGoalDay`). **First Aid Quiz**: a new round of 8+, once a game day,
  First Aid 20 experience under level 3 (`d.fqDay`). **Spiffo Pup**: `vitality.hours`; a new care
  action is the Strain comfort `pet`; `DanTraits_PupCare` (care 0.5+ seen in the last 24 hours)
  takes 8 off MDD's floor (`MDD_RELIEF_PET`); running away +15 unhappiness, once (`d.ppGone`).
  Counts already taken are kept in the game's own table (`dtRounds`, `dtCared`). Comforts `walk`
  and `pet` (2 each) also in `plans/strain_sim.py`. Three new notices. Tests: test_spiffboy.
- **Notes tab in the character window** (2026-10-26, `client/DanTraits_Notes.lua`): what the
  character has worked out about themselves, out of the health panel. Added in
  `ISCharacterInfoWindow:createChildren` (`DanTraits_Wrap`, tag `notes-tab`) after vanilla's five,
  only for a character with Migraines or Sensory Issues. Sections (`NOTES_SECTIONS`, a header and
  lines each): **Migraine triggers**, each strong trigger worked out (caught twice, `MIG_LEARN`)
  in orange in `MIG_PERSONAL` order and how many of the three are left, or before the first "None
  worked out yet" and how one gives itself away (`DanTraits_MigraineTriggerSummary`,
  `DanTraits_NotesMigraineLines`); **Food**, Sensory Issues' groups (`DanTraits_NotesFoodLines`,
  was the health panel's Food section). The view sizes the window as vanilla's protection tab does
  and passes the shoulder buttons on. Neat Rocco gives every mod tab the same spanner icon, set
  after the window's build; ours gets `Item_Notebook` a frame later (`tabButtons`/`subPanels`
  matched by view). Both trait descriptions point at the tab. Tests: test_notes, test_migraine 8b,
  test_sensory 12b.

- **Wound Expansion compatibility** (2026-10-31, asked for on the Workshop page; `DanTraits_WoundExpansion.lua`,
  a `dressingWear` hook in `DanTraits_WoundCare.lua`, sandbox option **Wound Expansion Compatibility**
  (`WoundExpansionCompat`, on); `tests/test_woundexpansion.lua`). Read at Wound Expansion 1.1.3; nothing
  happens without it. Where both mods model the same thing this mod's version runs and theirs stands down,
  each only while the system here that takes it over is on: its Concussion (ConcussionEnabled), its Reopened
  and PoorlyStitched (WoundCareEnabled), its SepticFever (InfectionEnabled) go into its own OFF set (its
  minute sweep removes them and refuses new ones; its allow<Id> switches are respected, the set is only added
  to); with InfectionEnabled its necrosis-from-infection line is put above this mod's 0..10 levels (necrosis
  from a tourniquet or severe frostbite is still its own), its infection roll base is put out of reach (its
  flag only ever flickered against this mod's clearing; its Inflamed warning still builds on a dirty or
  debris wound and clears when cleaned), and its sickness minute (`WE.Effects.onMinute`) is replaced by the
  same arithmetic without the infected-wound term (low health, necrosis, maggots and septic fever still count
  as its own). Its reader starts its OFF set over at OnGameStart and OnServerStarted, so the settings are
  applied there, a frame later, and at the top of its own minute (the replaced function), which also covers a
  dedicated server. Joined up both ways: its Dirty condition zeroes a bandage's life and Torn Bandage halves
  it, which wound care here used to put back every minute (a notice a minute from each side); the new
  `dressingWear` hook hands wound care the life to accept (0 under a filthy wound, the halved life after a
  tear; vanilla's own drain is still undone). Its dirt scales the infection hazard here (Filthy x3, rinsed with
  water alone x1.5, debris of its own x2; glass and bullets were already counted as lodged). Its iodine holds
  the part's alcohol level up for a day, which infection here reads as a day's cleaning. Its blood bag
  (`WE_ApplyItemAction`, kind "transfusion") restores health as its own and, with Blood Loss on, puts 0.1 of
  blood volume and red cells back. Its tourniquet and hemostatic gauze act on bleeding time, which is what
  blood loss here reads, so they work as they are; an avulsion's bleeding time of 20 bleeds fast here as it
  would in vanilla; its internal bleeding drains health, not blood, and is left to it. Everything else of its
  own is left alone. Not yet play-tested with it loaded.

### Changed

- **The frame path, lighter** (2026-10-31, from a Workshop performance report; `DanTraits.lua`,
  `DanTraits_Util.lua`, `DanTraits_Concussion.lua`, and the frame systems of Blood, Wound Care, Smoker,
  Dependent, Strain and Alcohol). The game's profiler put the mod's `OnPlayerUpdate` handler (core's
  frame driver and the frame systems it runs; the profiler credits it to `DanTraits_Attrib.lua`, the
  file that wraps every handler for the dashboard) at about 0.17 ms a frame standing still, the most
  of any mod loaded. Each frame it asked the game after the same dozen traits (the Age band alone up
  to four lookups, twice a frame), built a guard tag string for each of the twenty-odd systems and
  hooks it ran, made a closure for every guarded game call, read each stat's maximum afresh and looked
  the head's body part up again. Now: trait answers are kept per player while the frame driver runs,
  refreshed at every minute tick and whenever the mod itself sets a trait (`DanTraits_SetTrait`,
  `DanTraits_TraitsChanged`; a trait another mod gives mid-minute reaches the frame systems at most a
  game minute late, and everything outside the frame driver still asks the game); the guard tags are
  built once at registration (`DanTraits_Every`, `DanTraits_RunHooks`); the movement snapshot and the
  other per-frame game calls are guarded without closures; a stat's maximum is read once
  (`DanTraits_StatMax`); Concussion keeps the head part and reads the clock only in a car or with a
  crash pending; Smoker's and the Alcoholic's irritability holds, and Blood's and Wound Care's frames,
  skip the game calls they did not need. The systems themselves behave as before; the 109 offline
  tests pass unchanged. The head of `DanTraits_Attrib.lua` now says why the profiler shows the whole
  mod under that file. Not re-profiled in the game yet.
- **Age 2.0: the bands** (step 2, 2026-10-31; `DanTraits_Age.lua`, `media/scripts/DanTraits.txt`;
  `tests/test_age.lua`, `test_agetraits.lua`, `test_client.lua`, `test_xpstack.lua`). After a long
  play-test: the 40s felt like the best pick, so In Their 40s costs 0 (was -2, gave 2); the 20s were
  too generous, so In Their 20s costs 5 (was 6) and **starts barely trained**: two levels off the
  profession's main skill and one off each of its other skills (`AGE[20].levels` -2, `side` -1; never
  under 0; the Unemployed have nothing to lose), shown greyed on the creation screen's Major Skills
  list as "(-2 age)". The profession's XP rate (its XPBoostMap) is never touched, so a 20s Carpenter
  at Carpentry 1 still trains it at +125%. In exchange the 20s **learn faster across the board**:
  every skill x1.15 (new `learn` row), under level 3 x1.3 (`learn3`, was 1.2), the weapon skills,
  Aiming and Reloading x1.15 (new `combat` row; Burnout's parent-based check when it is loaded, else
  the vanilla list), Fitness and Strength x1.5 as before; the factors multiply, so a fresh weapon
  skill trains at x1.72 until level 3. **Green is retired** (`DanTraits_RETIRED`: the band takes the
  levels itself; a save with it has the trait taken off and nothing put back; `DanTraits_AgeLevels`
  loses its `green` argument). Sandbox **Profession Levels (20s)** now runs -3..5 and defaults to -2
  (negative takes levels); a save made under the old default keeps its stored 0 until changed. Every
  Age trait at cost 0 (the 30s, now the 40s too) is put into the positive list by hand on both the
  vanilla screen and This Is Your Life's.
- **Age 2.0: the head rows** (step 3, 2026-10-31; `DanTraits_Age.lua` and the readers;
  `tests/test_headrows.lua`). The body forgives, the head does not: six new band values, the 20s
  only, each a hook the systems read. Panic builds x1.15 (`panic`, the `panicRise` pipeline; Seen It
  All's 50s x0.8 is the mirror). The smoking and drinking habit meters build x1.3 and their daily caps
  stretch with them (`habit`, new `habitGain` hook in `DanTraits_Smoker.lua` and
  `DanTraits_Dependent.lua`). Cravings come sooner (`craving` 1.25, new `cravingOnset` hook): a
  Smoker's withdrawal builds x1.25, an Alcoholic's dry hours to craving, shakes and delirium are
  divided (24/48/72 become 19.2/38.4/57.6 at an empty meter), a Caffeine Dependent's onset falls
  from 12 dry hours to 9.6 (`DanTraits_Caffeine.lua`, `withdrawal(hours, onset)`). The irritability
  a craving holds is x1.25 (`anger`, new `angerFloor` hook on the Smoker and Dependent floors, capped
  at 1; vanilla never raises ANGER, so a floor hook rather than a stat pipeline). Spiraling's episode
  chance x1.3 (`episode`, new `mddEpisode` hook; the chance is now `DanTraits_MddEpisodeChance`) and
  Schizophrenia's x1.25 (`schizo`, new `schizoChance` hook on `DanTraits_SchizoChance`). With the
  habits harsher young, the Dependent 20s price row (a point fewer) goes the way the Smoker row did.
- **Age 2.0: one rules table** (step 4, 2026-10-31; `DanTraits_AgeRules.lua`; `tests/test_age.lua`,
  `test_agetraits.lua`, `test_client.lua`). The three ways age gated traits (the script's exclusion of
  Arthritis against In Their 20s, the age-only table `DanTraits_AgeOnly`, the price table
  `AGE_PRICE`) are one table, `DanTraits_AgeRules`: a row per trait with the bands that may take it
  (`only`) and its extra per band (`price`), keyed by registry key or vanilla id.
  `DanTraits_AgeRuleFor(kind)` resolves a creation-screen type, a key or an id; `DanTraits_AgeOnly`
  and `DanTraits_AgePrices()` are built from it for the readers that remain. New 20s lock-outs, as
  the user ticked: **Arthritis** (the script exclusion, now a row), **Brittle**, **Type 2 Diabetes**
  (its +1 price row is gone) and vanilla **Hard of Hearing**; Heart Condition, MS, Asthma,
  Hemophilia and Anaemic stay priced, not locked out; the 50s are locked out of nothing. The
  creation screen hides what the chosen band cannot take and takes it back off when the age changes,
  on the vanilla screen and This Is Your Life's alike, and each gated trait's description gets an
  "Age: 40s, 50s" line at boot (`UI_DanTraits_AgeOnlyLine`).
- **Vanilla traits left alone** (Age 2.0 step 1, 2026-10-31; `DanTraits_VanillaPrices.lua`,
  `tests/test_vanillaprices.lua`). `media/scripts/DanTraits.txt` no longer redefines any vanilla
  trait: the seven whole-block overrides (Cat's Eyes 3 to 1, Fear of Blood -5 to -6, Smoker -3 to
  -5, Iron Gut 2 to 4, Resilient 4 to 10, Keen Cook 3 to 4 with +1 Short Blade and the recipe list
  copied, Blacksmith Knowledge 6 to 7 with +1 Short Blunt and 80-odd recipes copied) are gone, so
  another mod can rewrite a vanilla trait without breaking this one and a field a game update adds
  is never lost. The price changes are flat deltas (`DanTraits_PriceDelta`: Fear of Blood -1, Iron
  Gut +2, Resilient +6, Keen Cook +1, Blacksmith +1, Cat's Eyes -2; the game's sign) drawn beside the
  trait's own cost on the creation screen ("+6 Vitality", `UI_DanTraits_PriceDelta`) and taken off
  Points to Spend with the age surcharge (`DanTraits_TraitExtra`; `DanTraits_Client.lua`,
  `DanTraits_TIYL.lua`), with or without an age chosen. The reason is appended to each trait's
  description at boot (`CharacterTraitDefinition:setDescription`, once; "Vitality: +6, a chance to
  beat the Knox infection"), which also replaces the vanilla description keys the translation files
  overrode (Cat's Eyes, Smoker, Fear of Blood, Iron Gut, Resilient, Outdoorsman: removed from EN and
  RU; Outdoorsman gets a sunburn line with no price). Keen Cook's +1 Short Blade and Blacksmith
  Knowledge's +1 Short Blunt are given at spawn through Age's level code (`DanTraits_AddLevels`,
  `d.vanLevelsApplied`, new characters only) and shown on the Major Skills list as "(+1 trait)"
  (`UI_DanTraits_TraitLevels`). The Dynamic Traits adapter's re-apply of the six overrides goes with
  them (`DanTraits_DTEM.lua`; `tests/check_dtem_overrides.py` deleted): DTEM may re-price those
  traits as it likes, the deltas apply on top.
- **The fold-in traits carry their own effects** (2026-10-31). Steady Hands, Fast Recovery and
  Deep Sleeper no longer grant Dexterous, Fast Healer and Wakeful (`DanTraits_GrantFoldIn` retired).
  Steady Hands halves the inventory transfer, drop, pick-up and grab actions itself
  (`SH_TRANSFER` 0.5 on each action's `adjustMaxTime`, which `ISBaseTimedAction:create` runs once:
  `ISInventoryTransferAction`, `ISDropWorldItemAction`, `ISDropVehicleItemAction`,
  `ISPickUpGroundCoverItem`, `ISGrabItemAction`; the same x0.5 vanilla's Lua gives Dexterous; not
  doubled for a character who somehow has both; the rest of a multi-item drag, which the transfer
  action merges into its `queueList` with `new()`'s time, is halved as it is merged, after
  `checkQueueList`). Fast Recovery closes scratches and cuts half as fast
  again and heals an unstitched deep wound the same (`FR_HEAL` 1.5: the new `healPace` hook on Age's
  wound-clock pacing, and `woundHeal`; vanilla's Fast Healer is Java with no published number, so
  this stands in for "recovers quickly from injuries"). Deep Sleeper tires x0.7 awake (`DS_FATIGUE`,
  vanilla Wakeful's figure, through a new `fatigueRise` stat delta hook on FATIGUE; Vitality's
  sleep-debt tiredness is remembered so it is not scaled) and Vitality's five-hour night is a full
  one for it (`DanTraits_VitalitySleepNeed`); Wakeful is offered on the creation screen again and
  Deep Sleeper excludes it in the script (with Sleepyhead and Restless Sleeper). A character the old
  version granted the twin to has it taken off once, the first time this version sees them
  (`DanTraits_UngrantFoldIn`: the flag says the mod gave it, so only what the mod added comes off).
- **The Knox roll belongs to a Resilient chosen at creation** (2026-10-31, `DanTraits_Knox.lua`).
  The flag is read once, the first time the character is seen (`d.knoxResilient`; an older save
  counts what it holds then), so a Resilient another mod hands out in play (Dynamic Traits gives it
  for a fit body) brings no roll, and one taken off in play keeps it.
- **Handy's skill list is read from its definition** (2026-10-31, `DanTraits_Age.lua`,
  `DanTraits_AgeHandyPerks`): the 20s' "Handy's levels come off, the skills train faster" rule
  (`handyAll` in the band table) follows whatever Handy boosts, so a mod that changes Handy is
  followed; the four vanilla names are the fallback when the definition cannot be read.

- **The review's refactors** (2026-10-29/30, `plans/review-2026-10-29.md` section C; behaviour
  unchanged, every suite green). Util gained the helpers twenty files had copied:
  `DanTraits_WorldHours`, `DanTraits_DayIndex` (midnight to midnight) and `DanTraits_WorldDay`
  (floor of the hours), `DanTraits_IsTipsy`, `DanTraits_InList`, `DanTraits_Is` (pcall'd
  instanceof), `DanTraits_QueueHead`, `DanTraits_PartPainAtLeast` / `DanTraits_PartStiffAtLeast`,
  `DanTraits_PainSnapshot` / `DanTraits_PainKeepShare` (the pill pair Migraine and Hangover
  shared), and `DanTraits_MoodleLevel` standing in for every `getMoodleLevel(X) or 0`;
  `DanTraits_ClientUtil.lua` holds `DanTraits_GreyOut` and `DanTraits_ActualItems` for the
  client menus. Diabetes's 61 constants are one `DIA` table (the 52-upvalue warning is gone).
  Core: one ordered "player ready" list (`DanTraits_OnPlayerReady`) replaces the four
  OnCreatePlayer handlers and the per-file creates, and on game start it runs for every local
  player, so the starting grants reach split-screen player 2; one per-frame movement snapshot
  (`DanTraits_Frame`) replaces the per-body-part getter calls in Heart, Blood, WoundCare,
  Concussion and Diabetes. Base Unloader: `S.identify` is the one place keys are built,
  `S.nameOf` is a pure getter (the write-back is the scan's), the run's `nextStop` uses
  `BU.deliveryOrder`, the tag edits live in Core and the menus share one builder. Vitality
  Challenges: `VC.paperMap`, `VC.weaponsFor`, `VC.used`, `VC.hour` / `VC.worldHours` shared;
  The Last Broadcast silences every station the game lists (modded ones too) instead of a fixed
  list of eighteen; the play-test scaffolding is `VitalityChallenges_Dev.lua`. Vitality
  Cartridges: `Common.lua` for what the five games repeated. Tools: `deploy.py --mod NAME` with
  the old flags as aliases; `check_api.py` knows radio channels, vehicles, rooms and map symbols;
  new `check_wraps.py` (every wrapped vanilla method exists in the installed game) and
  `check_drivers.py` (the clock-order comment matches the registrations), both run by
  `run_tests.py`.
- **Experience factors multiply, and a penalty never takes more than the gain** (2026-10-29,
  review; `DanTraits.lua` `DanTraits_XpFactor`, used by Age, AgeTraits, Fitness, Strain and
  ADHD; `tests/test_xpstack.lua`). The five `Events.AddXP` handlers each added or took back
  their share of the original amount through Age's quiet adjust, so the shares summed: a 50s
  character (x0.8) at Breaking Point (x0.15) gaining 10 Strength had 2 taken by Age and 8.5 by
  Burnout, a net loss of half a point on a gain, and the Overtrained and Sore cuts could drain
  a level already earned. Core now opens one record per event and each handler multiplies its
  factor into it, applying only the difference, so 0.8 x 0.15 is 0.12 of the gain (never under
  the level held, as before) and the x2 training cap and the Burnout floor mean what they say.
  Vitality's Thriving is still a loud addition of its own, which the others see and multiply
  (20s + Quick Study + Thriving on Fitness: 3.15x, was 2.85x; 20s + Quick Study on a new skill:
  1.68x, was 1.6x). The game's event for the quiet adjust itself is ignored, and a loud addition
  inside an event keeps the outer record one deep.
- **Split-screen players get the events, not only the clocks** (2026-10-29, review;
  `DanTraits_IsLocalPlayer` in Util). Blood's refund of vanilla's bleed damage, Concussion's
  head hits, falls and swings, Brittle's hits and impacts, Heart's weakened swing, Tinnitus's
  shots, Anger's local check, WoundCare's swing strain and the A-Life and Bandits hit relay all
  compared the character with `getSpecificPlayer(0)`; player 2 in split-screen had the blood
  drained by our model and vanilla's health loss on top. They accept any local slot now. WoundCare's
  "how the legs moved this minute" was one flag for everyone; it is per character (`wcMovedNow`).
- **Newbie Gains keeps the starting level from the minute only** (2026-10-29, review;
  `DanTraits_Fitness.lua` `newbieMinute`). The first caller used to write it, the experience
  path included, which fires after the game has added: a gain crossing a level before the first
  minute would have set the start a level high, and a failed read would have written 0 for good.
  Until the minute has kept it the bonus is 0 and the window shows nothing.
- **Base Unloader: stacked containers have keys of their own** (2026-10-29, review;
  `BU.key` / `BU.parseKey`, `S.ordinalOf` in Scan). Three crates on one square all keyed as
  `x,y,z:crate:0`, so rules, tags, Off limits, names and the run's deliveries landed on
  whichever won the map, and a saved name was written onto all three. The second and third
  object of a kind on a square now carry `#1` / `#2`; keys saved before parse as the first.
  Also from the review: the freezer stage knows a modded fridge or freezer by its name, as the
  dry-goods exclusion already did; Suggest probes with the item's weight, so a full container
  is not suggested; groups split spoiled food from fresh (the label said "Fridge" while the
  rotten half went to the bin).

- **Strain is Burnout to players; hardening and distance** (2026-10-27, from Workshop
  comments; `plans/strain.md` "Burnout, hardening and distance"). The game has a muscle strain
  of its own, so every player-facing string says Burnout (sandbox labels, trait descriptions,
  the health panel header, README, Steam notes); code, sandbox keys and mod data keep
  `strain`. **Hardened:** combat strain x (1 - 0.4 x kills/2000) x (1 - 0.2 x days/90), each
  capped, lifetime kills from `getZombieKills`, days from `getHoursSurvived`
  (`DanTraits_StrainHardening`, `ST.HARDEN_*`); the health panel shows "Hardened: N% less" from
  5%. **Distance:** a kill counts in full within 3 tiles, down to 0.4 at 12+, cost and count
  (`DanTraits_StrainDistanceShare`, `ST.NEAR_TILES` / `FAR_TILES` / `FAR_SHARE`, read with
  `zombie:DistTo`). `plans/strain_sim.py` models both and has a three-month table.

- **Fabric protector lasts longer and keeps clothes fresh** (2026-10-27,
  `DanTraits_LaundryGear.lua`, `DanTraits_Laundry.lua` `L.sweat`). `PROTECT_PER_WASH` 0.34 -> 0.2
  (five washes), `PROTECT_WEAR` 0.02 -> 0.005 a hit minute (about 200 minutes of fighting); new
  `PROTECT_ODOUR` 0.5: a protected garment gathers odour at half the rate while it holds
  (stacks with a dryer sheet to a quarter; only with `LaundryPoncho` on). Fabric wax the same.
  Tooltips, item script note, sandbox tooltip, README. Tests: test_laundry 14.
- **The health panel is shorter** (2026-10-26, `DanTraits_HealthPanel.lua`). Blood and Strain
  are one status each, so the header and the first line share a row and any more sit under the
  first (`UI_DanTraits_health_Inline`); Daily Medication is a list of drugs and keeps its header
  row, lines in 8 px. Blood is left out while there is nothing to tell (tier 0, not bleeding, not
  weak, volume and red cells within `HP_BLOOD_FULL`), Strain under Frayed unless rising. The
  migraine triggers and safe foods moved to the Notes tab. Tests: test_healthpanel 12, 13.
- **Daily Medication has a window of its own** (2026-10-28, `DanTraits_HealthPanel.lua`). The
  section is off the health panel; a pill bottle button beside Fitness (the inventory's
  `Item_PillsBetablocker` icon inset 3 px in a square of Fitness's height, "Medication" as its
  tooltip, the label on the button if the icon is missing; made the first time the panel is
  drawn, since the panel is built before the file wraps it; follows Fitness's row each frame, and
  sits beside Neat Rocco's square `_neatFitnessBtn` when that mod hides vanilla's 100 px button;
  its right edge goes into `tabtotalwidth` so vanilla's `update()` sizes the panel to hold it,
  which the first build missed and was clipped) toggles `DanTraitsMedWindow`, an
  `ISCollapsableWindow` titled Daily Medication that lists each scheduled drug's name in white with
  when it was last taken and when the next is due under it (grey not taken, green covered, orange
  due, red worn off), sized to its lines each frame (`HP_MED_MIN_W` 220, `HP_MED_PAD` 10), one per
  player (`DanTraitsMedWindow.instances`), closed by the X or a second press. It opens to the
  panel's right, or its left when the right would be off screen. The button is on your own panel
  only (never a patient's or the debug view), whatever the schedule, so it can be found: with no
  drug to take the window says "No daily medication to take" (the first build hid the button
  then; a tester with no daily drug saw nothing). `DanTraits_HealthMedLines` entries gain `name`
  and `detail` beside the combined text.
  New keys `UI_DanTraits_health_MedButton`, `MedNone`. Tests: test_healthpanel 11 (rewritten), 12.

- **Everyday activity is light training** (2026-10-26, from a Workshop comment: a looting trip
  and five kills left arms, core and legs Overworked). Jogging, moving with a Heavy Load and
  hard work (`dtjog`, `dtcarry`, `dtwork`) load the muscles a quarter as much as before
  (`EVERYDAY.load` 0.25), never past the Overworked line (`EVERYDAY.max` = `FIT_OVER_LOAD`: Sore
  at most), and never roll a pulled muscle (hard work already did not). A game minute is a few
  real seconds, so at full rate about four real minutes of walking overloaded overworked the
  legs and core, with nothing capping it and about a day's recovery per full load. The
  exercise window is unchanged: its sets still overwork and still pull. Their minutes still
  count toward plans, regularity and Pumped as before. The Sore Muscles and Overworked
  descriptions now say the cost is exercise experience and the pull risk of a set, and that
  walking, running, carrying and fighting are fine (Overworked said "Rest them").
- **Rest days ignore everyday activity** (2026-10-26). A plan's rest day is broken only by 20
  hard minutes of the window's exercises; jogging, carrying and hard work no longer count
  toward it (`DanTraits_FitTargetProgress` leaves out the `EVERYDAY` keys). Forty game minutes
  of either (about 2.5 real minutes) used to show "rest (trained hard anyway)" after a looting
  run. A rest day never affected the plan bonus; this is what the window says. Hard minutes
  for Overtrained and the Full Body target are unchanged.

- Alcoholic gives 6 points (was 4) and Smoker 5 (was 4): both now add strain while dry and
  ease only a quarter as much with a drink or a cigarette.
- Straight Edge gives 3 points (was 1): it loses both of strain's outlets.
- **Cyclobenzaprine folded into baclofen** (2026-10-24): two muscle relaxants in the loot pool
  was one too many. Baclofen is now also the relaxant for anyone (`DanTraits_Relaxant.lua`
  reads `baclofen`'s cover): one covers about 12 hours (its half-life) with the same relief
  (stiffness fades x2, a pull's pain and held stiffness x0.5, a Bad Back x0.5 / x0.65 thrown
  out), baclofen's own drowsiness (0.0001 a minute, was 0.0003) and overdose (limp, barely
  awake; no racing heart), the drink drowsiness as before. Training on it (x0.85 Fitness and
  Strength experience, a pull x1.5 as likely) only for those without MS, whose daily pill it
  is. The lapse notice (`rxOn`) only for those without MS (MS has its own). Cyclobenzaprine no
  longer spawns (baclofen's commonness 1 to 1.3, its pill-caddy weight 1 to 2); the item stays
  for bottles already in a save and its tablet is a dose of baclofen; a save's
  `meds.cyclobenzaprine` level carries across to baclofen.

### Fixed

- **A Really Bad Day's cut rolled the Knox infection** (2026-10-30, review; `DanTraits_BadDay.lua`,
  also the Blood console `wound` command and the Challenges' `VC.cut`). `BodyPart.setCut(b)` is
  `setCut(b, true)`, and the `true` is `generateZombieInfection(25)`: a quarter of Bad Day starts
  were already dying of the Knox virus (`setScratched(b, true)` rolls 7). Every cut and scratch the
  mod makes now passes `false`. Found while reviewing Wounded, which would have had the same 35%.
- **The Medication window outlived its character** (2026-10-30, review; `DanTraits_HealthPanel.lua`).
  On a death and a new character in one session the old window was only forgotten, not removed,
  so it went on drawing the dead character's list. It is taken down at `OnCreatePlayer`.
- **Guide pictures looked up once** (2026-10-30, review; `DanTraits_Guide.lua`). A page's
  `media/ui/Guide/<id>.png` was asked of the texture loader on every redraw; a miss is remembered.
- **Split-screen: the starting grants reach player 2** (2026-10-30, review A2.14, with the
  player-ready refactor). The game-start handlers (mod-data migration, retired traits, starting
  kits, Age's levels, the folded-in vanilla traits of Positives, Sleep, Steady Hands, Gym Regular)
  ran for slot 0 only; the one ready list now runs for every local player.
- **Heart Condition: the cold's slowing of the drain could still build strain at rest**
  (2026-10-29, review; `DanTraits_Heart.lua` `updateHeartMinute`). The 2026-10-28 fix added the
  cold's share after the rest drain, multiplied by the strain rate, so with the rate high (a
  Smoker on caffeine walking in a blizzard, or any multiplier after an adrenaline shot) the cold
  outweighed the drain and strain climbed while sitting still. The drain is now never less than
  zero: the cold slows it and that is all.
- **Fitness window: the Neat Rocco guard in the initialise wrap too** (2026-10-29, review;
  `DanTraits_FitnessUI.lua`). The anchor loop still called `setAnchorBottom` on `self.close`,
  the window's method under Neat Rocco, so the section was added but the window never grew.
- **Daily Medication window after a new character** (2026-10-29, review;
  `DanTraits_HealthPanel.lua`). The window table kept the last world's window, so the first
  click of the pill button after a new game closed a window that was no longer there and showed
  nothing; cleared on `OnCreatePlayer`. The drug's name is read once a line, not twice.
- **SpiffBoy: the mood wrap returns the original's result** (2026-10-29, review;
  `DanTraits_SpiffBoy.lua` `wrapMood`): the scaled path returned nothing.
- **Dan's Vanilla Fixes: cold packs in a cooler could swap names** (2026-10-29, review;
  `DansVanillaFixes_Coolers.lua` `C.drainPool`). The pool sorted the packs' states in place and
  the labels were then written by the old index, so a spent pack could read Frozen and a frozen
  one plain (the chill itself was right). The drain sorts a copy; `tests/test_coolers.lua`.
- **Map Legend: the profile was written twice on Copy to profile, and a file handle leaked on
  a failed read or write** (2026-10-29, review; `MapLegend_Core.lua`).
- **deploy.py `--pull` removed repo files the game folder did not have** (2026-10-29, review):
  the pull used the same mirror as a deploy. A pull adds and updates only; the mod flags are
  mutually exclusive; the Vitality Cartridges Lua is linted and API-checked like the rest.
- Vitality Challenges and Vitality Cartridges fixes from the same review are in their own
  changelogs (the Last Broadcast's grace evening, the 96.4 channel, the cartridges' SOUND OFF).

- **Fitness window: an error every frame with Neat Rocco** (2026-10-28, `DanTraits_FitnessUI.lua`
  `placeButtons`). Neat Rocco's window clears its Close button, so `close` is the window's method there, not the Close
  button, so `window.close:setY` threw on every prerender once a button sat below the window. Only
  tables with `setY` are moved now (`closeBtn` included).

- **This Is Your Life's origin screen after the 2026-10-27 game update** (2026-10-27,
  `client/DanTraits_TIYL.lua`). `getWorld():getGameMode()` now returns a Java object, not a
  string (vanilla `MapSpawnSelect.lua:667` calls `:toString()` on it). TIYL 3773911887's
  `TIYL.OriginMapBoard:isSaveNameValid` (`TIYLOriginMapBoard.lua:688`) concatenates it, so it
  threw `__concat not defined` on every `prerender` (804 traces in one session) and Confirm was
  never set. Wrapped with `DanTraits_Wrap` (tag `tiyl-gamemode`): while the game mode is not a
  string, a copy of the check runs with `tostring`; a string game mode calls TIYL's own. Tests in
  `tests/test_tiyl.lua`.

- **Undress and Sleep dresses you properly again** (2026-10-25, `client/DanTraits_SleepMenu.lua`),
  reworked after Take A Bath And Shower's outfit handling. Taking off a belt or holster made the
  game drop what hung on its slots, and putting it back on added the slot at the end, so the
  morning left the knife in the bag and the hotbar shuffled; bags stayed on the floor; a
  favourite bag never went down (the game will not drop a favourite); and a re-dress cut short
  by moving lost the list. Now `ISDanTraitsUndressAction`, queued after the walk, writes the
  outfit down by the bed (`d.slUndressed` = clothes in worn order, bags with their hand and
  favourite flag, the hotbar's items and `modData.hotbar` slot order, the square), takes the
  bags down (favourite flag off for the drop) and the clothes off outer layer first, then
  queues the sleep. The morning's `ISDanTraitsDressAction` runs in three steps: a walk back if
  needed and the bags picked up from the 3x3 round that square (`ISGrabItemAction`, the game's
  transfer in MP), the clothes inner layer first and the bags worn or back in hand
  (`ISEquipWeaponAction`), then the hotbar refreshed, its slots put back in the old order and
  every item hung back on its slot, favourites restored. The record stays until everything that
  can still be found is back (dressing by hand counts); the morning try runs once by itself,
  then a world-menu **Get Dressed** option does it, for 12 game hours. An older save's ID list
  is read as a record. Tests: `test_sleepmenu` rewritten for the new queue, 94/94.
- **Undress and Sleep leaves it all on the floor** (2026-10-27, play report: a character with a
  Bad Back slept with every garment in his inventory, over-encumbered, and threw his back out).
  As Take A Bath And Shower does, nothing stays carried: the clothes go through the game's own
  `dropItem` (unequip, then onto the floor where you stand) like the bags, and whatever hung on
  a slot the clothes or bags give (`getAttachmentsProvided`: the knife on the belt) is taken off
  the hotbar first (`removeItem`, so it does not come back up still marked attached) and dropped
  too. Favourites of all three kinds lose the flag for the drop (`rec.favs`) and get it back. In
  the morning the character gets up off the bed (`ISWaitWhileGettingUp`), walks onto the pile's
  square and picks everything up, the hotbar items included, before dressing; a hotbar item
  still on the floor keeps the record open. Tooltip: "Takes off and leaves by the bed". 95/95.

### Dan's Vanilla Fixes: rarity colours of its own (2026-10-25)

- **Item Rarity UI no longer needed** (`DansVanillaFixes_ItemRarity.lua`, global `DVF_Rarity`,
  was `ItemRarityModdedItems`): at OnGameStart every item script gets a tier from the loot lists
  as they stand then, vanilla and modded alike, by Item Rarity UI's method (the same scan and
  thresholds the gap-filler used; no static table). The inventory list draws the name in the
  tier's colour (Legendary orange, Epic purple, Rare blue, Uncommon green, Common vanilla grey,
  Crafted teal) by wrapping `renderdetails` on `ISInventoryPane` and both of CleanUI's pane
  classes (`CleanUI_Clean_ISInventoryPane`, `CleanUI_Vanilla_ISInventoryPane`, which CleanUI swaps
  the global between). Text drawn in the name column while the row just added to `pane.items` is
  a stack's table is that stack's name, whatever position, colour or "..." the pane uses; Common
  keeps the pane's own colour, Unwanted (collected) items stay greyed, the drag red stays red,
  dragged names are left alone. No Rarity column. The tooltip strip leads with "Rarity: Epic" in the tier's
  colour (`DanShared_Tooltip.add("rarity", 5, ...)`). Keys and key rings are Common by override;
  other mods can set `DVF_Rarity.overrides["Module.Item"]`. No loot lists in reach: nothing is
  coloured. Sandbox Rarity Colours (Item Info page) turns names and tooltip off.
- With Item Rarity UI still on, DVF draws nothing of its own and fills the items its table lacks,
  as before.

## Map Legend 0.1.0 - 2026-10-25 (separate mod, not yet play-tested)

- **Map Legend** (`MapLegend/`, deploy with `python deploy.py --legend`): a legend in the
  bottom-left corner of the world map, a child of `ISWorldMap` added by wrapping its
  `createChildren`. Each entry is a vanilla map symbol (`MapSymbolDefinitions` id) in one pen
  colour plus what it means; the same symbol in another colour is another entry. Colours match
  within 0.03 per channel (the game returns 0.65 as 0.6499999; black pen and pencil are 0.07
  apart). Each row shows the symbol tinted, the meaning and how many of it the players drew
  (`isUserDefined` texture symbols, recounted every 30 frames or on an edit), plus a line for
  placed symbols the legend does not cover. Hover a row to outline those symbols
  (`renderOutline`, called after `ISWorldMap:prerender`, where vanilla draws its own outlines).
  Click a row to draw with it: the symbols panel's place tool comes out with that symbol and pen
  (vanilla's own colour and symbol clicks, so the cursor carries the symbol, even with the panel
  closed; the panel shows the symbol's tab), and its symbols stay outlined. Click it again to put
  the pen down. Without that pen (or any), the row only outlines and a line under the rows says
  which pen it needs ("You need a Red Pen to draw this one."). The fold button keeps only the
  title. It sits above the joypad prompts when a pad has focus.
- **Editor** (the legend's Edit button): the entries (reorder, remove, click to edit), then the
  form: symbol by the vanilla tabs, pen colour (the live symbols panel's pens, so modded pens
  show; the five vanilla ones otherwise), and the meaning typed or picked from 24 presets. An
  edit that lands on another entry's symbol and colour replaces it, so one mark never has two
  rows.
- **Profile or character:** the legend is kept in `Zomboid/Lua/MapLegend.txt` (tab-separated,
  versioned header; bad lines are skipped) and shared by every save. Tick "This character keeps
  its own legend" to give a character its own in player mod data, starting from the profile;
  unticking goes back to the profile, and ticking again brings back what it had. "Copy to
  profile" (confirmed) makes a character's legend the profile.
- **Symbols panel:** picking a symbol the legend has switches to the legend's pen for it when
  the character carries that pen (wraps `ISWorldMapSymbols:onButtonClick`), and each symbol
  button's tooltip lists its meanings by pen (wraps `checkInventory`; vanilla's "cannot write"
  reason stays).
- Tests: `tests/test_maplegend.lua`; the lint and the API check scan `MapLegend/` too.

### Fixed (2026-10-25, from a Workshop comment)

- **Fitness window buttons out of reach.** OK, Cancel and Close are anchored to the bottom of
  vanilla's window, so the game already moves them when our section grows it; placing them as
  well moved them that far again, below the window, where they could not be seen or clicked.
  Now they are unanchored before the window grows and placed once, and the section's
  `prerender` pulls them back if anything leaves them below the window
  (`DanTraitsFitnessSection.placeButtons`). Missed in testing because Neat Rocco's window
  restacks them itself.
- **Sensory Issues: which foods are safe.** The two safe and two can't-stand groups were told
  once, two minutes in, and only food tooltips said it after that. The Notes tab of the character
  window now lists both pairs and how many foods have been learned as safe
  (`DanTraits_SensoryFoodSummary`, `DanTraits_NotesFoodLines`), and the trait description says
  where to look.

## 1.4.0 - 2026-10-24

### New

- **Fitness overhaul** (`DanTraits_FitnessData.lua`, `DanTraits_Fitness.lua` at minute order 40,
  `DanTraits_FitnessActions.lua`, `ISDanTraitsStretchAction`, `client/DanTraits_FitnessUI.lua`;
  design and as-built notes in `plans/fitness-overhaul.md`; sandbox `FitnessEnabled`,
  `FitnessStrain`). Four groups (arms, chest, core, legs). A training minute adds `1/30` load x the
  exercise's share x intensity (1.3 for burpees and weights); load falls `1/36` an hour, x2 asleep,
  x2 stretching or x1.25 Loosened Up, x1.15 on plan, x1.1 with Limber, then the new
  `fitnessRecovery` hook (Age's stiffness factor by band, Vitality `1 + 0.25e`). States: Ready
  (under 0.15, trained 20 to 96 h ago), Rested, Recovering (0.15+), Sore (0.6+), Overworked (1+),
  Pulled. A rep's XP (marked by wrapping `ISFitnessAction:exeLooped`) is scaled by the lowest
  group factor from the load it carried into the session (x1.25 Ready, x0.6 Sore, x0.3
  Overworked; x0.5 past 1.5 load in a session), x0.7 Overtrained, x1.15 on plan, x the improvised
  weight (kilos held / 6 or 5, 0.5 to 1.2), x1.15 within 3 tiles of a weight bench
  (`CustomName = Fitness_Contraption`), then the `fitnessXp` hook; applied through
  `DanTraits_AgeXpAdjust`, skipping Age's own top-ups. Pulled muscle: a minute's risk `0.02 x
  (carried - 0.6) / 0.4 + 0.01 x (session - 1.5) / 0.5`, x1.5 improvised, x0.5 at a bench,
  `fitnessStrain` hook; 36 h (x2 asleep), pain floor 25, the part's stiffness held at 30, the
  group refused in the window and a running exercise stopped. Pumped: 15 training minutes in a
  session (gaps of 10 or less join, hard work aside), 3 h of stress -0.0004, unhappiness -0.05,
  boredom -0.1 a minute, Depression's exercise relief at least 0.8 (new `mddExercise` hook).
  Loosened Up: 10 stretching minutes, 4 h, Arthritis's joint factor x0.7, stiffness fades x2
  stretching / x1.25 after (new `stiffFade` hook in Age's pacing). Overtrained: seven days in a
  row with 20 hard minutes, until two without; XP x0.7, nights -0.05, `enduranceRegen` x0.9.
- **Exercises:** added to `FitnessExercises.exercisesType` at load: Improvised Curl (barbell curl
  animation, two hands: log, propane tank, full bucket, sandbag, gravel bag, dirt bag, car
  batteries, tyre), One-Arm Curl and Overhead Press (biceps curl and dumbbell press animations:
  car batteries, paint cans, vinegar jug, flour), the heaviest carried at 1.5 kg or more;
  Stretching (`ISDanTraitsStretchAction`, the `TiredStretch` ext animation every 6 s, standing or
  sat); and three hidden ones counted per minute with their own regularity (2, 2 and 1
  `incRegularity` steps): jogging (running, not sprinting), loaded carry (heavy load 1+, moving),
  hard work (metabolic rate 5+). The window borrows animations by swapping `ExerciseType` at
  `start` and the type at `serverStart`. Right-click a weight bench or treadmill: Work Out.
- **Training plans:** Full Body (everyone), Upper/Lower, Push Pull Legs, First Five Miles,
  Strongman, Active Recovery; seven-day cycles of targets (20 minutes of a kind; stretching 15;
  rest under 20 hard minutes). On plan (every target day of the last seven done): XP and recovery
  x1.15, Vitality's exercise score +0.1 (new `exerciseScore` hook). Fitness Instructors know them
  all. The window shows the groups, the plan drop-down, today's target, seven days and bonuses.
- **Fitness magazines:** Iron Monthly: Upper/Lower and Push Pull Legs (Strength +10% each),
  Pavement: First Five Miles (Fitness +10%), Strongman Quarterly (both +5%), Limber (Fitness +10%,
  recovery +10%); `LearnedRecipes` knowledge flags read with `isRecipeActuallyKnown`; the bonus is
  on all Fitness or Strength XP. Loot, each: gym lockers 2, fitness trainer 3, boxing and pool
  lockers 1, sports closets and crates 1, school gym 0.5, library sports 1, magazine racks and
  crates 0.5, library magazines 0.3, living-room shelves 0.02.
- **Cooking overhaul** (`DanTraits_Cooking.lua` at minute order 40, `client/DanTraits_CookingClient.lua`;
  design and the vanilla facts it rests on in `plans/cooking-overhaul.md`; sandbox `CookingEnabled`).
  A proper meal is 300 kcal of one dish tier (bites of a dish within an hour add up, through the
  `eat` hook). Tier: Home-cooked (an evolved dish with 2+ ingredients; never-cooked dishes stop
  here), Hearty (cooked, 3+, Cooking 3), Chef's (cooked, 4+ or 3 and a spice, Cooking 7); none for
  burnt, rotten, raw-but-cookable or under 2 ingredients; stale drops a tier. The cook's level is
  stamped on the dish (`dtCook` mod data, wrapping `ISAddItemInRecipe:complete`), else the
  eater's. Good Meal afterglow: unhappiness 6 / 10 / 15 and stress 0.03 / 0.05 / 0.08, plus 25 /
  50 / 75% of the dish's own drop, paid evenly over 3 / 4 / 5 h awake; x1.25 at home (x1.5
  Homebody), x0.5 the same full type within 24 h, none for a Sensory Issues disliked texture;
  replaces a running glow only if it pays more than is left; holds Depression's `mddFoodTimer`.
  Fuelled 4 h: Fitness and Strength XP +5 / 10 / 15% (new `fitnessXpAll` hook in Fitness's
  experience handler). By the dish's protein, carbs and fat as calories against 25 / 50 / 40%:
  Recovering 6 h (`fitnessRecovery` x1.1 / 1.2 / 1.3), Energised 3 h (5 / 10 / 15% of the endurance
  spent each minute given back, `enduranceRegen` told), Full 4 h (`hungerRise` x0.95 / 0.9 /
  0.85). Side stitch: exercising at Food Eaten 3 (2% a minute) or 4 (5%): lower torso stiffness 25,
  an hour's cooldown. Diet goals (fitness window): Bulk, Strength XP +10% while `isIncWeight`;
  Cut, Fitness XP +10% while `isDecWeight` and a quarter more of the game's loss. Fuelled with 20
  hard minutes today, weight under 78 or over 82 drifts 0.2 kg a day toward it. New moodle Good
  Meal (Good Meal, Great Meal; bad side Side Stitch); a tooltip line on dishes.
- **Fitness experience cap:** the product of Fitness's factors on one gain (training factor,
  magazines, Natural Runner, `fitnessXpAll`) is capped at x2 before the `FitnessXp` sandbox pace.
- New moodles: Sore Muscles (Sore, Overworked, Pulled Muscle), Pumped (Loosened Up, Pumped; bad
  side Restless), Overtrained.
- **Fitness traits** (`DanTraits_Fitness.lua`, constants in its `TR` table): Well Conditioned (4:
  recovery x1.5, Ready from 14 h, strain heals x2; not with Lingering Soreness), Natural Runner (3:
  a jog minute logs and pumps as 2, legs load x0.5, Fitness XP x1.25 while running or sprinting
  outside a rep), Weightlifter (4: weights and improvised XP x1.2, no x1.5 improvised strain),
  Regimented (3: plan bonus x2, one missed target day in seven forgiven), Lingering Soreness (-3:
  recovery x0.6, Ready from 30 h), Injury Prone (-3: strain risk x2, 54 h), Exercise Averse (-3:
  never Pumped, +0.15 boredom and +0.05 unhappiness a training minute, plan bonus x0.5; not with
  Endorphin Junkie), Inflexible (-2: stretching boosts keep half, `stiffFade` x0.7 otherwise,
  `arthritisJoint` x1.1, x0.85 loosened), Endorphin Junkie (1: Pumped 360 min, lift x2; 48 h
  without, Restless: boredom floor 30, stress floor 0.15). Trait icons in `make_icons.py`.
- **Links:** Diabetes (both types) burns 1 mg/dL a minute of a workout instead of running's 0.5,
  then 0.2 x `DanTraits_FitAfterglow` (the Pumped share left); Type 2 resistance -0.1 x the
  afterglow. Asthma: a `breathless` exercise (burpees) builds as running does. Heart: `HC_LIFT`
  0.02 a minute of a heavy (intensity over 1) or improvised exercise. Brittle: 20 minutes today on
  exercises loading the legs at half a share or more (`DanTraits_FitLegMinutes`) puts 0.02 a day
  back. Bad Back: an improvised two-handed curl minute adds 0.008 through
  `DanTraits_BadBackStrain`, and core strain risk x1.5. Gym Regular knows Upper/Lower. MS left out
  on purpose.
- **Fitness, round two (2026-10-18, after the first play):** the window's section is now one child
  panel (`DanTraitsFitnessSection`), so it shows in replacement windows too (Neat Rocco's
  `NR_FitnessPanel` overrides `render` and restacks unknown children at the bottom); the improvised
  exercises are named for the stand-in carried by setting `exeData.name` when the list is built
  (Neat Rocco lists by it): `%1 Curls`, `%1 One-Arm Curls`, `%1 Overhead Press`; a hint says more
  plans come from magazines. Stretching has a progress bar (`setJobDelta` from the calendar).
  Overtraining's hard day is `40 + 6 x (Fitness + Strength)` minutes (was 20). Powerlifter is
  now Weightlifter, Disciplined now Regimented (Lifestyle: Hobbies has a Disciplined).
- **Arthritis and MS:** `conditionFactor` in Fitness: `1 - 0.2 x (Fitness + Strength) / 20 x
  kept` (kept: Vitality's exercise score or the regularity, over 0.5) x 0.9 Loosened Up (0.95
  Inflexible), on Arthritis's `arthritisJoint` (was x0.7 Loosened Up) and a new `msRelief` hook
  in MS (0.5..1) on its hand and leg stiffness, heat pain, the old fatigue drip and the spoons
  spent. Arthritis -12 (was -10), now not with Athletic, Fit, Strong or Stout; MS -16 (was -15),
  now also not with Fit or Stout.
- **Bad Back -8 (was -5):** pain 60 at a full load (was 45), stiffness 30 on the lower back and 25
  on the thighs x the load; thrown out past half a load under Heavy Load 2+ or a lift
  (`DanTraits_BadBackStrain` this minute), `0.004 x (load - 0.5) / 0.5` a minute, x2 for seven
  days after the last: 240 minutes of pain 85, stiffness 70 back / 40 thighs, no running or
  sprinting (frame). Core conditioning from `DanTraits_FitWeekMinutes(player, "core")` / 90: the
  load x (1 - 0.4c), a throw-out x (1 - 0.5c), nothing in the week after a throw-out. New moodle
  Back Strain (1 aching, 2 bad, 3 thrown out).
- **Sets in reps:** muscle load is counted per rep (`DanTraits_FitOnRep`, called from the
  `exeLooped` wrap after the game's rep; `FIT_REP_EFFORT` 0.5 minutes of effort a rep, so a set of
  50 is 25 effort minutes and 0.83 load) instead of per minute, which had loaded slow exercises
  (squats, about an in-game hour for 50) twice as hard for the same experience. Jogging,
  carrying, hard work and stretching stay per minute. The window's time box is a rep count
  (`IGUI_FitnessTime` overridden to "Reps (stretching: minutes)"; the count rides in
  `DanTraits_FitPendingReps`, the game's clock gets 240 minutes, the set ends on its last rep, and
  the bar is `setJobDelta(repnb / dtReps)`). Plan targets for the strength days show as reps (two
  to an effort minute: 40). New sandbox option `FitnessXp` (10 to 500, default 100): every
  Fitness and Strength gain x it/100.
- **Plans made plain:** `onPlan` now needs a target day done in the last seven and no unforgiven
  miss in the last `FIT_MISS_DAYS` (2) days, and returns the day missed and the day the bonus is
  back (`ftMissDay`, `ftBackDay`); the window shows on or off plan and why under today's target,
  and `UI_DanTraits_FitOnPlanNow` / `FitOffPlanNow` notices mark the change.
- **ADHD (-2)** (`DanTraits_ADHD.lua`, minute order 40, test_adhd.lua): registers the minute
  delta hook `boredomRise` (CharacterStat.BOREDOM) and returns each rise x1.5; falls untouched.
  `ISReadABook` at the head of the queue with a skill book (`SkillBook[item:getSkillTrained()]`)
  adds 0.3 boredom a minute (counted x1.5 by the next minute's pipeline) with one "so dull" notice
  per book id. A started action not in the exempt list (walk, path-find, vehicle enter/exit/seat,
  climb window, door, rest, sit, sensory stim) stops by `forceStop` (vanilla `stop` resets the
  queue) at `1/150` a minute x (1 + boredom 0..1), not with any Panic moodle, then not for 60
  game minutes (`adhdNext`). Hyperfocus: a minute with a started, non-exempt, non-skill-book
  action adds 1 to `adhdFocus`; at 20 (minus 5 x coffee) `adhdHyper`: `ISBaseTimedAction:adjustMaxTime`
  x0.85, `Events.AddXP` +10% through `DanTraits_AgeXpAdjust`, the boredom rise returns 0 and
  boredom eases 0.1 a minute (`DanTraits_DeltaRemember` after, so a wiped rise does not undo it),
  no drifting, no skill-book boredom; 3 minutes with an empty queue (`adhdIdle`; exempt actions
  neither build nor count as idle), any Panic moodle or sleep end it, drifting off resets the
  build. Moodle Hyperfocus (-1 from half the build, -2 locked in). Coffee: `dose()` in
  `DanTraits_Caffeine.lua` now calls `DanTraits_AdhdOnCaffeine` for anyone; `adhdCaf` halves every
  5 h, effect = level / 100: boredom multiplier 1.5 -> 1.25, drift x(1 - 0.5e), focus 5e minutes
  sooner. Novelty: the building footprint (`DanTraits_HomePlaceOf`) not in `adhdSeen` takes 15
  boredom and 3 unhappiness off, at most every 30 minutes (the spawn building and buildings found
  in the gap are not marked; the list restarts past 3000). Home's boredom relief now runs through
  a `homeBoredom` hook; ADHD halves it. Exclusive with Homebody. Console `adhd`, `adhd distract`,
  `adhd focus`. Icons in `make_icons.py` (trait, `ui/Hyperfocus`).
- **Sensory Issues (-8)** (`DanTraits_Sensory.lua`, `ISSensoryStimAction`,
  `client/DanTraits_SensoryClient.lua`, minute order 41): one sensory load (`siLoad`, 0..100) fed
  by six channels, each 0..1 and weighted (touch 1, grime 1, sound 1.5, crowd 2, light 0.7,
  smell 1). Touch: wool and knit garments 0.5 each, denim 0.15, tight headgear (fullhat, mask,
  maskeyes, maskfull, scba locations, helmets) 0.3, Laundry's `L.itch` count x0.2, wetness over
  30%. Grime: `DanTraits_GermGrime` from 0.1 to 0.6. Sound: the loudest `OnWorldSound` heard
  (radius 12 or more, full at 60, halved by distance), fading x0.5 a minute, plus Tinnitus ringing
  0.5, a running engine 0.3, `getIsThunderStorming` 0.3; ears: Deaf 0, Hard of Hearing 0.5, Keen
  Hearing 1.25, `Hat_EarMuffs` x0.4, `Hat_EarMuff_Protectors` x0.2 (were x0.6 and x0.3 until
  2026-10-19), `DanTraits.NCHeadphones` x0. Crowd: `getNumVisibleZombies`
  over one, full at ten, plus 0.15 per `getNumVeryCloseZombies`. Light: `DanTraits_InBrightLight`
  0.6, x0.4 with shades. Smell: corpses within 4 tiles, full at 6. The load closes a tenth of the
  gap to 100 x input/1.5 each minute when climbing and drains 0.75 a minute x calm (1.5 until 2026-10-20; indoors and
  clear 1.5, home 1.5, dark 1.3, sitting 1.2, asleep 4; asleep only touch counts, at half),
  blocked at input 1. Tiers 30/60/90 (an overload lasts until under 50, 70 until 2026-10-20): stress floors
  0.25/0.5/0.75 (ramp 0.02), unhappiness 25/40, `enduranceRegen` x0.8/0.6; an overload rolls
  meltdown (panic 40, anger 0.5) or shutdown (stamina x0.5, boredom and unhappiness 50). Input
  adds 0.0015 stress a minute per unit. Food: two safe and two disliked of eight texture groups
  (name words, food types and cancelling words, checked against the game's 722 foods; three
  ingredients or more is mixed; the first safe group is crunchy, mushy, plain or sweet); safe -20
  load, -10 unhappiness; disliked +10 load, +15 unhappiness, +0.1 stress and a 50% gag at 35%
  through (`ISEatFoodAction:update` wrap, `forceStop`); overloaded, `refuseFood` turns away all
  but safe food (food only: `instanceof(item, "Food")` first, since the hook runs on every right-clicked
  item and a food method called on clothing is logged by B42 even inside pcall); a neither food eaten three whole portions under the first tier is learned
  (`siLearned`). Stim action on fidget toys and plushes (walking allowed, running or aiming stops it): -30 load, -0.1 stress, half within an
  hour. Hooks: Migraine `overload` trigger (1.5 at full), `spoonSpend` x(1 + 0.5 load/100),
  `nightQuality` x0.85 when asleep at 60 or more, a garment tooltip line in `client/DanTraits_SensoryClient.lua` (`DanTraits_SensoryGarmentTip`: soft in green for
  cotton or a soft name, scratchy, rough or tight in red; independent of laundry). **Harsher (2026-10-20, the user: it reaches overwhelm fast enough but does not bite):** timed actions
  started at Overwhelmed x1.2 and overloaded x1.4 (`ISBaseTimedAction.adjustMaxTime`, beside ADHD's wrap); a
  meltdown throws down what is in the hands 10% a minute (`DanTraits_DropHeld`) and shouts 20% a minute (Say +
  `addSound` radius 20); a shutdown blocks sprinting (frame driver SensoryShutdown, the moodle on an
  attempt); every overload since the last sleep of 240 minutes in one go makes the input for 100 x0.85 (up to
  three, `siToll`), with notices for worn thin and slept off. The starting outfit counts as washed. **Take A Bath And Shower** (`DanTraits_Bathing.lua` now
  exports `DanTraits_BathingMode(player)`, "BATH"/"SHOWER" while its `tabas_IsBathing` flag is up, the
  mode from `OnBathingStart`, and `DanTraits_BathingWet(player)`, true until `tabas_HasBathingWet` clears):
  the drain x3 in a bath and x2 in a shower (`CALM_BATH`, `CALM_SHOWER`), and the bath's wetness is not a
  touch trigger. **Noise-cancelling headphones** (`DanTraits.NCHeadphones`,
  clothing on `base:hat`, the ear protectors' model): for anyone, worn they grant the game's Deaf trait
  (its audio reads it) on the minute and on `OnClothingUpdated`, taken back off when removed (`hpDeaf`
  marks ours; a deaf character is left alone); loot ElectronicStoreMusic 4, ArmyStorageElectronics 3,
  UniversityDesk_Therapy 2, a few others; icon in `make_icons.py`. Moodle SensoryLoad (level 3 meltdown, 4 shutdown),
  icons in `make_icons.py`. test_sensory.lua.

- **Dryer sheets** (`DanTraits.DryerSheets`, `DanTraits_Laundry.lua`, `ISLaundryAction` kind
  `sheet`, `client/DanTraits_LaundryWasher.lua`): a box of 20 (drainable, the tissue box model;
  laundry rooms 10, Gigamart cleaning 6, other cleaning shelves). Right-click a dryer (a combo set
  to dry, a stacked pair's dryer) with the box carried: Add a dryer sheet (N left), greyed while it
  runs or with a sheet in. The sheet is a flag on the machine's mod data (`dtlSheet`). Vanilla's
  dryer (`ClothingDryerLogic`, 42.21) runs 90 minutes and locks its drum, so the watch works like
  the washers': switched on through `ISToggleClothingDryer` / `ISToggleComboWasherDryer` (or seen
  running within 4 tiles, for a stacked pair's Java switch) a sheeted dryer joins `lnDryers`; each
  ten-minute look scents every garment in it under 10% wet (`ds`, the wash count it belongs to,
  counting a machine wash still pending), and once idle or switched off a last look does the same
  and spends the sheet. A scented garment gathers odour at half the rate (`SHEET_ODOUR`) until its
  next wash. Unworn clothes never gathered odour, so they stay fresh until worn either way.
  Sensitive Skin counts a scented garment against the skin as itchy; tooltips say "Dryer sheet:
  stays fresh longer" (and "Dryer-sheet perfume: it itches" for Sensitive Skin). Icon in
  `make_icons.py`; tests in test_laundry 24, test_laundryaction 10, test_laundrytraits 7,
  test_washer 4.
- **Sleeping in clothes** (`DanTraits_Sleep.lua`, sandbox `SleepClothesEnabled`). Each minute
  asleep, worn items are costed by body location (`CL_SLOTS`) and summed, capped at 1. Free
  (unlisted): underwear, socks, T-shirt, tank top, short-sleeved shirt, shorts, short pants, bath
  robe, jewellery, make-up, bandages. Warm slots (shirt 0.15, pants 0.25, sweater 0.2, jacket 0.3,
  bulky/down jacket 0.45-0.5, boilersuit 0.4, hats, gloves...) are scaled by warmth `(air - 10) /
  10` clamped 0..1, with `getAirTemperatureForCharacter(player, false)`, and are free at any
  Hypothermia moodle level; gear (shoes 0.25, backpack 0.3, webbing 0.2, armour pieces, masks,
  holsters, belts) always counts. Tiredness drains `x (1 - 0.12 x cost)` on top of the light
  factor, and the night's score loses `0.1 x` the average cost (in the same `nightQuality` hook
  as light, `d.slLastNightClothes`); Deep Sleeper pays half (`DS_REST_BRIGHT`). Waking after 60+
  minutes asleep at an average of 0.25+ shows "Slept badly in your clothes". Harness worn items
  take an optional `loc`; tests in test_sleep 12.
- **Undress and Sleep** (`client/DanTraits_SleepMenu.lua`, `DanTraits_SleepUndressList` in
  `DanTraits_Sleep.lua`, `ISDanTraitsBedtimeAction`). Inserted right after the game's own Sleep
  option (built in Java by `ISWorldObjectContextMenuLogic`; found by `onSelect ==
  ISWorldObjectContextMenu.onSleep` or by name, submenus searched 3 deep), so beds, sofas and the
  ground all get it. Sat or lying on the furniture, the game builds Sleep with `addGetUpOption`
  (target = the menu, `param1` = onSleep, `param2` = the bed): the bed is read from there and an
  `ISWaitWhileGettingUp` goes first (taking the menu for the bed threw in `onConfirmSleep`, found
  in play 2026-10-23); a target that is not an `IsoObject` leaves the option out. It is
  left out while that option is greyed (not tired, too early) or
  `SleepClothesEnabled` is off, greyed with a reason when nothing needs to come off. Takes off every
  worn item in `CL_SLOTS`, warm slots only at warmth 0.5+ (15C and up, never with the Cold moodle);
  worn `InventoryContainer`s and bags in either hand (a two-handed one once) are dropped. Queue:
  `luautils.walkAdj` to the bed (skipped on the ground or already sat on it), the game's
  `ISInventoryPaneContextMenu.unequipItem` per garment and `dropItem` per bag (to the floor), then
  a one-tick client action that calls `onConfirmSleep` with YES, so the game's sprite-grid pathing,
  zombie, pain and panic checks still run and the confirm dialog is skipped. On waking (minute
  order 90), the garments it took off (`d.slUndressed`, item IDs recorded when the bedtime action
  runs, so ones the player put back on by hand are left out) go back on through
  `ISInventoryPaneContextMenu.wearItem`, if still carried (`getItemWithIDRecursiv`) and not worn;
  the same once a refused sleep leaves the player idle and never asleep for 2 minutes. Bags stay
  on the floor. Tests in test_sleepmenu.
- **Hot water bottle** (`DanTraits_HotWaterBottle.lua` at minute order 20, `ISDanTraitsHeatAction`,
  `client/DanTraits_HotWaterBottleClient.lua`). Vanilla `Base.HotWaterBottle` (1 L, cookable,
  microwave-safe; loot's "HotWaterBottleEmpty" spawns it empty) counts as hot over `itemHeat` 1.6
  but cools to the room in about a minute of real time, so the bottle keeps its own warmth in item
  mod data (`dtHwbLeft` hours, `dtHwbAt`): stamped full (4) whenever seen over 1.6 with fluid in it,
  carried or in the cell's process list (stoves, microwaves, fires; empty on an MP client), and
  counted down lazily at 1 an hour, 2/3 asleep, 2 outdoors below 0C. Hot above 3, Warm above 1,
  then Tepid; emptied, it is forgotten. Held on a group (the action, 30 calendar minutes, Hot or
  Warm, carried): the new `fitnessGroupRecovery` hook in `recover()` gives that group x2 / x1.5;
  1 / 0.6 stiffness off each of its parts a minute (before Age at 23.5, which paces the fall); a
  pulled muscle there loses 4 / 2 minutes an extra minute (two hours a Hot session); on the core
  `DanTraits_BadBackEase` (new, AgeTraits) takes 0.004 / 0.0024 off the back's load, or runs a
  thrown-out back's minutes 1 / 0.5 faster; `arthritisJoint` x0.8 / x0.9, and x0.9 for an hour
  after. Asleep with a Hot or Warm bottle carried: every group x1.25 / x1.15, and minutes asleep
  at air 10C or below (or the Cold moodle) lift the night's score by up to 0.05 at four hours
  (`nightQuality`). The menu lists each group with its state; greyed with how to heat it when
  cold or empty. Tooltip line via `DanShared_Tooltip`. Tests in test_hotwaterbottle 10,
  test_agetraits (Bad Back ease).
- **Cyclobenzaprine** (`DanTraits_Relaxant.lua` at minute order 60, the `cyclobenzaprine`
  rescue drug in `DanTraits_Meds.lua`, item in `DanTraits.txt`, icon in `make_icons.py`). The
  usual 1993 prescription muscle relaxant (Flexeril). 20 tablets (UseDelta 0.05), taken with
  vanilla's Take Pills like sumatriptan; loot `prescription(..., 0.3)`, Pill Caddy contents
  weight 1, spawns 30-100% full. Half-life 8 h, covered at 0.5, over at 2.5 (overH 6: fatigue
  0.0015, faint 0.003, heart strain); taking: fatigue 0.0003 awake, thirst 0.0001; side: fatigue
  0.0006 for 6 h; lapse notice for anyone. Covered: `stiffFade` x2; new `strainRelief` hook in
  Fitness `strainMinute` (the pull's pain floor and held stiffness x0.5); new `backRelief` hook
  in AgeTraits `updateBadBack` (pain and stiffness x0.5, x0.65 thrown out; load and throw-out
  chance unchanged); `fitnessXp` x0.85, `fitnessStrain` x1.5; Drunk moodle at any level adds
  0.0008 fatigue a minute awake. Tests in test_relaxant 6, test_agetraits (backRelief).
- **Animal insulin** (`DanTraits_Diabetes.lua`, items and recipes in `DanTraits.txt`).
  `DanTraits_AddPancreasParts` inserts `{ item, nb = 1 }` into the vanilla
  `AnimalPartsDefinitions.animals[kind].parts` lists (shared per kind, so once per table, at load
  and again on `OnGameBoot`): `DanTraits.Pancreas` for adult cattle, calves, adult pigs, sheep and
  deer, `DanTraits.PancreasSmall` for piglets, lambs, fawns, rabbits and raccoons; none for rats,
  mice and birds. Both are Food after `Smallanimalmeat` (2 days fresh, 4 to rotten). The
  `DanTraitsExtractInsulin` / `DanTraitsExtractInsulinSmall` craftRecipes (`SliceMeat_Surface`,
  400, First Aid 2, `NeedToBeLearn`, `AutoLearnAny = Doctor:8`) take a sharp knife (kept), one
  Pancreas or four small ones (`IsUncookedFoodItem;ItemCount`; rotten and frozen refused by
  default), one use of `base:vinegar`, a `Base.RippedSheets` and 0.2 l of
  RubbingAlcohol/Vodka/Whiskey, and make one `DanTraits.InsulinVial` (40 doses, the pen's
  insulin). Taught by the new magazine `DanTraits.InsulinPapersMag` "The Insulin Papers". A vial
  injects through the same `ISDiabetesAction` as a pen, valid only while a
  `DanTraits.InsulinSyringe` is carried (`DanTraits_InsulinSyringeFor`, bags included; the menu
  greys with `Tooltip_DanTraits_NoSyringe`). Type 1's kit adds a syringe to the always-given
  items. The vial joins the `insulin` drug's items, the syringe the Pill Caddy's extras. Loot:
  vials in medical storage and fridges, syringes wherever medicine is kept plus drug shacks, the
  magazine at Living With Type 1's rate in the same lists, plus `TestingLab`. Icons in `make_icons.py`.
- **Diabetes sandbox options.** `InsulinLoot` (percent, pens, vials and syringes, through the
  loot spec's `sandbox` field like `InhalerLoot`) and `UntreatedDiabetesDays` (0 to 60, default 1):
  above 350 the health floor is now `DanTraits_DiaHighFloor(diaKetoHours)`, 15 at the two-hour
  drain start sinking linearly to 0 at `days x 24` hours (0: stays 15). At the default this
  replaces the old 15-until-24-hours-then-0 step with a slope ending at the same time. Tests in
  test_diabetes 12, test_actions 3, test_client 2 (the harness inventory gains `getAllEvalRecurse`).

- **Medication reminder** (`DanTraits_Meds.lua`, `DanTraits_Moodles.lua`, `DanTraits_HealthPanel.lua`): daily
  drugs and the antidepressant gain `everyH` (24 or 12) and `item` (the full type the name is read from), and every dose
  notes `meds[id].lastH` (world hours; `DanTraits_MedStart` too). `DanTraits_MedSchedule(player)` is the scheduled drugs
  for traits the character has; `DanTraits_MedDue` is 1 from `everyH - 2` hours after the last dose, 2 once out of the
  system with build-up left, 0 once that is gone; `DanTraits_MedSince`, `DanTraits_MedNextIn`, `DanTraits_MedInSystem`
  read the rest. New moodle MedsDue (the worst of the schedule; sandbox `MedReminderMoodle`, default on) with its icon in
  `make_icons.py`. The health panel's render is wrapped (OnGameStart, guarded against a second layer like doDrawItem):
  for your own character a Daily Medication header and a line per scheduled drug go where the body part list starts,
  and the list, its height and `allTextHeight` move down to fit. Tests in test_meds 13, test_moodles, test_healthpanel 11.

- **Blood readout on the health panel** (`DanTraits_Blood.lua`, `DanTraits_HealthPanel.lua`): a Blood section above
  Daily Medication, your own character only, by the examiner's First Aid level read live (the same bands as the body part
  lines). 0-2: how you look (no sign, worn down while red cells are short, pale and weak, pale and light-headed, in
  shock, close to death) and "still bleeding". 3-5: the class of blood loss (none, a little = class I, then II to IV by
  tier), bleeding slowly / steadily / heavily (under 0.1%, from 0.4% a minute), coming back or "needs water" (no
  refill), red cells low (`bloodWeak` > 0). 6-8: volume and red cells to the nearest 5%, the net loss or refill an hour.
  9-10: whole percentages, net loss to 0.1% an hour with the time to shock (60% volume) or to the heart giving out (50%),
  time back to full, time for red cells back to normal. The refill now notes the minute's gains (`bloodVolGain`,
  `bloodCellGain`) and `DanTraits_BloodState(player)` hands the panel volume, cells, loss, gains, tier, weakness and the
  shock and death edges (nil with the blood off). The sections share one 4 px gap each (`HP_GAP`, was `HP_MED_GAP`).
  Tests in test_blood 8b, test_healthpanel 12.
  A doctor sees a patient's blood too, at the doctor's level. Split-screen reads the patient's mod data; in
  multiplayer (each client runs its own players' blood) a relay asks the patient's client
  (`client/DanTraits_BloodRelay.lua`, `server/DanTraits_BloodRelay.lua`): `DanTraits_PatientBloodState(doctor,
  patient)` sends `bloodAsk` when the last answer is 3 s old (at most once a second) and returns it for 10 s; the server
  passes an ask on only within 4 tiles or in the same vehicle and no more than every 0.5 s per doctor, and passes a
  `bloodTell` back only to a doctor who asked about the sender in the last 5 s, keyed by the sender's online id and
  stripped to the panel's nine numbers (false with the blood off). Daily Medication stays your own (and split-screen).
  Tests in test_bloodrelay (new), test_healthpanel 12.

### Changed

- **Antidepressants build up in 3 days** (`MDD_MED_FULL_DAYS` 14 to 3). The streak cap (x4) is now 12 days, so a lapse
  starts costing benefit after about 3 days off instead of 14; discontinuation still needs a 7-day streak.
- **Wound Damage sandbox option** (`WoundDamageEnabled`, default on, Health page; Steam report from Arkantos Eli,
  2026-10-23). Blood Loss refunds vanilla's bleed health loss but keeps `BodyPart.DamageUpdate`'s wound damage to the
  part (deep wound unstitched 3.125, bandaged 1.5625; scratch 0.9375, cut 1.875, bite 2.1875 unbandaged; bullet left
  in 3.125 / 1.5625; x `damageScaler` 0.0057 x the game-time multiplier, through `CombatManager.applyDamage`). The neck
  weighs 0.7 in overall health (head 0.6, hand 0.1), so an open neck cut costs about 4.6x what the bleed refund gives
  back. Off (with Blood Loss on), the Blood frame driver gives the same amount back to each part
  (`refundWoundDamage`); invulnerable characters and parts at 0 are skipped. Burns and fractures stay vanilla. The
  Blood Loss tooltip, the Workshop FAQ and the systems chart now say the wound itself still hurts. test_blood 11b.

### Fixed

- **Dropped in a car, it stays in the car** (`DanTraits_DropHeld`, Util): a meltdown, a seizure, MS hands giving out or
  an Arthritis or shakes fumble while driving threw the item onto the road. In a vehicle it now goes into the seat's own
  container (`getPartForSeatContainer(getSeat(player))`) when there is room, else it just leaves the hands (and then
  says nothing: the "dropped" notice is for something that fell).
- **Review 2026-10-22 follow-ups** (`plans/review-2026-10-22.md`, found before any of this batch was played):
  `DanTraits_BodyLocation` in Util is the one spelling of a body location (B42's `base:sweaterhat`; Sleep's slot table
  kept underscores and missed 34 of 72 slots, Laundry and Sensory had their own copies); the hot water bottle's night
  count waits for Vitality's `nightGap` and a look at the bottle (`DanTraits_HwbStage`, the Hold action's `isValid`)
  no longer re-stamps its clock at the indoor rate; ADHD's `boredomRise` leaves rises flagged by another system's
  floor alone (hyperfocus was undoing Sensory's and Endorphin Junkie's floors every minute); Sensory's tier notices
  come again on the next climb (`siTold` follows the tier down, `siPeak` keeps the calm line) and
  `DanTraits_SensoryOverload` reads only during an overload (Migraine's trigger fired from Overwhelmed); Fitness counts
  reps on a multiplayer client off `ActiveAnimLooped` (vanilla's `exeLooped` runs on the server only, so no load, no
  Pumped and a set that never ended), `clearFitness` clears the log, day and streaks too (stale days replayed on
  re-enable), the plan week is seven days not eight, a pending rep count carries its exercise and is cleared on Cancel,
  the window no longer writes the shared exercise definition; Fuelled needs Fitness on; a sweat-damp garment taken off
  is on the ordinary damp clock (`sw` cleared off the body), `L.rainedOn` counts a drizzle (0.05) and the bath
  (`DanTraits_BathingWet`); Bad Back leaves no `bbMoodle = 0` on characters without it; ADHD never drifts off from an
  action under `DRIFT_MIN_TIME` 200 (a transfer, an equip: the queue behind it went too). 2026-10-23 (user's call): a
  jog or a loaded-carry minute is half a hard minute (`FIT_HARD_HALF` in `hardMinutes`) toward a rest day's 20 and the
  Overtrained streak; most looting is a loaded carry, and at full weight a week of walking home encumbered was
  Overtrained.
- **Machine washes lost** (`DanTraits_Laundry.lua`): a washer was watched only once the player
  stood within 4 tiles of it at a ten-minute look while it ran. Vanilla's cycle
  (`ClothingWasherLogic`, 42.21) takes 0.02 blood and dirt a minute off each part and switches
  itself off at 90 minutes, so a load started and left alone was never credited: the clothes kept
  their odour (Stale Clothes) and a wash count of 0 (Sensitive Skin's "unwashed" itch), dryer or
  not. Now the toggle actions (`ISToggleClothingWasher`, `ISToggleComboWasherDryer`) put the washer
  on the watch list when switched on and mark the finished load when switched off; setting a combo
  to dry marks it first (`ISSetComboWasherDryerMode`); a watched washer found idle marks what it
  left finished before dropping off. A pending machine wash lands on a worn garment within the
  minute, and the moodle level is worked out every minute, so a change of clothes shows at once.
- **Migraine left Short Sighted on** (`DanTraits_Migraine.lua`): the attack's blur flips Short
  Sighted and restores the character's own state from `migBlur` at the end. An attack on
  2026-10-18 ended (MigraineEnd fired) with `migBlur` gone and the trait still on; the likely cause
  is the open mod-data swap (`md.DanTraits` replaced by a copy from a minute earlier, seen with the
  2026-10-16 aura). Now `migSight` notes the character's own Short Sighted every ten minutes outside an
  attack, and the restore (attack end, Migraines removed) and a re-flip after a glasses change fall
  back to it when `migBlur` is missing.
- **Hard hats held Stale Clothes up** (`DanTraits_Laundry.lua`): every `hat`-slot item counted as a
  half layer that sweats, so ear protectors (`Hat_EarMuff_Protectors`, worn all day for Sensory
  Issues) reached odour 58 and kept the moodle at Stale Clothes on 2026-10-19 under an outfit that
  was otherwise all at 0 to 1.5 (read from `players.db`). New `L.isHard`: the ear protectors,
  `Hat_Army`, `Hat_ArmyWWII`, `Hat_ArmyDesert(New)`, `Hat_Fireman` and any type containing `Helmet`
  or `HardHat` are layer 0 (`fullhat` helmets were already). `L.sight` zeroes odour a hard item
  gathered before (not musty ones).
- **Half the wardrobe never sweated** (`DanTraits_Laundry.lua`): the `FULL`/`HALF` layer lists were
  written with underscores (`short_pants`, `tank_top`, `torso_extra_vest`, `underwear_bottom`,
  `short_sleeve_shirt`, `jacket_suit`, `long_skirt`...), but Build 42's body location ids have
  none (`shortpants`, `tanktop`, `torsoextravest`), so those garments were layer 0: never stale,
  and left out of the Fresh Clothes count. Both sides are now matched with underscores stripped
  (ids that keep one, like `jacket_bulky`, still match). Found 2026-10-20 reading the save: camo
  shorts and a vest at odour 0 under a shirt at 21.
- **Dryer loads never counted as dry** (`DanTraits_Laundry.lua`): vanilla's `ClothingDryerLogic`
  (42.21 bytecode) takes one wetness point a game minute for its 90-minute cycle, so a load soaked
  by the washer (100) comes out at 10, and `LN.DRY_AT` was 10 ("under this"). Clothes from the
  dryer were not fresh, kept their damp clock, and a dryer sheet (which scents only dry garments)
  never took. `DRY_AT` is now 15.
- **Sweat counted as worn damp** (`DanTraits_Laundry.lua`): in the heat the game wets worn clothes
  itself (`ClothingWetness`), and the laundry treated that like clothes put on wet: `LN.DAMP_WEAR`
  25 odour an hour, the musty clock at x1.5, and body drying held to `LaundryBodyDryRate`%. On a
  hot July day (2026-10-20) boots and socks washed and dried hours before read odour 58 and 38.
  `L.bodyDry` now marks a garment `sw` when it rises from under `DAMP_AT` while worn and no rain is
  falling on the wearer (new `L.rainedOn`: outside, `getRainIntensity` 0.1+); rain clears the mark,
  and so do drying under `DRY_AT` and any wash. A marked garment dries at the game's speed, gathers
  no damp-wear odour and keeps no damp hours (no "turns musty in" line either). Off the body the
  mark goes too (2026-10-22): a sweat-damp shirt bagged kept `sw` and never went musty; `sight()`
  now clears it when the garment is not worn, so it is on the ordinary damp clock in a bag.

## Base Unloader 0.1.0 - 2026-10-16 (separate mod, not yet play-tested)

- **Base Unloader** (`BaseUnloader/`): right-click the trunk, a container or your own items for a
  window of every container in the base (name, kind, room, floor, distance, fill); drag item types
  onto containers to set remembered rules, or drag items from the inventory windows; Suggest fills
  the gaps from what the base already holds; Start has the character load up within the carry
  weight and walk the base nearest first, trip after trip, opening a closed trunk lid on the way.
  Rename containers from the list or the world; the loot window shows the names. Runs pause on any
  interruption and Resume from the saved plan; two steps that move nothing stop the run. Sandbox:
  Nearby Radius, Building Margin, Floors Searched. Offline test `tests/test_baseunloader.lua`.
- **Bags are unpacked** (2026-10-17, `BU.route`, `S.allItems`): a bag in the trunk or a container is
  opened (three deep, as the character's own bags already were) and each item inside goes where it
  belongs, taken straight out of the bag (vanilla moves items out of bags in a trunk). A bag waits
  while anything inside it is going somewhere; once it is empty, or nothing left in it has a home,
  it goes by its own rule with whatever is left. Inner bags are decided first. The window lists
  what is inside bags too. A bag now counts at its full weight (`getUnequippedWeight`: the game's
  `getActualWeight` is the empty bag's), so a full duffel no longer overloads a trip as 1 kg.
- **Shelf food stays out of the freezer** (2026-10-17, play report): cans and snacks were going into
  the freezer because it already held food (the contains and category steps took any container),
  and food that takes a year to rot (ramen, mac and cheese, oats, pet food) counted as perishable.
  Now only fresh food that rots within 90 days (`BU.LONG_LIFE_DAYS`, `BU.wantsCold`) is sent to a
  fridge or freezer, by contains, category or Suggest; anything else goes there only by a rule or a
  tag. The nearest-free fallback and the new filter also recognise modded fridges and freezers by
  name (`isCold`), not only the vanilla types.
- **Trips stop at Heavy Load 2** (2026-10-17, user asked; sandbox Heaviest Load, `BU.loadBudget`):
  the game's Heavy Load moodle is the load over the max weight (level 1 over 1x, 2 over 1.25x, 3
  over 1.5x, 4 over 1.75x), and a run now never loads past the chosen level (default 2: 1.5x).
  Each item is costed where it rides: in the worn bag with the best weight reduction that has room
  (its weight x (1 - reduction), as the game counts a worn bag's contents), else in the hands at
  full weight; `BU.trip` assigns the bag (`item.into`) and the run puts it there. Bags only carried,
  not worn, are not used. Replaced: bagged items counting as free, and one item always taken however
  heavy; an item that cannot fit even on an empty load is left and reported ("too heavy to carry
  without going past the load limit").
- **Categories from an item, and the same set again** (2026-10-19, user asked): right-clicking an
  item in a world container's loot window now has the container's Categories submenu under Base
  Unloader, as the world and loot-window icon menus do (the shared `worldSource` check: not a bag,
  floor, body or vehicle). The last categories set by hand (a toggle or "Categories from what is
  inside"; Auto-tag and clearing leave it alone) are remembered per save (`store.lastTags`), and
  every category menu, the window's too, offers "Same categories as last: Food, Cooking" on any
  other container, which replaces its categories with that set (`BU.noteTags`, `BU.lastTagsFor`,
  `BU.applyLastTags`). Tag one cupboard, then one click per cupboard for the rest.
- **Off limits** (2026-10-21, user asked): any container can be marked "Off limits: only what I drag
  here" from the window's right-click menu or the world, loot-window icon and item menus (last
  entry, after the categories), and lifted again with "No longer off limits". Kept per save by key
  (`store.offLimits`). The resolver leaves an off-limits container out of every stage but a rule
  and a one-off: no laundry, bin, freezer, already-has-some, category tag, has-the-category or
  nearest-free picks, so a fridge marked off limits hands fresh food to the next fridge and its
  own tags are ignored. Suggest and Auto-tag skip it too. The window shows "(off limits)" by the
  name, greyed. Unlike Hide, it changes where things go, not what is listed.
- **Clear every container's categories** (2026-10-21, user asked): the window's container
  right-click menu has "Clear the categories of every container in this base" while any container
  in it is tagged. A Yes/No dialog names how many; Yes clears the tags of every container the
  window scanned, hidden and off-limits ones too (`BU.clearTagsOf`, `BU_Window:clearAllTags`).
  Containers in other bases, type assignments and the remembered "same categories as last" set
  are left alone.
- **The base is the zones you draw** (2026-10-24, user asked: runs kept going into the houses next
  door): base zones within reach of the source (sandbox Zone Reach, default 40 tiles) are the base,
  and only containers inside them are listed and used. The zones are Base Unloader's own
  (`store.zones`, `BaseUnloader_Zones.lua`), drawn with the game's click-and-drag zone tool
  (`BU_ZoneDraw` derives `ISAddDesignationAnimalZoneUI` and saves the rectangle itself, so nothing
  becomes an animal zone and pens never count). A first version read the animal zones; the user
  chose own zones after reading Home Inventory Improved. **Base zones...** on the world menu and a
  **Zones** button in the unloader window open the zone window: every piece listed with its size,
  floor and distance, Draw / Rename / Walk there / Remove, all pieces lit on the ground with their
  zone's name. Pieces with the same name are one zone (an L-shaped house is two rectangles), each
  side 1 to 60 tiles (`BU.ZONE_MAX`). A zone counts on its own floor and Floors Searched above and
  below, so one drawn round the ground floor takes in the upstairs; a zone drawn on a floor wins
  there (`BU.areaAt`). Two far-apart pieces with one name stay apart: only the pieces in reach come
  along (`BU.nearAreas`). With no zone in reach, the old building-plus-radius search is used, under
  a "no zone drawn" heading that says to draw one.
- **Base inventory** (2026-10-24, from Home Inventory Improved, `BaseUnloader_Stock.lua`): **Base
  inventory...** on the world menu opens a window of everything stored in every base zone
  (containers, bags in them three deep, the floor), one row per type per container with its icon,
  category, count, zone and container. Search in everything or one field, click a header to sort
  (again to reverse), Refresh to count again. Hover a row to light its container up, double-click to
  walk to it. Counts are kept per piece in the save (`store.stock`, `S.refreshStock`), so a zone out
  of range keeps its last count, shown grey with its age. Counted when the window opens and when a
  run ends.
- **How many at base** (2026-10-24, from Home Inventory Improved): right-click items of one type and
  the item's menu says "At base: 12 (House 8, Shed 4)", or "None of these at base", from the kept
  counts; click it for the base inventory searched for that item. Only once a base zone exists.
- **Smarter Storage names** (2026-10-24): a container with no name of ours or the game's takes the
  name Smarter Storage gave it (`SmarterStorage_Name` in the object's mod data).
- **Zones and tags in the window** (2026-10-24, user asked): the container list goes zone by zone,
  nearest first, each a strong band with its container count, then "Tagged (n)" in blue and "Not
  tagged (n)" in grey under it (the room headings went: the room is on each row's second line). A
  tagged row has a blue stripe and tint and its categories in blue; an untagged one reads "no
  categories".
- **Smarter default placement** (2026-10-25, user: tools and materials went into kitchen cabinets,
  random things into bins). One-offs, rules and tags are unchanged; what changed is what `BU.resolve`
  infers when nothing says. Bins, dumpsters and composters, appliances (`BU.APPLIANCE_WORDS`: stoves,
  ovens, microwaves, toasters, coffee makers, barbecues, fireplaces, vending machines, tills, post
  boxes, troughs and hutches; the dryer) and the washer and laundry cart are never inferred into, so
  "already has some" and "has the category" no longer read a town bin's junk. Rooms count now
  (`BU.ROOM_FIT`, row `roomId`): each category has rooms that suit it (tools: garage, shed, storage,
  basement...) and rooms that clash (tools: kitchen, bathroom, bedroom, living and dining room). The
  last stages became one best fit: a suiting room, then the house's own loot of the category, then a
  kind of container that suits it (`BU.KIND_HINTS`, now also for Cooking, Household, Mechanics,
  Paint, Gardening and others), then the nearest; the window says "suits the room" or "suits the
  container". A container nothing was put in yet holds the house's loot, so its contents count only
  where the room does not clash (a screwdriver in a kitchen drawer no longer pulls every tool there).
  Containers the player has used (`store.touched`, set by a run's deliveries and by any drop by hand
  into a base container, via a wrap of `ISInventoryTransferAction.transferItem`) count first: their
  contents are the player's own arrangement, clashing room or not. In a base you built (no rooms) the
  kind of container decides. When only clashing rooms have space, the nearest of them takes it
  ("nowhere better") sooner than it staying in the car. Suggest reads the base the same way.

## 1.3.0 - 2026-10-17

- **Review 2026-10-22** (`plans/review-2026-10-22.md`): a put-away run ("what I am carrying") that could not
  deliver an item re-routed it to the same container every tick and froze the character; the run now gives up on it
  (`giveUp`, `state.gaveUp`) and an empty step counts toward the stuck check (`stall`). A type rule now comes before
  the "already holds one" and freezer inferences (a rule for hammers never won while any shelf held one); laundry and
  rubbish still come first, a rule for shirts being for clean ones. Hidden containers are no longer inferred into by
  kind (a hidden fridge took all fresh food, a hidden bin all rubbish); a tag on one still counts. A run started on a
  glove box or seat resumes there, not on the trunk (`saveSource` keeps the part id). Whole-category rules (`cat:`),
  which nothing set any more but `suggest` still obeyed, are gone from `destinationOf`, the window's menu and, on
  load, from the save. "Same categories as last" is forgotten when a game starts and remembered only when a tag is
  ticked on, not after a tick-off.
### New

- **Companion link** (`DanTraits_Telemetry.lua`): the telemetry file is written while the companion app
  is running, not only in debug mode. The companion (its own repo, `pz-companion`, grown from the old
  `tools/dashboard.py`) rewrites `~/Zomboid/Lua/companion_link.txt` every 5 s with the unix time; the
  mod reads it every 10 s and treats a stamp under 60 s old as alive. The command channel (give, set
  health, run Lua) stays debug-only, and the snapshot now carries `debug` so the companion knows when
  to show it. Multiplayer: still off. `tools/dashboard.py` and `Dashboard.bat` are gone from this repo.
- **Home**, for everyone (sandbox option Home, `DanTraits_Home.lua`, minute order 11): where you
  sleep most nights becomes home. Each night Vitality scores (not a nap, not in a vehicle) is filed
  where the character fell asleep, the building's footprint (`IsoGridSquare.getBuildingDef`) or
  the spot in the open; three of the last seven nights in one place make it home, with a notice,
  and when more of them are somewhere new home moves there (ties go to the newer place). Nights at
  home count up (half strength at three, full at seven; a night away does not take them down).
  At home (the footprint plus four tiles, or twenty tiles of a camp), awake: boredom, unhappiness
  and stress ease each minute, a night slept there scores up to +0.05 (the `nightQuality` hook),
  and `ISReadABook` runs up to a tenth faster. Two days away and you miss it: over the next day the
  strength climbs with an unhappiness floor of 15; walking back in takes 15 unhappiness and a
  tenth of stress off at once, with a notice. New moodle **Home** (Settling In / At Home on the
  good side, Missing Home / Homesick on the bad), the 21st fed from `DanTraits_Moodles.lua`.
- **Homebody (-2)**, new trait: home does twice the good (the drains, the night bonus at +0.1,
  reading a fifth faster); misses it after a day away, with a floor of 30, stress on top and
  nights slept away at -0.1. Not with Nomad.
- **Nomad (+3)**, new trait: no home, nothing missed, nothing tracked; a night slept with no
  building around (outdoors, a tent, a car) scores +0.1. Not with Homebody or Settled.

- **Laundry**, for everyone (its own sandbox page, Vitality: Laundry; master switch LaundryEnabled;
  `DanTraits_Laundry*.lua`, design and as-built notes in `plans/laundry.md`). Each garment keeps a
  little state in its mod data (`DTL`), made the first time it is seen.
  - Hand washing has floors, moved here from Dan's Vanilla Fixes: each patch of blood and dirt only
    comes down to 40% without soap, 20% with soap or cleaning liquid; a carried **washboard** (new
    item; loot, a carpentry recipe or a Carving 2 recipe) makes it 25% / 10% for a scrub half as
    long again. A wash with nothing to gain is refused with the reason. Only a washing machine gets
    clothes fully clean. Take A Bath And Shower's bath wash keeps the same floors.
  - Wringing stops at 50% wet (shoes 70%). Worn clothes keep 25% of the game's drying each minute
    (sandbox Drying on the Body; the game dries a soaked shirt on the body in about 20 minutes,
    measured in play) and every hour worn damp adds 25 odour. A garment 30% wet or more for 6 hours
    (worn hours x1.5) turns musty until washed.
  - Odour from wear, hard work and heat, by layer (against the skin full, outer layers half,
    accessories none). Moodle **Stale Clothes** (odour 50: +0.5 unhappiness an hour, to 20) and
    **Musty Clothes** (musty or 80: +1 an hour, to 30); on its good side **Fresh Clothes** when
    everything worn (shoes aside) is clean, dry and under odour 15 (-0.5 unhappiness and -0.01
    stress an hour) and **Line-Dried** when half of it dried on a clothesline in daylight since its
    last wash (twice that). Germaphobe x2 both ways, and stale clothes count as dirty for its
    clothing share. A musty garment over a wound counts as dirty clothing for infection. Freshen up
    clothes at a water source for clean but stale garments.
  - Blood left 3 days sets into a stain (half of it, at most 20%: under the game's bloody line)
    that no wash, machine included, gets under; **Bleach stains out** at a water source (0.1 L a
    garment). Each wash may take a condition point (hand 1%, washboard 3%, machine 4%, bleach 25%;
    never a hole, never under 1). Washing machines are watched while they run near you.
  - Dry by the fire at a lit campfire, fireplace, barbecue or stove. Clotheslines: the pulley
    posts in yards each get a container of 15, and **Put up a clothesline** (two long sticks,
    planks or saplings and two rope, twine, strips or wire) places a five-tile line like the map's;
    lines dry by the weather and air odour down to 30 in daylight; rain soaks them.
  - A worn poncho takes the blood and dirt for the parts it covers; the garbage bag poncho tears
    as it is used: 20% for a condition point each minute blood or dirt lands on it (or on the
    clothes under it), 10% each ten minutes of hard work or heat (a rough no-skill recipe added). **Fabric protector** (new item) and **fabric
    wax** (two candles and a tin) halve what a garment takes, for about three washes.
  - Tooltip lines on garments; a debug-only `laundry` dashboard command for play-testing.
- **Laundry traits** (`DanTraits_LaundryTraits.lua`, through laundry's hooks, so they do nothing
  with laundry off; each has its own icon):
  - **Sweaty (-2)**: sweat odour x1.75. **Cool Customer (+3)**: x0.5 (odour from wearing clothes
    damp is not sweat and is not changed). Not with each other.
  - **Slob (+2)**: the laundry moodle is not shown, so neither Stale/Musty nor Fresh/Line-Dried
    touches mood; musty clothes still count for infection. Not with Germaphobe or Homemaker.
  - **Homemaker (+4)**: a hand wash uses the washboard's floors and takes odour out without soap;
    a washboard's floors are halved; every wash's fabric wear chance halved (machine and bleach
    too); Line-Dried x1.5. Not with Slob.
  - **Sensitive Skin (-2)**: each worn garment against the skin (shoes aside) that is damp (30%+),
    musty (counts 2) or never washed holds discomfort at 20, +10 for each more, up to 50, awake,
    with a notice. The starting outfit is marked washed (`ok` in the garment's state, a starting
    kit); a tooltip line names a never-washed garment.
  - Other traits: Nomad x0.5 on Stale/Musty mood (rate and cap); Homebody x2 on Line-Dried when
    most of it dried on a clothesline at home (`sh`); Asthma +0.08 airway irritation a garment
    bleached indoors (`DanTraits_AsthmaFumes`: dust mask halves, gas mask stops); Fear of Blood
    +0.05 stress a bloody garment washed or bleached; Bad Back +0.06 load a garment scrubbed on a
    washboard (`DanTraits_BadBackStrain`, the same load and notices as a heavy pack).
  - Laundry's hooks: `laundryOdour`, `laundryMood`, `laundryFresh`, `laundryMoodle`,
    `laundrySkilled`, `laundryAtHome`, `laundryWashed`, `laundryTooltip`.
- **Sandbox pages**: the options are split into Vitality: General, Health, Daily Life, Laundry and Reading.
  Option names are unchanged, so saved settings keep their values.

### Changed

- **Reading: immersion.** The stress and unhappiness a page takes off now climb with how long you
  have been reading without stopping. A sitting's first pages give 0.4 of the page's rate; it
  climbs over the first hour (20 minutes for a comic, magazine or newspaper) to 1.3 and stays
  there. Boredom is untouched: a page is a page. Put the book down and pick the same title up
  within 15 game minutes and the sitting carries on from where it was (a zombie at the window
  does not undo an hour of reading); longer, or another title, starts cold. A chapter at a time
  (30 minutes) averages about 0.6 of the old rate; a three-hour sitting about 1.15, so an
  afternoon lost in a book does more than the same pages in snatches. `R.IMMERSION_*` in
  `DanTraits_Reading.lua`; the sitting is kept in the character's reading data (`sitting`).
- **Germaphobe** gives 8 points (was 4).
- **Bad Back** and **Bad Knees** give 5 points each (were 4 and 3); **Set in Their Ways** gives 4 (was 2).
- **Pace Yourself** costs 4 (was 2): a tenth of the endurance on swings and sprints was too cheap at 2.
- **Blacksmith Knowledge** (the pickable `base:blacksmith`) adds +1 Short Blunt to its XP boosts and costs 7 (was 6); recipes unchanged.
- **Handy** can be taken in the 20s again (no longer in In Their 20s' `MutuallyExclusiveTraits`), at vanilla's 8 points, but gives the 20s none of its four starting levels: Carpentry, Maintenance, Carving and Masonry are shown greyed on the creation screen and taken back at spawn (`handyLevels` in the band table, through `DanTraits_AgeLevels`), and those four skills train x1.5 instead (`handyXp`, in the `Events.AddXP` handler, multiplying with the band's other factors; vanilla's +75% boost on them stays). The 40s and 50s keep their +1 Carpentry. (It cost the 20s 10 for three days of this cycle.)
- **Gym Regular, Meal Prepper and Early Riser cost 2 in the 40s and 3 in the 50s** (1 everywhere else): three +1 / +2 rows in the age price table, shown in red beside the cost.
- **Rough Night less often.** A night's hours half was hours slept over 7 (5 or 9 with the sleep
  traits), but the game wakes you when tiredness runs out, so a half-tired character slept about
  four hours, woke rested and still scored under 0.8; a lit room or one wake then tipped it into
  Rough Night (any score under 0.75). The hours half now takes the larger of that and the share of
  bedtime fatigue cleared by morning (`vitNightBedFatigue`, the highest at the start of any sleep
  that night), when bedtime fatigue was at least 0.1. Four hours from half tired to rested is a
  full night; an alarm at 0.4 after going to bed at 0.8 still counts by the hours.
- **Alcohol withdrawal raises anger**, the way a Smoker's craving does (`DanTraits_Dependent.lua`):
  each ten-minute tick sets a held level (`alcAnger`) climbing 0.1 towards a floor of 0.3 x
  withdrawal strength while craving and 0.6 x from the shakes on, and every frame keeps the anger
  stat at or above it against vanilla's drain. Asleep, sated by a drink or cured, the held level
  is taken back off the stat. At the starting meter (0.5) that is Irritated, then Annoyed; at a
  full meter Annoyed, then Angry, with everything `DanTraits_Anger.lua` gives the moodle. The
  craving and shakes moodle texts say so. The hold runs only for a character with the trait, or
  with a hold still to take off (the trait just gone): it ran for everyone, writing `alcAnger = 0`
  into every character's mod data every ten minutes (review 2026-10-16 A2.22; pinned in
  `tests/test_alcoholic.lua`).
- **Arthritis** starting kit (Starting Medication) adds a quarter bottle of prednisone (5 of 20
  pills) beside the painkillers.

- **Smoke gets into your clothes** (`DanTraits_Smoker.lua`): for six hours after any cigarette, cigar or pipe, habit or not, worn clothes go stale half as fast again (x1.5 on the laundry odour rate, on top of Sweaty or Cool Customer).
- **The headache after a concussion feeds Migraine** (`DanTraits_Migraine.lua`, `DanTraits_Hallucinations.lua`): the post-concussion headache (`DanTraits_ConcussionLateStrength`, which outlasts the score) was read by nothing; it now adds up to 2.0 to the migraine chance, beside the concussion itself, and keeps Schizophrenia's panic bouts down the way the concussion does.
- **Hangovers and dehydration know each other** (`DanTraits_Dehydration.lua`, `DanTraits_Migraine.lua`): a hangover builds the dehydration load on its own (Thirsty's pace times its strength; drinking water still drains it, slower), a hangover starting on a dehydrated body is up to half as bad again, and Migraine's thirst trigger reads the hours-long load as well as the moment's thirst.
- **Heart Condition feels the blood, the iron, the fever and the cold** (`DanTraits_Heart.lua`): strain builds half as fast again with half the blood volume gone, up to half as fast again at a full iron deficit (Anaemic) or a full wound-infection fever, and a cold body (soaked, a night without a fire: 36 C down to 34) builds strain like cold air does, indoors or out.
- **Arthritis: morning stiffness** (`DanTraits_Arthritis.lua`): getting up from a night's sleep adds 15 to the joints' stiffness floor, fading over half an hour; a coffee or tea in that half hour halves what is left; a nap adds nothing; the floor never passes a full flare's 45.
- **Anaemic: coffee with your iron** (`DanTraits_Anemia.lua`): while caffeine is working (Sleep's six-hour clock), a meal or an iron pill gives half the iron, so the pills are best timed away from the coffee.
- **Sensitive Skin burns and stings** (`DanTraits_Sunburn.lua`, `DanTraits_LaundryTraits.lua`): the sun burns a sensitive skin in two hours of full sun, not three (stacking with a tan and Outdoorsman), and bleaching a garment stings the hands (15 discomfort a garment, with a notice).
- **Resilient beats the Knox virus once, 10% by default, less when Run Down** (`DanTraits_Knox.lua`, sandbox): the Knox Survival Chance is 10 by default (was 25; the option still runs to 100, so a save made before keeps its stored 25 and logs no error); a Run Down body (Vitality) has down to half of it, a fit one the full value, never more; it is beaten once only, and a second infection is not rolled, says so, and runs its course in six hours.
- **Tinnitus is read by the rest** (`DanTraits_Tinnitus.lua`, `DanTraits_Migraine.lua`, `DanTraits_Hallucinations.lua`): while the ears ring, a migraine is likelier (+1.5), Schizophrenia's whispers come easier (+0.15) and a night slept through it scores 15% lower.
- **Brittle: a bone score** (`DanTraits_Brittle.lua`): the fracture chance follows the bones (a fifth to start, a tenth with strong bones, three tenths with weak); they drift down 0.02 a day, regular exercise (Vitality) holds the drift, and dairy, greens and eggs put some back, at most 0.06 a day. Brittle with Lactose Intolerance pays for its calcium in cramps. Console `brittle bone [0..1]`.
- **Home is a comfort for Spiraling and a rest for MS** (`DanTraits_MDD.lua`, `DanTraits_Spoons.lua`): a depressive episode's floor eases by up to 10 at home (Homebody doubles it), and true rest at home gives MS up to half as many spoons again, under the same daily cap.
- **A Really Bad Day draws on the new systems** (`DanTraits_BadDay.lua`): the night's drinking leaves the body half dehydrated, in the summer months you fell asleep in the sun (head, neck and forearms burnt for twelve hours), and the kit next door holds a stale, never-washed t-shirt and jeans beside the disinfectant and bandage.
- **Arthritis and Old Injury feel the storm coming** (`DanTraits_Arthritis.lua`, `DanTraits_Util.lua`): the joints flare to at least 0.4 while a storm, heavy rain or a blizzard is forecast to start within twelve hours and it is not raining yet (Migraine's storm reader, now shared from Util as `DanTraits_StormComing`); Old Injury reads the same joint factor.
- **Nocturnal asthma and the night low** (`DanTraits_Asthma.lua`, `DanTraits_Diabetes.lua`): a night slept on an irritated airway scores lower (up to 30% at full irritation), and a diabetic low under 55 while asleep wakes you drenched in sweat, once per low, and costs that night 30%.
- **Wheat and dairy are junk to the diet score for the intolerant** (`DanTraits_Gluten.lua`, `DanTraits_Lactose.lua`): bread or cheese no longer scores "fresh, cooked" for a character it makes ill; it grades as junk.
### Fixed

- **A drink counted once per tick, not once per drink** (`DanTraits_Diabetes.lua`): vanilla calls `ISDrinkFluidAction:updateEat` on every tick of the action and once more from `complete()`, and the `drink` and `alcoholDrunk` hooks fired on each call. Delicate Stomach got +10 food sickness per tick of a beer (Nauseous in ten ticks), Caffeine to Sleep saw a mug of coffee as a run of tiny doses (minutes of caffeine hours instead of six), Lactose Intolerant got a halo and a story line per sip, and Vitality logged a meal per sip. The wrap now sums the sips on the action and reports once, with the litres, when the drink completes, is stopped, or the fluid changes; `alcoholDrunk` carries the litres (Delicate Stomach doses pro rata to a 0.33 l bottle, capped at one); Lactose notifies only on the first dose of a brewing flare.
- **A fainting driver's car never stopped** (`DanTraits_Faint.lua`): the engine was cut through the `vehicle shutOff` client command, which B42 does not handle (its own exit-vehicle code has that line commented out), with `car:shutOff()` only as a fallback for a thrown error. Now the direct call, as vanilla's shut-off action does. New `tests/test_faint.lua`.
- **Antibiotics taken before an infection showed were thrown away** (`DanTraits_Infection.lua`): while a wound was only contaminated the dose count was zeroed every minute, so a course started on a dirty bite read as a fresh count when the infection showed, and finishing it early left an unfinished course and a relapse roll. The count is kept while any part is contaminated; a wound cleaned before it shows still resets it.
- **A bandage on a hemophiliac soaked at the plain rate** (`DanTraits_Blood.lua`, `DanTraits_WoundCare.lua`): `DanTraits_BloodPartRate` was the raw per-part rate, and the `bloodBleed` hooks (Hemophilia x2.5 under a dressing, Good Clotter x0.75) ran only in Blood's own minute. The export is now the hooked rate, so a hemophiliac's dressing needs changing sooner and a Good Clotter's lasts longer, as the trait texts say.
- **The food classifier misread real B42 names** (`DanTraits_Food.lua`): chamomile was meat ("ham"), so a Vegetarian refused the tea; a turkey egg was meat; gummy fish and worms were meat with full iron for an Anaemic; opened canned soups and anything poppy were junk ("pop"), so Delicate Stomach and the diet grade fired on soup; jelly beans and chocolate-covered coffee beans were greens. Seven `FoodType = Candy` items carried no junk tag at all. Safe words for each, and the Candy and Chocolate food types are junk and fast sugar whatever the name. `tests/fixtures/foods_b42.lua` is the game's food list and the test runs the classifier over it.
- **Diabetes counted any low endurance as exercise** (`DanTraits_Diabetes.lua`): endurance under 0.6 from an asthma attack, angina's recovery cut, blood loss, anaemia or the spoons wall dropped sugar 0.5 a minute for as long as it stayed low, on top of any insulin. Exercise is now endurance going down this minute (Asthma's test), or running or sprinting.
- **Heart Condition fed on its own angina surcharge** (`DanTraits_Heart.lua`): the minute's "endurance spent" included the frame handler's 1.5x swing surcharge during chest pain (and the week's spending stage), so a swing in chest pain fed strain at 1.5x and deepened the angina. The surcharge comes off the minute's baseline as it is charged. Decided and written in the header: what other systems take (an asthma attack, blood loss, the spoons wall) still counts as strain.
- **Epilepsy: an aura that began asleep seized an awake player with no warning** (`DanTraits_Epilepsy.lua`): the notice and the 30-second real-time floor were skipped when the aura started in sleep, so anything that woke the character inside the window (an asthma gasp, a light sleeper's wake, the alarm) ran the countdown out and the seizure came the awake way, unannounced. The first awake minute now gives the notice and the floor. The minute handler also rolled for a new aura during the hour's aftermath, when a head knock multiplies the rate x6; no roll there now.
- **Laundry: a machine wash was marked while the machine was merely running, and a stacked washer-dryer was not a washer** (`DanTraits_Laundry.lua`): every ten-minute tick an activated washer held a garment marked it washed, so load, start, pull the clothes straight out gave odour 0, musty cleared, a wash counted and a wear roll on garments still at full blood. A garment is marked only once the cycle has finished with it (every part at blood 0 and dirt 0, and soaked). `IsoStackedWasherDryer`, which the washer menu already loads, is now read as a washer through its own `isWasherActivated()` and washer drum, so its cycle keeps the mod's bookkeeping (and a set-in stain).
- **Laundry's tooltip strip drew on top of the shared strip** (`client/DanTraits_LaundryClient.lua`): it kept its own `ISToolTipInv:render` wrap at the same place `DanShared_Tooltip.lua` draws, so with Dan's Vanilla Fixes' item info on, every garment with a laundry line showed two boxes painted over each other. The lines now register with the shared strip (`DanShared_Tooltip.add("laundry", 22, ...)`, between Reading's and item info's).
- **Vitality switched off left a sleep debt three systems kept reading** (`DanTraits_Vitality.lua`, `DanTraits_Sleep.lua`): the off branch gave back the carry kilo and zeroed the moodles but left `vitSleepDebt`, which MDD (episode chance x2), Hallucinations and Migraine's sleep trigger read for the rest of the save; and with nothing scoring the night, Sleep's light tally grew for ever. Off now clears the debt and the night in progress, and Sleep drops its tally on waking when there is no scorer.
- **A cancelled meal reached every eat reader at 0%, and Spiraling ignored the portion** (`DanTraits.lua`, `DanTraits_MDD.lua`): vanilla calls `eat(item, jobDelta)` on every cancel and the core wrap passed 0 through; the other readers scale by the fraction and did nothing, but `DanTraits_MddOnEat` took no fraction, so starting a comfort food and cancelling gave three hours of relief. The core wrap now stops at 0%, and the relief is the portion's share of the three hours (a running timer is never shortened).
- **Asthma, MS, Arthritis and Migraines left their state behind when the trait went** (`DanTraits.lua`, `DanTraits_Asthma.lua`, `DanTraits_MS.lua`, `DanTraits_Arthritis.lua`, `DanTraits_Migraine.lua`): a trait taken off mid-game (the console, another mod, a save loaded without it) left an asthma attack, its cough gap and the Airway Irritation moodle on; MS's and Arthritis's stiffness floors on the parts and MS's head pain; a migraine's aura or attack and its moodle (the backlog's stuck Migraine moodle). `DanTraits_Every` takes `{ trait = key, clear = fn }` now: the system runs only while the character has the trait and its clear runs once when that stops (also once at the first sight of a character without it, so a stale save is put right), and the four files register one. The hand-rolled stand-downs in Blood, Infection, Concussion and WoundCare are unchanged.
- **Diabetes: the meter's advice disagreed with the model it summarised** (`DanTraits_Diabetes.lua`): the level-3 correction summed the sugar going in and the insulin working but not Type 1's creep (0.17 a minute, 41 over the four hours a dose takes) or the kidneys dumping sugar above 180, both of which the live model applies, so a Type 1 at 115 with nothing working read "steady" and was at 156 four hours later; and the food forecast behind the splitting advice counted the insulin on board at face value, not at this body's sensitivity. One projection now (`diaProject`, the model's own steps four hours ahead) serves both: the correction aims where sugar settles once everything on board has worked (120 with nothing working is one dose, 400 is five, not seven; 100 with two doses working is "eat"), a reading under the low line is told to eat unless the sugar going in covers it and is never told to inject, and the forecast scales the insulin on board.
- **Sunburn inside a car** (`DanTraits_Sunburn.lua`): the sun gate was `isOutside()`, which for a seated character is the vehicle's square's flag, so three hours of noon driving burnt the head, neck and hands. A seat in a vehicle (`getVehicle()`, the shape `DanTraits_Faint.lua` uses) is shade now: nothing builds, exposure fades as indoors.
- **Brittle rolled a fracture on fire, infection, hunger and thirst** (`DanTraits_Brittle.lua`): the raw damage handler's only gate was 2 damage or more, and B42 reports fire, a wound infection, hunger and thirst taking health off through the same `OnPlayerGetDamage`, so standing in a fire could snap a limb at 20% a report. Only a hit the game reports as one (`WEAPONHIT`, from `IsoGameCharacter.Hit`) rolls now; falls and crashes still come through Concussion's impact hook. The test uses the real damage type (it used "BLUNT", which is not one).
- **Spoons: a nap inside the night window refilled the pool again** (`DanTraits_Spoons.lua`): Spoons closed its own night after an hour awake while Vitality holds a Restless Sleeper's open for three, so a half-hour nap ninety minutes after getting up counted as a fresh morning (a full refill and a second morning notice), which Vitality's scoring of the one night then took back; and a nap zeroed the count of what was spent since the morning, so a night re-scored after one forgave the day's spending. The night now stays open for Vitality's gap (the `nightGap` hook) and a nap leaves the count alone.
- **Small, confirmed maths** (`DanTraits.lua`, `DanTraits_Sleep.lua`, `DanTraits_Age.lua`, `DanTraits_Smoker.lua`, `DanTraits_Vitality.lua`, `DanTraits_Migraine.lua`): Age scaled the night's wake count before Restless Sleeper's free wake came off (by load order), so a 50s Restless Sleeper paid 0.6 of the free wake, and it scaled the morning wake too, so an unbroken night cost the 50s 0.3 of a wake. `DanTraits_AddHook` takes an order now (lower first, default 100): Sleep's free wake runs at 10, and Age scales only the wakes over the one every night has. Smoker's withdrawal hunger went through the `hungerRise` pipeline the next minute and was scaled again by Age and Bottomless Pit; it is told to the pipeline (`DanTraits_DeltaRemember`, as Pace Yourself does). A nap moved Vitality's sleep score though the header (and `plans/spoon-theory-ms.md`) say a nap is not scored; it eases the debt and leaves the score alone now. Migraines counted a painkiller taken before the attack as the attack's first dose (the one-off 10% cut); only a pill taken in the attack (the pain effect rising past what it was, `migMedsSeen`) counts.
- **Infrastructure** (`DanTraits.lua`, `DanTraits_Asthma.lua`, `DanTraits_Infection.lua`, `DanTraits_Smoker.lua`, `DanTraits_Util.lua`, `client/DanTraits_HealthPanel.lua`, `DansVanillaFixes_Coolers.lua`): the three `DanTraits_Later` jobs with no tag (Asthma's cough burst, Infection's undo of vanilla's antibiotic effect, Smoker's dose) shared the one "later" log slot, so after the first failure the other two were silent for ever; each has its tag (`DanTraits_LaterPending` is readable by the tests, which pin them). `DanTraits_PanicDecay` called `stats:get` and `stats:set` bare against Util's own header; both are guarded. The health panel re-wrapped itself when another mod wrapped `doDrawItem` after it and a second world was loaded, and every mod line then showed twice; the inner layer now finds itself inside the outer's call and passes through. Dan's Vanilla Fixes' coolers called the game unguarded every ten minutes and on every inventory refresh (`squareOf`, `airTemp`, `place`, `coolFood`, `label`); every call is guarded, the two-argument `getAirTemperatureForSquare` falls back to the plain one, and the air reads 20 C when it cannot be read.
- **Laundry, smaller** (`DanTraits_LaundryWash.lua`, `DanTraits_LaundryDry.lua`, `client/DanTraits_LaundryClient.lua`, `DanTraits_Bathing.lua`): "Wring" was still offered by the game's own menu between the mod's line and vanilla's (only `isValid` is the mod's) and then silently never started; it refuses with "As wrung out as it will get", once (the header no longer claims it is not offered). Putting up a clothesline could be cancelled by the character standing on one of its own squares (the action re-checks every square is free each tick, and the walk could end on the first wire square): the walk now goes to a square beside or behind the first post, off the line (`L.lineStandSquare`). The clothes you bathe or shower in got the hand-wash floors without Homemaker's; the bath passes it now. A bath still does not count as a wash (the plan did not say it should; noted in `plans/laundry.md` as open, with the starting outfit's day and a half of Fresh Clothes).
- **Reading: a comfort re-read overwrote the finish record's verdict, and two "no glasses" rules stacked** (`DanTraits_Reading.lua`, `DanTraits_ReadingHooks.lua`): a re-read recomputed the verdict at level 0, so a book recorded "loved" became "great" in the tooltip and the journal; the record's verdict is kept. And ReadingHooks had a glasses list of its own (only `Base.Glasses_Reading` counted, for every 40s and 50s character) beside the Reading Glasses trait's rule, so the two disagreed about prescription glasses. One rule now: the trait's `DanTraits_NeedsGlasses`; the small-print extra on a page applies to whoever it says needs glasses.

- **A crash was judged against whoever came next** (`DanTraits_Concussion.lua`): the car's top speed, a crash waiting on the speed after it, the head's last reading and the minute's strain flags were module state, tied to no character, so a multiplayer respawn or a second split-screen player in the window after a crash would have been knocked for it. They are per player object now (a weak table); a character that is gone takes its state with it.
- **The clocks ran for player 0 only** (`DanTraits.lua`, `DanTraits_Util.lua`): the minute and ten-minute drivers ran every system for `getSpecificPlayer(0)` while the frame driver ran every local player, so split-screen player 1 got the frame systems and the delta pipeline but no minute system, pain floor or moodle. They run for every local player now, each once. `DanTraits_FloorUp` booked its floor flag on player 0 whatever stats it was handed; it books it on the player the drivers are running for (`DanTraits_RunningFor`).
- **"Read a chapter" on a multiplayer client** (`client/DanTraits_ReadingClient.lua`): the server rebuilds a timed action from `ISReadABook:new`'s own parameters, so the chapter flag set after `new()` never reached it and the server read the whole book, finishing the title when the client's chapter ended. The option is not offered on a multiplayer client; singleplayer and split-screen keep it. The laundry action's singleplayer shape (all the work in `perform()`, no `complete()`) is written down in its header and in `plans/multiplayer.md`.
### Other mods

- **This Is Your Life** (Workshop 3773911887): the age traits work in its Personnel Assessment
  folder (reported on the Workshop page). The folder lists every trait with a cost above or
  below zero straight from the game's definitions and greys the ones the vanilla screen would
  not offer, so In Their 30s (cost 0) never appeared, every other trait sat greyed as
  "unavailable with the current game settings" until an age was picked, and Approve and Continue
  only checked the points. `DanTraits_TIYL.lua` now takes the rows the vanilla screen would hide
  out of the folder (the gate, the other ages' traits, retired traits), puts In Their 30s at the
  top of the positive list, writes the age surcharge under a trait's cost, and holds Continue
  (and a controller's A) until an age is chosen. Everything else (points, Major Skills, Random,
  saved builds) already went through the hidden vanilla screen. The hide rules moved into one
  function in `DanTraits_Client.lua` (`DanTraits_Creation.hides`) that both screens use.
- **Project A-Life**: a ringing house alarm filled the error log, two errors a tick for as long
  as it rang (`ALifeInvestigation.lua:89-92`). A-Life's `OnWorldSound` handler asks the sound's
  source `isOutside()` and `getModData()`, and an alarm's source is the game's `zombie.iso.Alarm`,
  which is not an IsoObject and has neither; its `pcall` caught them but B42 logs them anyway.
  The handler is registered by reference, so `DanTraits_ALife.lua` takes it off the event and
  adds it back behind a wrapper that passes a source that is not an IsoObject as nil. Its NPCs
  still hear the alarm. The load line now reads `..., sound true; hits 3/3`.

### Reading for pleasure (built in Dan's Vanilla Fixes 2026-10-12, moved into Vitality 2026-10-15)

Reading was a vending machine: ten minutes, a fixed drop in boredom, stress and unhappiness at the
end, once per title. Now it is something to carry on a run (design and as-built notes:
`plans/reading.md`; its own sandbox page, Vitality: Reading, with a master switch).

- **Every vanilla title is tagged**: 1,177 books, 224 comics and 167 magazines get a genre family
  (18 of them, folded from the game's 55 book subjects and 24 magazine subjects; comics by the
  words in their titles), a page count (softcovers 180-380, hardcovers 250-500, serious reading
  300-650, kids' books 24-64, comics 24-48, magazines 60-140, newspapers 12-40, each title its own)
  and a hidden quality of one to five stars, most at two or three. The table is generated from the
  game jar by `DanTraits/tools/gen_reading_data.py` (a bytecode walk of the `Book`,
  `ComicBook` and `Magazine` registries), with hand fixes in `DanTraits_ReadingBooks.lua`.
- **Long reads.** A novel is 1.5 minutes a page, picture media half a minute, scaled by the server's
  own Minutes Per Page; Fast Reader, Slow Reader, reading glasses, sitting and other mods' wraps
  carry over, because the time is scaled from vanilla's own answer. A 350-page novel is about nine
  hours, six with Fast Reader. The relief arrives **per page** (a novel's vanilla totals spread
  over 300 pages, so a long book gives more; comics, magazines and newspapers keep their totals)
  and vanilla's lump at the end is cancelled. Stats stop at zero, as before.
- **Bookmarks.** Progress is kept per character per title and on the copy; a read that stops
  resumes where it was, on any copy. Right-click **Read a chapter (~30 min)** reads a chapter's
  worth and stops, without the title being marked read.
- **Taste.** Each character likes one family and dislikes another (never Kids or Humor), hidden
  until about 30 pages in a family bring a notice: "You're really into this.", "Not your kind of
  book." or "It's fine." A liked book does x1.25, a disliked one x0.5 and adds a little boredom
  every twenty minutes. The tooltip shows the genre, the verdict once known, the pages read of the
  total, and your verdict after finishing.
- **Good Read**, a new moodle (Moodle Framework), on finishing a book: Good Read, Great Read
  (four or five stars, or a liked genre) or Loved It (both, with a quarter more strength). It
  lasts about two days (48 hours) for a novel whatever its quality, 12 hours for a comic or
  magazine (never above Good Read; nothing for a newspaper), and carries **one buff, set by the
  genre**, which its description names with the hours left ("Horror: panic fades faster. About
  41 h left."). Stat buffs: Horror eases panic, Thrillers stress, Romance and Humor low moods,
  Popular Fiction and Kids boredom, Classics boredom and low moods, Faith stress and low moods,
  True Stories panic and stress, Westerns brings stamina back faster. XP buffs (+5%, only when no
  skill book's multiplier is running): Sports Fitness and Strength, Sci-Fi Electrical and
  Mechanics, Science First Aid and Foraging, History Aiming and Reloading, Fringe Trapping and
  Sneaking, Arts Carving and Pottery, Self-Help Cooking, Farming, Carpentry, Tailoring and
  Maintenance. Serious Reading makes books read a tenth faster. Every buff scales with the
  moodle's strength. Only one runs at a time: a new finish takes over when it is a higher level,
  or the same level with more time to run; otherwise the running buff stays as it is.
- **Re-reads** give a fifth of the drip in the liked family only (sandbox switch), and no moodle.
- **Real books**: about 200 titles from before July 1993, title and author only, with their real
  page counts and a quality by hand. A novel in loot has an 8% chance (sandbox) of being one from
  the same genre; it is named like a vanilla book and read-tracking works on it unchanged.
- **This Is Your Life**: books you finish and tastes you find out go in its survivor journal, as
  dated lines ("July 12, 1993 - Finished "Jurassic Park". Loved it.").
- Books from other mods get a neutral fallback (Popular Fiction, 120 pages, three stars, no moodle).
  Skill books, recipe magazines, fliers, brochures and the old newspapers are untouched.
- Multiplayer: the stat changes run on the client that owns the character, as vanilla's do;
  built for it (no wrap of `new`, `complete` handled on the server) but not yet tried on a server.
- **Vitality's say** (`DanTraits_ReadingHooks.lua`): a page does 15% more good at
  home by the home's strength (30% for a Homebody), half as much when concussed (and takes a
  quarter longer), and a Really Bad Day's first day gets a quarter more comfort from any book.
  In their 40s a reader without reading glasses takes a tenth longer per page, in their 50s 15%.
- **Moved from Dan's Vanilla Fixes** on 2026-10-15, so it ships with Vitality: the files are
  `DanTraits_Reading*.lua` (core, action, books, data, client, This Is Your Life), the API is
  `DanTraits_Reading` (was `DVF_Reading`), the options are `DanTraits.Reading*` on the Vitality:
  Reading page, and the text keys are `IGUI_DanTraits_*`. The save keys (`DVF_Reading` on the
  character, `DVF_ReadPages` on a copy, the `IGUI_DVF_BookTitle_` prefix of a real book) keep their
  old names, so bookmarks and real books in a save carry on. The tooltip strip is shared:
  `DanShared_Tooltip.lua` ships in both mods, identical (`deploy.py` refuses to deploy if they
  differ), and draws one strip whichever loads first.

### Laundry: load the washer in one click (built in Dan's Vanilla Fixes 2026-10-09, moved into Vitality 2026-10-15)

- Right-click a washing machine (or a combo washer/dryer set to wash, or a stacked pair's
  washer): **Put dirty clothes in the washer (N)** walks you over and moves every garment you
  carry that the game calls Dirty or Bloody, bags included, into it with the game's own
  transfer actions. What you are wearing stays on. Greyed with the reason when nothing you
  carry needs it or the machine is running.
- `DanTraits_LaundryWasher.lua` (was `DansVanillaFixes_WasherClient.lua`); the option is on whether
  or not the laundry rules are.

### Dan's Vanilla Fixes: item info in tooltips (2026-10-13)

Our own take on the parts of Better Item Info worth keeping (that mod replaced the item tooltip
and hid every Dan's Vanilla Fixes line under it). New sandbox page Dan's Vanilla Fixes: Item Info.

- **One strip** under vanilla's tooltip for every line
  (`DanShared_Tooltip.lua`, `DanShared_Tooltip.add(id, order, fn)`, shared with Vitality since the
  reading move): the reading lines (genre,
  pages read of the total, verdict), the item info below, then the collection line. The
  reading and collection lines used to be two strips that drew over each other.
- **Read time left** on skill books and on the novels, comics and magazines the reading overhaul
  handles: "Time to finish: about 3 h 40 min", from the read action's own duration, so Fast and
  Slow Reader, glasses, sitting, Anger, Home and the age traits all count. Nothing for a volume
  above your level + 1, for the illiterate, or one read through.
- **Uses left** on drainables ("Uses left: 7 of 20"); batteries and anything that runs on one
  show a charge in percent.
- **Weapon numbers by skill** (`DansVanillaFixes_ItemInfo.lua`): the skill it trains and your
  level, then damage from level 1, critical chance at 2 (vanilla's 3 a level), attack speed and
  reach at 3, knockback and endurance per swing at 4; firearms by Aiming (damage, critical
  chance, accuracy, range and noise). Maintenance 1 adds the condition in numbers, Maintenance 2
  how often a hit wears the weapon (vanilla's 1 in chance + 2 x the maintenance mod). Sandbox
  Weapon Numbers Need Skill off shows them all from the start.
- **Clothing**: the body parts covered, four a line, and for a garment you are not wearing how
  its insulation, wind and water resistance and running and combat speed compare with what you
  wear in that slot, one line each, green better, red worse (vanilla already compares bite,
  scratch and bullet defence).

### Dan's Vanilla Fixes: shop cigarettes come full (2026-10-12)

- A cigarette pack is tagged `lessfull`, so the loot roll (`ItemPickerJava.randomizeUses`) leaves
  every one it spawns part-smoked, gas station shelves included. `DansVanillaFixes_StoreStock.lua`
  fills packs back up on `OnFillContainer` in the rooms vanilla stocks from its retail cigarette
  tables (StoreCounterTobacco, GasStoreSpecial, TobaccoStoreCigarettes): conveniencestore,
  cornerstore, cornerstorecounter, fossoil, gas2go, gasstore, generalstore, liquorstore,
  tobaccostorage, tobaccostore, zippeestore. Packs anywhere else keep vanilla's roll. Only newly
  filled containers; shelves already looted or seen keep what they had.

## 1.2.1 - 2026-10-10

### Fixed

- **No weapon or tool could be equipped in multiplayer** (reported on the Workshop page the day
  1.2.0 went out: the item appears for a frame and is gone, error at ISEquipWeaponAction.lua:297
  from DanTraits_SteadyHands.lua:102). Steady Hands' quicker draw wrapped the equip actions'
  `new()`, and in multiplayer the game reads `new()`'s own parameter names to know what to send,
  then rebuilds the action on the server with them. The wrapper's `(self, ...)` has no names, so
  the server got no character and every equip, unequip and belt action failed, for everyone
  with the mod, trait or not. The quicker draw now shortens `adjustMaxTime` instead (the game
  works the animation speed out from it), and splints are slowed and sped through
  `getDuration`, so no timed action's `new()` is touched any more. `DanTraits_Wrap` refuses
  `new` from now on.
- Changing occupation cannot slip a trait past the age gate (see 1.2.0, Age).

## 1.2.0 - 2026-10-10

### Dan's Vanilla Fixes: a collection checklist (2026-10-09)

Nobody remembers which Carpentry volume is already on the shelf at base. Each character now
keeps a checklist of what they own (design: `plans/collection-checklist.md`).

- **A Collection button** (a clipboard) under the sidebar's buttons opens a window with a tab
  each for Skill Books (a row per skill, a box per volume), Magazines (the ones that teach
  recipes; no seed packets), VHS, Home VHS and CD (by title), Key Rings, Mementos and Tools
  (hand tools, hammers, axes, wrenches and garden tools: about 135), with a search box, a Hide
  collected tick and a count. Items from other mods are listed too.
- **Tick what you have**, in the window or with right-click > Add to collection (Remove from
  collection takes it off). Nothing is ticked for you.
- **Ticking sets the game's Unwanted** on that item for this character: every copy goes grey
  and Take All passes it by. Unticking clears it again, unless it was Unwanted before you
  ticked it. Tapes and CDs are never set Unwanted (it would grey out every tape).
- **The tooltip** of anything on the list says "In your collection" (green) or "Not in your
  collection yet" (grey).
- One checklist per character; a new character starts empty.

### Age, reworked: four decades, felt every day

Age used to show only when something rare happened (blood loss, a concussion, a hangover).
It now sits on the everyday systems. The whole system is written up in `docs/age.md`.

- **In Their 50s (-6)**, a new band: three extra profession levels, and the slowest body.
- **Prices changed sides.** In Their 20s now costs 6 points (it gave 2) and In Their 40s
  gives 2 (it cost 1): youth is the advantage in play, age is the trade for skill.
- **Profession levels** in the main skill are 0 / 0 / 2 / 3 (the 40s had 1; the 30s get
  none, they are the game as it is), and every
  other skill the profession boosts gets one level in the 40s and two in the 50s. Fitness and
  Strength never get age's levels (a Fitness Instructor's main skill is Sprinting). The
  Unemployed get the levels in Maintenance.
- **Every day**, by band (20s / 40s / 50s against the 30s): endurance recovery x1.25 /
  x0.92 / x0.85; Fitness and Strength experience x1.5 / x0.9 / x0.8; scratches, cuts and
  unstitched deep wounds heal x1.5 / x0.9 / x0.8; stiffness fades x1.5 / x0.85 / x0.7;
  night wakes count x0.8 / x1.15 / x1.3 in the sleep score.
- **The 50s on the existing effects:** red cells x0.65, concussion x0.6, hangover x1.5,
  Type 2 resistance +0.2, Brittle x1.5, Arthritis joint factor x1.6, Heart Condition x1.5,
  Handy +1 Carpentry.
- **The mind and the metabolism, by band** (2026-10-07). Any skill under level 3 trains
  x1.2 in the 20s and x0.9 in the 50s; the profession's own skills train x1.1 in the 40s
  and x1.15 in the 50s. Hunger builds x1.15 / x0.95 / x0.9. Caffeine, drink, food sickness
  and daily or course medication clear x1.2 / x0.9 / x0.8: a young body burns through
  everything, an old one holds a dose a fifth longer and a hangover too. Rescue drugs
  (diazepam, painkillers, the inhaler) keep their own half-life.
- **Age pricing.** A trait can cost more or fewer points in a band, drawn beside its cost
  (red dearer, green cheaper) and taken off Points to Spend. Strong and Athletic +2 / +4 in
  the 40s / 50s, Stout +1 / +2, Fit -1 in the 20s then +1 / +2; Fast Learner -1 in the 20s
  and +1 in the 50s; Slow Learner gives a point fewer young or old; Hearty Appetite gives a
  point fewer in the 20s and one more in the 50s. The conditions the 20s band itself softens
  give fewer points young (2026-10-10), so a stack of negatives no longer comes at full price
  while the young body takes the sting out: Multiple Sclerosis and Heart Condition 3 fewer,
  Asthma and Hemophilia 2, Type 2, Anaemic, Smoker and Alcoholic 1. The traits are unchanged
  and existing characters are not affected.
- **Fifteen traits only one age can take.** 20s: Green (-4, the levels only: it does not
  slow experience), Quick Study (+4, now x1.4 under level 5), Bottomless Pit (-6). 40s: Pace Yourself (+2), Settled
  (-4). 40s and 50s: Reading Glasses (-2), Bad Back (-4), Bad Knees (-3), Old Hand (+4),
  Delicate Stomach (-2). 50s: Old Injury (-3), Set in Their Ways (-2), Seen It All (+3),
  Cast Iron (+2), Old Bones Know Rain (+1). Every band has a perk and a flaw of its own. The
  creation screen offers each only to its age and takes it back off if the age changes.
  `docs/age.md` says what each does. New hooks for mod authors: `hungerRise` and `panicRise`
  (stat delta pipelines), `medHalfLife`, `medSideChance`, `medOverAt`, `passOutMinutes`,
  `tripAfterMinutes`, `fearFaint`, `filthStress`, `alcoholDrunk`.
- **Age traits have icons.** The four Age traits are a disc in the
  band's colour with the decade on it; the fifteen age-only traits have a picture each
  (drawn by `DanTraits/tools/make_icons.py`, 18 x 18 like vanilla's).
- **Shorter trait descriptions.** Every trait's creation-screen text is rewritten in
  vanilla's style: two to four short lines, the headline effects only, so the tooltips
  are about vanilla's size. The numbers live in the README and `docs/age.md`.
- **Fixed: In Their 20s did not hide Arthritis or Handy** when the age was picked first
  (the game only checks an exclusion from the side of the trait in the list). The creation
  screen now checks from both sides, for every trait, so one-sided exclusions such as
  Multiple Sclerosis with Athletic and Strong work in either order too.
- **Fixed: a drink showed the Antidepressants moodle** on a character without Major
  Depressive Disorder. Vanilla's drink gives a full antidepressant dose along with the
  beta-blocker and painkiller ones the mod already undoes; the antidepressant timer is now
  put back as well, so only a pill starts it. Antidepressants taken earlier keep working.
- **Everyone carries an Age trait, and the age comes first.** The creation screen offers
  nothing but the four Age traits until one is chosen (In Their 30s at 0 points among
  them); then the rest appears. Next is greyed until then, with the reason as its tooltip
  and on the screen. Random picks an age first. A preset loads as it was and is gated
  after (found in play: loaded onto an empty screen, a preset kept only its age and what
  came after it in the save, because the game read its traits out of the gated lists).
  Changing occupation cannot slip a trait past the gate either (found in play: clicking
  through Blacksmith and Repairman left Blacksmith Knowledge and Inventive on offer, because
  the game puts an old occupation's excluded traits straight back into the lists).
  Age off in the sandbox: no gate and no Age traits. The four exclude each other.
  Default Age now only applies to a character who reaches the world with no Age trait (an
  old save), since nobody picks none any more.
- **The creation screen shows age's levels:** in the Major Skills list, "(+N age)" after
  the skill and the extra bars in blue. The XP rate column counts only the game's levels.
- **Sandbox:** Default Age goes to 59; Profession Levels (40s) defaults to 2; new
  Profession Levels (50s), default 3.
- **Heart Condition** reads the age band instead of the traits, so Default Age and the
  Age switch count for it.

Old saves: nobody's skills change. A character with no Age trait is given the default
band's the first time the save loads. Characters already in their 20s or 40s feel the
everyday effects from then on. A saved sandbox keeps its old Profession Levels (40s).

For mod authors: `DanTraits_AgeLevels(boosts, band, handy, bonus)` and
`DanTraits_AgeRoundBand(age)` are new; `DanTraits_AgeBand` can return 50; Age subscribes
to `enduranceRegen`, `woundHeal` and `nightWakes`, and runs a minute step at order 23.5.

### Hemophilia: punishing, survivable

A neck scratch, bandaged at once and the bandage changed whenever it soaked, killed a
hemophiliac in play (2026-10-05). Three causes, three changes.

- **The bleeding clock is held, not floored.** Hemophilia used to keep an uncovered bleed's
  clock at 5 or more, so every bandage change reset the bleed to 5 however far the old
  bandage had run it down. It now holds the clock where it is while the part is uncovered,
  remembers it under the dressing, and a new bandage carries on from there. A wound whose
  clock a bandage ran to nothing stays closed when the bandage comes off; a scratch can
  therefore end, which it could not before (scratches cannot be stitched).
- **A bandage slows a hemophiliac's bleed to a quarter** (x2.5 the normal bandaged rate;
  it was two fifths, x4).
- **A soaked bandage, or one over a shard, is capped at a plain character's open rate**
  (it was capped at the hemophiliac's open rate, x1.5, so a soaked bandage was as bad as
  none).

On the neck (x3) with the clock at 5, per game minute of blood volume: open 1.8% (as before),
clean bandage 0.3% (was 0.48%), soaked 1.2% (was 1.8%). The cost stays at -10.

### Arthritis: warm clothes and two pills take the edge off a flare

A flare is the stiffness floor rising from 12 to 45 on eight joints, attacks up to 15% slower
on top of the usual 15%, slips 4% likelier, and past half a flare the odd slip throwing the
weapon. Three ways to ease it, none of which touches the everyday stiffness:

- **Warm clothes count.** The cold is now read from the joints' own skin temperature (the
  game's thermoregulator, fed by clothing, wind and wet; normal skin is 33 C, and the cold is
  everything at 23) as the mean over the eight joints, so a bare hand counts against a warm
  leg. The air temperature decides only when there is no reading. `artSkin` in the mod data
  is the mean skin temperature, for tuning.
- **Painkillers halve a flare** while they are in the system (the shared medication system's
  level: about two hours a pill, a few with two). The same bottle that eased the ache.
- **Prednisone cuts a flare to a third** while taken, and now says it treats arthritis; its
  wearing-off notice reaches Arthritis characters too. The stronger of the two counts; they
  do not stack.
- A dosed full flare sits exactly at half, and the weapon-drop line is now "past half", so a
  character on painkillers never throws the weapon. `artWeather` and `artRelief` in the mod
  data show the flare before relief and the factor applied.
- A new Arthritis character starts with a bottle of painkillers under Starting Medication.

### Heart Condition, rebuilt: strain, not a dice roll

In play it never fired: nothing could happen until the Endurance moodle showed, beta
blockers started fully built at a quarter, and a heart attack needed you to keep pushing
through the pain. Ten points for nothing. It is now a strain meter, like Asthma's
irritation, and the trait costs 12 (was 10).

- **Strain** builds every minute from endurance spent, sprinting and running, the Endurance
  moodle's depth, panic from half way up, carrying over capacity and cold air; it drains at
  rest. Age, a smoking habit, caffeine, a Run Down body, a stimulant overdose and every
  heart attack survived (a fifth each, for good) make it build faster; beta blockers make it
  build half as fast. The Chest Pain moodle shows it from 0.4 (Heart Working Hard) and 0.75
  (Heart Pounding); at 1 it is chest pain. `hcStrain` in the mod data; `heart` on the console.
- **Chest pain does something:** no running or sprinting (the game's Restricted Movement
  moodle on an attempt) and swings cost half as much again, on top of the pain floor and the
  endurance recovery at a third. Strain falls back to 0.8, not zero.
- **Pushing on** now includes trying to run or sprint and swinging, not only spending at a
  deep moodle. The heart attack chance a minute is unchanged (8%).
- **A week to recover**, in three stages (the new Weak Heart moodle): endurance recovery
  x0.5 / x0.65 / x0.8, effort (swings, sprinting, running) x1.5 / x1.3 / x1.15, melee damage
  x0.5 / x0.65 / x0.8 (through Arthritis's weaken-and-restore, now shared as
  `DanTraits_WeakenWeapon`). It was a day at x0.6 recovery.
- **Scars:** each attack makes strain build a fifth faster for good; a second attack within
  a day drops health to the floor (10) instead of taking 15. Through the week after, pushing
  on through chest pain is x2 / x1.5 / x1.25 as likely to bring another attack, stage by
  stage (found in play: a second attack was slow to come for a heart that had just failed).
- **Beta blockers halve, not quarter**, and a new character starts on them built up half way
  with one bottle (was fully built, two bottles). While built up, endurance comes back a tenth
  slower, for anyone on them.
- **Nitroglycerin** (new item, 25 tablets): the rescue drug, on the medication system. One
  under the tongue ends chest pain within a minute and halves the strain, then half an hour of
  headache. Two within an hour: the blood pressure drops, faints. Where prescriptions are
  (0.9 of an ordinary one's rate), in a found Pill Caddy, and a new Heart Condition character
  starts with a bottle.
- **Not with Athletic** any more (Fit is still allowed): the endurance pool made the strain too
  easy to stay under.
- The strain feeds nothing else yet; `DanTraits_HeartStrain(player)` reads it.

### Bad Knees: rest is posture

- Walking never rests the knees: the load holds. Standing still eases it as before (0.005 a
  minute), sitting on the ground or a chair, or sleeping, twice as fast, and a seat the game
  would also let you sleep on (a sofa, an armchair) three times as fast.
- Stomping counts: 0.02 of load per stomp, on top of running, sprinting and climbing.

### Take A Bath And Shower: supported

Read against its 42.20 files. Its body wash is the same per-part visual Germaphobe reads
(so the relief comes on its own), its wetness cools Multiple Sclerosis as rain does, its
water temperature moves body heat (a hot bath warms an MS character: intended both sides),
and its bath salts are its own features (a calming salt gives the game's beta-blocker
effect, a happy one the antidepressant effect; MDD's regimen zeroes that one each minute).
Two things needed code, both inert without the mod:

- `DanTraits_Bathing.lua`: a bath or shower washes sun block off (its OnBathingEnd event).
- Dan's Vanilla Fixes, `DansVanillaFixes_Bathing.lua`: the hand-wash floors apply to the
  clothes you bathe in (it washed them to spotless, a little each tick): the soap floor
  with soap or shampoo to hand, the no-soap floor without. Only a washing machine gets a
  garment fully clean.

### Bandits supported, NPC hits count (2026-10-10)

Read against Bandits (`Bandits2`, 42.21) and its add-ons (Bandits Creator, Uncensored Bandit
Lines, Improved AI & Radio Expansion; nothing in those touches us), and Project A-Life 1.3.15.
Both new pieces do nothing without the mod they are for.

- **Bandits and the Hallucinations phantom** (`DanTraits_Bandits.lua`): bandits are zombie
  bodies, and Bandits lists every other zombie for its bandits to target and shoot, and wakes
  every plain zombie it updates. The phantom is taken back out of its lists and parked again
  on every update, so no bandit, hostile or friendly, opens fire at something only you can
  see.
- **NPC hits now count for Brittle and Concussion.** The game reports a weapon hit only from
  its own hit code (checked in the game's classes); Bandits and A-Life hurt the player another
  way, which reported nothing, so neither a bandit's bullet to the head nor an A-Life blow
  could concuss you or snap a Brittle limb. Now a bandit hit is reported by its own damage
  (all of it on the head for a head hit), and each A-Life attack, graze or relayed wound by
  what it took off you. Same scales as any weapon hit: 20 off the head is a certain
  concussion. A helmet still helps, except against a bandit head shot, which knocks it off
  first. New shared helpers `DanTraits_OtherHit` / `DanTraits_MeasureHit` (Util),
  `DanTraits_HeadHit` (Concussion) and `DanTraits_BrittleHit` (Brittle).

### Germaphobe: bloody clothes and a bloody weapon count

- Clothes count when bloody, not only when dirty (the game keeps the two flags apart; only
  the dirt one was read).
- The blood on the weapon in either hand counts: the game's 0 to 100 blood level, worth up
  to 0.5 of grime, so a dripping axe alone keeps a Germaphobe over the stress line until it
  is washed.

### Brittle: a bump is not a break

A Brittle character fractured an arm in a crash too small to leave a scratch. The game
reports an 11 km/h bump as 2-3 damage, which cleared Brittle's flat "2 damage or more"
gate, so a tap at a fence rolled the same 20% as a real hit.

- Falls, car crashes and being hit by a car no longer roll on the raw damage. They go out on
  Concussion's new `impact` hook with the concussion chance its scale gives them (crashes by
  the speed the car lost), and Brittle rolls 20% x 2 x that chance: nothing under the floor
  (25 km/h lost, a fall under 3), about 22% for a fence at 50 km/h, 40% for a wall at 70, about
  7% for a second-floor drop. Weapon and zombie hits keep the flat 20% at 2 damage or more.
- The impact judgement runs with Concussion switched off too; only the concussion itself is
  gated. Mod authors: `DanTraits_AddHook("impact", function(_, player, chance, amount, kind))`,
  kind is "fall", "crash" or "hit".

### Fixed: in-game text that said something the code does not

A fact-check of the field guide against the code (plans/field-guide-review-2026-10-08.md)
found the game's own text wrong in places. The Thriving moodle said Fitness and Strength
train twice as fast (x1.5). Hemophilia said only bandages slow a bleed (stitches stop a deep
wound, clotting powder halves one). Gym Regular left out the 20s' head start, Set in Their
Ways left out that Fitness and Strength are exempt, and the Starting Medication tooltip left
out Multiple Sclerosis (baclofen, amantadine) and Arthritis (painkillers). The field guide,
README and docs/age.md got the same pass; docs/age.md wrongly said the band's learning
factors multiply with Quick Study, Old Hand and Set in Their Ways: they add.

### Fixed: car crashes concussed far too easily (2026-10-09)

The game reports a crash (CARCRASHDAMAGE) for running down a zombie or a corpse at speed,
not just for hitting a wall, and the mod judged every such report by the car's top speed over
the last second. So a single zombie at 60 km/h, or a car at 20% condition whose suspension
clipped a corpse, gave a severe concussion and a blackout though the car barely slowed
(reported by kiiri on Steam). A crash is now judged by the speed the car lost: its top speed
in the second before, less the lowest speed read in the quarter second after. The report
comes mid-impact, so the knock waits that quarter second for the reading. A zombie hit that
loses under 25 km/h gives nothing; a fence or wall at 50 km/h, stopped dead, concusses about
as it did (half a chance, moderate), and 70 to 0 is still certain and severe. If no speed can
be read after (thrown clear, the car gone) the top speed alone decides, as before.

### Fixed: Straight Edge smoked off a stove with I Don't Need A Lighter (2026-10-09)

Straight Edge refuses tobacco through the game's eat action, which is how a cigarette is
smoked with a lighter, a match, or (in B42) a lit stove or fire nearby. The mod I Don't Need
A Lighter lights one off a stove, a fire or the car's lighter with timed actions of its own,
and takes a cigarette out of a pack with another, so none of them went through the eat
action and a Straight Edge character could smoke a cigar off the oven. Those actions (and
TrueSmoking's) are now refused the same way when the mod is loaded, with the same notice,
and their Smoke options on the stove and in the inventory ("Smoke (Stove)") are greyed out
with the reason.

### Fixed: Straight Edge's tobacco check errored on non-food items (2026-10-09)

Straight Edge asks of every item whether it holds nicotine, and the inventory's right-click
menu asks that of the items there. For anything not tobacco by name it then read the item's
OnEat, which only food has: on a shirt or a hammer the call was to nil. A pcall caught it, so
the answer was right, but the game logged an error each time, and in debug mode (Break On
Error) each one froze the game. `DanTraits_NicotineOf` now reads OnEat only when the item has
it.

### Fixed: the pause menu was hidden while passed out

The game draws its screen fade after the UI unless told to draw it before, which vanilla
sleep does. The mod's blackouts (concussion knockout, shock, seizures, a diabetic low,
Fear of Blood) did not, so the black covered the pause menu as well and Escape did nothing
you could see. The fade is now drawn before the UI, as in sleep: the menu, the inventory
and the moodles show over the black.

### Fixed: time could not be sped up while passed out

The game drops back to normal speed every frame a player is falling or has just moved, so
the fast-forward buttons would not stay on during a blackout, and a fifteen-minute heart
attack had to be sat through in real time. Now time runs fast on its own once the first
eight real seconds are over (the speed controls' third step), as it does asleep, and goes
back to normal when you come round. A paused game stays paused. Single player.

### Fixed: coming round standing up

After a heart attack the character came round on their feet. You now come round sitting on
the floor where you fell (sat down again a few frames on, in case letting go of the movement
block stood you up) and get up yourself with a movement key. In a vehicle you stay in the seat.

### Fixed: Concussion and Wound Care did not stand down when switched off mid-save

Turning either option off in a running save left its effects on: the Concussion moodle and
tier stayed, and Migraines, Epilepsy and Hallucinations went on reading the concussion;
Wound Care's rough-stitch records kept telling Infection the stitches were rough. Both now
stand down the next minute, as Blood Loss and Infection already did (2026-10-08). The
concussion score and the headache to come are kept and resume if it is switched back on.

### Pill Caddy: the right weight, easier to find, sometimes full

- **Fixed: on the belt, the caddy's tab showed the whole carried weight** ("12.3 / 1").
  Attaching an item to the belt makes the character the parent of the item's container,
  and the game reports a character-parented container's weight as everything the
  character carries (and skips the Organized bonus on it). No vanilla container goes on
  a belt, so only the caddy hit it. Its container is now unparented whenever the inventory
  window refreshes, before its tab is made: the tab reads the caddy's own contents, and
  Organized gives it 2 as intended.
- **Uncommon, not rare:** ten times as likely wherever it was found (0.5 in a bathroom
  cabinet, 3 on a pharmacy shelf: a tenth of a bottle of beta blockers, about a first aid
  kit), and now on the odd zombie's belt.
- **Found caddies may have medication in them:** two rolls over the vanilla pills,
  antibiotics and the mod's bottles (painkillers and vitamins likeliest, the MS pills
  rarest). Bottles come part-used like any looted bottle.

### Sumatriptan, easier to find

- Twice as likely wherever it was found: 0.8 of an ordinary prescription bottle (was 0.4),
  so a little rarer than anticonvulsants or baclofen rather than the rarest pill in the
  mod. In a found Pill Caddy it is as likely as diazepam (2, was 1).

### New item: clotting powder

- **Clotting Powder** (styptic powder, 5 uses): right-click a bleeding part in the health
  panel, dressing off, and pack the wound. A scratch or cut stops bleeding there and then.
  A deep wound's bleeding time is halved and, for 12 game hours, it loses blood at a quarter
  of the rate; it still needs stitches. Dress it after: a bandage over the powder leaves a
  fortieth of the open bleed and soaks that much slower.
- It stings: 20 pain on the part, less half the First Aid level. 100 - 4 x First Aid ticks
  to apply, 5 First Aid xp, like a bandage.
- A shard or bullet still in: the bleeding time stays and the rate is only x0.6.
  Hemophilia: nothing stops, the rate halves.
- The clot ends after 12 hours, when the part stops bleeding, or when the wound tears or
  opens again (wound care). The health panel shows "Packed with clotting powder".
- Fear of Blood: 10% faint when it's done on a bleeding wound, and 25% slower, like a bandage.
- Loot: medicine cabinets 3 (a bandage is 6), first aid kits 6 (disinfectant 4, a bandage 20), doctors' bags,
  ambulances, safehouse medical, army medical, pet shops and pet crates (vets and groomers
  used it), salon counters, a little in bathroom cabinets, hunting lockers and camping gear.
- Mod authors: `DanTraits_BloodPartRate(part, player)` takes the player now; with it the
  rate includes the clot (`DanTraits_ClotFactor`). Called with the part alone it is as before.

### Steady Hands, quicker with a gun

- Reloading and racking run a quarter faster: the game's reload speed (Reloading skill,
  panic, an ammo strap's x1.15, which stacks) is raised by x1.25 after it is worked out.
- A weapon goes to and from the belt a quarter faster (the hotbar's draw, holster, attach
  and detach). Equipping from the inventory is unchanged.
- Not while your hands shake, like the rest of the trait.
- Steady Hands already could not be taken with Dexterous or All Thumbs; the exclusion fix
  above means that now holds whichever is picked first.

### Knowing your insulin (2026-10-08)

A Type 1 character can now work out insulin doses instead of guessing. One pen dose covers about
12.5 g of carbohydrate (`DIA_CARB_MGDL` 4 / `DIA_DOSE_MGDL` 50).

- **First Aid 3-5:** a food's tooltip says whether its sugar hits fast or slowly, and gives a
  wide range of doses (the true number x0.6 rounded down to x1.4 rounded up).
- **First Aid 6-8:** a narrower range (x0.8 to x1.2), and the glucose meter adds how much
  insulin is still working.
- **First Aid 9-10, or the magazine:** the exact doses for this body (fitness and Vitality
  counted), and the meter adds what it takes to bring sugar back to 110: more doses, or grams
  of fast sugar, counting the insulin still working and the food still going in.
- **New item: Living With Type 1** (`DanTraits.InsulinMag`), a magazine. Reading it teaches the
  knowledge flag `DanTraitsInsulinDosing` (as vanilla's Herbalist magazine teaches Herbalist),
  which gives the top tier at any First Aid. Hospital magazine racks, medical offices, waiting
  rooms, pharmacies, bookstore and library medical shelves, rarely a bathroom or bedside.
- **Drinks too:** a bottle, carton or mug with sugar in it shows the same lines for everything
  in it, always fast sugar (as the drink hook counts it). Water, fuel and other sugarless fluids
  show nothing.
- Type 2 is not told doses: its own insulin covers most of a meal.
- The insulin pen's menu offers 3 doses as well as 1, 2, 4 and 8.
- **Too much at once (found in play):** a dosed 110 g chocolate bar still peaked at 505, because
  fast sugar lands inside half an hour and insulin peaks at 75 minutes. The top tier now adds
  "Too much sugar at once: eat half (a third, a quarter, a little) at a time" when a four-hour
  forecast of the dosed food from the current state (sugar, food still going in, insulin on
  board) would pass 350 (`DanTraits_DiaParts`). A loaf of bread, a can of pop and a carton of
  milk eat whole.
- **High blood sugar costs health only after two hours over 350** (`DIA_HIGH_DRAIN_AFTER`,
  counted on `diaKetoHours`, which ebbs at the same pace below). It cost health from the first
  minute, so the spike above took 27; nausea, thirst and mood are unchanged.
- **The glucose meter's tooltip** keeps its last reading, how long ago, and the advice it gave
  then (item mod data `DanTraitsLast`).
- **Fixed (found in play):** the insulin pen counted a full pen as one dose: the uses helper
  read `getCurrentUsesFloat()`, which is how full it is (0 to 1), not a count. It now reads
  `getCurrentUses()`, so 2 to 8 doses can be injected at once. The magazine's knowledge check
  used `isRecipeKnown`, which answers true for any name that is not a real recipe, so everyone
  read as having read it; it now uses `isRecipeActuallyKnown`.
- For mod authors: `DanTraits_DiaKnowledge(player)` (0 to 3), `DanTraits_DiaFoodDoses`,
  `DanTraits_DiaFoodLines`, `DanTraits_DiaMeterAdvice`, `DanTraits_DiaInsulinLeft`; the tooltip
  strip is `client/DanTraits_InsulinInfo.lua` (a wrap of `ISToolTipInv.render`).

### Balance pass (2026-10-07)

Costs below use the script's sign: positive costs points, negative gives them.

- **Old Hand** (still 4, 40s and 50s) now speeds up every skill the occupation boosts by
  x1.25, not just the main skill.
- **Settled gives 4** (was 2, 2026-10-08).
- **In Their 50s gives 6** (was 4). **Bottomless Pit gives 6** (was 3). **Alcoholic gives
  4** (was 2). **Germaphobe gives 4** (was 3). **Fast Recovery** stays at 8 (it was
  briefly 6) and is not taken with Hemophilia.
- **Asthma** (was Brittle Asthma) **gives 10** (was 8). Inhalers turn up half as often
  again, and the new sandbox option Inhaler Loot (percent, default 100) sets the rate on top.
- **Iron Gut costs 4** (vanilla 2) and takes in Iron Stomach: on top of vanilla's lower food
  illness chance, rotten and burnt food hurts the diet half as much and food sickness climbs
  half as fast. Iron Stomach is retired.
- **Thick Skull** (still 2, any age) takes in Bounces Back: faints, knockouts and shock half
  as long, and the day after a sumatriptan too. Bounces Back is retired.
- **Resilient costs 10** (vanilla 4) and can beat the Knox virus: a hidden roll the first
  minute the body is infected (sandbox option Resilient: Knox Survival Chance, default 25%).
  A lucky character gets sick like anyone else, and when the infection has run 40 to 70% of
  its course the fever breaks and it is gone. Every new infection rolls again.
  `DanTraits_Knox.lua`; console `knox [infect|lucky|unlucky|jump <percent>]`.
- **New trait: Grit (+8).** Pain is felt 35% less: each minute Grit holds its own share of
  the body's pain reduction (the same lever drink relief uses) at 35% of the pain that would
  be felt without it, so the moodle and everything pain drives settle a third lower.
  Painkillers are untouched.
- **Jinxed is retired.**
- **A Really Bad Day gives 8** (was 12), and the glass shard in the groin is now an
  infected laceration on the left forearm (already at the local stage: it won't heal, and
  spreads in about a day and a half untreated), "so it's at least survivable" until proper
  balance is worked out. The kit next door is disinfectant and a bandage now (a cut can't be
  stitched). With Wound Infection off the game's own infected wound is used.
- **Keen Cook costs 4** (vanilla 3) and adds a level of Short Blade to vanilla's +2 Cooking
  and +1 Butchering (2026-10-08).
- **Light Eater** is no longer priced by age.
- **Green's** description says it does not change experience gain.

Old saves: a character with a retired trait has it taken off when the save loads, and gets
Iron Gut in place of Iron Stomach and Thick Skull in place of Bounces Back. The retired traits
stay registered (and hidden at creation) so those saves load.

For mod authors: `DanTraits_RETIRED` and `DanTraits_RetireTraits(player)` (DanTraits.lua),
`DanTraits_InfectWound(player, part, level)` (Infection), and a loot spec's `boost` and
`sandbox` fields (Distributions).

## 1.1.0 - 2026-10-03

Everything since the first public upload (1.0.0, 2026-09-30). Singleplayer, Build 42.
Safe to update mid-save: old medication levels are carried onto the shared system the
first time each turns up, and existing Migraines characters get their personal triggers
the first time the mod runs.

### New trait: Multiple Sclerosis (-15)

- Heat is the enemy, and no medicine helps with it. A heat load follows the warm air
  (24 to 34 C) and your body temperature (exercise, too many clothes), building over about
  half an hour and fading over twenty minutes once cool, twice as fast wet. A drink
  straight from a tap, well or river takes some off; bottles do not.
- Three tiers. Warm: tire sooner, endurance back slower. Hot: stiff, sore, clumsy hands
  (the game's stiffness on hands and forearms), swings can throw the weapon (5% rising to
  15%), pain rising to about 60. Overheated: severe pain and a 5% chance a minute the hands
  give out and drop what they hold (not while asleep or in a vehicle). Cooling off clears
  it within about half an hour, and MS takes back its own stiffness and pain.
- You warm up a tenth faster than anyone else, and discomfort (the Uncomfortable moodle:
  clothes, a cramped car, wet) wears you down: extra stress, and spoons spent half as fast
  again at full discomfort.
- Flares about once a month (likelier with fever, stress, or hours spent at the wall) for
  three to six days: the heat hits half as hard again, stiff legs, weak hands, exhaustion.
- Starts at -1 Fitness and -1 Strength; cannot be taken with Athletic or Strong.
- Three 1993 MS pills (new items, on the shared medication system): **Prednisone** makes a
  flare pass three times as fast from the first pill (hunger while you take it);
  **Baclofen** builds up over two days to halve the stiffness (mild drowsiness);
  **Amantadine** builds up over three days to add two spoons to every morning (dry mouth).
  Starts on baclofen and amantadine, built up, with a 30-pill bottle of each.
- Moodles: MS Heat (heat sensitive, too hot, overheated), MS Flare, Spoons.

### New system: spoons, an energy budget (Multiple Sclerosis)

- You wake with a day's spoons (12; sandbox option **MS Spoons a Day**, 0 turns the budget
  off and brings back the old fatigue drip). The refill is set by the night the mod already
  scores for everyone: hours slept, how rested you woke, waking, light, fever. A bad night
  gives fewer, never under a third; a flare caps it at eight. An hour after getting up,
  Vitality scores the night for real and the count is corrected.
- Everything you do spends them by effort (the game's metabolic rate: idle a spoon every
  two and a half hours, sprinting about three an hour), faster in the heat (x1 + load), in a
  flare (x1.5), in pain, panicking, hungry or uncomfortable.
- Reading or writing costs a fifth of what the minute would otherwise, after every
  multiplier, and counts as rest however heavy the bag beside you.
- At half, a warning; at three or fewer, stiff legs and slow stamina; at none, the wall:
  heavy tiredness, legs like a flare's, stamina at a crawl, a swing that can throw the
  weapon, and every hour you push on borrowed from tomorrow's refill (up to six) and a
  likelier flare.
- Sitting still, not hungry, not laden, gives back half a spoon an hour, up to two a day; a
  nap up to four. A mug of coffee hides the wall for an hour, then it lands. Each morning
  you are told the count.

### New system: shared medication

- Every medication in the mod (insulin, metformin, the inhaler, iron pills, nicotine gum,
  anticonvulsants, the MS pills, sumatriptan, diazepam) and vanilla's beta blockers,
  painkillers, sleeping tablets, caffeine pills and antidepressants now go through one
  system: a level in the blood with a half-life, a build-up over days for the daily drugs
  (a paler moodle until it is built), rescue drugs that act at once, and a wearing-off
  notice when the level drops under protection.
- Side effects: a daily roll per drug (sandbox option **Medication Side Effect Chance**,
  default 3%), each drug's own (drowsiness, dry mouth, hunger, a stomach that shows the Sick
  moodle). Too many doses at once is an overdose that lasts.
- **Diazepam** (new item): the panic drop vanilla beta blockers used to give. Beta blockers
  now do only what the Heart Condition trait needs, once a day.
- Bottles hold 30 pills. Tooltips are short stacked lines. Notices over the head stay ten
  seconds.
- Sandbox option **Starting Medication** (on): new characters with a medical trait start
  with their medication (the MS bottles, two beta blocker bottles, the inhaler, two
  sumatriptan tablets, and so on); off, they find their own.

### New item: Pill Caddy

- A rare weekly pill organiser that goes on the belt and holds medication only. Capacity 1
  (Organized makes it 2). A new character with a medical trait has a 1% chance to start
  with one; otherwise pharmacies and medicine cabinets.

### Migraines

- **Sumatriptan** (new item, rare): the migraine pill. Taken during the aura, the attack
  that follows is half as bad. Taken during an attack, it is over within two hours with the
  pain and nausea halved. Once per attack. The day after, you are heavy-limbed and a little
  clumsy (3% grip slip), shown by a Heavy-Limbed moodle for the day. Found where other
  prescriptions are, but rarer. New Migraines
  characters start with two tablets.
- Personal triggers: each character has three triggers that hit twice as hard; the rest
  count for half. You are not told which: once a trigger has brought on two attacks, your
  character works it out and tells you.
- New triggers: heat (hot weather or overheating), the smell of corpses close by, and a
  storm on the way (in the twelve hours before the forecast says it starts, so once per
  storm at most).
- Cost -10 (was -6). Ordinary painkillers barely touch an attack now (their timer keeps 35%
  during one); sumatriptan is what works.
- Stronger nausea: food sickness up to 50 at full severity (was 30), so an untreated attack
  shows the Queasy moodle. Sumatriptan halves it.
- Room light counts, not only the sun: awake in a lit room an attack hurts more (+10 pain)
  and lasts longer (0.75 speed); in a dark room it passes a quarter faster.
- Sunglasses halve the pain the light adds (sun or a lit room). Every tinted pair in the
  game counts (19 items), and any other mod's worn item named sunglasses or shades.
- Blurred vision for the attack: the game's own Short Sighted blur, with its shorter sight
  and worse aim. The game only blurs when Short Sighted and wearing glasses disagree, so the
  attack flips the trait while they agree and puts it back when it ends.
- New moodle, Light Too Bright, during an attack: how much pain the light is adding (Too
  Bright in a dimly lit room or a lit room in sunglasses, Light Hurts in a lit room or the
  sun through sunglasses, Blinding in the sun). Gone in the dark.

### Wound care

- Stitching is a First Aid roll. At low First Aid, stitches can come out rough (45% at
  level 0, 5% less a level, never under 3%; a suture needle or needle holder cuts that to
  0.6x, Steady Hands halves it): they knit at half speed, tear twice as easily, ache, and
  let infection in until they are sound. At First Aid 3 or higher you can tell a rough job,
  and the health panel shows it. Take the stitches out and try again.

### Concussion

- The headache after: a concussion can leave a headache that comes back one to two days
  later, often after the knock itself has cleared, and worse than it. Sleep gets you through
  it half again as fast; daylight makes it worse.

### New system: anger has effects

- The vanilla Angry moodle (Irritated, Annoyed, Angry, Furious) does nothing in the base
  game. It now costs everyone, from Annoyed up; Irritated is only the warning. Nicotine
  withdrawal is what raises it in this mod (to Angry at full withdrawal); anger from another
  mod counts the same.
- Rough: each melee hit has an extra chance to wear the weapon (x1.5, x2, x2.5 the game's own
  wear at Annoyed, Angry, Furious), never its last point. Furious swings cost extra endurance.
- Loud: from Angry up the character curses out loud (1.5% a minute, 4% at Furious), heard at
  8 or 14 tiles. Not asleep, and it shares the cough's three-minute gap.
- Can't concentrate: reading takes x1.15, x1.3, x1.5 as long.
- Sloppy fine work: bad splints and rough stitches x1.25, x1.5, x2; a vehicle part's success
  chance down 5, 10, 20 points and its failure chance up by the same (the mechanics window
  shows it).
- The Angry moodle's descriptions say what it costs. Sandbox option Anger Has Effects
  (default on) turns it all off. Console: `anger <0..1>`, `anger curse`.

### Drink relief

- Being drunk lifts the mood, by Drunk level, each minute awake: unhappiness -0.05, -0.12,
  -0.3, -0.5 (of 100), stress -0.0005 to -0.004 (of 1), boredom -0.1 to -0.6 (of 100). Three
  hours at the top level clears a severe mood. Vanilla only ties mood to the volume drunk
  and gives no stress relief. Under the Drink Relief sandbox option. A depressive episode's
  floor is applied after it and holds.

### Hangovers

- Easier to earn a bad one: full severity at 2 drunk-hours (was 3), and the mildest hangover
  is 0.4 strength (was 0.25).
- Endurance recovers up to 40% slower while it is felt, by its strength.
- Bright daylight outdoors adds 10 to the headache (45 at full strength in the sun).
- Painkillers only dull it: a pill taken while hungover keeps half its usual time. During a
  migraine attack the migraine's own, harsher rule applies and the two do not compound.

### Depression

- New moodle, Antidepressants (good side only): paler green while a pill's coverage is
  running, full green once two unbroken weeks have brought the regimen to full benefit, and
  gone when coverage runs out, so the icon going out is the reminder. It shows through an
  episode. For a character without Major Depressive Disorder it shows while the game's own
  antidepressant effect runs.

### Hemophilia

- Costs -10 (was -8): it plays as designed and is very punishing. Existing characters are
  unaffected.

### Arthritis

- A slipping grip now makes a weak swing (0.35x damage for that swing) instead of throwing
  the weapon. Only in a bad flare (cold and damp) can a slip still send the weapon to the
  ground, and the new sandbox option **Arthritis Drops Weapons** turns that off.

### Smoker

- Cravings build half as fast: a Smoker taken at creation now reaches withdrawal at half
  vanilla's pace (it was vanilla's pace), and every habit level is halved with it, so a
  heavy smoker builds at 0.875x vanilla instead of 1.75x. Drink still speeds it up 1.5x.
- New sandbox option **Nicotine Craving Moodle** (on): off hides the craving moodle and its
  notice, so you read the craving from irritability and stress instead.

### Caffeine Dependent

- A mug of coffee, tea or cocoa now counts. The game makes these as food items with the
  coffee, tea bag or cocoa as an ingredient, and the mod was only looking at the Coffee
  fluid, so a brewed mug never ended the withdrawal. A spoon of coffee in a mug is a full
  dose, a tea bag a small one, a can of cola a third of a coffee.
- A small dose now does something. A bar of chocolate or a can of cola never ended a
  craving (it still does not), but it used to be ignored outright. Now it puts the craving
  off: three hours for a bar, six for a can, and if that takes you back under the half-day
  mark the craving lifts until the clock catches up. Coffee, tea and caffeine pills still
  end it outright. The trait and moodle text say which is which.

### Alcoholic

- Feeling tipsy ends the craving at a normal habit; it took being drunk before.

### Vitality

- Thriving gives 1.5x Fitness and Strength experience (was 2x).

### Other mods

- **Project A-Life** (`ProjectALifeNPCs`): the Hallucinations phantom is a real zombie for a
  few seconds, and A-Life steers every zombie in the cell and has its NPCs shoot them. Its
  horde steering, attack policy and sight check now leave a phantom out
  (`DanTraits_ALife.lua`; does nothing without A-Life), and a phantom that another mod
  un-parks is parked again on the next tick.

### Fixed

- The last sip counts: Caffeine Dependent and Lactose Intolerant read the drink after each
  sip, and the sip that empties the mug left nothing to read, so the last of a coffee or a
  glass of milk never counted.
- Spoons: a night slept in two halves (Restless Sleeper, or waking and going straight back
  to bed) refilled twice and forgot the hours borrowed the day before.
- Blood loss: turning the blood system off mid-save left the last tier, the weakness and
  Fear of Blood's fainting running on stale numbers. It stands down now and resumes when
  switched back on.
- Sunburn: turning it off mid-save could leave the "skin feels hot" moodle on for good.
- A Really Bad Day: the container the needle and thread were placed in was restocked every
  time the game refilled it, forever with loot respawn on.
- Health panel: with the mod's wound infection switched off, an infected wound never showed
  at any First Aid level.
- Asthma: the cough countdown carried from one tier to the next.
- Blood loss: light-headed set the game's can't-sprint flag every frame, so the Restricted
  Movement moodle blinked on its own timer. The flag is now set only on an attempt to sprint.
- Hemophilia: a bandage's four-fold leak applied to soaked bandages and ones over a shard
  too, so a soaked bandage bled twice the normal rate, worse than no bandage at all (x1.5).
  A bandage is now never worse than bare skin; a clean one is unchanged at two fifths.
- Epilepsy and Heart Condition ran their medication notices for every character.
- Sandbox options: the Developer Tools option is gone; the dashboard's telemetry and
  command channel run in debug mode only.

### For mod authors

- `DanTraits_Util.lua` gained `DanTraits_Round`, `DanTraits_Over`, `DanTraits_TierOf`,
  `DanTraits_IsItem`, `DanTraits_ItemUses`, `DanTraits_FluidName`, `DanTraits_FluidRatio`,
  `DanTraits_AirTemp`, `DanTraits_PanicDecay`, `DanTraits_ScaleActionTime` and
  `DanTraits_HeadPainAtLeast`; the trait files use them instead of their own copies.
- The `drink` hook now receives the fluid's name and share as extra arguments, read before
  the sip.
- The `bloodBleed` hook now receives the part's unbandaged rate as a fifth argument.
- New hooks: `nightScored` (Vitality has scored the night), `spoonCap`, `spoonSpend`,
  `spoonRefill` (the spoon budget), `gripSlip` (Arthritis), `stitchPoor` (wound care),
  `prePill` from the mod's own pill action as well as vanilla's.
- New export: `DanTraits_IsPhantom(zombie)`, true for a live Hallucinations phantom, for
  mods that steer or target zombies.
- Four exports nothing used are gone: `DanTraits_GripRestore`, `DanTraits_MigraineParts`,
  `DanTraits_StormComing`, `DanTraits_SpoonsUsing`.

### Also released separately

- **Dan's Vanilla Fixes** (mod id `DansVanillaFixes`, a separate mod in this repo): cold packs
  that charge in a fridge (half way) or freezer (fully) and keep a cooler's food cold
  (sandbox option Cold Pack Hours, 6 per frozen pack), plus the Item Rarity UI patch that
  gives modded items a rarity.

### Known issues

- Multiplayer is untested and not supported.
- A Really Bad Day is not balanced yet.
- Bandages: replacing a bandage with a worse one within the same game minute can be read as
  vanilla's wear and undone.
