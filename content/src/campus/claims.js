/**
 * Campus claims: one narrow statement each, with its source, the people it is about
 * and its limits. A quantitative claim carries its effect as one of:
 *
 *   standardized  metric g | d | smd | es, value, interval (or intervalMissing), null 0
 *   meanDifference value + units, interval, null 0
 *   ratio         kind risk | odds | rate, value > 0, interval, null 1
 *   guidance      lower/upper + units + who it is for (a range, never a confidence interval)
 *   count         numerator, denominator, what the denominator is
 *
 * A qualitative claim has no effect and never gets a made-up number. `chartable`
 * is true only when every number a chart needs is in the claim. `sourceLocator`
 * points at the register record the numbers were checked against.
 */

const QUAL = { effect: null, chartable: false };
const NO_PERCENT = 'no_percentage_conversion';
const NO_YOUTH_DOSE = 'no_youth_dose';
const NO_PERSONAL = 'no_personal_prediction';
const NO_CAUSAL = 'no_causal_language';
const NO_RANKING = 'no_head_to_head_ranking';

function claim(id, fields) {
  return {
    id: `athle.claim.${id}`,
    revision: 1,
    reviewState: 'source_checked',
    editorialStatus: 'supported',
    forbiddenInterpretations: [],
    sourceLocator: `register:${fields.sourceIDs[0]}`,
    ...fields,
  };
}

const ci95 = (lower, upper) => ({ type: 'confidence', level: 0.95, lower, upper });

export const CLAIMS = [
  // Learning and planning
  claim('practice-testing-utility', {
    sourceIDs: ['E001'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Reviews of learning research rate practice testing and spaced practice as highly useful study methods.',
    population: 'Learners of many ages, mostly in school settings.',
    limitations: ['Not a trial of ATHLE', 'The best review schedule is not established'],
  }),
  claim('testing-classroom', {
    sourceIDs: ['E002'], evidenceClass: 'empirical', chartable: false,
    statement: 'Quizzing raised classroom achievement on average.',
    population: 'School and university students.', outcome: 'Classroom achievement', comparator: 'Learning without quizzes',
    effect: { type: 'standardized', metric: 'g', value: 0.499, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { studies: 222, totalParticipants: 48478, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Classroom results don’t show transfer to sport', 'Interval not extracted'],
    forbiddenInterpretations: [NO_PERCENT],
  }),
  claim('mcii-goal-attainment', {
    sourceIDs: ['E003'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Pairing a wish with its obstacle and an if-then plan helped people reach goals, on average, across many kinds of goals.',
    population: 'Children and adults with varied goals; not specifically teenage athletes.',
    outcome: 'Goal attainment', comparator: 'Control conditions in each study',
    effect: { type: 'standardized', metric: 'g', value: 0.336, interval: ci95(0.229, 0.443), nullValue: 0 },
    sample: { studies: 21, effects: 24, totalParticipants: 15907, outcomeParticipants: 15907 },
    limitations: ['Signs of publication bias', 'Mixed populations and goals'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('mcii-trim-and-fill', {
    sourceIDs: ['E003'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    sensitivityOf: 'athle.claim.mcii-goal-attainment', sensitivityMethod: 'trim and fill',
    statement: 'Adjusting for possible publication bias gave a smaller estimate.',
    population: 'The same studies, re-analysed.', outcome: 'Goal attainment', comparator: 'Control conditions in each study',
    effect: { type: 'standardized', metric: 'g', value: 0.242, interval: ci95(0.143, 0.342), nullValue: 0 },
    sample: { studies: 21, effects: 24, totalParticipants: 15907, outcomeParticipants: 15907 },
    limitations: ['A sensitivity analysis, not the established truth'],
    forbiddenInterpretations: [NO_PERCENT, NO_RANKING],
  }),
  claim('if-then-goal-attainment', {
    sourceIDs: ['E004'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'If-then plans have been studied across many goal areas, with goal attainment improving on average.',
    population: 'Mixed populations and goal areas.', outcome: 'Goal attainment', comparator: 'Goal intentions alone',
    effect: { type: 'standardized', metric: 'd', value: 0.65, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { studies: 94, totalParticipants: 8461, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Older, mixed literature', 'Interval not extracted'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('monitoring-goal-attainment', {
    sourceIDs: ['E005'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In experiments, prompting people to monitor their progress helped them reach goals on average.',
    population: 'Randomised participants with many kinds of goals.', outcome: 'Goal attainment', comparator: 'No extra monitoring prompt',
    effect: { type: 'standardized', metric: 'd', value: 0.40, interval: ci95(0.32, 0.48), nullValue: 0 },
    sample: { studies: 138, totalParticipants: 19951, outcomeParticipants: 18398 },
    limitations: ['Different outcomes have different denominators', 'Not a reason for compulsory tracking'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('goal-types-sport', {
    sourceIDs: ['E006'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'contested',
    statement: 'Goal-setting studies in sport reported different effects for process, performance and outcome goals.',
    population: 'Novice and experienced athletes, youth and adults.', outcome: 'Sport performance',
    effect: null,
    limitations: ['20 of 27 studies were not randomised', 'Subgroup denominators and intervals not extracted', 'Never charted as a ranking'],
    forbiddenInterpretations: [NO_RANKING, NO_PERCENT, NO_PERSONAL],
  }),
  claim('critical-thinking-teaching', {
    sourceIDs: ['E012'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Teaching critical thinking directly improved students’ critical-thinking scores on average.',
    population: 'Students in quasi- and true experiments.', outcome: 'Critical-thinking measures',
    effect: { type: 'standardized', metric: 'g', value: 0.30, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { effects: 341, totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['Teaching settings and tests vary', 'Doesn’t automatically carry over to sport'],
    forbiddenInterpretations: [NO_PERCENT],
  }),
  claim('future-self-saving', {
    sourceIDs: ['E011'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Experiments have studied whether seeing a future self changes saving decisions.',
    population: 'Adults making financial decisions.',
    limitations: ['Indirect inspiration only', 'Says nothing about sport performance'],
    forbiddenInterpretations: [NO_CAUSAL],
  }),
  claim('autonomy-support', {
    sourceIDs: ['E010'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Coaching that supports an athlete’s own choices goes together with better motivation and wellbeing.',
    population: 'Athletes and exercisers.',
    limitations: ['Mostly associations, not causes'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERCENT],
  }),
  // Sports psychology
  claim('self-talk', {
    sourceIDs: ['E007'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Studies of short, task-focused self-talk found benefits for sport tasks on average, depending on the task and practice.',
    population: 'People doing sport and exercise tasks.', outcome: 'Task performance',
    effect: { type: 'standardized', metric: 'es', value: 0.48, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { studies: 32, effects: 62, totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['An older estimate', 'Read with the newer credibility review'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('psych-interventions-limited', {
    sourceIDs: ['E008'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Most studies of mental-skills programs for performance could not be pooled; there is no single effect for “mental skills”.',
    population: 'Athletes in intervention studies.',
    limitations: ['Only 25 of 111 eligible studies could be pooled'],
    forbiddenInterpretations: [NO_PERCENT],
  }),
  claim('psych-credibility', {
    sourceIDs: ['E009'], evidenceClass: 'empirical', ...QUAL,
    statement: 'Across many reviews, estimates for psychological skills training were mostly positive, but most findings were weak and certainty was generally very low.',
    population: 'Athletes in the reviews covered.',
    limitations: ['Review totals are not unique people', 'Different programs and outcomes'],
    forbiddenInterpretations: [NO_PERCENT],
  }),
  claim('mental-health-care', {
    sourceIDs: ['E036'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Mental health needs proper professional care and support around the athlete; screening is a professional’s job.',
    population: 'Elite athletes and the people around them.',
    limitations: ['Not a self-diagnosis guide'],
  }),
  claim('youth-development', {
    sourceIDs: ['E034', 'E035'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Youth sport guidance puts health, education and social development inside athletic development.',
    population: 'Youth and elite youth athletes.',
    limitations: ['Guidance; elite settings can’t be assumed for school athletes'],
  }),
  // Nutrition, supplements, substances
  claim('fuel-supports-training', {
    sourceIDs: ['E019'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Enough energy, fluids and a range of nutrients support training and recovery; practical nutrition is individual.',
    population: 'Athletes.', limitations: ['No meal plans or targets come from this'],
  }),
  claim('reds-low-energy', {
    sourceIDs: ['E020'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Problematic low energy availability can harm health and performance; diagnosing it is a clinician’s job.',
    population: 'Athletes.', limitations: ['The app does not screen for or diagnose REDs'],
  }),
  claim('reds-research-female', {
    sourceIDs: ['E020'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'About 80 % of participants in REDs research since 2018 were female.',
    population: 'The research reviewed, not athletes in general.',
    limitations: ['Describes who was studied, not how common REDs is', 'The rest is not labelled by the source in this record'],
    forbiddenInterpretations: ['no_prevalence', NO_PERSONAL],
  }),
  claim('protein-ffm', {
    sourceIDs: ['E021'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In healthy adults doing resistance training, protein supplements added a small amount of fat-free mass on average.',
    population: 'Healthy adults doing resistance training.', outcome: 'Fat-free mass', comparator: 'Resistance training without the supplement',
    effect: { type: 'meanDifference', value: 0.30, units: 'kg', interval: ci95(0.09, 0.52), nullValue: 0 },
    sample: { studies: 49, totalParticipants: 1863, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Adult averages', 'Fat-free mass is not all muscle', 'Not a youth dose'],
    forbiddenInterpretations: [NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('protein-1rm', {
    sourceIDs: ['E021'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the same adults, protein supplements added a little to one-rep-max strength on average.',
    population: 'Healthy adults doing resistance training.', outcome: 'One-rep-max strength', comparator: 'Resistance training without the supplement',
    effect: { type: 'meanDifference', value: 2.49, units: 'kg', interval: ci95(0.64, 4.33), nullValue: 0 },
    sample: { studies: 49, totalParticipants: 1863, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Adult averages', 'Not a youth dose'],
    forbiddenInterpretations: [NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('supplements-context', {
    sourceIDs: ['E022', 'E023'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Supplement benefits depend on the ingredient and the situation; contamination and safety need an expert’s assessment.',
    population: 'Athletes, often adults.', limitations: ['No supplement suits everyone', 'A quality seal can’t guarantee zero risk'],
    forbiddenInterpretations: [NO_YOUTH_DOSE],
  }),
  claim('anti-doping-current-list', {
    sourceIDs: ['E024'], evidenceClass: 'guidance', ...QUAL,
    statement: 'What is banned depends on the date, the substance, how it is taken and the sport; only the current official list can answer it.',
    population: 'Athletes under anti-doping rules.', limitations: ['A saved lesson can’t clear a medicine'],
  }),
  claim('nicotine-youth', {
    sourceIDs: ['E025'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Nicotine is addictive and can harm the developing teenage brain.',
    population: 'Children, teenagers and young adults.', limitations: ['No personal performance number'],
  }),
  claim('alcohol-overdose-emergency', {
    sourceIDs: ['E026'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Someone who can’t be woken or is breathing abnormally after drinking needs emergency help; it isn’t safe sleep.',
    population: 'Anyone who may have drunk too much.', limitations: ['Teaches what to do, never a safe amount'],
  }),
  claim('cannabis-impairment', {
    sourceIDs: ['E027'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Cannabis can impair attention, coordination and reaction time.',
    population: 'Young people aged 13–17.', limitations: ['Short-term impairment and long-term associations are different things'],
  }),
  // Sleep, wearables, phones
  claim('sleep-teen-range', {
    sourceIDs: ['E013'], evidenceClass: 'guidance', chartable: true,
    statement: 'Sleep doctors recommend 8–10 hours per 24 hours, regularly, for ages 13–18.',
    population: 'Teenagers aged 13–18.',
    effect: { type: 'guidance', lower: 8, upper: 10, units: 'hours per 24 h', ages: '13–18' },
    limitations: ['A range for a population, not a diagnosis from one night'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('sleep-child-range', {
    sourceIDs: ['E013'], evidenceClass: 'guidance', chartable: true,
    statement: 'For ages 6–12 the recommendation is 9–12 hours.',
    population: 'Children aged 6–12.',
    effect: { type: 'guidance', lower: 9, upper: 12, units: 'hours per 24 h', ages: '6–12' },
    limitations: ['Context only; ATHLE is for 13 and up'],
  }),
  claim('sleep-adult-minimum', {
    sourceIDs: ['E037'], evidenceClass: 'guidance', chartable: true,
    statement: 'For adults the recommendation is seven or more hours a night, regularly.',
    population: 'Healthy adults.',
    effect: { type: 'guidance', lower: 7, upper: null, units: 'hours per night', ages: '18+' },
    limitations: ['A minimum, not the ideal for every athlete'],
  }),
  claim('athlete-sleep-individual', {
    sourceIDs: ['E014'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Athletes’ sleep needs and schedules differ; ongoing sleep problems need a qualified assessment.',
    population: 'Athletes.', limitations: ['Consensus, not a measured effect'],
  }),
  claim('sleep-extension-basketball', {
    sourceIDs: ['E015'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In one small study of 11 male college basketball players, measured sleep rose by almost two hours a night when they were asked to sleep longer.',
    population: '11 male college basketball players.',
    limitations: ['No randomised comparison group', 'Small, all-male sample', 'No promise of better performance'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL],
  }),
  claim('caffeine-sleep', {
    sourceIDs: ['E038'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In studies of adults, caffeine shortened the following night’s total sleep on average.',
    population: 'Adults in caffeine and sleep studies.', outcome: 'Total sleep time', comparator: 'No caffeine',
    effect: { type: 'meanDifference', value: -45.3, units: 'min', interval: ci95(-61.5, -29.0), nullValue: 0,
      transformation: 'The source reports “45.3 minutes less (29.0–61.5 less)”; shown signed.' },
    sample: { studies: 24, effects: 37, totalParticipants: 340, outcomeParticipants: 340 },
    limitations: ['Dose, timing and people vary', 'No personal cut-off and no caffeine advice for teenagers'],
    forbiddenInterpretations: [NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('wearable-accuracy', {
    sourceIDs: ['E016'], evidenceClass: 'empirical', ...QUAL,
    statement: 'How accurate a consumer wearable is depends on what it measures and how; sleep is often overestimated.',
    population: 'Validation studies of consumer wearables.',
    limitations: ['The overall total is not the sample for sleep or HRV alone', 'Devices change'],
  }),
  claim('hrv-guided-training', {
    sourceIDs: ['E017'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'insufficient',
    statement: 'Research on HRV-guided endurance training does not show a universal rule that one low reading means stop training.',
    population: 'Endurance-training groups.',
    limitations: ['No performance chart until the full table is checked'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('phone-block-compliance', {
    sourceIDs: ['E018'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In a trial of a two-week mobile-internet block, 119 of the 467 adults recruited met the trial’s compliance rule.',
    population: 'Adult volunteers.', outcome: 'Met the compliance rule',
    effect: { type: 'count', numerator: 119, denominator: 467, denominatorScope: 'recruited', rounding: 1 },
    sample: { studies: 1, totalParticipants: 467, outcomeParticipants: 467 },
    limitations: ['Motivated adults', 'Not a trial in teenagers', 'Not proof that all phone use harms'],
    forbiddenInterpretations: [NO_CAUSAL],
  }),
  claim('phone-block-installed', {
    sourceIDs: ['E018'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the same trial, 266 of the 467 adults recruited installed the blocking app.',
    population: 'Adult volunteers.', outcome: 'Installed the blocking app',
    effect: { type: 'count', numerator: 266, denominator: 467, denominatorScope: 'recruited', rounding: 1 },
    sample: { studies: 1, totalParticipants: 467, outcomeParticipants: 467 },
    limitations: ['Motivated adults'],
  }),
  // Training and anatomy
  claim('strength-high-load-adults', {
    sourceIDs: ['E028'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In adults, heavy multi-set training three or more times a week raised strength a lot compared with not training.',
    population: 'Healthy adults (strength network).', outcome: 'Muscle strength', comparator: 'No exercise',
    effect: { type: 'standardized', metric: 'smd', value: 1.60, interval: { type: 'credible', level: 0.95, lower: 1.38, upper: 1.82 }, nullValue: 0 },
    sample: { studies: 178, totalParticipants: 5097, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Adults only', 'A ranking is not proof one program suits everyone'],
    forbiddenInterpretations: [NO_YOUTH_DOSE, NO_RANKING, NO_PERCENT],
  }),
  claim('resistance-many-forms', {
    sourceIDs: ['E029'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Many forms of resistance training improve strength; complex techniques and training to failure are not consistently needed.',
    population: 'Healthy adults 18+.', limitations: ['Adult evidence; doesn’t override youth limits'],
    forbiddenInterpretations: [NO_YOUTH_DOSE],
  }),
  claim('injury-prevention-strength', {
    sourceIDs: ['E030'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the strength-training trials of an injury-prevention review, the training groups had fewer injuries.',
    population: 'Participants in the strength-training subgroup of trials.', outcome: 'Sports injuries', comparator: 'Usual activity',
    effect: { type: 'ratio', kind: 'risk', value: 0.315, interval: ci95(0.207, 0.480), nullValue: 1 },
    sample: { studies: 25, totalParticipants: 26610, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['A subgroup of different trials', 'The overall N is not this subgroup’s N'],
    forbiddenInterpretations: [NO_PERSONAL, NO_RANKING],
  }),
  claim('injury-prevention-stretching', {
    sourceIDs: ['E030'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the stretching trials of the same review, injury risk was about the same as without stretching.',
    population: 'Participants in the stretching subgroup of trials.', outcome: 'Sports injuries', comparator: 'Usual activity',
    effect: { type: 'ratio', kind: 'risk', value: 0.963, interval: ci95(0.846, 1.095), nullValue: 1 },
    sample: { studies: 25, totalParticipants: 26610, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['A subgroup of different trials', 'Not a head-to-head comparison with strength training'],
    forbiddenInterpretations: [NO_PERSONAL, NO_RANKING],
  }),
  claim('stretching-rom', {
    sourceIDs: ['E031'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Regular stretching increased range of motion on average, with results varying a lot between studies.',
    population: 'Healthy participants.', outcome: 'Range of motion', comparator: 'No stretching',
    effect: { type: 'standardized', metric: 'es', value: -1.002, interval: ci95(-1.165, -0.840), nullValue: 0,
      direction: 'Negative favours stretching (the source’s direction, kept as published)' },
    sample: { studies: 77, effects: 186, totalParticipants: null, totalParticipantsMissing: 'not_extracted', heterogeneityI2: 74.97 },
    limitations: ['Range of motion, not injury prevention', 'High heterogeneity', 'No best dose'],
    forbiddenInterpretations: [NO_PERSONAL, NO_CAUSAL],
  }),
  claim('plyometric-jump-adolescents', {
    sourceIDs: ['E032'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In adolescent athletes, jump training improved jump results on average.',
    population: 'Adolescent athletes.', outcome: 'Jump performance', comparator: 'Usual training',
    effect: { type: 'standardized', metric: 'smd', value: 0.648, interval: ci95(0.523, 0.772), nullValue: 0 },
    sample: { studies: 63, effects: 138, totalParticipants: 4904, outcomeParticipants: 4904, heterogeneityI2: 75.40 },
    limitations: ['Programs, sex and maturity vary', 'No dose follows from it'],
    forbiddenInterpretations: [NO_PERCENT, NO_YOUTH_DOSE],
  }),
  claim('hiit-young-athletes', {
    sourceIDs: ['E033'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Studies in young athletes compared interval training with several other ways of training; no single protocol was best.',
    population: 'Athletes aged 9–18.', limitations: ['Comparisons and sports differ', 'Not a reason to add conditioning'],
    forbiddenInterpretations: [NO_YOUTH_DOSE],
  }),
];
