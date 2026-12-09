/**
 * Campus expansion batch: body-signals. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E250–E289).
 * Every source below was checked against its own abstract (PubMed) on 9 December 2026;
 * the case count for E253 against the full text in PMC; E254 against its abstract (Crossref record of
 * the publisher's page).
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
  source('E250', {
    authors: 'Chinoy et al.', year: 2021, title: 'Performance of seven consumer sleep-tracking devices compared with polysomnography',
    url: 'https://pubmed.ncbi.nlm.nih.gov/33378539/', pmid: '33378539', doi: '10.1093/sleep/zsaa291',
    kind: 'experiment', design: 'Laboratory validation study against polysomnography (three nights, one of them disrupted)',
    population: 'Healthy young adults (mean age 28.1).',
    studyCount: 1, studyCountMissing: null, participantCount: 34, participantCountMissing: null,
    countScope: 'one study, 34 adults; each device was worn by a subset',
    finding: 'Most devices detected sleep well (epoch-by-epoch sensitivity all ≥0.93) but wake much less well (specificity 0.18–0.54); sleep-stage comparisons were mixed, and devices did worse on disrupted nights.',
    limitation: 'Adults in a lab, specific device models that have since changed; not teenagers or athletes.',
  }),
  source('E251', {
    authors: 'Plews, Laursen, Stanley, Kilding & Buchheit', year: 2013,
    title: 'Training adaptation and heart rate variability in elite endurance athletes: opening the door to effective monitoring',
    url: 'https://pubmed.ncbi.nlm.nih.gov/23852425/', pmid: '23852425', doi: '10.1007/s40279-013-0071-8',
    kind: 'review', design: 'Narrative review with case examples from elite athletes',
    population: 'Elite endurance athletes.',
    finding: 'In elite athletes both increases and decreases in HRV have been linked with poor adaptation, and fitness gains have come with lower HRV; averaging over days and long-term individual monitoring are recommended.',
    limitation: 'A narrative review of a small evidence base, mostly endurance athletes; no pooled effect.',
  }),
  source('E252', {
    authors: 'Buchheit', year: 2014, title: 'Monitoring training status with HR measures: do all roads lead to Rome?',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24578692/', pmid: '24578692', doi: '10.3389/fphys.2014.00073',
    kind: 'review', design: 'Narrative review',
    population: 'Athletes, mostly in aerobic sports.',
    finding: 'Changes in resting and exercise heart rate should be read against the measure’s error and smallest important change and the training context, and combined with training logs and questionnaires, because heart rate can’t inform on every aspect of fatigue or performance.',
    limitation: 'One author’s narrative review, mostly endurance sports; no pooled effect.',
  }),
  source('E253', {
    authors: 'Baron, Abbott, Jao, Manalo & Mullen', year: 2017, title: 'Orthosomnia: Are Some Patients Taking the Quantified Self Too Far?',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5263088/', pmid: '27855740', doi: '10.5664/jcsm.6472',
    kind: 'case_series', design: 'Case series with commentary',
    population: 'Adult patients at sleep clinics.',
    studyCount: 1, studyCountMissing: null, participantCount: 3, participantCountMissing: null,
    countScope: 'three case descriptions',
    finding: 'Some patients sought treatment for sleep problems inferred from tracker data; the authors describe a perfectionistic quest for ideal tracker numbers (orthosomnia), including a patient who kept believing she slept poorly after a normal lab sleep study.',
    limitation: 'Three adult cases cannot show how common this is; it shows that it can happen.',
  }),
  source('E254', {
    authors: 'Doherty, Baldwin, Lambe, Burke & Altini', year: 2025,
    title: 'Readiness, recovery, and strain: an evaluation of composite health scores in consumer wearables',
    url: 'https://doi.org/10.1515/teb-2025-0001', doi: '10.1515/teb-2025-0001',
    kind: 'review', design: 'Systematic evaluation of public company documentation (white papers, manuals, app screens, research where available)',
    population: 'Composite health scores from consumer wearable manufacturers, not people.',
    countScope: '14 composite health scores from 10 manufacturers',
    finding: '14 composite scores across 10 manufacturers were identified. The most common inputs were heart rate variability (86 %), resting heart rate (79 %), physical activity (71 %) and sleep duration (71 %), but time windows, weighting and scoring methods differed; none of the manufacturers disclosed their exact formulas, and few provided empirical validation or peer-reviewed evidence for the accuracy or clinical relevance of their scores.',
    limitation: 'Based only on what companies publish; it doesn’t test any score against outcomes, and products change.',
  }),
  source('E255', {
    authors: 'Saw, Main & Gastin', year: 2016,
    title: 'Monitoring the athlete training response: subjective self-reported measures trump commonly used objective measures: a systematic review',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26423706/', pmid: '26423706', doi: '10.1136/bjsports-2015-094758',
    kind: 'review', design: 'Systematic review (no pooled effect)',
    population: 'Athletes in studies reporting subjective and objective well-being measures at the same time.',
    studyCount: 56, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_reported',
    countScope: '56 original studies',
    finding: 'Subjective and objective measures of athlete well-being generally did not correlate. Subjective measures (such as mood and perceived stress) reflected acute and chronic training loads with superior sensitivity and consistency than objective measures (such as heart rate and blood markers).',
    limitation: 'Studies varied widely in sports, questionnaires and measures; no pooled effect size; searched up to 2014, before most consumer wearables.',
  }),
  source('E256', {
    authors: 'Haddad, Stylianides, Djaoui, Dellal & Chamari', year: 2017,
    title: 'Session-RPE Method for Training Load Monitoring: Validity, Ecological Usefulness, and Influencing Factors',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29163016/', pmid: '29163016', doi: '10.3389/fnins.2017.00612',
    kind: 'review', design: 'Narrative review of validation studies of the session-RPE method (Foster et al., 2001)',
    population: 'Athletes of any gender, age and level: children, adolescents and adults.',
    studyCount: 36, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_reported',
    countScope: '36 studies on validity and reliability (of 950 that cited the method)',
    finding: '36 studies examined the validity and reliability of the session-RPE method (session minutes × a 0–10 effort rating); they confirmed its validity and good reliability in several sports, in men and women of different ages including children and adolescents. It can be used on its own, though some recommend combining it with heart rate.',
    limitation: 'Not a systematic search with pooled numbers; effort ratings can be shifted by mood, timing and the type of session.',
  }),
];

const claims = [
  claim('sleep-tracker-stages', {
    sourceIDs: ['E250'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In a lab study of 34 healthy young adults, consumer sleep trackers detected sleep well (sensitivity all ≥0.93) but wake much less well (specificity 0.18–0.54); sleep-stage results were mixed and worse on disrupted nights.',
    population: '34 healthy young adults.',
    limitations: ['Adults, lab nights', 'Specific device models; newer ones may differ'],
    forbiddenInterpretations: ['no_head_to_head_ranking', 'no_personal_prediction'],
  }),
  claim('hrv-direction-elite', {
    sourceIDs: ['E251'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In elite endurance athletes, both rises and falls in HRV have been linked with poor adaptation, and fitness gains have come with lower HRV; readings are best averaged over days and followed per athlete over time.',
    population: 'Elite endurance athletes.',
    limitations: ['Narrative review, small evidence base', 'Mostly endurance sports'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('heart-rate-context', {
    sourceIDs: ['E252'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'A change in resting heart rate is best read against the measure’s own error, the smallest change that matters and the training context, together with training logs and questionnaires.',
    population: 'Athletes, mostly in aerobic sports.',
    limitations: ['One author’s narrative review', 'No pooled effect'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('orthosomnia-cases', {
    sourceIDs: ['E253'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Sleep clinicians described three adult patients whose tracker data led them to seek treatment for sleep problems they inferred from it, and named the perfectionistic chase for ideal tracker numbers orthosomnia.',
    population: 'Three adult sleep-clinic patients.',
    limitations: ['Three cases; says nothing about how common it is'],
    forbiddenInterpretations: ['no_prevalence', 'no_causal_language'],
  }),
  claim('composite-scores-opaque', {
    sourceIDs: ['E254'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'A review of 14 readiness, recovery and strain scores from 10 wearable makers found they mostly drew on heart rate variability (86 %), resting heart rate (79 %), physical activity (71 %) and sleep duration (71 %), but used different time windows and weightings; none disclosed its exact formula, and few offered validation or peer-reviewed evidence.',
    population: 'Composite scores from consumer wearable makers.',
    limitations: ['Based on what companies publish', 'Doesn’t test any score against outcomes'],
    forbiddenInterpretations: ['no_head_to_head_ranking'],
  }),
  claim('subjective-measures-sensitive', {
    sourceIDs: ['E255'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Across 56 studies of athletes, how athletes said they felt and how objective measures read generally didn’t agree, and self-reported measures tracked changes in training load more sensitively and consistently than objective ones such as heart rate.',
    population: 'Athletes in studies that measured both at once.',
    limitations: ['Mixed sports and questionnaires', 'No pooled effect', 'Before most consumer wearables'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('session-rpe-valid', {
    sourceIDs: ['E256'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'A review of 36 studies found the session-RPE method (session minutes × a 0–10 effort rating, proposed by Foster and colleagues in 2001) to be a valid and reliable way to describe training load in several sports, in children, adolescents and adults.',
    population: 'Athletes of different ages and levels.',
    limitations: ['Narrative review', 'Ratings can be shifted by mood and timing'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.sleep-three-layers', evidenceClass: 'concept', chartType: 'columns',
    title: 'Measured, estimated, known only to you',
    caption: 'A teaching model: what each layer of a sleep reading can and can’t tell you.',
    altText: 'Three columns. Measured on your wrist: movement and pulse. Estimated by the device: asleep or awake, and light, deep and REM stages. Known only to you: how rested you feel and how your day goes.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Measured on your wrist', items: ['Movement', 'Pulse'] },
      { title: 'Estimated by the device', items: ['Asleep or awake', 'Light, deep and REM stages'] },
      { title: 'Known only to you', items: ['How rested you feel', 'How your day goes'] },
    ],
  },
  {
    id: 'athle.visual.keep-a-metric', evidenceClass: 'concept', chartType: 'flow',
    title: 'Does this number earn its place?',
    caption: 'A reasoning framework, a teaching model: keep it, look less, or step back.',
    altText: 'Start with a number you look at. Ask whether it changes a decision you care about. If yes and it feels useful, keep it. If not, look less often or hide it. If it makes you anxious, step back and talk to someone you trust.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'A number you look at' }, { title: 'Does it change a decision you care about?' }],
    branches: [
      { label: 'Yes, and it helps', title: 'Keep it' },
      { label: 'No', title: 'Look less often' },
      { label: 'It makes you anxious', title: 'Step back · talk to someone you trust' },
    ],
  },
  {
    id: 'athle.visual.score-layers', evidenceClass: 'concept', chartType: 'columns',
    title: 'From your wrist to a score',
    caption: 'A teaching model: four layers, each one further from what was measured.',
    altText: 'Four columns. Measured: pulse and movement. Estimated by the device: HRV, resting heart rate, sleep. A brand’s summary: its own recovery or readiness score, with its own secret formula. ATHLE’s reading: your estimates against your own usual, plus your check-in.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Measured', items: ['Pulse', 'Movement'] },
      { title: 'Estimated by the device', items: ['HRV', 'Resting heart rate', 'Sleep'] },
      { title: 'A brand’s summary', items: ['Its own score', 'Its own formula'] },
      { title: 'ATHLE’s reading', items: ['Against your own usual', 'With your check-in'] },
    ],
  },
];

const sleepStages = {
  id: 'bs-sleep-stages', revision: 1, title: 'What your watch knows about deep sleep', subcategory: 'body-signals', minutes: 6,
  stage: 'compare', age: all, concepts: ['body-signals.sleep-stage-estimates'],
  tags: ['sleep', 'wearables', 'data'], related: ['bs-trends', 'sr-how-much', 'healthy-data'],
  blocks: [
    opening('Your watch says you had very little deep sleep, yet you woke up feeling fine. Which one is right? Possibly both, because they describe different things.'),
    explain('What a watch actually measures', 'A wrist device doesn’t see your brain. It feels movement and reads your pulse, and then a company’s model guesses whether you were asleep and which stage you were in. Sleep labs sort stages from brain waves, eye movements and muscle activity. A watch’s stages are an estimate of that, built from different signals.'),
    visual('sleep-three-layers'),
    evidence('How good are the estimates?', 'In one lab study, 34 healthy young adults slept with consumer sleep trackers while a full sleep-lab recording ran alongside. Most devices were good at detecting sleep (sensitivity all ≥0.93) but much weaker at spotting time awake (specificity 0.18–0.54); sleep-stage results were mixed, and the devices did worse on disrupted nights. A large review of wearable validation studies also found that accuracy depends on what is measured, with sleep often overestimated. These were adults and particular device models; newer watches may do better or worse.',
      ['sleep-tracker-stages', 'wearable-accuracy'], { simple: 'Watches are fairly good at telling asleep from awake, and much rougher at sleep stages.' }),
    rule('What ATHLE uses', 'Your plan and your twin use how long and when you slept, compared with your own usual. Sleep stages may appear on a Health card, but they never change your plan.'),
    example('Two mornings (a made-up example)', 'Noah, 16, sees a short deep-sleep bar after a good night and feels fine. Another morning the watch shows plenty of deep sleep, but he woke several times and feels heavy. Both times he tells his check-in how he actually feels. The stages were a guess on both mornings; his own answer is something only he can give.'),
    scenario([
      node('a', 'The watch shows little deep sleep. You feel rested, and today’s plan is a normal session. What do you do?', [
        ['Answer the check-in honestly and train as planned.', 'best', 'How you feel is real information; a stage estimate from a wrist is rough.'],
        ['Skip the session to protect your recovery.', 'more_info', 'One stage estimate is a weak reason to change a plan when everything else looks normal.'],
        ['Buy a better tracker to find out the truth.', 'more_info', 'Even good devices estimate stages. A new one gives a different guess, not the truth.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('If the watch says little deep sleep but you feel rested, what remains unknown?', 'Whether the stage estimate was right at all. Only a sleep lab measures stages directly, and wrist devices are often wrong about them. Your sleep time and how you feel tell you more.',
      'The deep-sleep bar is a measurement of my brain.'),
    reflect('Do sleep-stage charts help you decide anything, or mostly give you something to worry about?'),
    closing('Sleep stages on a watch are an educated guess. How you feel is not a guess.'),
  ],
};

const hrv = {
  id: 'bs-hrv', revision: 2, replaces: 'bs-hrv', title: 'What your HRV means, and what it doesn’t', subcategory: 'body-signals', minutes: 6,
  stage: 'understand', age: all, concepts: ['body-signals.what-hrv-measures'],
  tags: ['hrv', 'wearables', 'data'], related: ['bs-trends', 'bs-resting-hr', 'bs-recovery-strain'],
  changeSummary: 'Rewritten: what HRV measures, why up or down alone isn’t a verdict, and why another person’s number is no target. Dropped the unsourced claim that one athlete’s usual can be three times another’s.',
  blocks: [
    opening('HRV is one of the most talked-about numbers on a watch, and one of the easiest to misread. Higher is not a grade, and a teammate’s number is not a target.'),
    explain('What it is', 'A healthy heart doesn’t beat like a metronome. The time between beats changes slightly from one beat to the next, and heart rate variability (HRV) describes that variation, in milliseconds. Your watch mostly reads it while you sleep. Among other things, it reflects how the calming side of your nervous system is working at that moment.'),
    explain('Why your number isn’t anyone else’s', 'HRV differs a lot between healthy people because of age, genes, the device, the method and the time it is measured. A bigger number than a friend’s doesn’t make you fitter or better. What can be useful is how your own readings move compared with your own usual, measured the same way.'),
    evidence('Up or down isn’t a verdict', 'A review of HRV monitoring in elite endurance athletes found that both rises and falls in HRV had been linked with poor adaptation, and that fitness gains sometimes came with lower HRV. The authors recommended averaging readings over several days and following each athlete over a long time. A review of HRV-guided training didn’t show a universal rule that one low reading means stop. Both are about mostly adult endurance athletes, and neither gives a cut-off for you.',
      ['hrv-direction-elite', 'hrv-guided-training'], { simple: 'One HRV reading going down doesn’t mean something is wrong, and going up doesn’t mean all is well.' }),
    rule('How ATHLE reads it', 'ATHLE compares your HRV only with your own usual: the middle of your last 28 days, once at least 14 are there. Several low days count, one doesn’t. Low HRV together with another body sign gives a calm note in your check-in, never an alarm, and your answer is what changes the plan. ATHLE never calls an HRV value good or bad.'),
    example('Kai’s exam week (a made-up example)', 'Kai, 16, saw his HRV sit under his own usual for several nights during exam week. He hadn’t trained more; he had slept less and worried more. His check-in asked how he felt, he said tired, and the plan eased. When exams ended, his readings drifted back to his usual within a few days.'),
    scenario([
      node('a', 'A friend’s watch shows an HRV twice as high as yours. They say you should train less until yours catches up. What is true?', [
        ['Numbers differ between people; only your own trend means anything.', 'best', 'Age, genes and the device shape the number. A higher one is not a fitness score.'],
        ['They are fitter, so you should copy their training.', 'more_info', 'HRV can’t rank two people. Training choices need your own context.'],
      ], 'b'),
      node('b', 'Your own HRV was low last night. You feel normal and nothing hurts. What fits?', [
        ['Note it, answer the check-in honestly and follow the plan.', 'best', 'One reading is noise until more days agree, and your answer is what moves the plan.'],
        ['Cancel training for the week.', 'more_info', 'A single low reading is too weak a reason for a big change.'],
        ['Ignore how you feel and trust only the number.', 'more_info', 'The number is one input. How you feel counts too.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('Why is a friend’s larger HRV not a target for you?', 'HRV depends on age, genes, the device and how it is measured. It only means something compared with your own usual, measured the same way.',
      'A higher HRV means a better athlete.'),
    reflect('What do you usually do after seeing a low reading, and does it help you?'),
    closing('Your HRV is a comparison with your own past, not a contest with anyone else.'),
  ],
};

const restingHR = {
  id: 'bs-resting-hr', revision: 2, replaces: 'bs-resting-hr', title: 'Your resting heart rate in context', subcategory: 'body-signals', minutes: 6,
  stage: 'understand', age: all, concepts: ['body-signals.resting-heart-rate'],
  tags: ['resting heart rate', 'wearables', 'data'], related: ['bs-hrv', 'bs-trends', 'rc-sick-return'],
  changeSummary: 'Rewritten: one reading has many explanations, how ATHLE compares you with your own usual, and when symptoms come before any number. The example no longer suggests two easy days saved a week.',
  blocks: [
    opening('Resting heart rate is one of the steadier numbers your watch collects. That makes a change worth noticing, and still not worth a diagnosis.'),
    explain('What it is', 'Your resting heart rate is how fast your heart beats when you are fully at rest; a watch usually takes it while you sleep. Over months of training, many athletes see it drift down slowly. From day to day it moves with hard training, short sleep, heat, not drinking enough, stress, alcohol or a cold starting.'),
    explain('One reading, many explanations', 'A higher number on one morning can have many causes, and several can happen together. That is why one reading can’t explain a headache, a heavy feeling or a bad practice on its own. Several mornings in a row, measured the same way, tell you more than one.'),
    evidence('Context decides what a change means', 'A review of heart-rate monitoring in athletes argued that many apparently contradictory findings came from inconsistent methods or from misreading the data. It recommended reading a change against the measure’s own error and the smallest change that matters, in its training context, and alongside training logs and questionnaires, because heart rate can’t tell you everything about fatigue or performance. It is one author’s review, mostly about endurance sports.',
      ['heart-rate-context'], { simple: 'A change in resting heart rate means more alongside how you feel and how you have trained.' }),
    rule('How ATHLE reads it', 'ATHLE compares your resting heart rate with your own usual on the same watch: the middle of your last 28 days, once 14 are there. It counts as raised only when it is clearly above your usual on the two latest days. Raised on its own only adds a question about your energy; together with another body sign, your check-in shows a calm note and asks how you feel. Your answer, not the number, changes the plan.'),
    example('Priya’s two mornings (a made-up example)', 'Priya, 15, noticed her resting heart a few beats above her usual two mornings running. On the first she felt fine and said so. On the second she had a sore throat, said so in her check-in, and the plan eased. The number started the question; her answer, and later a doctor, decided what came next.'),
    scenario([
      node('a', 'Your resting heart rate is a few beats above your usual. You played a late game and slept late, and you feel a bit flat but healthy. What fits?', [
        ['Note the likely reasons, answer the check-in honestly and see what tomorrow shows.', 'best', 'A late game and a late night easily explain it, and one reading can’t diagnose anything.'],
        ['Assume you are getting ill and stay in bed.', 'more_info', 'It might be the start of a cold, but one reading can’t tell. Your symptoms over the day tell you more.'],
        ['Ignore how you feel because the number is only slightly up.', 'more_info', 'How you feel is part of the picture either way.'],
      ], 'b'),
      node('b', 'Now add one fact: you feel dizzy when you stand up and your heart races while you sit still.', [
        ['Stop training and get checked by a doctor.', 'best', 'Those symptoms need a person, not a number.'],
        ['Train anyway; the watch is only slightly up.', 'unsafe', 'Symptoms like these come first, whatever the watch shows.'],
      ]),
    ], { personalRoute: 'checkin' }),
    safety('Feeling ill, dizzy or short of breath, chest pain, or a racing heart at rest are reasons to stop and get checked, whatever your watch shows. If it is severe or sudden, call emergency services.', 'emergency'),
    retrieve('Why shouldn’t a single resting-heart-rate reading explain every symptom?', 'Many things move it at once, so one reading can’t tell you which one it was. Your symptoms, your week and, when needed, a doctor tell you more.',
      'A normal reading means nothing can be wrong.'),
    reflect('Which things in your week most often go with a higher morning reading for you?'),
    closing('A higher resting heart starts a question. You, and sometimes a doctor, answer it.'),
  ],
};

const lessMeasuring = {
  id: 'healthy-data', revision: 2, replaces: 'healthy-data', title: 'Turning measurement down is allowed', subcategory: 'body-signals', minutes: 6,
  stage: 'apply', age: all, concepts: ['body-signals.turning-measurement-down'],
  tags: ['data', 'wearables', 'wellbeing'], related: ['bs-trends', 'bs-sleep-stages', 'check-ins'],
  changeSummary: 'Rewritten around when a number earns its place, looking less often without losing anything, and orthosomnia as a warning sign. Keeps “numbers guide, they don’t judge” and comparing with your past self.',
  blocks: [
    opening('Numbers can help you notice things. They can also start to run your mood. If a chart leaves you more anxious than informed, using it less is a reasonable decision, not giving up.'),
    explain('When a number earns its place', 'A number is worth keeping when it helps a decision you care about, you understand roughly what it measures, and looking at it leaves you calmer or clearer. If it never changes what you do, or you check it again and again and feel worse, it is costing more than it gives. Your coach’s eye, how you move and how you feel are information too.'),
    explain('Compare with yourself', 'Other athletes grow, mature and develop at different times. Comparing your readings or progress with a teammate’s mostly measures the difference between two bodies. Your own past self is the fairer comparison.'),
    visual('keep-a-metric'),
    evidence('When tracking becomes the problem', 'Sleep doctors described three adult patients whose sleep-tracker data led them to seek treatment for problems they believed they had, including one who kept believing she slept poorly after a lab sleep study looked normal. They called it orthosomnia: a perfectionistic chase for ideal tracker numbers. Three cases can’t say how common it is; they show that it happens. Wearables are also imprecise for some measures, sleep in particular.',
      ['orthosomnia-cases', 'wearable-accuracy'], { simple: 'Chasing perfect tracker numbers can make sleep worries worse.' }),
    rule('What stays the same if you look less', 'Your plan, your check-in and Campus all work without you opening a single chart. How you feel, said in the check-in, always counts. What ATHLE may read from Apple Health is your choice and can be changed in your iPhone’s Health settings at any time; data that doesn’t arrive is treated as missing, never as a bad result.'),
    example('Sofia’s month (a made-up example)', 'Sofia, 17, checked her sleep numbers first thing every morning and felt nervous on low days even when she felt fine. She decided to look at them once a week, on Sundays, and keep answering her check-in every morning. After a month she felt calmer, and the weekly look still showed the one thing she cared about: whether late study nights were adding up.'),
    scenario([
      node('a', 'You notice you check your recovery number several times a day, and a low one ruins your mood. What fits best?', [
        ['Look less often for a few weeks and keep answering the check-in.', 'best', 'It keeps the useful part, your own answer, and drops the habit that costs you.'],
        ['Delete every app and never look at data again.', 'reasonable', 'That is allowed. You may also find a middle way that keeps what helped.'],
        ['Check even more often to understand it better.', 'more_info', 'More checking usually feeds the same worry.'],
      ], 'b'),
      node('b', 'The worry spreads to sleep itself: you lie awake thinking about tomorrow’s score.', [
        ['Take a break from sleep numbers and talk to a parent, coach or doctor.', 'best', 'Sleep worry that keeps going deserves real support, and the numbers can wait.'],
        ['Buy a more accurate tracker.', 'more_info', 'A better device doesn’t remove the worry; it gives it a new number.'],
      ]),
    ]),
    safety('If worry about sleep, food, your body or your numbers keeps coming back, talk to someone you trust or use “Need to talk to someone?” in the app.', 'support'),
    retrieve('What would make a number worth keeping in your routine?', 'It helps a decision you care about, you roughly know what it measures, and it leaves you clearer rather than more anxious.',
      'More tracking is always more control.'),
    reflect('Which number would you miss if it disappeared, and which would you not notice?'),
    closing('Numbers guide; they don’t judge. You decide how much of them you need.'),
  ],
};

const recoveryStrain = {
  id: 'bs-recovery-strain', revision: 2, replaces: 'bs-recovery-strain', title: 'Recovery and Strain: what the numbers are, and aren’t', subcategory: 'body-signals', minutes: 8,
  stage: 'understand', age: all, concepts: ['body-signals.recovery-and-strain-labels'],
  tags: ['recovery', 'strain', 'hrv', 'wearables', 'data'], related: ['bs-hrv', 'bs-resting-hr', 'bs-trends', 'healthy-data'],
  changeSummary: 'Rewritten: why every brand’s Recovery or Strain is its own recipe and can’t be swapped or averaged, exactly what ATHLE’s Recovery and Strain compute (now including the reweighting when a part is missing, the extra pull from breathing and temperature, the cap when ill, and that a perfectly usual day reads about 66 %), and their limits. Keeps the weights, bands, the bending Strain scale and muscle readiness from the old text.',
  blocks: [
    opening('Many apps now give you a Recovery or Readiness number in the morning and a Strain or Load number in the evening. They look precise and official. Each one is really a recipe: some measurements, picked and weighted by whoever built the app. Knowing the recipe tells you what the number can and can’t say.'),
    explain('Same word, different recipe', 'Two brands can both call something Recovery and mean different things. One may lean mostly on heart rate variability, another on sleep, another on yesterday’s activity; one may look at the last night, another at the last week. So a Recovery from one app and a Recovery from another aren’t the same measurement in different units. You can’t compare them, convert one into the other, or average them into a better number. Each only means something next to the same score from the same app on other days.'),
    visual('score-layers'),
    evidence('What researchers found inside these scores', 'A 2025 review looked at 14 readiness, recovery and strain scores from 10 wearable makers. Most drew on heart rate variability (86 %), resting heart rate (79 %), physical activity (71 %) and sleep duration (71 %), but they used different time windows and weightings. None of the makers disclosed its exact formula, and few offered validation or peer-reviewed evidence that the score was accurate or meaningful. The review was based on what companies publish; it didn’t test the scores against outcomes.',
      ['composite-scores-opaque'], { simple: 'Brand scores mix similar ingredients in different, secret amounts, and few have been checked.' }),
    rule('How ATHLE works out Recovery', 'ATHLE never takes a recovery score from another app; it reads the raw readings your phone’s Health app shares and compares each with your own usual, never with other people. Four parts: heart rate variability (35 %), your morning check-in (25 %), resting heart rate (20 %) and last night’s sleep (20 %). Each becomes a step up or down from your usual: HRV 10 % under your usual is one step down, resting heart 3 beats (or 5 %, whichever is more) over is one step down, an hour less sleep than usual is one step down. A missing part is left out and the others share its weight. Breathing in your sleep or wrist temperature above your usual each pull it down a little. The result is a percentage from 1 to 99: 67 and up reads Recovered, 34–66 Moderate, 33 and under Low. A perfectly usual day reads about 66 %, so Moderate is normal, not bad. Sleep alone isn’t enough for a score: without a watch reading or your check-in there is none. When you’ve said you’re ill or have a head injury, it shows Low whatever the watch says.'),
    rule('How ATHLE works out Strain', 'Strain adds up minutes × how hard each session felt on a 0–10 scale, for everything you did today: workouts, practice, games. Minutes nobody rated count as a moderate 4. The total goes on a curve that bends, so each extra hour counts a bit less: 30 easy minutes is about 2, a 90-minute practice at 5 of 10 about 6, two long, hard sessions in a day around 9. Going from 8 to 9 takes about six times the work of going from 1 to 2. Words: under 3 Light, under 6 Moderate, under 8 Hard, above that Very hard. Strain is not a target, and a rest day at 0 is part of training.'),
    rule('Muscle readiness', 'Legs, core and upper body each get 1 (ready) to 4 (most tired), from how much of their rest has passed since you last trained them hard: about three days for legs, two for the upper body, a day for the core, longer after a hard run or game on the legs. If you tell ATHLE a region is tired, it counts as at least 3.'),
    evidence('Why the recipe looks like this', 'Minutes × a 0–10 effort rating is the session-RPE method proposed by Foster and colleagues in 2001; a review of 36 studies found it valid and reliable across sports and ages, children and adolescents included. Your own answer carries real weight because a review of 56 studies found that how athletes said they felt tracked changes in training load more sensitively and consistently than objective measures such as heart rate, and the two often didn’t agree. Watch readings are estimates whose accuracy depends on what is measured, and HRV research doesn’t support one low reading as a rule to stop. None of these studies tested ATHLE’s exact weights; those are a design choice.',
      ['session-rpe-valid', 'subjective-measures-sensitive', 'wearable-accuracy', 'hrv-guided-training'], { simple: 'Strain uses a well-tested effort method, and your own check-in counts because feelings track training well.' }),
    explain('What the numbers can’t do', 'Recovery is a description of how this morning compares with your usual, not a medical test: it can’t tell you whether you are ill, injured or ready for a particular drill, and it doesn’t decide your workout on its own. Your plan still uses everything ATHLE knows, and pain always goes its own way: stop and get checked. Strain describes how much today asked, not how good the day was. A missing reading is missing, never a bad result.'),
    example('Two mornings (a made-up example)', 'Tom, 17, plays a late game and sleeps an hour less than usual. Next morning his HRV is under his usual and his check-in says legs heavy: Recovery 41 %, Low. His plan keeps the gym short with no heavy legs, and the number and his answer agree. A week later his Recovery reads 66 %, Moderate. He worries until he opens the detail: every part says “as usual”. A perfectly normal day reads about there. His friend’s app shows 88 % the same morning; Tom doesn’t compare, because it is a different recipe on a different body.'),
    scenario([
      node('a', 'Your friend’s watch app says Recovery 80 %. ATHLE says yours is 55 %. He says you should average your scores to see who’s more recovered. What is true?', [
        ['The two numbers come from different recipes on different bodies; neither averaging nor comparing them means anything.', 'best', 'Each score only compares a person with their own usual in the same app.'],
        ['He is more recovered, so he should train harder today.', 'more_info', 'His number can’t be compared with yours, and his own training depends on his whole picture.'],
        ['Average them for a fairer score.', 'more_info', 'Averaging two different recipes gives a number that measures nothing.'],
      ], 'b'),
      node('b', 'You also wear a second tracker. Could you combine its readiness score with ATHLE’s Recovery to get a better one?', [
        ['No: they use different inputs, weights and time windows. Look at each against its own past, or pick one.', 'best', 'Two recipes don’t make a better one when you mix them; you lose what either meant.'],
        ['Yes, two scores are always more accurate than one.', 'more_info', 'Only if they measured the same thing the same way, which they don’t.'],
      ], 'c'),
      node('c', 'This morning Recovery reads 72 %, Recovered, but your knee hurts when you jog. What decides?', [
        ['The pain: stop and get it checked. A good number never overrides pain.', 'best', 'Recovery describes your morning, not a knee. Pain always goes its own way.'],
        ['The number says Recovered, so train as planned.', 'unsafe', 'No score can see a sore knee.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('Can two brand scores be averaged into one ATHLE score?', 'No. Each brand’s Recovery or Strain is its own recipe with its own inputs, weights and time window, mostly undisclosed. ATHLE builds its Recovery from the raw readings and your check-in, each against your own usual, and never imports another app’s score.',
      'Recovery 70 % in one app means the same as 70 % in another.'),
    reflect('Which part of your Recovery would you most want to look at in the detail, and would it change what you do? Nothing is saved.'),
    closing('A score is a recipe. Know what’s in it, compare it only with your own past, and let pain and how you feel lead.'),
  ],
};

export default { sources, claims, visuals, lessons: [sleepStages, hrv, restingHR, lessMeasuring, recoveryStrain] };
