/**
 * Campus expansion batch: long-term (Self-coaching). Lessons, plus the sources, claims and
 * visuals only they use. Source ids for this file: E380–E419 (see batches/README.md).
 *
 * Every source below was checked against its own abstract (Europe PMC, Crossref or the
 * publisher's page) on 9 December 2026. Numbers are only those the abstract states; anything
 * it doesn't give is null with a reason. Scenario people are made up.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const mental = { minAge: 13 };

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
const NO_PERCENT = 'no_percentage_conversion';
const NO_PERSONAL = 'no_personal_prediction';
const NO_CAUSAL = 'no_causal_language';
const NO_PREVALENCE = 'no_prevalence';
const ci95 = (lower, upper) => ({ type: 'confidence', level: 0.95, lower, upper });

const sources = [
  source('E380', {
    authors: 'Barth, Güllich, Macnamara & Hambrick', year: 2022,
    title: 'Predictors of Junior Versus Senior Elite Performance are Opposite: A Systematic Review and Meta-Analysis of Participation Patterns',
    url: 'https://pubmed.ncbi.nlm.nih.gov/35038142/', doi: '10.1007/s40279-021-01625-4', pmid: '35038142',
    corrections: ['Correction published 2022 (doi 10.1007/s40279-022-01653-8)'],
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis (GRADE-rated)',
    population: 'Athletes from local to Olympic level in many sports, compared as higher- versus lower-performing groups.',
    studyCount: 71, studyCountMissing: null, participantCount: 9241, participantCountMissing: null,
    countScope: '71 study reports, 262 athlete samples, 685 effect sizes, 9,241 athletes',
    finding: 'World-class adults (vs national-class) had more childhood/adolescent multi-sport coach-led practice, a later main-sport start, less main-sport practice and slower initial progress; for junior performance the predictors were the opposite (|d| between 0.23 and 0.61). Peer-led play had negligible effects.',
    limitation: 'Retrospective comparisons of groups: associations, not causes, and no forecast for one athlete. Quality of evidence moderate to high for most predictors, low for peer-led play.',
  }),
  source('E381', {
    authors: 'Lally, van Jaarsveld, Potts & Wardle', year: 2010,
    title: 'How are habits formed: Modelling habit formation in the real world',
    url: 'https://doi.org/10.1002/ejsp.674', doi: '10.1002/ejsp.674',
    kind: 'observational', design: 'Longitudinal study, daily self-reports over 12 weeks (published online 2009, issue 2010)',
    population: 'Adult volunteers who chose one eating, drinking or activity behaviour to repeat daily in the same context.',
    participantCount: 96, participantCountMissing: null,
    countScope: '96 volunteers; 82 gave enough data; the curve fitted for 62, well for 39; 84 days of scores',
    finding: 'Time to reach 95 % of a person’s own automaticity plateau ranged from 18 to 254 days. Missing one opportunity did not materially affect habit formation.',
    limitation: 'Small adult sample, simple self-chosen behaviours and self-reported automaticity; no single number of days applies to everyone.',
  }),
  source('E382', {
    authors: 'Bisra, Liu, Nesbit, Salimi & Winne', year: 2018, title: 'Inducing Self-Explanation: a Meta-Analysis',
    url: 'https://doi.org/10.1007/s10648-018-9434-x', doi: '10.1007/s10648-018-9434-x',
    kind: 'meta_analysis', design: 'Meta-analysis, random effects',
    population: 'Learners prompted to explain to themselves while studying or solving problems, across subjects and levels of education.',
    studyCount: 64, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '69 effect sizes from 64 research reports',
    finding: 'Overall weighted mean effect g = .55 for learning outcomes with self-explanation prompts.',
    limitation: 'Academic learning tasks, not sport skills; the confidence interval and participant total were not extracted.',
  }),
  source('E383', {
    authors: 'McKay, Yantha, Hussien, Carter & Ste-Marie', year: 2022,
    title: 'Meta-Analytic Findings of the Self-Controlled Motor Learning Literature: Underpowered, Biased, and Lacking Evidential Value',
    url: 'https://doi.org/10.15626/MP.2021.2803', doi: '10.15626/MP.2021.2803',
    kind: 'meta_analysis', design: 'Meta-analysis with selection-bias models and p-curve',
    population: 'Learners in motor-learning experiments who chose an aspect of their practice, compared with learners yoked to those choices.',
    studyCount: null, studyCountMissing: 'not_extracted', participantCount: 2061, participantCountMissing: null,
    countScope: 'k = 52, N = 2,061 in the naive model',
    finding: 'Naive model g = .44 (95 % CI .31 to .56); only published findings reported a benefit; the weight-function model estimated g = .107 (95 % CI .047 to .18). Sensitivity analyses converged on trivially small effects.',
    limitation: 'The adjusted estimate depends on the bias model; retention tests in lab tasks, not sport seasons.',
  }),
  source('E384', {
    authors: 'Crane & Temple', year: 2015, title: 'A systematic review of dropout from organized sport among children and youth',
    url: 'https://doi.org/10.1177/1356336X14555294', doi: '10.1177/1356336X14555294',
    kind: 'review', design: 'Systematic review using leisure constraints theory',
    population: 'Children and adolescents in organised sport, mostly adolescents; 89% of participants were male.',
    studyCount: 43, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '43 studies included of 557 found',
    finding: 'Five main areas went with dropout: lack of enjoyment, perceptions of competence, social pressures, competing priorities and physical factors (maturation and injuries).',
    limitation: 'Mostly cross-sectional studies and mostly male participants; reasons were rarely examined together.',
  }),
  source('E385', {
    authors: 'Visek, Achrati, Mannix, McDonnell, Harris & DiPietro', year: 2015,
    title: 'The fun integration theory: toward sustaining children and adolescents sport participation',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24770788/', doi: '10.1123/jpah.2013-0180', pmid: '24770788',
    kind: 'observational', design: 'Mixed-method concept mapping',
    population: 'Youth soccer players, coaches and parents.',
    participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '142 youth soccer players, 37 coaches and 57 parents',
    finding: 'Identified 4 fundamental tenets of fun within 11 fun-dimensions made of 81 specific fun-determinants.',
    limitation: 'One sport and one country’s participants; it maps what people say makes sport fun, it doesn’t test what keeps them playing.',
  }),
  source('E386', {
    authors: 'Brenner & AAP Council on Sports Medicine and Fitness', year: 2016,
    title: 'Sports Specialization and Intensive Training in Young Athletes',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27573090/', doi: '10.1542/peds.2016-2148', pmid: '27573090',
    kind: 'guidance', design: 'Clinical report',
    population: 'Young athletes and their families, for pediatricians.',
    finding: 'Specialising too early may have detrimental physical and psychological effects; young athletes who train intensively, specialised or not, can also be at risk.',
    limitation: 'Guidance for counselling, not a measured effect or a personal timetable.',
  }),
  source('E387', {
    authors: 'Sabbagh, Boyland, Hankey & Parrett', year: 2020, title: 'Analysing Credibility of UK Social Media Influencers’ Weight-Management Blogs: A Pilot Study',
    url: 'https://pubmed.ncbi.nlm.nih.gov/33287374/', doi: '10.3390/ijerph17239022', pmid: '33287374',
    kind: 'observational', design: 'Pilot content analysis with a credibility checklist',
    population: 'Weight-management blogs of nine popular UK social media influencers with verified accounts.',
    studyCount: null, studyCountMissing: 'not_applicable', participantCount: null, participantCountMissing: 'not_applicable',
    countScope: '9 influencer blogs, 13 credibility indicators under four themes (transparency, use of other resources, trustworthiness and nutritional criteria, bias)',
    finding: 'Credibility scores ranged from 23 % to 85 %; the highest score went to a registered nutritionist. The authors conclude the blogs may not be credible weight-management resources.',
    limitation: 'A pilot with nine blogs, a new checklist and one topic and country; it describes these blogs, not every creator.',
  }),
];

const claims = [
  claim('junior-senior-opposite', {
    sourceIDs: ['E380'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'What went with being a top junior (earlier main-sport start, more main-sport practice, faster early progress) was the opposite of what went with being a world-class adult (more multi-sport practice as a child, a later start, slower early progress).',
    population: 'Athletes from local to Olympic level in many sports.',
    limitations: ['Associations between groups, not causes', 'Says nothing about one athlete’s future'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL],
  }),
  claim('habit-automaticity', {
    sourceIDs: ['E381'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'When adults repeated one chosen behaviour daily in the same situation, the time for it to become as automatic as it would get varied widely, and missing one opportunity did not materially affect the process.',
    population: 'Adult volunteers with simple self-chosen behaviours.',
    limitations: ['Small adult sample', 'Self-reported automaticity', 'No fixed number of days applies to everyone'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('self-explanation', {
    sourceIDs: ['E382'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Prompting learners to explain to themselves while studying or solving problems improved learning on average.',
    population: 'Learners in academic subjects at several levels of education.', outcome: 'Learning outcomes', comparator: 'No self-explanation prompts',
    effect: { type: 'standardized', metric: 'g', value: 0.55, interval: null, intervalMissing: 'not_extracted', nullValue: 0 },
    sample: { studies: 64, effects: 69, totalParticipants: null, totalParticipantsMissing: 'not_extracted' },
    limitations: ['Academic tasks, not sport skills', 'Interval not extracted'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('self-controlled-naive', {
    sourceIDs: ['E383'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'contested',
    statement: 'Taken at face value, studies of letting learners choose part of their own practice showed a moderate average benefit for motor learning.',
    population: 'Learners in motor-learning experiments.', outcome: 'Retention test performance', comparator: 'Learners yoked to another learner’s choices',
    effect: { type: 'standardized', metric: 'g', value: 0.44, interval: ci95(0.31, 0.56), nullValue: 0 },
    sample: { effects: 52, totalParticipants: 2061, outcomeParticipants: 2061 },
    limitations: ['Only published findings showed a benefit', 'The same review found strong signs of selection bias'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('self-controlled-adjusted', {
    sourceIDs: ['E383'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    sensitivityOf: 'athle.claim.self-controlled-naive', sensitivityMethod: 'weight-function selection model',
    statement: 'Correcting for selective reporting shrank the estimated benefit to a small effect that the authors judged not currently distinguishable from zero.',
    population: 'The same experiments, re-analysed.', outcome: 'Retention test performance', comparator: 'Learners yoked to another learner’s choices',
    effect: { type: 'standardized', metric: 'g', value: 0.107, interval: ci95(0.047, 0.18), nullValue: 0 },
    sample: { effects: 52, totalParticipants: 2061, outcomeParticipants: 2061 },
    limitations: ['Depends on the bias model', 'Not proof that choice never helps'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('dropout-factors', {
    sourceIDs: ['E384'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Studies of young people leaving organised sport point to five main areas: lack of enjoyment, perceptions of competence, social pressures, competing priorities and physical factors such as growth and injury.',
    population: 'Children and adolescents in organised sport, mostly male adolescents.',
    limitations: ['Mostly cross-sectional', 'Mostly male participants', 'Reasons rarely studied together'],
    forbiddenInterpretations: [NO_PREVALENCE, NO_PERSONAL, NO_CAUSAL],
  }),
  claim('fun-determinants', {
    sourceIDs: ['E385'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Youth soccer players, coaches and parents described many specific things that make sport fun, grouped into several dimensions.',
    population: 'Youth soccer players, coaches and parents.',
    limitations: ['One sport', 'Describes what people say, doesn’t test what keeps them playing'],
    forbiddenInterpretations: [NO_PREVALENCE, NO_CAUSAL],
  }),
  claim('specialization-caution', {
    sourceIDs: ['E386'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Specialising in one sport too early may have physical and psychological downsides, and intensive training carries risks whether or not an athlete specialises.',
    population: 'Young athletes and their families.',
    limitations: ['Guidance for doctors and families, not a personal timetable'],
  }),
  claim('influencer-credibility', {
    sourceIDs: ['E387'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'When the weight-management blogs of nine popular UK influencers were checked against 13 credibility indicators, scores ranged from 23 % to 85 %, and the highest went to a registered nutritionist.',
    population: 'Nine popular UK influencer blogs.',
    limitations: ['A pilot with nine blogs', 'One topic and one country', 'A new checklist'],
    forbiddenInterpretations: [NO_PREVALENCE, NO_CAUSAL],
  }),
];

const visuals = [
  {
    id: 'athle.visual.lt-self-controlled-interval', evidenceClass: 'empirical', chartType: 'interval',
    title: 'An effect that shrank when it was checked',
    caption: 'Letting learners choose part of their practice: the face-value average, and the estimate after correcting for selective reporting (52 effects, 2,061 people in motor-learning experiments). Not a percentage and not your personal benefit.',
    altText: 'Two estimates on a scale with zero marked as no difference. The face-value estimate is 0.44 with a 95 % confidence interval from 0.31 to 0.56. The bias-corrected estimate is 0.107, from 0.047 to 0.18, much closer to zero.',
    sourceIDs: ['E383'], claimIDs: ['athle.claim.self-controlled-naive', 'athle.claim.self-controlled-adjusted'],
    populationLabel: 'Learners in motor-learning experiments', limitationLabel: 'The corrected estimate depends on a bias model',
    panels: [{
      label: 'Hedges’ g', metric: 'g', nullValue: 0, scale: 'linear', units: null,
      rows: [
        { label: 'Face value', claimID: 'athle.claim.self-controlled-naive', value: 0.44, lower: 0.31, upper: 0.56, intervalType: 'confidence' },
        { label: 'After the bias check', claimID: 'athle.claim.self-controlled-adjusted', value: 0.107, lower: 0.047, upper: 0.18, intervalType: 'confidence', sensitivity: true },
      ],
    }],
  },
  {
    id: 'athle.visual.lt-learning-loop', evidenceClass: 'concept', chartType: 'flow',
    title: 'Learn it so it stays',
    caption: 'A teaching model of three study moves, not a fixed schedule.',
    altText: 'Four steps in a row: learn it, close the page and recall it, explain why in your own words, come back after a few days and recall it again.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Learn it', text: 'A cue, a play, an idea' },
      { title: 'Recall it', text: 'Close the page first' },
      { title: 'Explain it', text: 'Why, in your own words' },
      { title: 'Come back later', text: 'When it has faded a little' },
    ],
  },
  {
    id: 'athle.visual.lt-three-circles', evidenceClass: 'concept', chartType: 'columns',
    title: 'Yours, shared, not yours',
    caption: 'A teaching model for sorting a situation; the examples are an example, not a rule.',
    altText: 'Three columns. Yours: effort, preparation, how you respond, speaking up. Shared: playing time, the schedule, the team’s mood. Not yours: the referee, the weather, an opponent, a coach’s selection.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Yours', items: ['Your preparation', 'How you respond to a mistake', 'Speaking up'] },
      { title: 'Shared', items: ['Playing time', 'The training schedule', 'The team’s mood'] },
      { title: 'Not yours', items: ['The referee', 'The weather', 'A coach’s selection'] },
    ],
  },
  {
    id: 'athle.visual.lt-carry-forward', evidenceClass: 'concept', chartType: 'columns',
    title: 'What you leave, what you carry',
    caption: 'An example to fill in your own way. A teaching model, not a score.',
    altText: 'Two columns. What I’m leaving: a team, a schedule, a goal that no longer fits. What I carry: fitness and coordination, knowing how to train, friends, handling nerves.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'What I’m leaving', items: ['A team', 'A schedule', 'A goal that no longer fits'] },
      { title: 'What I carry', items: ['Fitness and coordination', 'Knowing how to train', 'Friends and teammates', 'Handling nerves'] },
    ],
  },
  {
    id: 'athle.visual.lt-success-cards', evidenceClass: 'concept', chartType: 'cards', editable: true,
    title: 'Success in your own words',
    caption: 'A planning example, not a target. Type if you like: nothing is saved.',
    altText: 'Four cards: what I want to get better at, how I want it to feel, who I want around me, how much room it takes in my life.',
    sourceIDs: [], claimIDs: [],
    cards: [
      { title: 'What I want to get better at', placeholder: 'Reading the game earlier' },
      { title: 'How I want it to feel', placeholder: 'Hard work I still enjoy' },
      { title: 'Who I want around me', placeholder: 'Teammates I trust' },
      { title: 'How much room it takes', placeholder: 'Enough to leave time for school and friends' },
    ],
  },
  {
    id: 'athle.visual.lt-wait-or-change', evidenceClass: 'concept', chartType: 'flow',
    title: 'Wait, or change the plan?',
    caption: 'A reasoning framework, a teaching model: it can’t tell you how long your progress should take.',
    altText: 'Start at slow progress. Ask whether you have followed the plan for a fair while. If not yet, keep going and check again later. If yes and nothing changed, ask a coach to review the plan. If there is pain or things are getting worse, the safety route comes first.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Progress feels slow' }, { title: 'Have I followed the plan for a fair while?' }],
    branches: [
      { label: 'Not yet', title: 'Keep going, check again later' },
      { label: 'Yes, and nothing moved', title: 'Ask a coach to review the plan' },
      { label: 'Pain or getting worse', title: 'Stop and get checked', safety: true },
    ],
  },
  {
    id: 'athle.visual.lt-tradeoff', evidenceClass: 'concept', chartType: 'columns',
    title: 'Every yes has a cost',
    caption: 'An example of naming a trade-off. A teaching model, not advice about money or a schedule.',
    altText: 'Two columns. Saying yes to an extra weekend camp. Means less room for sleep, homework, time with friends and a rest day.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Saying yes to', items: ['An extra weekend camp'] },
      { title: 'Means less room for', items: ['Sleep', 'Homework', 'Time with friends', 'A rest day'] },
    ],
  },
  {
    id: 'athle.visual.lt-three-versions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three versions of the same habit',
    caption: 'A planning example: when your body asks for rest, rest is the useful version.',
    altText: 'Three columns. Full version: the gym session as planned. Shorter version: the main lifts only. Smallest useful action: the warm-up, then decide.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Full version', items: ['The session as planned'] },
      { title: 'Shorter version', items: ['The main lifts only'] },
      { title: 'Smallest useful action', items: ['The warm-up, then decide'] },
    ],
  },
  {
    id: 'athle.visual.lt-claim-three-threads', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three threads in one post',
    caption: 'A teaching map: pull the threads apart before you decide; it is not a verdict on any creator.',
    altText: 'Three columns. Expertise: what are they trained in, and is this claim inside it. Money: paid, gifted, an affiliate code, their own product. Evidence: what was tested, in whom, and could you find it without their link.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Expertise', items: ['What are they trained in?', 'Is this claim inside that?'] },
      { title: 'Money', items: ['Paid, gifted or a discount code', 'Their own product or programme'] },
      { title: 'Evidence', items: ['What was tested, in whom?', 'Can you find it without their link?'] },
    ],
  },
];

const learnToLearn = {
  id: 'sc-learn-to-learn', revision: 1, title: 'Learning how to learn', subcategory: 'long-term', minutes: 6,
  stage: 'apply', age: mental, concepts: ['long-term.learning-how-to-learn'],
  tags: ['learning', 'coaching', 'school'], related: ['sc-read-claims', 'sc-beginner', 'coach'],
  publish: 'published',
  blocks: [
    opening('Reading something again can feel like learning. Often it’s only recognising it. The real test is whether you can bring it back without looking, and say it in your own words.'),
    explain('Three moves that work', 'Pull it back out: close the page and try to recall the main idea before you check. Explain it: say why it works, not only what it is, as if to a teammate who missed practice. Come back later: revisit it after a few days, once it has started to fade a little.\n\nStruggling a bit to remember is part of how memory gets stronger. It doesn’t mean you’re bad at learning.'),
    explain('It works for sport too', 'A coach’s cue, a set play or the reason behind a warm-up can be learned the same way. After practice, try to recall the one correction you got and why it matters. Next week, check whether you still know it. The part you can’t explain is the part to ask about.'),
    example('Noor’s set plays', 'Noor, 15, has eight new set plays to learn before a tournament. Reading the sheet every night feels productive, but on the court she mixes two of them up. She switches: on the bus she names each play from its call, then says out loud where she runs and why. The two she can’t explain become questions for her coach. Three days later she tries again without the sheet. A made-up example, not a promise about any team.'),
    visual('lt-learning-loop'),
    evidence('What the research says', 'A large review of study methods rated practice testing and spreading practice over time as highly useful. A meta-analysis of 222 classroom studies with 48,478 students found that quizzing raised achievement on average (Hedges’ g 0.499). A separate meta-analysis of 69 effects from 64 reports found that prompting learners to explain things to themselves helped on average (g 0.55). These are mostly school studies of facts and problems, not sport skills, and their intervals weren’t extracted here.',
      ['practice-testing-utility', 'testing-classroom', 'self-explanation'], { simple: 'Recalling and explaining helped learners on average, mostly in school studies.' }),
    rule('Campus works this way too', 'Campus brings lessons back for review after a while, and its questions ask you to think before the answer shows. Nothing you think is graded or saved.'),
    scenario([
      node('a', 'On Monday your coach gave you a new cue for your start. It’s Thursday. Which way of keeping it works best?', [
        ['Read your notes again until they look familiar.', 'more_info', 'Familiar isn’t the same as remembered. You won’t find out what you’ve lost until you try without the notes.'],
        ['Before practice, say the cue and the reason for it from memory, then check.', 'best', 'Recalling first shows what you still have, and explaining the reason makes the cue easier to use under pressure.'],
        ['Don’t think about it; it will come back in practice.', 'more_info', 'It might, but you lose the chance to notice a gap and ask about it before you need the cue.'],
      ], 'b'),
      node('b', 'You can remember the cue, but you can’t explain why it helps.', [
        ['Ask the coach what the cue is meant to change.', 'best', 'The gap you found is exactly the useful question. Knowing the purpose helps you adjust the cue when the situation changes.'],
        ['Decide you’re just bad at learning technique.', 'unsafe', 'One gap turns into a verdict about yourself. Finding a gap is the method working.'],
        ['Keep using it without knowing why.', 'reasonable', 'That can work for a while. Without the reason, it’s harder to tell when the cue no longer fits.'],
      ]),
    ]),
    retrieve('Why is reading something again a weaker test of learning than recalling it?', 'Reading again makes the words familiar, so it feels known. Recalling without looking shows what you can actually bring back, and where the gaps are.', 'If it feels easy, it must be learned.'),
    reflect('Pick one thing a coach told you this month. Can you explain it, and why it matters, in a couple of sentences without looking anything up?'),
    closing('If you can explain it in your own words, it’s starting to be yours.'),
  ],
};

const changeMind = {
  id: 'sc-change-mind', revision: 1, title: 'Changing your mind is a skill', subcategory: 'long-term', minutes: 6,
  stage: 'compare', age: mental, concepts: ['long-term.changing-your-mind'],
  tags: ['evidence', 'thinking', 'decisions'], related: ['sc-read-claims', 'sc-ask-why', 'sc-learn-to-learn'],
  publish: 'published',
  blocks: [
    opening('Changing your mind can feel like losing an argument. It can also be the most honest thing you do all week: a new fact arrived, and you let it count.'),
    explain('Hold a view as strongly as its evidence', 'Some views rest on a lot of good evidence. Some rest on one story, one coach or one good game. Holding each at the right strength makes changing easier, because you don’t have to defend a weak idea as if your pride depended on it. A useful habit: say in advance what would change your mind.'),
    explain('Revising isn’t flip-flopping', 'Changing your mind because a better reason arrived is different from changing it because someone was loud, or because you’re tired of the question. Ask what actually changed: a new fact, a better study, or a situation that isn’t the one the plan was made for. If nothing changed, staying where you are is fine too.'),
    evidence('A field that changed its mind', 'Researchers used to read the studies on letting learners choose parts of their own practice as a clear benefit. A 2022 meta-analysis of 52 effects with 2,061 people found an average benefit of g 0.44 (95 % CI 0.31 to 0.56) at face value. Then it checked for selective publishing: only published findings showed a benefit, and a correction model estimated g 0.107 (0.047 to 0.18), small and not clearly different from zero. That doesn’t prove choice is useless. It shows a confident conclusion shrinking when the evidence was checked more carefully, and researchers saying so.',
      ['self-controlled-naive', 'self-controlled-adjusted'], { simple: 'An effect that looked clear got much smaller when researchers checked for missing studies.' }),
    visual('lt-self-controlled-interval'),
    example('Jonas and the old warm-up', 'Jonas, 16, always did the same long warm-up routine because an older teammate swore by it. His new coach suggests a different one and explains what each part is for. Jonas doesn’t have to decide his teammate was foolish or that he was wrong for years. He notes what changed, a reason he hadn’t heard before, tries the new warm-up for a few weeks, and asks what he should notice if it’s working.'),
    scenario([
      node('a', 'You were sure your new pre-game routine helped. After four games, two went well and two didn’t, and a teammate says routines are pointless. What do you do?', [
        ['Drop it at once: the teammate sounded sure.', 'more_info', 'Sounding sure isn’t new evidence, and four games are far too few to tell either way.'],
        ['Keep it for now, and decide what you’d need to see before judging it.', 'best', 'You stay open without being pushed around. Naming what would change your mind in advance keeps the decision honest.'],
        ['Insist it works and stop talking about it.', 'more_info', 'Closing the question protects your pride, not your preparation.'],
      ]),
    ]),
    retrieve('What’s the difference between changing your mind and giving in?', 'Changing your mind follows a new reason or fact. Giving in follows pressure, volume or tiredness. A quick test: can you name what changed?', 'Changing your mind means you were stupid before.'),
    reflect('What’s one belief about training you hold strongly? What would you need to see to change it?'),
    closing('A mind that can change is a mind that can still learn.'),
  ],
};

const responsibility = {
  id: 'sc-responsibility', revision: 1, title: 'Your part, and the parts that aren’t yours', subcategory: 'long-term', minutes: 5,
  stage: 'understand', age: mental, concepts: ['long-term.responsibility-and-limits'],
  tags: ['responsibility', 'mistakes', 'communication'], related: ['sc-discipline', 'sc-ask-why', 'ps-identity'],
  publish: 'published',
  evidenceNotApplicable: 'A thinking tool for sorting what is yours to own; it makes no factual claim a study has tested.',
  blocks: [
    opening('Owning your part is a strength. Owning everything, including what other people and the schedule decide, quietly turns into blame.'),
    explain('Three circles', 'Yours: your preparation, your effort, how you respond to a mistake, whether you speak up. Shared: things you influence but don’t decide, like playing time, the training schedule or the team’s mood. Not yours: the referee, the weather, an opponent, a coach’s selection.\n\nResponsibility means acting fully inside the first circle and using your voice in the second. It doesn’t mean carrying the third.'),
    visual('lt-three-circles'),
    explain('When the problem is shared, so is the fix', 'If practice ends late, the trip home is long and homework is waiting, “be more disciplined” doesn’t create time. Part of it may be yours, like packing the night before. Part of it belongs to the people who set the schedule. Raising it with a coach or parent isn’t making excuses. It’s handing a shared problem to the people who share it.'),
    example('Ella after a loss', 'Ella, 14, plays goalkeeper. Her team loses after a late penalty, and she tells herself the whole loss is on her. Sorting it out: her starting position on one goal is hers to review. The defending in front of her is shared with the team. The penalty decision was the referee’s. She takes one thing to practice, her starting position, and leaves the rest to the team’s debrief.'),
    rule('Your part in the app is small', 'Tell ATHLE what changed, in the morning check-in or Tell ATHLE. Working out a sensible plan from that is the app’s job. And if something hurts, the answer is always to stop and get checked, never to push through for the plan.'),
    scenario([
      node('a', 'Your coach scheduled a hard practice the morning after a late night finishing exams. You feel wrecked. What’s yours to do?', [
        ['Say nothing and go all out to prove you’re reliable.', 'unsafe', 'You’re taking on a problem that isn’t only yours, and hiding information the coach needs to make a good call.'],
        ['Tell the coach how you feel and the app what changed, then do what you agree on.', 'best', 'Speaking up is your part. Deciding what practice looks like is shared with the coach.'],
        ['Skip without telling anyone, since the schedule is the coach’s fault.', 'more_info', 'The schedule may be part of the problem, but your part is still to say what’s going on.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('Name one thing in your sport that’s yours, one that’s shared and one that isn’t yours.', 'For example: yours, your warm-up; shared, your playing time; not yours, the referee’s calls. The shared circle is where speaking up matters most.', 'Taking responsibility means blaming yourself for everything.'),
    reflect('Is there something you’ve been blaming yourself for that partly belongs to someone else, or to the schedule?'),
    closing('Own your part fully. Leave the rest where it belongs.'),
  ],
};

const beginner = {
  id: 'sc-beginner', revision: 1, title: 'Being a beginner again', subcategory: 'long-term', minutes: 5,
  stage: 'apply', age: mental, concepts: ['long-term.becoming-a-beginner'],
  tags: ['learning', 'coaching', 'confidence'], related: ['sc-learn-to-learn', 'sc-ask-why', 'sc-transitions'],
  publish: 'published',
  evidenceNotApplicable: 'A communication and mindset skill; the lesson offers practical questions, not research claims.',
  blocks: [
    opening('Good athletes often hate being bad at something. A new sport, a new position or a new lift puts you back at the start, where you can’t yet tell a good attempt from a poor one.'),
    explain('Why the start feels worse than it is', 'When you’re new, you don’t yet know what matters, so everything feels like a mistake. That’s information, not a verdict. Beginners who ask early tend to get the most useful corrections, because a coach can see what they can’t.'),
    explain('Questions that make the next try clearer', '“What should I focus on first?” “What does a good rep look like?” “What’s the most common mistake here?” “How will I know I’m doing it safely?” One question per session is plenty. You don’t need to pretend you already understand.'),
    example('Kai’s first gym sessions', 'Kai, 15, is a fast winger who has never lifted. In his first gym session he copies the older players and loads the bar too heavy. The next week he asks the coach what a good squat looks like for him. He gets two cues, an empty bar and a plan for the coming weeks. He feels slow next to the others, and that’s fine: he’s learning a different skill.'),
    safety('Feeling clumsy or unsure is normal when you’re new. Pain is not part of it: in ATHLE, pain always means stop and get checked.', 'checkin'),
    scenario([
      node('a', 'You join a new team and don’t understand a drill everyone else seems to know. What do you do?', [
        ['Copy the others and hope.', 'reasonable', 'Watching is a fair start, but you may copy their mistakes along with the drill.'],
        ['Ask the coach or a teammate one specific question before your turn.', 'best', 'One clear question gets you the cue that matters, before a mistake becomes a habit.'],
        ['Sit it out so you don’t look bad.', 'more_info', 'It protects how you look for a moment, and it stops the learning.'],
      ]),
    ]),
    retrieve('Why can asking a question make an attempt safer?', 'A beginner can’t yet see what matters. A question gets you the one cue that prevents a common mistake, before it turns into a habit or a strain.', 'Asking questions shows you’re not good enough.'),
    reflect('What are you new at right now? What question would make your next try clearer?'),
    closing('Everyone you admire was once the person asking the obvious question.'),
  ],
};

const transitions = {
  id: 'sc-transitions', revision: 1, title: 'When something ends', subcategory: 'long-term', minutes: 6,
  stage: 'understand', age: mental, concepts: ['long-term.transitions-and-endings'],
  tags: ['identity', 'support', 'change'], related: ['ps-identity', 'sc-success', 'ps-mental-health'],
  publish: 'published',
  blocks: [
    opening('Leaving a team, changing sports or letting go of an ambition can feel like failing. Often it’s a decision made with more information than you had when you started.'),
    explain('Reasons are allowed', 'People step away when the fun has gone, when they feel they can’t keep up, when pressure builds, when other things matter more, or when their body changes or gets hurt. Each of those is a real reason. Some can change after a conversation with a coach or a parent. Some can’t, and don’t need to.'),
    explain('What you carry forward', 'An ending doesn’t erase what you built. Fitness, coordination, knowing how to train, being a good teammate, handling nerves: these travel with you into a new sport, a new team, or a life where sport takes a smaller place. Ask what you want to keep, not only what you’re leaving.'),
    evidence('Why young athletes stop', 'A systematic review of 43 studies on young people leaving organised sport found five main areas: lack of enjoyment, how competent people felt, social pressures, competing priorities, and physical factors such as growth and injury. Most studies were snapshots at one time and 89% of participants were male, so it describes common reasons, not who will stop.',
      ['dropout-factors'], { simple: 'Young people leave sport for several common reasons. Each one is real.' }),
    evidence('Another sport isn’t starting from zero', 'A meta-analysis of 71 reports and 9,241 athletes compared higher- and lower-performing athletes. World-class adults had, on average, done more coach-led practice in other sports as children and progressed more slowly at first than national-class adults. These are associations, not proof that switching sports makes anyone better. They don’t support the idea that time in another sport is wasted.',
      ['junior-senior-opposite'], { simple: 'Many top adults played other sports when young. That’s a pattern, not a promise.' }),
    visual('lt-carry-forward'),
    example('Lena leaves the pool', 'Lena, 16, has swum since she was eight. Early mornings and a coach change have taken the fun out of it, and she’s afraid that stopping means the years were wasted. She talks it through with her parents, finishes the season, and joins her school’s water polo team. Her fitness and her feel for the water come with her.'),
    scenario([
      node('a', 'A friend says they want to quit the team but feel they’d be letting everyone down. What’s the most helpful reply?', [
        ['“You can’t quit, we need you.”', 'more_info', 'It puts the team’s needs ahead of their reasons, and adds to the pressure they already feel.'],
        ['“What’s making you think about it? Is it something that could change?”', 'best', 'It takes their reasons seriously and leaves both doors open: staying with a change, or leaving well.'],
        ['“Just quit, it’s not a big deal.”', 'more_info', 'It may be a big deal to them. Rushing past it skips the conversation they might need.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If a change in sport comes with feeling hopeless, or something at home or with your body is weighing on you, talk to someone you trust or use the support route. That’s what it’s there for.', 'support'),
    retrieve('Name two things that would travel with you if you left your sport.', 'For example: your fitness and coordination, knowing how to train, friendships, or how you handle nerves. None of them belong to one team.', 'Leaving a sport means the years were wasted.'),
    reflect('If your sport changed or ended, what would you want to carry forward?'),
    closing('Ending one chapter well is part of a long life in sport, or beyond it.'),
  ],
};

const success = {
  id: 'sc-success', revision: 1, title: 'Your own definition of success', subcategory: 'long-term', minutes: 6,
  stage: 'understand', age: mental, concepts: ['long-term.your-own-definition-of-success', 'long-term.values-before-borrowed-ambition'],
  tags: ['goals', 'motivation', 'identity'], related: ['sc-future-self', 'ps-identity', 'ps-goals'],
  publish: 'published',
  blocks: [
    opening('Success often arrives ready-made: a scholarship, a ranking, a follower count. You can borrow a definition, or write one that still makes sense when nobody is watching.'),
    explain('Borrowed and chosen', 'A borrowed goal comes with someone else’s reasons: what looks impressive, what a parent hoped for, what a feed rewards. A chosen goal still matters when nobody can see it. Borrowed goals aren’t always bad, and plenty start that way and become your own. The test is whether you can say why it matters to you.'),
    explain('A description, not a single result', 'Instead of one result, describe what you want your sport to be like: what you want to get better at, how you want it to feel, who you train with, how you want to treat people, how much room it takes in your life. A description like that can survive an injury, a lost game or a new sport, because it doesn’t hang on one outcome.'),
    visual('lt-success-cards'),
    evidence('What young athletes say makes sport worth it', 'Researchers asked 142 youth soccer players, 37 coaches and 57 parents what makes sport fun. They described 81 specific things, grouped into 11 dimensions. It’s one sport and it records what people said, but it’s a reminder that what makes sport worth doing is a long list, not a single result.',
      ['fun-determinants'], { simple: 'Young players named many things that make sport fun. Winning is only one kind.' }),
    evidence('Choice goes with motivation', 'Across many studies, coaching that supports athletes’ own choices goes together with better motivation and wellbeing. These are mostly associations, so they don’t prove that choosing your own goals causes anything.',
      ['autonomy-support'], { simple: 'Feeling that a goal is yours tends to go with better motivation. That’s a pattern, not a cause.' }),
    example('Ben rewrites his goal', 'Ben, 17, wrote: “Make the national team.” After an injury, it felt as if his whole definition had broken. His rewrite: “Keep getting faster, be someone teammates rely on, and still enjoy this in five years.” The national team can stay on the list. It just isn’t the whole list anymore.'),
    scenario([
      node('a', 'A friend posts their new scholarship offer, and suddenly your own season feels like a failure. What’s the most useful next thought?', [
        ['Change your goal to whatever they got.', 'more_info', 'That borrows their goal and their reasons. It might fit you, but you haven’t checked.'],
        ['Ask whether that goal matters to you, and why.', 'best', 'Their news is information about their path. The useful question is what you want from yours.'],
        ['Decide your season meant nothing.', 'unsafe', 'One comparison becomes a verdict on a whole season. What you built is still there.'],
      ]),
    ]),
    retrieve('What question helps tell a chosen goal from a borrowed one?', '“Would this still matter if nobody could see it?” If the answer is yes and you can say why, it’s probably yours.', 'A goal only counts if it’s impressive to others.'),
    reflect('Write one sentence that describes success in your sport without naming a result.'),
    closing('Your definition can change as you do. It just needs to be yours.'),
  ],
};

const years = {
  id: 'years', revision: 2, replaces: 'years', title: 'Progress takes years', subcategory: 'long-term', minutes: 6,
  stage: 'understand', age: mental, concepts: ['long-term.patience-and-time-horizons'],
  tags: ['development', 'patience', 'goals'], related: ['specialise', 'tr-more-than-one-sport', 'sc-change-mind'],
  changeSummary: 'Rewritten: telling slow learning from a plan that needs changing, the junior-versus-adult research with its limits, and a wait-or-change framework. “Most athletes peak in their twenties” is now said to depend on the sport.',
  publish: 'published',
  blocks: [
    opening('Some progress is slow because learning is slow. Some progress is slow because the plan isn’t working. Patience means knowing which one you’re looking at.'),
    explain('A long game', 'Movement skills, strength and a healthy relationship with training take years to build, and the age when athletes reach their best differs a lot between sports. Growth and maturity vary too: someone who is small and slow at the start of high school can catch up later. Early results say less about later ones than it feels at the time.'),
    evidence('Top juniors and top adults aren’t the same story', 'A meta-analysis of 71 reports, 262 athlete samples and 9,241 athletes compared higher- and lower-performing athletes. Higher-performing juniors had started their main sport earlier, practised it more and progressed faster. World-class adults, compared with national-class adults, had done more multi-sport practice as children, started their main sport later and progressed more slowly at first. These are associations from different kinds of studies, so they can’t say what will happen to you.',
      ['junior-senior-opposite'], { simple: 'Being ahead as a junior and being the best as an adult often looked different.' }),
    evidence('What youth guidance says', 'The IOC’s statement on youth athletic development backs broad skills, sensible progression and supportive settings, and notes that maturity varies, so age alone says little.',
      ['youth-development'], { cls: 'guidance' }),
    visual('lt-wait-or-change'),
    example('Tom grows later', 'Tom, 14, is one of the smallest on his team and rarely starts. He keeps training steadily, grows later than his friends, and by 17 is one of the stronger players in his league. One made-up story: plenty of late developers don’t follow it, and plenty of early stars keep going too.'),
    example('Mia’s flat ten weeks', 'Mia, 16, has followed the same jump program for ten weeks and her jumps haven’t changed. She’s also sleeping badly before exams. Waiting longer is one option. Asking her coach whether the program, her sleep or simply growing is holding things up is a better one.'),
    rule('How ATHLE reads your progress', 'ATHLE compares you only with your own usual, never with other athletes. And what it learns about you only ever adds rest to the plan, never more load.'),
    scenario([
      node('a', 'A teammate your age is already starting for the senior team. You’re not close. What do you take from it?', [
        ['“I’m behind for good.”', 'unsafe', 'Junior results say less about adult ones than it feels. One comparison isn’t a forecast.'],
        ['Keep building, and ask the coach what to work on next.', 'best', 'It keeps your attention on your own path and gets you a concrete next step.'],
        ['Double your training to catch up.', 'unsafe', 'Chasing someone else’s timeline with extra load can wear you down or hurt you, without making you develop faster.'],
      ]),
    ]),
    retrieve('What would justify waiting, and what would justify changing the plan?', 'Waiting fits when you haven’t followed the plan for long, or growth, school or illness got in the way for a while. Changing fits when you’ve followed it well for a fair stretch and nothing moved, or something is getting worse. Pain means stopping and getting checked first.', 'Patience means never questioning the plan.'),
    reflect('Where in your sport are you being patient right now? Is that patience, or a plan that needs a conversation?'),
    closing('Your best years may still be ahead. Build steadily and let the timeline be yours.'),
  ],
};

const balance = {
  id: 'balance', revision: 2, replaces: 'balance', title: 'Balancing sport, school and life', subcategory: 'long-term', minutes: 6,
  stage: 'apply', age: mental, concepts: ['long-term.opportunity-cost', 'long-term.school-money-and-time'],
  tags: ['balance', 'school', 'planning'], related: ['sc-season-plan', 'ps-identity', 'sc-success'],
  changeSummary: 'Rewritten around opportunity cost: naming what a yes costs, one plan for the week, money as a family conversation, the guidance on early specialisation and the dropout review, and how an exam week changes the plan.',
  publish: 'published',
  blocks: [
    opening('Every yes uses time and energy that something else could have had. Seeing the trade clearly doesn’t mean doing less. It means choosing on purpose.'),
    explain('Opportunity cost', 'An extra session, a second team, a weekend camp: each might be worthwhile. Each also takes something, like sleep, homework time, a friend’s birthday or a rest day. Naming what you’re saying no to makes the choice yours, instead of something that just happened to your week.'),
    explain('One plan for the week', 'Put training, games, school, exams and family plans in one view. Heavy exam weeks can be lighter training weeks; tell your coach early, before the week is full. Some choices cost money too, like kit, travel or camps. That’s a conversation for your family, not a test of how committed you are.'),
    visual('lt-tradeoff'),
    example('Max’s finals week', 'Max, 17, a wrestler, keeps training, school and finals in one calendar. He spots the clash two weeks early, and he and his coach plan lighter sessions for that week. He also tells ATHLE it’s an exam week, so his gym sessions that week get fewer and shorter.'),
    evidence('What doctors’ guidance says', 'The American Academy of Pediatrics warns that specialising in one sport too early may have physical and psychological downsides, and that intensive training carries risks whether an athlete specialises or not. It’s guidance for doctors and families, not a timetable for you.',
      ['specialization-caution'], { cls: 'guidance' }),
    evidence('Why balance matters for staying in sport', 'In a review of 43 studies on young people leaving organised sport, competing priorities were one of five main areas linked with dropping out, alongside lack of enjoyment, feeling less competent, social pressure and physical factors. It describes reasons people gave, not what will happen to you.',
      ['dropout-factors'], { simple: 'Too many things at once is one of the common reasons young people leave sport.' }),
    rule('Tell the plan about school', 'Tell ATHLE when school gets heavy, or answer the Sunday-evening question about the week ahead. An exam week gets fewer, shorter gym sessions.'),
    scenario([
      node('a', 'You’re invited to a weekend camp. It clashes with a family birthday, and you have a test on Monday. What do you do?', [
        ['Say yes to everything and sleep less.', 'more_info', 'Sleep is usually what gets cut, quietly. The trade still happens; you just didn’t choose it.'],
        ['Name what each option costs, then decide with your family and coach.', 'best', 'The cost is out in the open, and the people who share it help decide.'],
        ['Say no without thinking, because camps are just extra.', 'reasonable', 'No can be a fine answer. The skill is reaching it on purpose, with the trade in view.'],
      ]),
    ]),
    safety('If sport starts to feel like pressure you can’t handle, talk to a parent, coach, school counsellor or someone you trust, or use the support route.', 'support'),
    retrieve('What are you saying no to when you say yes to an extra session?', 'Usually something like sleep, homework, rest or time with friends. Naming it doesn’t mean you shouldn’t say yes. It means you choose with the cost in view.', 'Balance is a distraction from getting better.'),
    reflect('Which commitment next week needs a conversation before the week fills up?'),
    closing('Balance isn’t a distraction from sport. It’s part of what keeps you in it.'),
  ],
};

const lowEnergy = {
  id: 'sc-low-energy', revision: 1, title: 'The smallest useful action', subcategory: 'long-term', minutes: 6,
  stage: 'apply', age: mental, concepts: ['long-term.motivation-changes', 'long-term.environment-design'],
  tags: ['motivation', 'habits', 'plan'], related: ['ps-motivation', 'sc-discipline', 'sc-wish-plan'],
  publish: 'published',
  blocks: [
    opening('Motivation rises and falls, for everyone. A plan that only works on excited days will struggle on ordinary ones, so build one that also fits the flat days.'),
    explain('Flat has more than one cause', 'Sometimes it’s a mood that lifts once you start. Sometimes it’s your body asking for rest after hard days, poor sleep or illness. Sometimes it’s weeks of not wanting to go at all, which is worth talking about with someone you trust. Only the first is solved by just starting.'),
    explain('Three versions of one habit', 'For each habit, have a full version, a shorter version and a smallest useful action: pack the bag, do the warm-up, go to practice and see how it feels. On a flat day, the smallest action keeps the thread going without forcing the whole session. When your body says rest, rest is the useful action.'),
    visual('lt-three-versions'),
    explain('Make it easier before the hard moment', 'Most of the work happens earlier: kit by the door, a bottle filled, a lift home arranged, the phone charging outside the bedroom. Changing your surroundings isn’t a trick for people with weak character. It’s how anyone makes a choice easier when they’re tired.'),
    evidence('How habits form, honestly', 'In a study of 96 adult volunteers who repeated one chosen daily behaviour in the same situation for 12 weeks, the time for it to become as automatic as it would get ranged from 18 to 254 days. Missing a single opportunity didn’t materially change the process. It was a small study of simple behaviours, so there’s no fixed number of days to a habit.',
      ['habit-automaticity'], { simple: 'Habits took very different amounts of time for different people. One missed day didn’t undo them.' }),
    evidence('Plans tied to a moment', 'Across many studies, if-then plans that tie an action to a moment you’ll notice helped people reach their goals on average.',
      ['if-then-goal-attainment'], { simple: 'Deciding when and where in advance helped on average.' }),
    example('Lena and the early pool', 'Lena, 15, a swimmer, dreaded early practice. She stopped asking herself whether she felt like going and kept one rule: bag packed the night before, get to the pool. Once there, she usually swam well. On the two mornings she woke up feverish, the rule didn’t apply: she stayed home and told her coach.'),
    rule('Tell the app how you are', 'If you’re flat, sore or ill, say so in the morning check-in or Tell ATHLE. What you tell it only ever makes the plan easier, never harder.'),
    scenario([
      node('a', 'You wake up flat. You slept fine, nothing hurts, and you just don’t feel like the gym. What do you do?', [
        ['Skip it and feel guilty all day.', 'more_info', 'Skipping can be fine; the guilt doesn’t help either way. It’s worth checking whether this is a passing mood first.'],
        ['Do the smallest useful action: the warm-up, then decide.', 'best', 'A passing mood often lifts once you move. If it doesn’t, you stop with good information and no drama.'],
        ['Force the full session at maximum effort to beat the feeling.', 'more_info', 'Going all-out to prove a point turns a flat day into a test you don’t need to pass.'],
      ], 'b'),
      node('b', 'Now imagine you also have a sore throat and feel hot.', [
        ['Same plan: warm up and see.', 'unsafe', 'Illness isn’t a motivation dip. Training through it isn’t the small-action idea.'],
        ['Rest, and tell the app you’re ill.', 'best', 'Here rest is the useful action, and the plan adjusts to what you told it.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('What’s the smallest useful action for your next training day?', 'Something you can do even on a flat day, like packing your bag or doing the warm-up and then deciding. If you’re ill or hurt, the useful action is rest and telling the app.', 'Motivation has to come before action.'),
    reflect('What could you prepare tonight to make tomorrow’s first step easier?'),
    closing('Starting small on a flat day still counts. So does resting when your body asks.'),
  ],
};

const askWhy = {
  id: 'sc-ask-why', revision: 1, title: 'Asking why, respectfully', subcategory: 'long-term', minutes: 5,
  stage: 'apply', age: mental, concepts: ['long-term.respectful-disagreement'],
  tags: ['coaching', 'communication', 'safety'], related: ['coach', 'sc-change-mind', 'sc-responsibility'],
  publish: 'published',
  blocks: [
    opening('You don’t have to choose between doing whatever you’re told and trusting nobody. You can ask for the reason.'),
    explain('Ask about purpose, not authority', '“What’s this drill for?” or “What should I feel if I’m doing it right?” asks about purpose. “Why should I listen to you?” asks about authority, and usually ends the conversation. Most good coaches welcome the first kind, because it shows you want to understand.'),
    explain('Pick the moment', 'In the middle of a drill is rarely the time, unless something hurts. After the session, or before the next one, works better. Ask one question, listen to the answer, and say what you’ll try. You can still disagree, calmly, and ask what would change their mind, or yours.'),
    rule('Pain changes the order', 'If a drill hurts, stop first and ask afterwards. In ATHLE, pain always means stop and get checked. You never need to win an argument to protect your body.'),
    example('Rosa and the wall sits', 'Rosa, 15, is asked to hold long wall sits at the end of practice, and her knee starts to ache. She stops, tells the coach her knee hurts and sits out the rest. The next day she asks what the wall sits are for. The coach explains, and they agree she’ll get the knee checked before trying a version that doesn’t aggravate it.'),
    evidence('What research on coaching suggests', 'Across many studies, coaching that explains reasons and supports athletes’ own choices goes together with better motivation and wellbeing. These are associations, not proof that asking questions improves performance.',
      ['autonomy-support'], { simple: 'Athletes who feel heard tend to be more motivated. That’s a pattern, not a guarantee.' }),
    scenario([
      node('a', 'A new coach introduces a conditioning drill you’ve read is outdated. What do you do?', [
        ['Refuse in front of the team.', 'more_info', 'You might have a point, but a public challenge rarely gets a real answer, and you may have read something wrong.'],
        ['Do it unless it hurts, and ask after practice what it’s for.', 'best', 'You stay safe, keep the relationship and get the reason. Then you can compare it with what you read.'],
        ['Do it in silence and complain to teammates later.', 'more_info', 'Nothing gets answered, and the coach never hears the question.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('How can you question a painful drill safely?', 'Stop first, say that it hurts, and get it checked. Ask about the purpose afterwards, calmly and preferably in private.', 'Questioning a coach is disrespectful.'),
    reflect('Is there something in your training you’ve never understood the reason for? How could you ask about it?'),
    closing('Asking why is part of taking your training seriously.'),
  ],
};

const influencers = {
  id: 'sc-influencers', revision: 1, title: 'Influencers: expertise, money and evidence', subcategory: 'long-term', minutes: 6,
  stage: 'compare', age: mental, concepts: ['long-term.influencers-and-incentives'],
  tags: ['social media', 'marketing', 'evidence'], related: ['dg-feeds', 'sc-read-claims', 'su-marketing'],
  blocks: [
    opening('A creator with a big following, great results and a confident voice tells you what to eat, how to train or what to buy. Some of it may be good advice. The skill is pulling apart three threads that arrive in one post.'),
    explain('Three threads', 'Expertise: what is this person actually trained in? A great sprinter knows a lot about sprinting, and not necessarily about nutrition, injuries or teenage growth. Money: are they paid, gifted products, using a discount code or selling their own programme? Evidence: what was tested, in whom, and can you find it without going through their link? A post can be strong on one thread and weak on the others.'),
    visual('lt-claim-three-threads'),
    explain('Money doesn’t make it false', 'A sponsored post can still be true, and an unpaid one can be wrong. Money is a reason to ask more carefully, not a verdict. The same goes for expertise: a qualification makes good advice more likely within that field, but it doesn’t make every claim right. Evidence is the thread that has to carry the weight.'),
    evidence('What the rules say', 'US consumer-protection guidance says influencers should disclose any financial, employment, personal or family relationship with a brand, including free or discounted products, in the post itself. Other countries have their own rules, and not every creator follows them, so a missing label doesn’t prove there is no deal.',
      ['influencer-disclosure'], { cls: 'guidance', simple: 'Creators are supposed to say when a brand gave them something. Not all do.' }),
    evidence('What one study of influencer advice found', 'Researchers checked the weight-management blogs of nine popular UK influencers against 13 credibility indicators, such as transparency, use of other sources and bias. Scores ranged from 23 % to 85 %, and the highest went to a registered nutritionist. It was a small pilot on one topic in one country, but it shows that popularity and accuracy are different things.',
      ['influencer-credibility'], { simple: 'Popular isn’t the same as reliable. In one small study, the most credible blog was by a trained nutritionist.' }),
    example('The recovery programme (a made-up example)', 'Tom, 16, a rugby player, follows a former pro who posts about a “recovery protocol” and sells a programme for it. Tom pulls the threads apart. Expertise: years of top-level rugby, no training in sports medicine. Money: the programme is his own product, and the supplements in it have a discount code. Evidence: a story about his own career, no study he could find. Tom keeps watching his tackling clips, which he is clearly expert in, and asks his athletic trainer about recovery instead.'),
    scenario([
      node('a', 'A fitness creator with a million followers says a new training method “doubles your speed” and links a paid plan. What is most useful?', [
        ['Ask: what is their expertise, what are they selling, and what was tested in whom? Then look for an independent source.', 'best', 'It separates the three threads, and the claim has to stand on its evidence.'],
        ['A million followers can’t all be wrong.', 'more_info', 'Popularity shows reach, not accuracy.'],
        ['They are selling something, so it must be a lie.', 'more_info', 'Money is a reason to look harder, not proof the claim is false.'],
      ], 'b'),
      node('b', 'A post about a supplement has no “ad” label. What can you conclude?', [
        ['Not much: rules ask for disclosure, but a missing label doesn’t prove there is no deal. Check the evidence anyway.', 'best', 'Labels help when they are there, but the evidence thread still decides.'],
        ['It is independent, so it is trustworthy.', 'more_info', 'Not every creator follows the rules, and unpaid advice can still be wrong.'],
      ]),
    ]),
    rule('Supplements and anything that hurts', 'ATHLE doesn’t recommend supplements. If a post makes you curious about one, ask a doctor or a sports dietitian and check your sport’s anti-doping rules. If a training idea causes pain, stop and get checked.'),
    retrieve('What is being sold alongside the claim?', 'Look for paid posts, gifted products, discount codes, affiliate links or the creator’s own programme. Then judge the claim on expertise and evidence, not on the sale or the follower count.',
      'If someone is good at a sport, their advice about everything in it is reliable.'),
    reflect('Which creator do you trust most, and which of the three threads is that trust built on?'),
    closing('You don’t have to unfollow anyone. Just keep expertise, money and evidence in separate hands.'),
  ],
};

const lessons = [learnToLearn, changeMind, responsibility, beginner, transitions, success, years, balance, lowEnergy, askWhy, influencers];

export default { sources, claims, visuals, lessons };
