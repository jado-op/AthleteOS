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

export default { sources, claims, visuals, lessons: [studyRecall, feeds, onlineSafety, phoneWindows, switching] };
