/**
 * Campus expansion batch: psychology. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: E320–E379 (see batches/README.md).
 *
 * Every source below was checked against its own abstract on 9 December 2026
 * (PubMed / Europe PMC, or the publisher abstract via Semantic Scholar where PubMed
 * has no record). Numbers are as the abstract states them; what the abstract
 * doesn't give stays null with a reason. Scenario people are made up.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const mental = { minAge: 13 };
const NO_PERCENT = 'no_percentage_conversion';
const NO_PERSONAL = 'no_personal_prediction';
const NO_CAUSAL = 'no_causal_language';
const NO_RANKING = 'no_head_to_head_ranking';
const NO_PREVALENCE = 'no_prevalence';

function source(id, fields) {
  return {
    id,
    revision: 1,
    accessDate: CHECKED,
    reviewState: 'source_checked',
    retractionStatus: 'none_known',
    corrections: [],
    doi: null,
    pmid: null,
    studyCount: null,
    studyCountMissing: 'not_applicable',
    participantCount: null,
    participantCountMissing: 'not_applicable',
    countScope: null,
    ...fields,
  };
}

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

const QUAL = { effect: null, chartable: false };
const ci95 = (lower, upper) => ({ type: 'confidence', level: 0.95, lower, upper });

const sources = [
  source('E320', {
    authors: 'Simonsmeier, Andronie, Buecker & Frank', year: 2020, title: 'The effects of imagery interventions in sports: a meta-analysis',
    url: 'https://doi.org/10.1080/1750984X.2020.1780627', doi: '10.1080/1750984X.2020.1780627',
    kind: 'meta_analysis', design: 'Meta-analysis (International Review of Sport and Exercise Psychology)',
    population: 'People in sport imagery intervention studies; ages and levels vary.',
    studyCount: null, studyCountMissing: 'not_extracted', participantCount: null, participantCountMissing: 'not_extracted',
    countScope: 'Study and participant counts are in the full text, not the abstract',
    finding: 'Overall effect d = 0.431 (95 % CI 0.298 to 0.563) across sport outcomes. Imagery improved motor performance, motivational and affective outcomes; imagery plus physical practice beat physical practice alone; more intense imagery training went with larger effects.',
    limitation: 'An average across very different studies and outcomes; read with the newer credibility review (E009). Says nothing about any one athlete.',
  }),
  source('E321', {
    authors: 'Rupprecht, Tran & Gröpel', year: 2021, title: 'The effectiveness of pre-performance routines in sports: a meta-analysis',
    url: 'https://doi.org/10.1080/1750984X.2021.1944271', doi: '10.1080/1750984X.2021.1944271',
    kind: 'meta_analysis', design: 'Three-level meta-analysis (International Review of Sport and Exercise Psychology)',
    population: 'Athletes in routine intervention studies, lab and competition, with and without pressure.',
    studyCount: null, studyCountMissing: 'not_extracted', participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '112 effect sizes from pre–post and experimental designs; study and participant counts not in the abstract',
    finding: 'Pre–post designs: SMC 0.31 (95 % CI 0.18 to 0.44). Experimental designs: low pressure g = 0.64 (95 % CI 0.45 to 0.83); pressurised g = 0.70 (95 % CI 0.24 to 1.16). Not moderated by type of routine, age, gender, skill level or intervention characteristics.',
    limitation: 'The pressure estimate is wide; mixed designs; one review’s estimate, read with E009 on overall credibility.',
  }),
  source('E322', {
    authors: 'Hill & Curran', year: 2016, title: 'Multidimensional Perfectionism and Burnout: A Meta-Analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26231736/', pmid: '26231736', doi: '10.1177/1088868315596286',
    kind: 'meta_analysis', design: 'Meta-analysis of correlational studies',
    population: 'People at work, in sport and in education (not only athletes).',
    studyCount: 43, studyCountMissing: null, participantCount: 9838, participantCountMissing: null,
    countScope: '43 studies, N = 9,838, 663 effect sizes',
    finding: 'Perfectionistic strivings had small negative or non-significant relationships with burnout; perfectionistic concerns had medium-to-large and medium positive relationships with burnout.',
    limitation: 'Associations, not causes; mostly cross-sectional; three domains pooled.',
  }),
  source('E323', {
    authors: 'Hill, Mallinson-Howard & Jowett', year: 2018, title: 'Multidimensional Perfectionism in Sport: A Meta-Analytical Review',
    url: 'https://doi.org/10.1037/spy0000125', doi: '10.1037/spy0000125',
    kind: 'meta_analysis', design: 'Meta-analytical review (Sport, Exercise, and Performance Psychology)',
    population: 'Athletes in correlational studies.',
    studyCount: 52, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '52 studies, 697 effect sizes, 29 criterion variables',
    finding: 'Perfectionistic concerns related to maladaptive motivation and wellbeing and were unrelated to performance; perfectionistic strivings were mixed, with a small-to-medium relationship with better performance.',
    limitation: 'Associations only; strivings are described by the authors as complex and ambiguous.',
  }),
  source('E324', {
    authors: 'Madigan, Olsson, Hill & Curran', year: 2022, title: 'Athlete Burnout Symptoms Are Increasing: A Cross-Temporal Meta-Analysis of Average Levels From 1997 to 2019',
    url: 'https://pubmed.ncbi.nlm.nih.gov/35320777/', pmid: '35320777', doi: '10.1123/jsep.2020-0291',
    kind: 'meta_analysis', design: 'Cross-temporal meta-analysis',
    population: 'Athletes in studies published from 1997 to 2019.',
    studyCount: 91, studyCountMissing: null, participantCount: 21012, participantCountMissing: null,
    countScope: '91 studies, N = 21,012, 396 effect sizes',
    finding: 'Average levels of reduced sense of athletic accomplishment and sport devaluation increased over the two decades.',
    limitation: 'Compares study averages over time; says nothing about how many athletes have burnout or about any individual.',
  }),
  source('E325', {
    authors: 'Fincham, Strauss, Montero-Marin & Cavanagh', year: 2023, title: 'Effect of breathwork on stress and mental health: A meta-analysis of randomised-controlled trials',
    url: 'https://pubmed.ncbi.nlm.nih.gov/36624160/', pmid: '36624160', doi: '10.1038/s41598-022-27247-y',
    kind: 'meta_analysis', design: 'Meta-analysis of randomised controlled trials',
    population: 'Adults (not specifically athletes or teenagers).',
    studyCount: 12, studyCountMissing: null, participantCount: 785, participantCountMissing: null,
    countScope: 'Primary outcome (self-reported stress): 12 trials, 785 adults. Anxiety k = 20, depressive symptoms k = 18.',
    finding: 'Self-reported stress g = −0.35 (95 % CI −0.55 to −0.14), lower than controls. Anxiety g = −0.32; depressive symptoms g = −0.40.',
    limitation: 'Most studies at moderate risk of bias; adults; self-report; the authors warn against hype. Not a treatment for anxiety.',
  }),
  source('E326', {
    authors: 'Bühlmayer, Birrer, Röthlin, Faude & Donath', year: 2017, title: 'Effects of Mindfulness Practice on Performance-Relevant Parameters and Performance Outcomes in Sports: A Meta-Analytical Review',
    url: 'https://pubmed.ncbi.nlm.nih.gov/28664327/', pmid: '28664327', doi: '10.1007/s40279-017-0752-9',
    kind: 'meta_analysis', design: 'Meta-analytical review of randomised and non-randomised controlled studies',
    population: 'Healthy sporty participants over 15 years of age.',
    studyCount: 9, studyCountMissing: null, participantCount: 290, participantCountMissing: null,
    countScope: '9 trials, 290 participants',
    finding: 'Mindfulness practice raised mindfulness scores and psychological performance surrogates; performance outcomes improved in shooting and dart throwing.',
    limitation: 'Few, small trials of fair quality; performance results only in precision sports; mindfulness is related to, but not the same as, acceptance work.',
  }),
  source('E327', {
    authors: 'Mountjoy et al.', year: 2016, title: 'International Olympic Committee consensus statement: harassment and abuse (non-accidental violence) in sport',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27118273/', pmid: '27118273', doi: '10.1136/bjsports-2016-096121',
    kind: 'guidance', design: 'Consensus statement',
    population: 'Athletes of all ages and the organisations around them.',
    finding: 'All athletes have a right to safe sport; psychological abuse is at the core of other forms; bullying and hazing are mechanisms of harassment; athletes can also be perpetrators; cultures of secrecy and deference let abuse continue.',
    limitation: 'Guidance; not a prevalence figure for any team and not a way to judge a single situation from outside.',
  }),
  source('E328', {
    authors: 'Chua, Jimenez-Diaz, Lewthwaite, Kim & Wulf', year: 2021, title: 'Superiority of external attentional focus for motor performance and learning: Systematic reviews and meta-analyses',
    url: 'https://pubmed.ncbi.nlm.nih.gov/34843301/', pmid: '34843301', doi: '10.1037/bul0000335',
    kind: 'meta_analysis', design: 'Systematic reviews and meta-analyses',
    population: 'People of different ages, health conditions and skill levels learning or performing motor skills.',
    studyCount: 73, studyCountMissing: null, participantCount: 1824, participantCountMissing: null,
    countScope: 'performance: 73 studies, 1,824 participants; learning: 40 studies, 1,274 participants',
    finding: 'An external focus (on the movement’s effect) beat an internal focus (on body parts) for performance, g = 0.264 (95 % CI 0.217–0.310), retention, g = 0.583 (0.425–0.741), and transfer, g = 0.584 (0.325–0.842); age, health and skill level did not moderate it.',
    limitation: 'Did not correct the averages for publication bias; a later re-analysis of the same data (E329) found the corrected effects negligible.',
  }),
  source('E329', {
    authors: 'McKay, Corson, Seedu, De Faveri, Hasan, Arnold, Adams & Carter', year: 2024, title: 'Reporting bias, not external focus: A robust Bayesian meta-analysis and systematic review of the external focus of attention literature',
    url: 'https://pubmed.ncbi.nlm.nih.gov/39480294/', pmid: '39480294', doi: '10.1037/bul0000451',
    kind: 'meta_analysis', design: 'Robust Bayesian re-analysis of earlier meta-analytic data',
    population: 'The studies in the earlier external-focus meta-analyses.',
    studyCount: null, studyCountMissing: 'not_extracted', participantCountMissing: 'not_extracted',
    finding: 'Moderate to strong evidence of publication bias in every analysis; after correcting for it, mean effects were negligible, g = 0.01 (performance), 0.15 (retention), 0.09 (transfer); clear heterogeneity, so the effect of attentional focus seems to depend on unknown context.',
    limitation: 'A re-analysis with modelling choices of its own; it doesn’t show external cues are harmful, only that the average benefit is uncertain.',
  }),
  source('E330', {
    authors: 'Wisniewski, Zierer & Hattie', year: 2020, title: 'The Power of Feedback Revisited: A Meta-Analysis of Educational Feedback Research',
    url: 'https://pubmed.ncbi.nlm.nih.gov/32038429/', pmid: '32038429', doi: '10.3389/fpsyg.2019.03087',
    kind: 'meta_analysis', design: 'Random-effects meta-analysis',
    population: 'Students in education research; not specifically athletes.',
    studyCount: 435, studyCountMissing: null, participantCount: null, participantCountMissing: 'approximate_only',
    countScope: '435 studies, 994 effects, more than 61,000 participants',
    finding: 'Feedback had a medium average effect on learning (d = 0.48) with large heterogeneity; its impact depended strongly on the information it carried, and it was higher for cognitive and motor skill outcomes than for motivational and behavioural ones.',
    limitation: 'School and university learning; feedback is many different things, so one average hides a wide spread.',
  }),
  source('E331', {
    authors: 'Fransen, Vanbeselaere, De Cuyper, Vande Broek & Boen', year: 2014, title: 'The myth of the team captain as principal leader: extending the athlete leadership classification within sport teams',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24660668/', pmid: '24660668', doi: '10.1080/02640414.2014.891291',
    kind: 'observational', design: 'Online survey',
    population: 'Players and coaches in nine team sports in Flanders (Belgium), all levels.',
    studyCount: 1, studyCountMissing: null, participantCount: 4451, participantCountMissing: null,
    countScope: '4,451 participants: 3,193 players and 1,258 coaches',
    finding: 'Four leadership roles (task, motivational, social, external) were seen as distinct; 44 % of participants did not see their captain as the main leader in any of the four roles; leadership was spread across the team.',
    limitation: 'Perceptions in one survey in one region; it shows who people see as leaders, not what makes teams win.',
  }),
  source('E332', {
    authors: 'Gardner, Magee & Vella', year: 2017, title: 'Enjoyment and Behavioral Intention Predict Organized Youth Sport Participation and Dropout',
    url: 'https://pubmed.ncbi.nlm.nih.gov/28682655/', pmid: '28682655', doi: '10.1123/jpah.2016-0572',
    kind: 'observational', design: 'Prospective cohort with one-year follow-up',
    population: 'Regular youth sport participants, mean age 13.01 at baseline.',
    studyCount: 1, studyCountMissing: null, participantCount: 327, participantCountMissing: null,
    countScope: '327 at baseline; 247 still in their main sport and 26 dropped out after one year',
    finding: 'Enjoyment and intentions to continue were both linked with less dropout a year later; before they were added, age, parental support, coach–athlete relationship and peer acceptance were linked with dropout, and peer acceptance stayed linked afterwards.',
    limitation: 'One cohort and an association; few dropouts, so estimates are imprecise.',
  }),
];

const claims = [
  claim('self-talk-moderators', {
    sourceIDs: ['E007'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Self-talk helped more for fine than for gross motor tasks and for new than for well-learned tasks; instructional self-talk helped more than motivational self-talk on fine tasks; interventions that trained the self-talk helped more.',
    population: 'People doing sport and exercise tasks.',
    limitations: ['Moderator analyses across an older literature', 'Read with the newer credibility review'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL, NO_RANKING],
  }),
  claim('imagery-overall', {
    sourceIDs: ['E320'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Imagery interventions improved sport outcomes on average; imagery added to physical practice beat physical practice alone.',
    population: 'People in sport imagery studies; ages and levels vary.',
    outcome: 'Sport-specific outcomes (performance, motivation, affect)', comparator: 'Control conditions in each study',
    effect: { type: 'standardized', metric: 'd', value: 0.431, interval: ci95(0.298, 0.563), nullValue: 0 },
    sample: { totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['Pools different outcomes', 'Study count and N not in the abstract', 'Read with the credibility review'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('ppr-low-pressure', {
    sourceIDs: ['E321'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In experiments without added pressure, athletes using a pre-performance routine performed better on average than comparison groups.',
    population: 'Athletes in routine intervention experiments.', outcome: 'Sport performance', comparator: 'No routine',
    effect: { type: 'standardized', metric: 'g', value: 0.64, interval: ci95(0.45, 0.83), nullValue: 0 },
    sample: { effects: 112, totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['Subgroup of a three-level model', 'Lab and field designs mixed'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('ppr-pressure', {
    sourceIDs: ['E321'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In experiments under pressure, athletes using a pre-performance routine performed better on average, with a wide interval.',
    population: 'Athletes in routine intervention experiments under pressure.', outcome: 'Sport performance under pressure', comparator: 'No routine',
    effect: { type: 'standardized', metric: 'g', value: 0.70, interval: ci95(0.24, 1.16), nullValue: 0 },
    sample: { effects: 112, totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['Wide interval', 'Fewer pressure studies'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL, NO_RANKING],
  }),
  claim('perfectionism-burnout', {
    sourceIDs: ['E322'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Perfectionistic concerns (fear of mistakes and of others’ judgement) went with more burnout; perfectionistic strivings (high personal standards) did not, or went with slightly less.',
    population: 'People at work, in sport and in education.',
    sample: { studies: 43, totalParticipants: 9838 },
    limitations: ['Associations, not causes', 'Not only athletes'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERCENT, NO_PERSONAL],
  }),
  claim('perfectionism-sport', {
    sourceIDs: ['E323'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In athletes, perfectionistic concerns went with worse motivation and wellbeing and were unrelated to performance; strivings were mixed.',
    population: 'Athletes in correlational studies.',
    limitations: ['Associations only', 'Strivings complex and ambiguous'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERCENT],
  }),
  claim('burnout-rising', {
    sourceIDs: ['E324'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Average athlete burnout symptoms, especially a reduced sense of accomplishment and devaluing the sport, rose in studies from 1997 to 2019.',
    population: 'Athletes in published studies.',
    sample: { studies: 91, totalParticipants: 21012 },
    limitations: ['Study averages over time', 'Not a prevalence and not about any individual'],
    forbiddenInterpretations: [NO_PREVALENCE, NO_PERSONAL, NO_PERCENT],
  }),
  claim('breathwork-stress', {
    sourceIDs: ['E325'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In randomised trials with adults, breathwork went with lower self-reported stress than control conditions, on average.',
    population: 'Adults; not specifically athletes or teenagers.', outcome: 'Self-reported stress', comparator: 'Non-breathwork controls',
    effect: { type: 'standardized', metric: 'g', value: -0.35, interval: ci95(-0.55, -0.14), nullValue: 0 },
    sample: { studies: 12, totalParticipants: 785, outcomeParticipants: 785 },
    limitations: ['Moderate risk of bias in most studies', 'Adults, self-report', 'Not a treatment for anxiety'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('mindfulness-sport', {
    sourceIDs: ['E326'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'A small set of trials found mindfulness practice raised mindfulness and some psychological measures in athletes, with performance gains reported only in shooting and darts.',
    population: 'Healthy sporty people over 15.',
    sample: { studies: 9, totalParticipants: 290 },
    limitations: ['Few, small trials', 'Precision sports only for performance'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('safe-sport', {
    sourceIDs: ['E327'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Every athlete has a right to sport that is respectful and free from harassment and abuse, including psychological abuse, bullying and hazing; secrecy lets it continue.',
    population: 'Athletes of all ages and their sport organisations.',
    limitations: ['Guidance, not a way to judge one situation from outside'],
  }),
  claim('external-focus', {
    sourceIDs: ['E328'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'contested',
    statement: 'Across 73 studies with 1,824 participants, focusing on the movement’s effect rather than on body parts went with better motor performance on average, and with better learning in 40 studies.',
    population: 'People of different ages, health conditions and skill levels.', outcome: 'Motor performance', comparator: 'Internal focus on body movements',
    effect: { type: 'standardized', metric: 'g', value: 0.264, interval: ci95(0.217, 0.310), nullValue: 0 },
    sample: { studies: 73, totalParticipants: 1824 },
    limitations: ['Not corrected for publication bias', 'Mostly short lab tasks'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('external-focus-bias', {
    sourceIDs: ['E329'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'contested',
    statement: 'A re-analysis of the same literature found strong signs of publication bias; after correcting for it, the average advantage of an external focus was negligible and the effect varied with unknown context.',
    population: 'Studies in earlier external-focus meta-analyses.',
    limitations: ['A re-analysis with its own modelling choices', 'Doesn’t show external cues are harmful'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('feedback-information', {
    sourceIDs: ['E330'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Across 435 studies, feedback helped students learn on average, but the effect varied widely: it depended strongly on how much information the feedback carried, and was larger for cognitive and motor skills than for motivation or behaviour.',
    population: 'Students in education research.', outcome: 'Learning', comparator: 'Less or no feedback',
    effect: { type: 'standardized', metric: 'd', value: 0.48, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { studies: 435, totalParticipants: null, totalParticipantsMissing: 'approximate_only' },
    limitations: ['Classrooms, not sport', 'Large heterogeneity'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('leadership-shared', {
    sourceIDs: ['E331'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In a survey of 4,451 players and coaches in nine team sports, 44 % did not see their captain as the main leader in any of four roles (task, motivational, social, external); leadership was spread across the team.',
    population: 'Players and coaches in Flemish team sports.',
    sample: { studies: 1, totalParticipants: 4451 },
    limitations: ['Perceptions in one survey', 'One region'],
    forbiddenInterpretations: [NO_PREVALENCE, NO_CAUSAL],
  }),
  claim('enjoyment-dropout', {
    sourceIDs: ['E332'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In 327 regular youth sport players (mean age 13.01), 26 had dropped out a year later; those who enjoyed their sport more and intended to continue were less likely to drop out, and feeling accepted by peers mattered too.',
    population: 'Youth sport participants around age 13.',
    sample: { studies: 1, totalParticipants: 327 },
    limitations: ['One cohort', 'Associations', 'Few dropouts'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL, NO_PREVALENCE],
  }),
];

const visuals = [
  {
    id: 'athle.visual.control-map', evidenceClass: 'concept', chartType: 'columns',
    title: 'Control, influence, neither',
    caption: 'A teaching map. Where something sits can change with the situation; there is no score.',
    altText: 'Three columns. I control: my preparation, my attention and effort, how I respond to a mistake, what I ask. I can influence: how my coach sees my work, how the team plays together, the selection conversation. I can’t control: the selection decision, opponents, officials and weather.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'I control', items: ['My preparation', 'My attention and effort', 'How I respond to a mistake', 'What I ask'] },
      { title: 'I can influence', items: ['How my coach sees my work', 'How the team plays together', 'The selection conversation'] },
      { title: 'I can’t control', items: ['The selection decision', 'Opponents', 'Officials and weather'] },
    ],
  },
  {
    id: 'athle.visual.breath-check', evidenceClass: 'concept', chartType: 'flow',
    title: 'A breath as an option',
    caption: 'A teaching model, not a treatment. Comfortable breathing only; there are no breath holds.',
    altText: 'Notice tension, let one slow comfortable breath out, then go back to the task. If you feel dizzy or tingly, stop and breathe normally. If breathing is hard or there is chest pain, get help now.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Notice tension' }, { title: 'One slow, comfortable breath out' }, { title: 'Back to the task' }],
    branches: [
      { label: 'Feels fine', title: 'Keep it as one option' },
      { label: 'Dizzy or tingly', title: 'Stop, breathe normally, use another reset' },
      { label: 'Hard to breathe or chest pain', title: 'Get help now', safety: true },
    ],
  },
  {
    id: 'athle.visual.thought-action', evidenceClass: 'concept', chartType: 'flow',
    title: 'A thought, then a choice',
    caption: 'A teaching model: the thought can stay while you choose the next action.',
    altText: 'A thought shows up, for example I might fail. Notice it as a thought. Ask what matters in this moment. Choose one action that fits.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'A thought shows up', text: '“I might mess this up.”' },
      { title: 'Notice it', text: '“I’m having the thought that…”' },
      { title: 'What matters now?', text: 'My role, my target' },
      { title: 'One action', text: 'The next useful thing' },
    ],
  },
  {
    id: 'athle.visual.whose-choice', evidenceClass: 'concept', chartType: 'columns',
    title: 'Their hopes, your choices, your safety',
    caption: 'An example to sort your own way. A teaching map, not a judgement of anyone in your life.',
    altText: 'Three columns. Their hopes: a parent wants a scholarship, a coach wants you in every session. My choices: how much I care about the goal, what I ask for, which sports I play. Not up for trade: pain gets checked, sleep and school, respect.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Their hopes', items: ['A parent hopes for a scholarship', 'A coach wants you at everything', 'Friends expect you to stay'] },
      { title: 'My choices', items: ['What the goal means to me', 'What I ask for', 'How I spend my free time'] },
      { title: 'Not up for trade', items: ['Pain gets checked', 'Being spoken to with respect', 'Asking for help'] },
    ],
  },
  {
    id: 'athle.visual.behaviour-effect-request', evidenceClass: 'concept', chartType: 'flow',
    title: 'Behaviour, effect, request',
    caption: 'A teaching model for one conversation, not a script you must follow word for word.',
    altText: 'Three steps. Behaviour: what you saw or heard. Effect: what it did to you or the play. Request: one thing you’d like next time.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Behaviour', text: 'What I saw or heard' },
      { title: 'Effect', text: 'What it did to me or the play' },
      { title: 'Request', text: 'One thing for next time' },
    ],
  },
  {
    id: 'athle.visual.debrief-steps', evidenceClass: 'concept', chartType: 'flow',
    title: 'A short debrief',
    caption: 'A planning example: a few questions, not a replay of everything.',
    altText: 'Four steps after some time has passed: what happened, what I chose, what was outside my control, one experiment for next time.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'What happened', text: 'Facts, plain words' },
      { title: 'What I chose', text: 'Decisions and preparation' },
      { title: 'Outside my control', text: 'Name it, then leave it' },
      { title: 'One experiment', text: 'For the next practice' },
    ],
  },
  {
    id: 'athle.visual.standards-fear', evidenceClass: 'concept', chartType: 'columns',
    title: 'A high standard or a fear of mistakes',
    caption: 'A teaching map of two things that can look alike from outside.',
    altText: 'Two columns. A high standard: I aim for excellent, I learn from errors, a good-enough rep counts, rest is part of the plan. Fear of mistakes: any error ruins it, I replay it for days, I worry what others think, rest feels like failing.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'A high standard', items: ['I aim for excellent', 'An error is information', 'A good-enough rep counts', 'Rest is part of the plan'] },
      { title: 'Fear of mistakes', items: ['Any error ruins it', 'I replay it for days', 'I worry what others think', 'Rest feels like failing'] },
    ],
  },
  {
    id: 'athle.visual.self-talk-swap', evidenceClass: 'concept', chartType: 'columns',
    title: 'Instead of, try',
    caption: 'An example: your words will fit your sport and your voice.',
    altText: 'Two columns. Instead of: don’t double fault, don’t mess up, I’m useless. Try: loose arm, high toss; eyes on my player; next ball, I’ve got this.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Instead of', items: ['“Don’t double fault.”', '“Don’t mess up.”', '“I’m useless.”'] },
      { title: 'Try', items: ['“Loose arm, high toss.”', '“Eyes on my player.”', '“Next ball. I’ve got this.”'] },
    ],
  },
  {
    id: 'athle.visual.ppr-interval', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Routines in experiments: the average effect',
    caption: 'Two conditions from one meta-analysis of 112 effect sizes. Not a percentage, not your personal benefit and not a ranking of the conditions; the pressure estimate is very uncertain.',
    altText: 'Two estimates above the zero line. Low pressure: g 0.64, 95 % confidence interval 0.45 to 0.83. Under pressure: g 0.70, 95 % confidence interval 0.24 to 1.16, much wider.',
    sourceIDs: ['E321'], claimIDs: ['athle.claim.ppr-low-pressure', 'athle.claim.ppr-pressure'],
    populationLabel: 'Athletes in routine experiments', limitationLabel: 'Wide interval under pressure; mixed designs',
    panels: [{
      label: 'Hedges’ g', metric: 'g', nullValue: 0, scale: 'linear', units: null,
      rows: [
        { label: 'Low pressure', claimID: 'athle.claim.ppr-low-pressure', value: 0.64, lower: 0.45, upper: 0.83, intervalType: 'confidence' },
        { label: 'Under pressure', claimID: 'athle.claim.ppr-pressure', value: 0.70, lower: 0.24, upper: 1.16, intervalType: 'confidence' },
      ],
    }],
  },
  {
    id: 'athle.visual.imagery-interval', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Imagery: the average effect',
    caption: 'Pooled across many sport outcomes. Not a percentage and not what imagery will do for you.',
    altText: 'One estimate, d 0.431, with a 95 % confidence interval from 0.298 to 0.563, above the zero line.',
    sourceIDs: ['E320'], claimIDs: ['athle.claim.imagery-overall'],
    populationLabel: 'People in sport imagery studies', limitationLabel: 'Different outcomes pooled',
    panels: [{
      label: 'Cohen’s d', metric: 'd', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Imagery vs control', claimID: 'athle.claim.imagery-overall', value: 0.431, lower: 0.298, upper: 0.563, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.breathwork-interval', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Breathwork and stress in adults',
    caption: 'Self-reported stress in 12 trials with 785 adults. Below zero means less stress than controls. Not athletes, not a treatment and not a percentage.',
    altText: 'One estimate, g minus 0.35, with a 95 % confidence interval from minus 0.55 to minus 0.14, below the zero line.',
    sourceIDs: ['E325'], claimIDs: ['athle.claim.breathwork-stress'],
    populationLabel: 'Adults in randomised trials', limitationLabel: 'Moderate risk of bias; self-report',
    panels: [{
      label: 'Hedges’ g', metric: 'g', nullValue: 0, scale: 'linear', units: null,
      rows: [{ label: 'Breathwork vs control', claimID: 'athle.claim.breathwork-stress', value: -0.35, lower: -0.55, upper: -0.14, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.goal-ladder', evidenceClass: 'concept', chartType: 'flow',
    title: 'From ambition to the next play',
    caption: 'A teaching model: the outcome stays; the cue is what you think about in the moment.',
    altText: 'Four steps down a ladder. Outcome: win the league or make the team. Performance: a number or standard you can improve. Process: what you do to get there. Cue: one or two words for the next play.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Outcome', text: 'Win, make the team' }, { title: 'Performance', text: 'A standard you can improve' },
      { title: 'Process', text: 'What you do to get there' }, { title: 'Cue', text: 'One or two words for the next play' },
    ],
  },
  {
    id: 'athle.visual.focus-cue', evidenceClass: 'concept', chartType: 'columns',
    title: 'One cue, pointed at the task',
    caption: 'A teaching map: examples of cues, not a rule that one kind always works.',
    altText: 'Two columns. A crowded head: five body-part instructions at once, thinking about the score, what the coach will say. One task cue: push the ground away, through the back of the net, soft over the front of the rim, eyes on the server’s hand.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'A crowded head', items: ['Five body-part instructions at once', 'The score', 'What people will say'] },
      { title: 'One task cue', items: ['Push the ground away', 'Through the back of the net', 'Soft over the front of the rim', 'Eyes on the server’s hand'] },
    ],
  },
  {
    id: 'athle.visual.feedback-ask', evidenceClass: 'concept', chartType: 'flow',
    title: 'Turning vague feedback into one change',
    caption: 'A teaching model for a feedback conversation; the words are yours to adapt.',
    altText: 'Four steps. Listen to the end. Ask what it looks like: what would I do differently. Repeat it back in one sentence. Try it and check back after a session.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Listen to the end' }, { title: 'Ask what it looks like', text: 'What would I do differently?' },
      { title: 'Say it back in one sentence' }, { title: 'Try it, then check back' },
    ],
  },
  {
    id: 'athle.visual.leadership-behaviours', evidenceClass: 'concept', chartType: 'columns',
    title: 'Leadership is a set of behaviours',
    caption: 'A teaching map of the four roles researchers describe, with behaviours anyone can use.',
    altText: 'Four columns. Task: knows the plan, helps others with it. Motivational: steady energy, encourages after mistakes. Social: includes the new and the quiet, listens. External: speaks with coaches or officials for the team, represents it well.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Task', items: ['Knows the plan', 'Helps others with it'] },
      { title: 'Motivational', items: ['Steady energy', 'Encourages after mistakes'] },
      { title: 'Social', items: ['Includes the new and the quiet', 'Listens'] },
      { title: 'External', items: ['Speaks up for the team', 'Represents it well'] },
    ],
  },
  {
    id: 'athle.visual.what-still-matters', evidenceClass: 'concept', chartType: 'columns',
    title: 'What keeps sport yours',
    caption: 'A teaching map: questions for when enjoyment changes, not a test you pass or fail.',
    altText: 'Three columns. What I enjoy: the people, getting better, competing, moving, being outside. What changed: load, school, a coach, a role, friends leaving. What I could adjust: talk to the coach, change the role or level, add something fun, try another sport, take a planned break.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'What I enjoy', items: ['The people', 'Getting better', 'Competing', 'Moving, being outside'] },
      { title: 'What changed', items: ['Load or school', 'A coach or a role', 'Friends leaving'] },
      { title: 'What I could adjust', items: ['Talk to the coach', 'A different role or level', 'Another sport alongside', 'A planned break'] },
    ],
  },
];

// ─── Lessons ───────────────────────────────────────────────────────────────

const control = {
  id: 'ps-control', revision: 1, title: 'What you control, what you influence', subcategory: 'psychology', minutes: 5,
  stage: 'understand', age: mental, concepts: ['psychology.control-and-influence'],
  tags: ['selection', 'pressure', 'goals'], related: ['ps-goals', 'confidence', 'coach'],
  blocks: [
    opening('Selection lists, scores and other people’s decisions can take up a lot of space in your head. Some of it you can work on. Some of it you can’t. Sorting the two frees attention for the part that’s yours.'),
    explain('Three piles, not two', '“Control what you can control” is a useful saying, but it leaves out a big middle. There are things you control directly: how you prepare, where your attention goes, how you respond to a mistake, what you ask. There are things you can influence but not decide: how a coach sees your work, how a team plays together, how a conversation goes. And there are things you can’t move at all: the final selection, an opponent’s form, the weather, an official’s call.\n\nInfluence is real. Asking a coach what they want to see doesn’t decide selection, but it changes what you know and what they notice.'),
    visual('control-map'),
    example('Jordan and the squad list', 'Jordan, a made-up 15-year-old, hears the squad for the tournament will be picked on Friday. Everything in Jordan’s head is about the list. Sorted out: Jordan controls showing up prepared to the next two practices and asking one question. Jordan can influence what the coach sees, for example by doing the defensive work the coach keeps mentioning. Jordan can’t control who else is picked or how the coach weighs it. Jordan still cares about the list. The difference is where the next hour of effort goes.'),
    explain('Not a reason to stop caring', 'Sorting doesn’t mean pretending the outcome doesn’t matter. You can want to be selected, feel disappointed if you aren’t, and still put your energy where it can do something. It also doesn’t mean everything in the first pile is easy: school, transport or family duties can limit what you control, and that’s not a personal failing.'),
    evidence('What research can and can’t say', 'A meta-analysis of 27 goal-setting studies in sport reported different effects for goals about the process, about performance and about outcomes. But 20 of the 27 studies weren’t randomised, and the subgroup results come from different sets of studies, so we don’t rank one kind of goal above another. The three piles in this lesson are our own teaching map, not a tested program.',
      ['goal-types-sport'], { simple: 'Studies hint that goals about your own actions matter, but the evidence is shaky. The map is a thinking tool.' }),
    scenario([
      node('a', 'Selection is on Friday. Which plan uses the week best?', [
        ['Check the team chat every hour for hints about the list.', 'more_info', 'It keeps attention on the pile you can’t move and gives you nothing to do.'],
        ['Ask the coach after practice: “What would you like to see more of from me?” Then work on that in the next sessions.', 'best', 'It turns influence into one clear action. The answer may also tell you something useful about the decision.'],
        ['Train extra every night until Friday to prove you want it.', 'unsafe', 'More work the week of a decision can leave you tired at the practices that count, and it isn’t what the coach asked for.'],
      ], 'b'),
      node('b', 'You weren’t selected. What fits best now?', [
        ['Ask, when you feel ready, what would change the decision next time.', 'best', 'It moves the result back into the influence pile: one thing to work on, without arguing about the call.'],
        ['Decide you’re not good enough for this sport.', 'more_info', 'One decision by one coach is a big jump to a verdict about you. Disappointment is fair; the conclusion is not supported.'],
        ['Take a day before talking about it.', 'reasonable', 'A pause is often wise. Pair it with a question later so the disappointment turns into information.'],
      ]),
    ]),
    retrieve('Name one thing in a selection decision you control, one you can influence and one you can’t.', 'For example: control your preparation and the question you ask; influence what the coach notices about your work; can’t control the final list or who else is fit that week.', 'A common mix-up is treating influence as control, then blaming yourself for an outcome someone else decided.'),
    reflect('What’s taking up space in your head about sport right now? Which pile does it belong in?'),
    closing('Caring about the result and working on your part can happen at the same time.'),
  ],
};

const breathing = {
  id: 'ps-breathing', revision: 1, title: 'A breath as an option', subcategory: 'psychology', minutes: 5,
  stage: 'apply', age: mental, concepts: ['psychology.breathing-as-an-option'],
  tags: ['pressure', 'nerves', 'routine'], related: ['ps-routines', 'ps-reset', 'ps-nerves-excitement'],
  blocks: [
    opening('Before a serve, a free throw or a start, a lot of athletes let one slow breath out. It isn’t magic, and it isn’t the only way to settle. It’s one option you can carry with you.'),
    explain('What we mean by a comfortable breath', 'Breathe in through your nose if that’s easy, without forcing it, then let the breath out a little slower than usual, as if fogging a window gently. That’s it. No holding your breath, no counting game you have to win, no breathing fast on purpose.\n\nThe point is a small physical signal that the next moment is here, and a chance to notice your shoulders and jaw. Some people find it settling. Some find attention on breathing makes them more aware of nerves, and that’s fine too: a look at a spot, a tap on the leg or a cue word can do the same job.'),
    visual('breath-check'),
    example('Lina at the line', 'Lina, a made-up basketball player, gets tight before free throws. She tries one slow breath out while looking at the front of the rim, then her usual two dribbles. In practice it helps her feel the start of the routine. One day she feels light-headed after several deep breaths in a row, so she goes back to one easy breath and keeps the rest of the routine.'),
    evidence('What the studies found, and in whom', 'A meta-analysis of 12 randomised trials with 785 adults found breathwork went with lower self-reported stress than control conditions: g −0.35, 95 % CI −0.55 to −0.14. Most studies had a moderate risk of bias, the people weren’t athletes or teenagers, and the authors themselves warn against hype. It doesn’t show that a breath before a serve changes performance, and it isn’t a treatment for anxiety.',
      ['breathwork-stress'], { simple: 'In adults, breathing exercises went with a little less stress on average. That’s not a promise for you or your game.' }),
    visual('breathwork-interval'),
    safety('Stop any breathing exercise that makes you dizzy, tingly or short of breath, and breathe normally. If breathing stays hard, or there is chest pain or fainting, get help right away: tell a coach or adult, or call your local emergency number.', 'emergency'),
    scenario([
      node('a', 'Your teammate posts a video: hold your breath as long as you can before a race to “switch on”. What do you do?', [
        ['Try it in the warm-up on race day.', 'unsafe', 'Breath holds can make people dizzy or faint, and race day is the worst time to test something new.'],
        ['Stick with an easy, comfortable breath out, practised in training.', 'best', 'Comfortable breathing gives the same signal without the risk, and practising it first means you know how it feels.'],
        ['Skip breathing techniques and use a cue word or a look at a spot instead.', 'reasonable', 'Completely fine. Breathing is one option, not a requirement.'],
      ]),
    ]),
    rule('If worry keeps going', 'If nerves stay high long after competition, or get in the way of sleep, school or friends, that deserves more than a technique. In ATHLE, “Need to talk to someone?” lists free, confidential help for your country.'),
    safety('If worry or low mood keeps getting in the way, talk to someone you trust or use “Need to talk to someone?”.', 'support'),
    retrieve('When should you stop a breathing exercise, and what can you use instead?', 'Stop if you feel dizzy, tingly or short of breath, and breathe normally. Instead, use a look at a spot, a tap or a short cue word: anything that marks the start of the next action.', 'A common belief is that deeper and longer is always better. More is not better here: comfortable is the point.'),
    reflect('In your sport, where is a natural pause where one easy breath could fit? What would you use if breathing doesn’t suit you?'),
    closing('A breath is a tool you can pick up or leave. You’re still in charge of the next action.'),
  ],
};

const acceptance = {
  id: 'ps-acceptance', revision: 1, title: 'A thought is not a command', subcategory: 'psychology', minutes: 6,
  stage: 'understand', age: mental, concepts: ['psychology.acceptance-and-action'],
  tags: ['thoughts', 'pressure', 'nerves'], related: ['confidence', 'ps-reset', 'ps-self-talk'],
  blocks: [
    opening('“What if I mess this up?” Almost every athlete has had that thought. It can feel like an instruction to back off. It isn’t one. A thought can be present while you still choose what to do.'),
    explain('Arguing with a thought often feeds it', 'A common response to an unwanted thought is to fight it: tell yourself not to think it, or try to replace it with a perfect positive one. That can work for a moment, but often the thought comes back louder, because you’re checking whether it’s gone.\n\nAnother approach is to notice the thought as a thought. “I’m having the thought that I’ll mess this up.” You don’t have to believe it or prove it wrong. Then ask what matters right now, and take one action that fits.'),
    visual('thought-action'),
    example('Ama before the penalty', 'Ama, a made-up 16-year-old, steps up for a penalty and thinks: “I’m going to miss.” She notices it, says in her head “there’s that thought”, picks her corner and runs her usual approach. The thought is still there at the run-up. She shoots anyway. She may score or miss; either way, the thought didn’t decide for her.'),
    explain('Where this has limits', 'This is not about ignoring real warnings. “My knee hurts when I land” is information to act on: stop and get it checked. “I don’t feel safe in this team” deserves a trusted adult, not a mindset trick. And noticing thoughts is not a replacement for help if heavy thoughts follow you through the day.'),
    evidence('What research can say', 'A meta-analytical review of 9 trials with 290 sporty people over 15 found mindfulness practice raised mindfulness scores and some psychological measures; performance gains were reported only in shooting and darts. Mindfulness overlaps with, but isn’t the same as, the noticing in this lesson. Broader reviews of mental-skills programs show the evidence varies a lot and certainty is generally very low.',
      ['mindfulness-sport', 'psych-credibility'], { simple: 'A few small studies are encouraging, mostly in precision sports. Nothing here is guaranteed.' }),
    scenario([
      node('a', 'Before your event you think: “Everyone will see me fail.” Which response is most useful?', [
        ['Wait until the thought goes away before starting your warm-up.', 'more_info', 'It may not go away in time, and you don’t need it gone to warm up well.'],
        ['Notice it as a thought and start your warm-up routine.', 'best', 'The thought can come along while your attention goes to the next task.'],
        ['Tell yourself loudly you’ll definitely win.', 'more_info', 'It may not feel believable, and arguing can keep the thought in the spotlight.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If thoughts become very heavy, or you have thoughts of hurting yourself, talk to someone now: a trusted adult, “Need to talk to someone?” in the app, or your local emergency number if you’re in danger.', 'support'),
    retrieve('Does thinking “I might fail” mean you have to quit or hold back?', 'No. It’s a thought, often a normal one before something that matters. You can notice it and still choose the next useful action. Real warnings like pain are different: they need action.', 'A common belief is that confident athletes never have doubtful thoughts. Most do; the difference is what happens next.'),
    reflect('What thought tends to show up for you before something important? What would one useful action be while it’s there?', { sensitivity: 'sensitive' }),
    closing('You don’t have to win an argument with your mind before you play.'),
  ],
};

const pressureFromOthers = {
  id: 'ps-pressure-others', revision: 1, title: 'When other people’s hopes get heavy', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.pressure-from-others'],
  tags: ['pressure', 'parents', 'coach', 'boundaries'], related: ['ps-identity', 'coach', 'ps-keep-it-fun'],
  blocks: [
    opening('Parents, coaches and friends often want good things for you. Sometimes their hopes start to feel like your job. Sorting whose hope is whose can make sport feel like yours again.'),
    explain('Their hope, your choice, your safety', 'Someone else’s hope can be kind and still heavy. A parent dreaming of a scholarship, a coach who wants you at every session, a friend group that expects you to keep playing. Those are their hopes. Your part is deciding what the goal means to you, what you ask for and how you spend your time.\n\nA few things aren’t up for trade with anyone: pain gets checked, you’re spoken to with respect, and you can ask for help. Nobody’s hopes, however loving, change that.'),
    visual('whose-choice'),
    example('Noah’s car rides home', 'Noah, a made-up 14-year-old, dreads the drive home after games because his dad replays every mistake. Noah loves the sport but has started to dread the games. He decides to say one thing, at a calm moment, not right after a game: “I know you want me to do well. After games, could we talk about something else until the next day? I’ll tell you if I want to go over it.” His dad is surprised, and a little hurt. A week later the drives are quieter.'),
    explain('Saying it so it can be heard', 'A boundary works best when it’s short, specific and about what you need, not about the other person’s character. Pick a calm moment. Say what you’d like, and what you’re not asking for: “I’m not quitting, I just need…”. If the conversation feels too hard alone, another adult can help: a coach, a school counsellor, a relative.\n\nPressure turns into something else when it comes with insults, threats, being made to train while hurt, or being afraid of someone. That isn’t a communication problem to solve on your own.'),
    evidence('What guidance says', 'The International Olympic Committee’s consensus on harassment and abuse says every athlete has a right to safe sport, that psychological abuse is at the core of other forms, and that cultures of secrecy let it continue. Separately, research on coaching that supports athletes’ own choices finds it goes with better motivation and wellbeing; that research shows associations, not causes.',
      ['safe-sport', 'autonomy-support'], { simple: 'You have a right to sport without abuse, and having a say in your sport tends to go with enjoying it more.' }),
    scenario([
      node('a', 'Your coach says you must play this weekend even though your ankle hurts when you run. What do you do?', [
        ['Play and say nothing, so you don’t let anyone down.', 'unsafe', 'Pain is a reason to stop and get checked, whatever anyone hopes. Hiding it can make it worse.'],
        ['Tell the coach it hurts when you run and ask to get it checked first. Bring in a parent or athletic trainer if needed.', 'best', 'It states the fact and the need. Getting it checked is the safe step, and another adult can back you up.'],
        ['Skip practice without saying why.', 'more_info', 'Avoiding the conversation leaves the pain unchecked and the coach guessing.'],
      ], 'b'),
      node('b', 'A friend says their parent shouts at them after every loss and they’re scared to go home after games. What fits best?', [
        ['Tell them every parent does that.', 'more_info', 'It brushes past their fear. Being scared to go home is worth taking seriously.'],
        ['Listen, and encourage them to tell a trusted adult like a coach or school counsellor. Offer to go with them.', 'best', 'You don’t have to fix it. Helping them reach an adult who can is the useful part.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If someone in sport makes you afraid, hurts you or threatens you, tell a trusted adult outside that relationship, or use “Need to talk to someone?” in the app for free, confidential help.', 'support'),
    safety('If you’re in danger right now, call your local emergency number.', 'emergency'),
    retrieve('How can you separate someone’s hope for you from your own choice? Give an example.', 'Name whose hope it is (“Dad wants the scholarship”), then what it means to you (“I want to play in college if I still love it”). Your choice is what you ask for and how you act; their hope can stay theirs.', 'A common belief is that setting a boundary with a parent or coach means you’re ungrateful. You can be grateful and still ask for what you need.'),
    reflect('Whose hopes do you carry in your sport? Is there a boundary you’d like help communicating, and who could help?', { sensitivity: 'sensitive' }),
    closing('Other people can care about your sport. It still gets to be yours.'),
  ],
};

const teammates = {
  id: 'teammates', revision: 2, replaces: 'teammates', title: 'Being a teammate, including when you disagree', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.conflict-with-a-teammate', 'psychology.team-belonging'],
  tags: ['team', 'communication', 'conflict'], related: ['leadership', 'coach', 'ps-identity'],
  changeSummary: 'Rewritten around a behaviour–effect–request conversation, belonging and when to involve an adult. Kept short, specific calls during play and respect for everyone; dropped the unsourced claim that silence is the most common communication error.',
  blocks: [
    opening('Good teams aren’t the ones where nobody disagrees. They’re the ones where people can say what’s bothering them, fix it and still play hard together.'),
    explain('During play: short and specific', 'In the moment, short, clear calls help everyone: “mine”, “man on”, “switch”, a name. They’re about the play, not the person. Encouragement after a mistake and effort when tired are things anyone on the team can give, whatever their role.'),
    explain('After play: behaviour, effect, request', 'When something a teammate does keeps bothering you, guessing their motives (“he does it on purpose”, “she thinks she’s better”) usually starts a fight. Try three parts instead. The behaviour: what you saw or heard. The effect: what it did to you or the play. The request: one thing you’d like next time.\n\nPick a calm, private moment, not straight after the whistle. Then listen: they may see it differently, or have something to ask of you too.'),
    visual('behaviour-effect-request'),
    example('Kai and the passes', 'Kai, a made-up 15-year-old, is annoyed that a teammate never passes to him. Instead of “you’re selfish”, he says after practice: “In the last two games, when I was open on the wing, the ball didn’t come. I end up not knowing whether to make the run. Could you look for me, or tell me if I’m in the wrong spot?” The teammate says Kai’s runs come too early. Now they have something to work on.'),
    explain('Belonging, and where it stops being a team issue', 'Belonging is built by small behaviours: learning the new player’s name, including someone quieter in the warm-up pairs, not laughing at someone’s mistake. Exclusion can be quiet too: always the same people left out of the group chat or the pairs.\n\nSome things are not a disagreement to sort out between teammates: bullying, hazing or initiation rituals, threats, or anything that makes someone afraid. That’s when to speak to a responsible adult: a coach, athletic trainer, parent or school staff.'),
    evidence('What guidance says', 'The International Olympic Committee’s consensus on harassment and abuse names bullying and hazing as forms of harassment, notes that athletes can also be the ones doing it, and says cultures of secrecy let it continue. That’s guidance for sport organisations, not a way to judge one situation from outside.',
      ['safe-sport'], { cls: 'guidance', simple: 'Bullying and hazing are never just part of team life. Telling an adult is the right move.' }),
    scenario([
      node('a', 'A teammate keeps arriving late to warm-up, and the drills start without them. Which opening fits best?', [
        ['“You obviously don’t care about this team.”', 'more_info', 'It guesses their motive and invites a defensive answer.'],
        ['“The last three sessions you got there after warm-up started, and our pairs had to change. Is something making it hard to get here on time?”', 'best', 'Behaviour, effect, and a question that leaves room for a reason you don’t know, like a bus or a family duty.'],
        ['Say nothing and complain to the others.', 'more_info', 'It spreads the annoyance without giving them a chance to fix it.'],
      ], 'b'),
      node('b', 'Older players tell the new ones they must do an embarrassing “initiation” or be left out. What fits best?', [
        ['Go along with it; it’s tradition.', 'unsafe', 'Hazing is harassment, whatever it’s called. Tradition doesn’t make it safe.'],
        ['Tell the coach or another responsible adult, privately if that feels safer.', 'best', 'This is exactly when an adult should be involved. You’re protecting the new players, not snitching.'],
        ['Refuse yourself but say nothing about it.', 'reasonable', 'Refusing takes courage. Telling an adult as well helps the others who may not feel able to.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If you or a teammate is being bullied, hazed or threatened, tell a responsible adult. In the app, “Need to talk to someone?” lists free, confidential help.', 'support'),
    retrieve('How can you raise a problem with a teammate without guessing their motives?', 'Describe the behaviour you saw, the effect it had, and one request. Then listen to their side.', 'A common belief is that good teammates never complain. Raising something calmly and early usually protects the relationship.'),
    reflect('Is there something on your team you’d like to raise, or someone you could include more? What would your first sentence be?'),
    closing('You can disagree with a teammate and still be on their side.'),
  ],
};

const burnout = {
  id: 'ps-burnout', revision: 1, title: 'Worn out, not weak: burnout signals', subcategory: 'psychology', minutes: 7,
  stage: 'understand', age: mental, concepts: ['psychology.burnout-signals-and-support', 'psychology.when-mental-skills-are-not-enough'],
  tags: ['burnout', 'fatigue', 'support', 'mental-health'], related: ['ps-mental-health', 'ps-perfectionism', 'overtraining', 'ps-keep-it-fun'],
  blocks: [
    opening('Sometimes tiredness isn’t about one hard week. The sport you used to look forward to starts to feel heavy, pointless or like it belongs to someone else. That’s worth noticing, not pushing through.'),
    explain('What researchers mean by burnout', 'In sport, burnout is usually described with three parts. Feeling physically and emotionally drained by sport. Feeling that you don’t achieve anything, however hard you work. And caring less about a sport that used to matter: “what’s the point?”.\n\nThese can creep in over weeks or months, and they can come from more than training: school, family, money, pressure from others and fear of mistakes all add up. It isn’t a sign of weakness or of not wanting it enough.'),
    explain('Why more discipline isn’t the answer', 'When motivation drops, the instinct can be to push harder. For short dips, a small action can help. But if you’ve been worn out for weeks, extra discipline can deepen the hole. The more useful questions are: what has changed in my load, my sleep, my life outside sport, and who can I talk to about it?'),
    example('Rosa’s season', 'Rosa, a made-up 16-year-old swimmer, used to love early sessions. Since autumn she feels flat in the water, sleeps badly before exam weeks and has started saying “it doesn’t matter anyway” about races. Her check-ins have been low for a while. She tells her coach she’s exhausted and not enjoying it, and they look at her week together. Her coach also suggests she talk to the school counsellor. Nothing is fixed in a day, but she is no longer carrying it alone.'),
    evidence('What research shows, and what it doesn’t', 'A cross-temporal meta-analysis of 91 studies with 21,012 athletes found that average levels of a reduced sense of accomplishment and of devaluing the sport rose in studies from 1997 to 2019. That describes study averages over time; it doesn’t tell you how many athletes have burnout or whether you do. A separate meta-analysis of 43 studies with 9,838 people at work, in sport and in education found fear of mistakes and of others’ judgement went with more burnout, while high personal standards did not.',
      ['burnout-rising', 'perfectionism-burnout'], { simple: 'Burnout symptoms seem more common in athletes than they used to be. Fear of mistakes goes with burnout; high standards alone don’t.' }),
    evidence('Who helps', 'The 2026 IOC consensus on athletes’ mental health says mental health needs proper professional care and support around the athlete, and that screening is a professional’s job. This lesson can’t tell you whether what you feel is burnout, depression or something else.',
      ['mental-health-care'], { cls: 'guidance' }),
    rule('What ATHLE does and doesn’t do', 'Your morning check-in lets the plan ease off when you’re tired, and you can tell ATHLE what’s going on. The app doesn’t diagnose anything and doesn’t tell your coach or parents what you answer. “Need to talk to someone?” lists free, confidential help for your country.'),
    scenario([
      node('a', 'For six weeks you’ve felt drained, you dread practice and you’ve stopped caring about results. What’s the most useful next step?', [
        ['Add extra sessions to get your edge back.', 'unsafe', 'More load on top of weeks of exhaustion often makes it worse. This needs a conversation, not more work.'],
        ['Tell one trusted person how it’s been: a coach, parent, athletic trainer or school counsellor.', 'best', 'Saying it out loud is the step that brings in support and lets the plan change. One person is enough to start.'],
        ['Quit straight away so the feeling stops.', 'more_info', 'Stepping back can be a good decision, but deciding while drained is hard. Talk it through first; the option stays open.'],
        ['Wait a few more weeks to see if it passes.', 'more_info', 'It might, but it’s already lasted a while. Asking early is easier than asking late.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If you feel hopeless, or have thoughts of hurting yourself, talk to someone today: a trusted adult or “Need to talk to someone?” in the app.', 'support'),
    safety('If you’re in danger right now, call your local emergency number.', 'emergency'),
    retrieve('Why isn’t more discipline the universal answer to feeling exhausted?', 'Weeks of exhaustion often come from load, sleep and life stress adding up. Pushing harder adds load. The useful response is to look at what changed and talk to someone who can help adjust it.', 'A common belief is that asking for help means you failed at your mental skills. Routines are for ordinary nerves; persistent distress deserves support, and asking is a skill too.'),
    reflect('Which part of your sport still feels like yours? Who would you tell if it started to feel heavy for weeks?', { sensitivity: 'sensitive' }),
    closing('Being worn out is information about your load and your life, not a verdict on your character.'),
  ],
};

const debrief = {
  id: 'ps-bad-games', revision: 2, replaces: 'ps-bad-games', title: 'After a poor performance: a short debrief', subcategory: 'psychology', minutes: 5,
  stage: 'apply', age: mental, concepts: ['psychology.competition-debrief', 'psychology.losing-without-a-verdict'],
  tags: ['debrief', 'mistakes', 'game-day'], related: ['ps-reset', 'ps-identity', 'mistakes'],
  changeSummary: 'Rewritten as a four-question debrief with a scenario and the evidence behind one specific next step. Kept: wait before analysing, separate what you control, one next step, a result is not your worth. Dropped the instruction to eat and sleep a set way.',
  blocks: [
    opening('A bad game can follow you home. Replaying every moment rarely helps. A few honest questions, asked at the right time, usually help more.'),
    explain('Give it some time first', 'Straight after a poor performance, emotions are high and every mistake looks bigger. That’s a normal reaction, not a sign you’re soft. Usually a debrief works better later that day or the next, after you’ve rested and had something to eat.'),
    explain('Four questions', 'What happened, in plain words, as if describing it to someone who wasn’t there? What did I choose: my preparation, my decisions, where my attention went? What was outside my control: the opponent, the conditions, a call? And one experiment: what will I try in the next practice?\n\nOne or two lessons are enough. A list of twenty things to fix isn’t a plan.'),
    visual('debrief-steps'),
    explain('A result without a verdict', 'The result tells you how one performance went on one day against one opponent. It doesn’t tell you who you are, whether you belong in the sport or how your season will end. “I played badly today” is a description. “I’m terrible” is a verdict the facts don’t support.'),
    evidence('Why one experiment, not twenty fixes', 'Across many kinds of goals, if-then plans (“in Tuesday’s practice, when I shoot, I’ll use my set”) helped people act on their intentions on average. That’s mixed research, not a study of debriefs, and the four questions here are our own teaching structure. Reviews of mental-skills programs for athletes also find certainty generally very low.',
      ['if-then-goal-attainment', 'psych-credibility'], { simple: 'A specific plan tends to help people follow through. The debrief questions are a tool we wrote, not a tested program.' }),
    example('Nina’s debrief', 'Nina, a made-up 15-year-old, scored no points in a big basketball game. The next day: what happened, “I missed four open shots and rushed most of them”; what I chose, “I didn’t take my usual set before shooting”; outside my control, “their defence closed fast”; experiment, “shoot at game speed for ten minutes in Tuesday’s practice and use my set every time”. She also writes one thing that went well: her defence.'),
    scenario([
      node('a', 'It’s an hour after a loss and you’re lying awake replaying it. What fits best?', [
        ['Write a list of everything that went wrong, right now.', 'more_info', 'You can jot down a note if it helps you let go, but a full analysis now tends to grow the problem.'],
        ['Tell yourself you’ll look at it tomorrow, and do something that helps you settle tonight.', 'best', 'Parking it on purpose isn’t avoiding it. Tomorrow you’ll see it more clearly.'],
        ['Decide you’re not cut out for this level.', 'more_info', 'That’s a verdict from one game, made at the worst time to judge.'],
      ], 'b'),
      node('b', 'Next day. Which debrief is most useful?', [
        ['“I was awful. I need to fix everything.”', 'more_info', 'No facts, no choices, no next step: it only adds weight.'],
        ['“I lost my player twice on set plays. Next practice I’ll ask the coach how to check my position before the ball comes in.”', 'best', 'Specific facts, a choice you own and one experiment.'],
        ['“The referee cost us the game.”', 'more_info', 'Maybe a call mattered, but it’s outside your control. Name it, then look for what was yours.'],
      ]),
    ]),
    retrieve('What did your last result tell you, and what did it not tell you?', 'It told you how one performance went and gives clues about one or two things to work on. It didn’t tell you your worth, your future in the sport or what will happen next time.', 'A common belief is that replaying a game more shows you care more. Caring shows up in the next practice, not in the replay.'),
    reflect('Which question will help you prepare for your next competition?'),
    closing('A loss can teach you something without deciding anything about you.'),
  ],
};

const selfTalk = {
  id: 'ps-self-talk', revision: 2, replaces: 'ps-self-talk', title: 'Self-talk that coaches you', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.instructional-self-talk', 'psychology.motivational-self-talk'],
  tags: ['self-talk', 'focus', 'confidence'], related: ['ps-reset', 'ps-focus', 'confidence'],
  changeSummary: 'Kept the two kinds of self-talk, talking to yourself like a teammate and choosing words in advance. Added what the studies found and their limits; dropped the claim that harsh self-talk makes the next mistake more likely and the promise in the example.',
  blocks: [
    opening('You talk to yourself all through a game, often without noticing. The words can sound like a coach or like a critic. You get some say in which.'),
    explain('Two jobs for words', 'Instructional self-talk tells you what to do: “stay low”, “eyes on the hip”, “high toss”. It’s for skill and precision. Motivational self-talk is about effort and belief: “keep going”, “I’ve trained for this”, “next ball”. It’s for pushing on and settling.\n\nA cue works best when it says what to do rather than what to avoid. “Don’t double fault” keeps the double fault in mind. “Loose arm, high toss” gives your body a job.'),
    visual('self-talk-swap'),
    explain('Believable, not magic', 'Motivational words only help if you can half-believe them. “I’m unbeatable” can ring hollow when you’re losing. “I can win the next point” or “I’ve done this in practice” is easier to trust. A simple test: what would you say to a teammate in the same moment? You probably wouldn’t call them useless. You might say “next one” or “you’ve got this”.'),
    example('Mia’s second serve', 'Mia, a made-up 16-year-old tennis player, used to say “don’t double fault” before every second serve. She tries “loose arm, high toss” in practice for a week, then in matches. It doesn’t remove every double fault, but she says the serve feels like something she’s doing rather than something she’s afraid of.'),
    evidence('What the studies found', 'A meta-analysis of 32 studies with 62 effects found self-talk interventions improved sport-task performance on average (effect size 0.48). Self-talk helped more for fine tasks than for gross ones and for new skills than for well-learned ones; instructional self-talk helped more than motivational self-talk on fine tasks; and programs that practised the self-talk did better. This is an older estimate, and a newer umbrella review finds certainty across mental-skills research generally very low.',
      ['self-talk', 'self-talk-moderators', 'psych-credibility'], { simple: 'Short task cues helped on average, especially for precise skills and when practised. Not a guarantee.' }),
    scenario([
      node('a', 'You’re about to take a free kick. Which cue gives your body something to do?', [
        ['“Don’t hit the wall.”', 'more_info', 'It names what to avoid, not what to do.'],
        ['“Over and dip, top corner.”', 'best', 'Short, specific and about the action. For a precise skill, an instructional cue fits.'],
        ['“I’m the best free-kick taker in the league.”', 'more_info', 'It may not feel believable, and it doesn’t tell you how to strike the ball.'],
      ], 'b'),
      node('b', 'Late in a long race, your legs are burning. What fits best?', [
        ['“Keep going, one more lamp post.”', 'best', 'For effort and endurance, a believable motivational cue fits.'],
        ['“Don’t slow down, don’t slow down.”', 'more_info', 'It keeps slowing down in the spotlight.'],
        ['Nothing: just suffer through.', 'reasonable', 'Some athletes prefer quiet. If it works for you, fine; a cue is an option, not a rule.'],
      ]),
    ]),
    retrieve('Which phrase tells you what to do rather than what not to do? Rewrite “Don’t miss” for your sport.', 'Any short cue that names an action or target: “follow through to the target”, “soft hands”, “eyes on the back of the rim”.', 'A common belief is that positive self-talk means saying big, confident things. The useful kind is short, believable and about the task.'),
    reflect('What do you usually say to yourself after a mistake? What would you say to a teammate in the same moment?'),
    closing('Talk to yourself like a good coach would: clear, specific and on your side.'),
  ],
};

const imagery = {
  id: 'ps-imagery', revision: 2, replaces: 'ps-imagery', title: 'Imagery: rehearse in your head', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.imagery-as-rehearsal'],
  tags: ['imagery', 'routine', 'injury'], related: ['ps-routines', 'ps-identity', 'confidence'],
  changeSummary: 'Kept: imagine real conditions, include coping with a mistake, imagery adds to practice rather than replacing it. Added the evidence and its limits, alternatives for people who can’t picture things clearly, and removed the unsourced brain-areas claim.',
  blocks: [
    opening('You can rehearse a skill without moving: run through it in your head, from the walk to the line to the follow-through. Some athletes see it like a film. Some feel it more than see it. Both count.'),
    explain('What imagery is', 'Imagery means rehearsing a skill or situation in your mind: what you’d see, hear and feel. It works best when it’s close to the real thing: the place you compete, real speed, your own eyes. And include coping: imagine a mistake and your reset, not only the perfect version.'),
    explain('If pictures don’t come easily', 'People differ a lot in how clearly they can imagine. Some people see almost nothing in their mind, and that’s normal. Alternatives: talk yourself through the steps in words, feel the movement while doing a slow shadow version, or watch a video of yourself and then close your eyes and run it once. Any of these can give the same rehearsal.'),
    example('Owen’s wrist', 'Owen, a made-up 15-year-old gymnast, sprains his wrist and can’t train on beam for a few weeks. With his coach, he runs through his routine in his head a few minutes a day, including the moment he wobbles on a turn and how he recovers. He can’t picture it sharply, so he says the steps quietly and moves his feet on the floor. When he returns, his routine order feels familiar, though his strength still needs time.'),
    evidence('What the studies found', 'A meta-analysis of sport imagery interventions found an overall effect of d = 0.431 (95 % CI 0.298 to 0.563) across sport outcomes, including motor performance, motivation and affect. Imagery combined with physical practice was more effective than physical practice alone, and more intense imagery training went with larger effects. The studies and outcomes vary a lot, and a newer umbrella review finds certainty across mental-skills research generally very low.',
      ['imagery-overall', 'psych-credibility'], { simple: 'Imagery helped on average, especially added to real practice. It isn’t a substitute for training.' }),
    visual('imagery-interval'),
    rule('During injury', 'Imagery during an injury is a way to stay connected to your sport. It isn’t a return-to-play test: when you go back to full training is a decision for your coach and medical staff.'),
    scenario([
      node('a', 'You want to use imagery before a big race. Which plan fits best?', [
        ['Imagine only the perfect race, the night before, for the first time.', 'more_info', 'Trying something new the night before is risky, and leaving out setbacks means you haven’t rehearsed coping.'],
        ['Practise a short run-through in training weeks first, including a bad start and how you recover.', 'best', 'Rehearsed in advance and realistic, including coping.'],
        ['Skip practice sessions and use imagery instead.', 'unsafe', 'Imagery adds to physical practice; it doesn’t replace it.'],
      ]),
    ]),
    retrieve('What’s an alternative if pictures in your mind are unclear?', 'Talk yourself through the steps, feel the movement in a slow shadow version, or watch a video of yourself and replay it once with eyes closed.', 'A common belief is that imagery only works if you can see a vivid film in your head. Words and feel can be enough.'),
    reflect('Which moment in your sport would be worth rehearsing in your head, including what you’d do if it went wrong?'),
    closing('Your head can be a practice space. Your body still needs the real reps.'),
  ],
};

const routines = {
  id: 'ps-routines', revision: 2, replaces: 'ps-routines', title: 'A pre-performance routine', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.a-pre-performance-routine'],
  tags: ['routine', 'pressure', 'focus'], related: ['ps-breathing', 'ps-self-talk', 'ps-reset'],
  changeSummary: 'Kept: short, practised in training, routines not rituals. Added the meta-analysis with its uncertainty, what to do when the start time moves, and alternatives to the breath step.',
  blocks: [
    opening('Many athletes do the same few things before a serve, a kick, a start or a shot. A routine isn’t superstition. It gives your attention a job in the moment before you act.'),
    explain('What goes in', 'A routine is a short sequence of task-relevant thoughts and actions: a physical cue (bounce the ball, set your feet), something for your attention (look at the target), a cue word, and go. A breath can be one step if it suits you; a tap or a look at a spot works too. Keep it short enough that it fits the time your sport allows.'),
    explain('Routines, not rituals', 'A routine is in your control and can bend: if a timeout comes, you can start it again. A ritual you believe you need, like lucky socks or a fixed song, can turn into a source of panic when it’s missing. Build the routine around actions you can always do.'),
    example('Sofia’s serve', 'Sofia, a made-up 17-year-old volleyball player: two bounces, look at the target zone, cue word “firm and deep”, serve. She practises it on every serve in training, not just in matches. In a tight set it’s the one part that feels the same as practice.'),
    explain('When things change', 'Plan a short version and a long version. If the start time moves or there’s a delay, use the long version of your warm-up routine to fill the time and the short version for the final moment. If you’re rushed, the short one still marks the start.'),
    evidence('What the studies found', 'A meta-analysis of 112 effect sizes found routines helped sport performance: in pre–post designs SMC 0.31 (95 % CI 0.18 to 0.44); in experiments g = 0.64 (95 % CI 0.45 to 0.83) under low pressure and g = 0.70 (95 % CI 0.24 to 1.16) under pressure. The pressure estimate is very uncertain. Effects didn’t differ by the type of routine, age or skill level. Across mental-skills research, certainty is generally very low, so treat this as encouraging, not a promise.',
      ['ppr-low-pressure', 'ppr-pressure', 'psych-credibility'], { simple: 'Routines helped on average in studies. The result under pressure is less certain.' }),
    visual('ppr-interval'),
    scenario([
      node('a', 'Your match is delayed by forty minutes. What do you do with your routine?', [
        ['Panic: the plan is ruined.', 'more_info', 'The plan changed, but your routine can bend.'],
        ['Stay warm with the long version of your warm-up, then use your short pre-serve routine as usual.', 'best', 'Flexible: the parts that mark the moment stay the same.'],
        ['Redo your full hard warm-up twice to stay sharp.', 'more_info', 'It may tire you before you start. A lighter top-up is usually enough.'],
      ], 'b'),
      node('b', 'You forgot your lucky wristband. What helps most?', [
        ['Go back for it, even if you’ll be late.', 'more_info', 'Being late hurts preparation more than a missing wristband.'],
        ['Use your routine: the actions are what you practised, not the object.', 'best', 'That’s the difference between a routine and a ritual.'],
      ]),
    ]),
    retrieve('How would your routine change if the start time moved?', 'Keep the core steps the same and stretch or shorten the parts around them: a longer, lighter warm-up during a delay, the short version when rushed.', 'A common belief is that a routine must be exactly the same every time to work. The core should be familiar; the rest can bend.'),
    reflect('What would a three- or four-step routine look like for one moment in your sport? When could you practise it this week?'),
    closing('A good routine is small, practised and yours. It travels with you to any venue.'),
  ],
};

const perfectionism = {
  id: 'ps-perfectionism', revision: 2, replaces: 'ps-perfectionism', title: 'High standards without the fear', subcategory: 'psychology', minutes: 6,
  stage: 'understand', age: mental, concepts: ['psychology.perfectionism-and-standards'],
  tags: ['perfectionism', 'burnout', 'standards'], related: ['ps-burnout', 'ps-bad-games', 'sc-discipline'],
  changeSummary: 'Kept the strivings/concerns distinction and the advice to ask early. Corrected that the burnout meta-analysis covered work and education as well as sport, added the sport-specific review, and marked both as associations. Burnout signs moved to their own lesson.',
  blocks: [
    opening('Wanting to be excellent and being afraid of mistakes can look the same from outside: long hours, high expectations, hard on yourself. On the inside they feel very different.'),
    explain('Two parts of perfectionism', 'Researchers split perfectionism into two parts. Strivings: setting high personal standards and working towards them. Concerns: fearing mistakes, worrying what others think, feeling that nothing is ever good enough.\n\nYou can have a lot of one and little of the other. The aim isn’t to lower your ambition. It’s to keep the standard and loosen the fear.'),
    visual('standards-fear'),
    example('Jonas and the perfect lap', 'Jonas, a made-up 16-year-old swimmer, redid any lap that wasn’t perfect and lay awake replaying races. By February he dreaded the pool. With his coach he set two process goals per session and a “good enough” rule: a lap that hits the goal counts, even if it isn’t flawless. His enjoyment came back first. The rule didn’t make him less serious; it made the work feel possible again.'),
    evidence('What the studies found', 'A meta-analysis of 43 studies with 9,838 people at work, in sport and in education found perfectionistic concerns went with more burnout, while perfectionistic strivings did not, or went with slightly less. A review of 52 studies in sport found concerns went with worse motivation and wellbeing and were unrelated to performance; strivings were mixed. These are associations, not proof that one causes the other.',
      ['perfectionism-burnout', 'perfectionism-sport'], { simple: 'Fear of mistakes goes with burnout and doesn’t go with better performance. High standards alone are a mixed picture.' }),
    explain('A demanding but achievable standard', 'A good standard is specific, about things you control, and leaves room for errors: “Hit my target split on four of six reps”, not “never miss”. Judge a session on the process you planned. A mistake is information about the next session, not a verdict on you. Rest is part of the plan, not a lapse.'),
    scenario([
      node('a', 'You made one mistake in an otherwise good routine and want to redo the whole session tonight. What fits best?', [
        ['Redo it until it’s perfect, however long it takes.', 'unsafe', 'Extra work driven by fear piles on fatigue and rarely fixes the one thing.'],
        ['Note the mistake, pick one drill for it next session, and count today as good work.', 'best', 'Keeps the standard and treats the error as information.'],
        ['Decide the whole session was worthless.', 'more_info', 'One mistake doesn’t erase the rest. That’s fear talking, not your standard.'],
      ]),
    ]),
    rule('Ask early', 'If you’ve stopped enjoying your sport for weeks, or the fear of mistakes follows you everywhere, talk to a coach, athletic trainer, parent or school counsellor. In ATHLE, “Need to talk to someone?” lists free, confidential help.'),
    safety('If the pressure you put on yourself feels unbearable, talk to someone you trust or use “Need to talk to someone?”.', 'support'),
    retrieve('What would a demanding but achievable standard look like in your sport?', 'Specific, about what you control and with room for error: for example “land four of my six attempts with a clean take-off” rather than “never make a mistake”.', 'A common belief is that being afraid of mistakes keeps you sharp. In the research, the fear goes with burnout, not with better performance.'),
    reflect('Where does your own perfectionism show up? Which part is the standard you want to keep, and which part is fear?', { sensitivity: 'sensitive' }),
    closing('You can aim high without needing to be flawless.'),
  ],
};

const goals = {
  id: 'ps-goals', revision: 2, replaces: 'ps-goals', title: 'From a big goal to the next play', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.process-and-outcome-goals'],
  tags: ['goals', 'focus', 'competition'], related: ['ps-control', 'ps-focus', 'sc-wish-plan'],
  changeSummary: 'Rewritten as a ladder from outcome to a cue for the next play, without dismissing winning, and with what goal-setting studies can and can’t say. Keeps the three kinds of goals and “specific beats vague”; drops the unsourced claim that process-focused athletes are less anxious and perform better.',
  blocks: [
    opening('Wanting to win is fine. Wanting to make the team, set a best time or beat a rival is fine too. The question is what you think about in the middle of the game, when the outcome is still undecided.'),
    explain('Three kinds of goals', 'Outcome goals are about results: win the league, make varsity, get picked for the tournament. Performance goals are about a standard you can improve: a faster split, more first serves in, fewer turnovers. Process goals are about how you play: call early for the ball, drive the arms, stay low on defence.\n\nThey do different jobs. The outcome gives direction and is a perfectly good reason to train. The performance goal tells you whether you are getting closer. The process goal is the thing you can actually do on the next play, whatever the score.'),
    visual('goal-ladder'),
    explain('From process to a cue', 'Under pressure, a whole goal is too long to think about. Shrink the process goal to one or two words you can use in the moment: “early call”, “low and wide”, “arms”. Choose them before the game, so you don’t have to invent them when you are tired or behind.'),
    example('Amir’s state final (a made-up example)', 'Amir, 17, a 200 m runner, wants to reach the state final. That stays his outcome goal. With his coach he adds a performance goal, a faster season best, and two process goals: relaxed shoulders and a fast first part of the bend. On race day his cue is “loose and quick”. In the heat he runs into a headwind and his time is slower than he hoped, but he can still say whether he ran the bend the way he planned, and that is what he and his coach work on next.'),
    evidence('What goal studies can and can’t say', 'A meta-analysis of 27 goal-setting studies in sport reported different effects for process, performance and outcome goals, but 20 of the 27 weren’t randomised and the subgroups came from different studies, so the kinds can’t be ranked against each other. Outside sport, a meta-analysis of studies across many kinds of goals found that pairing a wish with its obstacle and an if-then plan helped on average (g = 0.336), with signs of publication bias. Averages don’t predict what happens to one athlete.',
      ['goal-types-sport', 'mcii-goal-attainment'], { simple: 'Turning a goal into a plan for what you will do helps on average. Which kind of goal works best in sport isn’t settled.' }),
    scenario([
      node('a', 'Your team is down by two goals with ten minutes left. What do you think about on the next play?', [
        ['My cue: “early call, show for the ball”.', 'best', 'It is something you can do right now, whatever the score.'],
        ['We have to win this.', 'more_info', 'True, and it is fine to want it, but it doesn’t tell you what to do on the next play.'],
        ['Whose fault the second goal was.', 'more_info', 'That analysis can wait for the debrief. Right now it takes attention from the next play.'],
      ], 'b'),
      node('b', 'A teammate says process goals are for people who don’t care about winning. What fits?', [
        ['Process goals are how you chase the win: the outcome gives direction, the cue gives you something to do.', 'best', 'They work together. Nobody has to stop wanting to win.'],
        ['Agree and drop your process goals.', 'more_info', 'Then you have a wish with nothing to do in the moment.'],
      ]),
    ]),
    retrieve('What could you do on the next play even if the score is bad?', 'Use your process cue: the one or two words that tell you what to do, like “early call” or “low and wide”. The outcome still matters; the cue is the part you can act on now.',
      'Process goals mean you shouldn’t care about winning.'),
    reflect('What is your outcome goal this season, and what would your cue for the next play be?'),
    closing('Keep the big goal. Carry a small cue into the game.'),
  ],
};

const focus = {
  id: 'ps-focus', revision: 2, replaces: 'ps-focus', title: 'Attention under pressure: one useful thing', subcategory: 'psychology', minutes: 7,
  stage: 'apply', age: mental, concepts: ['psychology.attention-under-pressure'],
  tags: ['focus', 'pressure', 'cues'], related: ['ps-self-talk', 'ps-routines', 'ps-goals'],
  changeSummary: 'Rewritten around choosing one task cue and not overloading yourself with instructions, with the external-focus research and its newer, more cautious re-analysis. Keeps narrow and broad focus, “noticing and returning is the skill” and Diego’s free throws; softens “outside beats inside” from a rule to something to test.',
  blocks: [
    opening('Under pressure, your head can fill up fast: the score, the crowd, five technique tips at once. Focus isn’t trying harder. It is picking the one thing worth noticing now.'),
    explain('Too many instructions', 'Thinking through a skill step by step can help when you are learning it in practice. In a game, a list of body instructions, “knees, elbow, wrist, follow through”, tends to crowd the moment and make a well-learned movement stiff. One short cue leaves room for the skill you already trained.'),
    explain('Pointing the cue at the task', 'Many coaches use cues about the effect you want rather than the body part: “push the ground away”, “through the back of the net”, “soft over the front of the rim”. Others are about what to look at: the server’s hand, the gap, the pass. Try both kinds in practice and keep the one that works for you. There is no single correct cue.'),
    visual('focus-cue'),
    explain('Narrow, broad, and coming back', 'Some moments need a narrow focus, like a free throw or a serve. Others need a broad one, like reading the field before you receive. Everyone drifts. The skill is noticing the drift and coming back, often with the same cue word or one breath.'),
    evidence('What the research says, and why it is debated', 'A 2021 meta-analysis of 73 studies with 1,824 participants found that focusing on the movement’s effect rather than on body parts went with better performance on average (g = 0.264), and with better learning in 40 studies. A 2024 re-analysis of the same literature found strong signs that positive results were more likely to be published; after correcting for that, the average advantage was negligible and varied with unknown context. So an external cue is worth testing, not a guaranteed upgrade.',
      ['external-focus', 'external-focus-bias'], { simple: 'Cues about the effect you want may help, but the newest analysis says the average benefit is small or unclear. Test what works for you.' }),
    example('Diego’s free throws (a made-up example)', 'Diego, 16, a basketball player, used to think “elbow in, wrist snap, bend the knees” at the line and felt tight. In practice he tried two single cues for a week: “soft over the front of the rim” and “eyes on the hooks”. The first felt calmer, so he kept it for games. On a missed shot he says the cue again for the next one, instead of adding a new instruction.'),
    scenario([
      node('a', 'Penalty shootout. Your head is full of tips from the warm-up. What fits?', [
        ['Pick one cue you practised, like “through the side netting”, and take your normal run-up.', 'best', 'One familiar cue leaves room for the skill you trained.'],
        ['Run through every tip one more time.', 'more_info', 'A long list in the moment tends to crowd the movement.'],
        ['Think about what happens if you miss.', 'more_info', 'Natural, but it points attention at the outcome rather than the kick. Come back to your cue.'],
      ], 'b'),
      node('b', 'In practice your coach gives you a body cue, “hips lower”, that works for you. Should you drop it because of this lesson?', [
        ['No. If it helps, keep it; you can also test an effect cue like “sit into the chair” and compare.', 'best', 'The research is mixed, so what works for you in practice matters more than a rule.'],
        ['Yes, body cues are always worse.', 'more_info', 'The newest analysis doesn’t support “always”. Effects vary.'],
      ]),
    ]),
    retrieve('What is the single useful thing to notice now?', 'One cue for the task in front of you: the effect you want, or where to look. Not a list of instructions, and not the score.',
      'Thinking through every technique point during a game helps you perform better.'),
    reflect('What one cue could you test in practice this week for a moment that feels pressured?'),
    closing('You can’t think about everything. Pick one useful thing, and come back to it when you drift.'),
  ],
};

const feedbackTalk = {
  id: 'coach', revision: 2, replaces: 'coach', title: 'Feedback conversations with your coach', subcategory: 'psychology', minutes: 6,
  stage: 'apply', age: mental, concepts: ['psychology.feedback-conversations'],
  tags: ['coach', 'communication', 'feedback'], related: ['teammates', 'sc-ask-why', 'ps-control'],
  changeSummary: 'Rewritten around turning vague feedback into one observable change, with research on what makes feedback useful. Keeps asking for one thing to work on, telling your coach problems early and listen, thank, try; adds how to clarify words like “try harder”.',
  blocks: [
    opening('“Be more aggressive.” “Try harder.” “Sharper.” Coaches often say a lot in a few words, and sometimes you don’t know what they want you to do differently. Asking is part of the skill.'),
    explain('Vague words, specific movements', 'Words like “harder”, “aggressive” or “switched on” can mean many things: start the sprint earlier, close down faster, call for the ball, lift the knees. A good follow-up question turns the word into something you can see: “When you say more aggressive, what would I do differently in that drill?” It isn’t talking back. It shows you want to get it right.'),
    explain('One thing at a time', 'Asking for one change you can try in the next session works better than collecting a list. Repeat it back in one sentence so you both agree, try it, then check: “Was that closer to what you meant?” If you disagree, or a drill hurts, you can say so calmly; pain is always worth mentioning.'),
    visual('feedback-ask'),
    evidence('What research says about feedback', 'A meta-analysis of 435 studies with more than 61,000 students found that feedback helped learning on average (d = 0.48), but the effect varied a lot. How much information the feedback carried made a big difference, and feedback helped more with thinking and motor skills than with motivation. These were classrooms, not teams, but it suggests a specific answer to “what should I change?” is worth asking for.',
      ['feedback-information'], { simple: 'Feedback helps most when it tells you something specific you can change.' }),
    example('Hannah’s batting (a made-up example)', 'Hannah, 16, a softball player, hears “be more aggressive at the plate” after a game. Instead of guessing, she asks the next day: “What would aggressive look like for me?” Her coach says: “Swing at the first good pitch instead of waiting for two strikes.” Hannah repeats it back, works on it in two batting sessions, then asks whether it looks closer. Now “aggressive” means something she can do.'),
    rule('Telling your coach early', 'Coaches can adjust a plan they know about. Tell them early about pain, illness, exams or being worn out. In ATHLE, pain always means stop and get checked, and your check-in answers stay yours: the app doesn’t send them to your coach.'),
    scenario([
      node('a', 'After practice your coach says, “You need to try harder in defence.” What is the most useful reply?', [
        ['“Thanks. What would trying harder look like in that drill: closing down sooner, or staying lower?”', 'best', 'It turns a vague word into one thing you can see and practise.'],
        ['“I was trying hard.”', 'more_info', 'Maybe true, but it closes the conversation before you learn what they saw.'],
        ['Nod and guess what they meant.', 'reasonable', 'Sometimes there is no time to ask. Ask at the next calm moment so you don’t practise the wrong thing.'],
      ], 'b'),
      node('b', 'Your coach answers, “Close down faster.” What now?', [
        ['Say it back, try it in the next session, and ask afterwards whether it was closer.', 'best', 'Checking back makes sure you are both talking about the same change.'],
        ['Work on five other things too, just in case.', 'more_info', 'One change at a time is easier to learn and to check.'],
      ]),
    ]),
    retrieve('What does “try harder” mean in a specific movement?', 'It depends, and that is the point: ask. It might mean starting the sprint earlier, closing down faster or calling for the ball. A clarifying question turns it into one thing you can see and practise.',
      'Asking a coach what they mean shows you weren’t listening.'),
    reflect('Which piece of feedback have you heard lately that you are not sure how to act on? What question could you ask?'),
    closing('Good feedback is a conversation. One clear change beats ten guesses.'),
  ],
};

const leadership = {
  id: 'leadership', revision: 2, replaces: 'leadership', title: 'Leadership is what you do', subcategory: 'psychology', minutes: 6,
  stage: 'understand', age: mental, concepts: ['psychology.leadership-as-behavior'],
  tags: ['team', 'leadership', 'communication'], related: ['teammates', 'coach', 'ps-control'],
  changeSummary: 'Rewritten around listening, preparation and repair instead of being the loudest, with research on how leadership is shared in teams. Keeps leading by example, including new and quiet players and raising problems early and privately.',
  blocks: [
    opening('Leadership is often pictured as the loudest voice in the huddle or the player with the armband. On most teams it looks quieter and is spread across more people than that.'),
    explain('Behaviours, not a title', 'Leading can mean knowing the plan and helping someone who is lost in a drill. It can mean steady energy when the team is tired. It can mean noticing who is left out and including them, or speaking calmly to an official for the team. None of it needs a title, and none of it needs you to dominate anyone.'),
    visual('leadership-behaviours'),
    explain('Listening, preparing, repairing', 'Three behaviours do a lot. Listening: asking a teammate how they see it before telling them what to do. Preparing: arriving ready, knowing the set plays, so others can lean on you. Repairing: when you snap at someone in the heat of a game, going back afterwards and saying so. Repair keeps trust, and trust is what lets a team hear hard things from each other.'),
    evidence('What a large survey found', 'In a survey of 4,451 players and coaches in nine team sports in Belgium, people described four leadership roles: task, motivational, social and external. 44 % did not see their captain as the main leader in any of the four. Leadership was spread across the team. This is about who people see as leaders, in one region, not a recipe for winning.',
      ['leadership-shared'], { simple: 'On many teams the captain isn’t the only leader. Others lead in different ways.' }),
    example('Isabella (a made-up example)', 'Isabella, 16, a field hockey player, isn’t captain and doesn’t like speaking in front of the group. She is early to warm-up, knows the corner routines and quietly helps the two new players with them. When she snapped at a teammate during a close game, she found her afterwards and apologised. By mid-season the new players go to her first when they are unsure.'),
    scenario([
      node('a', 'A new player keeps getting the press wrong in practice. What fits leadership as behaviour?', [
        ['At a break, show them the press once and ask what is unclear.', 'best', 'Preparation shared quietly, plus a question that lets them say what is confusing.'],
        ['Shout the correction across the pitch.', 'more_info', 'It may be fast, but it can embarrass them and doesn’t check whether they understood.'],
        ['Leave it to the coach; you are not captain.', 'reasonable', 'The coach may handle it, but you don’t need a title to help.'],
      ], 'b'),
      node('b', 'You yelled at a teammate after a mistake in a close game. What now?', [
        ['Find them afterwards and say you were out of line, and what you meant to say.', 'best', 'Repair keeps trust, and it shows others it is safe to make mistakes.'],
        ['Say nothing; it was the heat of the game.', 'more_info', 'They may still be carrying it. A short repair costs little.'],
      ]),
    ]),
    retrieve('What can a quiet teammate contribute to leadership?', 'Preparation others can rely on, help for a teammate who is lost, including people who are left out, steady effort when everyone is tired, and listening. None of it needs a loud voice or a title.',
      'Leaders are the loudest people on the team.'),
    reflect('Which of the four roles do you already fill sometimes, and which one behaviour could you add?'),
    closing('You don’t need the armband. You need to be someone others can rely on.'),
  ],
};

const enjoyment = {
  id: 'ps-keep-it-fun', revision: 2, replaces: 'ps-keep-it-fun', title: 'When enjoyment changes', subcategory: 'psychology', minutes: 6,
  stage: 'understand', age: mental, concepts: ['psychology.enjoyment-and-commitment'],
  tags: ['motivation', 'enjoyment', 'dropout'], related: ['ps-burnout', 'ps-identity', 'tr-more-than-one-sport'],
  changeSummary: 'Rewritten around noticing that enjoyment can change and that goals can be reconsidered, with the dropout research kept. Keeps the 327-athlete study, “protect the fun” and speaking up before quitting; drops the 70 % myth paragraph and the US survey and team-sport figures that weren’t re-checked.',
  blocks: [
    opening('The sport you loved at eleven can feel different at fifteen. That isn’t a failure. Enjoyment changes as you, your team and your load change, and it is worth looking at before you decide anything.'),
    explain('Enjoyment is information', 'When practice starts to feel like a chore, the useful question is what changed. More load or school pressure? A new coach, role or level? Friends who left? Sometimes it is one fixable thing. Sometimes it is a sign that what you want from sport has shifted, and that is allowed.'),
    visual('what-still-matters'),
    explain('Commitment that can be reconsidered', 'Committing to a season is a good thing; teammates rely on you. But a commitment can be reviewed. You might change your role, level or sport, play a second sport alongside, or step back for a planned break. Talking it through with your coach or family before you walk away keeps more options open. Feeling drained and joyless for weeks is different from a dip: that is worth telling someone about.'),
    evidence('What research on staying in sport found', 'In 327 regular youth sport players, about 13 years old, 26 had dropped out a year later. Those who enjoyed their sport more and intended to continue were less likely to drop out, and feeling accepted by teammates mattered too. A systematic review of 43 studies grouped the reasons young people leave into five areas: lack of enjoyment, feeling less competent, social pressures, competing priorities and physical factors like growth and injury. These are patterns across groups, not predictions about you.',
      ['enjoyment-dropout', 'dropout-factors'], { simple: 'Young athletes who enjoy their sport and feel accepted tend to keep playing.' }),
    example('Priya’s season (a made-up example)', 'Priya, 14, a basketball player, was ready to quit after a season of only drills. Before deciding, she wrote down what she still liked: playing with her friends and scrimmages. She told her coach she missed game play and asked a friend to join the team. Her coach added a short scrimmage to Fridays. She decided to stay for the season and look again in the summer.'),
    scenario([
      node('a', 'You have dreaded practice for a few weeks. What is a useful first step?', [
        ['Notice what changed and tell your coach or a parent what you miss.', 'best', 'It turns a vague feeling into something that can sometimes be changed.'],
        ['Quit tonight so the feeling stops.', 'more_info', 'Stepping back can be the right choice, but deciding in the middle of a low patch is hard. Talking first keeps options open.'],
        ['Push through and say nothing; real athletes don’t complain.', 'unsafe', 'Weeks of dread are information, not weakness. Hiding it usually makes it heavier.'],
      ], 'b'),
      node('b', 'After talking, you realise you want a different level or a second sport. What fits?', [
        ['Finish what you promised this season if you can, and plan the change with your coach and family.', 'best', 'It respects your teammates and your own change of direction.'],
        ['Stay forever because you committed once.', 'more_info', 'Commitments can be reviewed. Changing your goal is allowed.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If sport has felt heavy and joyless for weeks, or you feel hopeless, talk to someone you trust. “Need to talk to someone?” in the app lists free, confidential help.', 'support'),
    retrieve('What part of sport still matters to you?', 'Only you can answer that: the people, getting better, competing, moving. Naming it helps you decide what to protect or change, and whether your goal needs reconsidering.',
      'If you stop enjoying a sport, you have to quit or keep going exactly as before.'),
    reflect('What part of your sport still feels like yours? Is there one thing you could change to protect it?'),
    closing('Enjoyment can change. You are allowed to look at why, and to change your plan.'),
  ],
};

export default {
  sources,
  claims,
  visuals,
  lessons: [control, breathing, acceptance, pressureFromOthers, teammates, burnout, debrief, selfTalk, imagery, routines, perfectionism, goals, focus, feedbackTalk, leadership, enjoyment],
};
