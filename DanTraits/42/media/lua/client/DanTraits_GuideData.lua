-- Project Zomboid Vitality Project: the in-game guide's pages, and the What's New
-- notes (DanTraits_Guide.lua draws them; DanTraits_WhatsNew.lua shows the notes once
-- after an update).
--
-- Overviews and need-to-know, not the numbers: the README and CHANGELOG carry
-- those. Each page is { id, title, body }, body a list of lines:
--   "## Heading"   a sub-heading
--   "- text"       a bullet
--   "text"         a paragraph
--   ""             a blank line
-- Pictures: a page shows media/ui/Guide/<id>.png above its text when the file
-- exists (nothing otherwise). Any size; it is drawn 460 px wide, so 16:9 at
-- 920x518 or 1280x720 reads best. The ids are the file names: welcome, vitality,
-- sleephome, burnout, blood, illness, body, medication, food, fitness, laundry, reading,
-- conditions, age, mods.
--
-- The "mods" page is built from DanTraits_GuideData.companions (below) each time
-- the window opens, so it says which companion mods are installed and which are
-- on the Workshop. Other mods add pages of their own through DanTraits_GuideExtra
-- (DanTraits_Guide.lua, API.md); the companions each ship one.
--
-- Plain English only: this file is not translated (the tab name, the buttons
-- and the headers are, in UI.json). Written 2026-10-29.

DanTraits_GuideData = {}

DanTraits_GuideData.pages = {
    {
        id = "welcome", title = "How it fits together",
        body = {
            "The Vitality Project adds conditions you can take as traits, and a set of systems that run for everyone: how you eat, sleep, train, wash and rest now feed into how your body copes. Nothing here needs a spreadsheet. The moodles, the health panel and the notices tell you what you need to know as it happens; this guide is the map.",
            "",
            "## The hub",
            "Vitality is the slow score of how well you are living: fresh food, exercise and real sleep raise it, junk and neglect lower it. Thriving heals faster, recovers stamina faster and shrugs off infection; Run Down does the reverse. Most of the other systems either feed Vitality or read it.",
            "",
            "## The week's weight",
            "Burnout is what fighting costs over days. It never makes you fight worse, it makes fighting teach you less, so a rest day at home is worth something. Calm hours, sleep, a wash, fresh clothes, a good meal, a book and a workout all ease it.",
            "",
            "## The body",
            "Bleeding drains blood instead of health. Wounds can take an infection that grows over days and needs antibiotics once it spreads. Bandages wear out, stitches can tear, a hard knock can concuss you, and the sun can burn you. What the health panel tells you depends on your First Aid skill.",
            "",
            "## The conditions",
            "Each trait is a condition to live with rather than a flat penalty: Diabetes has a blood sugar to manage, Asthma has an inhaler and attacks zombies can hear, a Heart Condition has strain that builds to chest pain, Migraines have triggers you work out. Most come with a daily drug, a rescue drug, and a Medication moodle that says when the next dose is due.",
            "",
            "## Where to look",
            "- The health panel: blood, burnout, wounds; a pill-bottle button opens your medication list.",
            "- The character window: the Notes tab for what your character has worked out, this Guide tab, the fitness window for muscles and training plans.",
            "- Moodle tooltips: every lasting effect has one, and the tooltip says what it does.",
            "- The sandbox pages: nearly every system has a switch, so you can turn off what you do not want.",
        },
    },
    {
        id = "vitality", title = "Vitality",
        body = {
            "Diet, exercise and sleep roll into one slow score with five tiers: Run Down, Sluggish, Steady, Fit and Thriving. It moves over days, not hours, so one bad night or one tin of beans changes nothing; a week of them does.",
            "",
            "## What raises it",
            "- Fresh, varied food. Variety counts over about three days, so rotate what you eat.",
            "- Exercise: training in the fitness window, or a day of genuinely hard work. Activity alone keeps you level; training takes you up.",
            "- Sleep: a full night in the dark, waking rested, scores best.",
            "",
            "## What it gives you",
            "Fit and Thriving: faster stamina recovery, mood and stress relief, faster healing, cold resistance, more resistance to wound infection. Thriving also adds a little carry weight and makes Strength and Fitness train faster. Run Down and Sluggish are the reverse, though they never drain health.",
            "",
            "## Need to know",
            "- A new character starts neutral and cannot fall below it on the first day.",
            "- A bad night gives you a Slept Badly moodle for the day.",
            "- The conditions read it too: a Thriving body clears infection, concussion and a smoker's lungs faster.",
            "- Burnt Out holds you under Thriving however well you live; At Ease lifts the score a little.",
        },
    },
    {
        id = "sleephome", title = "Sleep, light and home",
        body = {
            "## Light",
            "The light on your square while you sleep sets how deep the sleep is. Dark: tiredness drains faster and the night scores better. Lit: slower, worse, and anything brighter than reading light can wake you. Close the curtains and turn the lights off. Exhaustion, drink and sleeping pills sleep through anything.",
            "",
            "Some people wake more easily: Restless Sleeper, Night Owl, Cat's Eyes, anyone within six hours of a coffee, and anyone in a depressive episode or a migraine. Deep Sleeper and Night Shift hardly notice.",
            "",
            "## Home",
            "Where you sleep most nights becomes home: three of the last seven nights in one place, with a notice. Home does you good while you are awake there (boredom, low mood and stress ease; nights score better; books read a little faster). Two days away and you start to miss it, with a Homesick moodle and a mood floor that lifts the moment you walk back in. Nothing has to be claimed; sleep somewhere new often enough and home moves.",
            "",
            "## Need to know",
            "- Homebody doubles the good of home and misses it after a day. Nomad has no home and sleeps as well under the sky.",
            "- Comforts against burnout count half again at home.",
            "- A bad night makes a depressive episode likelier; a lit room makes a migraine likelier.",
            "- Sleeping in your clothes costs a little sleep quality by what you keep on; Undress and Sleep from a bed drops it all beside the bed and you dress again in the morning.",
        },
    },
    {
        id = "burnout", title = "Burnout",
        body = {
            "Stress empties itself in an afternoon. Burnout is the memory of the week: every kill, every wound, every hour of panic adds a little, and it eases only with time, sleep and comfort. It never makes you fight worse. It makes fighting teach you less, down to a trickle of experience when you are burnt out, while a rested character learns a little more.",
            "",
            "## It builds with",
            "Kills (more the longer the day goes on, less from a distance or a car), minutes of panic near zombies, new wounds, being knocked down, a bite, a brush with death, fever and sickness, pain, withdrawal, a hangover.",
            "",
            "## It eases with",
            "Calm hours two hours after the last fight, a night's sleep (more in a bed, less rough, by the night's quality), and comforts once a day each: a wash or bath, getting into fresh clothes, a good meal, an hour of reading, a workout's Pumped. Four different comforts in a day count extra, and everything counts half again at home. A drink and a cigarette help a little, up to a daily limit.",
            "",
            "## The tiers",
            "At Ease, Frayed, Worn Down (a mood floor comes in), Burnt Out (a deeper one), Breaking Point. At Breaking Point nothing eases it until the first quiet moment, then you sit down where you are and fall apart for half a minute. Afterwards it drops to Burnt Out.",
            "",
            "## Need to know",
            "- A busy day leaves a little behind even after a good evening, so a week of them wants a day or two off. A horde day wants one straight after.",
            "- The first week counts three quarters, so a new character can fight their way out of the starting house.",
            "- You harden: lifetime kills and days survived make the fighting wear on you less, about half by two thousand kills and ninety days.",
            "- Depressive episodes, hallucinations, migraines, MS flares and seizures all come more often when you are burnt out.",
            "- Level Headed, High Strung, Unwinds Easily and Can't Switch Off change how fast it builds or eases. Alcoholic and Smoker get burnout from going without.",
        },
    },
    {
        id = "blood", title = "Blood, wounds and infection",
        body = {
            "## Blood",
            "Bleeding drains blood, not health. How fast depends on the wound, where it is (the neck is worst) and the dressing: a bandage slows it to a tenth, stitches stop it, clotting powder cuts it to a quarter. At 15 percent lost you are Pale, at 30 Light-headed and unable to sprint, at 40 in Shock and liable to pass out, and half your blood is death. Volume comes back in a day if you drink; red cells take about a week, so you tire easily for a while.",
            "",
            "## Infection",
            "Every hour a wound can take an infection: likelier for a deep wound or a bite, much likelier with a shard or bullet still in, under a spent bandage, or under dirty clothes. Clean it with disinfectant or garlic and the odds fall hard. Once it has spread past the wound only antibiotics work: a pill every eight hours or so, about ten to finish the course. Stop early and it may come back. Left alone it brings a fever, then sepsis, then death in a couple of days.",
            "",
            "## Wound care",
            "- Bandages wear out in about a day, faster wet or bloody. A spent bandage barely helps and invites infection; you are told to change it.",
            "- Deep wounds heal at a third of the speed until stitched. Fresh stitches can tear if you swing with that arm or run on that leg.",
            "- Stitching and splinting are First Aid rolls. Rough stitches ache and let infection in; a badly set bone heals at half speed. A level 3 medic can tell and redo them.",
            "- Clotting powder (right-click a bleeding part with the dressing off) stops small bleeds and halves a deep wound's.",
            "",
            "## What First Aid tells you",
            "The health panel is written for your skill. At 0 to 2 you see what anyone would: cut, bitten, bleeding, a dressing. At 3 to 5 you see infection, thin dressings, rough stitches and bad splints. At 6 to 8 how far an infection has got; at 9 and 10 an infection that has not shown yet. A doctor examining another player sees with their own skill.",
        },
    },
    {
        id = "illness", title = "Illness and fever",
        body = {
            "Off unless you turn it on: Catchable Illness on the Vitality: Health sandbox page. With it on, anyone can catch a cold, the flu, pneumonia, strep throat, a stomach bug or food poisoning. Each hides for a while, then runs a course of days: worse at first, then easing. Sleep (best at home) gets you over it faster; running about drags it out.",
            "",
            "## What you can catch",
            "- Cold: get wet and cold and it comes a day or so later. Sneezing and coughing that zombies hear, tiredness. Three days to a week.",
            "- Flu: goes round November to March, once a winter. A high fever, aches, no stamina, a cough. Five to ten days, worse with asthma, a bad heart, smoking, diabetes or in your 50s.",
            "- Pneumonia: a cold or the flu gone to the chest, likeliest if you keep running, stay soaked or cold, smoke or have asthma. A rattling cough, a high fever, no stamina, and at its worst it eats your health. Weeks without antibiotics, days with them.",
            "- Strep throat: a very sore throat and a fever, most often after a cold. Antibiotics clear it in a few days.",
            "- Stomach bug: eat with dirty or bloody hands. Nausea, cramps, thirst. One to three days. Wash your hands.",
            "- Food poisoning: rotten, raw or stale food, hours later. Sickness, a fever and hard thirst. Drink, or it is the thirst that kills.",
            "- Antibiotics help the bacterial ones (pneumonia, strep, food poisoning) and do nothing for a cold, the flu or a stomach bug.",
            "",
            "## Fever",
            "An illness and an infected wound make one fever, and two bad ones together can kill: pneumonia on top of the flu needs antibiotics fast. A sick body also fights a wound infection worse.",
            "",
            "## Medicine",
            "Pink stomach relief, motion sickness tablets and promethazine ease nausea; night-time and daytime cold medicine and cough syrup ease a cold. They take the edge off, not the illness. Painkillers and cold medicine bring a fever down, but not a dangerous one.",
            "Herbs help a little for a few hours, eaten or in a tea: lemongrass, ginger or mint for nausea, chamomile for cramps, mallow, thyme or honey for the cough, black sage or honey for aches and a sore throat.",
            "",
            "## Who catches what",
            "Tired, hungry, stressed, older or run down, you catch more; Resilient less, Prone to Illness more; smokers more colds. The health panel tells you what you have as far as your First Aid allows: at 6 and up it names it, viral or bacterial.",
        },
    },
    {
        id = "body", title = "Knocks, sun, thirst and temper",
        body = {
            "## Concussion",
            "A fall from the second floor, a car crash, being hit by a car, or a weapon to the head can concuss you: a headache, drowsiness, nausea, slow breath, and at worst a knockout on the spot. Rest heals it, sleep twice as fast; running and fighting stop the healing. A helmet helps. Days later a post-concussion headache can come back for a day or two.",
            "",
            "## Passing out",
            "Shock, a concussion and Fear of Blood can put you on the floor: the screen goes black for a few game minutes and zombies can still reach you. In a car you slump in the seat and the engine cuts out.",
            "",
            "## Sunburn",
            "Bare skin in midday summer sun burns in about three hours and hurts for a day. Cover up, stay in the shade, or use sun block (a coat lasts eight hours; you are told when it wears off). Skin toughens with each burn and the tan fades over a month.",
            "",
            "## Dehydration",
            "Hours at Thirsty or worse build a load: a headache, tiredness and slower stamina recovery, draining a couple of hours after you drink.",
            "",
            "## Anger",
            "The Angry moodle costs you from Annoyed up: weapons wear faster, you curse out loud and zombies hear it, reading is slower, and stitches, splints and vehicle work go wrong more often. Withdrawal is the usual cause.",
            "",
            "## Hangovers and drink",
            "Drink past a buzz and a hangover waits for you to sober up or wake: hours of headache, low mood, thirst and tiredness, longer after a heavy night. A sip of drink no longer counts as a full dose of painkillers; relief follows how drunk you are, and being drunk lifts the mood while it lasts. It lasts longer than the game's own: a full Drunk meter takes eight game hours to clear (sandbox: Sobering Up).",
        },
    },
    {
        id = "medication", title = "Medication",
        body = {
            "One list of drugs that every condition reads. Daily drugs (beta blockers, anticonvulsants, metformin, baclofen, amantadine, antidepressants) have a level in your system that each pill tops up and time drains, and they take a few days of regular doses to build up. Rescue drugs (diazepam, sumatriptan, prednisone, nitroglycerin) work at once.",
            "",
            "## The reminder",
            "A Medication moodle shows Medication Due two hours before the next dose and Missed Medication once the drug has worn off. The pill-bottle button beside Fitness on the health panel opens your medication window: each daily drug, when you last took it, when the next is due (green), due now (orange) or worn off (red).",
            "",
            "## Need to know",
            "- Everything you take is on the list, painkillers and sleeping tablets included: each has a too-many effect. Four painkillers at once is strong nausea; too many sleeping tablets risks a blackout.",
            "- On a day you take a drug there is a small chance of its mild side effect for a few hours. Some act all the time: prednisone's hunger, baclofen's drowsiness.",
            "- Starting Medication (sandbox, on by default) starts a character with a condition on its drug, built up.",
            "- Baclofen is also a muscle relaxant for anyone: a pulled muscle, a Bad Back or stiffness eased for about twelve hours, with drowsiness.",
            "- A medicine does what the drug does to whoever takes it. Some help anyone (beta blockers steady the hands, amantadine guards against the flu), some are mixed, some only harm without the condition.",
            "- A bottle's tooltip is the label. Your character knows more as First Aid rises: side effects at 2, what it does to anyone at 4, what it does without the condition at 6, what not to mix it with at 8. How your own prescription works you always know.",
            "- Some medicines do not mix. Sedatives add up, drink included, and four can kill; so do stimulants, and the heart pays. If the Something Is Off moodle shows, think about what you took together. First Aid 3 will name it.",
            "- More than three medicines at once that are not your own prescriptions wear the body down over days.",
            "- The Medication button on the health panel shows what is in you, your notes on what you carry and the combinations you know.",
            "- First Aid can be trained: right-click a corpse to practise stitching (needle and thread) or dissect it (a scalpel), at a cost in mood; or study the Pharmacist's Handbook, three sittings a day.",
            "- The Pharmacist's Handbook is rare (try doctors' desks) and very heavy. With it on you (not in a bag) or within a step of you, a medicine's tooltip says everything, whatever your First Aid. First Aid is what you remember; the handbook is looking it up.",
            "- Diazepam five days in a row is a habit: stopping means three rough days.",
            "- Antidepressants do nothing for the mood of someone who is not depressed.",
            "- The adrenaline auto-injector is for emergencies: two hours of no tiredness and full stamina, then a crash, and a real chance of a heart attack that grows with every shot in a day.",
            "- The Pill Caddy is a belt-worn organiser that holds only medication.",
            "- Twelve of any one medicine pack into a box (Crafting, Packing, or right-click the stack); double-click the box to unpack. Only full ones go in: merge part-used bottles first.",
            "- Diabetes has its own kit: the insulin pen, the meter, metformin for Type 2, and animal insulin you can make from a pancreas with the right book. Insulin in someone who is not diabetic drops their blood sugar: three doses can put them on the floor.",
        },
    },
    {
        id = "food", title = "Cooking and meals",
        body = {
            "A proper cooked meal does more than fill you. About three hundred calories of one dish within an hour is a meal; two ingredients or more is home-cooked, three and a cook at Cooking 3 is hearty, four (or three and a spice) at Cooking 7 is a chef's meal. Burnt, rotten or raw is nothing. The dish's tooltip shows its tier for you.",
            "",
            "## Good Meal",
            "Low mood and stress ease for three to five hours by tier, more for a dish made of good ingredients and spices, more again at home. The same dish twice in a day does half. It counts as comfort food against depression and as a comfort against burnout.",
            "",
            "## Fuelled",
            "For four hours Strength and Fitness train faster, and one more thing by what the dish was mostly: protein speeds muscle recovery, carbs give back some of the stamina you spend, fat slows hunger.",
            "",
            "## Nourishment",
            "What kinds of food you eat over a week matters too. Fruit and vegetables keep illness off and wounds closing. Protein (meat, fish, eggs, dairy, beans, nuts) rebuilds muscle and blood. Go short of either for four or five days and it starts to show: a low mood, tiring sooner, and slower mending.",
            "- A food's tooltip says what it counts as. A stew counts what went into it. Sweets and crisps count as nothing.",
            "- Tinned and jarred food counts the same as fresh, so preserve the harvest for winter.",
            "- A multivitamin a day covers most of a day's fruit and vegetables.",
            "- A week of everything makes you Well Nourished: a small bonus. The Diet section of the health panel says what you are short of, more with First Aid.",
            "",
            "## Need to know",
            "- The cook's level goes on the dish, so a good cook feeds everyone well.",
            "- Training or running Stuffed can give you a side stitch.",
            "- Diet goals in the fitness window: Bulk for Strength while you gain weight, Cut for Fitness while you lose it.",
            "- Meal Prepper starts on a good diet. Keen Cook's meals count a tier up for burnout. Sensory Issues gets nothing from a texture it cannot stand. Vegetarian, Gluten and Lactose Intolerance refuse or suffer their foods.",
        },
    },
    {
        id = "fitness", title = "Fitness and training",
        body = {
            "Four muscle groups (arms, chest, core, legs) tire as you train them and recover over a day and a half. The fitness window asks for reps, not minutes, shows each group's state and the experience an exercise would give right now, and offers training plans.",
            "",
            "## Train at the right time",
            "A rested group trained a day or two after its last session is Ready and pays extra. Come in Sore and it pays less; Overworked, much less. Push a sore group and you can pull a muscle: pain, stiffness, and no training that group for a day and a half.",
            "",
            "## Plans and magazines",
            "Pick a plan (Full Body for everyone, five more from magazines) and do the day's job to be On Plan: more experience, faster recovery, a better Vitality exercise score. Miss a day and you are off it for two. Fitness magazines teach their plan and add to all experience for good.",
            "",
            "## Need to know",
            "- Pumped after fifteen minutes of training: three hours of mood relief, and a comfort against burnout. Seven hard days in a row and you are Overtrained until two easy ones.",
            "- Curls, One-Arm Curls and Overhead Press work with whatever heavy thing you carry: a log, a car battery, a propane tank. A weight bench nearby makes barbell work pay more.",
            "- Stretching gives no experience but doubles recovery while you do it and leaves you Loosened Up.",
            "- Jogging, carrying and hard work tire the muscles a little, never badly; only exercise in the window can overwork or pull one.",
            "- A hot water bottle held on sore muscles speeds their recovery; carried warm to bed it helps every group.",
            "- Every bonus and penalty on a gain (training state, plan, magazines, Newbie Gains, age, burnout) multiplies into one factor, and a penalty can never cost you experience you already have.",
            "- Your conditions read it: a workout lowers blood sugar, burpees set off Asthma, heavy lifting strains a Heart Condition, legwork helps Brittle bones.",
        },
    },
    {
        id = "laundry", title = "Laundry",
        body = {
            "Clothes get dirty, bloody, sweaty and damp, and each of those has a cost. Washing by hand only gets them so clean (a washboard helps, soap helps more); a washing machine gets them fully clean and fresh. Wringing leaves them damp, and damp clothes left six hours go musty.",
            "",
            "## Drying",
            "By the fire, in a dryer, in any container, or on a clothesline, which dries with the weather and airs out staleness in daylight. Clothes dry very slowly on your body and gather smell while they do, so dry them before you wear them.",
            "",
            "## Stale and musty",
            "Worn clothes build up sweat: shirts, trousers and socks fastest, jackets slowly. The Stale Clothes, then Musty Clothes moodle lifts your unhappiness a little from the worst thing you wear; a musty garment over a wound counts as dirty for infection. Freshen up clothes at any water source.",
            "",
            "## Need to know",
            "- Fresh Clothes: everything you wear clean, dry and fresh gives a small, steady mood lift, doubled if it was line-dried in daylight. Getting into fresh clothes is a comfort against burnout.",
            "- Blood left three days sets a stain only bleach gets out. Washing wears fabric a little; bleach a lot.",
            "- A poncho takes the blood and dirt for the parts it covers. Fabric protector or fabric wax halves what sticks. Dryer sheets slow staleness.",
            "- Right-click a washing machine: Put dirty clothes in the washer loads everything dirty you carry in one go.",
            "- Sweaty, Cool Customer, Slob, Homemaker and Sensitive Skin change how much any of this matters to you. Germaphobe feels all of it twice.",
        },
    },
    {
        id = "reading", title = "Reading",
        body = {
            "Every novel, comic, magazine and newspaper has a genre, a page count and a hidden quality. A novel is a long read, hours of it, and the relief arrives page by page and deepens the longer you sit with it. Put it down and pick it up within fifteen minutes and you are still in it. Right-click: Read a chapter reads about half an hour and stops.",
            "",
            "## Taste",
            "Each character likes one genre and dislikes another, found out about thirty pages in. A liked book does more; a disliked one does less and bores you. The Notes tab keeps what you have found out.",
            "",
            "## Good Read",
            "Finishing a book gives a Good Read moodle for a day or two (Great Read for a good book or a liked genre, Loved It for both), with one bonus set by the genre: a stat that eases, a few skills that train a little faster, or quicker pages for serious reading.",
            "",
            "## Need to know",
            "- Your place is kept per character and on the copy of the book.",
            "- An hour of reading is a comfort against burnout. At home a page does more good. Concussed, reading does half as much and hurts.",
            "- About two hundred real books from before 1993 turn up in loot.",
            "- Skill books, recipe magazines and fliers are the game's own and unchanged.",
        },
    },
    {
        id = "conditions", title = "The conditions at a glance",
        body = {
            "Each negative trait is a condition with its own rhythm. One line each on what to keep in mind; the trait description on the creation screen has the rest.",
            "",
            "- Multiple Sclerosis: heat is the enemy, and energy is a daily budget of spoons. Amantadine daily, a cool body, rest.",
            "- Arthritis: stiff joints that flare in the cold and damp; a grip that slips mid-swing. Painkillers and prednisone for flares, warmth and stretching for the rest.",
            "- Asthma: irritated airways that build to an attack zombies can hear. Keep the inhaler close; avoid smoke, dust, cold air and running on bad days.",
            "- Diabetes: a hidden blood sugar. Type 1 doses insulin against what it eats; Type 2 keeps weight down and takes metformin. The meter is how you find out which way it is going.",
            "- Heart Condition: exertion, cold, panic and a heavy load build strain to chest pain; push through it and the heart gives out. Beta blockers daily, nitroglycerin for the pain, rest.",
            "- Hemophilia: bleeds never stop on their own; stitches are what stop them. Clotting powder only halves them.",
            "- Migraines: hours of pain and nausea from triggers you work out over time (the Notes tab keeps them). Sumatriptan at the aura, then a dark room.",
            "- Brittle: a solid hit can fracture a limb. Legwork helps; age makes it worse.",
            "- Major Depressive Disorder: episodes that hold the mood down for days. Antidepressants need three days to work; comfort food, exercise and sleep help; burnout makes episodes likelier.",
            "- Epilepsy: seizures with an aura; anticonvulsants cut them, sleep loss and burnout bring them on.",
            "- Fear of Blood: slower first aid and fainting at the sight of a wound, your own blood included.",
            "- Anaemic: needs iron; short of it you tire, chill and rebuild blood slowly.",
            "- Smoker and Alcoholic: cravings and withdrawal, anger, burnout from going without; quit or relapse. Caffeine Dependent gets a headache half a day without coffee.",
            "- Germaphobe, Sensory Issues, ADHD: dirt and stale clothes stress one; scratchy clothes, noise, crowds, sun and textures overload the next into a meltdown or shutdown; the third bores fast, drifts off and hyperfocuses, and coffee helps.",
            "- Hallucinations: phantom zombies, sounds and whispers that no moodle gives away. Tinnitus: your own gunfire deafens you a while.",
            "- Gluten and Lactose Intolerance, Vegetarian: a gut flare from the wrong food, or a refusal to eat it.",
            "- Gout: rich food and drink build to a flare, a foot on fire for days with no running. Allopurinol daily, colchicine for a flare, plain food and water. Underactive Thyroid: tired, low, cold and gaining weight until the daily levothyroxine. Both 40s and 50s.",
            "- Essential Tremor: shaky hands, worse on coffee, tired, stressed or cold; a drink steadies them for an hour, beta blockers while they last. Hay Fever: sneezing fits zombies hear, March to August; antihistamines. Carpal Tunnel: hours of the same hand work numb your hands; rest, a splint, or change the job.",
            "- A Really Bad Day: you start drunk, sick, cut, naked, with the house on fire. Wounded: a broken left arm, four fresh wounds and one bandage; splint, disinfect, find painkillers. Robbed: shot, with the bullet still in under your own rag of a bandage, naked, the house emptied; tweezers, stitches, clothes. Hunted: a horde on the house a few hours in, a helicopter that afternoon, a pack at dawn for three days; pack a bag and keep moving. Hunted by Sprinters: the same, and every one of them runs. Swarmed: four times the zombies in the map cell you start in; get out of it, or clear it.",
            "- The positive traits are the other side of the same systems: Good Clotter, Thick Skull, Fast Recovery, Steady Hands, Grit, Level Headed, Nomad, Homemaker, the fitness traits and the rest.",
        },
    },
    {
        id = "age", title = "Age",
        body = {
            "Every character is in their 20s, 30s, 40s or 50s and the creation screen asks for it first. The 30s are the game as it is. The young start barely trained and learn fast, and their bodies forgive everything; the old arrive knowing their trade and recover slowly.",
            "",
            "## The four",
            "- 20s (costs 5): two levels off your occupation's main skill and one off its others, never below 0, with the occupation's XP bonus kept. Every skill trains x1.15, anything under level 3 x1.3, weapon skills x1.15, Fitness and Strength x1.5. Fast recovery and healing. A head that panics and angers quicker, gets hooked faster and craves sooner, and has more depressive and psychotic episodes.",
            "- 30s (free): the game as it is.",
            "- 40s (free): +2 on the main skill, +1 on the rest; the trade trains a little faster; a body a little slower to recover; conditions act up more.",
            "- 50s (gives 6): +3 and +2; the trade trains faster, new skills slower; a body much slower to recover; everything you take lingers; conditions act up much more.",
            "",
            "## Age traits",
            "Each decade has traits only it can take. The 20s: Quick Study, Natural, Hot-Headed, Restless, Bottomless Pit. The 40s: Pace Yourself, Settled. The 40s and 50s: Reading Glasses, Bad Back, Bad Knees, Old Hand, Delicate Stomach. The 50s: Old Injury, Set in Their Ways, Seen It All, Cast Iron, Old Bones Know Rain.",
            "",
            "## What an age cannot take",
            "The 20s cannot take Arthritis, Type 2 Diabetes, Gout, Underactive Thyroid or Hard of Hearing: conditions of later life. A trait an age cannot take says so in its description and the creation screen hides it until you pick an age that can. Some traits cost more or fewer points by age, shown beside the cost in red or green.",
            "",
            "## What each age wants (sandbox: Age Wants)",
            "- 20s: three days in the same patch of map gives you itchy feet (bored faster, a little low) until you set foot somewhere new; a night that ends before seven leaves you slow for an hour unless there is coffee.",
            "- 40s: a morning coffee and a meal at the usual hour each cheer you a touch.",
            "- 50s: the same bed, a meal at yesterday's hour and a morning drink keep you right; three broken days in a row put you out of routine until two kept ones. The cold reaches your joints sooner and a cold night sleeps worse (a hot water bottle fixes that). A proper bed and a comfy chair rest you more.",
            "- The health panel names your age and the want that is up.",
            "",
            "## Need to know",
            "- A Smoker starts with the years on their lungs their age implies: nearly clean in the 20s, over half gone in the 50s.",
            "- The sandbox can turn age off, set a default decade, switch the wants off, and set the profession levels per decade.",
        },
    },
    {
        id = "mods", title = "The companion mods",
        body = {},   -- built below from DanTraits_GuideData.companions (DanTraits_GuideModsPage)
    },
}

-- The companion mods, from the same project. id is the mod id (mod.info), workshop
-- the Steam Workshop item id once published (nil until then), needs another mod
-- the companion requires. DanTraits_GuideModsPage builds the "mods" page from
-- this list: each one's blurb and a line saying whether it is installed (the
-- game's active mod list), on the Workshop, or not yet released; an installed
-- companion that put a page (or pages) in DanTraits_GuideExtra is pointed at.
DanTraits_GuideData.companions = {
    { id = "DansVanillaFixes", name = "Dan's Vanilla Fixes",
      blurb = "Small fixes and conveniences: working cold packs and coolers that keep food fresh, rarity colours on every item name, item info in tooltips (read time, uses left, what clothing covers and how it compares), a collection checklist for books, tapes, CDs and mementos, and store stock that makes sense." },
    { id = "BaseUnloader", name = "Base Unloader",
      blurb = "Puts a loot run away for you. Right-click the car or any container, say once where each kind of thing lives (drag, or let it suggest), and the character walks the lot round the base. Draw base zones, tag containers, keep some off limits, and open a base inventory that knows where everything is." },
    { id = "MapLegend", name = "Map Legend", workshop = "3831306437",
      blurb = "A symbol and colour key on the world map so your marks mean something a month later, shared across characters or kept per character; click a row to draw with that symbol." },
    { id = "VitalityAppliances", name = "Vitality Appliances",
      blurb = "Two appliances. The Slow Cooker sits on a counter with a removable crock: four times slower than a stove, never burns, keeps food from spoiling while it is on, and nine Kentucky home-cooking recipes; anything from the crock counts as home cooking for Vitality and each dish as variety of its own. The Brick Smoker is built outdoors with Masonry: feed it wood and 8 hours of smoke makes meat, poultry or fish Smoked (keeps about two weeks), a full day Smoke-Dried (about four months)." },
    { id = "VitalityCartridges", name = "Vitality Cartridges", needs = "SpiffBoy",
      blurb = "Games for the SpiffBoy handheld console mod: Still Water (paced breathing that calms a sensory overload and eases stress), Steady (a reflex test that shows what drink, a sugar low or a concussion are doing to you), Spiffo Walk (a pedometer pet), First Aid Quiz (this mod's medicine, and it teaches a little First Aid) and Spiffo Pup (a pet to look after)." },
    { id = "VitalityChallenges", name = "Vitality Challenges",
      blurb = "Scenarios in the Challenges menu: Pile-Up, Nomad (walk to the Louisville tower, no driving, one life) and The Last Broadcast (keep a radio station on air, one show a night, as the listeners grow)." },
}

-- is that mod loaded (the game's active mod list; false when it cannot be asked)
local function modInstalled(id)
    local found = false
    pcall(function() found = getActivatedMods():contains(id) == true end)
    return found
end
DanTraits_GuideModInstalled = modInstalled

-- how many pages another mod registered for itself (Vitality Appliances has one
-- an appliance)
local function pagesOfMod(id)
    local n = 0
    for _, p in ipairs(DanTraits_GuideExtra or {}) do
        if type(p) == "table" and p.mod == id then n = n + 1 end
    end
    return n
end

-- the "mods" page, built now: template is the page in pages above (id, title, picture)
function DanTraits_GuideModsPage(template)
    local body = {
        "Smaller mods from the same project, each doing one job and each working on its own. This mod reaches into them where it helps (the Slow Cooker's meals count as home cooking, a cartridge calms a sensory overload), and the ones that are installed add a page of their own further down this list.",
        "",
    }
    for _, c in ipairs(DanTraits_GuideData.companions) do
        body[#body + 1] = "## " .. c.name
        body[#body + 1] = c.blurb
        local status
        if modInstalled(c.id) then
            local own = pagesOfMod(c.id)
            status = own > 1 and "Installed: its own pages are further down this list."
                or own == 1 and "Installed: its own page is further down this list." or "Installed."
        elseif c.workshop then
            status = "On the Workshop: search for \"" .. c.name .. "\" (item " .. c.workshop .. ")."
        else
            status = "Not yet on the Workshop."
        end
        if c.needs then status = status .. " Needs the " .. c.needs .. " mod." end
        body[#body + 1] = status
        body[#body + 1] = ""
    end
    body[#body] = nil   -- the trailing blank
    return { id = template.id, title = template.title, picture = template.picture, body = body }
end

-- the page as data too (the tab rebuilds it live each time the window opens)
for i, p in ipairs(DanTraits_GuideData.pages) do
    if p.id == "mods" then DanTraits_GuideData.pages[i] = DanTraits_GuideModsPage(p) end
end

-- What's new: shown once per installed version, the first time a game loads after
-- the update (DanTraits_WhatsNew.lua), and kept as the guide's last page. The
-- version is the one these notes are for; the dialog titles itself with the
-- version the game reports from mod.info.
DanTraits_GuideData.whatsNew = {
    version = "1.5.2",
    lines = {
        "## Catchable illness",
        "Six illnesses anyone can catch, no trait needed: a common cold (from being wet and cold, or the game's own catch-a-cold meter, now caught at 90 with a hidden incubation instead of all at once at 100), the flu (November to March), pneumonia (while a cold or the flu runs and you keep exerting, stay soaked or chilled, smoke or have Asthma), strep throat (mostly after a cold), a stomach bug (eating with dirty or bloody hands) and food poisoning (rotten, raw or stale food). Each has an incubation, a course that climbs to a peak and eases, and immunity after. Rest and sleep, best at home, speed it along; running slows it; antibiotics clear the bacterial ones (strep, pneumonia, the stomach bug, food poisoning) and do nothing for a viral one, so guessing wrong wastes the course. Smokers, asthmatics, Heart Condition, Diabetes and the 50s get it worse; good sleep, food and Vitality resist it. Off until you turn it on: Catchable Illness on the Vitality: Health sandbox page, with how often and each illness on its own.",
        "",
        "## One fever",
        "Every fever is now one: a wound infection and each illness feed it, the worst plus half the rest, and it is what the game shows as sick and what Sleep, Migraines, Heart Condition, Epilepsy, MS, Hallucinations, Asthma, Diabetes and burnout react to. Past the top of the scale the fever itself drains health, so two bad fevers together can kill: a flu at its peak with pneumonia on top is the one to fear. Painkillers and the cold medicines take 40% off the felt fever but not the danger.",
        "",
        "## What First Aid tells you",
        "The health panel has an Illness section. At First Aid 0-2 you see the signs (a runny nose and a cough, an upset stomach, feverish); 3-5 a guess (a stomach bug and food poisoning look the same, so antibiotics are a gamble); 6-8 the name, viral or bacterial, the day and the way it is going, the fever to a tenth of a degree; 9-10 how long it has left and what is still brewing.",
        "",
        "## Six medicines from a 1993 shelf, and herbs",
        "Pink Stomach Relief, Motion Sickness Tablets, Promethazine (prescription), Night-Time Cold and Flu Liquid, Daytime Cold and Flu Capsules and DM Cough Syrup. They ease the symptoms (nausea, cramps, the cold, the fever) and never the course; the night liquid puts you to sleep, the day capsules make you jittery, and each has a too-many effect. Antihistamines ease a cold a little. The game's own herbs help too, eaten or as a spice in a hot drink or a dish: ginger, lemongrass and mint for nausea, chamomile for cramps, common mallow and thyme for a cold, honey for a cold and aches, black sage for aches. They are in the loot only while Catchable Illness is on.",
        "",
        "## Two more crippled starts",
        "- Hunted by Sprinters (-16): Hunted at twice the points, and every zombie it sends runs.",
        "- Swarmed (-8): the map cell you start in holds four times the zombies. Stacks with Hunted. Singleplayer only.",
        "",
        "## The companion mods in this guide",
        "The companion mods page now says which of them you have installed and which are on the Workshop, and each one you have adds a page of its own after it: Dan's Vanilla Fixes, Base Unloader, Map Legend, the Slow Cooker, Vitality Cartridges, Vitality Challenges. Any mod can add a page the same way.",
        "",
        "## Changed",
        "- Home cooking from the Slow Cooker mod counts: anything served from its crock moves your diet score half again as much, and each of its named dishes counts as variety of its own. Neither mod needs the other.",
        "- SpiffBoy's new console engine (its 2026-10-31 update) is supported: screen time, the old-games relief, the burnout comfort and the Vitality Cartridges all read the console wherever it is, in a bag, on the floor or in a car. Spiffo Walk counts steps only from a console you carry.",
        "- Brittle is open to every age again (Age 2.0 had locked it out of the 20s).",
        "- Lighter with Wound Damage off: with that sandbox option off the mod gives the game's wound damage back every frame, and it was checking all seventeen body parts to do it, hurt or not. It now asks the game once whether you are injured at all. With the option on (the default) nothing changes.",
        "",
        "## Fixed",
        "- Revolvers and shotguns reload with a chest rig on. A bug in the game's own reload script: wearing a chest rig, ALICE belt or shoulder holster with no ammo strap, reloading a revolver or shotgun threw errors every frame and the gun never loaded.",
        "- A 20s character who woke before seven stayed Drowsy all day: the slow morning now lends the tiredness and takes it back after the hour.",
        "",
        "## For modders",
        "An API: DanTraits_API.lua and API.md in the mod folder. Read a character's traits, Vitality, burnout, blood, illness and fever; add a Guide page; mark food as home cooking; adjust the values this mod computes; run on its clocks. Map Legend has one too.",
        "",
        "## Before this",
        "1.5.0 brought Age 2.0, burnout, the first four crippled starts and the game's traits left alone, 1.5.1 a much lighter frame path; both are in the changelog on the Workshop page.",
    },
}
