/**
 * Campus expansion batch: supplements. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: E140–E179 (batches/README.md).
 *
 * Every source below was checked on 9 December 2026 against its own abstract, full text
 * or official page (the url in the record). No dose from any source is used anywhere:
 * the lessons teach how to read a claim, never how to take a product.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const all = { minAge: 13 };
const NO_PERCENT = 'no_percentage_conversion';
const NO_YOUTH_DOSE = 'no_youth_dose';
const NO_PERSONAL = 'no_personal_prediction';
const NO_RANKING = 'no_head_to_head_ranking';
const ci95 = (lower, upper) => ({ type: 'confidence', level: 0.95, lower, upper });

function source(id, fields) {
  return {
    id, revision: 1, accessDate: CHECKED, reviewState: 'source_checked', retractionStatus: 'none_known', corrections: [],
    doi: null, pmid: null, studyCount: null, studyCountMissing: 'not_applicable',
    participantCount: null, participantCountMissing: 'not_applicable', countScope: null, ...fields,
  };
}

function claim(id, fields) {
  return {
    id: `athle.claim.${id}`, revision: 1, reviewState: 'source_checked', editorialStatus: 'supported',
    forbiddenInterpretations: [], sourceLocator: `register:${fields.sourceIDs[0]}`, ...fields,
  };
}
const QUAL = { effect: null, chartable: false };

const sources = [
  source('E140', {
    authors: 'Saunders et al.', year: 2017, title: 'β-alanine supplementation to improve exercise capacity and performance: a systematic review and meta-analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27797728/', pmid: '27797728', doi: '10.1136/bjsports-2016-096396',
    kind: 'meta_analysis', design: 'Systematic review and three-level meta-analysis of double-blind, placebo-controlled studies',
    population: 'Healthy participants of any training status; studies mostly in adults.',
    studyCount: 40, studyCountMissing: null, participantCount: 1461, participantCountMissing: null,
    countScope: '40 studies, 65 exercise protocols, 70 exercise measures, 1,461 participants',
    finding: 'Overall effect size 0.18 (95 % CI 0.08 to 0.28). Exercise duration moderated the effect. In tasks lasting 0.5–10 min, exercise capacity tests 0.4998 (95 % CI 0.246 to 0.753) versus performance tests 0.1078 (95 % CI −0.201 to 0.416). Training status did not moderate the effect.',
    limitation: 'Mostly adults and lab tests; capacity tests (going until you can’t) are not the same as a race or a game; checked at abstract level.',
  }),
  source('E141', {
    authors: 'Trexler et al.', year: 2015, title: 'International society of sports nutrition position stand: Beta-Alanine',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26175657/', pmid: '26175657', doi: '10.1186/s12970-015-0090-y',
    kind: 'guidance', design: 'Position stand (narrative review by a sports-nutrition society)',
    population: 'Mostly healthy adults in the studies reviewed.',
    finding: 'Beta-alanine raises muscle carnosine, which acts as a buffer inside muscle. The only reported side effect is paraesthesia (tingling). Effects were more pronounced in all-out tasks lasting 1 to 4 min; more research is needed for strength and for endurance beyond 25 min.',
    limitation: 'A position from a society whose members work with supplements; the dosing statements in it are not used by the app and are not youth guidance.',
  }),
  source('E142', {
    authors: 'Grgic et al.', year: 2021, title: 'International Society of Sports Nutrition position stand: sodium bicarbonate and exercise performance',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8427947/', pmid: '34503527', doi: '10.1186/s12970-021-00458-w',
    kind: 'guidance', design: 'Position stand based on a review of the literature',
    population: 'Mostly adults in the studies reviewed (men and women).',
    finding: 'Effects are mostly established for high-intensity tasks lasting between 30 s and 12 min. The most common side effects are bloating, nausea, vomiting and abdominal pain; they vary between and within people and may harm performance. A portion of the effect seems placebo-driven.',
    limitation: 'A society position with dosing statements the app never uses; adult evidence, no youth guidance.',
  }),
  source('E143', {
    authors: 'Senefeld et al.', year: 2020, title: 'Ergogenic Effect of Nitrate Supplementation: A Systematic Review and Meta-analysis',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7494956/', pmid: '32936597', doi: '10.1249/MSS.0000000000002363',
    kind: 'meta_analysis', design: 'Systematic review and random-effects meta-analysis of randomised, crossover, placebo-controlled studies',
    population: 'Young, healthy adults, mostly recreationally active men.',
    studyCount: 80, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_reported',
    countScope: '80 studies of 2,033 articles screened; participant total not given in the abstract',
    finding: 'Overall d = 0.174 (95 % CI 0.120 to 0.229). Well-trained endurance athletes: d = 0.021 (95 % CI −0.103 to 0.144). Studies with only women: d = 0.116 (95 % CI −0.126 to 0.358). Not modulated by oxygen level.',
    limitation: 'The effect is small and mostly in young men; few studies in women; not teenagers; an interval crossing zero is not proof of no effect.',
  }),
  source('E144', {
    authors: 'Van Wagoner et al.', year: 2017, title: 'Chemical Composition and Labeling of Substances Marketed as Selective Androgen Receptor Modulators and Sold via the Internet',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5820696/', pmid: '29183075', doi: '10.1001/jama.2017.17069',
    kind: 'study', design: 'Chemical analysis of products bought online (research letter)',
    population: '44 products sold online as SARMs in 2016 (products, not people).',
    studyCount: 1, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_applicable',
    countScope: '44 products tested',
    finding: '23 of 44 (52 %) contained one or more SARMs; 17 (39 %) contained another unapproved drug; no active compound in 4 (9 %); substances not on the label in 11 (25 %); the amount matched the label in only 18 (41 %) and differed substantially in 26 (59 %).',
    limitation: 'A limited sample bought in the USA in 2016; today’s products may differ, which is the point: a label can’t tell you.',
  }),
  source('E145', {
    authors: 'U.S. Food and Drug Administration', year: null, title: 'Caution: Bodybuilding Products Can Be Risky',
    url: 'https://www.fda.gov/consumers/consumer-updates/caution-bodybuilding-products-can-be-risky',
    kind: 'guidance', design: 'Government consumer update', living: true,
    population: 'Consumers of bodybuilding products.',
    finding: 'Some bodybuilding products illegally contain steroids or steroid-like substances and are labelled as dietary supplements; the FDA does not review supplements for safety and effectiveness before they are sold; it has reports of serious liver injury, and such substances have been linked to heart attack, stroke and blood clots.',
    limitation: 'A US regulator’s page that changes over time; it lists possible harms, not how often they happen.',
  }),
  source('E146', {
    authors: 'U.S. Anti-Doping Agency', year: null, title: 'Prohibited List',
    url: 'https://www.usada.org/athletes/substances/prohibited-list/',
    kind: 'rules', design: 'Anti-doping agency athlete resource', living: true,
    population: 'Athletes under anti-doping rules.',
    finding: 'WADA updates the Prohibited List every year and the new list takes effect on January 1; it lists what is prohibited in competition, out of competition and in particular sports. Medications can be checked on Global DRO; the agency can’t tell athletes which supplements are safe.',
    limitation: 'One national agency’s page; rules for a school, league or country can differ.',
  }),
  source('E147', {
    authors: 'U.S. Anti-Doping Agency', year: null, title: 'Anti-Doping 101: Athlete Information',
    url: 'https://www.usada.org/resources',
    kind: 'rules', design: 'Anti-doping agency athlete resource', living: true,
    population: 'Athletes under anti-doping rules.',
    finding: 'An athlete is responsible for any prohibited substance found in their body, regardless of intent (strict liability).',
    limitation: 'Applies where anti-doping rules apply; not every school or youth competition tests.',
  }),
  source('E148', {
    authors: 'U.S. Anti-Doping Agency', year: null, title: 'Therapeutic Use Exemptions (TUEs)',
    url: 'https://www.usada.org/athletes/tue/',
    kind: 'rules', design: 'Anti-doping agency athlete resource', living: true,
    population: 'Athletes under US anti-doping rules.',
    finding: 'When an illness or condition requires a medication on the Prohibited List, a Therapeutic Use Exemption can be granted; athletes in testing pools need it before using the medication, and other athletes can check whether they need one.',
    limitation: 'The process differs by country, level and federation; the lesson can’t say whether a medicine is allowed.',
  }),
  source('E149', {
    authors: 'Wolfe', year: 2017, title: 'Branched-chain amino acids and muscle protein synthesis in humans: myth or reality?',
    url: 'https://pubmed.ncbi.nlm.nih.gov/28852372/', pmid: '28852372', doi: '10.1186/s12970-017-0184-9',
    kind: 'review', design: 'Brief narrative review',
    population: 'Human studies of muscle protein synthesis.',
    studyCount: null, studyCountMissing: 'not_reported', participantCount: null, participantCountMissing: 'not_reported',
    finding: 'No human study was found that measured muscle protein synthesis after BCAAs alone taken by mouth; two infusion studies found BCAAs lowered both synthesis and breakdown. The author concludes the claim that BCAAs alone build muscle is unwarranted.',
    limitation: 'One author’s review with declared industry ties; it is about BCAAs alone, not about protein from food.',
  }),
];

const claims = [
  claim('beta-alanine-overall', {
    sourceIDs: ['E140'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Across placebo-controlled studies, beta-alanine had a small average effect on exercise measures.',
    population: 'Healthy participants, mostly adults.', outcome: 'Exercise capacity and performance measures', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'es', value: 0.18, interval: ci95(0.08, 0.28), nullValue: 0 },
    sample: { studies: 40, effects: 70, totalParticipants: 1461, outcomeParticipants: 1461 },
    limitations: ['Mostly adults and lab tests', 'Not a percentage and not a personal benefit'],
    forbiddenInterpretations: [NO_PERCENT, NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('beta-alanine-capacity', {
    sourceIDs: ['E140'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In tasks of half a minute to ten minutes, the average effect was larger in capacity tests (going until you can’t) than in performance tests (a set distance or time).',
    population: 'Healthy participants, mostly adults.', outcome: 'Exercise capacity (time to exhaustion) in 0.5–10 min tasks', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'es', value: 0.4998, interval: ci95(0.246, 0.753), nullValue: 0 },
    sample: { studies: 40, totalParticipants: 1461, outcomeParticipants: null, outcomeParticipantsMissing: 'not_reported' },
    limitations: ['A subgroup', 'Capacity tests are not races or games'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('beta-alanine-performance', {
    sourceIDs: ['E140'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the same task lengths, the average effect on performance tests was smaller and its interval crossed zero.',
    population: 'Healthy participants, mostly adults.', outcome: 'Exercise performance in 0.5–10 min tasks', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'es', value: 0.1078, interval: ci95(-0.201, 0.416), nullValue: 0 },
    sample: { studies: 40, totalParticipants: 1461, outcomeParticipants: null, outcomeParticipantsMissing: 'not_reported' },
    limitations: ['A subgroup', 'Crossing zero is not proof of no effect'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('beta-alanine-tingling', {
    sourceIDs: ['E141'], evidenceClass: 'guidance', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Beta-alanine works as a buffer inside muscle over weeks; tingling (paraesthesia) is its reported side effect, and benefits were clearest in all-out tasks of a few minutes.',
    population: 'Mostly healthy adults.', limitations: ['A society position, not an independent review', 'No youth guidance'],
    forbiddenInterpretations: [NO_YOUTH_DOSE],
  }),
  claim('bicarbonate-context', {
    sourceIDs: ['E142'], evidenceClass: 'guidance', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Bicarbonate’s studied effects are mostly in hard efforts of about half a minute to twelve minutes; stomach side effects are common enough to matter and can harm performance, and part of the effect seems to be placebo.',
    population: 'Mostly adults.', limitations: ['A society position', 'No youth guidance'],
    forbiddenInterpretations: [NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('nitrate-overall', {
    sourceIDs: ['E143'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Across placebo-controlled studies, nitrate had a small average effect on exercise performance.',
    population: 'Young, healthy adults, mostly recreationally active men.', outcome: 'Exercise performance', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'd', value: 0.174, interval: ci95(0.120, 0.229), nullValue: 0 },
    sample: { studies: 80, totalParticipants: null, totalParticipantsMissing: 'not_reported', outcomeParticipants: null, outcomeParticipantsMissing: 'not_reported' },
    limitations: ['Small effect', 'Mostly young men', 'Not teenagers'],
    forbiddenInterpretations: [NO_PERCENT, NO_YOUTH_DOSE, NO_PERSONAL],
  }),
  claim('nitrate-well-trained', {
    sourceIDs: ['E143'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In studies of well-trained endurance athletes, the average effect was close to zero and its interval crossed zero.',
    population: 'Well-trained endurance athletes.', outcome: 'Exercise performance', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'd', value: 0.021, interval: ci95(-0.103, 0.144), nullValue: 0 },
    sample: { studies: 80, totalParticipants: null, totalParticipantsMissing: 'not_reported', outcomeParticipants: null, outcomeParticipantsMissing: 'not_reported' },
    limitations: ['A subgroup', 'Crossing zero is not proof of no effect'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL, NO_RANKING],
  }),
  claim('nitrate-women', {
    sourceIDs: ['E143'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In the few studies with only women, the interval crossed zero.',
    population: 'Women in nitrate studies.', outcome: 'Exercise performance', comparator: 'Placebo',
    effect: { type: 'standardized', metric: 'd', value: 0.116, interval: ci95(-0.126, 0.358), nullValue: 0 },
    sample: { studies: 80, totalParticipants: null, totalParticipantsMissing: 'not_reported', outcomeParticipants: null, outcomeParticipantsMissing: 'not_reported' },
    limitations: ['Few studies', 'Absence of evidence is not evidence of no effect'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL, NO_RANKING],
  }),
  claim('sarms-contained', {
    sourceIDs: ['E144'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Of 44 products sold online as SARMs, 23 contained one or more SARMs.',
    population: 'Products bought online in 2016.',
    effect: { type: 'count', numerator: 23, denominator: 44, denominatorScope: 'products tested' },
    limitations: ['One limited sample of products'], forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('sarms-other-drug', {
    sourceIDs: ['E144'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Another 17 of the 44 contained a different unapproved drug.',
    population: 'Products bought online in 2016.',
    effect: { type: 'count', numerator: 17, denominator: 44, denominatorScope: 'products tested' },
    limitations: ['One limited sample of products'], forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('sarms-unlisted', {
    sourceIDs: ['E144'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: '11 of the 44 contained substances not listed on the label.',
    population: 'Products bought online in 2016.',
    effect: { type: 'count', numerator: 11, denominator: 44, denominatorScope: 'products tested' },
    limitations: ['One limited sample of products'], forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('sarms-label-match', {
    sourceIDs: ['E144'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In only 18 of the 44 did the amount of the active compound match the label.',
    population: 'Products bought online in 2016.',
    effect: { type: 'count', numerator: 18, denominator: 44, denominatorScope: 'products tested' },
    limitations: ['One limited sample of products'], forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('bodybuilding-products-risk', {
    sourceIDs: ['E145'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Some bodybuilding products sold as supplements illegally contain steroids or steroid-like substances; supplements aren’t reviewed for safety before they are sold, and serious liver injury has been reported.',
    population: 'Consumers of bodybuilding products.', limitations: ['Lists possible harms, not how often they happen'],
  }),
  claim('prohibited-list-yearly', {
    sourceIDs: ['E146'], evidenceClass: 'guidance', ...QUAL,
    statement: 'The Prohibited List is updated every year and the new list takes effect on January 1; some substances are prohibited only in competition or only in certain sports.',
    population: 'Athletes under anti-doping rules.', limitations: ['Rules differ by country, league and level'],
  }),
  claim('strict-liability', {
    sourceIDs: ['E147'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Under anti-doping rules, an athlete is responsible for any prohibited substance found in their body, whatever they intended.',
    population: 'Athletes under anti-doping rules.', limitations: ['Only where those rules apply'],
  }),
  claim('tue-exists', {
    sourceIDs: ['E148'], evidenceClass: 'guidance', ...QUAL,
    statement: 'A medically needed medicine that is on the Prohibited List can be allowed through a Therapeutic Use Exemption; some athletes need it in advance.',
    population: 'Athletes under anti-doping rules.', limitations: ['The process differs by country and level'],
  }),
  claim('bcaa-alone-unwarranted', {
    sourceIDs: ['E149'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'A review found no human study measuring muscle building after BCAAs alone taken by mouth, and concluded the muscle-building claim for BCAAs alone is unwarranted.',
    population: 'Human muscle protein studies.', limitations: ['One author’s narrative review with declared industry ties', 'About BCAAs alone, not protein from food'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.beta-alanine-tasks', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Beta-alanine: it depends on the test',
    caption: 'Average effects against placebo (40 studies, 1,461 people, mostly adults). The second and third rows are subgroups of tasks lasting half a minute to ten minutes. Not a percentage and not your personal benefit.',
    altText: 'Three estimates on a scale with zero marked as no difference. All tasks: 0.18, 95 % confidence interval 0.08 to 0.28. Capacity tests: 0.4998, interval 0.246 to 0.753. Performance tests: 0.1078, interval −0.201 to 0.416, which crosses zero.',
    sourceIDs: ['E140'], claimIDs: ['athle.claim.beta-alanine-overall', 'athle.claim.beta-alanine-capacity', 'athle.claim.beta-alanine-performance'],
    populationLabel: 'Healthy participants, mostly adults', limitationLabel: 'Lab tests; subgroups are not a ranking',
    panels: [{
      label: 'Effect size', metric: 'es', nullValue: 0, scale: 'linear', units: null,
      rows: [
        { label: 'All tasks', claimID: 'athle.claim.beta-alanine-overall', value: 0.18, lower: 0.08, upper: 0.28, intervalType: 'confidence' },
        { label: 'Capacity tests', claimID: 'athle.claim.beta-alanine-capacity', value: 0.4998, lower: 0.246, upper: 0.753, intervalType: 'confidence' },
        { label: 'Performance tests', claimID: 'athle.claim.beta-alanine-performance', value: 0.1078, lower: -0.201, upper: 0.416, intervalType: 'confidence' },
      ],
    }],
  },
  {
    id: 'athle.visual.nitrate-who', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Nitrate: who was studied changes the answer',
    caption: 'Average effects against placebo across 80 studies of young, healthy adults. The lower rows are subgroups, not a head-to-head comparison and not a personal forecast.',
    altText: 'Three estimates on a scale with zero marked as no difference. All studies: d 0.174, 95 % confidence interval 0.120 to 0.229. Well-trained endurance athletes: 0.021, interval −0.103 to 0.144. Studies with only women: 0.116, interval −0.126 to 0.358. The last two cross zero.',
    sourceIDs: ['E143'], claimIDs: ['athle.claim.nitrate-overall', 'athle.claim.nitrate-well-trained', 'athle.claim.nitrate-women'],
    populationLabel: 'Young, healthy adults, mostly men', limitationLabel: 'Small effects; few studies in women; no teenagers',
    panels: [{
      label: 'Cohen’s d', metric: 'd', nullValue: 0, scale: 'linear', units: null,
      rows: [
        { label: 'All studies', claimID: 'athle.claim.nitrate-overall', value: 0.174, lower: 0.120, upper: 0.229, intervalType: 'confidence' },
        { label: 'Well-trained endurance athletes', claimID: 'athle.claim.nitrate-well-trained', value: 0.021, lower: -0.103, upper: 0.144, intervalType: 'confidence' },
        { label: 'Studies with only women', claimID: 'athle.claim.nitrate-women', value: 0.116, lower: -0.126, upper: 0.358, intervalType: 'confidence' },
      ],
    }],
  },
  {
    id: 'athle.visual.sarms-labels', evidenceClass: 'empirical', chartType: 'counts',
    title: 'What was really in 44 “SARMs”',
    caption: 'Products bought online in one 2016 study: counts out of 44 tested. A small sample of products, not people, and not a guide to any product sold today.',
    altText: 'Bars out of 44 products tested: 23 contained a SARM, 17 contained a different unapproved drug, 11 contained substances not on the label, and in only 18 did the amount match the label.',
    sourceIDs: ['E144'], claimIDs: ['athle.claim.sarms-contained', 'athle.claim.sarms-other-drug', 'athle.claim.sarms-unlisted', 'athle.claim.sarms-label-match'],
    populationLabel: 'Products sold online as SARMs', limitationLabel: 'One limited sample from 2016',
    denominator: 44, denominatorLabel: 'products tested',
    rows: [
      { label: 'Products tested', value: 44 },
      { label: 'Contained a SARM', value: 23, claimID: 'athle.claim.sarms-contained' },
      { label: 'Contained another unapproved drug', value: 17, claimID: 'athle.claim.sarms-other-drug' },
      { label: 'Had substances not on the label', value: 11, claimID: 'athle.claim.sarms-unlisted' },
      { label: 'Amount matched the label', value: 18, claimID: 'athle.claim.sarms-label-match' },
    ],
  },
  {
    id: 'athle.visual.three-medicine-questions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three separate questions',
    caption: 'A teaching model: three questions with three different people who can answer them.',
    altText: 'Three columns. Is it legal where I live: the law. Is it right for me: a doctor or pharmacist. Is it allowed in my sport today: the current official list and your anti-doping agency.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Is it legal?', items: ['The law where you live', 'Bought from a real pharmacy'] },
      { title: 'Is it right for me?', items: ['A doctor or pharmacist', 'Your health and other medicines'] },
      { title: 'Is it allowed in my sport today?', items: ['The current official list', 'Your anti-doping agency or federation'] },
    ],
  },
  {
    id: 'athle.visual.buffer-questions', evidenceClass: 'concept', chartType: 'flow',
    title: 'Before believing a buffer claim',
    caption: 'A reasoning framework, a teaching model: it can’t tell you whether a product suits you.',
    altText: 'Four questions in a row: what task was tested, who was tested, what side effects were looked for, and whether the feeling proves anything.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'What task?', text: 'Length and kind of effort' },
      { title: 'Who?', text: 'Age, sport, training' },
      { title: 'Side effects?', text: 'Stomach, tingling, other' },
      { title: 'Feeling or result?', text: 'A sensation isn’t a benefit' },
    ],
  },
];

export const SU_BUFFERS = {
  id: 'su-buffers', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Tingling and stomach aches aren’t proof', subcategory: 'supplements', minutes: 8, stage: 'compare', age: all,
  concepts: ['supplements.beta-alanine', 'supplements.bicarbonate'], safetyTags: ['supplements'],
  tags: ['supplements', 'evidence', 'buffers'], related: ['su-evidence', 'su-checklist', 'su-marketing'],
  blocks: [
    opening('Two well-known supplements are sold as “buffers” against the burn of hard efforts. One is known for a tingling feeling, the other for upset stomachs. Neither feeling tells you the product is working.'),
    explain('What a buffer is meant to do', 'Very hard efforts make muscles more acidic, and that is one of the things that makes you slow down. Beta-alanine is meant to raise a buffer inside the muscle over weeks. Sodium bicarbonate is meant to raise a buffer in the blood for a few hours. Both ideas are real chemistry. Whether they matter for you depends on what your sport actually asks of you.'),
    evidence('Beta-alanine: it depends on the test', 'A review of 40 placebo-controlled studies with 1,461 participants, mostly adults, found a small overall effect (effect size 0.18, 95 % CI 0.08 to 0.28). In tasks lasting half a minute to ten minutes, the effect was larger in capacity tests, where people go until they can’t (0.4998, 95 % CI 0.246 to 0.753), than in performance tests over a set distance or time (0.1078, 95 % CI −0.201 to 0.416, crossing zero). A race or a game is closer to a performance test.',
      ['beta-alanine-overall', 'beta-alanine-capacity', 'beta-alanine-performance'],
      { simple: 'A small average effect in adults, clearest in lab tests of going until you can’t.' }),
    visual('beta-alanine-tasks'),
    evidence('The tingle', 'Its reported side effect is tingling of the skin. A position statement describes the tingle as a side effect, not as a sign of benefit. The benefit, where there is one, builds up in the muscle over weeks; the tingle comes and goes within the hour.',
      ['beta-alanine-tingling'], { cls: 'guidance', simple: 'Feeling the tingle doesn’t mean it’s helping.' }),
    evidence('Bicarbonate: the stomach is part of the result', 'Its studied effects are mostly in hard efforts lasting about 30 s to 12 min. Bloating, nausea, vomiting and stomach pain are its common side effects; they differ between people and from one day to the next, and they can make performance worse. Part of the effect in studies seems to be placebo.',
      ['bicarbonate-context'], { cls: 'guidance', simple: 'Effects are task-specific, and an upset stomach can cancel them out.' }),
    explain('Why this isn’t a self-experiment guide', 'Trying a product “to see if it works” on your own sounds scientific, but one person on one day can’t separate the product from sleep, nerves, the weather or expecting it to work. Your stomach on a race morning is not a lab. This lesson gives no amounts and no timings on purpose: whether any of this fits a growing athlete is a question for a doctor or a registered sports dietitian, and for drug-tested sport the current rules.'),
    visual('buffer-questions'),
    example('Two made-up athletes', 'Mia, a 400 m runner, reads that a buffer “improves performance”. Theo, a footballer, reads the same post. The studies were mostly adults doing short, all-out lab tests. Mia’s event is at least close to that kind of effort; Theo’s game is ninety minutes of mixed running, sprints and skill. Neither of them can tell from the post whether it suits a sixteen-year-old, and an upset stomach before a race would be a real cost for both.'),
    scenario([
      node('a', 'A teammate says: “I feel the tingle, so it’s definitely working.” What do you say?', [
        ['“The tingle is a side effect. Whether it helps depends on the task and was measured over weeks, not felt.”', 'best', 'You separated a sensation from a result.'],
        ['“Then I should try it too.”', 'unsafe', 'A feeling in someone else is not evidence for you, and you haven’t asked anyone qualified.'],
        ['“Supplements never do anything.”', 'more_info', 'Too broad: some ingredients have measured effects in some tasks. The question is whether this one fits this situation.'],
      ], 'b'),
      node('b', 'Your coach mentions bicarbonate for a championship next week. What’s the most useful response?', [
        ['Ask whether a doctor or sports dietitian should be involved, and point out you’ve never tried it.', 'best', 'Something new before a big event, with known stomach effects, needs qualified advice, and new things belong in practice, not a final.'],
        ['Look up an amount online and try it on the day.', 'unsafe', 'An unfamiliar product on competition day, with no qualified advice, is exactly the risk this lesson is about.'],
        ['Say no politely and keep your normal routine.', 'reasonable', 'Always a fine choice. Asking why it was suggested can still teach you something.'],
      ]),
    ]),
    safety('Severe stomach pain, repeated vomiting or feeling faint after taking any product needs medical help. Tell an adult straight away.', 'emergency'),
    retrieve('Does tingling prove a product is improving performance?', 'No. Tingling is a side effect. Benefit, where it exists, depends on the task and was measured against a placebo over weeks; a sensation can’t show it.', 'If I can feel it, it must be working.'),
    reflect('Which part of your sport is a short, very hard effort, and which part is something else entirely?'),
    closing('A feeling in your skin or stomach is information about the product, not about your progress.'),
  ],
};

export const SU_NITRATE = {
  id: 'su-nitrate', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Beetroot juice and the question of who', subcategory: 'supplements', minutes: 6, stage: 'compare', age: all,
  concepts: ['supplements.nitrate-and-beetroot'], safetyTags: ['supplements'],
  tags: ['supplements', 'evidence', 'endurance'], related: ['su-evidence', 'su-food-first', 'su-checklist'],
  blocks: [
    opening('Beetroot juice is sold as a natural endurance boost. The research behind it is a good lesson in why “it worked in a study” always needs a second question: in whom, doing what?'),
    explain('What nitrate is', 'Nitrate is found in vegetables such as beetroot, spinach and rocket. The body can turn some of it into nitric oxide, which is involved in blood flow and how muscles use oxygen. Concentrated shots and juices are sold to athletes on that basis. Eating vegetables is ordinary food; a concentrated product is a supplement with its own questions.'),
    evidence('A small average effect', 'A review of 80 placebo-controlled studies in young, healthy adults found a small average improvement in exercise performance (d = 0.174, 95 % CI 0.120 to 0.229). The authors call the effect objectively small, and most of the people studied were recreationally active men.',
      ['nitrate-overall'], { simple: 'On average a small effect, mostly in young men who were active but not elite.' }),
    evidence('Who was studied changes the answer', 'In studies of well-trained endurance athletes the average was close to zero (d = 0.021, 95 % CI −0.103 to 0.144). In the few studies with only women it was uncertain (d = 0.116, 95 % CI −0.126 to 0.358). An interval crossing zero doesn’t prove there is no effect; it means the studies can’t tell. None of these studies were in teenagers.',
      ['nitrate-well-trained', 'nitrate-women'], { simple: 'Well-trained athletes showed almost nothing; for women and teenagers we mostly don’t know.' }),
    visual('nitrate-who'),
    explain('Protocol, training status, outcome', 'Three things decide whether a nitrate result tells you anything. The protocol: what was taken, for how long, and was the comparison a placebo. The people: their age, sex and how trained they were. The outcome: a cycling time trial in a lab is not a tennis match. A result that holds in one box doesn’t automatically hold in the others.'),
    example('A made-up headline', '“Beetroot makes athletes faster.” Behind it: a group of recreationally active men in their twenties, one cycling test in a lab, compared with a juice with the nitrate taken out. A seventeen-year-old swimmer reading it can’t tell from the headline whether any of that matches her.'),
    scenario([
      node('a', 'A friend says a beetroot shot will improve your basketball game because a study showed better endurance. What’s the best question to ask?', [
        ['“Who was in the study, and what exactly did they measure?”', 'best', 'That’s the question that decides whether the result applies to you at all.'],
        ['“Is it natural?”', 'more_info', 'Natural doesn’t answer whether it works for this task, or whether a concentrated product is the same as food.'],
        ['“How much should I drink?”', 'unsafe', 'That skips straight to a dose before you know whether it applies, and amounts are for qualified advice.'],
      ]),
    ]),
    rule('What ATHLE does', 'Campus explains research. It never suggests a supplement, an amount or a timing, and nothing in your plan depends on taking one.'),
    retrieve('Would a result in one endurance test establish benefit in every sport?', 'No. The effect depended on who was studied, and a lab endurance test is a different outcome from a game, a sprint or a skill. Each sport and group needs its own evidence.'),
    reflect('When you read a “studies show” claim, which question do you usually forget to ask?'),
    closing('“In whom, doing what?” turns a headline back into a question you can answer.'),
  ],
};

export const SU_SARMS = {
  id: 'su-sarms', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: '“Research only” is not a safety label', subcategory: 'supplements', minutes: 6, stage: 'apply', age: all,
  concepts: ['supplements.sarms-and-muscle-marketing'], safetyTags: ['supplements'],
  tags: ['supplements', 'marketing', 'anti-doping'], related: ['su-risks', 'su-marketing', 'su-checklist'],
  blocks: [
    opening('Some muscle products are sold online with clean labels, lab photos and the words “for research only”. That wording is not approval. It usually means the seller is avoiding the rules for things people swallow.'),
    explain('What SARMs are', 'SARMs are drugs designed to act on the same receptors as testosterone. None is approved as a medicine for building muscle, and they are banned in drug-tested sport. They are sold online anyway, often in supplement-style packaging, with before-and-after photos and influencer codes.'),
    evidence('What was really inside', 'Researchers bought 44 products sold online as SARMs and tested them. Only 23 contained a SARM; 17 contained a different unapproved drug; 11 had substances not listed on the label; and in only 18 did the amount match the label. That was one sample from 2016, but it shows the problem: the label can’t tell you what you’re getting.',
      ['sarms-contained', 'sarms-other-drug', 'sarms-unlisted', 'sarms-label-match'],
      { simple: 'In one test of 44 products, many didn’t contain what the label said.' }),
    visual('sarms-labels'),
    evidence('Why a regulator warns about them', 'The US Food and Drug Administration warns that some bodybuilding products sold as supplements illegally contain steroids or steroid-like substances. Supplements aren’t reviewed for safety before they are sold, and the agency has reports of serious liver injury; such substances have also been linked to heart attack, stroke and blood clots.',
      ['bodybuilding-products-risk'], { cls: 'guidance', simple: 'A supplement-style label doesn’t mean anyone checked it was safe.' }),
    explain('How the marketing works', 'The pitch borrows the look of science: chemical names, lab glassware, “clinically researched”. It borrows the look of supplements: tubs, flavours, a shop page. And it borrows trust from people you follow. None of those is evidence of approval, safety or what is in the bottle.'),
    example('A made-up shop page', '“Research chemical. Not for human consumption. Lean gains in four weeks.” The first two sentences say it isn’t meant to be swallowed; the third tells you to swallow it. When a page contradicts itself like that, it is telling you who carries the risk: you.'),
    scenario([
      node('a', 'A gym friend sends you a link: “SARMs, research only, 20 % off with my code.” What do you do?', [
        ['Don’t buy it, and if you’re curious about building muscle, ask a coach or a doctor what actually works for your age.', 'best', 'You avoid an unknown drug and keep the real goal.'],
        ['Buy it because it says research, so it must be tested.', 'unsafe', '“Research only” is a way of avoiding rules, not a test result.'],
        ['Check the reviews on the shop page.', 'more_info', 'Reviews on the seller’s own page can’t tell you what is in a bottle or whether it is safe.'],
      ], 'b'),
      node('b', 'Your friend has already been using it and says they feel unwell and their skin looks yellowish. What now?', [
        ['Tell them to see a doctor today and say exactly what they took; help them tell an adult.', 'best', 'Yellowing skin can be a sign of liver trouble and needs a doctor. Saying what was taken helps the doctor.'],
        ['Tell them to stop and wait to see if it passes.', 'unsafe', 'Stopping is good, but possible liver signs need a medical check, not waiting.'],
      ]),
    ]),
    safety('If someone feels seriously unwell after taking a product, get medical help and take the packaging with you. Being honest about what was taken helps the people treating them.', 'emergency'),
    retrieve('What should you do when an online seller calls a product “research only”?', 'Treat it as a warning, not an approval: it isn’t meant to be swallowed, nobody has checked it for people, the label may not match the contents, and it is banned in tested sport. Don’t buy it, and take muscle-building questions to a qualified adult.'),
    reflect('Who online makes you feel your body should change faster than it is? What do they earn if you believe them?'),
    closing('Building strength takes training, food, sleep and time. Nobody can sell you the time.'),
  ],
};

export const SU_ANTI_DOPING = {
  id: 'su-anti-doping', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Legal, right for you, allowed today', subcategory: 'supplements', minutes: 7, stage: 'understand', age: all,
  concepts: ['supplements.anti-doping-dates'], safetyTags: ['supplements'],
  tags: ['anti-doping', 'medicine', 'rules'], related: ['su-risks', 'su-checklist', 'su-caffeine'],
  blocks: [
    opening('A medicine can be legal, right for you and still not allowed in your sport on a particular day. Those are three separate questions, and each one has a different person who can answer it.'),
    explain('Three questions, three answers', 'Is it legal? That depends on the law where you live and where you got it. Is it right for me? That is for a doctor or pharmacist who knows your health and your other medicines. Is it allowed in my sport today? That depends on the current anti-doping list, the sport, whether you are in competition, and your level. A yes to one question tells you nothing about the others.'),
    visual('three-medicine-questions'),
    evidence('Why “today” matters', 'The Prohibited List is updated every year and the new version takes effect on January 1. Some substances are banned only in competition, and some only in certain sports. So an answer from last season, from a teammate in another sport, or saved in an old lesson can be wrong now.',
      ['prohibited-list-yearly', 'anti-doping-current-list'], { cls: 'guidance', simple: 'The list changes every year, so always check the current one.' }),
    evidence('You are responsible', 'Under anti-doping rules, an athlete is responsible for any prohibited substance found in their body, whatever they intended. “It was in my supplement” or “my friend said it was fine” doesn’t change that.',
      ['strict-liability'], { cls: 'guidance', simple: 'Not meaning to doesn’t protect you under the rules.' }),
    evidence('Needing a banned medicine', 'If you have a medical condition that needs a medicine on the list, there is a route: a Therapeutic Use Exemption. Some athletes need it before they use the medicine. The process depends on your country, level and federation, so your doctor and your anti-doping agency work it out together. Never stop a medicine you need because of a rule you’ve heard about; ask first.',
      ['tue-exists'], { cls: 'guidance', simple: 'There is an official way to use a needed medicine; ask before changing anything.' }),
    rule('What Campus can’t do', 'A saved lesson can never tell you whether a medicine is allowed. ATHLE doesn’t check medicines, and nothing here is clearance. Your doctor, a pharmacist and your sport’s anti-doping agency (many have an online medicine checker) are the ones who can.'),
    example('A made-up cold', 'Lena, 17, competes at national level. She has a cold the week of a championship, and her mum has a cold medicine at home. Legal: yes. Right for her: her pharmacist can say. Allowed in competition this week: she checks the current list through her national agency’s checker and tells the team doctor. Three questions, three answers, and none of them came from a teammate.'),
    scenario([
      node('a', 'A doctor prescribes you a new medicine two weeks before a tested competition. What do you do?', [
        ['Tell the doctor you compete in tested sport, check the medicine with your anti-doping agency, and ask about an exemption if it’s on the list.', 'best', 'You keep the treatment and follow the rules: all three questions answered by the right people.'],
        ['Stop taking it until after the competition, just in case.', 'unsafe', 'Stopping a needed medicine can harm your health. Ask first; there may be an allowed alternative or an exemption.'],
        ['Ask a teammate who took something similar last year.', 'more_info', 'Their sport, level, medicine and the list may all be different, and last year’s list may have changed.'],
      ]),
    ]),
    retrieve('Why must a current official source be checked before a medication decision?', 'Because the list changes every year, some rules apply only in competition or in some sports, and the athlete is responsible for what is in their body. Only the current official source answers “allowed today”.', 'If it’s from a pharmacy and a doctor gave it to me, it must be allowed in sport.'),
    reflect('If you ever needed to check a medicine for your sport, who would you ask first?'),
    closing('Asking before you take something is part of looking after your health and your sport at the same time.'),
  ],
};

export const SU_BCAA_BLENDS = {
  id: 'su-bcaa-blends', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'What you can’t see on the label', subcategory: 'supplements', minutes: 6, stage: 'compare', age: all,
  concepts: ['supplements.bcaas-and-proprietary-blends'], safetyTags: ['supplements'],
  tags: ['supplements', 'marketing', 'protein'], related: ['su-marketing', 'su-protein', 'su-food-first'],
  blocks: [
    opening('Some products sell a few amino acids as if they were the whole of protein. Others hide their amounts inside a “proprietary blend”. Both ask you to trust what you can’t check.'),
    explain('BCAAs in plain words', 'Protein is built from amino acids. Three of them are called branched-chain amino acids, or BCAAs. Building new muscle needs all the essential amino acids together, and ordinary protein foods such as milk, eggs, fish, meat, beans and tofu already contain BCAAs along with the rest. A product with only three of them is a part sold as if it were the whole.'),
    evidence('What the research says about BCAAs alone', 'A review looked for human studies that measured muscle building after BCAAs alone were taken by mouth and found none. The two studies that gave BCAAs by drip found that both muscle building and breakdown went down. The author concludes that the claim that BCAAs alone build muscle is unwarranted. It is one researcher’s review, and he declared industry ties, which is worth knowing too.',
      ['bcaa-alone-unwarranted'], { simple: 'No good evidence that BCAAs alone build muscle.' }),
    explain('Proprietary blends', 'A proprietary blend lists ingredients but not how much of each, only a total. You can’t compare that with any study, because studies test amounts. You can’t tell whether there is a meaningful amount of the ingredient on the front of the tub or a trace of it, and you can’t see whether two products you use overlap. Missing amounts mean the label can’t answer your question.'),
    evidence('Labels and real contents', 'Who checks? Supplements aren’t reviewed for safety before they are sold, and their benefits depend on the ingredient, the amount and the situation. A blend makes all of that harder to judge.',
      ['bodybuilding-products-risk', 'supplements-context'], { cls: 'guidance', simple: 'Nobody checked the tub before it reached the shelf.' }),
    example('A made-up tub', '“Recovery Matrix: proprietary blend, one total amount (BCAAs, glutamine, electrolytes, natural flavour).” Is there more flavour than BCAA? You can’t tell. Compared with a glass of milk and a sandwich, you know exactly what the sandwich is.'),
    scenario([
      node('a', 'A post says: “BCAAs during training stop muscle loss. Link below.” What’s the most useful response?', [
        ['Ask whether ordinary meals and protein foods already cover this, and what evidence there is for BCAAs alone.', 'best', 'That asks whether the product adds anything beyond ordinary food, which is the real question.'],
        ['Buy it: amino acids are what muscle is made of.', 'more_info', 'True for protein in general, but a part isn’t the whole, and the claim for BCAAs alone isn’t supported.'],
        ['Use twice as much to be sure.', 'unsafe', 'More of an unproven product doesn’t make it proven, and amounts belong with qualified advice.'],
      ], 'b'),
      node('b', 'A blend lists eight ingredients and one total. What can you conclude?', [
        ['That I can’t tell how much of anything is in it, so I can’t compare it with any study.', 'best', 'Exactly the limit: without amounts, the evidence can’t be applied.'],
        ['That it’s stronger because it has more ingredients.', 'unsafe', 'More names on a label says nothing about amounts, effects or safety.'],
      ]),
    ]),
    retrieve('What can you conclude if ingredient amounts are missing?', 'Not whether it works or is safe: you can’t compare it with research, can’t tell meaningful amounts from traces, and can’t spot overlaps with other products. Missing information is a reason to ask, not a reason to trust.'),
    reflect('Which product claims around you sound like part of an idea being sold as the whole idea?'),
    closing('Food you can name beats a blend you can’t measure.'),
  ],
};

export default {
  sources, claims, visuals,
  lessons: [SU_BUFFERS, SU_NITRATE, SU_SARMS, SU_ANTI_DOPING, SU_BCAA_BLENDS],
};
