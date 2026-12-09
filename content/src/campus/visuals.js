/**
 * Campus visuals, drawn natively by the app (Swift Charts for numbers, SwiftUI shapes
 * for diagrams). Every visual says what kind of thing it shows:
 *
 *   empirical    numbers from a study, each row tied to a chartable claim
 *   guidance     a recommended range (a band, never an error bar)
 *   illustrative made-up numbers for teaching (`synthetic: true`, the caption says so)
 *   concept      a diagram of an idea (no numbers, the caption says it is a teaching model)
 *
 * The build adds a text table to every visual (the accessible fallback) and checks
 * each empirical row against its claim, digit for digit.
 */

export const VISUALS = [
  {
    id: 'athle.visual.mcii-interval', legacyID: 'V001', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Wish, obstacle, plan: the average effect',
    caption: 'Goal attainment across 24 effects (15,907 people, mixed ages and goals). Not a percentage and not your personal benefit. The second row is a separate check for publication bias.',
    altText: 'Two estimates on a scale with zero marked as no difference. The main estimate is 0.336 with a 95 % confidence interval from 0.229 to 0.443. The publication-bias sensitivity estimate is 0.242, from 0.143 to 0.342. Both are above zero.',
    sourceIDs: ['E003'], claimIDs: ['athle.claim.mcii-goal-attainment', 'athle.claim.mcii-trim-and-fill'],
    populationLabel: 'Children and adults, many kinds of goals', limitationLabel: 'Signs of publication bias',
    panels: [{
      label: 'Hedges’ g', metric: 'g', nullValue: 0, scale: 'linear', units: null,
      rows: [
        { label: 'Main analysis', claimID: 'athle.claim.mcii-goal-attainment', value: 0.336, lower: 0.229, upper: 0.443, intervalType: 'confidence' },
        { label: 'Bias check (trim and fill)', claimID: 'athle.claim.mcii-trim-and-fill', value: 0.242, lower: 0.143, upper: 0.342, intervalType: 'confidence', sensitivity: true },
      ],
    }],
  },
  {
    id: 'athle.visual.monitoring-interval', legacyID: 'V002', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Checking your progress: the average effect',
    caption: 'Goal attainment in experiments (18,398 people in this analysis, 19,951 randomised overall). Supports reading research, not compulsory tracking.',
    altText: 'One estimate, d plus 0.40, with a 95 % confidence interval from 0.32 to 0.48, above the zero line.',
    sourceIDs: ['E005'], claimIDs: ['athle.claim.monitoring-goal-attainment'],
    populationLabel: 'Randomised participants, many goals', limitationLabel: 'Outcomes have different denominators',
    panels: [{
      label: 'Cohen’s d', metric: 'd', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Goal attainment', claimID: 'athle.claim.monitoring-goal-attainment', value: 0.40, lower: 0.32, upper: 0.48, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.protein-panels', legacyID: 'V003', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Protein supplements in adults who lift',
    caption: 'Extra change on top of resistance training, in healthy adults (49 studies, 1,863 people in the whole review; each outcome used a subset). Not a youth target, and fat-free mass is not all muscle.',
    altText: 'Two separate panels. Fat-free mass: 0.30 kilograms more on average, 95 % confidence interval 0.09 to 0.52. One-rep-max strength: 2.49 kilograms more, interval 0.64 to 4.33.',
    sourceIDs: ['E021'], claimIDs: ['athle.claim.protein-ffm', 'athle.claim.protein-1rm'],
    populationLabel: 'Healthy adults doing resistance training', limitationLabel: 'Adult averages; not a dose',
    panels: [
      { label: 'Fat-free mass', metric: 'meanDifference', nullValue: 0, scale: 'linear', units: 'kg',
        rows: [{ label: 'Extra fat-free mass', claimID: 'athle.claim.protein-ffm', value: 0.30, lower: 0.09, upper: 0.52, intervalType: 'confidence' }] },
      { label: 'One-rep max', metric: 'meanDifference', nullValue: 0, scale: 'linear', units: 'kg',
        rows: [{ label: 'Extra 1RM strength', claimID: 'athle.claim.protein-1rm', value: 2.49, lower: 0.64, upper: 4.33, intervalType: 'confidence' }] },
    ],
  },
  {
    id: 'athle.visual.injury-subgroups', legacyID: 'V004', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Two kinds of prevention trials',
    caption: 'Risk ratios from different groups of trials; 1 means no difference. Different study groups, not a head-to-head comparison, and never a personal injury forecast.',
    altText: 'Two separate panels on a ratio scale with 1 marked as no difference. Strength-training trials: risk ratio 0.315, 95 % confidence interval 0.207 to 0.480. Stretching trials: 0.963, interval 0.846 to 1.095, which crosses 1.',
    sourceIDs: ['E030'], claimIDs: ['athle.claim.injury-prevention-strength', 'athle.claim.injury-prevention-stretching'],
    populationLabel: 'Participants in prevention trials (subgroups)', limitationLabel: 'Subgroups are not comparable head to head',
    panels: [
      { label: 'Strength-training trials', metric: 'riskRatio', nullValue: 1, scale: 'log', units: null,
        rows: [{ label: 'Risk ratio', claimID: 'athle.claim.injury-prevention-strength', value: 0.315, lower: 0.207, upper: 0.480, intervalType: 'confidence' }] },
      { label: 'Stretching trials', metric: 'riskRatio', nullValue: 1, scale: 'log', units: null,
        rows: [{ label: 'Risk ratio', claimID: 'athle.claim.injury-prevention-stretching', value: 0.963, lower: 0.846, upper: 1.095, intervalType: 'confidence' }] },
    ],
  },
  {
    id: 'athle.visual.stretching-rom', legacyID: 'V005', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Stretching and range of motion',
    caption: 'Range of motion, not injuries: 77 studies, 186 effects in healthy people; the number of people was not extracted. In this source a negative number favours stretching. Results varied a lot (I² 75 %).',
    altText: 'One estimate of minus 1.002 with a 95 % confidence interval from minus 1.165 to minus 0.840, on the side of the zero line that favours stretching.',
    sourceIDs: ['E031'], claimIDs: ['athle.claim.stretching-rom'],
    populationLabel: 'Healthy participants', limitationLabel: 'Range of motion is not injury prevention',
    panels: [{
      label: 'Effect size (negative favours stretching)', metric: 'es', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Range of motion', claimID: 'athle.claim.stretching-rom', value: -1.002, lower: -1.165, upper: -0.840, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.plyometric-jump', legacyID: 'V006', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Jump training in teenage athletes',
    caption: 'Jump results across 63 studies (138 effects, 4,904 reported participants); the authors rated certainty moderate. Programs differ, so no dose follows from it.',
    altText: 'One standardised mean difference of 0.648 with a 95 % confidence interval from 0.523 to 0.772, above the zero line.',
    sourceIDs: ['E032'], claimIDs: ['athle.claim.plyometric-jump-adolescents'],
    populationLabel: 'Adolescent athletes', limitationLabel: 'Varied programs; no dose',
    panels: [{
      label: 'Standardised mean difference', metric: 'smd', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Jump outcomes', claimID: 'athle.claim.plyometric-jump-adolescents', value: 0.648, lower: 0.523, upper: 0.772, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.sleep-guidance', legacyID: 'V007', evidenceClass: 'guidance', chartType: 'guidance',
    title: 'A recommended range, not a study average',
    caption: 'What sleep doctors recommend, regularly, per 24 hours. A range for a population: it doesn’t diagnose one night.',
    altText: 'Three bands. Ages 13 to 18: 8 to 10 hours, highlighted. Ages 6 to 12: 9 to 12 hours. Adults: 7 hours or more.',
    sourceIDs: ['E013', 'E037'], claimIDs: ['athle.claim.sleep-teen-range', 'athle.claim.sleep-child-range', 'athle.claim.sleep-adult-minimum'],
    populationLabel: 'Healthy children, teenagers and adults', limitationLabel: 'Guidance ranges, not a diagnosis',
    units: 'hours',
    rows: [
      { label: 'Ages 13–18', claimID: 'athle.claim.sleep-teen-range', lower: 8, upper: 10, highlight: true },
      { label: 'Ages 6–12', claimID: 'athle.claim.sleep-child-range', lower: 9, upper: 12 },
      { label: 'Adults', claimID: 'athle.claim.sleep-adult-minimum', lower: 7, upper: null },
    ],
  },
  {
    id: 'athle.visual.phone-block-funnel', legacyID: 'V008', evidenceClass: 'empirical', chartType: 'counts',
    title: 'Who managed a two-week phone block',
    caption: 'Adult volunteers in one trial: 119 of 467 recruited (25.5 %) met its compliance rule. A participation chart, not a success chart and not a trial in teenagers.',
    altText: 'Three bars from the same 467 recruited adults: 467 recruited, 266 installed the blocking app, 119 met the compliance rule, which is 25.5 % of those recruited.',
    sourceIDs: ['E018'], claimIDs: ['athle.claim.phone-block-installed', 'athle.claim.phone-block-compliance'],
    populationLabel: 'Adult volunteers', limitationLabel: 'Motivated adults; adherence limits it',
    denominator: 467, denominatorLabel: 'recruited',
    rows: [
      { label: 'Recruited', value: 467 },
      { label: 'Installed the app', value: 266, claimID: 'athle.claim.phone-block-installed' },
      { label: 'Met the compliance rule', value: 119, claimID: 'athle.claim.phone-block-compliance' },
    ],
  },
  {
    id: 'athle.visual.strength-adults', legacyID: 'V010', evidenceClass: 'empirical', chartType: 'interval', advanced: true,
    title: 'Heavy training in adults',
    caption: 'Strength, adults only: heavy multi-set training 3+ times a week vs not training (the strength network had 5,097 adults; this comparison used a part of them). A credible interval from a Bayesian model. Not a youth program and not “the best” for everyone.',
    altText: 'One standardised mean difference of 1.60 with a 95 % credible interval from 1.38 to 1.82, above the zero line.',
    sourceIDs: ['E028'], claimIDs: ['athle.claim.strength-high-load-adults'],
    populationLabel: 'Healthy adults', limitationLabel: 'Adults only; not a youth prescription',
    panels: [{
      label: 'Standardised mean difference', metric: 'smd', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Strength vs no exercise', claimID: 'athle.claim.strength-high-load-adults', value: 1.60, lower: 1.38, upper: 1.82, intervalType: 'credible' }],
    }],
  },
  {
    id: 'athle.visual.caffeine-sleep', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Caffeine and the next night',
    caption: 'Total sleep time in adults (37 effects, 340 people), shown as a signed difference: the source says “45.3 minutes less”. No personal cut-off and no caffeine advice for teenagers.',
    altText: 'One estimate of minus 45.3 minutes with a 95 % confidence interval from minus 61.5 to minus 29.0 minutes, below the zero line.',
    sourceIDs: ['E038'], claimIDs: ['athle.claim.caffeine-sleep'],
    populationLabel: 'Adults', limitationLabel: 'Dose and timing vary',
    panels: [{
      label: 'Total sleep time', metric: 'meanDifference', nullValue: 0, scale: 'linear', units: 'min',
      rows: [{ label: 'Caffeine vs none', claimID: 'athle.claim.caffeine-sleep', value: -45.3, lower: -61.5, upper: -29.0, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.future-self-map', legacyID: 'V011', evidenceClass: 'concept', chartType: 'cards', editable: true,
    title: 'From something you care about to a next step',
    caption: 'A planning example, not a prediction. Type if you like: nothing is saved.',
    altText: 'Three cards joined by arrows: something I care about, an obstacle I can name, one next action.',
    sourceIDs: [], claimIDs: [],
    cards: [
      { title: 'Something I care about', placeholder: 'Getting a quicker first step' },
      { title: 'An obstacle I can name', placeholder: 'I forget to ask what to work on' },
      { title: 'One next action', placeholder: 'Ask my coach for one cue after Thursday’s practice' },
    ],
  },
  {
    id: 'athle.visual.hrv-missing-day', legacyID: 'V012', evidenceClass: 'illustrative', chartType: 'series', synthetic: true,
    title: 'Seven mornings, one missing',
    caption: 'Illustrative numbers, not real data and not yours. The line breaks where a morning is missing; there are no good or bad zones.',
    altText: 'Made-up HRV readings in milliseconds over seven days: 52, 49, missing, 55, 47, 51, 50. The line has a gap on day three. A note on day five says the watch changed.',
    sourceIDs: [], claimIDs: [],
    units: 'ms',
    points: [
      { label: 'Day 1', value: 52 }, { label: 'Day 2', value: 49 }, { label: 'Day 3', value: null },
      { label: 'Day 4', value: 55 }, { label: 'Day 5', value: 47, note: 'New watch' }, { label: 'Day 6', value: 51 }, { label: 'Day 7', value: 50 },
    ],
  },
  {
    id: 'athle.visual.relative-absolute', legacyID: 'V013', evidenceClass: 'illustrative', chartType: 'iconArray', synthetic: true,
    title: '“Cuts risk by half”',
    caption: 'Illustrative counts, not real data. Half as many is a 50 % relative drop; it is also just 1 fewer in 100 people.',
    altText: 'Two groups of 100 marks. In the first, 2 marks are highlighted. In the second, 1 mark is highlighted.',
    sourceIDs: [], claimIDs: [],
    panels: [{ label: 'Group A', total: 100, marked: 2 }, { label: 'Group B', total: 100, marked: 1 }],
  },
  {
    id: 'athle.visual.plan-check', evidenceClass: 'concept', chartType: 'flow',
    title: 'Has something changed?',
    caption: 'A teaching model for thinking, not a measured rule of your body.',
    altText: 'Start at the original plan. Ask whether something relevant has changed. If not, keep it. If yes, review it with your check-in or Tell ATHLE. If there is pain or illness, the safety route comes first.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Original plan' }, { title: 'Has something relevant changed?' }],
    branches: [
      { label: 'No', title: 'Keep it' },
      { label: 'Yes', title: 'Review it: check-in or Tell ATHLE' },
      { label: 'Pain or illness', title: 'Safety route first', safety: true },
    ],
  },
  {
    id: 'athle.visual.reset-steps', evidenceClass: 'concept', chartType: 'flow',
    title: 'A reset in four steps',
    caption: 'A routine to try in practice. A teaching model, not a guarantee.',
    altText: 'Four steps in a row: notice, orient, cue, next action.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Notice', text: '“That was a turnover.”' },
      { title: 'Orient', text: 'Position, target, teammate' },
      { title: 'Cue', text: 'One short task word' },
      { title: 'Next action', text: 'Do the next job' },
    ],
  },
  {
    id: 'athle.visual.know-cannot-know', evidenceClass: 'concept', chartType: 'columns',
    title: 'What you know, and what nobody knows yet',
    caption: 'An example to fill in your own way. A teaching model; there is no confidence meter.',
    altText: 'Two columns. What I know: I have rehearsed my opening, I know my equipment, I have a cue from my coach. What I cannot know yet: the score, how the other team plays, how I will feel at the start.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'What I know', items: ['I’ve rehearsed my opening', 'I know my equipment', 'I have a cue from my coach'] },
      { title: 'What I can’t know yet', items: ['The result', 'How the other side plays', 'How I’ll feel at the start'] },
    ],
  },
  {
    id: 'athle.visual.roles', evidenceClass: 'concept', chartType: 'circles',
    title: 'More than one role',
    caption: 'Equal circles, no ranking and no score. An example; your circles can stay empty.',
    altText: 'Six equal circles labelled friend, student, teammate, sibling, beginner at something, someone who makes others laugh.',
    sourceIDs: [], claimIDs: [],
    labels: ['Friend', 'Student', 'Teammate', 'Sibling', 'Beginner at something', 'Makes others laugh'],
  },
  {
    id: 'athle.visual.food-jobs', evidenceClass: 'concept', chartType: 'columns',
    title: 'What food does',
    caption: 'A teaching map: no ratings, portions or meal plans.',
    altText: 'Four jobs of food: growing, moving and training, repair, everyday life and learning.',
    sourceIDs: [], claimIDs: [],
    columns: [{ title: 'Food helps with', items: ['Growing', 'Moving and training', 'Repair', 'Everyday life and learning'] }],
  },
  {
    id: 'athle.visual.two-paths', evidenceClass: 'concept', chartType: 'flow',
    title: 'Two different situations',
    caption: 'A teaching model: not a symptom score and not a screening test.',
    altText: 'Social pressure leads to a boundary, support or leaving. A possible emergency leads straight to emergency help.',
    sourceIDs: [], claimIDs: [],
    steps: [],
    branches: [
      { label: 'Social pressure', title: 'Boundary · support · leave' },
      { label: 'Can’t be woken, breathing oddly', title: 'Emergency help now', safety: true },
    ],
  },
  {
    id: 'athle.visual.goal-to-exercise', evidenceClass: 'concept', chartType: 'flow',
    title: 'From a goal to an exercise',
    caption: 'A reasoning framework, a teaching model: it can’t find a single thing holding you back.',
    altText: 'Goal, then the quality that matters, then a training method, then an exercise, then the right dose for today, then check again.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Goal' }, { title: 'Quality that matters' }, { title: 'Method' }, { title: 'Exercise' }, { title: 'Dose for today' }, { title: 'Check again' }],
  },
  {
    id: 'athle.visual.two-session-jobs', evidenceClass: 'concept', chartType: 'columns',
    title: 'Two sessions, two jobs',
    caption: 'An example of two purposes, a teaching model: no made-up gains.',
    altText: 'Two columns. Quality attempts: few fast reps, full rest, stop while still fast. Fatigue tolerance: repeated efforts, short rest, it is meant to get hard.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Quality attempts', items: ['A few fast reps', 'Full rest between', 'Stop while still fast'] },
      { title: 'Fatigue tolerance', items: ['Repeated efforts', 'Short rest', 'Meant to get hard'] },
    ],
  },
  {
    id: 'athle.visual.week-map', evidenceClass: 'illustrative', chartType: 'columns', synthetic: true,
    title: 'One made-up week',
    caption: 'Illustrative events, not your plan: no load number or risk score comes from it.',
    altText: 'An example week. Monday school and gym. Tuesday school and a hard practice with lots of sprinting. Wednesday school and easy movement. Thursday practice. Friday rest. Saturday game.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Mon–Wed', items: ['Mon · gym', 'Tue · hard practice, lots of sprints', 'Wed · easy movement'] },
      { title: 'Thu–Sat', items: ['Thu · practice', 'Fri · rest', 'Sat · game'] },
    ],
  },
  {
    id: 'athle.visual.freeze-frame', evidenceClass: 'illustrative', chartType: 'pitch', synthetic: true,
    title: 'Freeze the moment',
    caption: 'An illustrative scene from no sport in particular: your team’s rules and your coach come first.',
    altText: 'A top-down scene. You have the ball near the middle. A teammate is open to your left. One opponent is closing in from the front. There is a little space ahead.',
    sourceIDs: [], claimIDs: [],
    players: [
      { label: 'You', x: 0.5, y: 0.62, side: 'you' },
      { label: 'Teammate', x: 0.2, y: 0.5, side: 'team' },
      { label: 'Opponent', x: 0.55, y: 0.4, side: 'opponent' },
      { label: 'Opponent', x: 0.82, y: 0.3, side: 'opponent' },
    ],
    space: { x: 0.62, y: 0.22, label: 'Space' },
  },
];
