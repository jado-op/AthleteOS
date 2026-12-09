/**
 * Campus expansion batch: digital. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E290–E319).
 * Checked on 9 December 2026: E290, E291, E294 against their PubMed abstracts; E292 on
 * the FTC page itself; E293 against the article's full text (abstract and Participants).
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
  source('E290', {
    authors: 'Roediger & Karpicke', year: 2006, title: 'Test-enhanced learning: taking memory tests improves long-term retention',
    url: 'https://pubmed.ncbi.nlm.nih.gov/16507066/', pmid: '16507066', doi: '10.1111/j.1467-9280.2006.01693.x',
    kind: 'experiment', design: 'Two laboratory experiments',
    population: 'Students studying prose passages.',
    studyCount: 2, studyCountMissing: null, participantCountMissing: 'not_extracted', countScope: 'two experiments',
    finding: 'On a test 5 minutes later, restudying gave better recall; after 2 days or 1 week, earlier recall tests gave substantially better retention than restudying, even though restudying made students more confident.',
    limitation: 'Students and prose passages in a lab; not sport skills and not teenagers specifically.',
  }),
  source('E291', {
    authors: 'Pennycook, Cannon & Rand', year: 2018, title: 'Prior exposure increases perceived accuracy of fake news',
    url: 'https://pubmed.ncbi.nlm.nih.gov/30247057/', pmid: '30247057', doi: '10.1037/xge0000465',
    kind: 'experiment', design: 'Series of online experiments',
    population: 'Adult online participants rating news headlines.',
    participantCountMissing: 'not_extracted',
    finding: 'A single earlier exposure made fake-news headlines seem more accurate, in the same session and a week later, even when they were labelled as disputed by fact checkers; entirely implausible statements were not affected.',
    limitation: 'Adults rating political headlines; perceived accuracy, not real-world behaviour.',
  }),
  source('E292', {
    authors: 'Federal Trade Commission', year: 2019, title: 'Disclosures 101 for Social Media Influencers',
    url: 'https://www.ftc.gov/business-guidance/resources/disclosures-101-social-media-influencers',
    kind: 'guidance', design: 'Government guidance', living: true,
    population: 'Social media influencers and brands in the United States.',
    finding: 'Influencers should disclose any financial, employment, personal or family relationship with a brand, including free or discounted products, with the endorsement itself rather than only on a profile page.',
    limitation: 'United States guidance; other countries have their own rules, and a missing disclosure doesn’t prove there is no deal.',
  }),
  source('E293', {
    authors: 'Glass & Kang', year: 2019, title: 'Dividing attention in the classroom reduces exam performance',
    url: 'https://doi.org/10.1080/01443410.2018.1489046', doi: '10.1080/01443410.2018.1489046',
    kind: 'experiment', design: 'Within-student, within-item counterbalanced classroom experiment',
    population: 'University students in two sections of one cognitive psychology course.',
    studyCount: 1, studyCountMissing: null, participantCount: 118, participantCountMissing: null,
    countScope: 'one course, 118 students',
    finding: 'With electronic devices allowed in half the lectures, in-class comprehension held up, but long-term retention and later unit and final exam scores were worse, both for students who used a device and for those who didn’t.',
    limitation: 'One course and one university, adults; device use was self-reported and allowed by lecture, not assigned per student.',
  }),
  source('E294', {
    authors: 'Wiradhany, van Vugt & Nieuwenstein', year: 2020, title: 'Media multitasking, mind-wandering, and distractibility: A large-scale study',
    url: 'https://pubmed.ncbi.nlm.nih.gov/31392594/', pmid: '31392594', doi: '10.3758/s13414-019-01842-0',
    kind: 'observational', design: 'Correlational study',
    population: 'Adult participants.',
    studyCount: 1, studyCountMissing: null, participantCount: 261, participantCountMissing: null,
    countScope: 'one study, 261 participants',
    finding: 'People with higher media-multitasking scores did not perform worse on a distraction task and did not report more attention lapses; earlier studies had suggested they would.',
    limitation: 'One task and a short questionnaire; correlational; the wider question remains open.',
  }),
  source('E295', {
    authors: 'Stothart, Mitchum & Yehnert', year: 2015, title: 'The attentional cost of receiving a cell phone notification',
    url: 'https://pubmed.ncbi.nlm.nih.gov/26121498/', pmid: '26121498', doi: '10.1037/xhp0000100',
    kind: 'experiment', design: 'Laboratory experiment',
    population: 'Participants doing an attention-demanding task (who they were is not extracted from the abstract).',
    studyCount: 1, studyCountMissing: null, participantCountMissing: 'not_extracted',
    finding: 'Phone notifications alone, without the participant interacting with the phone, disrupted performance on an attention-demanding task, by a similar amount to the disruption seen when people actively used a phone.',
    limitation: 'One lab task; it measures a short dip in task performance, not sport or school results.',
  }),
  source('E296', {
    authors: 'Lei, Hu, Sun & Zheng', year: 2026, title: '“Looking up” linked to feeling down: a meta-analysis of online upward social comparison and psychological maladjustment',
    url: 'https://pubmed.ncbi.nlm.nih.gov/42220404/', pmid: '42220404', doi: '10.3389/fpsyg.2026.1825169',
    kind: 'meta_analysis', design: 'Three-level random-effects meta-analysis',
    population: 'Social media users in 54 independent samples; ages and cultures varied.',
    studyCount: 54, studyCountMissing: null, participantCount: 36583, participantCountMissing: null,
    countScope: '94 effect sizes from 54 independent samples, 36,583 participants',
    finding: 'Online upward comparison correlated with poorer psychological functioning on average (r = 0.330, 95 % CI 0.289–0.370), most strongly with social-evaluative negative emotions; age did not moderate it, and longitudinal studies did not show stronger links than cross-sectional ones.',
    limitation: 'Correlations: it can’t say whether comparing causes feeling worse or feeling worse leads to more comparing.',
  }),
  source('E297', {
    authors: 'Fardouly, Diedrichs, Vartanian & Halliwell', year: 2015, title: 'Social comparisons on social media: the impact of Facebook on young women’s body image concerns and mood',
    url: 'https://pubmed.ncbi.nlm.nih.gov/25615425/', pmid: '25615425', doi: '10.1016/j.bodyim.2014.12.002',
    kind: 'experiment', design: 'Randomised laboratory experiment',
    population: 'Young women.',
    studyCount: 1, studyCountMissing: null, participantCount: 112, participantCountMissing: null,
    countScope: 'one experiment, 112 participants',
    finding: 'After 10 minutes browsing their own Facebook account, participants reported a more negative mood than after a neutral website; women who tend to compare their appearance reported more face, hair and skin concerns after Facebook.',
    limitation: 'Young women only, one short session, one platform; mood and body image right afterwards, not over time.',
  }),
  source('E298', {
    authors: 'Hale & Guan', year: 2015, title: 'Screen time and sleep among school-aged children and adolescents: a systematic literature review',
    url: 'https://pubmed.ncbi.nlm.nih.gov/25193149/', pmid: '25193149', doi: '10.1016/j.smrv.2014.07.007',
    kind: 'review', design: 'Systematic review',
    population: 'School-aged children and adolescents.',
    studyCount: 67, studyCountMissing: null, participantCountMissing: 'not_extracted',
    countScope: '67 studies published from 1999 to early 2014',
    finding: 'Screen time was adversely associated with sleep, mainly shorter duration and later timing, in 90 % of studies; a causal link was not confirmed and measurement of screens and sleep was often weak.',
    limitation: 'Mostly associations; content and simultaneous screens were rarely measured.',
  }),
  source('E299', {
    authors: 'Carter, Rees, Hale, Bhattacharjee & Paradkar', year: 2016, title: 'Association between portable screen-based media device access or use and sleep outcomes: a systematic review and meta-analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27802500/', pmid: '27802500', doi: '10.1001/jamapediatrics.2016.2341',
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis of cross-sectional studies',
    population: 'School-age children and teenagers aged 6 to 19 (mean age 14.5).',
    studyCount: 20, studyCountMissing: null, participantCount: 125198, participantCountMissing: null,
    countScope: '20 cross-sectional studies, 125,198 children',
    finding: 'Bedtime media device use went with inadequate sleep quantity (OR 2.17, 95 % CI 1.42–3.32), poor sleep quality (OR 1.46) and daytime sleepiness (OR 2.72); having a device at night without using it also went with inadequate sleep (OR 1.79).',
    limitation: 'All cross-sectional, so cause and direction are unknown; high heterogeneity (I² 90 % for sleep quantity).',
  }),
  source('E300', {
    authors: 'Chang, Aeschbach, Duffy & Czeisler', year: 2015, title: 'Evening use of light-emitting eReaders negatively affects sleep, circadian timing, and next-morning alertness',
    url: 'https://pubmed.ncbi.nlm.nih.gov/25535358/', pmid: '25535358', doi: '10.1073/pnas.1418490112',
    kind: 'experiment', design: 'Controlled laboratory crossover study',
    population: 'Healthy adults in a sleep laboratory.',
    studyCount: 1, studyCountMissing: null, participantCountMissing: 'not_extracted',
    finding: 'Reading on a light-emitting eReader before bed, compared with a printed book, went with taking longer to fall asleep, less evening sleepiness, less melatonin, a later body clock and lower next-morning alertness.',
    limitation: 'A laboratory study in adults (sample size not extracted from the abstract); it tests light from a reading device against a printed book, not scrolling, games or messages.',
  }),
];

const claims = [
  claim('retrieval-delayed-recall', {
    sourceIDs: ['E290'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Students who practised recalling prose passages remembered them substantially better after 2 days or 1 week than students who restudied them, although restudying did better on a test 5 minutes later and made students more confident.',
    population: 'Students in two lab experiments.',
    limitations: ['Prose passages in a lab', 'Not sport skills'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('repetition-truth', {
    sourceIDs: ['E291'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In experiments with adults, a single earlier exposure made false headlines seem more accurate later, even with a disputed label; completely implausible statements were not affected.',
    population: 'Adult online participants.',
    limitations: ['Adults and news headlines', 'Perceived accuracy, not behaviour'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('influencer-disclosure', {
    sourceIDs: ['E292'], evidenceClass: 'guidance', editorialStatus: 'context_limited',
    statement: 'US guidance says influencers should disclose any financial, employment, personal or family relationship with a brand, including free or discounted products, with the endorsement itself.',
    population: 'Influencers and brands in the United States.',
    limitations: ['One country’s rules', 'Not every creator follows them'],
  }),
  claim('divided-attention-lectures', {
    sourceIDs: ['E293'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In one university course with 118 students, allowing devices in lectures left in-class comprehension unchanged but went with worse later exam performance on that material, for device users and non-users alike.',
    population: '118 university students.',
    limitations: ['One course, adults', 'Self-reported device use'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('media-multitasking-mixed', {
    sourceIDs: ['E294'], evidenceClass: 'empirical', editorialStatus: 'contested',
    statement: 'In a study of 261 people, those who reported more media multitasking were not more distractible on a lab task, unlike some earlier studies.',
    population: '261 adult participants.',
    limitations: ['Correlational', 'One task and a short questionnaire'],
    forbiddenInterpretations: ['no_causal_language'],
  }),
  claim('notification-cost', {
    sourceIDs: ['E295'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In a lab experiment, receiving phone notifications without interacting with the phone disrupted performance on an attention-demanding task about as much as using the phone did.',
    population: 'Participants in one lab experiment.',
    limitations: ['One lab task', 'A short dip in a task, not sport or school results'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('upward-comparison-maladjustment', {
    sourceIDs: ['E296'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Across 54 samples with 36,583 people, comparing yourself online with people who seem better off went with poorer psychological functioning on average (r = 0.330), most strongly with negative feelings about how others see you.',
    population: 'Social media users of varied ages and cultures.',
    sample: { studies: 54, totalParticipants: 36583 },
    limitations: ['Correlations, not causes', 'Direction unknown'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction', 'no_percentage_conversion'],
  }),
  claim('facebook-mood', {
    sourceIDs: ['E297'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In an experiment with 112 young women, 10 minutes on their own Facebook account left a more negative mood than a neutral website; those who tend to compare their appearance reported more appearance concerns afterwards.',
    population: '112 young women.',
    sample: { studies: 1, totalParticipants: 112 },
    limitations: ['Young women only', 'One short session', 'Effects measured straight afterwards'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('screens-sleep-review', {
    sourceIDs: ['E298'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In a review of 67 studies of school-aged children and adolescents, screen time went with worse sleep, mainly shorter and later sleep, in 90 % of studies; a cause was not confirmed.',
    population: 'School-aged children and adolescents.',
    limitations: ['Associations', 'Screen time and sleep often measured roughly', 'Content rarely measured'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction'],
  }),
  claim('bedtime-device-sleep', {
    sourceIDs: ['E299'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'Across 20 cross-sectional studies with 125,198 children and teenagers, using a media device at bedtime went with higher odds of not getting enough sleep; having one in the bedroom without using it did too.',
    population: 'Children and teenagers aged 6 to 19.',
    outcome: 'Inadequate sleep quantity', comparator: 'No bedtime device use',
    effect: { type: 'ratio', kind: 'odds', value: 2.17, interval: { type: 'confidence', level: 0.95, lower: 1.42, upper: 3.32 }, nullValue: 1 },
    sample: { studies: 20, totalParticipants: 125198 },
    limitations: ['Cross-sectional only', 'High heterogeneity', 'Direction unknown'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction', 'no_percentage_conversion'],
  }),
  claim('ereader-light-sleep', {
    sourceIDs: ['E300'], evidenceClass: 'empirical', editorialStatus: 'context_limited',
    statement: 'In a sleep-lab study with adults, reading on a light-emitting eReader before bed instead of a printed book went with falling asleep later, less melatonin, a later body clock and lower alertness the next morning.',
    population: 'Healthy adults in a sleep laboratory.',
    limitations: ['Adults in a lab', 'Reading on a device, not scrolling or messaging', 'Sample size not extracted'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.recall-loop', evidenceClass: 'concept', chartType: 'flow',
    title: 'A short recall block',
    caption: 'A planning example, a teaching model: no score and no fixed schedule.',
    altText: 'Four steps in a row: close the notes, recall what you can, check and fix the gaps, come back another day.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Close the notes' }, { title: 'Recall what you can', text: 'Write it or say it' },
      { title: 'Check and fix the gaps' }, { title: 'Come back another day' },
    ],
  },
  {
    id: 'athle.visual.claim-check', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three questions for a claim in your feed',
    caption: 'A teaching map: questions to ask, not a verdict on any creator.',
    altText: 'Three columns. Who benefits: paid, gifted or a discount code; more views for the creator. Is it independent: different sources or one source copied; seen often is not tested more. What was tested: in whom and compared with what; what changed, a feeling, a number or performance.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Who benefits?', items: ['Paid, gifted or a discount code', 'More views for the creator'] },
      { title: 'Is it independent?', items: ['Different sources, or one source copied', 'Seen often is not tested more'] },
      { title: 'What was tested?', items: ['In whom, compared with what', 'What changed: a feeling, a number or performance'] },
    ],
  },
  {
    id: 'athle.visual.online-safety-steps', evidenceClass: 'concept', chartType: 'flow',
    title: 'Hostile contact online',
    caption: 'A teaching model: not a risk score, and you never need proof to ask for help.',
    altText: 'Start with hostile contact. Ask whether you are in danger. If not: mute, block, report and tell someone. If there are threats or pressure to meet or send pictures: tell a trusted adult now, and get emergency help if you are in danger.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Hostile contact' }, { title: 'Am I in danger?' }],
    branches: [
      { label: 'No', title: 'Mute, block, report · tell someone' },
      { label: 'Threats, or pressure to meet or send pictures', title: 'Trusted adult now · emergency help if in danger', safety: true },
    ],
  },
  {
    id: 'athle.visual.notification-sort', evidenceClass: 'concept', chartType: 'columns',
    title: 'Sort before you silence',
    caption: 'A teaching map: your own sorting decides, and the people who need to reach you stay reachable.',
    altText: 'Three columns. Must reach me now: family, coach or team changes, safety and health apps you rely on. Can wait until a break: group chats, most messages, school portals. Can go: games, shopping, likes and suggested videos.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Must reach me now', items: ['Family', 'Coach or team changes', 'Health or safety apps you rely on'] },
      { title: 'Can wait until a break', items: ['Group chats', 'Most messages', 'School portals'] },
      { title: 'Can go', items: ['Games and shopping', 'Likes and suggested videos'] },
    ],
  },
  {
    id: 'athle.visual.highlight-iceberg', evidenceClass: 'concept', chartType: 'columns',
    title: 'What the clip shows, what it leaves out',
    caption: 'A teaching map: questions about any clip, not a verdict on the person in it.',
    altText: 'Two columns. In the clip: the best attempt, good light and angle, music and editing. Not in the clip: the failed attempts, their age, years of training and their coach, rest days and injuries, whether it is paid.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'In the clip', items: ['The best attempt', 'Good light and a flattering angle', 'Music and editing'] },
      { title: 'Not in the clip', items: ['The failed attempts', 'Their age, years of training and coaching', 'Rest days, bad days and injuries', 'Whether it is paid or gifted'] },
    ],
  },
  {
    id: 'athle.visual.evening-levers', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three things the late phone can change',
    caption: 'A teaching model: name the one lever your evening experiment changes.',
    altText: 'Three columns. Time: bedtime drifts later, sleep gets shorter. Arousal: arguments, exciting games and intense clips keep you switched on. Light: a bright screen close to the eyes late in the evening. Each column lists one change you could test.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Time', items: ['Bedtime drifts later', 'Test: a fixed lights-out alarm'] },
      { title: 'Arousal', items: ['Arguments, exciting games, intense clips', 'Test: calm content only in the last hour'] },
      { title: 'Light', items: ['A bright screen close to the eyes', 'Test: dimmer screen or a paper book'] },
    ],
  },
];

const studyRecall = {
  id: 'dg-study-recall', revision: 1, title: 'Recall first, then check your notes', subcategory: 'digital', minutes: 6,
  stage: 'apply', age: all, concepts: ['digital.study-and-retrieval'],
  tags: ['study', 'school', 'focus'], related: ['dg-attention', 'dg-notifications'],
  blocks: [
    opening('Rereading notes feels productive: the words look familiar, so it seems you know them. Familiar is not the same as being able to explain it without the page.'),
    explain('Why rereading fools you', 'When you reread, recognising the text is easy, and that ease feels like learning. Recall is different: you close the notes and try to bring the idea back yourself. It feels harder and slower, and that effort is part of what makes it stick. Feeling unsure during recall is normal, not a sign you are bad at studying.'),
    explain('A recall block that fits a busy week', 'Before you open your notes, write or say what you remember about yesterday’s topic. Then open the notes, check what you missed and fix it. Come back to the same idea briefly on another day. It works for a school subject, a set play from practice or a Campus lesson. No score needed: the gaps you find are the useful part.'),
    visual('recall-loop'),
    evidence('What studies found', 'In two lab experiments, students studied prose passages and then either practised recalling them or restudied them. On a test 5 minutes later, restudying did better. After 2 days or 1 week, practising recall did substantially better, even though restudying had made students more confident. Reviews of learning research rate practice testing as highly useful, and a review of 222 classroom studies with 48,478 students found quizzing raised achievement on average (g = 0.499, a standardised effect, not a percentage). These are school and university results; they don’t prove transfer to sport.',
      ['retrieval-delayed-recall', 'practice-testing-utility', 'testing-classroom'], { simple: 'Trying to remember beats rereading for remembering later, even when it feels worse at the time.' }),
    example('Ade’s biology test (a made-up example)', 'Ade, 14, has practice on Tuesday and Thursday evenings and a biology test on Friday. On Monday he reads the chapter once. On the bus to practice he writes down the five things he remembers, then checks the book that night and marks two he got wrong. On Wednesday he does it again with the notes closed. It takes less time than rereading the chapter three times, and he knows which parts are still shaky.'),
    scenario([
      node('a', 'The night before a test, you have 20 minutes. What helps more?', [
        ['Close the notes, write what you remember, then check the gaps.', 'best', 'It shows what you don’t know yet, while there is still time to fix it.'],
        ['Reread the whole chapter twice.', 'more_info', 'It will feel familiar, which is not the same as being able to recall it tomorrow.'],
        ['Highlight more of the notes.', 'more_info', 'Highlighting marks text; it doesn’t test what you can bring back.'],
      ], 'b'),
      node('b', 'Recall goes badly: you remember little. What now?', [
        ['Check the notes, fix the gaps and try again tomorrow.', 'best', 'Struggling during recall is part of how it works, and the gaps are now visible.'],
        ['Decide recall doesn’t work for you and go back to rereading.', 'more_info', 'The first attempt usually feels worse. In the studies the benefit showed up later, not in the moment.'],
      ]),
    ]),
    retrieve('Try it now, without scrolling up: why can rereading feel more effective than it is?', 'Familiar text is easy to recognise, and that ease feels like knowing. Recall shows what you can actually bring back without the page.',
      'If it feels easy, I have learned it.'),
    reflect('Which subject or skill could you try a short recall block on this week?'),
    closing('The page will still be there. The point is finding out what is already in your head.'),
  ],
};

const feeds = {
  id: 'dg-feeds', revision: 1, title: 'Seeing it everywhere doesn’t make it true', subcategory: 'digital', minutes: 7,
  stage: 'compare', age: all, concepts: ['digital.algorithmic-persuasion'],
  tags: ['social media', 'marketing', 'evidence'], related: ['dg-comparison', 'su-marketing'],
  blocks: [
    opening('A training hack, a recovery drink, a secret drill: after the fifth video about it, it starts to feel like everyone knows it works. That feeling is worth questioning.'),
    explain('Why your feed repeats things', 'Platforms show more of what keeps people watching, and creators gain money or attention when posts spread. So a claim can appear again and again because it is engaging, not because it was tested. Many posts copy one original source. Ten videos repeating one claim are still one claim.'),
    explain('Paid, gifted or simply enthusiastic?', 'Some creators are paid, get free products or have a discount code. That doesn’t make them liars, but it is a reason to ask who benefits. Look for words like ad, sponsored, partner or gifted, and remember that a missing label doesn’t prove there is no deal.'),
    evidence('Repetition feels like truth', 'In experiments with adults, seeing a fake news headline once made it seem more accurate later, both in the same session and a week later, even when it carried a disputed-by-fact-checkers label. Completely impossible statements were not affected. These were adults rating headlines, not teenagers choosing training methods, but it shows how familiarity can pass for evidence.',
      ['repetition-truth'], { simple: 'Seeing something again makes it feel truer, even when it isn’t.' }),
    evidence('What the rules say about disclosure', 'US consumer-protection guidance says influencers should disclose any financial, employment, personal or family relationship with a brand, including free or discounted products, and put the disclosure with the post or video itself, not only on a profile page. Other countries have their own rules, and not every creator follows them.',
      ['influencer-disclosure'], { simple: 'Creators are supposed to say when a brand gave them something.', cls: 'guidance' }),
    visual('claim-check'),
    example('The fast-shoe clips (a made-up example)', 'Jamal, 16, sees five clips in a week about training shoes that “make you faster.” Three show the same graph; two have a discount code in the caption. He asks: who benefits, are these really five sources, and what was measured, in whom? He finds that the graph came from one small study in adult runners and decides to ask his coach before spending anything.'),
    scenario([
      node('a', 'A creator you like says a recovery drink halved their soreness, with a discount code in the caption. Your teammates are all talking about it. What is the most useful next step?', [
        ['Ask what was tested, in whom and compared with what, and whether the creator is paid; look for an independent source.', 'best', 'It separates a personal story and a sales link from evidence.'],
        ['Everyone is talking about it, so it must work.', 'more_info', 'Many people repeating one post is still one claim.'],
        ['Assume every creator lies and ignore everything online.', 'more_info', 'Some creators share useful things. The questions help you tell which.'],
      ], 'b'),
      node('b', 'Your feed shows more and more extreme training videos. What can you change?', [
        ['Use “not interested”, unfollow, or search for what you actually want to learn.', 'best', 'Feeds respond to what you watch and choose, so you can steer them.'],
        ['Watch them all to the end to see where it goes.', 'more_info', 'Watching to the end usually tells the feed to show you more of the same.'],
      ]),
    ]),
    retrieve('Does seeing a claim repeatedly make it independent evidence?', 'No. Repetition makes a claim feel truer, but ten copies of one post are still one source. Independent evidence comes from different people testing it in different ways.',
      'If everyone is posting about it, it has been proven.'),
    reflect('Which claim have you seen so often that you stopped questioning it?'),
    closing('You don’t need to distrust everything. Ask who benefits and what was tested, and the feed loses some of its pull.'),
  ],
};

const onlineSafety = {
  id: 'dg-online-safety', revision: 1, title: 'When online contact turns hostile', subcategory: 'digital', minutes: 6,
  stage: 'apply', age: all, concepts: ['digital.online-conflict-and-abuse'],
  safetyTags: ['emergency'], publish: 'held_domain_review',
  tags: ['social media', 'safety', 'support'], related: ['dg-comparison', 'dg-notifications'],
  evidenceNotApplicable: 'A safety-skills lesson: it teaches routes to help and platform controls and makes no claim drawn from a study.',
  blocks: [
    opening('Most online contact between athletes is ordinary: team chats, jokes, congratulations. Sometimes it turns into insults after a loss, pile-ons, threats or someone asking for things that make you uncomfortable. None of that is your fault, and you don’t have to handle it alone.'),
    explain('First: are you safe right now?', 'If someone threatens to hurt you or others, says they know where you are or are coming, or pressures you to meet or send pictures, treat it as urgent. Tell a trusted adult straight away, and call emergency services if you are in danger.'),
    explain('Tools you can use without replying', 'You don’t owe anyone an answer. You can mute, restrict or block an account, limit comments or messages to people you follow, and report a post or account to the platform. Leaving a group chat is allowed. Replying in anger usually gives the other person more to work with.'),
    explain('You don’t need proof to ask for help', 'Telling a parent, coach, teacher or school counsellor what happened is enough to start. If it feels safe and you want to, saving messages can help a report later, but you never have to collect or reread them to be believed. If messages include sexual images, don’t save or forward them: tell a trusted adult and report it.'),
    visual('online-safety-steps'),
    rule('What ATHLE does', 'ATHLE doesn’t read your messages or your social media, and it never asks you for screenshots. “Need to talk to someone?” in the app lists support where you live.'),
    example('After the final (a made-up example)', 'Leah, 15, missed a late penalty. That night, strangers and two players from the other school flooded her posts. She turned off comments, muted the worst accounts and showed her coach the next morning. One message said someone would wait for her after school, so her coach and parents told the school and the police. She didn’t reply to any of it.'),
    scenario([
      node('a', 'After a game, a group chat starts mocking a teammate, and someone adds you. What do you do?', [
        ['Don’t join in, check on your teammate privately, and leave or report the chat if it continues.', 'best', 'It supports the person targeted without adding to the pile-on.'],
        ['Stay quiet in the chat so you don’t become the next target.', 'reasonable', 'Staying out of it is understandable. A private message to your teammate still helps.'],
        ['Add a joke so it feels less serious.', 'unsafe', 'Even a light joke adds to the pile-on, and your teammate sees it.'],
      ], 'b'),
      node('b', 'Someone you don’t know messages you, says they scout players, asks you to keep the chat secret and to send photos.', [
        ['Stop replying, block and report the account, and tell a trusted adult.', 'best', 'Asking for secrecy and photos is a warning sign. Telling someone is right, even if you already replied.'],
        ['Send one photo so they leave you alone.', 'unsafe', 'Sending pictures usually leads to more pressure. It is never your fault, and help is there even after something was sent.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If you are in danger or someone threatens to hurt you, call emergency services now. For everything else, a trusted adult or “Need to talk to someone?” in the app can help.', 'emergency'),
    retrieve('Who could help if online contact feels threatening?', 'A parent or another trusted adult, a coach, a teacher or school counsellor, the platform’s report tools, and emergency services if you are in danger. You can ask without proof.',
      'You need screenshots before anyone will believe you.'),
    reflect('Which adult would you tell first if something online felt wrong? You decide privately; nothing is saved.', { sensitivity: 'sensitive' }),
    closing('Muting, blocking and asking for help are skills, not overreactions.'),
  ],
};

const phoneWindows = {
  id: 'dg-before-games', revision: 2, replaces: 'dg-before-games', title: 'Phone-free windows before games and practice', subcategory: 'digital', minutes: 6,
  stage: 'apply', age: all, concepts: ['digital.phone-free-practice-windows'],
  tags: ['phone', 'focus', 'competition'], related: ['dg-attention', 'dg-notifications', 'dg-switching'],
  changeSummary: 'Rewritten as a bounded experiment with a way to stay reachable, plus what one trial says about strict rules. Keeps helpful versus unhelpful pre-game use and Ben’s example.',
  blocks: [
    opening('Your phone can help you get ready: your playlist, the bus time, a message from family. It can also fill the last hour before a game with comments, comparisons and arguments. A phone-free window is one way to protect that time, as an experiment, not a rule for life.'),
    explain('Helpful and unhelpful use', 'Music that sets your mood, a quick look at your game plan or a message from family are short, chosen and useful. Reading what people say about the game, checking opponents’ profiles or getting into an argument tends to follow you onto the field.'),
    explain('Make it bounded', 'Pick one window, for example from the start of warm-up until after the cool-down, and try it for a few games or practices. Decide before the window what the phone is for. Then look back: did it help your focus, change nothing, or cause a problem? You keep the right to stop.'),
    explain('Stay reachable', 'A phone-free window shouldn’t cut you off from people who need you. Tell family when the window is, leave the phone in your bag where a coach can hear it, or allow calls from a few contacts. If you need your phone for health or accessibility reasons, keep it; the experiment is yours to shape.'),
    evidence('Why small beats strict', 'In a trial of a two-week block on mobile internet, only 119 of the 467 adults recruited met the trial’s compliance rule. That was a demanding, round-the-clock change in motivated adults, not a pre-game window in teenagers. It does suggest that strict rules are hard to keep, which is one reason to start small.',
      ['phone-block-compliance'], { simple: 'Most adults in one trial didn’t manage a full block. A short window is easier to keep.' }),
    example('Ben’s pre-game (a made-up example)', 'Ben, 17, used to read the opposing team’s posts before games and walk out angry. Now he chooses his warm-up playlist, tells his mum his phone is in his bag until after the cool-down, and spends that time on his routine. After four games he decided to keep it for games and drop it for ordinary practices, where it made no difference.'),
    scenario([
      node('a', 'Your little brother might need a lift home after your game, and you want a phone-free warm-up. What fits?', [
        ['Tell your parents when the window is, keep the phone in your bag with calls from family allowed, and check it after the cool-down.', 'best', 'It protects your focus and keeps the real need covered.'],
        ['Forget the window: someone might need you.', 'reasonable', 'Fair when the need is big. Often a small setting keeps both.'],
        ['Turn the phone off completely and deal with it later.', 'more_info', 'It ignores a real need. A plan that lets family reach you is easier to keep.'],
      ]),
    ]),
    retrieve('How will a teammate or your family reach you if something urgent happens during your window?', 'Tell them the window in advance, leave the phone where someone can hear calls, or allow calls from chosen contacts. A good window protects focus without cutting you off.'),
    reflect('What would count as a useful result after trying a window for a few games?'),
    closing('A window you can keep beats a rule you can’t.'),
  ],
};

const switching = {
  id: 'dg-switching', revision: 1, title: 'Two things at once, or switching fast?', subcategory: 'digital', minutes: 6,
  stage: 'understand', age: all, concepts: ['digital.multitasking-costs'],
  tags: ['phone', 'focus', 'study'], related: ['dg-attention', 'dg-before-games'],
  blocks: [
    opening('Listening to music on an easy jog feels effortless. Following a coach’s technique explanation while answering a group chat does not. The difference says a lot about how attention works.'),
    explain('Parallel or switching', 'Some pairs work together because one of them barely needs attention: easy music on a jog, or folding laundry while chatting. Two tasks that both need words, thinking or memory compete. Then you aren’t doing both at once; you are switching between them, and each switch costs a moment and some of what you were holding in mind.'),
    explain('Why a technique talk and a message thread clash', 'A coach’s explanation needs you to hold the words, picture the movement and link it to what you did. A message thread needs reading, deciding and replying. Both draw on the same kind of attention, so each leaves less for the other, and you often don’t notice what you missed.'),
    evidence('What a classroom study found', 'In a university course with 118 students, devices were allowed in half the lectures. Understanding in class seemed fine, but later exam results on that material were worse, both for students who used a device and for students who sat in those lectures without one. It was one course with adults, not sport, but it suggests divided attention can cost more in remembering later than it seems at the time.',
      ['divided-attention-lectures'], { simple: 'Phones in lectures didn’t hurt understanding in the moment, but later exam results were worse.' }),
    evidence('Is anyone a natural multitasker?', 'Earlier studies suggested that people who multitask a lot with media are more easily distracted. A larger study of 261 people found no such difference on its distraction task, and the authors called for better measures. So whether heavy multitasking changes your attention in general is still open.',
      ['media-multitasking-mixed'], { simple: 'Whether heavy multitaskers become more distractible is still debated.' }),
    example('Two practices (a made-up example)', 'In one practice, Sara, 14, keeps her phone in her pocket and answers a chat during the coach’s talk about a new defensive shape. She nods along, but in the drill she can’t remember her starting position. The next week she leaves the phone in her bag during the talk and checks it at the water break. Same coach, same shape; this time she remembers it in the drill.'),
    scenario([
      node('a', 'Your coach starts explaining a new set play, and your phone buzzes with a group-chat thread. What fits?', [
        ['Leave it until the break, then reply.', 'best', 'The play needs your attention now; the thread will still be there in a few minutes.'],
        ['Read it quickly; you can listen at the same time.', 'more_info', 'Both need words and thinking, so you will switch and probably miss part of the play.'],
        ['Turn the phone off for the whole week.', 'more_info', 'A bigger rule than the problem needs; one check at the break may be enough.'],
      ], 'b'),
      node('b', 'You want music on during an easy recovery jog. Is that the same problem?', [
        ['No: the jog needs little attention, so music hardly competes.', 'best', 'Combining an easy, automatic task with something else is often fine.'],
        ['Yes: never combine anything with training.', 'more_info', 'Some combinations work when one task is easy. The clash comes when both need thinking.'],
      ]),
    ]),
    retrieve('Why might a technique explanation and a message thread compete, while music and an easy jog don’t?', 'The explanation and the thread both need words, thinking and memory, so you switch between them. An easy jog needs little attention, so music takes little away.',
      'Some people can do two demanding things at once at no cost.'),
    reflect('Where in your week do two demanding things most often collide?'),
    closing('Doing one thing at a time is not old-fashioned. Often it is the faster way.'),
  ],
};

const notifications = {
  id: 'dg-notifications', revision: 2, replaces: 'dg-notifications', title: 'Notifications: sort first, then add a little friction', subcategory: 'digital', minutes: 6,
  stage: 'apply', age: all, concepts: ['digital.notifications-and-friction'],
  tags: ['phone', 'focus', 'study'], related: ['dg-attention', 'dg-before-games', 'dg-switching'],
  changeSummary: 'Rewritten as a voluntary experiment that keeps important contacts reachable, with what one lab study found about the cost of a notification. Keeps sorting notifications, checking at set moments and Focus modes; drops the unsourced “300+ a day” and “30 minutes” figures.',
  blocks: [
    opening('Every buzz is a small question: look now or later? Some of them really matter. Many are an app asking you to come back. Sorting them is a choice you make once, so you don’t have to make it a hundred times a day.'),
    explain('Sort before you silence', 'Not every interruption is a nuisance. A parent changing the pickup time, a coach moving practice, a health or safety app you rely on: those should still reach you. Group chats and most messages can usually wait for a break. Games, shopping and “you might like” alerts can often go entirely. Start by sorting, not by switching everything off.'),
    explain('Friction: make the easy thing a little harder', 'Friction means one extra step between you and the habit: notifications for an app turned off, the app moved off the home screen, the phone in your bag during homework instead of on the desk. It doesn’t forbid anything. It just stops a buzz from deciding for you. Focus modes can let chosen people through during school, practice and sleep.'),
    visual('notification-sort'),
    evidence('What one lab study found', 'In a lab experiment, people doing an attention-demanding task got notifications they didn’t answer. Their performance dropped, about as much as when people actually used a phone during the task. This was one lab task, not a practice or a classroom, but it suggests a buzz can pull attention even when you ignore it.',
      ['notification-cost'], { simple: 'Even an ignored buzz pulled people’s attention in one lab study.' }),
    evidence('Why small changes beat strict rules', 'In a trial where adults tried a two-week block of mobile internet, only 119 of the 467 people recruited met the trial’s compliance rule. A full block is a much bigger change than sorting notifications, and these were adults. It is one reason to start with a change you can actually keep.',
      ['phone-block-compliance'], { simple: 'Most adults couldn’t keep a full block. A smaller change is easier to keep.' }),
    example('Lucia’s homework hour (a made-up example)', 'Lucia, 15, used to check her phone every few minutes during homework. She let calls and messages from her parents and her team app through, turned off notifications from two games and a shopping app, and put the phone face down across the room. After a week she noticed homework felt less broken up. She kept the setting for homework and turned it off for weekends, when it didn’t matter to her.'),
    scenario([
      node('a', 'You want fewer interruptions while studying, but your dad sometimes changes your pickup time at short notice. What fits?', [
        ['Let your dad’s calls and messages through, silence the rest during the study block, and check the rest at a break.', 'best', 'It protects the study time and keeps the one contact that really can’t wait.'],
        ['Turn everything off; he can wait.', 'more_info', 'A missed pickup is a real problem. Sorting keeps the important contact without the rest.'],
        ['Keep everything on in case something is important.', 'reasonable', 'Understandable, but sorting lets the important things through without every other buzz.'],
      ], 'b'),
      node('b', 'After a week, you notice you still pick up the phone without a buzz. What could you try?', [
        ['Add a bit of friction: phone in your bag or another room during the block.', 'best', 'The habit isn’t only about buzzes. Distance makes picking it up a choice again.'],
        ['Decide you have no willpower.', 'unsafe', 'That explains nothing and changes nothing. The setting is easier to change than your character.'],
        ['Stop the experiment because it didn’t work perfectly.', 'more_info', 'One week shows what to adjust. You still keep the right to stop, but a small tweak may be enough.'],
      ]),
    ]),
    retrieve('Which notification can wait, and which can’t?', 'Contacts who may need you now, like family, your coach or a safety app, should still get through. Most group chats and messages can wait for a break; many app alerts can go entirely. You decide the sort.',
      'Turning all notifications off is the only real fix.'),
    reflect('Which one notification interrupts you most, and does it belong in “now”, “later” or “can go”?'),
    closing('You don’t have to fight your phone. Decide once what gets through, and let the rest wait.'),
  ],
};

const comparison = {
  id: 'dg-comparison', revision: 2, replaces: 'dg-comparison', title: 'Their highlight, your whole week', subcategory: 'digital', minutes: 6,
  stage: 'understand', age: all, concepts: ['digital.social-comparison'],
  tags: ['social media', 'confidence', 'body image'], related: ['dg-feeds', 'dg-attention', 'ps-perfectionism'],
  changeSummary: 'Rewritten around what a clip leaves out, with research on online comparison and mood. Keeps “highlights aren’t real life”, muting accounts that make you feel worse and comparing with your own past; adds that comparison can also be useful when it teaches you something.',
  blocks: [
    opening('A perfect clip of someone your age lifting more, jumping higher or juggling longer can make your own week feel small. Before you compare, it helps to know what the clip isn’t showing you.'),
    explain('A clip is a selection', 'A training clip is usually the best attempt out of many, filmed from a good angle, cut and set to music. It doesn’t show the failed tries, the years of training, the coach, the rest days or the injury last season. It also doesn’t tell you the person’s age, how long they’ve trained, or whether the clip is paid. You’re comparing a selection of their life with all of yours.'),
    visual('highlight-iceberg'),
    explain('Useful and harmful comparison', 'Comparison isn’t always bad. Watching someone do a drill well can show you what good technique looks like or give you an idea for practice. It turns harmful when it becomes a verdict: “I’m behind”, “my body is wrong”, “I should train twice as much.” A growing body that is still developing isn’t behind; it is on its own timeline. A fair comparison is usually with yourself a few months ago.'),
    evidence('What studies found', 'A meta-analysis of 54 samples with 36,583 people found that comparing yourself online with people who seem better off went with poorer wellbeing on average, most strongly with feeling bad about how others see you. Those were correlations: comparing may make people feel worse, or people who feel worse may compare more. In an experiment with 112 young women, 10 minutes on their own Facebook account left a more negative mood than a neutral website. Neither study was about young athletes.',
      ['upward-comparison-maladjustment', 'facebook-mood'], { simple: 'Comparing yourself online with people who seem better off goes with feeling worse, on average.' }),
    example('Zoe’s feed (a made-up example)', 'Zoe, 15, a volleyball player, followed a lot of fitness accounts and started feeling weak after every session. She asked of each account: does this teach me something, or only make me feel behind? She kept two coaches who explain drills, muted the rest and wrote down her own jump test from the start of the season. Two months later she could see her own progress, which no feed would have shown her.'),
    scenario([
      node('a', 'A player your age posts a clip of a huge lift. You feel like you’re far behind. What is the most useful question?', [
        ['What isn’t in this clip: their age and training years, the failed attempts, whether it’s paid?', 'best', 'It turns a verdict into information, and most of the context is missing.'],
        ['How can I lift that by next month?', 'unsafe', 'Chasing someone else’s highlight can push you into load you aren’t ready for.'],
        ['Is there something about their technique I could learn?', 'reasonable', 'That is the useful side of comparison, as long as it stays a lesson and not a verdict.'],
      ], 'b'),
      node('b', 'One account always leaves you feeling bad about your body. What fits?', [
        ['Mute or unfollow it, and follow accounts that teach you something.', 'best', 'You can shape your feed. Feeling worse after every post is a reason to change it.'],
        ['Keep watching to toughen up.', 'more_info', 'Watching more of what makes you feel worse rarely builds anything.'],
      ]),
    ]),
    retrieve('What information is missing from a perfect training clip?', 'The failed attempts, the editing, the person’s age, years of training and coaching, their rest days and injuries, and whether the post is paid or gifted.',
      'If someone your age can do it, you should be able to as well.'),
    reflect('Which accounts teach you something, and which mostly leave you feeling behind?'),
    closing('Their clip is one moment. Your progress is measured against your own last season.'),
  ],
};

const bedtimeScroll = {
  id: 'dg-sleep', revision: 2, replaces: 'dg-sleep', title: 'The bedtime scroll: time, arousal and light', subcategory: 'digital', minutes: 7,
  stage: 'understand', age: all, concepts: ['digital.the-bedtime-scroll'],
  tags: ['phone', 'sleep', 'recovery'], related: ['dg-notifications', 'dg-recovery-time', 'sleep-power'],
  changeSummary: 'Rewritten around three levers (time, arousal and light) and an evening experiment that changes one of them, with research on screens and teen sleep and its limits. Keeps calm versus stimulating content, Focus mode and charging away from the bed; drops the unsourced “half an hour earlier” result.',
  blocks: [
    opening('“Just five more minutes” is how a lot of nights get shorter. A phone in bed can affect sleep in more than one way, and the most talked-about one, blue light, is usually not the whole story.'),
    explain('Three levers', 'Time: scrolling has no natural end, so bedtime drifts later and the night gets shorter. Arousal: an argument in a group chat, a competitive game or an intense clip keeps your mind switched on when it should be winding down. Light: a bright screen close to your eyes late at night can push your body clock a little later. Night mode alone changes only the third lever.'),
    visual('evening-levers'),
    evidence('What studies in young people found', 'A review of 67 studies in school-aged children and adolescents found that more screen time went with shorter and later sleep in 90 % of them. A meta-analysis of 20 studies with 125,198 children and teenagers found that using a device at bedtime went with higher odds of not getting enough sleep (odds ratio 2.17), and even having one in the bedroom without using it went with less sleep. All these studies measured at one time point, so they can’t show which came first: phones may shorten sleep, or people who can’t sleep may pick up their phones.',
      ['screens-sleep-review', 'bedtime-device-sleep'], { simple: 'Teens with phones in bed tend to sleep less. The studies can’t say for sure which causes which.' }),
    evidence('The light question', 'In a sleep-lab study, adults who read on a light-emitting eReader before bed took longer to fall asleep, made less melatonin and felt less alert the next morning than when they read a printed book. That shows light can matter, but it was adults reading on a device in a lab, not teenagers scrolling or messaging, so it doesn’t mean light explains everything.',
      ['ereader-light-sleep'], { simple: 'Bright screens can shift the body clock a bit. What you do and for how long matters too.' }),
    example('Marcus’s experiment (a made-up example)', 'Marcus, 17, is tired at morning lifts. He picks one lever to test for two weeks: time. A Focus mode starts at 10:15 p.m., and the phone charges in the hallway. He keeps the same music he likes and doesn’t change anything else, so he knows what he tested. His sleep times in his check-ins move earlier on most nights; on the nights he skipped the hallway charger, they didn’t. He keeps it on school nights.'),
    scenario([
      node('a', 'You switch on night mode but still scroll until after midnight. Which lever have you changed?', [
        ['Only light. Time and arousal are the same.', 'best', 'Night mode can help a little with light, but the night is still just as short.'],
        ['All of them: night mode fixes the phone.', 'more_info', 'It changes the screen’s colour, not how long you stay up or how switched-on you are.'],
      ], 'b'),
      node('b', 'You use your phone for calm music and an alarm. What fits an evening experiment?', [
        ['Keep the music and alarm, but put a stop time on everything else, or charge the phone out of reach once the music is set.', 'best', 'It keeps what helps you and changes the part that costs sleep.'],
        ['Ban the phone from your room completely.', 'reasonable', 'That works for some people, but you’d lose the parts that help. Start with the part that costs sleep.'],
        ['Change everything at once.', 'more_info', 'Then you won’t know which change helped. One lever at a time tells you more.'],
      ]),
    ]),
    retrieve('Which part of an evening experiment is actually being changed?', 'Name the lever: time (when the phone goes away), arousal (what you do on it late) or light (how bright and close the screen is). Changing one at a time tells you what helps you.',
      'Blue light is the only reason phones affect sleep.'),
    reflect('Which lever costs you the most sleep: time, arousal or light? What one change could you try for two weeks?'),
    closing('You don’t need a phone-free life. You need a night that is long enough and a mind that is calm enough to use it.'),
  ],
};

export default { sources, claims, visuals, lessons: [studyRecall, feeds, onlineSafety, phoneWindows, switching, notifications, comparison, bedtimeScroll] };
