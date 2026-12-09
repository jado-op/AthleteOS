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
  }),  source('E484', {
    authors: 'Fry AC, Smith JC, Schilling BK', year: 2003,
    title: 'Effect of knee position on hip and knee torques during the barbell squat',
    url: 'https://pubmed.ncbi.nlm.nih.gov/14636100/', doi: '10.1519/1533-4287(2003)017<0629:eokpoh>2.0.co;2', pmid: '14636100',
    kind: 'experiment', design: 'Laboratory comparison of two squat techniques in the same lifters (video analysis)',
    population: 'Seven weight-trained men (mean age 27.9 years) squatting to parallel with a bar of body weight.',
    participantCount: 7, participantCountMissing: null, countScope: '7 men',
    finding: 'Unrestricted squat (knees allowed past the toes): knee torque 150.1 N·m, hip torque 28.2 N·m. Restricted squat (a barrier kept the knees behind the toes): knee torque 117.3 N·m, hip torque 302.7 N·m, with more forward lean of the trunk. Authors: restricting the knees may shift forces to the hips and lower back; appropriate loading may require the knees to move slightly past the toes.',
    limitation: 'Very small study in adult men with one load; joint torques, not injuries; no youth athletes.',
  }),
  source('E485', {
    authors: 'Andersson SH, Bahr R, Clarsen B, Myklebust G', year: 2017,
    title: 'Preventing overuse shoulder injuries among throwing athletes: a cluster-randomised controlled trial in 660 elite handball players',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27313171/', doi: '10.1136/bjsports-2016-096226', pmid: '27313171',
    kind: 'rct', design: 'Cluster-randomised controlled trial over one 7-month season',
    population: 'Elite handball players in 45 teams (22 female, 23 male).',
    participantCount: 660, participantCountMissing: null, countScope: '45 teams, 660 players (331 intervention, 329 control)',
    finding: 'A warm-up programme 3 times a week for internal rotation range, external rotation strength, scapular muscle strength, kinetic chain and thoracic mobility: average prevalence of shoulder problems 17 % vs 23 %; odds ratio 0.72 (95 % CI 0.52 to 0.98) for shoulder problems and 0.78 (95 % CI 0.53 to 1.16) for substantial shoulder problems.',
    limitation: 'Elite handball only; a whole programme, so no single exercise or push–pull ratio was tested; the effect on substantial problems was uncertain.',
  }),
  source('E486', {
    authors: 'Quatman-Yates CC, Quatman CE, Meszaros AJ, Paterno MV, Hewett TE', year: 2012,
    title: 'A systematic review of sensorimotor function during adolescence: a developmental stage of increased motor awkwardness?',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC4157222/', doi: '10.1136/bjsm.2010.079616', pmid: '21459874',
    kind: 'review', design: 'Systematic review',
    population: 'Children and adolescents in studies of sensorimotor development (balance, body sense, motor control).',
    studyCount: 33, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '33 studies (from 2,304 found); 6 addressed delays or regressions',
    finding: 'Many aspects of sensorimotor function keep maturing throughout adolescence, and at least some children show delays or regressions in at least some sensorimotor mechanisms; the knowledge base has significant gaps.',
    limitation: 'Few studies addressed regression directly; methods were weak; it cannot say who will be affected or when.',
  }),
  source('E487', {
    authors: 'van der Sluis A, Elferink-Gemser MT, Coelho-e-Silva MJ, Nijboer JA, Brink MS, Visscher C', year: 2014,
    title: 'Sport injuries aligned to peak height velocity in talented pubertal soccer players',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24022568/', doi: '10.1055/s-0033-1349874', pmid: '24022568',
    kind: 'cohort', design: 'Prospective cohort followed for 3 years around the growth spurt',
    population: 'Talented youth soccer players (mean age 11.9 at the start) in a Dutch academy.',
    participantCount: 26, participantCountMissing: null, countScope: '26 players',
    finding: 'More traumatic injuries per player in the year of peak height velocity (1.41) than in the year before (0.81); days missed through injury 7.27 per player per year before and 15.69 during that year; overuse injuries seemed more common after it.',
    limitation: 'One small academy group; growth timing estimated from a formula; not a forecast for any one athlete.',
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
  claim('squat-knees-behind-toes', {
    sourceIDs: ['E484'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In seven weight-trained men, keeping the knees behind the toes in a squat lowered the load at the knee but moved much more of it to the hip, with more forward lean of the trunk.',
    population: 'Adult weight-trained men.',
    sample: { totalParticipants: 7 },
    limitations: ['Very small adult study', 'Joint loads, not injuries', 'One load and one depth'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('shoulder-programme-handball', {
    sourceIDs: ['E485'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Elite handball teams doing a shoulder warm-up programme (rotation range, rotator-cuff and shoulder-blade strength, trunk and kinetic chain) had fewer shoulder problems over a season than teams with their usual warm-up.',
    population: 'Elite female and male handball players.', outcome: 'Shoulder problems over a season', comparator: 'Usual warm-up',
    effect: { type: 'ratio', kind: 'odds', value: 0.72, interval: { type: 'confidence', level: 0.95, lower: 0.52, upper: 0.98 }, nullValue: 1 },
    sample: { totalParticipants: 660 },
    limitations: ['Elite handball only', 'A whole programme, not one exercise or a push–pull ratio', 'The effect on substantial problems was uncertain'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('adolescent-movement-matures', {
    sourceIDs: ['E486'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Balance, body sense and movement control keep developing through adolescence, and some young people show temporary dips in some of them; who and when is not predictable from current research.',
    population: 'Children and adolescents.',
    limitations: ['Few studies on dips directly', 'Weak methods', 'No individual prediction'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('injuries-around-growth-spurt', {
    sourceIDs: ['E487'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In one small group of academy soccer players, injuries from sudden events and days missed were higher in the year of fastest growth than the year before.',
    population: 'Talented youth soccer players.',
    sample: { totalParticipants: 26 },
    limitations: ['26 players in one academy', 'Growth timing estimated', 'Not a forecast for one athlete'],
    forbiddenInterpretations: [NO_PERSONAL, NO_CAUSAL],
  }),
  claim('external-focus-published', {
    sourceIDs: ['E328'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'contested',
    statement: 'In published experiments, a cue about the movement’s effect (where the ball or bar goes) did better on average than a cue about body parts, for performance and for learning.',
    population: 'Learners of all ages and levels in motor-skill experiments.',
    sample: { studies: 73, totalParticipants: 1824 },
    limitations: ['Mostly short lab tasks', 'Strong signs of publication bias in a later reanalysis'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('external-focus-bias-corrected', {
    sourceIDs: ['E329'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'contested',
    statement: 'Correcting the same literature for publication bias shrank the average advantage of an external focus to about nothing, with large differences between studies.',
    population: 'The same motor-learning experiments.',
    limitations: ['Depends on the bias models', 'Doesn’t show that cues never help'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
];

const visuals = [
  {
    id: 'athle.visual.squat-team', evidenceClass: 'concept', chartType: 'columns',
    title: 'Who works in a squat',
    caption: 'A teaching model: every muscle here works in the same movement, at the same time.',
    altText: 'Three columns. Move: the front of the thigh straightens the knee, the glutes straighten the hip, the inner thigh and back of the thigh help at the hip. Hold: the trunk keeps the chest and spine steady, the shoulders and upper back hold the bar. Balance: feet, ankles and calves keep the weight over the middle of the foot.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Move', items: ['Front of the thigh: straightens the knee', 'Glutes: straighten the hip', 'Inner and back of the thigh: help at the hip'] },
      { title: 'Hold', items: ['Trunk: keeps the spine steady', 'Upper back: holds the weight'] },
      { title: 'Balance', items: ['Feet, ankles and calves', 'Weight over the middle of the foot'] },
    ],
  },
  {
    id: 'athle.visual.squat-looks-different', evidenceClass: 'concept', chartType: 'columns',
    title: 'Why two good squats look different',
    caption: 'A teaching model of things that change how a squat looks; none of them is a fault on its own.',
    altText: 'Three columns. Your body: thigh and trunk length, ankle and hip range, hip shape. The equipment: weight on the back or held in front, heels raised or flat, a box to sit to. The task: how deep, how fast, which sport it supports.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Your body', items: ['Thigh and trunk length', 'Ankle and hip range', 'Hip shape'] },
      { title: 'The equipment', items: ['Weight on the back or in front', 'Heels raised or flat', 'A box to sit to'] },
      { title: 'The task', items: ['How deep', 'How fast', 'What your sport needs'] },
    ],
  },
  {
    id: 'athle.visual.hinge-vs-squat', evidenceClass: 'concept', chartType: 'columns',
    title: 'Hinge and squat side by side',
    caption: 'A teaching model of where the movement mostly comes from, not a checklist of angles.',
    altText: 'Two columns. Hinge: the hips travel back, the knees bend a little, the trunk tips forward as one piece, the back of the thigh and glutes do most of the work. Squat: the hips go down between the feet, the knees bend a lot, the trunk stays more upright, the front of the thigh and glutes do most of the work.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Hinge', items: ['Hips travel back', 'Knees bend a little', 'Trunk tips forward as one piece', 'Back of the thigh and glutes lead'] },
      { title: 'Squat', items: ['Hips go down between the feet', 'Knees bend a lot', 'Trunk stays more upright', 'Front of the thigh and glutes lead'] },
    ],
  },
  {
    id: 'athle.visual.push-pull-pairs', evidenceClass: 'concept', chartType: 'columns',
    title: 'Two directions, two pairs',
    caption: 'A teaching map of the four upper-body patterns; a week covers both pairs.',
    altText: 'Two columns. Forward and back: push with a push-up or a bench press, pull with a row. Up and down: push with an overhead press, pull with a pull-up or a pulldown.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Forward and back', items: ['Push: push-up, bench press', 'Pull: rows'] },
      { title: 'Up and down', items: ['Push: overhead press', 'Pull: pull-up, pulldown'] },
    ],
  },
  {
    id: 'athle.visual.growth-changes', evidenceClass: 'concept', chartType: 'columns',
    title: 'Growing: what may change, what helps',
    caption: 'A teaching model, not a growth prediction: everyone’s timing is their own.',
    altText: 'Three columns. What may change: skills feel off for a while, things feel tight, balance and timing wobble. What helps: keep practising the skill, slow down a technique to relearn it, talk to your coach about it. Goes to the check-in: pain below the kneecap, at the heel or in a joint, pain that changes how you move.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'May change', items: ['A skill feels off for a while', 'Things feel tight', 'Balance and timing wobble'] },
      { title: 'Helps', items: ['Keep practising the skill', 'Slow it down to relearn it', 'Tell your coach'] },
      { title: 'Check-in and get checked', items: ['Pain below the kneecap or at the heel', 'Pain in a joint', 'Pain that changes how you move'] },
    ],
  },
  {
    id: 'athle.visual.one-cue-loop', evidenceClass: 'concept', chartType: 'flow',
    title: 'One observation, one cue',
    caption: 'A teaching model of a feedback loop with a coach; it diagnoses nothing.',
    altText: 'Steps: one observation, one cue, a few reps, look again on video or with your coach, then keep, change or drop the cue. A branch: pain is not a technique problem: stop and get checked.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'One observation' }, { title: 'One cue' }, { title: 'A few reps' }, { title: 'Look again' }, { title: 'Keep, change or drop it' }],
    branches: [{ label: 'Something hurts', title: 'Stop and get checked', safety: true }],
  },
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

const MUSCLES = {
  id: 'am-muscles', revision: 2, replaces: 'am-muscles', title: 'Muscles work as a team', subcategory: 'injury-anatomy', minutes: 6,
  stage: 'understand', age: all, concepts: ['injury-anatomy.muscles-work-together'],
  tags: ['muscles', 'anatomy', 'movement'], related: ['am-squat-hinge', 'am-push-pull', 'am-trunk'],
  changeSummary: 'Keeps the main muscle groups and what they do, and the trunk passing force from legs to arms. Reframes it around muscles sharing a movement instead of one muscle owning an exercise, and adds why a cue names one muscle.',
  evidenceNotApplicable: 'Basic anatomy and movement vocabulary: which muscle groups share a movement is textbook knowledge, not a finding from a particular study.',
  blocks: [
    opening('Gym posters give every exercise one muscle: squats for legs, rows for the back. Your body doesn’t work like a poster. Every real movement is a team effort.'),
    explain('The main groups', 'Glutes, your backside, straighten the hip: they drive you up out of a squat and forward in a sprint, and help keep the knee in line. The front of the thigh straightens the knee for jumping, landing and braking. The back of the thigh bends the knee and straightens the hip, and works hard when you sprint and slow down. Calves push you off the ground with every step. Chest and the front of the shoulders push; the upper back and the big muscles down the side of the back pull. The small rotator-cuff muscles keep the ball of the shoulder centred in its socket.'),
    explain('One movement, many muscles', 'In a squat, the front of the thigh straightens the knee while the glutes and the inner and back of the thigh straighten the hip. The trunk holds the spine steady, the upper back holds the weight, and the feet and calves keep you balanced. Take one of them away and the squat changes. That’s why a squat doesn’t belong to one muscle, and why “leg day” trains far more than legs.'),
    explain('Some muscles move, some hold', 'In most movements a few muscles do the moving and others keep things still so the force goes where it should. Your trunk does a lot of the holding: in a throw or a tackle it stays firm so force can travel from your legs to your arms. A muscle that is holding is working just as much, even if nothing seems to move.'),
    visual('squat-team'),
    explain('Why cues name one muscle', 'A coach who says “use your glutes” in a lunge isn’t saying the glutes do it alone. A cue points your attention at one part of a team so the whole movement changes. If a cue doesn’t make sense to you, ask what it should change in the movement. That’s often easier to feel than a muscle name.'),
    example('A cue that clicked', 'A made-up example. Riley, 15, wondered why her coach kept saying “glutes” in her lunges. She asked what it should change. “Push the floor away through your whole front foot, and keep the knee over your toes,” he said. Once she knew what the cue was for, her lunges looked steadier, and she felt the work in her whole leg, not just one spot.'),
    rule('How your plan uses it', 'ATHLE picks exercises by movement pattern and purpose, not by one muscle. The body map in the app shows several groups for most exercises, because several groups do the work.'),
    scenario([
      node('a', 'A teammate says squats are only a quad exercise, so you can skip hinges and still have strong hamstrings. What’s the best reply?', [
        ['They’re right: squats are for the front of the thigh.', 'more_info', 'The front of the thigh works hard in a squat, but so do the glutes and others. And the back of the thigh does a different job in a hinge or a sprint, so a squat doesn’t cover it.'],
        ['A squat uses many muscles, but different movements load them differently, so a week has both.', 'best', 'Muscles share movements, and each pattern has its own emphasis.'],
        ['It doesn’t matter which exercises you do.', 'more_info', 'It does: patterns load the team differently. That’s why plans cover several.'],
      ], 'b'),
      node('b', 'In a row, you mostly feel your arms. What’s a useful next step?', [
        ['Ask your coach what the row should look like, and try their one cue.', 'best', 'A coach can see the whole movement; one cue tested in a few reps beats guessing.'],
        ['Decide your back must be weak and add five back exercises.', 'more_info', 'Where you feel an exercise doesn’t prove a weakness. Check the movement first.'],
      ]),
    ]),
    retrieve('Why does a squat not belong to only one muscle?', 'The knee and hip both straighten, so the front of the thigh, glutes and inner and back of the thigh share the work, while the trunk, upper back, feet and calves hold and balance.', 'Every exercise trains one muscle.'),
    reflect('Pick one movement from your sport. Which muscles move, and which hold?'),
    closing('Muscles have names, but they work as a team. Train the movements and the team gets stronger together.'),
  ],
};

const SQUAT = {
  id: 'am-squat-hinge', revision: 2, replaces: 'am-squat-hinge', title: 'The squat pattern', subcategory: 'injury-anatomy', minutes: 7,
  stage: 'understand', age: all, concepts: ['injury-anatomy.squat-pattern'],
  tags: ['squat', 'patterns', 'technique'], related: ['am-hinge', 'am-muscles', 'am-patterns'],
  changeSummary: 'Now the squat lesson (the hinge has its own lesson, am-hinge). Keeps “hips and knees bend together” and swaps within the pattern; adds why good squats look different between bodies and equipment, the knees-past-toes research, and drops the line that squats are simply great for jumping.',
  blocks: [
    opening('There is no single correct squat picture. There is a task, and many bodies doing it well in slightly different ways.'),
    explain('The task', 'In a squat, the hips and knees bend together and the hips go down between the feet, while the feet stay flat and the trunk keeps the spine steady. Then you stand back up by pushing the floor away. Goblet squats, back squats, front squats, box squats and split squats are all versions of it. Getting up off the floor and landing from a jump use the same idea.'),
    explain('Why squats look different', 'Your thigh and trunk lengths, your ankle and hip range and the shape of your hips all change how your squat looks. Someone with long thighs leans further forward; someone with stiff ankles may squat better with heels raised. The equipment changes it too: a weight held in front keeps the trunk more upright than a bar on the back. A different look isn’t a fault. What matters is that you control the weight, the feet stay planted and the movement looks the same rep after rep.'),
    visual('squat-looks-different'),
    explain('Knees past the toes', 'An old rule says the knees must never go past the toes. For many people, especially with longer thighs, following it strictly means leaning far forward and moving the work from the knees to the hips and lower back. Knees travelling forward over the feet is normal in a deep squat. What coaches look for is control: the knee roughly in line with the foot, not collapsing inward.'),
    evidence('What one lab study showed', 'In 7 weight-trained men squatting to parallel, a barrier that kept the knees behind the toes lowered the load at the knee (117.3 against 150.1 N·m) but raised the load at the hip from 28.2 to 302.7 N·m and made the trunk lean further forward. The authors concluded the knees may need to move slightly past the toes. It was a very small study in adult men with one load, measuring joint loads, not injuries.',
      ['squat-knees-behind-toes'], { simple: 'Blocking the knees from moving forward moved the work to the hips and back in one small study.' }),
    evidence('Learning it with someone watching', 'A review of resistance training in young athletes found that most reported injuries in young lifters were accidents, and that poor technique, loads that were too heavy and a lack of qualified instruction may explain some of them. With qualified supervision and age-appropriate instruction, it judged strength training safe and effective.',
      ['youth-rt-supervision'], { simple: 'Squats are safe to learn with a qualified coach and sensible loads.' }),
    rule('How your plan uses it', 'A legs session keeps one squat and one hinge as its main lifts for a few weeks, so you can get good at them. Sets stop with a few reps left, never at failure. If you swap a squat, swap it for another squat: a goblet squat for a back squat, a split squat when the rack is busy.'),
    example('Two good squats', 'A made-up example. Maya, 16, and Jonah, 16, squat side by side. Maya stays tall; Jonah leans further forward with his knees well past his toes. A teammate says Jonah’s squat is wrong. Their coach watches a few reps: both have flat feet, knees in line with the feet, and the same movement every rep. Jonah has long thighs. The coach tries a goblet squat with him, and his trunk stays more upright with the weight in front.'),
    scenario([
      node('a', 'Your squat looks different from a video you saw. Nothing hurts. What’s a sensible way to check it?', [
        ['Copy the video’s angles exactly.', 'more_info', 'Their body, equipment and task may be different from yours. Matching a picture isn’t the goal.'],
        ['Ask your coach to watch a few reps or film from the side, and look for control, flat feet and the same movement every rep.', 'best', 'You check the task, not the picture.'],
        ['Add weight: if you can lift it, it’s fine.', 'unsafe', 'More weight before you know the movement is how technique breaks down. Load comes after control.'],
      ], 'b'),
      node('b', 'Your coach says your heels lift as you go down. What could change the appearance without guessing about your body?', [
        ['Try a goblet squat, or small plates under the heels, and see if the movement steadies.', 'best', 'Equipment changes are easy to test with a coach watching.'],
        ['Decide your ankles are injured.', 'more_info', 'Stiff ankles are common and aren’t an injury. If something hurts, that goes to stop and get checked.'],
      ]),
    ]),
    safety('Pain in a knee, hip or the lower back while squatting means stop and get checked, not a cue to push through.', 'checkin'),
    retrieve('What equipment or body differences can change how a squat looks?', 'Thigh and trunk length, ankle and hip range and hip shape; and whether the weight is in front or on the back, heels raised or flat, or a box to sit to.', 'There is one correct squat shape for everyone.'),
    reflect('Where in your sport do you bend the hips and knees together?'),
    closing('A good squat is one you control, the same way, rep after rep. It doesn’t have to look like anyone else’s.'),
  ],
};

const HINGE = {
  id: 'am-hinge', revision: 1, title: 'The hinge pattern', subcategory: 'injury-anatomy', minutes: 6,
  stage: 'understand', age: all, concepts: ['injury-anatomy.hinge-pattern'],
  tags: ['hinge', 'patterns', 'hamstrings'], related: ['am-squat-hinge', 'am-muscles', 'tr-prevention-programs'],
  blocks: [
    opening('Picking a bag off the floor, a sprinter’s drive, a volleyball ready position: many moves start at the hips. The hinge is how the gym trains that.'),
    explain('Where the movement comes from', 'In a hinge the hips travel back and the trunk tips forward as one piece, while the knees bend only a little. The back of the thigh and the glutes do most of the work, and the back stays long instead of rounding to reach lower. Romanian deadlifts, trap-bar deadlifts, hip thrusts and kettlebell swings are all hinges.'),
    explain('More than a checklist', 'Hinge checklists can get long: flat back, soft knees, shins vertical, eyes down. Bodies differ, so the angles will too. The core idea is simple: the hips move back and forth like a door hinge, and the spine goes along for the ride. How far you go depends on how far you can go while keeping that.'),
    visual('hinge-vs-squat'),
    explain('Hinge and squat aren’t rivals', 'A squat bends the knees a lot and keeps the trunk more upright; a hinge bends the knees a little and tips the trunk. They load the leg team in different ways, so athletes need both, every week.'),
    evidence('What the hamstring research is about', 'Hinges load the back of the thigh, and hamstring strains are common in sprinting sports, so it is easy to assume a hinge prevents them. The strongest evidence is about a different exercise. In 15 studies of 8,459 athletes, prevention programmes that included the Nordic hamstring exercise had about half the rate of hamstring injuries (risk ratio 0.49, 95 % confidence interval 0.32 to 0.74). Those were whole programmes, mostly in adult male football, and the Nordic is a knee bend, not a hinge.',
      ['nordic-programmes'], { simple: 'Programmes with the Nordic exercise halved hamstring injuries; that evidence is not about hinges.' }),
    rule('How your plan uses it', 'A legs session keeps one hinge and one squat as its main lifts for a few weeks, and your sport’s prevention staples, such as the Nordic, ride along on leg days. Sets stop with a few reps left.'),
    example('Asking for a demonstration', 'A made-up example. Leo, 14, a lacrosse player, kept bending his knees and squatting when his plan said Romanian deadlift. He asked his coach to show it. The coach stood beside a wall and pushed his hips back to touch it, knees soft, then stood tall again. Leo tried it with a light bar and felt the back of his thighs work for the first time.'),
    scenario([
      node('a', 'You read a ten-point hinge checklist and feel stuck. What instruction would you ask a coach to demonstrate?', [
        ['“Show me where the movement should come from, with a light weight.”', 'best', 'Seeing the hips travel back while the spine stays long is the core of the hinge.'],
        ['“Tell me the exact angle for my shins.”', 'more_info', 'Angles differ between bodies; a demonstration of the movement helps more than a number.'],
        ['Skip hinges until you can memorise the list.', 'more_info', 'You learn a hinge by doing it light with someone watching, not by memorising.'],
      ], 'b'),
      node('b', 'In your third set, your back starts rounding to get the weight down. What now?', [
        ['Stop the set there, and go lighter or shorter in range next set.', 'best', 'A set ends when the movement changes, with reps still left. That’s the plan’s rule.'],
        ['Finish the reps: it’s only a few more.', 'unsafe', 'Grinding out reps with a changed movement is training to failure in a worse position.'],
      ]),
    ]),
    safety('Pain in the lower back, or pain running down a leg, during a hinge means stop and get checked.', 'checkin'),
    retrieve('What instruction would you ask a coach to demonstrate for a hinge?', 'Where the movement comes from: the hips travelling back and forward while the spine stays long and the knees bend only a little, shown with a light weight.', 'A hinge is a squat with a flat back.'),
    reflect('Which moment in your sport starts with the hips moving back?'),
    closing('Think of a door hinge: the hips move, the back comes along. The rest is detail your coach can show you.'),
  ],
};

const PUSH_PULL = {
  id: 'am-push-pull', revision: 2, replaces: 'am-push-pull', title: 'Push and pull, in pairs', subcategory: 'injury-anatomy', minutes: 6,
  stage: 'understand', age: all, concepts: ['injury-anatomy.push-and-pull'],
  tags: ['push', 'pull', 'shoulder'], related: ['am-muscles', 'am-patterns', 'tr-prevention-programs'],
  changeSummary: 'Keeps “pull at least as much as you push” and both directions. Drops the claim that pushing pulls the shoulders forward and sets up pain; adds what a shoulder trial in handball found and how the plan balances pushing and pulling.',
  blocks: [
    opening('Bench press and push-ups are popular for a reason: they’re easy to measure and you can see the work. Your shoulders need the opposite direction too.'),
    explain('Two directions, two pairs', 'Upper-body work comes in pairs. Forward and back: a push-up or bench press pushes, a row pulls. Up and down: an overhead press pushes, a pull-up or pulldown pulls. A week that covers both pairs trains the shoulder from all sides.'),
    visual('push-pull-pairs'),
    explain('Why pair them', 'Pushing works the chest, the front of the shoulders and the back of the arms. Pulling works the upper back, the muscles around the shoulder blades and the back of the shoulders. The shoulder blade is the base the arm moves on, and it needs strong muscles all around. Chasing one favourite lift leaves part of that team behind, and in throwing, swimming and racket sports, the back of the shoulder works hard to slow the arm down.'),
    evidence('What a shoulder trial found', 'In a cluster-randomised trial in 660 elite handball players, teams doing a warm-up programme 3 times a week for shoulder rotation, rotator-cuff and shoulder-blade strength, and the trunk had fewer shoulder problems over a season: prevalence 17 % against 23 % in teams with their usual warm-up, odds ratio 0.72 (95 % confidence interval 0.52 to 0.98). For substantial shoulder problems the effect was uncertain. It tested a whole programme in elite handball, not a ratio of pulling to pushing.',
      ['shoulder-programme-handball'], { simple: 'A shoulder programme with rotator-cuff and shoulder-blade work went with fewer shoulder problems in handball.' }),
    explain('Pulling at least as much as pushing', 'No trial has tested an exact ratio of pulling to pushing. Pulling at least as much as you push is a rule of thumb coaches use because pushing is easy to overdo and the back of the shoulder is easy to forget. It costs nothing, and it keeps the shoulder team balanced.'),
    rule('How your plan uses it', 'ATHLE’s upper sessions pair a push with a pull. It counts your pushing and pulling sets over the week, push-ups included. When pushing clearly runs ahead, the next upper session leads with pulling and tells you why.'),
    example('A pitcher’s week', 'A made-up example. Noah, 17, a baseball pitcher, loved bench press and did push-ups every night. His plan’s upper sessions started leading with rows and pull-ups, with a note that pulling was behind. He kept his pressing, added the pulls and the band work his athletic trainer showed him, and stopped skipping the shoulder exercises at the end.'),
    scenario([
      node('a', 'A teammate does bench press four times a week and no rows. Nothing hurts. What would you suggest?', [
        ['Keep pressing but add at least as much pulling: rows and pull-ups or pulldowns.', 'best', 'You keep what they enjoy and pair it with the other direction.'],
        ['Stop pressing completely.', 'more_info', 'Pushing isn’t bad. The point is the pair, not dropping one side.'],
        ['Nothing: if it doesn’t hurt, it’s fine.', 'reasonable', 'Maybe for now, but pulling is the easy half to forget, and the pair costs nothing.'],
      ], 'b'),
      node('b', 'Your plan’s upper session leads with pulling today, but you wanted to test your bench. What do you do?', [
        ['Do the session as planned; the bench can come in a later session.', 'best', 'The plan reacted to your week; a test can wait for a session that’s built for it.'],
        ['Swap the pulls for extra bench sets.', 'more_info', 'That makes the gap the plan just spotted bigger.'],
      ]),
    ]),
    safety('Shoulder pain when you throw, press or pull, or a shoulder that feels loose or catches, means stop and get checked.', 'checkin'),
    retrieve('Why does the app pair patterns rather than chase one favourite movement?', 'Push and pull work opposite sides of the shoulder and its base; pairing them trains the whole team, while one favourite lift leaves part of it behind.', 'Pulling is only for people who want a bigger back.'),
    reflect('Which do you do more in your sport and your training: push or pull?'),
    closing('Push and pull are a pair. Train both directions and the shoulder has a strong base on every side.'),
  ],
};

const GROWTH = {
  id: 'tr-growth-spurts', revision: 2, replaces: 'tr-growth-spurts', title: 'Growing and moving', subcategory: 'injury-anatomy', minutes: 7,
  stage: 'understand', age: all, concepts: ['injury-anatomy.growth-and-changing-movement'],
  tags: ['growth', 'maturation', 'coordination'], related: ['am-coordination', 'pain', 'landing'],
  changeSummary: 'Keeps “clumsy for a while is normal”, sore spots where tendons attach while growing go to stop and get checked, and everyone’s timing being their own. Drops the bones-before-muscles explanation and the Osgood–Schlatter figure stated as fact; adds what research shows about movement and injuries around the growth spurt, and how a coach can adapt instruction.',
  blocks: [
    opening('A skill you had last season suddenly feels strange. If you’re growing, that’s common, and it isn’t your talent leaving.'),
    explain('Growing changes your movement', 'In a growth spurt your limbs get longer and heavier, and your brain has to recalibrate how far, how fast and how hard to move them. Balance, timing and the feel of a movement can wobble for a while. Some athletes notice it in a jump shot, a serve or a stride; others hardly notice at all.'),
    explain('Your timing is your own', 'Some grow early, some late, some quickly, some slowly. Two teammates of the same age can be years apart in growth. Comparing yourself with a teammate who grew early tells you very little about where you’ll end up, and nobody, including ATHLE, can tell you when your growth will happen.'),
    visual('growth-changes'),
    evidence('What research shows', 'A systematic review of 33 studies found that balance, body sense and movement control keep developing through adolescence, and that at least some young people show temporary dips in some of them. It also found big gaps in the research, so it can’t say who or when. In one small study that followed 26 talented youth soccer players for 3 years, injuries from sudden events were more frequent in the year of fastest growth (1.41 per player) than the year before (0.81), and days missed rose from 7.27 to 15.69. That is one small group, not a forecast for you.',
      ['adolescent-movement-matures', 'injuries-around-growth-spurt'], { simple: 'Movement can wobble while you grow, and one small study saw more injuries around the fastest growth. Nobody can predict it for you.' }),
    explain('How a coach can adapt', 'When a skill feels off during fast growth, coaches often slow it down and rebuild it, give one cue at a time, keep strength and technique work going, and go easier on large amounts of jumping or sprinting while a spot is sore. It helps to tell your coach you’re growing: they can’t always see it, and it changes what feedback makes sense.'),
    rule('What ATHLE does', 'ATHLE doesn’t estimate your growth or predict your maturity. When you report pain, that area is kept out of your next sessions and you’re asked to get it checked; it comes back gradually only after you say “no pain”.'),
    example('A shot that came back', 'A made-up example. Jonas, 14, a basketball player, grew a lot in a year. His jump shot felt off and the spot just below his kneecap hurt after practice. He told his coach and logged the pain. They had his knee checked, cut his jumping for a while and slowed his shot down to rebuild it. By summer it felt like his again.'),
    scenario([
      node('a', 'You’ve grown fast this year and your footwork feels clumsy. Nothing hurts. What’s a useful step?', [
        ['Tell your coach you’re growing and ask to slow the skill down for a while.', 'best', 'Your coach can adapt instruction once they know, and slowing down helps you recalibrate.'],
        ['Train the skill twice as much to force it back.', 'more_info', 'More reps of a movement that feels off may not help; slower, quality reps usually do more.'],
        ['Decide you’re not suited to the sport anymore.', 'more_info', 'A wobble while growing is common and usually passes. It says nothing about your future.'],
      ], 'b'),
      node('b', 'Now the bump just below your kneecap hurts after every practice. What changes?', [
        ['Push through: it’s just growing pains.', 'unsafe', 'Pain where a tendon attaches to growing bone goes to stop and get checked, not training through.'],
        ['Tell the check-in and your coach, and get it checked.', 'best', 'Pain is a separate signal with its own route.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Pain just below the kneecap, at the back of the heel or in a joint while you’re growing means stop and get it checked, not push through.', 'checkin'),
    retrieve('When could a coach adapt instruction during rapid growth?', 'When a skill feels off or looks different during a growth spurt: slowing it down, one cue at a time, keeping strength and technique work, and going easier on jumping or sprinting while a spot is sore.', 'Growth timing can be predicted from age.'),
    reflect('Has a skill of yours ever felt strange for a while? What helped?'),
    closing('Growing changes your body before your movement catches up. Give it time, keep training smart, and tell someone when something hurts.'),
  ],
};

const FEEDBACK = {
  id: 'feedback', revision: 2, replaces: 'feedback', title: 'One observation, one cue', subcategory: 'injury-anatomy', minutes: 7,
  stage: 'apply', age: all, concepts: ['injury-anatomy.technique-feedback'],
  tags: ['feedback', 'technique', 'cues'], related: ['am-coordination', 'iq-practice-transfer', 'am-muscles'],
  changeSummary: 'Keeps filming yourself, one cue at a time and slow before fast. Drops “video shows the truth”; adds what the research on cue wording really shows, why a cue is tested and not a diagnosis, and that technique learning is supervised.',
  blocks: [
    opening('What you feel and what you actually do are often different. Good feedback closes that gap one small step at a time.'),
    explain('One clear observation', 'Useful feedback starts with something you can see or measure: “the front shoulder opens before the arm comes through”, “the heels lift at the bottom”. An observation describes the movement. It doesn’t judge your body and it isn’t a diagnosis. A phone video from the side or front, or a coach watching, gives you one.'),
    explain('One cue, then test it', 'Pick one cue for that observation, like “stay closed” or “push the floor away”, and try it for a few reps. Then look again. Did the movement change the way you wanted? Keep the cue, change it or drop it. Several cues at once usually make movement stiff, and you can’t tell which one did anything.'),
    visual('one-cue-loop'),
    explain('Slow, then fast, then under pressure', 'Learn a change slowly and light, then speed it up, then add a game situation or fatigue. A change that only works slowly isn’t finished yet, and a new movement learned tired tends to be learned worse.'),
    evidence('What research on cue wording shows', 'A large meta-analysis of published experiments found that a cue about the movement’s effect, such as where the ball or bar goes, did better on average than a cue about body parts: Hedges’ g 0.264 for performance and 0.583 for retention. A later reanalysis of the same data found strong signs of publication bias; after correcting for it, the average advantage was about nothing (g 0.01 for performance, 0.15 for retention), with large differences between studies. So no cue type is guaranteed to work. That’s why each cue is something to test.',
      ['external-focus-published', 'external-focus-bias-corrected'], { simple: 'Cues about the movement’s effect looked better in published studies, but after correcting for bias the difference shrank to about nothing. Test your cues.' }),
    evidence('Learning with someone watching', 'A review of strength training in young athletes found that poor technique, loads that were too heavy and a lack of qualified instruction may explain some injuries in young lifters, and judged training safe and effective with qualified supervision.',
      ['youth-rt-supervision'], { simple: 'Technique is safest learned with a qualified coach watching.' }),
    rule('What ATHLE does and doesn’t do', 'ATHLE doesn’t judge your technique from video or sensors. “How to do it” in a workout shows the positions of each exercise; a coach watching you is the feedback. Pain is never a technique problem: “Something hurts” stops the exercise.'),
    example('One cue for a pitcher', 'A made-up example. Jake, 17, a pitcher, filmed his delivery from the side with his coach and saw his front shoulder opening early. They picked one cue, “show the catcher your back pocket”, and tested it in a few slow throws, then at full speed, then in a bullpen with a batter. The clips looked better. When a second cue made him stiff, they dropped it.'),
    scenario([
      node('a', 'Your coach gives you four cues at once for your landing. What’s a useful response?', [
        ['Try all four together.', 'more_info', 'You won’t know which cue changed anything, and the movement may get stiff.'],
        ['Ask which one matters most, test that one for a few reps, then look again.', 'best', 'One observation, one cue, tested: you learn what works for you.'],
        ['Ignore them and keep landing the same way.', 'more_info', 'Feedback is information. Testing one cue costs little.'],
      ], 'b'),
      node('b', 'A teammate watches your squat video and says you have a hip problem. Which response fits?', [
        ['Agree and stop squatting.', 'more_info', 'A video can show a movement, not a diagnosis. If nothing hurts, ask a coach what they see.'],
        ['Ask your coach for one observation and one cue to test; if anything hurts, stop and get checked.', 'best', 'A cue can be tested; a diagnosis needs someone who can examine you.'],
      ]),
    ]),
    retrieve('Which kind of cue can be tested without guessing a diagnosis?', 'A cue about the movement itself or its effect, such as where the ball goes or “push the floor away”, tried for a few reps and checked again on video or by a coach.', 'A video can show what is wrong inside your body.'),
    reflect('Which cue has helped you most so far, and how did you know it worked?'),
    closing('Look once, change one thing, look again. That loop, with a coach beside you, is how technique gets better.'),
  ],
};

export default { sources, claims, visuals, lessons: [SINGLE_LEG, TRUNK, PATTERNS, PAIN, MUSCLES, SQUAT, HINGE, PUSH_PULL, GROWTH, FEEDBACK] };
