/**
 * Campus expansion batch: tactics (Sport IQ). Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: see batches/README.md (E530–E559).
 *
 * Most Sport IQ lessons are rules of thumb for reading a game, with no study behind them
 * (`evidenceNotApplicable`); the team's rules and the coach come first. Sources below were
 * checked on 9 December 2026 against their own abstracts (Europe PMC).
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
    forbiddenInterpretations: [], sourceLocator: `register:${fields.sourceIDs[0]}`,
    ...fields,
  };
}

const QUAL = { effect: null, chartable: false };
const NO_PERSONAL = 'no_personal_prediction';
const NO_CAUSAL = 'no_causal_language';
const NO_PERCENT = 'no_percentage_conversion';
const ci95 = (lower, upper) => ({ type: 'confidence', level: 0.95, lower, upper });

const sources = [
  source('E530', {
    authors: 'Mann DT, Williams AM, Ward P, Janelle CM', year: 2007, title: 'Perceptual-cognitive expertise in sport: a meta-analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/17968048/', doi: '10.1123/jsep.29.4.457', pmid: '17968048',
    kind: 'meta_analysis', design: 'Meta-analysis of expert versus non-expert comparisons',
    population: 'Athletes of different skill levels across many sports.',
    studyCount: 42, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '42 studies, 388 effect sizes',
    finding: 'Experts picked up perceptual cues better than non-experts (response accuracy and response time) and used fewer, longer visual fixations; sport, research method and how scenes were shown changed the size of the differences.',
    limitation: 'Compares groups at one time point: it shows experts read cues better, not how they learned to or that a given drill teaches it.',
  }),
  source('E531', {
    authors: 'Müller S, Morris-Binelli K, Hambrick DZ, Macnamara BN', year: 2024,
    title: 'Accelerating Visual Anticipation in Sport Through Temporal Occlusion Training: A Meta-Analysis',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11467115/', doi: '10.1007/s40279-024-02073-6', pmid: '39102157',
    kind: 'meta_analysis', design: 'Meta-analysis of training studies',
    population: 'Athletes in video-based anticipation training studies with video or field transfer tests.',
    studyCount: 12, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_extracted',
    countScope: '12 intervention studies, 25 effect sizes',
    finding: 'Video training that cuts the clip off before the outcome improved anticipation on transfer tests, with no difference between video and field-based tests.',
    limitation: 'Few studies; publication bias could not be ruled out; transfer tests are not full competition.',
  }),
  source('E532', {
    authors: 'Guo Y, Chen C, Peng J, Deng L, Yuan T', year: 2025,
    title: 'Does Visual Training Enhance Athletes’ Decision-Making Skills and Sport-Specific Performance? A Systematic Review and Meta-Analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/41035279/', doi: '10.1111/sms.70140', pmid: '41035279',
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis of randomised controlled trials',
    population: 'Healthy athletes in randomised trials of visual training.',
    studyCount: 27, studyCountMissing: null, participantCount: 669, participantCountMissing: null,
    countScope: '27 studies, 669 participants',
    finding: 'Decision-making response time SMD 0.85 (95 % CI 0.45–1.24; I² 30 %); sport-specific performance SMD 0.49 (95 % CI 0.13–0.85; I² 61 %), favouring visual training.',
    limitation: 'Small trials, varied training types and tests; sport-specific tests are not game results; long-term benefit not known.',
  }),  source('E533', {
    authors: 'Jordet G, Aksum KM, Pedersen DN, Walvekar A, Trivedi A, McCall A, Ivarsson A, Priestley D', year: 2020,
    title: 'Scanning, Contextual Factors, and Association With Performance in English Premier League Footballers: An Investigation Across a Season',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7573254/', doi: '10.3389/fpsyg.2020.553813', pmid: '33123039',
    kind: 'observational', design: 'Observational video analysis across a season with a Bayesian hierarchical model',
    population: 'Elite adult professional footballers at one English Premier League club, filmed across 21 matches.',
    participantCount: 27, participantCountMissing: null, countScope: '27 players, 21 matches, 9,574 ball possessions',
    finding: 'Central midfielders and central defenders scanned most often, forwards least; players scanned less under tight pressure, wide in the field and nearer the opponent’s goal; they scanned more before passing than before dribbling, shooting or only receiving. Accounting for players and pass difficulty, more scanning went with a higher probability of completing a pass, a small but positive role.',
    limitation: 'One club of adult professionals; an association, not a training study; scanning counted from video, not what players actually noticed.',
  }),
];

const claims = [
  claim('experts-read-cues', {
    sourceIDs: ['E530'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'More skilled athletes picked up the cues in a scene more accurately and faster than less skilled ones, and looked at fewer places for longer.',
    population: 'Athletes of different skill levels.',
    limitations: ['Group comparison, not a training study', 'Differences varied by sport and method'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL],
  }),
  claim('occlusion-training-transfer', {
    sourceIDs: ['E531'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Video training that stops before the outcome improved anticipation on video and field transfer tests.',
    population: 'Athletes in anticipation training studies.',
    limitations: ['Few studies', 'Publication bias unclear', 'Transfer tests are not full games'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('visual-training-decision-time', {
    sourceIDs: ['E532'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'In randomised trials, visual training improved how fast athletes made decisions on tests, on average.',
    population: 'Healthy athletes in randomised trials.', outcome: 'Decision-making response time', comparator: 'Control groups',
    effect: { type: 'standardized', metric: 'smd', value: 0.85, interval: ci95(0.45, 1.24), nullValue: 0 },
    sample: { studies: 27, totalParticipants: 669, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Small trials', 'Test results, not games'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('visual-training-sport-tests', {
    sourceIDs: ['E532'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'The same trials found a smaller average improvement on sport-specific performance tests, with more variation between studies.',
    population: 'Healthy athletes in randomised trials.', outcome: 'Sport-specific performance tests', comparator: 'Control groups',
    effect: { type: 'standardized', metric: 'smd', value: 0.49, interval: ci95(0.13, 0.85), nullValue: 0 },
    sample: { studies: 27, totalParticipants: 669, outcomeParticipants: null, outcomeParticipantsMissing: 'not_extracted' },
    limitations: ['Varied tests', 'Not match results', 'Long-term effect unknown'],
    forbiddenInterpretations: [NO_PERCENT, NO_PERSONAL],
  }),
  claim('scanning-pass-completion', {
    sourceIDs: ['E533'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In elite professional footballers, players who scanned more before getting the ball completed passes slightly more often, after accounting for the player and how hard the pass was.',
    population: 'Elite adult professional footballers.',
    sample: { totalParticipants: 27 },
    limitations: ['One club of adult professionals', 'Association, not a training study', 'Scanning counted from video'],
    forbiddenInterpretations: [NO_CAUSAL, NO_PERSONAL],
  }),
  claim('scanning-differs-by-position', {
    sourceIDs: ['E533'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'How often elite footballers scanned differed by position and situation: central midfielders and central defenders most, forwards least, and less under tight pressure.',
    population: 'Elite adult professional footballers.',
    sample: { totalParticipants: 27 },
    limitations: ['One club and one sport', 'Describes behaviour, not what is right for a position'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
];

const visuals = [
  {
    id: 'athle.visual.scan-scene', evidenceClass: 'illustrative', chartType: 'pitch', synthetic: true,
    title: 'A second before the pass arrives',
    caption: 'An illustrative still scene from no sport in particular: practise noticing, then check the answer with your coach.',
    altText: 'A top-down still. A teammate is about to pass to you. Behind you, out of your view, an opponent is closing in from your left. A second teammate is free on your right. There is open space ahead on the right side.',
    sourceIDs: [], claimIDs: [],
    players: [
      { label: 'You', x: 0.5, y: 0.55, side: 'you' },
      { label: 'Teammate passing', x: 0.5, y: 0.85, side: 'team' },
      { label: 'Opponent behind you', x: 0.36, y: 0.42, side: 'opponent' },
      { label: 'Free teammate', x: 0.8, y: 0.5, side: 'team' },
      { label: 'Opponent', x: 0.62, y: 0.3, side: 'opponent' },
    ],
    space: { x: 0.78, y: 0.25, label: 'Space ahead' },
  },
  {
    id: 'athle.visual.role-layers', evidenceClass: 'concept', chartType: 'columns',
    title: 'Three layers of a decision',
    caption: 'A teaching model: general principles, your position’s job and your team’s instructions, with the team’s plan deciding on the day.',
    altText: 'Three columns. Sport principles: true in most teams, such as make the field big in attack and small in defence, and keep a safe option. Your position: what the role usually asks, such as a defender protecting the space behind or a point guard organising. Your team today: the coach’s instructions, such as press high or stay compact, which can change by opponent.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Sport principles', items: ['Big in attack, small in defence', 'Keep a safe option'] },
      { title: 'Your position', items: ['What the role usually asks', 'Where you look first'] },
      { title: 'Your team today', items: ['The coach’s instructions', 'Can change by opponent'] },
    ],
  },
  {
    id: 'athle.visual.turnover-moment', evidenceClass: 'illustrative', chartType: 'pitch', synthetic: true,
    title: 'The moment the ball changes hands',
    caption: 'An illustrative scene from no sport in particular: your team’s rules for the first seconds after a turnover come first.',
    altText: 'A top-down scene just after your team lost the ball. An opponent has it right next to you. A teammate is nearby on your right. Another opponent runs into open space behind your team.',
    sourceIDs: [], claimIDs: [],
    players: [
      { label: 'You', x: 0.48, y: 0.45, side: 'you' },
      { label: 'Opponent with the ball', x: 0.52, y: 0.5, side: 'opponent' },
      { label: 'Teammate', x: 0.7, y: 0.52, side: 'team' },
      { label: 'Teammate', x: 0.3, y: 0.7, side: 'team' },
      { label: 'Opponent running', x: 0.25, y: 0.82, side: 'opponent' },
    ],
    space: { x: 0.45, y: 0.88, label: 'Space behind' },
  },
  {
    id: 'athle.visual.pacing-check', evidenceClass: 'concept', chartType: 'flow',
    title: 'Before you pick a pace',
    caption: 'A reasoning framework, a teaching model: it gives no splits and no target times.',
    altText: 'Steps: what is the whole task today, what do I know about today, a planned first section, a check at an agreed point, then adjust. A branch: feeling unwell is a stop, not a pacing choice.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'The whole task today' }, { title: 'What I know about today' }, { title: 'A planned first section' }, { title: 'Check at an agreed point' }, { title: 'Adjust' }],
    branches: [{ label: 'Dizzy, sick or in pain', title: 'Stop and tell someone', safety: true }],
  },
  {
    id: 'athle.visual.visual-training-interval', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Visual training: two outcomes',
    caption: 'Standardised differences from 27 randomised trials (669 athletes); 0 means no difference. Test results, not game results, and not your personal benefit.',
    altText: 'Two separate panels with zero marked as no difference. Decision-making response time: 0.85, 95 % confidence interval 0.45 to 1.24. Sport-specific performance tests: 0.49, interval 0.13 to 0.85. Both are above zero; the second is smaller and less certain.',
    sourceIDs: ['E532'], claimIDs: ['athle.claim.visual-training-decision-time', 'athle.claim.visual-training-sport-tests'],
    populationLabel: 'Healthy athletes in randomised trials', limitationLabel: 'Small trials; tests, not games',
    panels: [
      { label: 'Decision response time', metric: 'smd', nullValue: 0, scale: 'linear', units: null,
        rows: [{ label: 'Decision response time', claimID: 'athle.claim.visual-training-decision-time', value: 0.85, lower: 0.45, upper: 1.24, intervalType: 'confidence' }] },
      { label: 'Sport-specific tests', metric: 'smd', nullValue: 0, scale: 'linear', units: null,
        rows: [{ label: 'Sport-specific performance', claimID: 'athle.claim.visual-training-sport-tests', value: 0.49, lower: 0.13, upper: 0.85, intervalType: 'confidence' }] },
    ],
  },
  {
    id: 'athle.visual.drill-vs-game', evidenceClass: 'concept', chartType: 'columns',
    title: 'A cone drill and a game moment',
    caption: 'A teaching model: both have a job, they just train different things.',
    altText: 'Two columns. Cone drill: the route is known, nobody reacts, you choose nothing, good for learning the footwork. Game moment: an opponent reacts, teammates move, you choose when and where, footwork has to fit what you see.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Cone drill', items: ['The route is known', 'Nobody reacts to you', 'No choice to make', 'Good for learning the footwork'] },
      { title: 'Game moment', items: ['An opponent reacts', 'Teammates move', 'You choose when and where', 'Footwork fits what you see'] },
    ],
  },
  {
    id: 'athle.visual.read-and-update', evidenceClass: 'concept', chartType: 'columns',
    title: 'A read you can change',
    caption: 'An example of thinking in three columns, a teaching model; there is no certainty meter.',
    altText: 'Three columns. What I saw: their server went wide on the big points, the defender leans on her left foot. My first read: expect wide again, the drive goes left. What would change it: a serve down the middle, she plants on the right.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'What I saw', items: ['Their server went wide on big points', 'The defender leans on her left foot'] },
      { title: 'My first read', items: ['Expect wide again', 'The drive goes left'] },
      { title: 'What would change it', items: ['A serve down the middle', 'She plants on the right'] },
    ],
  },
  {
    id: 'athle.visual.rule-check', evidenceClass: 'concept', chartType: 'flow',
    title: 'Checking a disputed rule',
    caption: 'A teaching model of where to look; the official’s call on the day stands.',
    altText: 'Steps: a disputed rule, the current official rulebook from your sport’s governing body, your competition’s own rules for your age group or league, ask your coach or an official, accept the call on the day and learn for next time.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'A disputed rule' }, { title: 'Current official rulebook' }, { title: 'Your league or age-group rules' }, { title: 'Ask your coach or an official' }, { title: 'Accept the call on the day' }],
  },
  {
    id: 'athle.visual.game-plan-cards', evidenceClass: 'concept', chartType: 'cards', editable: true,
    title: 'One plan, three cards',
    caption: 'A planning example, not a prediction. Type if you like: nothing is saved.',
    altText: 'Three cards: my role today, one focus I can remember under pressure, one question for my coach to help me test.',
    sourceIDs: [], claimIDs: [],
    cards: [
      { title: 'My role today', placeholder: 'Hold the left side, first to help in defence' },
      { title: 'One focus under pressure', placeholder: 'Look before I receive' },
      { title: 'One question for my coach', placeholder: 'When should I step up instead of dropping?' },
    ],
  },
];

const IQ_NOTE = 'A rule of thumb for reading a game: there is no study behind these tactical choices, and the team’s rules and the coach come first.';

const ATTACK_DEFEND = {
  id: 'iq-attack-defend', revision: 1, title: 'When the ball changes hands', subcategory: 'tactics', minutes: 6,
  stage: 'apply', age: all, concepts: ['tactics.attack-and-defend'],
  tags: ['transition', 'sport-iq', 'decisions'], related: ['iq-decide-first', 'positioning', 'reading'],
  evidenceNotApplicable: IQ_NOTE,
  blocks: [
    opening('The moment your team loses or wins the ball, the game asks a different question. The players who notice first usually have the most options.'),
    explain('A changed objective changes what matters', 'In attack, useful information is about space and support: where is the gap, who is free, how much time do you have? In defence it turns around: where is the danger, who is unmarked, what space is behind you? Same pitch, same players, but your eyes should be looking for different things.'),
    explain('The first seconds', 'Right after a turnover, both teams are briefly out of shape. That’s why many teams have a simple rule for those first seconds: press the ball at once, or drop back and get organised, or a mix depending on where on the field it happens. The rule belongs to your team and your coach. Your job is to recognise the moment quickly and do your part of it.'),
    visual('turnover-moment'),
    example('A made-up turnover', 'In an illustrative scene, you lose the ball in midfield. The opponent who won it is right next to you, a teammate is close on your right, and another opponent is sprinting into the space behind your team. If your team presses at once, you and your teammate close the ball together. If your team drops, you turn and get goal-side of the runner. Either can be right; doing half of each usually isn’t.'),
    scenario([
      node('a', 'You just lost the ball, as in the picture. Your coach’s rule is “press the ball at once when we lose it in midfield.” What now?', [
        ['Press the ball straight away, with your teammate.', 'best', 'You recognised the moment and did what the team agreed, together with the nearest support.'],
        ['Stop and argue that you were fouled.', 'more_info', 'Every second spent looking at the official is a second the other team uses. Play to the whistle.'],
        ['Run back to your own position.', 'reasonable', 'Not wrong in every team, but here it goes against the agreed rule and leaves your teammate pressing alone.'],
      ], 'b'),
      node('b', 'Change one fact: the team rule is “drop and get organised.” Does your answer change?', [
        ['Yes: I recover goal-side and help close the space behind.', 'best', 'Same scene, different team objective, so different useful actions.'],
        ['No: pressing is always better.', 'more_info', 'There’s no always. The best action depends on the agreed plan and the situation.'],
      ]),
    ]),
    retrieve('What becomes important immediately after your team wins the ball?', 'Where the space is and who is free to receive, while the other team is still out of shape, within what your team plan asks.'),
    reflect('What does your team ask you to do in the first seconds after a turnover? If you’re not sure, that’s a good question for your coach.'),
    closing('Switching from attack to defence is a skill of noticing. The faster you see the new question, the more answers you have.'),
  ],
};

const PACING = {
  id: 'iq-pacing', revision: 1, title: 'Choosing an early pace', subcategory: 'tactics', minutes: 6,
  stage: 'apply', age: all, concepts: ['tactics.pacing-decisions'],
  tags: ['pacing', 'endurance', 'sport-iq'], related: ['game-plan', 'iq-decide-first'],
  evidenceNotApplicable: 'A rule of thumb for planning effort across a race or a long game; it gives no splits, and your coach’s race plan comes first.',
  blocks: [
    opening('The start of a race or a long game often feels easier than it is. How you spend your effort early shapes what you have left late.'),
    explain('Pacing is a decision, not just fitness', 'Pacing means choosing how hard to go in each part of an effort so the whole thing goes as well as possible. It matters in races, but also in a tennis match, a wrestling tournament with several bouts, or a long shift in hockey. There’s no universal split that suits everyone: the right early pace depends on the task and on today.'),
    explain('What to know before choosing', 'Ask a few questions before the start. How long is the whole task today, and are there heats, rounds or a final later? What are the conditions: heat, wind, hills, the surface? How has your recent training gone, and how do you feel this morning? What did you and your coach plan? And where will you check how it’s going?'),
    visual('pacing-check'),
    example('A fast starter', 'In a made-up example, a 16-year-old runner in a long race sees a rival shoot off at the gun. His plan with his coach was an even first section, then a check at a marked point. He lets the rival go, sticks to his effort, and checks at the marker. Later he passes two runners who went out with the rival. Another day, a fast start might be the plan, for example when positioning early matters in a crowded race.'),
    scenario([
      node('a', 'At the start, someone sprints far ahead of the group. Your plan was a steady first section. What’s a sensible choice?', [
        ['Chase them at once so you don’t lose touch.', 'more_info', 'Sometimes covering a move matters, but abandoning the plan because of one runner spends effort you may need later.'],
        ['Stay on your planned effort and check at your agreed point.', 'best', 'You decide from the plan and what you know about yourself today, not from one person’s start.'],
        ['Go a little faster than planned and re-check soon.', 'reasonable', 'A small, deliberate adjustment you can measure is different from a panicked chase.'],
      ], 'b'),
      node('b', 'Change one fact: it’s much hotter than expected. Does the early pace change?', [
        ['Yes: conditions are part of the decision, so a more careful start may fit.', 'best', 'Pacing decisions include the conditions, not only the clock.'],
        ['No: a plan is a plan.', 'more_info', 'A plan made for different conditions may need adjusting. Check it with your coach before the start.'],
      ]),
    ]),
    safety('Feeling dizzy, confused, sick or in pain during a hard effort isn’t a pacing decision: stop and tell someone.', 'checkin'),
    retrieve('What information matters before choosing an early pace?', 'The length and format of the whole task, the conditions, your recent training and how you feel today, and the plan you agreed with your coach.'),
    reflect('Where in your sport do you tend to spend effort too early, or too late?'),
    closing('A good pace is chosen, checked and adjusted. It isn’t copied from whoever starts fastest.'),
  ],
};

const PRACTICE_TRANSFER = {
  id: 'iq-practice-transfer', revision: 1, title: 'When a drill becomes a game', subcategory: 'tactics', minutes: 7,
  stage: 'compare', age: all, concepts: ['tactics.practice-transfer'],
  tags: ['practice', 'decisions', 'sport-iq'], related: ['feedback', 'iq-anticipation', 'reading'],
  blocks: [
    opening('A drill can look perfect and still not show up in a game. Often the missing piece isn’t your feet but what you were looking at.'),
    explain('What a drill leaves out', 'A cone drill is great for learning a movement: the route is known, nobody reacts, and you can focus on footwork. In a game, the same cut happens because you saw something: a defender leaning, a teammate making a run, a gap opening. If practice never asks you to look and decide, the decision part of the skill stays untrained.'),
    explain('Bringing the game back in', 'Coaches add the game back in many ways: a defender who reacts, a signal to respond to, small-sided games, a choice between two options. These don’t replace technical drills. They’re the next step, once the movement is steady. A useful question in any drill: what would I be looking at if this were a game?'),
    visual('drill-vs-game'),
    example('Two versions of the same drill', 'In a made-up example, a 15-year-old handball player practises a side-step around a cone. Her coach then replaces the cone with a teammate who shifts left or right at the last moment. The first version teaches the step; the second teaches when to use it. Her step looks a bit messier at first, because now she has to read before she moves.'),
    evidence('What research says about training the eyes', 'A meta-analysis of 27 randomised trials (669 athletes) found that visual training improved decision response time on tests, SMD 0.85, and sport-specific performance tests, SMD 0.49, with the second smaller and less certain. A separate meta-analysis of 12 studies found that video training that stops the clip before the outcome improved anticipation on video and field tests. Both used tests, not real competition, the trials were small, and long-term benefits are not known.',
      ['visual-training-decision-time', 'visual-training-sport-tests', 'occlusion-training-transfer'], { simple: 'Training what you look at can improve decisions on tests. Whether it carries into games is less certain.' }),
    visual('visual-training-interval'),
    scenario([
      node('a', 'Your cone drill looks sharp, but in games you keep stepping the wrong way. What’s the most useful next step?', [
        ['Do more cone reps until it’s automatic.', 'reasonable', 'Reps help the movement, but the problem seems to be the reading, which cones don’t train.'],
        ['Ask your coach for a version with a reacting defender or a signal.', 'best', 'You add the missing cue, so the decision gets practised too.'],
        ['Buy a reaction-light app and skip practice drills.', 'more_info', 'Screen and light drills test reaction, but they don’t replace practice with real opponents and your sport’s cues.'],
      ]),
    ]),
    retrieve('What cue is missing from a cone drill?', 'Something to react to: an opponent, a teammate or a signal. Without it, you practise the movement but not the decision of when and where to use it.'),
    reflect('Which drill in your practice could you make more game-like, and what cue would you add?'),
    closing('Practice transfers best when it asks the same questions the game asks.'),
  ],
};

const ANTICIPATION = {
  id: 'iq-anticipation', revision: 1, title: 'Anticipation isn’t guessing', subcategory: 'tactics', minutes: 7,
  stage: 'understand', age: all, concepts: ['tactics.anticipation-is-not-guessing', 'tactics.opponent-patterns'],
  tags: ['anticipation', 'reading', 'sport-iq'], related: ['reading', 'iq-practice-transfer', 'game-plan'],
  blocks: [
    opening('Some players seem to know where the ball is going before it’s hit. They aren’t reading minds; they’re reading cues, and they’re ready to be wrong.'),
    explain('Cues, not hunches', 'A guess picks an option and hopes. Anticipation uses what you can see: an opponent’s body position before a shot, where a passer is looking, the score and the clock, what this player did the last few times. You make a first read, get ready for it, and keep watching for anything that says otherwise.'),
    explain('Patterns and small samples', 'Opponents do repeat things: a favourite serve, a preferred side, a move under pressure. But a couple of examples is a small sample. One wide serve on a big point tells you little; several in a row under the same conditions tell you more. Hold a pattern lightly, and keep counting.'),
    visual('read-and-update'),
    example('A first read that changes', 'In a made-up example, a 17-year-old volleyball libero notices the opposing server went wide on the last few big points. She shades a step wide before the next big serve. The server tosses the ball differently and hits down the middle. Because she was watching the toss, not just her plan, she still gets there.'),
    evidence('What research says', 'A meta-analysis of 42 studies (388 effect sizes) found that more skilled athletes picked up cues more accurately and faster than less skilled ones, and looked at fewer places for longer. Those were comparisons between groups at one moment, so they show that reading cues goes with skill, not how to learn it. A separate meta-analysis of 12 training studies found that video training that stops before the outcome improved anticipation on transfer tests, though the studies were few.',
      ['experts-read-cues', 'occlusion-training-transfer'], { simple: 'Skilled players read cues better. Practising reading can help, but the evidence is still small.' }),
    scenario([
      node('a', 'In the first set, an opponent served wide twice on big points. It’s a big point again. What’s your read?', [
        ['They will serve wide, for sure. Commit early.', 'more_info', 'Two examples is a small sample. Committing before you see the toss turns a read into a guess.'],
        ['Lean slightly towards wide, but watch the toss and be ready to move.', 'best', 'A first read from a pattern, held lightly and updated by what you see.'],
        ['Ignore patterns: every serve is random.', 'reasonable', 'Staying neutral is safe, but it throws away information that may help.'],
      ], 'b'),
      node('b', 'By the third set, they served wide on every big point. Does that change how sure you are?', [
        ['Yes: more examples under the same conditions make the pattern more trustworthy.', 'best', 'You’re weighing how much evidence you have, not just the last point.'],
        ['No: patterns never matter.', 'more_info', 'Repeated behaviour under similar conditions is useful information.'],
      ]),
    ]),
    retrieve('What observation would change your first prediction?', 'Anything that contradicts it as it happens: a different toss, a body position, a new player, a change in score or clock.'),
    reflect('Which cue in your sport tells you most about what an opponent will do next?'),
    closing('A good read is a starting point. Watching for what proves it wrong is part of the skill.'),
  ],
};

const RULES = {
  id: 'iq-rules', revision: 1, title: 'Rules you can check', subcategory: 'tactics', minutes: 5,
  stage: 'apply', age: all, concepts: ['tactics.rules-and-fair-play'],
  tags: ['rules', 'fair-play', 'sport-iq'], related: ['positioning', 'game-plan'],
  evidenceNotApplicable: 'About where to find your sport’s current rules and how to treat officials and opponents; no study claims are made.',
  blocks: [
    opening('Knowing the rules well is part of playing well. Knowing where to check them is part of knowing them.'),
    explain('Rules change, and so does where you play', 'Governing bodies update their rules, sometimes every season. Youth leagues, schools and age groups often have their own changes: different equipment, contact limits, game lengths or substitution rules. A clip from a professional league may show a rule that doesn’t apply to you at all.'),
    explain('Where to check', 'For a disputed rule, look at the current official rulebook from your sport’s governing body, then your competition’s own rules for your league or age group. Ask your coach, or an official when there’s a proper moment. Social media and forums are a starting point for questions, not a source of answers.'),
    visual('rule-check'),
    explain('Fair play and safe conduct', 'Many rules about contact, equipment and play near the boundaries exist to protect players. Using the rules well means knowing them, not looking for ways to hurt someone within them. On the day, the official’s call stands: respond calmly, play on, and raise questions afterwards through your coach.'),
    example('A clip from a pro game', 'In a made-up example, a 14-year-old hockey player sees a clip where a pro player uses a body check and tries it in his league game. He gets a penalty: his age group doesn’t allow body checking. Afterwards he finds his league’s rules on the association’s website and reads the section with his coach.'),
    scenario([
      node('a', 'A teammate insists a move is legal because they saw it in a professional game. How do you check?', [
        ['Look at the current rules from the governing body and your league, or ask the coach.', 'best', 'Official, current and for your level: that’s where the answer is.'],
        ['Trust the clip: if pros do it, it’s legal.', 'more_info', 'Pro leagues often have different rules from youth and school competitions, and pros get penalised too.'],
        ['Search a forum and go with the most popular answer.', 'more_info', 'A forum can tell you what to look up, but popular answers can be old or from a different competition.'],
      ], 'b'),
      node('b', 'In a game, the official gives a call you’re sure is wrong. What now?', [
        ['Argue until they change it.', 'unsafe', 'Arguing risks a penalty and pulls your focus away from the next play; it rarely changes the call.'],
        ['Accept it, refocus on the next play, and ask your coach about it later.', 'best', 'You keep playing, and the question still gets answered the right way.'],
      ]),
    ]),
    retrieve('Where would you verify a disputed rule?', 'In the current official rulebook from your sport’s governing body and your own league or age-group rules, or by asking your coach or an official.'),
    reflect('Is there a rule in your sport you’re not completely sure about?'),
    closing('Knowing the rules protects you, your teammates and the game you play.'),
  ],
};

const GAME_PLAN = {
  id: 'game-plan', revision: 2, replaces: 'game-plan', title: 'Having a game plan', subcategory: 'tactics', minutes: 6,
  stage: 'transfer', age: all, concepts: ['tactics.a-sport-specific-review', 'tactics.what-your-sport-asks'],
  tags: ['game-plan', 'review', 'sport-iq'], related: ['iq-decide-first', 'iq-anticipation', 'reading'],
  changeSummary: 'Keeps before, during and after and the short focus list; adds what your position asks beyond the sport’s name, the link to your sport guide, and one question to test with your coach.',
  evidenceNotApplicable: IQ_NOTE,
  blocks: [
    opening('A plan you can’t remember under pressure isn’t much of a plan. A short one, built around what your role asks, travels with you onto the field.'),
    explain('What your sport asks, and what your position asks', 'The sport’s name says a lot but not everything. A basketball centre and a point guard play the same game with different jobs: different movements, different decisions, different things to look at. Your sport guide in Campus describes your sport’s demands; your coach tells you what your role asks in your team.'),
    explain('Before, during, after', 'Before: know your role, the team’s plan and one or two personal focus points, short enough to remember when you’re tired. During: use breaks, timeouts, changes of ends or halftime to check whether the plan is working and what the opponent is doing differently. After: review decisions, not just results. A good decision that failed is still a good decision.'),
    visual('game-plan-cards'),
    example('One question to test', 'In a made-up example, a 16-year-old tennis player writes two focus points before each match: deep returns, and breathing between points. After a loss, she reads her sport guide and picks one question for her coach: “On their second serve, should I step in or stay back?” They test it in practice the next week rather than guessing in the next match.'),
    rule('Where ATHLE fits', 'Your sport guide and Campus can help you think about your sport. Your coach and your team’s plan decide the tactics. ATHLE’s training plan works around your games and practices; it doesn’t set tactics.'),
    scenario([
      node('a', 'Before a big game you’ve written eight things to remember. What’s a better approach?', [
        ['Keep all eight: more preparation is better.', 'more_info', 'Under pressure most of the list disappears. Fewer points you can actually use beat many you forget.'],
        ['Pick one or two that fit your role today.', 'best', 'Short, role-specific focus points are the ones that survive the first minutes.'],
      ], 'b'),
      node('b', 'After the game you want to improve. What do you take to your coach?', [
        ['“We lost, what should I change?”', 'reasonable', 'A start, but it’s about the result, not a decision you can test.'],
        ['One specific situation and the decision you made, plus a question to try in practice.', 'best', 'A clear question can be tested in the real environment, with your coach’s eyes on it.'],
      ]),
    ]),
    retrieve('Which demand comes from your position rather than the sport’s name alone?', 'The specific movements, decisions and cues your role asks for, which can differ a lot between positions in the same sport.'),
    reflect('What one question would you like your coach to help you test in practice?'),
    closing('A plan is short, fits your role, and gets better every time you review it honestly.'),
  ],
};


const READING = {
  id: 'reading', revision: 2, replaces: 'reading', title: 'Scan before the action', subcategory: 'tactics', minutes: 7,
  stage: 'apply', age: all, concepts: ['tactics.scan-before-the-action'],
  tags: ['scanning', 'reading', 'sport-iq'], related: ['iq-anticipation', 'positioning', 'iq-practice-transfer'],
  changeSummary: 'Keeps scanning before the ball arrives and reading what opponents repeat. Moves “read the hips” and opponent patterns to the anticipation lesson; adds a still scene to practise noticing, what to look for, and what the scanning research found with its limits.',
  blocks: [
    opening('The best decisions often happen before the ball arrives. A quick look a second earlier can change what you do with your first touch.'),
    explain('What scanning is', 'Scanning means briefly looking away from the ball to see what’s around you before you get it: where opponents are, who is free, where the space is. In a team game it is often a quick turn of the head, over the shoulder and back. Racket, combat and individual sports have their own version: a glance at the opponent’s position, the court, the lane or the clock before the next action.'),
    explain('What to look for', 'You can’t see everything, so look for what answers the next question. Where is the nearest pressure coming from? Who could I give it to? Where is the space? And what is the score and the clock telling me? Looking at the same thing every time isn’t scanning; looking for the answer you’ll need is.'),
    visual('scan-scene'),
    example('Reading a still', 'An illustrative scene. A teammate is about to pass to you. Behind you on your left, out of your view, an opponent is closing in; on your right, a teammate is free, with space ahead of him. If you look only at the ball, the first thing you learn about the opponent is the tackle. With one look over your left shoulder first, you might take your first touch to the right, away from the pressure and towards the space.'),
    evidence('What the scanning research found', 'Across a season, a study filmed 27 professional footballers at one English Premier League club in 21 matches, 9,574 ball possessions. Players who scanned more before getting the ball completed passes slightly more often, after accounting for the player and the difficulty of the pass: a small but positive role. Central midfielders and central defenders scanned most, forwards least, and everyone scanned less under tight pressure. These were adult professionals in one sport, and it shows an association, not that a scanning drill will change your passing.',
      ['scanning-pass-completion', 'scanning-differs-by-position'], { simple: 'Elite players who looked around more before the ball completed passes a little more often.' }),
    evidence('Reading cues goes with skill', 'A meta-analysis of 42 studies found that more skilled athletes picked up the cues in a scene more accurately and faster than less skilled ones, and looked at fewer places for longer. It compared groups at one moment, so it shows that reading goes with skill, not how it is learned.',
      ['experts-read-cues'], { simple: 'Skilled players read a scene better and look at fewer, more useful places.' }),
    scenario([
      node('a', 'Look at the scene. The pass is on its way. What would you most want to know before it arrives?', [
        ['Where the nearest pressure is coming from, and where the space and the free teammate are.', 'best', 'That decides your first touch before the ball gets there.'],
        ['Nothing: just watch the ball closely.', 'more_info', 'Watching the ball in helps the touch, but then the first news about the opponent is the tackle.'],
        ['The score.', 'reasonable', 'The game situation matters, but right now the nearest pressure matters more.'],
      ], 'b'),
      node('b', 'An opponent is tight on you all game and you can’t look around without losing the ball. What helps?', [
        ['Look earlier, before the pass is played, and use quick glances.', 'best', 'Under tight pressure there is less time, so scanning has to happen sooner.'],
        ['Stop scanning: it doesn’t work under pressure.', 'more_info', 'Even elite players scan less under pressure, but an earlier look still gives you information.'],
      ]),
    ]),
    retrieve('What would you want to know before receiving the ball?', 'Where the nearest pressure is, who is free, where the space is, and what the game situation asks for, so your first touch already has a plan.', 'Looking at the ball the whole time is the safest way to play.'),
    reflect('In your sport, what is the one thing you most want to see before the next action?'),
    closing('Look before you need to. The answer you find a second earlier is the one you have time to use.'),
  ],
};

const POSITIONING = {
  id: 'positioning', revision: 2, replaces: 'positioning', title: 'Your position and your role', subcategory: 'tactics', minutes: 6,
  stage: 'compare', age: all, concepts: ['tactics.position-and-role'],
  tags: ['positioning', 'roles', 'sport-iq'], related: ['reading', 'game-plan', 'iq-attack-defend'],
  changeSummary: 'Keeps angles and being where you can see the play, and making the simple choice under pressure. Separates general sport principles from your position’s job and your team’s instructions; moves the rules part to “Rules you can check”.',
  blocks: [
    opening('Two players can make opposite choices in the same moment and both be right. Often the difference is the job each one has.'),
    explain('Sport principles', 'Some ideas hold in most teams of a sport: make the field big when you have the ball and small when you don’t, keep a safe option, stand where you can see both the play and your opponent. These general principles are a good starting point, and they are what most coaching videos teach.'),
    explain('Your position’s job', 'Each position adds its own job on top. A central defender protects the space behind; a winger stretches the field; a setter or point guard organises; a goalkeeper sees the whole game in front. So the right choice can differ across positions: the same loose ball might be one player’s to attack and another player’s to cover. Your role also changes what you look at first.'),
    explain('Your team’s instructions', 'Then there is your team, today. A coach may ask you to press high against one opponent and stay compact against another, or give your position a job you haven’t seen elsewhere. Those instructions come first. When they seem to clash with a general principle, it’s a good question for your coach after the game, not a reason to play your own plan.'),
    visual('role-layers'),
    evidence('Roles change what players do', 'A study of 27 professional footballers at one Premier League club found that central midfielders and central defenders looked around before getting the ball most often, forwards least, and everyone less under tight pressure. It describes what elite adult players did in one sport, not what is right for your position, but it shows how much the role shapes behaviour.',
      ['scanning-differs-by-position'], { simple: 'Players in different positions looked around in different amounts.' }),
    example('A steal or the easy pass', 'A made-up example. Marcus, 17, a basketball guard, kept going for risky steals because highlight clips made them look like the right play. His coach explained that in their team defence his job was to cut off the easy pass to the wing, while the centre protected the rim. Once he played that job, his team gave up fewer open shots, even though he made fewer highlight steals.'),
    scenario([
      node('a', 'A loose ball bounces between you and a teammate who plays a different position. Who goes?', [
        ['Whoever the team’s rules give it to; the other covers the space behind.', 'best', 'Two roles, one ball: one attacks it, one covers, as agreed.'],
        ['Both go hard: effort wins loose balls.', 'more_info', 'Two players on one ball leaves space open behind them.'],
        ['Whoever is closer, always.', 'reasonable', 'A common default, but your team may have a different rule for your positions.'],
      ], 'b'),
      node('b', 'A coaching video says your position should push up, but your coach told you to stay back today. What do you do?', [
        ['Follow your coach’s instruction and ask about the difference after the game.', 'best', 'Team instructions fit today’s opponent and plan; the question still gets answered.'],
        ['Follow the video: it comes from a pro team.', 'more_info', 'A general principle from another team doesn’t know your team’s plan or today’s opponent.'],
      ]),
    ]),
    retrieve('Why can the right choice differ across positions?', 'Each position has its own job and looks at different things first, and the team’s instructions assign who does what, so the same moment can ask different actions of different players.', 'There is one right play for everyone on the field.'),
    reflect('What is your position’s main job in your team, in one sentence? If you aren’t sure, ask your coach.'),
    closing('Know the principles, know your job, follow your team’s plan. Good positioning is all three working together.'),
  ],
};

export default { sources, claims, visuals, lessons: [ATTACK_DEFEND, PACING, PRACTICE_TRANSFER, ANTICIPATION, RULES, GAME_PLAN, READING, POSITIONING] };
