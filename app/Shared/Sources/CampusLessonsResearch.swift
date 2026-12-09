import Foundation

// Campus research pass (owner, 2026-12-09: "put in way more research than before"). Every number in these lessons
// was checked against the study's own abstract or the body's own statement; the source sits with the number in
// `CampusFacts`. Education only: no doses, no calorie counting, no diets; anything medical goes to a parent and a
// professional.

// MARK: Nutrition

let nutritionResearchLessons: [CampusLesson] = [
    campusLesson("nu-hydration-check", "Arriving ready: hydration checks", 4,
                 hook: ("Most start behind", "The water bottle at practice can't fix what the hours before it didn't do."), [
        ("Many athletes start behind", "In a study of 107 young soccer players at a summer camp, 95 were already under-hydrated before practice began — and drinking freely during practice didn't catch them up. What you drink in the hours before matters as much as the bottle in your hand."),
        ("Why it matters", "A review of 28 studies found that being under-hydrated lowered muscle strength by about 5 % and muscle endurance by about 8 %. The American College of Sports Medicine's line is not losing more than about 2 % of body weight as sweat during exercise."),
        ("Simple checks", "Pale, straw-coloured pee usually means you're fine; dark pee means you're behind. Thirst is a useful guide during exercise. Weighing yourself before and after a hot practice shows roughly how much you sweat — your athletic trainer can help you read it."),
        ("Don't overdo it either", "Drinking far more than you sweat can be dangerous too. The goal is enough, not as much as possible."),
    ], example: "Jonah, 14, a football lineman, felt dizzy in August double sessions. His athletic trainer showed him the pee colour chart and weighed him before and after practice. He started drinking with lunch and through the afternoon instead of gulping at the field. The dizziness stopped.",
                 ["Arrive hydrated — catching up during practice is hard.", "Pee colour and thirst are simple, useful checks.", "Too much water is a risk too."]),

    campusLesson("nu-energy-availability", "Running on empty: energy availability", 5,
                 hook: ("Two jobs, one tank", "Food pays for training and for everything else your body does. When training takes too much, the rest goes short — quietly."), [
        ("What energy availability means", "Your body uses food for two jobs: training, and everything else — growing, healing, hormones, bones, your brain. Energy availability is what's left for that second job after training. When too little is left, the body starts cutting back."),
        ("It's common, and not only for girls", "A 2025 review of 46 studies found low energy availability in about 45 % of athletes, and boys and men were affected just as often. The International Olympic Committee calls what follows Relative Energy Deficiency in Sport (REDs). It often happens without anyone meaning it to."),
        ("Signs worth noticing", "Feeling flat for weeks, getting sick often, stress fractures, poor sleep, or getting slower while training more. For girls, periods that stop or become irregular are a signal, not a badge of hard work. One sign proves nothing; a pattern is worth taking to someone."),
        ("What to do about it", "This is a job for your athletic trainer, doctor or a sports dietitian, not guesswork. Regular meals and snacks around training are the usual starting point. Ask a grown-up you trust to help you book the visit."),
    ], example: "Maya, 16, a cross-country runner, added extra runs before her state meet and skipped her after-school snack to feel light. Her times got worse and she caught two colds in a month. Her athletic trainer asked about her eating and her periods and sent her to a dietitian. By spring she was racing well again.",
                 ["Training uses fuel your growing body also needs.", "Low energy availability is common in boys and girls.", "Weeks of tiredness, frequent illness, stress fractures or missed periods: talk to a professional."]),

    campusLesson("nu-iron", "Iron: the oxygen carrier", 4,
                 hook: ("Low before it shows", "You can run low on iron long before a standard blood count notices."), [
        ("What iron does", "Iron helps your blood carry oxygen to working muscles. When your stores run low, hard efforts feel harder and recovery drags."),
        ("Who runs low", "In one US college's athletes, about 31 % of women's iron-store tests showed iron deficiency, against about 3 % of men's. Periods, growth spurts, lots of running and eating little meat all raise the odds."),
        ("Food first", "Iron comes from red meat, poultry, fish, beans, lentils, tofu, leafy greens and fortified cereals. Eating plant iron with something rich in vitamin C — fruit, peppers — helps your body use it."),
        ("Why you don't self-treat", "Too much iron is harmful, and tiredness has many causes. Only a blood test shows what's going on. If you're worried, ask a parent to book a check with your doctor and decide anything about pills together."),
    ], example: "Leo, 15, a vegetarian swimmer, felt wiped out every afternoon for a month. His mom took him to the doctor; a blood test showed low iron stores. The doctor and a dietitian made a plan with him, and six weeks later his sets felt normal again.",
                 ["Iron moves oxygen to your muscles.", "Female, vegetarian and endurance athletes run low more often.", "A blood test, not a guess, decides what to do."]),

    campusLesson("nu-food-worries", "When food starts to feel stressful", 4,
                 hook: ("A known risk of sport", "Sport can put pressure on how athletes think about food. Knowing the signs is part of looking after yourself and your team."), [
        ("It happens in sport", "A large study of Norwegian elite athletes found eating problems in 13.5 % of athletes against 4.6 % of non-athletes — 42 % in women's aesthetic sports. That isn't weakness; it's a known risk of sports that focus on weight, leanness or looks."),
        ("Signs to notice, in you or a teammate", "Guilt or anxiety after eating, strict food rules, skipping meals before weigh-ins or photos, training extra to make up for eating, or hiding eating. Feeling cold, dizzy or always tired can come with it."),
        ("Your body is built to change", "Teenagers grow, and their weight and shape change. That's part of becoming stronger, not a problem to fix."),
        ("Who to talk to", "A parent, your athletic trainer, a school counsellor or a doctor. Eating problems are treatable, and earlier help works better. If a teammate worries you, tell a trusted adult — you don't have to fix it yourself."),
    ], example: "Ava, 15, a gymnast, began skipping lunch before competitions and felt panicky when she couldn't train extra. A teammate told their coach. Ava's mom took her to a doctor, who connected her with a team that helps athletes. She still competes, and food feels calmer now.",
                 ["Eating problems are more common in athletes, especially in weight- or look-focused sports.", "Guilt, strict rules or hiding food are signals to talk to someone.", "Help works — telling a trusted adult is a strong move."]),
]

let nutritionResearchQuestions: [String: [CampusQuestion]] = [
    "nu-hydration-check": [
        .trueFalse(statement: "If water is available during practice, you can't get dehydrated.", answer: false,
                   explain: "Players who started under-hydrated mostly lost even more, despite drinking freely."),
        .choice(prompt: "Which is the better sign you're hydrated before practice?", options: ["Dark yellow pee", "Pale, straw-coloured pee", "Not having peed all day"], answer: 1,
                explain: "Pale and straw-coloured usually means you're fine."),
    ],
    "nu-energy-availability": [
        .trueFalse(statement: "Only female athletes can get REDs.", answer: false,
                   explain: "The IOC describes it in female and male athletes; one review found low energy availability in 49 % of male athletes."),
        .choice(prompt: "Which is a possible sign of low energy availability?", options: ["One bad night before a game", "Getting sick often and slower over weeks", "Being hungry after practice"], answer: 1,
                explain: "A pattern over weeks matters. Hunger after practice is normal."),
    ],
    "nu-iron": [
        .trueFalse(statement: "If you feel tired, start iron pills on your own.", answer: false,
                   explain: "Tiredness has many causes and too much iron is harmful. Get tested and decide with a parent and a doctor."),
        .choice(prompt: "In the college study, iron deficiency without anaemia was…", options: ["About the same in women and men", "About 31 % of women's tests vs about 3 % of men's", "Higher in men"], answer: 1,
                explain: "Periods, growth and endurance training all raise the odds."),
    ],
    "nu-food-worries": [
        .trueFalse(statement: "Eating problems only affect gymnasts and dancers.", answer: false,
                   explain: "They show up in ball-game and endurance athletes too, and in men."),
        .choice(prompt: "You're worried about a teammate's eating. The best first step?", options: ["Watch what they eat and comment", "Tell a coach, athletic trainer or parent you trust", "Keep it to yourself"], answer: 1,
                explain: "A trusted adult can get the right help; it isn't your job to treat it."),
    ],
]

// MARK: Recovery

let recoveryResearchLessons: [CampusLesson] = [
    campusLesson("rc-sleep-bank", "Banking sleep before a big week", 5,
                 hook: ("Weeks, not one night", "Basketball players who slept almost two hours more a night for several weeks got faster and shot better."), [
        ("What sleep extension is", "Sleep extension means more time in bed than usual for weeks, not one long night. Stanford basketball players aimed for 10 hours in bed for 5–7 weeks and ended up sleeping about 111 minutes more a night."),
        ("What changed", "Their timed sprint dropped from 16.2 to 15.5 seconds, and free throws and three-pointers each went up about 9 %. They also said they felt more alert and less tired. It was a small study of 11 players, so treat it as a strong hint, not a promise."),
        ("Why short nights cost you", "Across 69 studies, a night of 6 hours or less cut physical performance by about 7.5 % on average. Afternoon sessions suffered most, and every extra hour awake before training took a little more off."),
        ("How to try it", "Start one to two weeks before the event. Go to bed 30–60 minutes earlier and keep your wake-up time the same. Compare with your own usual sleep — ATHLE shows it — not with someone else's number."),
    ], example: "Marcus, 17, a sprinter, usually slept about 6½ hours on school nights. For the two weeks before the state meet he went to bed 45 minutes earlier and left his phone in the kitchen. His starts felt sharper, and his morning check-ins stopped saying tired.",
                 ["Extra sleep over weeks can sharpen speed and skill.", "Earlier bedtimes work better than late sleep-ins.", "One bad night before a big event is normal — don't panic about it."]),

    campusLesson("rc-caffeine-sleep", "Caffeine and your sleep", 4,
                 hook: ("Still there at bedtime", "The can you drink before evening practice can still be working when you turn the light off."), [
        ("Caffeine sticks around", "Caffeine from energy drinks, soda, coffee or pre-workouts stays in your body for hours. In a sleep-lab study, caffeine taken 6 hours before bed still cut into sleep — the researchers' advice was nothing substantial in the 6 hours before bed. That study used an adult-sized amount; many energy drinks aren't meant for teenagers at all."),
        ("The afternoon trap", "A 4 pm can before a 6 pm practice can mean lying awake at 11. You sleep less, feel flat the next day, reach for more caffeine — and the loop starts again."),
        ("Phones join in", "Across studies of more than 125,000 children and teenagers, using a phone or tablet at bedtime went with about twice the odds of too little sleep. Even having it in the room without using it went with worse sleep."),
        ("Test it on yourself", "Compare your nights with and without late caffeine. Your own nights tell you more than any rule. If you want to use caffeine for sport, ask your athletic trainer or a doctor first."),
    ], example: "Priya, 15, a soccer player, had an energy drink before her 5 pm practices. Her watch showed she fell asleep late on exactly those days. She dropped it for two weeks and fell asleep about half an hour sooner on practice nights.",
                 ["Caffeine can still affect sleep 6 hours later.", "Late caffeine borrows energy from tomorrow.", "Your own nights are the best test."]),

    campusLesson("rc-cold-water", "Ice baths: when they help, when they cost you", 5,
                 hook: ("A tool with a price", "Cold water can make tomorrow feel better — and quietly shrink what your lifting builds."), [
        ("What cold water does", "Ten minutes in cold water can make legs feel less sore and less tired the next day. That helps when you have to perform again soon, like a tournament weekend."),
        ("The hidden cost", "Muscles grow and get stronger because of the stress you put on them. In a 12-week study, men who sat in cold water after every strength session gained less strength and muscle than men who did easy cycling instead; the fast-twitch fibres grew 17 % only in the easy-cycling group. A review of many studies found the same for strength, but not for endurance."),
        ("Match the tool to the week", "In a stretch of games close together, cold water can help you feel ready. In a block where getting stronger is the goal, skip it after lifting. If you use it, it's a choice for that week, not a habit."),
        ("The basics win", "A review of 99 studies found massage helped soreness and tiredness the most; compression and water immersion helped felt tiredness too. Sleep, food and easy movement still do most of the work, and they're free."),
    ], example: "Lena, 16, a volleyball player, took an ice bath after every gym session because her favourite pro did. Her squat stalled all winter. Her coach suggested keeping cold water for tournament weekends only. By spring her lifts were moving again.",
                 ["Cold water eases soreness for a while.", "After every lift it can shrink strength gains.", "Use it for game-dense weeks, not training blocks."]),

    campusLesson("rc-sick-return", "Training when you're sick, and coming back", 4,
                 hook: ("Where the symptoms are", "A stuffy nose and a fever are not the same thing — your body treats them very differently."), [
        ("Above the neck, below the neck", "Whole-body signs — fever, aches, chills, a racing heart, feeling wiped out — are the ones to take seriously. A mild cold in the head is a different story, but easy is still the word."),
        ("What pushing through costs", "In a study of race runners, those with a whole-body illness were about 5 times as likely not to finish; when it started less than a day before the race, about 7 times. Fever and hard exercise don't mix."),
        ("Coming back", "Restart easy and shorter, then build over a few days as you feel normal again. After a fever, chest pain, trouble breathing or a racing heart, check with your athletic trainer or a doctor before hard training. ATHLE eases you back in when you tell it you're well again."),
        ("Sleep protects you", "Regularly sleeping under 7 hours goes with catching more colds. Sleep isn't only recovery — it's part of staying healthy."),
    ], example: "Jonas, 14, a cross-country runner, had a fever two days before a meet and wanted to race anyway. His athletic trainer told him to sit it out, and he did. The next week he did two easy runs first, then raced feeling like himself.",
                 ["Whole-body symptoms mean rest.", "Come back easy and build up.", "Anything off in your chest or heart: get checked first."]),
]

let recoveryResearchQuestions: [String: [CampusQuestion]] = [
    "rc-sleep-bank": [
        .choice(prompt: "How long did the Stanford players extend their sleep?", options: ["One night", "One weekend", "5–7 weeks"], answer: 2,
                explain: "The gains came from weeks of extra sleep, not one long night."),
        .trueFalse(statement: "Sleep loss tends to hurt afternoon performance more than morning performance.", answer: true,
                   explain: "Across 69 studies, morning tasks were largely unaffected; afternoon ones suffered."),
    ],
    "rc-caffeine-sleep": [
        .trueFalse(statement: "Caffeine 6 hours before bed has no effect on sleep.", answer: false,
                   explain: "In the sleep-lab study it still disrupted sleep."),
        .choice(prompt: "What's the best way to see whether late caffeine affects you?", options: ["Ask a friend", "Compare your nights with and without it", "Drink more to find out"], answer: 1,
                explain: "Your own nights are the test."),
    ],
    "rc-cold-water": [
        .trueFalse(statement: "An ice bath after every strength session helps you build more muscle.", answer: false,
                   explain: "In a 12-week study the easy-recovery group gained more strength and muscle."),
        .choice(prompt: "When does cold water make the most sense?", options: ["After every gym day", "Between two games a day apart", "Every night before bed"], answer: 1,
                explain: "It helps how you feel soon after — most useful when games are close together."),
    ],
    "rc-sick-return": [
        .trueFalse(statement: "A fever is a sign to rest, not to push through.", answer: true,
                   explain: "Runners with a whole-body illness were far less likely to finish their race."),
        .choice(prompt: "After an illness, what's the best way back?", options: ["A max test to see where you are", "Easy, shorter sessions that build up", "Double training to catch up"], answer: 1,
                explain: "Build back over a few days as you feel normal."),
    ],
]

// MARK: Mental

let mentalResearchLessons: [CampusLesson] = [
    campusLesson("ps-nerves-excitement", "Nerves or excitement? Same feeling, your call", 4,
                 hook: ("Your body can't tell", "A pounding heart before a big moment feels the same whether you call it nerves or excitement. The name you give it changes what happens next."), [
        ("Same signals", "A fast heart, quick breathing and butterflies come with nerves and with excitement alike. What differs is the label you put on them — and the label changes how the moment feels."),
        ("\"Calm down\" is a big jump", "Going from wired to calm is hard. Going from nervous to excited keeps the energy and points it forward. In experiments, people who said \"I am excited\" before singing, speaking or a maths test did better than people who tried to calm down. They weren't athletes, but the idea carries to a free throw or a start line."),
        ("Your racing heart is fuel", "When people were told their stress response helps them perform, their heart and blood vessels actually responded more efficiently. Your body is getting ready, not breaking down."),
        ("When it's more than nerves", "If worry ruins sleep, eating or school for weeks, or you dread the sport itself, that's more than pre-game nerves. Tell a parent, your athletic trainer, a school counsellor or a doctor."),
    ], example: "Maya, 15, a volleyball server, used to tell herself \"relax\" at the line and felt tighter every time. Now she bounces the ball twice, notices her heart and says \"I'm excited — this is my serve.\" Her hands still shake a little. Her serve goes in more often.",
                 ["Nerves and excitement feel the same in the body.", "Name it excited rather than fighting it.", "Worry that lasts outside sport deserves a real conversation."]),

    campusLesson("ps-perfectionism", "High standards without burning out", 5,
                 hook: ("Two kinds of perfect", "Wanting to be excellent and being afraid of mistakes look alike from outside. Only one of them wears you down."), [
        ("Strivings and concerns", "Wanting to be excellent is one thing. Being afraid of mistakes and of what others think is another. Across 43 studies with almost 10,000 people, high standards weren't linked to burnout — the fear of mistakes and judgement clearly was."),
        ("What burnout looks like", "Feeling worn out all the time, feeling you never achieve anything, and caring less about a sport you used to love. Across 91 studies from 1997 to 2019, these feelings have been rising in athletes."),
        ("Keep the standard, drop the fear", "Judge a session on effort and on the process goals you control. A mistake is information, not a verdict on you. Rest days are part of the plan, not a failure of it."),
        ("Ask early", "If you've stopped enjoying your sport for weeks, or you're exhausted even after rest, talk to your coach, athletic trainer, a parent or a counsellor. Earlier is easier."),
    ], example: "Jonas, 16, a swimmer, redid any lap that wasn't perfect and lay awake replaying races. By February he dreaded the pool. With his coach he switched to two process goals per session and a \"good enough\" lap rule. His enjoyment came back before his times did — and then the times came too.",
                 ["Chasing excellence is fine.", "Fear of mistakes and judgement is what drives burnout.", "Weeks without joy are a signal to talk to someone."]),

    campusLesson("ps-mental-health", "Mental health is health", 4,
                 hook: ("Common, not weak", "Strong athletes struggle too — about a third of elite athletes report anxiety or depression symptoms."), [
        ("How common it is", "Across studies of thousands of elite athletes, symptoms ranged from 19 % for alcohol misuse to 34 % for anxiety or depression. In a survey of more than 23,000 US college athletes, 35 % in women's sports and 16 % in men's felt mentally exhausted. The International Olympic Committee's 2026 statement says these symptoms are common, can come from sport itself, and affect performance."),
        ("Why athletes don't ask", "Young elite athletes say stigma is the biggest barrier — worry about looking weak or losing a spot. Only 40 % of college athletes in women's sports and 54 % in men's said they'd feel comfortable asking for help. Encouragement from someone they trust, often a coach, made the difference."),
        ("Who to tell", "Start with one person you trust: a parent, coach, athletic trainer, school counsellor or doctor. If you ever think about hurting yourself, contact your country's helpline or emergency number now — \"Need to talk to someone?\" in the app lists yours."),
        ("You can keep playing", "The IOC says that with the right support and treatment, many athletes with mental health symptoms keep training and competing safely. Asking usually means you keep playing, not that you stop."),
    ], example: "Leo, 17, a soccer midfielder, stopped sleeping well and snapped at teammates. He was sure telling anyone would cost him minutes. He told his athletic trainer, got connected to a counsellor, and kept playing while he worked on it.",
                 ["Struggling is common among athletes.", "One trusted adult is enough to start.", "Getting help usually means you keep playing."]),

    campusLesson("ps-keep-it-fun", "Why athletes quit, and how to stay", 4,
                 hook: ("A number with nothing behind it", "You may have heard that 70 % of kids quit sport by 13. Researchers traced it back for decades and found no study."), [
        ("The myth", "The 70 % figure gets passed from article to article, but nobody has found a real study behind it. US health surveys show more than half of high-schoolers play organised sport. Many teenagers drop one sport, not all sport."),
        ("What keeps people playing", "In 327 young athletes, about 13 years old, 8 % had dropped out a year later. Enjoyment and wanting to continue predicted who stayed, along with a good coach relationship, support at home and feeling accepted by teammates."),
        ("Sport is good for your head", "Across 30 studies, teenagers who play sport tended to have better self-esteem, more friends and fewer depressive symptoms — more so in team sports. Most of those studies show a link, not proof of cause."),
        ("Protect the fun", "Keep one thing in your week that's just for joy. Notice when the sport stops feeling like yours, and talk about it before you walk away."),
    ], example: "Priya, 14, a basketball player, was ready to quit after a season of only drills. She told her coach she missed scrimmages and asked a friend to join the team. Two months later she was the one staying after practice.",
                 ["\"70 % quit by 13\" has no study behind it.", "Enjoyment and belonging keep athletes in sport.", "Speak up before you quit."]),
]

let mentalResearchQuestions: [String: [CampusQuestion]] = [
    "ps-nerves-excitement": [
        .trueFalse(statement: "The best way to handle nerves is always to calm down completely.", answer: false,
                   explain: "In experiments, calling the feeling excitement beat trying to calm down."),
        .choice(prompt: "A fast heartbeat before a race usually means…", options: ["Something is wrong", "Your body is getting ready to perform", "You aren't ready"], answer: 1,
                explain: "Arousal is your body preparing."),
    ],
    "ps-perfectionism": [
        .choice(prompt: "Which goes with burnout most?", options: ["Setting high goals", "Worrying about mistakes and others' judgement", "Training hard"], answer: 1,
                explain: "Perfectionistic concerns, not high standards."),
        .trueFalse(statement: "Burnout includes caring less about a sport you used to love.", answer: true,
                   explain: "It's one of burnout's three signs, with exhaustion and feeling you achieve nothing."),
    ],
    "ps-mental-health": [
        .trueFalse(statement: "Athletes are mentally tough, so they rarely have anxiety or depression symptoms.", answer: false,
                   explain: "About a third of elite athletes report them."),
        .choice(prompt: "What do young athletes name as the biggest barrier to getting help?", options: ["Cost", "Stigma", "No time"], answer: 1,
                explain: "Worry about looking weak — which is why one trusted person matters."),
    ],
    "ps-keep-it-fun": [
        .trueFalse(statement: "Research shows 70 % of kids quit sport by 13.", answer: false,
                   explain: "No verifiable study stands behind that number."),
        .choice(prompt: "What best predicted who was still playing a year later?", options: ["Height", "Enjoyment", "A winning record"], answer: 1,
                explain: "Enjoyment, with coach, parents and teammates."),
    ],
]

// MARK: Training

let trainingResearchLessons: [CampusLesson] = [
    campusLesson("tr-how-fitness-fades", "How fast fitness fades", 4,
                 hook: ("Less than you fear", "Two weeks off with the flu feels like losing a season. The studies say otherwise."), [
        ("Strength is sticky", "In a study of power athletes who stopped lifting for 14 days, squat changed by under 1 % and bench by under 2 % — neither a real change. Only slow, lowering strength dropped. A short break, an illness or an exam week doesn't erase your work."),
        ("Endurance fades faster", "In endurance athletes who stopped training, aerobic fitness fell about 7 % in three weeks and about 16 % by eight weeks — and then held there, still above people who had never trained. Both studies were small, so read them as a guide, not a timetable."),
        ("Keep the intensity, cut the amount", "Detraining research agrees on one thing: a little hard work keeps most of what you built. In a busy or in-season week, train less often and with fewer sets, but keep some heavy or fast efforts in."),
        ("Coming back", "After a break, ease in over a few sessions. ATHLE makes the first two strength sessions after 14 days off shorter on purpose — that's how the fitness comes back without a setback."),
    ], example: "Theo, 17, a cross-country runner, was off for ten days with the flu and was sure his season was gone. Once well, he eased back in over a week. His first hard session felt rusty but close to normal, and two weeks later he ran a season best.",
                 ["A week or two off costs little, especially strength.", "Endurance fades faster, and comes back fast too.", "In busy weeks, do less but keep some quality."]),

    campusLesson("tr-more-than-one-sport", "Play more than one sport", 4,
                 hook: ("What the champions did", "The best adult athletes usually didn't start with one sport. They played several, and specialised later."), [
        ("The study", "Across 6,096 athletes, 772 of them world-class, the best adults had played more sports as kids, started their main sport later, and improved more slowly at first than national-level athletes."),
        ("Early stars, later surprises", "The top youth performers did specialise earlier — but that didn't predict who became world-class as an adult. A second sport builds movement skills your main sport never asks for."),
        ("Overuse comes from repetition", "Highly specialised young athletes had about 1.8 times the overuse injuries of those who mixed sports. One study offers a rough guide: weekly hours of organised sport at or under your age in years, and more free play than half of it. It's a guide for everyone, not a number about you."),
        ("If you've already chosen", "Playing one sport is fine. Give your body other movement too — the gym, a different activity in the off-season — and plan real breaks from the one motion you repeat most."),
    ], example: "Maya, 16, a swimmer, was offered year-round club swimming. She kept volleyball in the autumn instead. Her shoulders stopped aching by October, and her starts got sharper from all the jumping.",
                 ["Several sports go with longer, healthier careers.", "Your main sport gains from skills learned elsewhere.", "Planned breaks from one motion protect your body."]),
]

let anatomyResearchLessons: [CampusLesson] = [
    campusLesson("tr-prevention-programs", "Prevention programs that work", 5,
                 hook: ("Fifteen minutes", "A few short routines have been tested on thousands of real athletes. They work — if you do them all season."), [
        ("A warm-up that protects", "The FIFA 11+ — running, strength, balance and landing drills before practice — cut football injuries by about 39 % across trials. In 1,892 teenage girls, severe injuries dropped by about 45 % and overuse injuries by about half."),
        ("Nordics for your hamstrings", "You kneel, a partner holds your ankles, and you lower your body forward as slowly as you can. Across 8,459 athletes, programmes with Nordics had up to 51 % fewer hamstring injuries — and repeat injuries were far rarer."),
        ("Landing and the knee", "Programmes that teach soft landings with the knee over the toes, plus strength and balance work, halved ACL tears overall and cut non-contact tears in female athletes by two-thirds."),
        ("Strength beats stretching", "Across trials, strength training cut sports injuries to under a third and nearly halved overuse injuries. Stretching alone made no difference. Stretch if it feels good — just don't count on it as protection. ATHLE puts your sport's prevention staples into your sessions for this reason."),
    ], example: "Lena, 15, a footballer, had a warm-up of jogging and a few static stretches. Her coach switched to the 11+ three times a week. It felt slow at first; by spring the drills were automatic, and two teammates who used to miss games with groin pain played the whole season.",
                 ["The routines that work are short and done often.", "Strength and landing control protect you; stretching alone doesn't.", "Keep them going all season, not only in pre-season."]),

    campusLesson("tr-growth-spurts", "Growth spurts and your body", 4,
                 hook: ("Bones first", "In a growth spurt your bones lengthen before your muscles and tendons catch up. Clumsy for a while is normal."), [
        ("Why skills feel strange", "When bones grow faster than muscles and tendons adjust, things feel tight and skills you had can feel off for a few months. It passes — your talent hasn't gone anywhere."),
        ("Growth plates are soft spots", "Where a tendon pulls on growing bone — just below the kneecap, at the heel — it can get sore. Osgood–Schlatter, a painful bump below the knee, showed up in about 1 in 10 students aged 12–15, more often in those who played sport regularly. Pain there means stop and get it checked, not push through."),
        ("A time to train smart", "In one small study, young footballers were hurt most often between about 13.5 and 14.5, around their fastest growth. Keep strength and technique work going; ease off jumping and sprint volume when a spot hurts, and tell someone."),
        ("Your timing is yours", "Some grow early, some late. A late bloomer isn't behind for good — comparing yourself with a friend who grew early tells you very little."),
    ], example: "Jonas, 14, a basketball player, grew 9 cm in a year. His jump shot felt off and the bump under his knee hurt after practice. He told his coach; they cut his jumping for a few weeks, kept his strength work, and he had his knee checked. By summer his shot was back.",
                 ["Feeling clumsy in a growth spurt is normal and temporary.", "Knee or heel pain while growing: stop and get checked.", "Keep training — adjust how much you jump and sprint."]),
]

let trainingResearchQuestions: [String: [CampusQuestion]] = [
    "tr-how-fitness-fades": [
        .trueFalse(statement: "After 14 days without lifting, athletes lost most of their squat strength.", answer: false,
                   explain: "Squat changed by under 1 % — no real change."),
        .choice(prompt: "Which fades faster during a break?", options: ["Maximal strength", "Endurance fitness"], answer: 1,
                explain: "Aerobic fitness fell about 7 % in three weeks while strength held."),
    ],
    "tr-more-than-one-sport": [
        .trueFalse(statement: "World-class adults mostly specialised in one sport earliest.", answer: false,
                   explain: "They played more sports as kids and started their main sport later."),
        .choice(prompt: "Highly specialised young athletes had … overuse injuries than those who mixed sports.", options: ["Fewer", "About the same", "More"], answer: 2,
                explain: "About 1.8 times as many in a 2018 review."),
    ],
    "tr-prevention-programs": [
        .trueFalse(statement: "Across trials, stretching before sport clearly reduced injuries.", answer: false,
                   explain: "Stretching alone showed no effect; strength training cut injuries to under a third."),
        .choice(prompt: "How much did programmes with Nordics cut hamstring injuries?", options: ["About 5 %", "About half", "About 90 %"], answer: 1,
                explain: "Up to 51 % across 8,459 athletes."),
    ],
    "tr-growth-spurts": [
        .trueFalse(statement: "Feeling uncoordinated during a growth spurt means you've lost your talent.", answer: false,
                   explain: "Bones grow before muscles and tendons adjust; coordination comes back."),
        .choice(prompt: "Pain just below the kneecap during a growth spurt should be…", options: ["Ignored", "Stretched hard", "Stopped and checked"], answer: 2,
                explain: "Pain means stop and get checked."),
    ],
]
