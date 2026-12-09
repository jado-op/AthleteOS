/**
 * Campus expansion batch: injury-anatomy. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E480–E529).
 *
 * Every source below was checked on 9 December 2026 against its own abstract or full
 * text (Europe PMC / the publisher); numbers are copied as published.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const all = { minAge: 13 };

function source(id, fields) {
  return {
    id, revision: 1, accessDate: CHECKED, reviewState: 'source_checked', retractionStatus: 'none_known', corrections: [],
    doi: null, pmid: null, studyCount: null, studyCountMissing: 'not_applicable',
    participantCount: null, participantCountMissing: 'not_applicable', countScope: null,
    ...fields,
  };
}

function claim(id, fields) {
  return {
    id: `athle.claim.${id}`, revision: 1, reviewState: 'source_checked', editorialStatus: 'supported',
    forbiddenInterpretations: [], sourceLocator: `register:${fields.sourceIDs[0]}`,
    ...fields,
  };
}

const QUAL = { effect: null, chartable: false };
const NO_PERSONAL = 'no_personal_prediction';
const NO_CAUSAL = 'no_causal_language';
const NO_PERCENT = 'no_percentage_conversion';

const sources = [
  source('E480', {
    authors: 'Webster KE, Hewett TE', year: 2018,
    title: 'Meta-analysis of meta-analyses of anterior cruciate ligament injury reduction training programs',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29737024/', doi: '10.1002/jor.24043', pmid: '29737024',
    kind: 'meta_analysis', design: 'Systematic review and summary meta-analysis of overlapping meta-analyses',
    population: 'Athletes in ACL injury prevention trials; six of the eight meta-analyses included only female athletes.',
    studyCount: 8, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_reported',
    countScope: '8 meta-analyses (their trials overlap); the abstract gives no participant total',
    finding: 'Summary odds ratio 0.5 (0.41–0.59; I² 15 %) for all ACL injuries in all athletes, and 0.33 (0.27–0.41) for non-contact ACL injuries in female athletes, with prevention training programmes compared with usual training.',
    limitation: 'Mostly female athletes; too little data to conclude for male athletes; whole programmes were studied, not any single exercise; the abstract does not state the interval level.',
  }),
  source('E481', {
    authors: 'Bishop C, Turner A, Read P', year: 2018,
    title: 'Effects of inter-limb asymmetries on physical and sports performance: a systematic review',
    url: 'https://pubmed.ncbi.nlm.nih.gov/28767317/', doi: '10.1080/02640414.2017.1361894', pmid: '28767317',
    kind: 'review', design: 'Systematic review',
    population: 'Athletes and active people across many sports in studies that related asymmetry scores to performance.',
    studyCount: 18, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '18 articles',
    finding: 'Strength differences between legs may be detrimental to jumping, kicking and cycling; findings for change of direction, sprinting, balance and sport actions were mixed or inconsistent.',
    limitation: 'All results were associations; no randomised controlled trials were included, so it cannot show that correcting a difference changes performance.',
  }),
  source('E482', {
    authors: 'Reed CA, Ford KR, Myer GD, Hewett TE', year: 2012,
    title: 'The effects of isolated and integrated ‘core stability’ training on athletic performance measures: a systematic review',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC4166601/', doi: '10.2165/11633450-000000000-00000', pmid: '22784233',
    kind: 'review', design: 'Systematic review',
    population: 'Studies of core-focused training with a sport or athletic performance outcome (people under 65).',
    studyCount: 24, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '24 studies (from 179 screened)',
    finding: 'Core training was usually part of a broader programme; studies targeting the core alone had mixed results, not all found measurable core changes, and the authors concluded targeted core stability training gives marginal benefits to athletic performance.',
    limitation: 'Core work is rarely trained alone, so its own effect is hard to isolate; outcomes and training were not standardised; searches ended in 2011.',
  }),
  source('E483', {
    authors: 'Patricios JS, Schneider KJ, et al.', year: 2023,
    title: 'Consensus statement on concussion in sport: the 6th International Conference on Concussion in Sport–Amsterdam, October 2022',
    url: 'https://pubmed.ncbi.nlm.nih.gov/37316210/', doi: '10.1136/bjsports-2023-106898', pmid: '37316210',
    kind: 'guidance', design: 'International consensus statement informed by systematic reviews',
    population: 'Athletes of all ages with suspected or diagnosed sport-related concussion.',
    finding: 'A player with a suspected concussion should be removed from play; players with signs such as loss of consciousness, poor balance, confusion, behaviour change or memory loss should not return to a match or training that day. Relative (not strict) rest for the first 24–48 hours, then light activity as tolerated; steps with a risk of head impact only after a health professional authorises them; unrestricted return to sport typically within 1 month.',
    limitation: 'Guidance for clinicians and sport, not a self-diagnosis tool; recovery varies between people and needs individual medical management.',
  }),
];

const claims = [
  claim('acl-programs-whole', {
    sourceIDs: ['E480'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Across meta-analyses of ACL prevention programmes (warm-ups built from strength, landing, balance and movement-control work), athletes in the programmes had fewer ACL injuries than with usual training.',
    population: 'Mostly female athletes in prevention trials.', outcome: 'ACL injuries', comparator: 'Usual training',
    limitations: ['Mostly female athletes; inconclusive for male athletes', 'Whole programmes, not one exercise', 'The abstract does not state the interval level, so no chart'],
    forbiddenInterpretations: [NO_PERSONAL, NO_PERCENT],
  }),
  claim('asymmetry-associations', {
    sourceIDs: ['E481'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Differences between the legs have been linked with some performance measures and not with others; every study was an association, none a trial of correcting the difference.',
    population: 'Athletes and active people across many sports.',
    limitations: ['No randomised trials', 'Mixed findings by task'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL],
  }),
  claim('core-training-marginal', {
    sourceIDs: ['E482'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Training aimed at the core alone showed small and mixed effects on athletic performance; most programmes combined it with broader training.',
    population: 'Studies of core-focused training with an athletic outcome.',
    limitations: ['Hard to isolate the core’s own effect', 'Outcomes not standardised', 'Older searches'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('concussion-remove-same-day', {
    sourceIDs: ['E483'], evidenceClass: 'guidance', ...QUAL,
    statement: 'A player with a suspected concussion is removed from play, and with signs of concussion does not go back to a match or training that day.',
    population: 'Athletes of all ages.', limitations: ['Recognition on the field can miss a concussion; suspicion is enough to stop'],
  }),
  claim('concussion-relative-rest', {
    sourceIDs: ['E483'], evidenceClass: 'guidance', ...QUAL,
    statement: 'After a concussion: relative rest for the first 24–48 hours, then light activity as tolerated; anything with a risk of a head impact only after a health professional says so.',
    population: 'Athletes of all ages after a sport-related concussion.',
    limitations: ['Recovery differs between people; it is managed with a health professional, not alone'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
];

const visuals = [
  {
    id: 'athle.visual.single-leg-demands', evidenceClass: 'concept', chartType: 'columns',
    title: 'What a single-leg task asks',
    caption: 'A teaching model of three demands, not a test and not a score.',
    altText: 'Three columns. Balance: keep your weight over a small base. Force: one leg does the work two legs usually share. Control: hip, knee and foot work together for the task.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Balance', items: ['Weight over a small base', 'Small corrections all the time'] },
      { title: 'Force', items: ['One leg does the work of two', 'Pushing off, landing, braking'] },
      { title: 'Control', items: ['Hip, knee and foot together', 'Trunk steady over the leg'] },
    ],
  },
  {
    id: 'athle.visual.trunk-jobs', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three jobs of the trunk',
    caption: 'A teaching model: the jobs overlap in real sport moves.',
    altText: 'Three columns. Resist: a plank resists arching, a press-out resists turning, a one-sided carry resists leaning. Pass on: force travels from the legs to the arms in a throw or a push. Produce: the trunk turns and bends to swing, throw or tumble.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Resist', items: ['Plank: don’t arch', 'Press-out: don’t turn', 'One-sided carry: don’t lean'] },
      { title: 'Pass on', items: ['Legs to arms in a throw', 'Ground to hands in a push'] },
      { title: 'Produce', items: ['Turn to swing or throw', 'Bend and curl in tumbling'] },
    ],
  },
  {
    id: 'athle.visual.movement-directions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three directions',
    caption: 'A teaching map in plain words; most sport moves mix all three.',
    altText: 'Three columns. Forward and back, for example a squat, a sprint or a lunge. Side to side, for example a side lunge, a shuffle or a side plank. Turning, for example a throw, a swing, or a press-out that resists turning.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Forward and back', items: ['Squat', 'Sprint', 'Lunge'] },
      { title: 'Side to side', items: ['Side lunge', 'Shuffle', 'Side plank'] },
      { title: 'Turning', items: ['Throw', 'Swing', 'Press-out (resists turning)'] },
    ],
  },
  {
    id: 'athle.visual.pain-routes', evidenceClass: 'concept', chartType: 'flow',
    title: 'Sore, hurt, or a head knock',
    caption: 'A teaching model of where each goes, not a symptom score and not a diagnosis.',
    altText: 'Start: something feels off during or after training. Dull, spread-out soreness after hard work that eases as you warm up: keep an eye on it and tell the check-in. Sharp, one-spot, joint or worsening pain: stop and get checked. Any knock to the head with symptoms: stop now and get checked today.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Something feels off' }],
    branches: [
      { label: 'Dull, spread out, eases as you warm up', title: 'Likely soreness: note it in the check-in' },
      { label: 'Sharp, one spot, a joint, getting worse', title: 'Stop and get checked', safety: true },
      { label: 'Knock to the head', title: 'Stop now, get checked today', safety: true },
    ],
  },
];

const SINGLE_LEG = {
  id: 'am-single-leg', revision: 1, title: 'One leg at a time', subcategory: 'injury-anatomy', minutes: 6,
  stage: 'understand', age: all, concepts: ['injury-anatomy.single-leg-tasks', 'injury-anatomy.balance-and-coordination'],
  tags: ['single-leg', 'balance', 'asymmetry'], related: ['am-coordination', 'am-deceleration', 'landing'],
  blocks: [
    opening('Most of sport happens on one leg. Running, cutting, landing from a rebound and kicking all put your weight on one foot at a time, often while something else is going on.'),
    explain('Why single-leg work is its own thing', 'On two legs you share the work and stand on a wide base. On one leg the base is small, so balance becomes a constant stream of small corrections. That leg also has to push, brake and hold its line on its own, while the hip, knee, foot and trunk line up for the task. That’s why a split squat or a step-down can feel harder than its weight suggests: it trains balance, force and control at the same time.'),
    explain('Balance depends on the task', 'Standing still on one leg with your eyes on a wall is one kind of balance. Landing from a header with someone bumping you is another. Being good at one doesn’t guarantee the other, so single-leg work in a plan usually moves from slow and steady towards faster, more sport-like versions.'),
    visual('single-leg-demands'),
    explain('Left and right are rarely the same', 'Almost everyone has a side that feels stronger, steadier or more natural. A kicker’s plant leg and kicking leg do different jobs every day; a high jumper always takes off from the same foot. A small difference between the legs is common and isn’t a sign that something is wrong. Whether it matters depends on the task, the size of the difference, whether it shows up again on another day, and what your coach or physio thinks.'),
    example('A test on a Tuesday', 'In a made-up example, a 15-year-old basketball player does a single-leg hop test in practice. Her left leg goes a bit less far than her right. A teammate tells her she has to fix it right away. Instead she asks her coach what the test was for, repeats it on another day, and keeps doing single-leg work on both legs as her plan already has it. The difference is smaller the second time.'),
    evidence('What research shows, and what it doesn’t', 'A systematic review of 18 studies found that strength differences between the legs may go with poorer jumping, kicking and cycling, while findings for sprinting, balance and changing direction were mixed. Every study looked at associations; none tested whether correcting a difference changes performance. Separately, a summary of 8 meta-analyses found fewer ACL injuries in athletes doing prevention programmes, which combine strength, landing, balance and control work: an odds ratio of 0.5 (0.41–0.59) for all ACL injuries. Most data came from female athletes, the evidence was too thin to conclude for male athletes, and whole programmes were tested, not single-leg work on its own.',
      ['asymmetry-associations', 'acl-programs-whole'], { simple: 'Leg differences are common and their meaning is unclear. Whole prevention programmes with balance and landing work have the evidence.' }),
    rule('How your plan uses it', 'ATHLE’s plans include single-leg and landing work as part of strength sessions, on both legs, picked by movement pattern. The app doesn’t measure your balance or give you an asymmetry score.'),
    scenario([
      node('a', 'A test shows one leg a little weaker than the other. Nothing hurts. What’s a sensible next step?', [
        ['Train only the weaker leg, hard, until both are equal.', 'more_info', 'That treats a number as a problem before you know whether it matters, repeats, or is just a normal side preference.'],
        ['Ask what the test was for, repeat it another day, and keep training both legs.', 'best', 'You check whether the difference is real and relevant before changing anything.'],
        ['Ignore single-leg work: you play on two legs anyway.', 'more_info', 'Running, cutting and landing happen on one leg at a time, so skipping it leaves out much of your sport.'],
      ], 'b'),
      node('b', 'Now change one fact: the weaker leg also aches on the outside of the knee when you land. What changes?', [
        ['Keep testing it to see if the ache goes.', 'unsafe', 'Pain isn’t a balance problem to work through. It goes to the safety route first.'],
        ['Stop the landing work and get it checked; tell the check-in.', 'best', 'Pain is a separate signal: stop and get checked, then plan around it.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Pain in a knee, ankle or hip during single-leg work means stop and get checked, not more balance training.', 'checkin'),
    retrieve('Why doesn’t standing still on one leg fully show your balance in a game?', 'Game balance happens while moving, braking, landing and reacting to people, and balance is specific to the task you practise.', 'Balance is one trait you either have or don’t.'),
    reflect('Which moments in your sport happen on one leg?'),
    closing('Two legs that are a little different can both be strong. The useful question is what your sport asks of each one.'),
  ],
};

const TRUNK = {
  id: 'am-trunk', revision: 1, title: 'What your trunk is for', subcategory: 'injury-anatomy', minutes: 6,
  stage: 'understand', age: all, concepts: ['injury-anatomy.trunk-roles'],
  tags: ['core', 'trunk', 'anti-rotation'], related: ['am-muscles', 'force', 'am-patterns'],
  blocks: [
    opening('“Core” often gets reduced to a six-pack and sit-ups. In sport, the trunk does several jobs, and most of them aren’t about bending forward.'),
    explain('Resisting movement', 'Much of the time, your trunk’s job is to stay where it is while forces try to move it. A plank asks you not to arch your lower back. A press-out with a band pulling you sideways asks you not to turn. Carrying a heavy bag in one hand asks you not to lean. These exercises look still, but the muscles around your stomach, sides, back and hips are working hard to hold a position.'),
    explain('Passing force on', 'In a throw, a push or a tackle, force starts at the ground and travels through your legs and hips into your arms. A trunk that holds its shape lets that force arrive; a trunk that gives way somewhere loses some of it on the way. Resisting and passing on are often the same job seen from two sides.'),
    explain('Producing movement', 'The trunk also creates movement: turning to swing a bat, curling in a tumble, bending to pick up a ground ball. Sports differ a lot here. A gymnast, a rower and a goalkeeper ask very different things of their trunks.'),
    visual('trunk-jobs'),
    example('Two athletes', 'In a made-up example, a 16-year-old thrower wants more power and starts doing lots of sit-ups every night. Her coach points out that her throw needs her trunk to turn hard and then hold firm while her arm whips through. They keep her throwing practice, add a press-out and a one-sided carry to her gym work, and she trains turning in medicine-ball throws.'),
    evidence('What the research says about core training', 'A systematic review of 24 studies found that core training was usually one part of a broader programme, so its own effect was hard to separate. Studies that trained the core alone had mixed results, not all of them even found measurable core changes, and the authors concluded that targeted core training gives marginal benefits to athletic performance.',
      ['core-training-marginal'], { simple: 'Core work helps as part of a whole programme. On its own, its effect on performance looked small.' }),
    rule('How your plan uses it', 'When your gym session focuses on the core, ATHLE builds it around holding positions: one exercise that resists arching and one that resists turning, plus exercises that rotate. Throws, carries and single-leg work train the trunk too, so the trunk gets work even on days without a core focus.'),
    scenario([
      node('a', 'A teammate says anti-rotation exercises are pointless because your trunk doesn’t move. What’s the best reply?', [
        ['They’re right: only exercises where you move count.', 'more_info', 'Holding still against a pull is real work. Many sport moments ask the trunk to resist, not to move.'],
        ['Resisting a turn is one of the trunk’s main jobs, and it helps pass force from legs to arms.', 'best', 'You named what the task is training, not just how it looks.'],
        ['It depends on the sport: some sports also need strong turning.', 'reasonable', 'True, and a good plan trains both resisting and producing movement.'],
      ]),
    ]),
    safety('Back pain during trunk work, or pain that runs down a leg, means stop and get checked.', 'checkin'),
    retrieve('Why are anti-rotation exercises still training the trunk?', 'Because the muscles work hard to stop the trunk from turning against a force, which is what it does in many throws, tackles and landings.'),
    reflect('Which job does your trunk do most in your sport: resisting, passing on or producing?'),
    closing('The trunk is a link between your legs and your arms. Train what it needs to do, not just what it looks like.'),
  ],
};

const PATTERNS = {
  id: 'am-patterns', revision: 2, replaces: 'am-patterns', title: 'Patterns and directions', subcategory: 'injury-anatomy', minutes: 5,
  stage: 'understand', age: all, concepts: ['injury-anatomy.planes-and-directions'],
  tags: ['patterns', 'planes', 'vocabulary'], related: ['am-squat-hinge', 'am-push-pull', 'am-trunk'],
  changeSummary: 'Adds the three directions of movement in plain words, keeps the patterns and the same-pattern swap rule, and drops the promise that patterns improve posture.',
  evidenceNotApplicable: 'Movement vocabulary: names for patterns and directions that coaches use, not claims from studies.',
  blocks: [
    opening('There are hundreds of exercises, but most of them are versions of a handful of movements. Knowing the names makes every workout easier to read.'),
    explain('The patterns', 'Squat: hips and knees bend together. Hinge: you bend mostly at the hips with a long back. Push: you move a weight or your body away from you. Pull: you bring it towards you. Single-leg: lunges, step-ups and split squats. Carry: you walk while holding something. Rotate, and resist rotation. Jumping, throwing and sprinting are the fast versions of these.'),
    explain('Three directions', 'You can also describe a movement by its direction. Forward and back: a squat, a sprint, a lunge. Side to side: a side lunge, a shuffle, a side plank. Turning: a throw, a swing, or a press-out where you stop yourself from turning. Scientists call these the sagittal, frontal and transverse planes, but the plain words work just as well. Most sport moves mix all three: a cut goes forward, sideways and turns at once.'),
    visual('movement-directions'),
    example('Describing a turn without jargon', 'In a made-up example, a coach asks a 14-year-old to explain what his hips do in a tennis forehand. He says: “My hips turn towards the net before my shoulders, and my back foot pushes into the ground.” No technical words, and his coach knows exactly what he means.'),
    rule('How your plan uses patterns', 'ATHLE picks exercises by pattern and purpose, so a week covers the main patterns rather than repeating one favourite. If you swap an exercise, swap it for the same pattern: a goblet squat can replace a back squat; a push-up can’t.'),
    scenario([
      node('a', 'Your gym has no barbell free today, and your plan says back squat. What’s the best swap?', [
        ['A goblet squat with a dumbbell.', 'best', 'Same pattern, same direction, similar job for the legs.'],
        ['Push-ups instead, so you still do something.', 'more_info', 'You’d still train, but a push is a different pattern and leaves the legs out of the plan.'],
        ['A split squat with dumbbells.', 'reasonable', 'A single-leg version of the same idea. It changes the balance demand, so it may need lighter weight.'],
      ], 'b'),
      node('b', 'How would you describe a side shuffle to a teammate who doesn’t know the word “frontal plane”?', [
        ['“Moving side to side while staying low.”', 'best', 'Plain words that say the direction and the shape.'],
        ['“It’s a sagittal movement.”', 'more_info', 'That’s the wrong plane, and jargon doesn’t help a teammate anyway.'],
      ]),
    ]),
    retrieve('What does a good exercise swap keep the same?', 'The movement pattern (and usually the direction), so the session still trains what it was meant to train.'),
    reflect('Which direction does your sport ask of you most?'),
    closing('Names for movements are tools for understanding a session, not a checklist for judging your body.'),
  ],
};

const PAIN = {
  id: 'pain', revision: 2, replaces: 'pain', title: 'When pain means stop', subcategory: 'injury-anatomy', minutes: 7,
  stage: 'apply', age: all, concepts: ['injury-anatomy.pain-is-a-separate-signal', 'injury-anatomy.bones-joints-and-tendons'],
  tags: ['pain', 'safety', 'concussion'], related: ['body-basics', 'am-joints', 'technique-load'],
  safetyTags: ['pain', 'emergency'], publish: 'held_domain_review',
  changeSummary: 'Keeps soreness vs pain and the stop signs; adds why pointing to a spot can’t name the injured tissue, how pain moves your plan, and the current concussion guidance.',
  blocks: [
    opening('Training hard can leave you sore. Pain is a different signal, and it isn’t a test of how tough you are.'),
    explain('Soreness and pain', 'Muscle soreness a day or two after a hard or new session is common: dull, spread over a muscle, and it usually eases as you warm up. Pain that is sharp, in one spot, in or around a joint or bone, or that gets worse as you keep going is a warning. So is pain that changes how you move.'),
    explain('Stop and get checked if…', '…you felt a pop or a snap, a joint swells or gives way, you can’t put weight on it, pain wakes you at night, you feel numbness or tingling, or pain makes you limp or change your technique. None of these is something to work through.'),
    explain('Where it hurts doesn’t tell you what’s hurt', 'Muscles, tendons, ligaments, bone and the cartilage in a joint can all hurt in the same area, and pain can also be felt away from where the problem is. Pointing to a spot can’t tell you which tissue is involved. That’s why the next step is someone who can examine it, not a search for the right stretch.'),
    visual('pain-routes'),
    rule('What ATHLE does with pain', 'When you report pain in the check-in or in a workout, that area is kept out of your next sessions and you’re asked to stop and get checked. ATHLE never guesses a diagnosis. The area comes back only after you say “no pain” in a check-in, and then gradually over 10 days. A head knock pauses training at once.'),
    explain('A knock to the head is different', 'After a hit to the head or a hard fall, a concussion can show up as a headache, dizziness, feeling foggy, poor balance, confusion, nausea or memory gaps, sometimes only later. You don’t have to be knocked out. If a concussion is possible, you stop, and you don’t decide alone that you’re fine.'),
    evidence('What concussion guidance says', 'The international consensus statement on concussion in sport says a player with a suspected concussion should be removed from play, and a player with signs such as confusion, poor balance or memory loss should not go back to a match or training that day. After a concussion it recommends relative rest for the first 24–48 hours, then light activity as tolerated, with anything that risks a head impact only once a health professional says so. Unrestricted return to sport typically happens within 1 month, and it differs from person to person. It is guidance for clinicians and sport, not a way to diagnose yourself.',
      ['concussion-remove-same-day', 'concussion-relative-rest'], { cls: 'guidance', simple: 'Suspected concussion: stop playing, don’t go back that day, and return step by step with a health professional.' }),
    example('Speaking up early', 'In a made-up example, a 16-year-old volleyball player lands on a teammate’s foot and feels a sharp pain in her ankle. She stops, tells her athletic trainer and logs it in the check-in. It’s looked at that day. Speaking up early meant a short break and a clear plan instead of guessing.'),
    scenario([
      node('a', 'A teammate takes an elbow to the head, sits for a moment, then says, “I’m fine, put me back in.” What’s the best move?', [
        ['Let them decide: they know how they feel.', 'unsafe', 'Concussion can affect judgement, and symptoms can appear later. Suspicion is enough to stop.'],
        ['Tell the coach or athletic trainer now so they’re taken out and checked; no return that day.', 'best', 'That follows the concussion guidance, and the call isn’t left to the injured player.'],
        ['Wait a few minutes and see if they look normal.', 'more_info', 'Looking normal doesn’t rule a concussion out; the guidance is to remove and check.'],
      ], 'b'),
      node('b', 'Your own knee has had a sharp pain for two practices. A big game is on Saturday. What now?', [
        ['Push through: it’s only one more game.', 'unsafe', 'Training through sharp pain can turn a short problem into a long one. Pain goes to stop and get checked.'],
        ['Tell the check-in, tell your coach or athletic trainer, and get it examined before Saturday.', 'best', 'The earlier it’s seen, the more options you have, including for the game.'],
        ['Stretch it more until it settles.', 'more_info', 'Stretching can’t tell what’s hurt or fix every cause. Get it checked first.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Any knock to the head with symptoms: stop now and get checked today. If someone was knocked out, had a seizure, or is getting worse (worsening headache, repeated vomiting, getting drowsy or confused), call emergency services.', 'emergency'),
    safety('Pain that is sharp, in one spot, in a joint, or getting worse: stop and get checked, and tell your check-in.', 'checkin'),
    retrieve('Can pointing to the painful spot tell you which tissue is injured?', 'No. Several tissues can hurt in the same place, and pain can be felt away from the problem. Someone needs to examine it.', 'If you know where it hurts, you know what’s wrong.'),
    reflect('Who would you tell first if something hurt at practice?'),
    closing('Stopping when something hurts isn’t weakness. It’s how athletes keep playing for years.'),
  ],
};

export default { sources, claims, visuals, lessons: [SINGLE_LEG, TRUNK, PATTERNS, PAIN] };
