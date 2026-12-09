/**
 * Worked lessons from the owner's Campus specification (chapter 5): Nutrition,
 * Recovery and Training. L008–L010 (fuel, supplements, substances) are held for an
 * outside domain review before they are published (`publish: 'held_domain_review'`):
 * the build validates them but doesn't ship them, and the existing lessons stay.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from './blocks.js';

const all = { minAge: 13 };

export const L008 = {
  id: 'fuel-basics', specID: 'L008', revision: 2, replaces: 'fuel-basics', publish: 'held_domain_review',
  title: 'Fuel is support, not a moral test', subcategory: 'nutrition', minutes: 5, stage: 'understand', age: all,
  concepts: ['nutrition.food-has-several-jobs', 'nutrition.energy-availability'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'energy'], related: ['nu-energy-availability', 'nu-food-worries', 'nu-game-day'],
  changeSummary: 'Rewritten: food’s jobs without moral labels, under-fuelling and getting help.',
  blocks: [
    opening('Food supports living, learning, growing and training. It isn’t a score for how disciplined you’ve been.'),
    explain('Questions instead of labels', 'Calling a food good or bad hides the useful questions: what is this meal for, what is coming up today, what is available, and what feels comfortable around training? The same sandwich can be a sensible choice before a long practice and an ordinary lunch on a rest day. Nothing on this page is a meal plan or a target, and nothing here asks you to count or log what you eat.'),
    example('Two labels', 'A teammate calls a familiar lunch “bad” because it has carbohydrate in it. Another says protein is the only nutrient that matters. Both remove the context. A useful conversation asks what the athlete needs, what food is available, and what’s comfortable and practical around training.'),
    evidence('Food has several jobs', 'Carbohydrate gives fuel, protein helps repair and other body functions, and fats and vitamins and minerals have important jobs too. Enough energy and a varied pattern matter more than turning every food into a performance claim. This is education, not a meal plan: culture, allergies, budget, medical conditions and what food you can get all change what fits.',
      ['fuel-supports-training'], { cls: 'guidance' }),
    visual('food-jobs'),
    evidence('Running low', 'Your body also needs energy for everyday functions and for growing. Too little energy for too long can harm health and performance, but an app can’t diagnose that or work it out from a few answers. Ongoing worries about energy, eating or body changes deserve a conversation with a qualified professional and, if you’re young, a trusted adult.',
      ['reds-low-energy'], { cls: 'guidance' }),
    scenario([
      node('a', 'Before a long event day, nobody has checked whether food will be available. What’s the most useful next step?', [
        ['Start a calorie target.', 'unsafe', 'Counting doesn’t solve the real problem: whether there will be food.'],
        ['Buy a promoted powder.', 'more_info', 'It doesn’t answer the question, and it isn’t needed.'],
        ['Ask about food there, and bring familiar options that suit you, with help if needed.', 'best', 'It solves the practical problem. It isn’t a universal menu: allergies or a medical condition may need individual advice.'],
      ]),
    ]),
    retrieve('Why does “performance, never dieting” change the questions this lesson asks?', 'It asks what helps you train, grow and recover, not how to eat less or look different.'),
    reflect('Is there a practical barrier to getting food around your schedule that an adult, coach or school could help with? Nothing you think here is saved or sent.', { sensitivity: 'sensitive' }),
    closing('Needing fuel is part of being human, not something training has to earn.'),
  ],
};

export const L009 = {
  id: 'su-marketing', specID: 'L009', revision: 2, replaces: 'su-marketing', publish: 'held_domain_review',
  title: 'A supplement claim is not a recommendation', subcategory: 'supplements', minutes: 7, stage: 'compare', age: all,
  concepts: ['supplements.what-a-supplement-can-promise', 'supplements.contamination-and-certification'], safetyTags: ['supplements'],
  tags: ['supplements', 'marketing', 'evidence'], related: ['su-checklist', 'su-risks', 'sc-read-claims'],
  changeSummary: 'Rewritten: separating a sales claim from the research, with the protein evidence.',
  blocks: [
    opening('A product can contain a studied ingredient and still make a claim the research doesn’t support. A convincing label is the start of a question, not the end of one.'),
    example('A made-up powder', '“Science-backed explosive performance.” The linked trial used a different amount, a different product and adults doing a lab task. The label lists a “proprietary blend” without amounts. You can’t fill those gaps by assuming the company picked the best version.'),
    explain('A useful sequence', 'Find the exact claim. Ask whether the ingredient or the finished product was tested. Check who took part, what changed and what side effects were looked at. Ask whether it applies to a growing athlete. Then keep three questions apart: could it help in some situations; is it right for this person; is it allowed under their sport’s rules.'),
    evidence('Three different questions', 'Benefits depend on the ingredient and the situation; contamination and safety need an expert. Whether something is allowed depends on the date, the substance and the sport, and only the current official list answers it.',
      ['supplements-context', 'anti-doping-current-list'], { cls: 'guidance' }),
    evidence('An example from research', 'In healthy adults doing resistance training, protein supplements added a small amount of fat-free mass on average (0.30 kg, 95 % confidence interval 0.09 to 0.52) and a little to one-rep-max strength (2.49 kg, 0.64 to 4.33). That doesn’t mean a teenager needs powder, that the gain is all muscle, or that a product makes you sprint faster.',
      ['protein-ffm', 'protein-1rm'], { simple: 'Adults on average gained a little. That’s not a reason anyone needs a powder.' }),
    visual('protein-panels'),
    explain('Quality seals', 'Third-party batch testing can reduce some contamination worries. It can’t guarantee a product is safe, effective or allowed for every athlete. Never stop or change a medicine because of a lesson; questions about what’s allowed go to qualified support and the current official resources.'),
    scenario([
      node('a', 'A teammate offers you an unlabelled scoop before a match. “Everyone takes it.”', [
        ['Take it: everyone does.', 'unsafe', '“Everyone takes it” isn’t evidence, and you don’t know what’s in it.'],
        ['Say no, and find out what it is, with qualified help if needed.', 'best', 'You can’t check the ingredients, dose or rules for an unlabelled scoop.'],
        ['Take it, it says natural.', 'unsafe', '“Natural” isn’t a safety test.'],
      ]),
    ]),
    safety('If something has already been taken and someone feels unwell, get medical help. Don’t try to work out the cause in Campus.', 'emergency'),
    retrieve('Why doesn’t evidence for one ingredient prove that a mixture works?', 'The mixture has different amounts, other ingredients and wasn’t the thing tested; the study answered a different question.'),
    reflect('What would you want to know before trusting a product claim?'),
    closing('You don’t need to buy something to prove you take your sport seriously.'),
  ],
};

export const L010 = {
  id: 'sub-saying-no', specID: 'L010', revision: 2, replaces: 'sub-saying-no', publish: 'held_domain_review',
  title: 'Saying no, and helping a friend', subcategory: 'substances', minutes: 5, stage: 'apply', age: all,
  concepts: ['substances.saying-no-without-a-speech', 'substances.overdose-is-not-sleep', 'substances.helping-a-friend'], safetyTags: ['substances', 'emergency'],
  tags: ['substances', 'friends'], related: ['sub-alcohol', 'sub-nicotine', 'sub-cannabis'],
  changeSummary: 'Rewritten with an emergency path and how to help a friend afterwards.',
  blocks: [
    opening('A boundary can be short. You don’t owe anyone a detailed argument before saying no to a drink, a vape, a pouch or anything else.'),
    explain('Words that sound like you', 'Try: “No, I’m not having that.” If the pressure keeps going, repeat it, or leave with someone you trust. Sorting out a lift home and a contact in advance makes leaving easier. These are our own examples, not phrases proven to always work.'),
    evidence('Facts without shame', 'Nicotine is addictive and can harm the developing teenage brain. Cannabis can impair attention, coordination and reaction time. These are reasons for informed choices and support, not reasons to call anyone bad. Someone who has already used something can still ask for help and make a safer next choice.',
      ['nicotine-youth', 'cannabis-impairment'], { cls: 'guidance' }),
    evidence('When it’s an emergency', 'A friend who can’t be woken, is breathing strangely or seems seriously unwell after drinking needs emergency help. Don’t assume they can sleep it off.',
      ['alcohol-overdose-emergency'], { cls: 'guidance' }),
    safety('Call your local emergency number and follow the operator’s instructions. Get a responsible adult if one is around, and don’t leave the person alone.', 'emergency'),
    visual('two-paths'),
    scenario([
      node('a', 'Your friend is embarrassed and asks you not to call anyone, but they seem severely unwell.', [
        ['Keep the secret and let them sleep.', 'unsafe', 'Being unconscious isn’t safe sleep. Their safety right now matters more than keeping it secret.'],
        ['Get emergency help and stay with them.', 'best', 'The immediate safety need comes first. A calm conversation can come later.'],
      ], 'b'),
      node('b', 'A week later, it isn’t an emergency. How can you help?', [
        ['Listen, don’t blame, and encourage qualified support.', 'best', 'Support works better than shame.'],
        ['Post about it so they learn.', 'unsafe', 'It breaks trust and helps no one.'],
      ]),
    ]),
    explain('What the app never does', 'Your answers here are about made-up situations. ATHLE never tells a parent or coach anything from them.'),
    retrieve('What’s the difference between helping in an emergency and talking about a friend’s use later?', 'In an emergency you get help immediately, even if they’re embarrassed. Later, you listen, avoid blame and point to qualified support.'),
    reflect('Who could help you leave an uncomfortable situation? You can decide privately; nothing is stored.', { sensitivity: 'sensitive' }),
    closing('Asking for help after something happened is still a useful and responsible thing to do.'),
  ],
};

export const L011 = {
  id: 'bs-trends', specID: 'L011', revision: 2, replaces: 'bs-trends', title: 'A watch reading is one piece of information', subcategory: 'body-signals', minutes: 6,
  stage: 'compare', age: all,
  concepts: ['body-signals.your-usual-has-context', 'body-signals.missing-is-not-zero', 'body-signals.feelings-and-devices-disagree'],
  tags: ['hrv', 'wearables', 'data'], related: ['bs-hrv', 'bs-recovery-strain', 'healthy-data'],
  changeSummary: 'Rewritten: readings in context, missing data, device changes and what comes first.',
  blocks: [
    opening('Your watch may describe last night differently from how you feel. That doesn’t mean either should be ignored. They measure different things, and both have limits.'),
    explain('What the numbers are', 'HRV describes the variation in time between heartbeats. What it means depends on how and when it’s measured. A higher number than a teammate’s isn’t a win. Labels like Recovery or Strain are each company’s own calculations and can’t be swapped for one another.'),
    explain('Three questions for a reading', 'Is it recent? Is it comparable with your own earlier readings? Did the device, the time or your routine change? Missing data isn’t a bad result. A watch that records workouts but not HRV shouldn’t produce an empty recovery score, so ATHLE only shows what really arrived from Apple Health.'),
    evidence('How accurate are watches?', 'Accuracy depends on what a wearable measures and how; sleep is often overestimated. Research on HRV-guided training doesn’t show a universal rule that one low reading means you must stop.',
      ['wearable-accuracy', 'hrv-guided-training'], { simple: 'Watches are good at some things and rough at others.' }),
    rule('What ATHLE does with it', 'Your plan may use your own readings compared with your own usual, as one input among several. Campus explains readings; it never adds a new medical or readiness rule.'),
    visual('hrv-missing-day'),
    scenario([
      node('a', 'One made-up athlete has a lower HRV than usual, feels normal and has no other worries. Another reports pain, and their watch looks ordinary. What comes first?', [
        ['The pain report takes the safety route, whatever the watch says.', 'best', 'Pain goes to stop-and-get-checked. The lower reading is context to keep in mind, not a diagnosis.'],
        ['The watch decides for both.', 'unsafe', 'A normal-looking watch can’t clear pain.'],
        ['Ignore both.', 'more_info', 'Both deserve context; neither can be diagnosed by a lesson.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('Why shouldn’t two companies’ recovery scores be averaged into one number?', 'Each is calculated differently from different inputs, so averaging them mixes things that don’t mean the same.'),
    reflect('Does looking at a number help you decide more clearly, or mostly make you anxious? You can hide optional numbers.'),
    closing('A number can inform a conversation without becoming the final word on your body.'),
  ],
};

export const L012 = {
  id: 'sr-how-much', specID: 'L012', revision: 2, replaces: 'sr-how-much', title: 'Give sleep room without chasing perfection', subcategory: 'sleep', minutes: 6,
  stage: 'understand', age: all, concepts: ['sleep.sleep-is-an-opportunity', 'sleep.one-poor-night', 'sleep.when-sleep-needs-support'],
  tags: ['sleep', 'school'], related: ['sr-consistency', 'rc-caffeine-sleep', 'sr-school-stress'],
  changeSummary: 'Rewritten: sleep opportunity, the recommended range and when to get help.',
  blocks: [
    opening('You can’t force sleep by trying harder. You can sometimes make more room for it, and ask for help when your schedule makes that hard.'),
    explain('Room for sleep, not a sleep test', 'Sleep works best as a regular rhythm, not a score you chase each night. Lying awake and worrying about the number usually makes falling asleep harder. What you can often change is the room you give it: when the evening winds down, when screens and schoolwork stop, and whether early training or late games leave enough time. When your schedule makes that impossible, that is a problem to raise with a coach or a parent, not a personal failing.'),
    evidence('The recommended range', 'Sleep doctors recommend that teenagers aged 13–18 regularly get 8–10 hours per 24 hours. That’s a range for a population, not a diagnosis from one night. Time in bed is a chance to sleep; it isn’t the same as measured sleep. One hard night doesn’t decide tomorrow’s competition.',
      ['sleep-teen-range'], { cls: 'guidance' }),
    visual('sleep-guidance'),
    example('Jordan’s evening', 'Jordan finishes a late practice, travels home and has homework. “Just be more disciplined” doesn’t create extra time. Jordan can pack kit earlier, talk about a recurring clash with a trusted adult and find a routine that’s realistic. The team may also need to look at timing. When the constraint is shared, so is the responsibility.'),
    evidence('Careful with big promises', 'Sleep guidance for athletes stresses individual needs and schedules. A small study asked 11 male college basketball players to sleep longer and their measured sleep rose by almost two hours a night, but without a comparison group it can’t promise the same gains to anyone. Be wary of claims that another hour always makes you a fixed amount better.',
      ['athlete-sleep-individual', 'sleep-extension-basketball'], { simple: 'Sleep matters. Nobody can promise exactly how much better more of it makes you.' }),
    scenario([
      node('a', 'You wake up after a restless night. What helps most?', [
        ['Spend the morning checking sleep-stage estimates.', 'more_info', 'It mostly feeds worry; the estimates are rough anyway.'],
        ['Say how you feel in your check-in, follow the plan and do your normal preparation.', 'best', 'Your plan gets what it needs, and the night isn’t treated as destiny.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Sleep problems that keep going, or tiredness that gets in the way of your day, deserve qualified help. This lesson isn’t a treatment.', 'support'),
    retrieve('How are time in bed, estimated sleep time and how rested you feel related, and how are they different?', 'Time in bed is the opportunity; estimated sleep is a device’s guess at how much of it you slept; feeling rested is your own experience. They usually move together but can disagree.'),
    reflect('Is there one practical change or conversation that could give you more chance to sleep?'),
    closing('A routine you can live with beats a perfect rule you can’t.'),
  ],
};

export const L013 = {
  id: 'dg-attention', specID: 'L013', revision: 2, replaces: 'dg-attention', title: 'Protect attention without declaring war on your phone', subcategory: 'digital', minutes: 6,
  stage: 'apply', age: all, concepts: ['digital.attention-has-a-direction', 'digital.a-personal-attention-experiment'],
  tags: ['phone', 'focus', 'study'], related: ['dg-notifications', 'dg-sleep', 'dg-intentional'],
  changeSummary: 'Rewritten around a small experiment and what one trial can and can’t show.',
  blocks: [
    opening('Your phone connects you to people, teaches you things and helps you travel safely. It can also interrupt what you meant to do. The useful question is what job you want it to have in a particular moment.'),
    explain('A small experiment', 'Pick a bounded experiment: silence non-essential notifications during a short study block, keep the phone away during a technique explanation, or stop a scroll when it pushes out something you value. Keep a way for important people to reach you. Don’t make a permanent rule before you know whether the small change helps.'),
    evidence('What one trial found', 'A 2025 randomised trial recruited 467 adults for a two-week block of mobile internet. Only 119 of them (25.5 %) met the trial’s compliance rule. That matters: a demanding change may not fit everyday life. The trial isn’t proof that teenagers should block all internet, or that phones explain every mental-health problem.',
      ['phone-block-compliance', 'phone-block-installed'], { simple: 'Most adults in the study didn’t manage the full block. Big rules are hard to keep.' }),
    visual('phone-block-funnel'),
    scenario([
      node('a', 'You need your phone for a family message, but you keep checking a feed while studying. What helps?', [
        ['Keep the message channel open and remove the feed from easy reach.', 'best', 'It keeps the real need and changes the distracting cue.'],
        ['Throw the phone in a drawer for the week.', 'more_info', 'It ignores the message you need.'],
        ['Decide you have no discipline.', 'unsafe', 'That explains nothing and changes nothing. The setting might be part of the problem.'],
      ]),
    ]),
    retrieve('Why does low compliance limit what you can conclude about a demanding change being useful for everyone?', 'If most people couldn’t keep it up, the results mostly describe the few who could, and a change you can’t keep can’t help you much.'),
    reflect('What would count as a helpful result for your experiment: easier concentration, less rushed work, a calmer evening? No attention score needed.'),
    closing('The goal is to use your attention on purpose, and that includes choosing downtime when downtime is what you want.'),
  ],
};

export const L014 = {
  id: 'ts-specificity', specID: 'L014', revision: 2, replaces: 'ts-specificity', title: 'Strength supports sport; it doesn’t replace it', subcategory: 'training-science', minutes: 6,
  stage: 'understand', age: all, concepts: ['training-science.strength-and-skill'],
  tags: ['strength', 'speed', 'plan'], related: ['qualities', 'ts-power', 'tr-practice-counts'],
  changeSummary: 'Rewritten: from a goal to an exercise, and why a good exercise can be wrong today.',
  blocks: [
    opening('Getting stronger can help you do more with your body. It doesn’t automatically teach the timing, reading and decisions of your sport.'),
    example('A quicker first step', 'A player wants a quicker first step. Leg strength may matter, and so do coordination, positioning, reacting to a cue and practising acceleration itself. A squat can support a quality. It isn’t the same task as starting in response to an opponent.'),
    visual('goal-to-exercise'),
    explain('How to read it', 'Goal → the quality that matters → a training method → an exercise → the right dose for today → check again. It’s a way of thinking, not a promise that anyone can find the single thing holding you back. A qualified coach can help decide what matters.'),
    evidence('What adult research shows', 'Many kinds of resistance training make adults stronger; training to failure and complex techniques aren’t consistently needed. Adult findings don’t mean copying adult heavy programs into youth training. ATHLE’s planner keeps its limits for age, experience, kit and never training to failure.',
      ['resistance-many-forms', 'strength-high-load-adults'], { simple: 'Strength training works in many forms. Adult programs aren’t youth programs.' }),
    visual('strength-adults'),
    scenario([
      node('a', 'A player has a game tomorrow and asks for extra heavy leg work to get faster. What’s the real question?', [
        ['Whether strength is valuable in general.', 'more_info', 'It is, but that’s not today’s question.'],
        ['Whether that work fits today, the day before a game.', 'best', 'Today’s plan may protect fresh legs. Read “Why this plan?” instead of adding work.'],
      ]),
    ]),
    explain('Sorting exercises', 'A sprint start is direct practice of acceleration. A suitable strength exercise may support force. Another exercise may be broadly useful without being a speed drill. How much carries over depends on the sport, the athlete and the training around it.'),
    retrieve('Why can an exercise be useful and still be wrong for today?', 'Because usefulness depends on timing: the same exercise can help in a normal week and cost you the day before a game or after a very hard practice.'),
    reflect('What quality does one exercise in your plan aim to support? If you can’t tell, read its explanation or ask a coach.'),
    closing('A good plan connects the work to a purpose and gives the purpose a place in the week.'),
  ],
};

export const L015 = {
  id: 'ts-power', specID: 'L015', revision: 2, replaces: 'ts-power', title: 'Power practice is not an exhaustion contest', subcategory: 'training-science', minutes: 5,
  stage: 'understand', age: all, concepts: ['training-science.power-is-fast-force'],
  tags: ['power', 'jumps', 'speed'], related: ['landing', 'ts-acceleration', 'ts-specificity'],
  changeSummary: 'Rewritten: power is fast force, jump research in teenagers and its limits.',
  blocks: [
    opening('Two sessions can feel very different because they’re doing different jobs. A session built on fast, high-quality efforts doesn’t need to leave you exhausted to count.'),
    explain('Fast force', 'Strength is how much force you can make. Power is doing work quickly. A fast effort depends on technique, intent, coordination and enough rest between attempts. A circuit that gets slower and slower may train something different from what its name says.'),
    visual('two-session-jobs'),
    evidence('Jump training in teenagers', 'In adolescent athletes, jump training improved jump results on average (standardised mean difference 0.648, 95 % confidence interval 0.523 to 0.772), with big differences between studies. That doesn’t mean unlimited jumps are safe, or that every jump drill improves every sport. Adult power guidance isn’t a youth prescription either.',
      ['plyometric-jump-adolescents', 'resistance-many-forms'], { simple: 'Jump training helped teenagers jump higher on average. More isn’t always better.' }),
    visual('plyometric-jump'),
    rule('Your plan’s limits stay', 'ATHLE’s planner keeps its landing limits, skill requirements and spacing between jump days. This lesson explains them; it doesn’t change them.'),
    scenario([
      node('a', 'A video offers a long jump challenge with no rest and calls it essential for explosiveness. What matters first?', [
        ['How many likes it has.', 'unsafe', 'Popularity says nothing about whether it suits you.'],
        ['Whether the athlete looks tired at the end.', 'more_info', 'Tiredness isn’t the goal of power work.'],
        ['Whether the task, amount, supervision and recovery fit the person.', 'best', 'That’s the question for any jump work.'],
      ]),
    ]),
    retrieve('Why might resting between attempts help a power goal?', 'Rest lets each attempt be fast and high quality, which is the quality you’re trying to train.'),
    reflect('What tells you the purpose of a session, besides how tired it makes you?'),
    closing('The useful question is whether the work matches the goal, not whether it looks hard enough.'),
  ],
};

export const L016 = {
  id: 'am-mobility-stability', specID: 'L016', revision: 2, replaces: 'am-mobility-stability', title: 'Mobility is useful range for a task', subcategory: 'injury-anatomy', minutes: 5,
  stage: 'compare', age: all, concepts: ['injury-anatomy.mobility-and-flexibility', 'injury-anatomy.stretching-claims'],
  tags: ['mobility', 'stretching'], related: ['am-joints', 'warm-up', 'tr-prevention-programs'],
  changeSummary: 'Rewritten: range for a task, and what stretching research does and doesn’t show.',
  blocks: [
    opening('More range isn’t automatically better for every task. The question is whether you have the range, and the control, for what you want to do.'),
    explain('Two words', 'Flexibility usually means how far a joint can move. Mobility is often used more broadly: moving and controlling your body through a task. Coaches use the words differently, so define them rather than argue. One sport may need a particular range; another may not.'),
    evidence('What stretching does', 'Regular stretching increased range of motion on average, with results varying a lot between studies. That’s a different outcome from preventing injuries or ending soreness. In an injury-prevention review, the stretching trials showed about the same injury risk as not stretching, so stretching alone isn’t a universal protection.',
      ['stretching-rom', 'injury-prevention-stretching'], { simple: 'Stretching gives more range. More range isn’t the same as fewer injuries.' }),
    visual('stretching-rom'),
    visual('injury-subgroups'),
    scenario([
      node('a', 'A teammate sees someone touch their toes easily and decides they must be the better athlete. What’s missing?', [
        ['Nothing: flexibility is athletic ability.', 'unsafe', 'One movement doesn’t sum up an athlete.'],
        ['The sport task, body proportions, control, training history and what is being compared.', 'best', 'All of these change what a toe touch means.'],
      ]),
    ]),
    safety('Pain during a movement isn’t a sign you just need to stretch harder. It goes to stop and get checked.', 'checkin'),
    retrieve('Give an example of two outcomes that shouldn’t be mixed up in a stretching claim.', 'Range of motion and injury risk: a study can show more range without showing fewer injuries.'),
    reflect('Is a range restriction getting in the way of a real task, or are you comparing yourself with an unrelated picture? A coach or clinician can help tell the difference.'),
    closing('Learning about movement should help you understand a task, not make you hunt for flaws in every joint.'),
  ],
};

export const L017 = {
  id: 'tr-practice-counts', specID: 'L017', revision: 1, title: 'Practice already counts', subcategory: 'training-science', minutes: 5,
  stage: 'apply', age: all, concepts: ['training-science.practice-already-counts', 'training-science.why-this-plan-today'],
  tags: ['practice', 'plan', 'conditioning'], related: ['ts-in-season', 'sc-discipline', 'ts-conditioning'],
  blocks: [
    opening('ATHLE doesn’t need to repeat work your sport already gave you. The gym is there to support your sport, not compete with it.'),
    example('Two practices', 'One basketball practice is full of running, sprints, stops and hard skill work. Another is about technical detail with much less load. The sport’s name alone doesn’t tell the whole story. What happened, and how it felt to you, changes what fits afterwards.'),
    rule('How your plan is made', 'The app reads what you told it (check-in, practice, games, Tell ATHLE), decides what today’s session is for and what to avoid, then picks the exercises, and writes down why. This lesson explains that chain; reading it never changes your workout. Saying “lots of sprinting, my legs are very tired” doesn’t make the app invent a distance, a time or an effort score.'),
    evidence('What research says about extra conditioning', 'Studies in young athletes compared interval training with several other ways of training; no single protocol came out best. They don’t show that adding a hard interval session after every practice helps development. “Sport first” is a product decision based on the whole training picture, not one published number.',
      ['hiit-young-athletes'], { simple: 'There’s no proof that extra hard intervals after every practice help.' }),
    visual('week-map'),
    scenario([
      node('a', 'Your plan had conditioning in it, but practice turned out to be full of conditioning. What’s the useful next step?', [
        ['Do both, to protect your streak.', 'unsafe', 'Doubling the same work adds fatigue without a purpose.'],
        ['Tell the app what practice was like, then read why the plan changes.', 'best', 'The plan can only respond to what it knows. If something hurts, safety comes first.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('What’s missing from “I had practice”?', 'What actually happened (lots of sprinting, mostly technique, a scrimmage) and how it felt, without guessing numbers nobody measured.'),
    reflect('What did your last practice already train?'),
    closing('A plan becomes more useful when it responds to the work you actually did.'),
  ],
};

export const L018 = {
  id: 'iq-decide-first', specID: 'L018', revision: 1, title: 'Make the decision before seeing the result', subcategory: 'tactics', minutes: 6,
  stage: 'transfer', age: all, concepts: ['tactics.video-without-hindsight', 'tactics.options-and-tradeoffs'],
  tags: ['decisions', 'sport-iq', 'video'], related: ['reading', 'positioning', 'game-plan'],
  blocks: [
    opening('A good decision can lead to a bad result. A risky decision can sometimes work. If you only judge after seeing what happened, you may learn the wrong lesson.'),
    explain('Judge the decision, then the result', 'A decision is made with what you could see at that moment: where the space was, who was open, what your team asked of you and how much time you had. The result also depends on things you couldn’t control, like a bounce, a great save or a teammate slipping. Reviewing a play well means asking two separate questions: was it a sensible choice from what was visible, and was it carried out well? Mixing them up teaches you to copy lucky choices and abandon good ones.'),
    example('Freeze the scene', 'In a made-up scene from an invasion sport, a player gets the ball with a teammate open, an opponent closing in and little space. Freeze it before the action. What can the player see? What’s the objective? Which options are still open? Several choices may make sense, depending on the team’s instructions and the player’s role.'),
    visual('freeze-frame'),
    scenario([
      node('a', 'Before you see what happens: pass, keep it, or go forward? Pick one and have a reason.', [
        ['Pass to the open teammate.', 'reasonable', 'Supported by an open teammate and pressure arriving. It depends on the pass being on and what the team wants.'],
        ['Keep it and protect the ball.', 'reasonable', 'Sensible if support is coming or the clock favours you. Risky if the pressure arrives fast.'],
        ['Go forward into the space.', 'reasonable', 'There is space ahead, but the closing opponent makes it riskier. Your role decides a lot here.'],
      ], 'b'),
      node('b', 'Change one fact: your teammate is now marked. Does your choice change?', [
        ['Yes: the pass gets riskier, so keeping it or going forward gains.', 'best', 'You understood the decision, not just memorised the first answer.'],
        ['No: I always pass.', 'more_info', 'A fixed answer ignores the facts that just changed.'],
      ]),
    ]),
    evidence('What this can and can’t do', 'Explaining and recalling decisions is a well-supported way to learn ideas. A phone diagram alone doesn’t turn into better games: real play joins seeing and moving under pressure, which a screen can’t copy. Your sport guide and your coach stay the authority on tactics.',
      ['practice-testing-utility'], { simple: 'Thinking it through helps learning. Real practice is still where it counts.' }),
    retrieve('Why doesn’t a successful outcome prove the decision was sensible?', 'Luck, the opponent’s mistake or many other things can make a poor choice work once; the decision is judged on what you could know at the time.'),
    reflect('What would you like to notice earlier in your sport?'),
    closing('Reading a situation includes knowing what you didn’t know at the time.'),
  ],
};
