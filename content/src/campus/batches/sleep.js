/**
 * Campus expansion batch: sleep. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E210–E249).
 * Every source below was checked against its own abstract (PubMed) on 9 December 2026.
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

// ── Schedule, regularity, naps, travel, rest days, soreness, switching off (E214–E225) ──

sources.push(
  source('E214', {
    authors: 'Sletten, Weaver, Foster, Gozal, Klerman, Rajaratnam, Roenneberg, Takahashi, Turek, Vitiello, Young & Czeisler', year: 2023,
    title: 'The importance of sleep regularity: a consensus statement of the National Sleep Foundation sleep timing and variability panel',
    url: 'https://pubmed.ncbi.nlm.nih.gov/37684151/', pmid: '37684151', doi: '10.1016/j.sleh.2023.07.016',
    kind: 'guidance', design: 'Expert consensus (modified Delphi, two voting rounds) informed by a systematic literature search',
    population: 'Published research on sleep timing and variability in people of all ages.',
    studyCount: 63, studyCountMissing: null, participantCountMissing: 'not_applicable', countScope: '63 full-text publications informed the voting',
    finding: 'The panel agreed that regular sleep timing is important for health and for performance, and that when sleep is too short during the week, catch-up sleep on weekends may be beneficial.',
    limitation: 'A consensus judgement, not a pooled effect; it gives no regularity target for an individual teenager.',
  }),
  source('E215', {
    authors: 'Phillips, Clerx, O’Brien, Sano, Barger, Picard, Lockley, Klerman & Czeisler', year: 2017,
    title: 'Irregular sleep/wake patterns are associated with poorer academic performance and delayed circadian and sleep/wake timing',
    url: 'https://pubmed.ncbi.nlm.nih.gov/28607474/', pmid: '28607474', doi: '10.1038/s41598-017-03171-4',
    kind: 'observational', design: 'Observational study: 30 days of sleep diaries, with melatonin timing and light exposure measured in the most and least regular fifths',
    population: 'Undergraduate students in the United States.',
    studyCount: 1, studyCountMissing: null, participantCount: 61, participantCountMissing: null,
    countScope: 'one study, 61 undergraduates (circadian timing measured only in the most and least regular groups)',
    finding: 'Irregular sleepers had a later evening melatonin rise (00:08 vs 21:32) and less strongly patterned light exposure than regular sleepers; sleep regularity correlated with academic performance (r = 0.37). A model suggested the different light patterns explained most of the timing difference.',
    limitation: 'Correlational, college students, one month; it can’t show that changing regularity changes grades or sport.',
  }),
  source('E216', {
    authors: 'American Academy of Pediatrics, Adolescent Sleep Working Group, Committee on Adolescence and Council on School Health', year: 2014,
    title: 'School start times for adolescents', url: 'https://pubmed.ncbi.nlm.nih.gov/25156998/', pmid: '25156998', doi: '10.1542/peds.2014-1697',
    kind: 'guidance', design: 'Policy statement',
    population: 'Middle and high school students in the United States.',
    finding: 'Puberty-related changes in sleep, lifestyle and academic demands all make it harder for teenagers to get enough sleep; school start times before 8:30 am are named a key changeable contributor; the AAP urges start times that allow 8.5–9.5 hours of sleep.',
    limitation: 'A policy statement for school systems in one country; it describes a structural problem, not what one student can fix alone.',
  }),
  source('E217', {
    authors: 'Sargent, Lastella, Halson & Roach', year: 2014, title: 'The impact of training schedules on the sleep and fatigue of elite athletes',
    url: 'https://pubmed.ncbi.nlm.nih.gov/25222347/', pmid: '25222347', doi: '10.3109/07420528.2014.957306',
    kind: 'observational', design: 'Observational study: wrist activity monitors and sleep/training diaries for 2 weeks of normal training',
    population: 'Nationally ranked Australian athletes from seven sports.',
    studyCount: 1, studyCountMissing: null, participantCount: 70, participantCountMissing: null, countScope: 'one study, 70 athletes',
    finding: 'On average the athletes spent 08:18 h in bed but obtained 06:30 h of sleep a night. Nights before training days had less time in bed, earlier sleep and wake times and less sleep than nights before rest days; shorter sleep went with more fatigue before training. The authors concluded that early morning starts reduce sleep and suggested daytime naps and good evening routines when early starts can’t be avoided.',
    limitation: 'Elite athletes, mostly adults, two weeks, observational; it shows the schedule shaped sleep in this group, not how much it matters for a given teenager.',
  }),
  source('E218', {
    authors: 'Mann, Bryant, Johnstone, Ivey & Sayers', year: 2016, title: 'Effect of physical and academic stress on illness and injury in division 1 college football players',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26049791/', pmid: '26049791', doi: '10.1519/JSC.0000000000001055',
    kind: 'observational', design: 'Observational season-long study, weekly injury restrictions, hierarchical logistic regression',
    population: 'Players on one US division I college football team.',
    studyCount: 1, studyCountMissing: null, participantCount: 101, participantCountMissing: null, countScope: 'one team, 101 players',
    finding: 'Injury restrictions were most likely in preseason camp; in weeks with scheduled exams they were nearly twice as likely as in regular-season weeks without exams (odds ratio 1.78).',
    limitation: 'One team, one sport, adult men, observational; exam weeks differ from other weeks in more than stress.',
  }),
  source('E219', {
    authors: 'Mesas, Núñez de Arenas-Arroyo, Martinez-Vizcaino, Garrido-Miguel, Fernández-Rodríguez, Bizzozero-Peroni & Torres-Costoso', year: 2023,
    title: 'Is daytime napping an effective strategy to improve sport-related cognitive and physical performance and reduce fatigue? A systematic review and meta-analysis of randomised controlled trials',
    url: 'https://pubmed.ncbi.nlm.nih.gov/36690376/', pmid: '36690376', doi: '10.1136/bjsports-2022-106355',
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis of randomised controlled trials',
    population: 'Male trained athletes and physically active adults aged 18–35.',
    studyCount: 22, studyCountMissing: null, participantCount: 291, participantCountMissing: null,
    countScope: '22 trials, 291 male participants (164 trained athletes, 127 physically active adults)',
    finding: 'Naps taken between 12:30 and 16:50 (most often 14:00) improved cognitive and physical performance and reduced felt fatigue after a normal night and after a short night; benefits were larger with naps of 30 to under 60 minutes and when more than 1 hour passed between waking and the test.',
    limitation: 'Men only, adults, lab tests rather than games, high variation between trials; no women or teenagers.',
  }),
  source('E220', {
    authors: 'Tamaki, Bang, Watanabe & Sasaki', year: 2016, title: 'Night watch in one brain hemisphere during sleep associated with the first-night effect in humans',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27112296/', pmid: '27112296', doi: '10.1016/j.cub.2016.02.063',
    kind: 'experiment', design: 'Laboratory experiments with polysomnography and brain imaging over repeated sleep sessions',
    population: 'Young healthy volunteers.',
    studyCount: 1, studyCountMissing: null, participantCountMissing: 'not_extracted', countScope: 'one paper with three small experiments; group sizes not extracted',
    finding: 'On the first night in a new place, one brain hemisphere slept less deeply and reacted more to unusual sounds, and the size of this difference went with how long people took to fall asleep; the difference was not seen in later sessions.',
    limitation: 'Small lab groups of young adults in a sleep lab, not athletes in hotels.',
  }),
  source('E221', {
    authors: 'Janse van Rensburg, Jansen van Rensburg, Fowler et al.', year: 2021, title: 'Managing travel fatigue and jet lag in athletes: a review and consensus statement',
    url: 'https://pubmed.ncbi.nlm.nih.gov/34263388/', pmid: '34263388', doi: '10.1007/s40279-021-01502-0',
    kind: 'guidance', design: 'Narrative review and expert consensus',
    population: 'Athletes who travel; panel of 26 researchers and clinicians.',
    finding: 'Travel fatigue and jet lag are widely agreed to matter for athletes, but evidence on the best management is lacking, which limits how strong recommendations can be; the panel set out principles and travel toolboxes for before, during and after the flight.',
    limitation: 'Consensus with limited evidence behind it; mostly adult elite athletes.',
  }),
  source('E222', {
    authors: 'Meeusen, Duclos, Foster, Fry, Gleeson, Nieman, Raglin, Rietjens, Steinacker & Urhausen', year: 2013,
    title: 'Prevention, diagnosis, and treatment of the overtraining syndrome: joint consensus statement of the European College of Sport Science and the American College of Sports Medicine',
    url: 'https://pubmed.ncbi.nlm.nih.gov/23247672/', pmid: '23247672', doi: '10.1249/MSS.0b013e318279a10a',
    kind: 'guidance', design: 'Joint consensus statement',
    population: 'Athletes.',
    finding: 'Successful training needs overload but must avoid excessive overload combined with too little recovery; a short-term dip that is followed by recovery can lead to improved performance, while not respecting the balance can lead to longer-lasting problems; no single marker reliably detects overtraining.',
    limitation: 'Consensus on mostly adult research; it doesn’t set a number of rest days for teenagers.',
  }),
  source('E223', {
    authors: 'Kellmann, Bertollo, Bosquet, Brink, Coutts, Duffield, Erlacher, Halson, Hecksteden, Heidari, Kallus, Meeusen, Mujika, Robazza, Skorski, Venter & Beckmann', year: 2018,
    title: 'Recovery and performance in sport: consensus statement',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29345524/', pmid: '29345524', doi: '10.1123/ijspp.2017-0759',
    kind: 'guidance', design: 'Expert consensus statement from an international symposium',
    population: 'Athletes.',
    finding: 'A balance between stress (training and competition load and other life demands) and recovery is essential for lasting performance; responses to training and to recovery strategies vary between and within athletes; recovery covers physiological and psychological strategies.',
    limitation: 'Consensus, not a measured effect; it doesn’t rank recovery activities.',
  }),
  source('E224', {
    authors: 'Flann, LaStayo, McClain, Hazel & Lindstedt', year: 2011, title: 'Muscle damage and muscle remodeling: no pain, no gain?',
    url: 'https://pubmed.ncbi.nlm.nih.gov/21270317/', pmid: '21270317', doi: '10.1242/jeb.050112',
    kind: 'trial', design: 'Controlled training study, two groups with equal total work over 8 weeks of eccentric cycling',
    population: 'Adult volunteers (a gradually pre-trained group and a group given an initial damaging session).',
    studyCount: 1, studyCountMissing: null, participantCountMissing: 'not_reported', countScope: 'one study; the abstract doesn’t give the number of people',
    finding: 'The group that started with a damaging session had more than five times higher creatine kinase and more initial soreness, yet gains in muscle size and strength were the same in both groups (strength +25 % and +26 %).',
    limitation: 'A small lab study of one kind of exercise in adults; it doesn’t test sport performance or teenagers.',
  }),
  source('E225', {
    authors: 'Cheung, Hume & Maxwell', year: 2003, title: 'Delayed onset muscle soreness: treatment strategies and performance factors',
    url: 'https://pubmed.ncbi.nlm.nih.gov/12617692/', pmid: '12617692', doi: '10.2165/00007256-200333020-00005',
    kind: 'review', design: 'Narrative review',
    population: 'Athletes and exercisers in soreness research.',
    studyCountMissing: 'not_reported', countScope: 'narrative review; number of studies not given',
    finding: 'Delayed soreness is most common at the start of a season and with unfamiliar activities, especially eccentric (lowering) work; it can reduce range of motion and force for a while; the review suggests easing intensity and duration for 1–2 days after a very sore-making session and introducing new eccentric work progressively over 1 or 2 weeks.',
    limitation: 'An older narrative review, not a pooled analysis; mechanisms are still uncertain.',
  }),
);

claims.push(
  claim('sleep-regularity-consensus', {
    sourceIDs: ['E214'], evidenceClass: 'guidance',
    statement: 'A National Sleep Foundation expert panel, informed by 63 publications, agreed that regular sleep timing matters for health and performance, and that weekend catch-up sleep may help when weeknight sleep is too short.',
    population: 'Published research across ages.',
    limitations: ['Consensus judgement, not a pooled effect', 'No individual regularity target'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('irregular-sleep-students', {
    sourceIDs: ['E215'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In 61 undergraduates tracked for 30 days, the most irregular sleepers had a body clock running later than the most regular sleepers, and more regular sleep went with better grades (r = 0.37).',
    population: '61 US undergraduates.',
    limitations: ['Correlational', 'College students, one month', 'Doesn’t show that changing regularity changes results'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction'],
  }),
  claim('school-start-times', {
    sourceIDs: ['E216'], evidenceClass: 'guidance',
    statement: 'The American Academy of Pediatrics names early school start times as a key changeable cause of short sleep in teenagers, alongside puberty-related sleep changes, lifestyle and academic demands.',
    population: 'US middle and high school students.',
    limitations: ['A policy statement for school systems', 'One country'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('training-schedule-sleep', {
    sourceIDs: ['E217'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In 70 nationally ranked athletes followed for 2 weeks, nights before training days gave less sleep than nights before rest days, early starts cut sleep, and shorter sleep went with more fatigue before training.',
    population: '70 nationally ranked Australian athletes from seven sports.',
    limitations: ['Observational, two weeks', 'Elite and mostly adult'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('exam-weeks-injury', {
    sourceIDs: ['E218'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'On one college football team of 101 players, injury restrictions were nearly twice as likely in exam weeks as in regular-season weeks without exams.',
    population: '101 US division I college football players.',
    limitations: ['One team and sport', 'Observational', 'Exam weeks differ in more than stress'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction'],
  }),
  claim('napping-performance', {
    sourceIDs: ['E219'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Across 22 randomised trials in 291 men aged 18–35, a daytime nap improved cognitive and physical test performance and reduced felt fatigue; benefits were larger with naps of 30 to under 60 minutes and when more than 1 hour passed before testing.',
    population: '291 male trained athletes and physically active adults.',
    limitations: ['Men only, adults', 'Lab tests, not games', 'Large differences between trials'],
    forbiddenInterpretations: ['no_youth_dose', 'no_personal_prediction'],
  }),
  claim('first-night-effect', {
    sourceIDs: ['E220'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In small sleep-lab experiments with young adults, one half of the brain stayed more watchful on the first night in a new place, which went with taking longer to fall asleep; it was gone in later sessions.',
    population: 'Young healthy adult volunteers.',
    limitations: ['Small groups', 'Sleep lab, not hotels or athletes'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('travel-consensus', {
    sourceIDs: ['E221'], evidenceClass: 'guidance',
    statement: 'A panel of 26 experts agreed that travel fatigue and jet lag matter for athletes but that evidence on how best to manage them is lacking; they set out principles for before, during and after travel.',
    population: 'Athletes who travel.',
    limitations: ['Limited evidence behind the recommendations', 'Mostly adult elite athletes'],
  }),
  claim('overload-needs-recovery', {
    sourceIDs: ['E222'], evidenceClass: 'guidance',
    statement: 'European and American sports-science bodies agree that training needs overload combined with enough recovery; a short dip followed by recovery can end in better performance, while too much load with too little recovery can lead to longer-lasting problems.',
    population: 'Athletes.',
    limitations: ['Consensus on mostly adult research', 'No rest-day number for teenagers'],
  }),
  claim('recovery-balance', {
    sourceIDs: ['E223'], evidenceClass: 'guidance',
    statement: 'An international consensus says lasting performance needs a balance between stress, including training, competition and other life demands, and recovery, which covers physiological and psychological strategies; responses vary between and within athletes.',
    population: 'Athletes.',
    limitations: ['Consensus, not a measured effect', 'Doesn’t rank recovery activities'],
  }),
  claim('damage-not-needed', {
    sourceIDs: ['E224'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In a lab training study, a group that started with a muscle-damaging session had more soreness and more than five times the damage marker, yet gained the same muscle size and strength as a group eased in without damage (strength +26 % and +25 %).',
    population: 'Adult volunteers in eccentric cycling training.',
    limitations: ['Small lab study, one kind of exercise', 'Adults; number of participants not in the abstract'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('doms-review', {
    sourceIDs: ['E225'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'A review describes delayed soreness as most common at the start of a season and after unfamiliar or lowering-heavy exercise; it can briefly reduce range of motion and force, and the authors suggest easing off for 1–2 days after a very sore-making session and adding new eccentric work over 1 or 2 weeks.',
    population: 'Athletes and exercisers in soreness research.',
    limitations: ['Older narrative review', 'Mechanisms uncertain'],
  }),
);

visuals.push(
  {
    id: 'athle.visual.evening-three-boxes', evidenceClass: 'concept', chartType: 'columns',
    title: 'Sorting an evening',
    caption: 'A teaching map: what you can change, what needs a conversation, what is out of your hands this season.',
    altText: 'Three columns. You can change: when screens and homework stop, packing kit earlier. Needs a conversation: late practice clashing with homework, a shared room, family plans. Out of your hands for now: school start time, an away game far from home.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'You can change', items: ['When screens and homework stop', 'Packing kit earlier', 'A calm last half of the evening'] },
      { title: 'Needs a conversation', items: ['Late practice and homework clashing', 'A shared room', 'Family plans on school nights'] },
      { title: 'Out of your hands for now', items: ['School start time', 'An away game far from home'] },
    ],
  },
  {
    id: 'athle.visual.travel-pack-ask', evidenceClass: 'concept', chartType: 'columns',
    title: 'Before an away trip',
    caption: 'A planning example: things to pack, ask and do; none of it guarantees a good night.',
    altText: 'Three columns. Pack: eye mask, earplugs, your own pillow or pillowcase, something familiar for the evening. Ask before: who you share a room with, lights-out time, when the first meal is. On arrival: daylight and movement, your usual wind-down, a quiet word if the room is a problem.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Pack', items: ['Eye mask and earplugs', 'Your own pillowcase', 'Something familiar for the evening'] },
      { title: 'Ask before', items: ['Who shares your room', 'Lights-out time', 'When the first meal is'] },
      { title: 'On arrival', items: ['Daylight and easy movement', 'Your usual wind-down', 'Speak up if the room is a problem'] },
    ],
  },
  {
    id: 'athle.visual.rest-decision', evidenceClass: 'concept', chartType: 'flow',
    title: 'Judging a rest day without guilt',
    caption: 'A reasoning framework, a teaching model: three questions about the plan, none about your character.',
    altText: 'Three steps. What load came before? What is coming next? What do my body and my check-in say? Then decide: easy, rest, or train as planned.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'What came before', text: 'Practice, games, school, a short night' },
      { title: 'What comes next', text: 'A game, a test, a hard session' },
      { title: 'What your body says', text: 'Check-in answers, soreness, pain' },
    ],
  },
  {
    id: 'athle.visual.soreness-or-pain', evidenceClass: 'concept', chartType: 'columns',
    title: 'Soreness or pain',
    caption: 'A teaching map, not a diagnosis: when in doubt, treat it as pain and get it checked.',
    altText: 'Two columns. Usual soreness: dull, in the muscle, often on both sides, eases as you warm up. Pain to get checked: sharp, in a joint or one spot, worse as you move, swelling, or it changes how you move.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Usual soreness', items: ['Dull ache in the muscle', 'Often on both sides', 'Eases as you warm up'] },
      { title: 'Pain: stop and get it checked', items: ['Sharp, or in a joint or one spot', 'Worse as you move', 'Swelling, or it changes how you move'] },
    ],
  },
);

const sleepSchedule = {
  id: 'sr-school-stress', revision: 2, replaces: 'sr-school-stress', title: 'Your sleep schedule: what you can change and what needs help', subcategory: 'sleep', minutes: 7,
  stage: 'apply', age: all, concepts: ['sleep.your-sleep-schedule'],
  tags: ['sleep', 'school', 'schedule', 'stress'], related: ['sr-how-much', 'sr-consistency', 'sr-night-before'],
  changeSummary: 'Rewritten around the real limits on a teenager’s evening (school start, late practice, family, travel) and which of them need a conversation. Keeps “school stress and training stress add up”, now with a study and its limits; the exam-week line now says how ATHLE really learns about one.',
  blocks: [
    opening('A lot of sleep advice assumes you control your own evening. Most athletes don’t, at least not all of it. School starts when it starts, practice ends when it ends, and family life has its own clock.'),
    explain('Three kinds of limits', 'Some parts of an evening are yours: when screens and homework stop, whether your bag is packed before dinner, how the last part of the night feels. Some parts need a conversation: a late practice that keeps colliding with homework, a shared room, a weekly family plan. And some are out of your hands for now: the school bell, an away game hours from home. Sorting them stops you blaming yourself for things discipline can’t fix, and points your effort at the parts it can.'),
    visual('evening-three-boxes'),
    evidence('Early school starts are a known problem', 'The American Academy of Pediatrics calls short sleep in teenagers a public health issue. It names puberty-related changes in sleep timing, lifestyle and schoolwork as causes, and singles out school starting before 8:30 am as a key one that schools can change. It urges schools to start late enough to allow 8.5–9.5 hours of sleep. This is a policy statement for US school systems: it describes a structure, not a test you pass or fail.',
      ['school-start-times'], { cls: 'guidance', simple: 'Paediatricians see early school starts as a cause of short teenage sleep, not a personal failing.' }),
    evidence('Training times shape sleep too', 'A study followed 70 nationally ranked athletes from seven sports for 2 weeks with wrist monitors and diaries. Nights before training days gave less sleep than nights before rest days, early sessions cut sleep, and shorter sleep went with feeling more tired before training. They were elite and mostly adult athletes, observed rather than tested, so it shows a pattern in them, not a rule for you.',
      ['training-schedule-sleep'], { simple: 'When training starts early, sleep usually gets shorter. That is the schedule, not weakness.' }),
    explain('School stress counts as load', 'An exam, a fallout with friends, worries at home: they can disturb sleep and make the same session feel harder. That isn’t weakness. Your body doesn’t keep separate accounts for school and sport, so a heavy school week is a reason to look at training too.'),
    evidence('What exam weeks looked like on one team', 'On one US college football team of 101 players, injury restrictions were most likely in preseason camp, and in exam weeks they were nearly twice as likely as in regular-season weeks without exams. It was one team, adult men, and observational: exam weeks also change sleep, routines and more, so it can’t say stress itself caused anything.',
      ['exam-weeks-injury'], { simple: 'On one team, exam weeks went with more injuries. It is a pattern worth respecting, not a prediction.' }),
    rule('How ATHLE hears about a busy week', 'On Sunday evening ATHLE can ask whether next week looks normal or busy with exams; you can also tell it any time. A busy week gets fewer, shorter gym sessions, and its short nights aren’t counted as your usual. Days you can’t train go in Edit week. Nothing is lost by training less in a week like that.'),
    example('Theo’s Tuesdays (a made-up example)', 'Theo, 16, has practice until late on Tuesdays and Thursdays, then a long bus ride and homework. He tried “just going to bed earlier” and lay awake. He sorted his week instead: homework he can start at lunch, a bag packed the night before, and one thing to raise. He asked his coach whether the late session could end a little sooner before school tests, and told ATHLE about his exam week. Not everything changed, but the part that was his to change did.'),
    scenario([
      node('a', 'Your practice ends late twice a week and you’re regularly up past midnight with homework. What first?', [
        ['Sort the evening: what you can move yourself, and what needs a word with a coach, teacher or parent.', 'best', 'It separates the fixable parts from the ones that need someone else, so you don’t carry all of it alone.'],
        ['Cut sleep further and catch up at the weekend.', 'more_info', 'A weekend lie-in can help a bit after short weeknights, but it doesn’t fix a clash that repeats every week.'],
        ['Decide you just lack discipline.', 'more_info', 'A structural clash isn’t a character problem. Blaming yourself changes nothing about the timetable.'],
      ], 'b'),
      node('b', 'Next week is full of exams. What fits?', [
        ['Tell ATHLE it’s a busy week and let the gym sessions shrink.', 'best', 'Less training in a heavy school week is a sensible trade, not lost ground.'],
        ['Keep every session exactly as planned to prove you’re committed.', 'reasonable', 'If you feel good it can work, but the week’s total load is higher than the plan knows. Watch your check-ins.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('If stress, worry or low mood keeps you awake most nights or makes school and training hard, talk to a parent, a school counsellor or a doctor. That is real support, not more effort.', 'support'),
    retrieve('Which part of a late-practice evening can you influence yourself, and which part needs support from someone else?', 'You can often move small things: packing earlier, when screens and homework stop, a calmer last stretch. A repeating clash with school or training times needs a conversation with a coach, teacher or parent.',
      'Short sleep always means you didn’t try hard enough.'),
    reflect('What is one limit on your evenings that isn’t yours to fix alone, and who could you mention it to?'),
    closing('Change what is yours to change. Ask about the rest.'),
  ],
};

const regularity = {
  id: 'sr-consistency', revision: 2, replaces: 'sr-consistency', title: 'Sleep regularity: a pattern, not a streak', subcategory: 'sleep', minutes: 6,
  stage: 'understand', age: all, concepts: ['sleep.sleep-regularity'],
  tags: ['sleep', 'routine', 'body clock'], related: ['sr-how-much', 'sr-school-stress', 'sr-routine'],
  changeSummary: 'Rewritten: regularity is looked at across nights, never as a perfect-bedtime streak. Keeps “similar times help” and “morning daylight helps set your clock”; corrects the old “you can’t bank sleep at the weekend” line, since a recent consensus says weekend catch-up may help after short weeknights.',
  blocks: [
    opening('Going to bed at roughly the same time most nights helps many people sleep better. That doesn’t mean a perfect bedtime every night, or that one late night breaks anything.'),
    explain('Why the pattern matters', 'Your body clock uses repeated signals, light above all, to guess when night is coming. When bedtimes and wake times jump around, especially between school nights and weekends, the clock gets mixed signals and tends to drift later. Then Monday morning feels like waking up in a different time zone. A steadier pattern gives the clock clearer signals; morning daylight is one of the strongest.'),
    evidence('What sleep experts agree on', 'A National Sleep Foundation panel, working from 63 publications, agreed that regular sleep timing matters for health and performance. It also agreed that when weeknight sleep is too short, catching up at the weekend may be beneficial. It is a consensus judgement, not a measured effect for one person.',
      ['sleep-regularity-consensus'], { cls: 'guidance', simple: 'Regular timing matters. A weekend lie-in after a short week can help too.' }),
    evidence('What irregular sleep looked like in students', 'In 61 undergraduates tracked with sleep diaries for 30 days, the most irregular sleepers had body clocks running later than the most regular ones, and their days had less clearly patterned light. More regular sleep went with better grades (r = 0.37). It was a correlation in college students over one month, so it can’t show that changing your pattern changes your results.',
      ['irregular-sleep-students'], { simple: 'Irregular sleepers had later body clocks. That is a link, not proof.' }),
    explain('Look across a week, not one night', 'A pattern is something you see over several nights. A late game, a birthday or an exam week will move it, and that is normal. The useful question isn’t “did I hit my bedtime?” but “is my week roughly steady, and is the gap between weekdays and weekends big enough to make Mondays hard?” If it is, a smaller weekend shift, say a wake-up a little closer to your school one plus daylight soon after, is often easier than a strict rule.'),
    rule('What the twin shows', 'If your phone or watch shares sleep, the twin can tell you when you usually fall asleep and how steady that is, as a clock time in your own words. It isn’t a score, there is no bedtime streak, and a late night never counts against you.'),
    example('Ana’s Mondays (a made-up example)', 'Ana, 15, went to bed around her usual time on school nights and very late at weekends, then slept until lunchtime. Mondays felt heavy. She didn’t try to match every night. She kept the late Saturday when it mattered to her, got up a little earlier on Sunday and walked the dog in the morning light. Over a few weeks, Mondays felt less like jet lag. Her pattern still wasn’t perfect; it was steadier.'),
    scenario([
      node('a', 'Your school-night bedtime is steady, but at weekends you stay up very late and sleep until noon. What is a sensible first step?', [
        ['Shrink the weekend shift a little, with morning daylight on Sunday.', 'best', 'A smaller gap gives your body clock clearer signals without banning weekends.'],
        ['Make weekend nights exactly match school nights from now on.', 'reasonable', 'It would be regular, but a rule this strict is hard to keep and can make one late night feel like a failure.'],
        ['Ignore it; regularity doesn’t matter if total sleep is fine.', 'more_info', 'Experts agree timing matters too, so a big weekly swing is worth looking at.'],
      ], 'b'),
      node('b', 'Exam week has pushed your bedtime around every night. What now?', [
        ['Accept a messier week and return to your usual pattern afterwards.', 'best', 'A pattern is judged over weeks. A hard week is allowed to look different.'],
        ['Treat every late night as a broken streak.', 'more_info', 'There is no streak to break. Counting it that way usually adds stress, not sleep.'],
      ]),
    ]),
    safety('If you can’t fall asleep until very late on most nights even when you try, or you’re very sleepy in the day, mention it to a parent or doctor. Some teenagers have a body clock problem that deserves proper help.', 'support'),
    retrieve('How might an exam week change what a realistic sleep pattern looks like?', 'Bedtimes may move and some nights may be short. A realistic aim is a roughly steady pattern across most weeks, then returning to it once the busy week ends.',
      'One late night ruins your sleep pattern.'),
    reflect('Which part of your week has the biggest gap between bedtimes, and is it worth shrinking a little?'),
    closing('Steady most of the time is enough. Your sleep isn’t a streak.'),
  ],
};

const naps = {
  id: 'sr-naps', revision: 2, replaces: 'sr-naps', title: 'Naps: when they help and what they cost', subcategory: 'sleep', minutes: 6,
  stage: 'compare', age: all, concepts: ['sleep.naps-and-context'],
  tags: ['sleep', 'naps', 'tournament'], related: ['sr-how-much', 'sr-consistency', 'sr-after-games'],
  changeSummary: 'Rewritten without a universal nap length: what the research tested (adults, lab tests), the trade-off of a late or long nap, and grogginess on waking. Keeps “naps don’t replace nights”; drops the fixed “20–30 minutes” rule, which the newer review doesn’t support as a single answer.',
  blocks: [
    opening('A nap can help after a short night or on a long tournament day. It can also leave you groggy or make the next night harder. Which one you get depends on when, how long and who you are.'),
    explain('Two trade-offs', 'Waking from a nap often brings a groggy spell before you feel sharp again, and the deeper the nap, the longer it can last. So a nap right before a game or a test can backfire. The other trade-off is the night: a late or long nap takes away some of the sleepiness that helps you fall asleep at bedtime. If evenings are when you struggle to fall asleep, an earlier or shorter nap, or none, may suit you better.'),
    evidence('What nap studies found', 'A review of 22 randomised trials in 291 men aged 18–35, trained athletes and active adults, found that a daytime nap improved test performance and reduced felt fatigue, after a normal night and after a short one. Benefits were larger with naps of 30 to under 60 minutes and when more than 1 hour passed between waking and the test. Naps in these trials were in the early to mid afternoon. These were lab tests in adult men, not teenage girls or boys in real games, and the trials differed a lot.',
      ['napping-performance'], { simple: 'In adult men, afternoon naps helped performance tests, especially with time to wake up properly first.' }),
    explain('Your own answer', 'There isn’t one right nap for everyone. Notice how you feel an hour after waking and how that night goes. If a nap leaves you sharp and you still fall asleep fine, it works for you. If it costs you the evening, try it earlier, shorter, or skip it. A nap helps on top of nights; it doesn’t replace them.'),
    example('Priya’s afternoons (a made-up example)', 'Priya, 16, napped for two hours after school, felt foggy at practice and couldn’t sleep until midnight. On tournament Saturdays, though, a nap between games helped. She kept naps for those days, set an alarm, and left time to wake up properly before warming up. On school days she went outside after class instead. The difference wasn’t a magic number; it was fitting the nap to the day.'),
    scenario([
      node('a', 'You slept badly and have an evening game. You have a free hour at lunch. What fits?', [
        ['A nap early in the afternoon, with plenty of time to wake up before the warm-up.', 'best', 'It gives the nap a chance to help and leaves time for grogginess to pass.'],
        ['A long nap ending right before you leave for the game.', 'more_info', 'You might arrive groggy. Waking needs time before you perform.'],
        ['No nap; push through.', 'reasonable', 'Fine if naps don’t suit you. Rest still counts, even without sleep.'],
      ], 'b'),
      node('b', 'You often nap late in the afternoon and then lie awake at night. What do you try?', [
        ['Nap earlier or shorter for a week and see how the nights go.', 'best', 'A small experiment shows how your body responds.'],
        ['Keep napping late; sleep is sleep.', 'more_info', 'A late nap can take away the sleepiness you need at bedtime.'],
      ]),
    ]),
    safety('Needing a nap most days even after normal nights, or falling asleep without meaning to, is worth talking to a doctor about.', 'support'),
    retrieve('What trade-off might a late afternoon nap create for someone?', 'It can make it harder to fall asleep at night, because it uses up some of the sleepiness that builds through the day; waking from it can also leave a groggy spell.',
      'There is one perfect nap length that works for everyone.'),
    reflect('When does a nap actually help you, and when does it cost you the night?'),
    closing('A nap is a tool for some days. Fit it to the day.'),
  ],
};

const travel = {
  id: 'sr-travel', revision: 2, replaces: 'sr-travel', title: 'Away trips and strange rooms', subcategory: 'sleep', minutes: 6,
  stage: 'apply', age: all, concepts: ['sleep.travel-and-unfamiliar-rooms'],
  tags: ['sleep', 'travel', 'away games'], related: ['sr-night-before', 'sr-consistency', 'sr-after-games'],
  changeSummary: 'Rewritten around what you can pack, ask and do, and what you can’t control (shared rooms, team schedules). Keeps “bring your routine” and “morning daylight helps a new time zone”; adds the first-night effect and the limits of travel advice.',
  blocks: [
    opening('A hotel room, a teammate’s snoring, a bus that arrives late: away trips rarely give you the night you’d have at home. Some of that you can plan for. Some you can’t, and that is fine.'),
    explain('Why the first night is often lighter', 'Many people sleep worse on the first night somewhere new. It isn’t nerves alone; the brain stays a bit more watchful in unfamiliar surroundings. It usually settles by the second night. Knowing that makes a restless first night less alarming.'),
    evidence('The first-night effect', 'In small sleep-lab experiments with young adults, one half of the brain stayed more watchful on the first night in a new place and reacted more to unusual sounds; the more lopsided it was, the longer people took to fall asleep. It was gone in later sessions. These were lab nights, not team hotels, so it explains a common experience rather than predicting your trip.',
      ['first-night-effect'], { simple: 'A lighter first night in a new place is common and usually passes.' }),
    visual('travel-pack-ask'),
    explain('What is yours, and what isn’t', 'You can pack familiar things: an eye mask, earplugs, your own pillowcase, the book you read at home. You can ask beforehand who you share with, when lights go out and when breakfast is. You can keep a short version of your wind-down. You usually can’t choose the bus time, the room or your roommate’s habits. If the room really doesn’t work, telling a coach or chaperone quietly is reasonable, not a fuss.'),
    evidence('Time zones and long journeys', 'A panel of 26 experts agreed that travel fatigue and jet lag matter for athletes, but that the evidence on how best to manage them is thin, which limits how firm any advice can be. They set out principles for before, during and after travel, built on how the body clock responds to time cues such as light. Most of it comes from adult elite sport.',
      ['travel-consensus'], { cls: 'guidance', simple: 'Experts agree travel matters, but nobody has a proven formula.' }),
    explain('Crossing time zones', 'If you travel across time zones, daylight at the new place, meals at local times and a local bedtime help your body clock catch up. It takes a few days, and the plan your team follows may decide most of it.'),
    example('Ella’s tournament (a made-up example)', 'Ella, 16, shares a room with two teammates at a three-day tournament. Before the trip she packed earplugs, an eye mask and her own pillowcase, and asked the coach about lights-out. The first night she slept lightly and woke at every door in the corridor. Instead of panicking she kept her short wind-down, and the second night was better. She played the first game a little flat and the rest well.'),
    scenario([
      node('a', 'Your roommate wants to watch videos late, and lights-out isn’t enforced. What helps most?', [
        ['Agree a time with your roommate, and if that fails, mention it quietly to a coach or chaperone.', 'best', 'It solves the problem without a fight and uses the adults who are there to help.'],
        ['Say nothing and lie awake annoyed.', 'more_info', 'It keeps the problem and adds the annoyance. A short conversation is usually easier than you expect.'],
        ['Earplugs and an eye mask and let it go.', 'reasonable', 'A fair fix if it works for you. If it doesn’t, it’s still fine to ask.'],
      ], 'b'),
      node('b', 'The first night was restless. What do you tell yourself?', [
        ['A light first night in a new place is common; tell your check-in and follow the plan.', 'best', 'It treats the night as information, not a verdict.'],
        ['The weekend is ruined.', 'more_info', 'One night rarely decides anything, and the second night is often better.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('What can you pack or ask about before an away trip?', 'Pack familiar things that help you sleep (eye mask, earplugs, pillowcase, an evening routine). Ask who you share with, when lights-out is and when the first meal is.',
      'If the first night is bad, the whole trip will be.'),
    reflect('What is one thing from your home routine you could take on your next trip?'),
    closing('Pack what you can, ask what you need, and let the first night be the first night.'),
  ],
};

const restDays = {
  id: 'rest-days', revision: 2, replaces: 'rest-days', title: 'Rest days are training decisions', subcategory: 'sleep', minutes: 6,
  stage: 'understand', age: all, concepts: ['sleep.rest-days-are-training-decisions'],
  tags: ['recovery', 'rest', 'planning'], related: ['overtraining', 'bs-recovery-strain', 'sr-school-stress'],
  changeSummary: 'Rewritten: rest as part of the plan and judged by the plan, never by guilt. Keeps “rest is when training turns into progress”, “easy means easy” and “breaks from your sport”; the old fixed “one full rest day every week” rule is now framed as a planning choice, since the cited consensus doesn’t set a number.',
  blocks: [
    opening('A day with less training can feel like falling behind. It usually isn’t. Rest is one of the decisions that makes the rest of the week work.'),
    explain('Where progress happens', 'Training is a stress. The body adapts to it in the hours and days after, when it gets the chance: muscles, tendons, the nervous system and your energy all need that time. A plan that only adds work and never makes room for recovery stops working. So a rest day or an easy day isn’t a gap in training. It is part of it.'),
    evidence('What sports scientists agree on', 'A joint statement from the European College of Sport Science and the American College of Sports Medicine says training needs overload combined with enough recovery. A short dip followed by recovery can end in better performance; too much load with too little recovery can lead to longer-lasting problems. It is consensus from mostly adult research, and it doesn’t set a number of rest days for teenagers.',
      ['overload-needs-recovery'], { cls: 'guidance', simple: 'Training works when hard work and recovery come together.' }),
    evidence('Rest days and sleep', 'In 70 nationally ranked athletes followed for 2 weeks, nights before rest days gave more sleep than nights before training days, and shorter sleep went with more fatigue before training. That was elite, mostly adult athletes, observed rather than tested.',
      ['training-schedule-sleep'], { simple: 'In one study, athletes slept more before rest days.' }),
    visual('rest-decision'),
    explain('Judge the decision, not yourself', 'A good rest decision answers three questions: what load came before (practice, games, school, a short night), what is coming next (a game, a test, a hard session), and what your body says. If those point to easing off, resting is the disciplined choice. Easy days should stay truly easy, and time away from your sport across the year also counts as part of a long career.'),
    rule('Rest never breaks anything in ATHLE', 'Planned rest doesn’t break your streak, and days you mark as sick or away pause it rather than end it. The plan builds the week around them; nothing needs to be made up.'),
    example('Ben’s arm (a made-up example)', 'Ben, 15, a pitcher, threw every day and felt lazy on any day he didn’t. His arm felt heavy by the end of each week. With his coach he planned one full rest day and an easy day after games. He felt guilty the first few times. A month later his arm felt fresher in games, and he could see the rest days as part of the plan rather than time off from it.'),
    scenario([
      node('a', 'You had a hard practice yesterday, a game tomorrow, and your check-in says tired. The plan suggests an easy day. What do you do?', [
        ['Take the easy day as planned.', 'best', 'It follows the load before, the game ahead and what your body says. That is a training decision.'],
        ['Add an extra hard session to prove you’re committed.', 'more_info', 'Commitment shows over months. Extra load the day before a game usually costs more than it builds.'],
        ['Skip everything and feel guilty about it.', 'reasonable', 'Resting fully is fine too. The guilt is the only part that doesn’t help.'],
      ], 'b'),
      node('b', 'A teammate says rest days are for people who don’t want it enough. What would you say?', [
        ['Rest is when training turns into progress; it’s planned, not skipped.', 'best', 'It moves the conversation from character to how training works.'],
        ['Nothing, and train every day so you don’t look weak.', 'more_info', 'That lets one comment decide your plan. Your body doesn’t care how it looks.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Feeling tired for weeks, performing worse despite rest, getting ill often or losing interest in your sport deserve a conversation with a coach, parent or doctor. More training is not the fix.', 'support'),
    retrieve('How can you judge a rest decision without using guilt?', 'Ask what load came before, what is coming next and what your body and check-in say. If they point to easing off, resting is the right training decision, whatever it feels like.',
      'A rest day means you lost a day of progress.'),
    reflect('What would make a rest day feel like part of your plan rather than a day off from it?'),
    closing('Rest is part of the plan. You don’t have to earn it.'),
  ],
};

const soreness = {
  id: 'ts-soreness', revision: 2, replaces: 'ts-soreness', title: 'Soreness isn’t the goal', subcategory: 'sleep', minutes: 6,
  stage: 'understand', age: all, concepts: ['sleep.soreness-is-not-the-objective'],
  tags: ['soreness', 'recovery', 'training'], related: ['rc-cold-water', 'rest-days', 'ts-more-less'],
  changeSummary: 'Rewritten with a study that compared training with and without early muscle damage and a review of delayed soreness. Keeps “soreness fades as you adapt”, “progress shows in performance” and the soreness-versus-pain signs, now as a map with the stop-and-get-checked rule.',
  blocks: [
    opening('Many athletes judge a session by how sore they are the next day. It feels logical: if it hurts, it must have worked. Soreness tells you something, but not that.'),
    explain('What soreness mostly tells you', 'The dull ache a day or two after training usually comes from doing something your muscles aren’t used to: a new exercise, more lowering under control, downhill running, the first weeks of a season. As you repeat it, soreness fades, even while you keep getting stronger. So soreness is mostly a sign of something new, not a measure of progress.'),
    evidence('Same gains, with and without the damage', 'In a lab training study, adults did 8 weeks of the same eccentric cycling. One group started with a hard, muscle-damaging session; the other was eased in over three weeks. The first group was more sore and had more than five times the muscle-damage marker, yet both gained the same muscle size and strength (strength +25 % and +26 %). It was a small study of one kind of exercise in adults, not sport performance in teenagers.',
      ['damage-not-needed'], { simple: 'Being very sore at the start didn’t add any extra gains.' }),
    evidence('When soreness shows up', 'A review of delayed soreness found it most common at the start of a season and after unfamiliar or lowering-heavy exercise. It can briefly reduce range of motion and force. The authors suggest easing off for 1–2 days after a very sore-making session and adding new lowering work gradually over 1 or 2 weeks. It is an older narrative review, so treat it as a sensible summary, not a measured effect.',
      ['doms-review'], { simple: 'Soreness mostly comes from new work, and building in gradually keeps it smaller.' }),
    explain('Better signs that training works', 'Look for things you can repeat: lifting a little more, the same session feeling easier, a skill holding up later in practice, finishing a game with more left. A session that leaves you barely sore can still be a good one. A session chosen to make you as sore as possible often leaves you flat for practice and games.'),
    visual('soreness-or-pain'),
    rule('Pain takes a different path', 'Soreness and pain aren’t the same. If something is sharp, sits in a joint or one spot, gets worse as you move, swells or changes how you move, stop and get it checked. In ATHLE, tell your check-in, or tap “Something hurts” in a workout; the plan keeps that area out until you say it’s fine again.'),
    example('Ella’s season (a made-up example)', 'Ella, 15, felt she hadn’t trained unless she could barely walk the next day. She kept adding new exercises to stay sore and kept arriving at practice heavy-legged. Her coach switched her to steady sessions she repeated and built on. She was sore less often, her lifts climbed, and she felt fresher in games. The soreness had been measuring novelty all along.'),
    scenario([
      node('a', 'You did the same leg session as last week and you’re barely sore. What does that tell you?', [
        ['Your body is getting used to it, which is normal; look at whether the work itself is improving.', 'best', 'Less soreness on a repeated session is expected. Progress shows in what you can do.'],
        ['The session didn’t work, so make it much harder next time.', 'more_info', 'Chasing soreness pushes you towards random, too-hard sessions that leave you flat for practice.'],
      ], 'b'),
      node('b', 'Your knee feels sharp on the stairs after training. What now?', [
        ['Stop loading it, tell your check-in and get it looked at.', 'best', 'Sharp or joint pain isn’t training soreness. Stop and get it checked.'],
        ['Train through it; soreness means it’s working.', 'unsafe', 'Sharp pain in a joint is a reason to stop, not a sign of progress.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Sharp pain, pain in a joint, swelling, or pain that gets worse as you move is not soreness. Stop and get it checked. Very severe muscle pain with weakness or dark urine after hard exercise needs a doctor the same day.', 'checkin'),
    retrieve('Does a session that leaves you barely sore necessarily fail to work?', 'No. Soreness mostly reflects new or unfamiliar work and fades with repetition. Progress shows in performance and in what you can repeat, not in how sore you are.',
      'If I’m not sore, the training didn’t work.'),
    reflect('What could you track instead of soreness to know whether your training is going well?'),
    closing('Judge training by what you can do, not by how much it hurts.'),
  ],
};

const switchingOff = {
  id: 'sr-downshift', revision: 2, replaces: 'sr-downshift', title: 'Switching off: time that isn’t training', subcategory: 'sleep', minutes: 6,
  stage: 'reflect', age: all, concepts: ['sleep.recovery-and-relationships'],
  tags: ['recovery', 'friends', 'stress'], related: ['rest-days', 'sr-school-stress', 'sr-routine'],
  changeSummary: 'Rewritten: recovery includes friends, family and things you enjoy for their own sake, without turning them into another task to track. Keeps calm breathing and a quiet evening as options for switching off after late games; drops the simplified “two modes of the nervous system” claim, which the old lesson stated without a source.',
  blocks: [
    opening('After a hard week, what helps you most might not be another recovery tool. It might be an evening with friends, a film with your family, music or a walk with nobody keeping score.'),
    explain('Recovery isn’t only for muscles', 'Training, games, school and everything else all ask something of you. Recovering from that includes the body, through sleep, food and easy days, and the mind: time that is yours, people you like, things you do because you enjoy them. That second part is easy to forget when you’re serious about sport.'),
    evidence('What recovery experts agree on', 'An international consensus on recovery and performance says lasting performance needs a balance between stress, which includes training, competition and other life demands, and recovery, which covers psychological as well as physical strategies. It also stresses that responses vary between athletes and from week to week. It is consensus, not a measured effect, and it doesn’t rank activities.',
      ['recovery-balance'], { cls: 'guidance', simple: 'Life outside sport counts in the balance, and recovery includes the mind.' }),
    explain('Don’t turn it into homework', 'The point of downtime is that it isn’t another thing to optimise. You don’t need to log your hangout, score your film night or choose hobbies for their performance benefit. If something leaves you feeling more like yourself, that is enough reason to do it. ATHLE doesn’t ask you to track any of this.'),
    explain('After a late game', 'Sometimes you come home wired after an evening game and can’t settle. A warm shower, dim lights, a few slow breaths with a longer breath out, a chat with someone in the house or some calm music can help you wind down. They are options, not a routine you have to complete.'),
    example('Ines’s Friday (a made-up example)', 'Ines, 17, planned every evening around training: foam rolling, a stretch routine, an early night. She started dreading free time because it felt like wasted recovery. One Friday she went to a friend’s birthday instead, laughed a lot and got home at a reasonable time. She felt better on Saturday than after most of her “perfect” evenings. She still takes training seriously; she just stopped treating fun as a threat to it.'),
    scenario([
      node('a', 'Friends invite you to something on a night before an easy training day. You feel you should stay home and “recover”. What fits?', [
        ['Go, enjoy it, and get home at a sensible time.', 'best', 'Time with friends is part of recovering, and an easy day tomorrow leaves room for it.'],
        ['Stay home and do a full recovery routine instead.', 'reasonable', 'That is fine if it’s what you want. If it’s only out of guilt, you may be missing the kind of recovery you need.'],
        ['Go, then track how it affected your sleep score.', 'more_info', 'It turns a good evening into a test. Downtime works best when it isn’t measured.'],
      ], 'b'),
      node('b', 'You’re home late after a game and still wired. What could help?', [
        ['Something calm you like: a shower, dim lights, slow breathing, music or a chat.', 'best', 'Any of these can help you wind down; pick what feels good, not what scores best.'],
        ['Scroll through the game clips in bed.', 'more_info', 'It keeps the game running in your head and a screen in your eyes.'],
      ]),
    ]),
    safety('If you no longer enjoy things you used to, or you pull away from friends and family for weeks, talk to someone you trust or a doctor. That is worth support, not more discipline.', 'support'),
    retrieve('What restores you without needing to become a number?', 'Things you do for their own sake: time with friends or family, music, being outside, a hobby. They count as recovery because they help you feel like yourself, not because they improve a metric.',
      'Recovery only counts if it’s a recovery technique.'),
    reflect('What is one thing outside sport that leaves you feeling more like yourself?'),
    closing('You are more than an athlete. That helps the athlete too.'),
  ],
};

export default {
  sources, claims, visuals,
  lessons: [nightBefore, recoveryTools, sleepSchedule, regularity, naps, travel, restDays, soreness, switchingOff],
};

