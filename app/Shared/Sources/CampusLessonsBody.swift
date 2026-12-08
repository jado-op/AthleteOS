import Foundation

// V10 Campus (owner's notebook, 2026-12-08): what alcohol, nicotine and co. do to a growing athlete, how to
// look into a supplement before using one, and what the body's signals mean (HRV, resting heart, Recovery and
// Strain). Education only: facts with their source, never a dose, never "take this".

let substanceLessons: [CampusLesson] = [
    campusLesson("sub-alcohol", "Alcohol and a growing athlete", 4,
                 hook: ("Still building until about 25", "Your brain and body are still under construction. Alcohol lands on a building site, not a finished house."), [
        ("What alcohol is", "Alcohol (ethanol) is a drug that slows the brain down. It changes judgement, reaction time, balance and mood within minutes, and the liver needs roughly an hour or more to clear each drink."),
        ("Why age matters", "The parts of the brain that plan, judge risk and control impulses keep developing into the mid-twenties. Large surveys found that people who started drinking before 15 were about four times as likely to become dependent on alcohol as people who started at 21 or later."),
        ("What it means for sport", "Alcohol makes you pee out more fluid than you drink, blunts the rebuilding of muscle after training, and makes sleep worse. Hangovers cut speed, reaction and decision-making for the next day. In most countries it's also illegal under 18, and many teams have their own rules."),
    ], example: "Noah, 17, went to a party two nights before a tournament and drank 'only a few'. His watch showed his worst sleep in a month, and his legs felt heavy in the first game. The next season he made a deal with himself: nothing in the week of a competition, and nothing at all while he's under age.",
                 ["Your brain keeps developing into your mid-twenties.", "Starting early goes with a much higher chance of problems later.", "Alcohol hurts sleep, recovery and the next day's play."]),

    campusLesson("sub-alcohol-recovery", "Alcohol, sleep and recovery", 4,
                 hook: ("The workout you undo at night", "Training is the stress, recovery is where you get better — and alcohol gets in the way of recovery."), [
        ("Less rebuilding", "In a study of trained men, drinking alcohol after a hard session cut the muscle's protein building by about a quarter even when they also had protein, and by more than a third when the alcohol replaced the protein."),
        ("Worse sleep", "Alcohol can make you fall asleep faster, but it breaks up the second half of the night and cuts REM sleep — the part linked to learning skills and memory. You wake up less recovered than the hours suggest."),
        ("Your watch sees it", "Wearable studies show a dose-dependent effect: the more someone drinks, the lower their heart rate variability and the higher their resting heart rate during the night. In ATHLE that shows up as a lower Recovery the next morning."),
    ], example: "Lena, 19, tracked her nights for a month. After evenings with a few drinks her HRV was clearly under her usual and her resting heart was 6 beats higher — on days she hadn't even trained hard.",
                 ["Alcohol after training blunts muscle rebuilding.", "It breaks up sleep, even when you fall asleep fast.", "Your HRV and resting heart show the hit the next morning."]),

    campusLesson("sub-nicotine", "Nicotine: vapes, pouches, cigarettes", 4,
                 hook: ("Small device, big dose", "Nicotine comes in sweet flavours and tiny pouches now. Its effects haven't changed."), [
        ("What nicotine does", "Nicotine is a stimulant: it narrows blood vessels, raises heart rate and blood pressure, and is highly addictive. A teenage brain gets hooked faster than an adult one, and nicotine can affect attention and learning while the brain is still developing."),
        ("Smoking and your engine", "Smoke contains carbon monoxide, which grips your red blood cells far more tightly than oxygen does. Fewer red cells carry oxygen to your muscles, so endurance drops. Vapes skip most of the smoke but still deliver nicotine, and their long-term effects on the lungs aren't known yet."),
        ("Pouches and snus", "Nicotine pouches are common in some team sports. No smoke doesn't mean no effect: the nicotine still raises your heart rate, can irritate the gums, and builds the same addiction. Some pods and pouches hold as much nicotine as a whole pack of cigarettes."),
    ], example: "Mats, 16, started using pouches because older players on his hockey team did. By spring he needed one before every practice and felt restless without it. With his doctor's help he tapered off over the summer — the first two weeks were the hardest.",
                 ["Nicotine is a strong, fast addiction — fastest in teenagers.", "Smoke steals oxygen from your muscles.", "Vapes and pouches still deliver the full drug."]),

    campusLesson("sub-cannabis", "Cannabis and THC", 4,
                 hook: ("Stronger than it used to be", "The cannabis around today is much stronger than the cannabis of your parents' generation."), [
        ("What THC does", "THC is the part of cannabis that makes people high. It slows reaction time, coordination and short-term memory, and the effects on attention can last longer than the high itself."),
        ("In a growing brain", "Regular use as a teenager goes with problems in memory, attention and motivation, and with a higher risk of anxiety and psychosis in people who are prone to them. The earlier and more often, the stronger the link."),
        ("Rules in sport", "THC is on the World Anti-Doping Agency's list of substances banned in competition. Edibles and vapes make the amount hard to judge, and a positive test can cost you competitions or a scholarship."),
    ], example: "Jay, 18, thought weed helped him sleep after games. When he stopped for a month to be safe before a tested tournament, he noticed he remembered plays better at video sessions — and his sleep settled after the first week.",
                 ["THC slows reactions, coordination and memory.", "Today's cannabis is much stronger than it was.", "It's banned in competition by anti-doping rules."]),

    campusLesson("sub-saying-no", "Saying no without losing your team", 3,
                 hook: ("The hardest rep is social", "Most people don't start drinking, vaping or smoking because they decided to. They start because everyone around them did."), [
        ("Why it's hard", "Belonging to a team is one of the best parts of sport. That's exactly why the pressure works: saying no can feel like saying no to the group."),
        ("What works", "Have a short reason ready that's true for you: 'I've got a game Saturday', 'I'm driving', 'I'm off it for the season.' Hold something else to drink. Leave early if the night is heading somewhere you don't want to go. Most people respect a calm, simple no."),
        ("You're not the only one", "Surveys of teenagers keep finding that many think their friends drink or vape more than they actually do. Saying no often makes it easier for someone else to say no too."),
    ], example: "Sofia, 16, was captain and didn't want to drink at the team party. She brought a bottle of iced tea, said 'I'm good, big game Saturday', and stayed for the music. Two younger players told her later they'd been glad someone did.",
                 ["Pressure works because the team matters to you.", "A short, true reason is enough.", "Your no makes it easier for others."]),
]

let substanceExtraSupplementLessons: [CampusLesson] = [
    campusLesson("su-checklist", "Before you use any supplement", 5,
                 hook: ("Research it like a scout", "Supplements aren't for using blindly. A good scout checks a player thoroughly before signing — do the same with anything you put in your body."), [
        ("1 · What problem?", "Start with the exact problem: tired at practice, slow recovery, a blood test that came back low. Most problems have a cause in sleep, food, training or stress. If you can't name the problem, there's nothing for a product to solve."),
        ("2 · Food first", "Could a meal, a snack, milk or more sleep fix it? For almost every teenager the answer is yes, and food comes with many nutrients together."),
        ("3 · Evidence in people like you", "Look for reviews of many independent studies, in athletes of your age and sport — not one study, not adults only, not the brand's own website. Only a handful of supplements have strong evidence at all, and almost none of it is in teenagers."),
        ("4 · Safety and testing", "Supplements can contain things not on the label. In tested sport, only products with independent batch testing lower that risk, and the athlete stays responsible for anything found. Check for interactions with medication."),
        ("5 · Decide with a professional", "Under 18, the decision belongs with a parent or guardian and a doctor or sports dietitian. Vitamin D or iron, for example, make sense when a blood test shows a real deficiency — as treatment, with a doctor."),
    ], example: "Amira, 17, wanted an iron supplement because a teammate said it gave her energy. Following the checklist, she asked her doctor for a blood test first. Her iron was fine; her sleep wasn't. She kept her money and changed her bedtime.",
                 ["Name the problem before looking for a product.", "Check evidence in people like you, from independent studies.", "Under 18, decide with a parent and a professional — after a test where one applies."]),
]

let bodySignalLessons: [CampusLesson] = [
    campusLesson("bs-hrv", "What your HRV means", 4,
                 hook: ("Your heart isn't a metronome", "A healthy heart doesn't beat like a clock. The tiny changes in time between beats tell a story about your recovery."), [
        ("What HRV is", "Heart rate variability (HRV) is how much the time between heartbeats varies, measured in milliseconds. Your watch reads it mostly while you sleep. It reflects the balance between the 'go' system (stress, effort) and the 'rest and digest' system."),
        ("Higher than your usual, lower than your usual", "When you're recovered, HRV tends to sit at or above your own usual. Hard training, short sleep, alcohol, stress, heat or a cold starting can push it down. That's why ATHLE compares you only with yourself."),
        ("Why your number isn't someone else's", "HRV differs hugely between people — one healthy athlete's usual can be three times another's. Age, genes, the device and the time of measurement all matter. A teammate's number tells you nothing about yours."),
    ], example: "Kai, 16, saw his HRV drop from his usual 70 to 52 ms over three nights during exam week. He hadn't trained more — he'd slept less and worried more. When exams ended, it came back within a few days.",
                 ["HRV is the variation between heartbeats.", "Under your own usual often means stress or fatigue.", "Never compare your HRV with someone else's."]),

    campusLesson("bs-resting-hr", "Your resting heart rate", 3,
                 hook: ("The number that creeps up first", "Your heart at rest is a quiet signal: when something's off, it often starts beating a little faster."), [
        ("What it is", "Your resting heart rate is how fast your heart beats when you're fully at rest — your watch takes it from your sleep. As fitness grows, the heart pumps more blood per beat, so many athletes' resting rate slowly falls over months of training."),
        ("When it rises", "A resting heart several beats above your usual for two nights in a row often comes with hard training, short sleep, dehydration, heat, alcohol, stress or a cold starting. One night alone means little."),
        ("What to do with it", "It's information, not a verdict. ATHLE asks how you feel when your heart and your other signs agree, and only your answer changes the plan. Feeling ill, dizzy or short of breath is always a reason to stop and see a doctor."),
    ], example: "Priya, 15, noticed her resting heart was 7 beats over her usual two mornings running. She felt fine on day one; by day two she had a sore throat. Taking two easy days meant she missed only one practice instead of a week.",
                 ["Fitter usually means a slower resting heart over months.", "Two nights several beats higher is worth noticing.", "Your feeling decides; the number starts the question."]),

    campusLesson("bs-recovery-strain", "Recovery and Strain, explained", 4,
                 hook: ("Two numbers, no secrets", "Recovery says how ready your body looks this morning. Strain says how much today asked of it. Here's exactly how ATHLE works them out."), [
        ("Recovery %", "Recovery compares this morning with your own usual of the last four weeks: HRV counts most (35 %), then your check-in (25 %), resting heart (20 %) and last night's sleep (20 %). 67 % and up reads Recovered, 34–66 % Moderate, 33 % and under Low. Sleep alone isn't enough for a score."),
        ("Strain 0–10", "Strain adds up minutes × how hard each session felt (0–10) for the day — gym, practice and games. The scale bends: going from 8 to 9 takes about six times the work of going from 1 to 2, because a very hard day is very hard to add to."),
        ("Muscle readiness 1–4", "Each body part gets 1 (ready) to 4 (most tired), from how much of its rest has passed since you trained it hard. Runs and rides count for the legs. If you tell ATHLE your legs are dead, they're at least a 3."),
    ], example: "Tom, 17, had 41 % Recovery after a game and a short night. ATHLE kept his gym session short with no heavy legs. Two days later, back at 78 %, the full session came back.",
                 ["Recovery reads you against your own usual.", "Strain is minutes × effort on a bending scale.", "Muscle readiness: 1 is ready, 4 is most tired."]),

    campusLesson("bs-trends", "Trends beat single days", 4,
                 hook: ("One morning is weather, a week is climate", "Every body signal jumps around from day to day. The skill is reading the trend."), [
        ("Noise is normal", "A late dinner, a warm room or a hard game can move HRV and resting heart for one night. Researchers who study athletes read HRV as a 7-day rolling average for exactly this reason."),
        ("How ATHLE reads it", "Your usual is the middle of your last 28 days and needs 14 of them before ATHLE uses it. A signal counts when it holds for two or more nights, and the strongest note needs two signs agreeing — never one number alone."),
        ("Reading your own charts", "On the twin, the shaded band is your usual range. A few dots outside it are normal; a run of them in one direction is worth a look. Pair what you see with what you did: training, sleep, school, travel."),
    ], example: "Ella, 18, used to panic about one low HRV night. Now she looks at the week: three low nights in a row after a tournament told her to take it easy; one low night after a late film told her nothing.",
                 ["Single days are noisy; weeks tell the story.", "ATHLE needs 14 days before it knows your usual.", "Look for runs, not single dots."]),
]

let bodyAndSubstanceQuestions: [String: [CampusQuestion]] = [
    "sub-alcohol": [
        .trueFalse(statement: "The parts of the brain that judge risk are fully developed by 16.", answer: false,
                   explain: "They keep developing into the mid-twenties."),
        .choice(prompt: "Starting to drink before 15 goes with…", options: ["No difference later", "About four times the chance of dependence", "Better tolerance as an adult"], answer: 1,
                explain: "People who started before 15 were about four times as likely to become dependent."),
    ],
    "sub-alcohol-recovery": [
        .choice(prompt: "What does alcohol after training do to muscle rebuilding?", options: ["Nothing", "Blunts it, even with protein", "Speeds it up"], answer: 1,
                explain: "About a quarter less with protein, more than a third less without."),
        .trueFalse(statement: "Falling asleep faster after drinking means you sleep better.", answer: false,
                   explain: "The second half of the night breaks up and REM sleep drops."),
    ],
    "sub-nicotine": [
        .trueFalse(statement: "Vapes and pouches are nicotine-free alternatives to cigarettes.", answer: false,
                   explain: "They deliver nicotine — sometimes as much as a whole pack."),
        .choice(prompt: "Why does smoking cut endurance?", options: ["Carbon monoxide takes oxygen's place on red blood cells", "It makes muscles bigger", "It lowers heart rate"], answer: 0,
                explain: "Carbon monoxide grips red blood cells more tightly than oxygen."),
    ],
    "sub-cannabis": [
        .trueFalse(statement: "THC is banned in competition under anti-doping rules.", answer: true,
                   explain: "It's on WADA's in-competition list."),
        .choice(prompt: "What does THC slow down?", options: ["Reaction time and coordination", "Only appetite", "Nothing measurable"], answer: 0,
                explain: "Reactions, coordination and short-term memory all slow."),
    ],
    "sub-saying-no": [
        .choice(prompt: "What usually works best when you don't want to drink or vape?", options: ["A long argument", "A short, true reason", "Pretending to"], answer: 1,
                explain: "'Big game Saturday' is enough. Most people respect a calm no."),
    ],
    "su-checklist": [
        .choice(prompt: "What's the first step before any supplement?", options: ["Read reviews online", "Name the exact problem", "Buy a certified one"], answer: 1,
                explain: "No named problem, nothing for a product to solve."),
        .trueFalse(statement: "An iron supplement makes sense for anyone who feels tired.", answer: false,
                   explain: "When a blood test shows low iron — with a doctor."),
    ],
    "bs-hrv": [
        .trueFalse(statement: "A higher HRV than your teammate's means you're more recovered than them.", answer: false,
                   explain: "HRV only compares with your own usual."),
        .choice(prompt: "Which can push HRV under your usual?", options: ["Short sleep, stress, alcohol, a cold starting", "A good night's sleep", "A rest day"], answer: 0,
                explain: "All of those can lower it."),
    ],
    "bs-resting-hr": [
        .choice(prompt: "Your resting heart is 7 beats over your usual for two nights. What next?", options: ["Ignore it", "Notice how you feel and go easier if you're off", "Train extra hard"], answer: 1,
                explain: "The number starts the question; how you feel answers it."),
    ],
    "bs-recovery-strain": [
        .match(prompt: "Match the score to what it says", pairs: [["Recovery", "How ready you look this morning"], ["Strain", "How much today asked"], ["Muscle readiness 4", "Most tired"]]),
        .trueFalse(statement: "Going from Strain 8 to 9 takes the same work as from 1 to 2.", answer: false,
                   explain: "About six times as much — the scale bends."),
    ],
    "bs-trends": [
        .choice(prompt: "One low HRV night after a late film means…", options: ["You're overtrained", "Very little on its own", "Skip the week"], answer: 1,
                explain: "Read runs of days, not single dots."),
    ],
]
