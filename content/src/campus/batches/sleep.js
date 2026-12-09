/**
 * Campus expansion batch: sleep. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E210–E249).
 * Every source below was checked against its own abstract (PubMed) on 9 December 2026.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, safety, scenario, visual } from '../blocks.js';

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
    forbiddenInterpretations: [], sourceLocator: `register:${fields.sourceIDs[0]}`, effect: null, chartable: false,
    ...fields,
  };
}

const sources = [
  source('E210', {
    authors: 'Juliff, Halson & Peiffer', year: 2015, title: 'Understanding sleep disturbance in athletes prior to important competitions',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24629327/', pmid: '24629327', doi: '10.1016/j.jsams.2014.02.007',
    kind: 'observational', design: 'Cross-sectional questionnaire study',
    population: 'Elite Australian athletes, adults (mean age 24).',
    studyCount: 1, studyCountMissing: null, participantCount: 283, participantCountMissing: null,
    countScope: 'one survey, 283 athletes; the abstract’s split by sex adds up to a different total, so only the total is used',
    finding: '64.0 % reported worse sleep on at least one night before an important competition in the past 12 months; the main problem was falling asleep (82.1 %), mostly from thoughts about the competition (83.5 %) and nervousness (43.8 %). The authors judged it situational rather than a general sleep problem.',
    limitation: 'Self-report from adult elite athletes in one country; it describes this sample, not how often it happens to teenagers.',
  }),
  source('E211', {
    authors: 'Scullin, Krueger, Ballard, Pruett & Bliwise', year: 2018,
    title: 'The effects of bedtime writing on difficulty falling asleep: A polysomnographic study comparing to-do lists and completed activity lists',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29058942/', pmid: '29058942', doi: '10.1037/xge0000374',
    kind: 'trial', design: 'Randomised laboratory experiment with overnight polysomnography',
    population: 'Healthy young adults aged 18–30.',
    studyCount: 1, studyCountMissing: null, participantCount: 57, participantCountMissing: null,
    countScope: 'one experiment, 57 young adults',
    finding: 'Writing a specific to-do list for 5 minutes at bedtime was followed by falling asleep faster than writing about completed tasks; more specific lists went with faster sleep onset.',
    limitation: 'One lab night in healthy young adults; the comparison was another writing task, not no writing; not tested in teenagers or before competitions.',
  }),
  source('E212', {
    authors: 'Roberts et al.', year: 2015, title: 'Post-exercise cold water immersion attenuates acute anabolic signalling and long-term adaptations in muscle to strength training',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26174323/', pmid: '26174323', doi: '10.1113/JP270570',
    kind: 'trial', design: 'Controlled 12-week training study, plus a separate short biopsy study',
    population: 'Physically active men.',
    studyCount: 1, studyCountMissing: null, participantCount: 21, participantCountMissing: null,
    countScope: 'training study: 21 men (a separate short biopsy study had 9 more)',
    finding: 'Over 12 weeks of strength training twice a week, strength and muscle mass rose more with active recovery than with 10 minutes of cold water immersion after each session; type II fibre cross-sectional area rose 17 % in the active-recovery group but not the cold-water group.',
    limitation: 'Small, adult men only; cold water after every strength session, not occasional use in a game-dense week.',
  }),
  source('E213', {
    authors: 'Dupuy, Douzi, Theurot, Bosquet & Dugué', year: 2018,
    title: 'An Evidence-Based Approach for Choosing Post-exercise Recovery Techniques to Reduce Markers of Muscle Damage, Soreness, Fatigue, and Inflammation: A Systematic Review With Meta-Analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29755363/', pmid: '29755363', doi: '10.3389/fphys.2018.00403',
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis',
    population: 'People in post-exercise recovery studies (randomised, crossover and repeated-measure designs).',
    studyCount: 99, studyCountMissing: null, participantCountMissing: 'not_extracted', countScope: '99 studies',
    finding: 'Active recovery, massage, compression garments, immersion, contrast water therapy and cryotherapy reduced soreness (small to large effects); massage looked most effective for soreness and perceived fatigue.',
    limitation: 'Short-term soreness, perceived fatigue and blood markers, not long-term adaptation or performance; mixed study designs.',
  }),
];

const claims = [
  claim('pre-competition-sleep-survey', {
    sourceIDs: ['E210'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In one survey of 283 elite Australian adult athletes, 64.0 % said they had slept worse on at least one night before an important competition in the past 12 months; most described trouble falling asleep, mainly from thoughts about the competition and nervousness.',
    population: '283 elite Australian adult athletes.',
    limitations: ['Self-report', 'Adults in one country; not a teenage sample', 'Describes this sample, not how common it is elsewhere'],
    forbiddenInterpretations: ['no_prevalence', 'no_personal_prediction'],
  }),
  claim('todo-list-sleep-onset', {
    sourceIDs: ['E211'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In 57 healthy young adults in a sleep lab, those randomly assigned to write a specific to-do list for 5 minutes at bedtime fell asleep faster than those who wrote about tasks already completed.',
    population: '57 healthy young adults aged 18–30.',
    limitations: ['One lab night', 'Compared with another writing task, not with no writing', 'Not tested in teenagers or before competitions'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('cold-water-strength-training', {
    sourceIDs: ['E212'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In 21 physically active men who strength-trained for 12 weeks, 10 minutes of cold water immersion after every session went with smaller strength and muscle gains than active recovery; type II fibre size rose 17 % only in the active-recovery group.',
    population: '21 physically active adult men.',
    limitations: ['Small, men only, adults', 'Cold water after every session, not occasional use'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('recovery-techniques-soreness', {
    sourceIDs: ['E213'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Across 99 studies, several recovery techniques (active recovery, massage, compression, water immersion, contrast water, cold exposure) reduced muscle soreness after exercise; massage looked most effective for soreness and perceived fatigue.',
    population: 'People in post-exercise recovery studies.',
    limitations: ['Short-term soreness and markers, not adaptation or performance', 'Mixed designs'],
    forbiddenInterpretations: ['no_head_to_head_ranking', 'no_personal_prediction'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.night-before-plan', evidenceClass: 'concept', chartType: 'flow',
    title: 'Decide earlier, rest later',
    caption: 'A planning example, a teaching model: it makes fewer decisions in bed, it can’t promise sleep.',
    altText: 'Three steps in a row: earlier in the evening, pack kit and check travel; write a short, specific list for tomorrow; in bed, rest is allowed because the list holds the plan.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Earlier in the evening', text: 'Pack kit, set the alarm, check travel' },
      { title: 'Write it down', text: 'A short, specific list for tomorrow' },
      { title: 'In bed', text: 'Rest is allowed; the list holds the plan' },
    ],
  },
  {
    id: 'athle.visual.recovery-four-questions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Four questions for a recovery tool',
    caption: 'A teaching map: four separate questions, not a ranking of products.',
    altText: 'Four columns. Comfort: do I feel less sore? Readiness: can I perform well again soon? Adaptation: what does my training build over months? Sales claim: who says so, and what did they measure?',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Comfort', items: ['Do I feel less sore?'] },
      { title: 'Readiness', items: ['Can I perform well again soon?'] },
      { title: 'Adaptation', items: ['What does my training build over months?'] },
      { title: 'Sales claim', items: ['Who says so, and what did they measure?'] },
    ],
  },
];

const nightBefore = {
  id: 'sr-night-before', revision: 1, title: 'The night before a big game', subcategory: 'sleep', minutes: 6,
  stage: 'apply', age: all, concepts: ['sleep.pre-game-nerves-at-night'],
  tags: ['sleep', 'nerves', 'competition'], related: ['ps-nerves-excitement', 'sr-how-much', 'sr-routine'],
  blocks: [
    opening('The night before a big game, your mind can keep replaying the start, the opponent and what might go wrong. That is a common reaction to something that matters to you, not a sign that you aren’t ready.'),
    explain('Why trying to sleep can backfire', 'Sleep is something you allow, not something you can force. Checking the clock, counting the hours left and telling yourself you must sleep now usually keeps your mind busier. So the aim here isn’t sleep on command. It is fewer open decisions and less effort in bed.'),
    explain('Move decisions earlier', 'Many of the thoughts that keep you awake are open tasks: where your kit is, when you leave, what breakfast will be, what your first job in the game is. Each one can be decided earlier in the evening, written down and left for the morning. Your bed is then for resting, whether sleep comes quickly or not.'),
    visual('night-before-plan'),
    evidence('How common is a restless night before a big event?', 'In one survey of 283 elite Australian athletes, 64.0 % said they had slept worse on at least one night before an important competition in the past 12 months. Most described trouble falling asleep, usually from thoughts about the competition or nervousness. These were adults in one country reporting it themselves, so it describes them, not how often it happens to teenagers. The researchers saw it as tied to the situation rather than a general sleep problem.',
      ['pre-competition-sleep-survey'], { simple: 'A restless night before a big event is common, even among top athletes.' }),
    evidence('A to-do list at bedtime', 'In a sleep-lab experiment, 57 healthy young adults were randomly assigned to write for 5 minutes before bed: either a specific to-do list for the next few days or a list of things already done. The to-do group fell asleep faster, and the more specific the list, the faster they fell asleep. It was one night, in adults, and it compared two writing tasks; nobody tested it before a competition. It is a reasonable thing to try, not a guarantee.',
      ['todo-list-sleep-onset'], { simple: 'Writing tomorrow’s tasks down helped young adults fall asleep faster in one study.' }),
    example('Maya’s night before a final (a made-up example)', 'Maya, 15, lies awake going over the opening minutes of tomorrow’s final. Earlier that evening she packed her bag and put her shoes by the door, so she doesn’t get up to check. She wrote three lines on a card: leave at 9:10, warm up with the team, first job is to win the first contact. When the thoughts come back, she reminds herself they are on the card. She falls asleep later than usual and still plays her part: one shorter night was not the deciding fact.'),
    scenario([
      node('a', 'It is late, the game is tomorrow and you are still awake. What helps most?', [
        ['Remind yourself the plan is written down, and let rest be enough for now.', 'best', 'It lowers the pressure to sleep and stops you solving tomorrow again in bed.'],
        ['Get up, check the bag once and go back to bed.', 'reasonable', 'If something really is undecided, sorting it can settle your mind. Done every night as a ritual, it can turn into more checking.'],
        ['Check the time every few minutes and work out how much sleep is left.', 'more_info', 'Counting the hours usually adds pressure. Rest still has value when sleep comes late.'],
        ['Watch clips of the opponent until you feel tired.', 'more_info', 'It keeps the game in your head and a screen in front of your eyes, which usually feeds the same thoughts.'],
      ], 'b'),
      node('b', 'You slept badly. What do you do in the morning?', [
        ['Tell your check-in how you feel and follow your normal game-day routine.', 'best', 'One shorter night is information for your plan, not a verdict on the game.'],
        ['Decide the game is already lost.', 'more_info', 'One night doesn’t decide a game. That belief can do more harm than the night itself.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('If you lie awake most nights, not only before games, or tiredness gets in the way of school or training, talk to a parent, your athletic trainer or a doctor. That deserves real help, not more effort in bed.', 'support'),
    retrieve('Why can writing tomorrow’s plan down help, even though it can’t make you sleep?', 'It closes open decisions, so your mind has less to rehearse in bed. Sleep may still come late, and that is allowed.',
      'You have to fall asleep quickly or tomorrow is ruined.'),
    reflect('What could you prepare earlier on the evening before your next competition?'),
    closing('The plan is ready. The night doesn’t have to be perfect.'),
  ],
};

const recoveryTools = {
  id: 'rc-cold-water', revision: 2, replaces: 'rc-cold-water', title: 'Ice baths and other recovery tools: what they change', subcategory: 'sleep', minutes: 7,
  stage: 'compare', age: all, concepts: ['sleep.recovery-products'],
  tags: ['recovery', 'cold water', 'marketing'], related: ['sr-after-games', 'ts-soreness', 'sr-how-much'],
  changeSummary: 'Rewritten around four questions for any recovery tool (comfort, readiness, long-term adaptation, the sales claim). Keeps the cold-water strength study and the recovery review, now with who was studied and their limits.',
  blocks: [
    opening('Ice baths, massage guns, compression boots: recovery tools are everywhere, often with a famous athlete beside them. Before you spend money or time on one, it helps to know which question it actually answers.'),
    explain('Four different questions', 'A recovery tool might change how you feel tomorrow (comfort), whether you can perform well again soon (readiness), what your training builds over months (long-term adaptation), or only what the advert says. These are separate. A tool can make legs feel fresher and do nothing for the next game, or help on a tournament weekend and cost something in a strength block.'),
    visual('recovery-four-questions'),
    evidence('Feeling less sore', 'A review of 99 studies found that active recovery, massage, compression garments, water immersion, contrast water and cold exposure reduced muscle soreness after exercise, with massage looking most effective for soreness and felt fatigue. These were short-term measures of soreness, fatigue and blood markers, from studies with different designs. They don’t show better performance or more strength over months.',
      ['recovery-techniques-soreness'], { simple: 'Several tools ease soreness for a while. That is comfort, not proof of progress.' }),
    evidence('The cost of cold water after every lift', 'In a study of 21 physically active men who strength-trained twice a week for 12 weeks, those who sat in cold water for 10 minutes after each session gained less strength and muscle than those who did easy active recovery; type II fibre size rose 17 % only in the active-recovery group. It was small, adult and male, and it tested cold water after every session, not now and then during a busy game week.',
      ['cold-water-strength-training'], { simple: 'In one study, cold water after every strength session went with smaller strength gains.' }),
    explain('Match the tool to the week', 'In a stretch of games close together, feeling less sore may be what matters most, and a cold bath is one option among several. In a block where getting stronger is the goal, there is a reason to skip cold water straight after lifting. Sleep, food and easy movement do most of the work either way, and they cost nothing. If a tool is expensive, uncomfortable or makes you anxious when you skip it, you can drop it.'),
    example('Lena’s winter (a made-up example)', 'Lena, 16, a volleyball player, took an ice bath after every gym session because her favourite pro did. Her squat stalled all winter. With her coach she decided to keep cold water for tournament weekends and do an easy bike ride after lifting instead. By spring her lifts were moving again. One athlete’s story can’t prove the bath was the reason, but the choice now matched what she wanted from each week.'),
    scenario([
      node('a', 'A teammate is selling a recovery device with the slogan “Recover twice as fast.” What do you ask first?', [
        ['What exactly was measured, in whom, and compared with what?', 'best', 'Faster recovery could mean less soreness, a lab marker or better performance. Those are different outcomes.'],
        ['Does a famous athlete use it?', 'more_info', 'An endorsement tells you about a deal or a preference, not about the outcome.'],
        ['Buy it; it can’t hurt.', 'more_info', 'Money, time and, for some tools, smaller training gains can be real costs.'],
      ], 'b'),
      node('b', 'You’re in a strength block and tempted by an ice bath after every gym session. What fits?', [
        ['Keep cold water for game-dense weeks; after lifting, use easy movement, food and sleep.', 'best', 'It uses the tool where comfort matters and protects what the strength block is for.'],
        ['Use it after every session because it feels good.', 'reasonable', 'Feeling good matters, and it is your choice. Know that in one study this habit went with smaller strength gains.'],
      ]),
    ]),
    safety('Soreness that is sharp, stays in one spot or gets worse is not something to treat with a gadget. Stop and get it checked.', 'checkin'),
    retrieve('What would a recovery-device study need to measure to show it helps your next game, not just your soreness?', 'Performance in the next session or game, compared with a group that didn’t use the device. Less soreness alone shows comfort.',
      'If it makes me less sore, it must make me better.'),
    reflect('Which recovery habit do you keep because it helps, and which mostly because others do it?'),
    closing('Recovery tools answer different questions. Ask which one before you pay for the answer.'),
  ],
};

export default { sources, claims, visuals, lessons: [nightBefore, recoveryTools] };
