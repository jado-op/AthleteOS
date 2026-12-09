/**
 * Campus expansion batch: nutrition. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: E100–E139 (batches/README.md).
 *
 * Every source below was checked on 9 December 2026 against its own abstract, full
 * text or official page (the url in the record). No meal plans, amounts or targets:
 * the lessons teach questions, never intake.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const all = { minAge: 13 };
const NO_PERSONAL = 'no_personal_prediction';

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
  source('E100', {
    authors: 'Casa et al.', year: 2015, title: 'National Athletic Trainers’ Association Position Statement: Exertional Heat Illnesses',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC4639891/', pmid: '26381473', doi: '10.4085/1062-6050-50.9.07',
    kind: 'guidance', design: 'Professional position statement with graded recommendations',
    population: 'Athletes and the athletic trainers and medical staff who look after them.',
    finding: 'Exertional heat stroke remains one of the leading causes of sudden death during sport. Its two main diagnostic criteria are central nervous system dysfunction (such as confusion or collapse) and a very high core temperature. Cold-water immersion is the most effective cooling; patients should be cooled first and transported second; staff should practise an emergency action plan for each site.',
    limitation: 'Written for trained medical staff; a lesson can’t teach anyone to diagnose or treat heat stroke.',
  }),
  source('E101', {
    authors: 'Pacenta et al.', year: 2024, title: 'Prevalence of and Contributors to Food Insecurity among College Athletes: A Scoping Review',
    url: 'https://pubmed.ncbi.nlm.nih.gov/38732593/', pmid: '38732593', doi: '10.3390/nu16091346',
    kind: 'review', design: 'Scoping review of peer-reviewed and grey literature',
    population: 'College athletes in the United States.',
    studyCount: 18, studyCountMissing: null, participantCount: null, participantCountMissing: 'not_reported',
    countScope: '18 articles; participant total not given in the abstract',
    finding: 'Food insecurity prevalence ranged from 9.9 % to 65 % across studies; the main contributors were limited money, time management, meal plans and housing location or amenities.',
    limitation: 'US college athletes, different surveys and schools; the range describes those studies, not any athlete or any other country.',
  }),
  source('E102', {
    authors: 'Golden, Schneider, Wood; American Academy of Pediatrics', year: 2016, title: 'Preventing Obesity and Eating Disorders in Adolescents',
    url: 'https://pubmed.ncbi.nlm.nih.gov/27550979/', pmid: '27550979', doi: '10.1542/peds.2016-1649',
    kind: 'guidance', design: 'Clinical report',
    population: 'Adolescents, for paediatricians.',
    finding: 'Some teenagers who try to lose weight may develop an eating disorder; the focus should be on a healthy lifestyle rather than on weight.',
    limitation: 'Written for doctors, not about sport specifically; checked at abstract level.',
  }),
  source('E103', {
    authors: 'Neumark-Sztainer', year: 2009, title: 'Preventing obesity and eating disorders in adolescents: what can health care providers do?',
    url: 'https://pubmed.ncbi.nlm.nih.gov/19237105/', pmid: '19237105', doi: '10.1016/j.jadohealth.2008.11.005',
    kind: 'review', design: 'Research-based recommendations, drawn mainly from a large population study (Project EAT)',
    population: 'Adolescents and their families.',
    finding: 'Recommendations include discouraging unhealthy dieting, promoting a positive body image, and encouraging families to talk less about weight.',
    limitation: 'Recommendations for health care providers from mostly observational research, not a trial of what athletes should say.',
  }),
  source('E104', {
    authors: 'Burke LM, Hawley JA, Wong SH, Jeukendrup AE', year: 2011, title: 'Carbohydrates for training and competition',
    url: 'https://pubmed.ncbi.nlm.nih.gov/21660838/', pmid: '21660838', doi: '10.1080/02640414.2011.585473',
    kind: 'review', design: 'Narrative review with practical recommendations',
    population: 'Athletes in training and competition; teenagers are not singled out.',
    finding: 'Carbohydrate intake is judged by whether total daily intake and its timing around exercise keep enough carbohydrate available for the muscles and brain. Availability is raised by eating carbohydrate in the hours or days before a session, during exercise, and when refuelling between sessions; this matters most in competition and high-intensity training. Intake during exercise should be scaled to the event: in sustained high-intensity sport lasting about an hour, small amounts (even a mouth rinse) helped performance. In real life athletes train with varying carbohydrate availability.',
    limitation: 'Written about athletes in general for practitioners who set individual plans; the app takes no amounts from it.',
  }),
  source('E105', {
    authors: 'de Oliveira EP, Burini RC, Jeukendrup A', year: 2014, title: 'Gastrointestinal complaints during exercise: prevalence, etiology, and nutritional recommendations',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24791919/', pmid: '24791919', doi: '10.1007/s40279-014-0153-2',
    kind: 'review', design: 'Narrative review',
    population: 'Athletes, especially endurance athletes.',
    studyCount: null, studyCountMissing: 'not_reported',
    participantCount: null, participantCountMissing: 'not_reported',
    finding: 'Studies suggest that 30–50 % of athletes experience gastrointestinal complaints during exercise; most are mild and of no risk to health, though a few can be serious. Nutritional training and appropriate nutrition choices can reduce the risk of discomfort; evidence for special interventions is still lacking.',
    limitation: 'A narrative review centred on endurance exercise; the range is a general estimate across studies, not any one sport or athlete.',
  }),
  source('E106', {
    authors: 'Schoenfeld BJ, Aragon AA, Krieger JW', year: 2013, title: 'The effect of protein timing on muscle strength and hypertrophy: a meta-analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/24299050/', pmid: '24299050', doi: '10.1186/1550-2783-10-53',
    kind: 'meta_analysis', design: 'Multi-level meta-regression of randomised controlled trials',
    population: 'People in randomised resistance-training trials; ages and training backgrounds are not given in the abstract.',
    studyCount: null, studyCountMissing: 'not_reported',
    participantCount: null, participantCountMissing: 'not_reported',
    countScope: 'strength analysis 20 studies with 478 subjects; muscle-size analysis 23 studies with 525 subjects; the total of distinct studies and people is not given',
    finding: 'A simple pooled analysis showed a small to moderate effect of protein timing on muscle size and none on strength. In the full model controlling for covariates, no significant differences remained for strength or muscle size; total protein intake was the strongest predictor of the muscle-size effect. Adequate protein combined with resistance exercise was the key factor, not timing around the session.',
    limitation: 'Trials of different lengths and designs, not in teenagers specifically; it says nothing about refuelling carbohydrate between sessions close together.',
  }),
  source('E107', {
    authors: 'American College of Sports Medicine; Sawka MN, Burke LM, Eichner ER, Maughan RJ, Montain SJ, Stachenfeld NS', year: 2007,
    title: 'American College of Sports Medicine position stand. Exercise and fluid replacement',
    url: 'https://pubmed.ncbi.nlm.nih.gov/17277604/', pmid: '17277604', doi: '10.1249/mss.0b013e31802ca597',
    kind: 'guidance', design: 'Position stand',
    population: 'People doing physical activity, including athletes.',
    finding: 'Start activity well hydrated: when needed, drink in addition to normal meals and fluids at least several hours before. During exercise the goal is to prevent excessive dehydration (more than 2 % of body weight lost as water) and excessive changes in electrolytes. Because sweat rates and sweat electrolyte content vary considerably between individuals, customised fluid replacement programmes are recommended. After exercise the goal is to replace any deficit; how soon rehydration is needed and how big the deficit is decide how fast.',
    limitation: 'Written for practitioners and mostly adult research; the app sets no fluid amounts from it.',
  }),
  source('E108', {
    authors: 'Arnaoutis G, Kavouras SA, Kotsis YP, Tsekouras YE, Makrillos M, Bardis CN', year: 2013,
    title: 'Ad libitum fluid intake does not prevent dehydration in suboptimally hydrated young soccer players during a training session of a summer camp',
    url: 'https://pubmed.ncbi.nlm.nih.gov/23166200/', pmid: '23166200', doi: '10.1123/ijsnem.23.3.245',
    kind: 'observational', design: 'Observational field study at a summer sports camp',
    population: '107 young male soccer players aged 11–16 at a summer camp in warm weather (mean 27.2 °C); 72 were followed over two more sessions.',
    participantCount: 107, participantCountMissing: null, countScope: 'players whose hydration was checked before practice',
    finding: '95 of 107 players were hypohydrated by urine specific gravity before practice. Although water was freely available, most players who started behind lost further body water during training (54 of 66 on one day, 47 of 63 on another).',
    limitation: 'One camp, boys only, warm weather, urine-based markers; it shows what happened there, not on every team.',
  }),
  source('E109', {
    authors: 'Hew-Butler T, Loi V, Pani A, Rosner MH', year: 2017, title: 'Exercise-Associated Hyponatremia: 2017 Update',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5334560/', pmid: '28316971', doi: '10.3389/fmed.2017.00021',
    kind: 'review', design: 'Narrative review',
    population: 'Athletes and active people; cases come from endurance events and a widening range of activities, including high school football practice.',
    finding: 'Overdrinking beyond thirst and non-osmotic vasopressin release are the most common causes of exercise-associated hyponatremia (dangerously low blood sodium), which has caused deaths, including in high school football players after practice. The authors recommend drinking according to thirst as the most individualised strategy before, during and immediately after exercise.',
    limitation: 'A narrative review; its thirst advice is framed for temperate conditions and is not a trial in teenagers.',
  }),
  source('E110', {
    authors: 'World Health Organization', year: 2026, title: 'Healthy diet (fact sheet)',
    url: 'https://www.who.int/news-room/fact-sheets/detail/healthy-diet',
    kind: 'guidance', design: 'Public health fact sheet',
    population: 'The general population, not athletes specifically.',
    finding: 'Adequacy, balance, moderation and diversity are the core principles of any healthy diet; its exact make-up varies with individual characteristics, cultural context, locally available foods and dietary customs. Unsaturated fat (in fish, avocado, nuts and plant oils such as sunflower, soybean, canola and olive) is preferable to saturated fat.',
    limitation: 'General public-health guidance, not sports nutrition; the app takes no amounts from it.',
  }),
];

const claims = [
  claim('heat-stroke-serious', {
    sourceIDs: ['E100'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Exertional heat stroke is one of the leading causes of sudden death during sport.',
    population: 'Athletes.', limitations: ['Says how serious it is, not how often it happens'],
    forbiddenInterpretations: ['no_prevalence', NO_PERSONAL],
  }),
  claim('heat-stroke-signs-and-care', {
    sourceIDs: ['E100'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Confusion or collapse during exercise in the heat can be exertional heat stroke; trained staff cool the athlete first and transport second, following a practised emergency plan.',
    population: 'Athletes and the staff caring for them.', limitations: ['Diagnosis and cooling are for trained staff, not a lesson'],
  }),
  claim('food-insecurity-college', {
    sourceIDs: ['E101'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Studies of US college athletes found food insecurity in a wide range of groups; money, time, meal plans and housing were the main reasons.',
    population: 'US college athletes in 18 articles.', limitations: ['Different surveys and schools', 'Describes those groups, not any one athlete'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('lifestyle-not-weight', {
    sourceIDs: ['E102'], evidenceClass: 'guidance', ...QUAL,
    statement: 'For teenagers, paediatric guidance says to focus on a healthy lifestyle rather than on weight, because trying to lose weight can lead some teenagers into an eating disorder.',
    population: 'Adolescents.', limitations: ['Written for doctors, not sport-specific'],
  }),
  claim('less-weight-talk', {
    sourceIDs: ['E103'], evidenceClass: 'guidance', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Recommendations for adolescents include discouraging unhealthy dieting, promoting a positive body image and talking less about weight.',
    population: 'Adolescents and their families.', limitations: ['Based mostly on observational research'],
  }),
  claim('carb-availability', {
    sourceIDs: ['E104'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Whether carbohydrate fuel runs short depends on how much and when an athlete eats around exercise; eating it in the hours before, during long events and when refuelling between sessions matters most for competition and high-intensity training.',
    population: 'Athletes in training and competition.', limitations: ['For practitioners setting individual plans', 'No amounts come from it in the app'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('carb-scaled-to-event', {
    sourceIDs: ['E104'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Carbohydrate during exercise should be scaled to the event; in sustained high-intensity sport lasting about an hour, even small amounts helped performance.',
    population: 'Athletes in training and competition.', limitations: ['Depends on the event and the athlete'],
    forbiddenInterpretations: ['no_youth_dose', NO_PERSONAL],
  }),
  claim('gi-common', {
    sourceIDs: ['E105'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Studies suggest that 30–50 % of athletes have stomach or gut complaints during exercise, especially in endurance sport; most are mild.',
    population: 'Athletes, especially endurance athletes.', limitations: ['A general range across studies', 'Not a prediction for any athlete'],
    forbiddenInterpretations: [NO_PERSONAL],
  }),
  claim('gi-practice-in-training', {
    sourceIDs: ['E105'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'Practising nutrition in training and choosing food well can reduce the risk of stomach discomfort during exercise; evidence for special interventions is still lacking.',
    population: 'Athletes, especially endurance athletes.', limitations: ['Narrative review', 'Centred on endurance exercise'],
  }),
  claim('protein-timing', {
    sourceIDs: ['E106'], evidenceClass: 'empirical', ...QUAL, editorialStatus: 'context_limited',
    statement: 'In a meta-regression of randomised resistance-training trials (muscle-size analysis 23 studies, 525 subjects), protein timing made no clear difference to strength or muscle size once total protein and other covariates were accounted for; adequate total protein with resistance exercise was the key factor.',
    population: 'People in randomised resistance-training trials.', limitations: ['Not teenagers specifically', 'Says nothing about refuelling between sessions close together'],
    forbiddenInterpretations: [NO_PERSONAL, 'no_youth_dose'],
  }),
  claim('fluid-needs-vary', {
    sourceIDs: ['E107'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Sweat rates and sweat electrolyte content vary considerably between individuals, so customised fluid plans are recommended instead of one amount for everyone.',
    population: 'People doing physical activity, including athletes.', limitations: ['Written for practitioners', 'The app sets no amounts'],
  }),
  claim('fluid-start-hydrated', {
    sourceIDs: ['E107'], evidenceClass: 'guidance', ...QUAL,
    statement: 'The aim is to start activity well hydrated, with normal meals and drinks and, when needed, extra drinks at least several hours before; after exercise, any deficit is replaced, faster when the next session is soon.',
    population: 'People doing physical activity, including athletes.', limitations: ['Mostly adult research'],
  }),
  claim('young-players-start-behind', {
    sourceIDs: ['E108'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'At a summer camp in warm weather, 95 of 107 young male soccer players aged 11–16 were under-hydrated before practice, and drinking freely during practice did not stop most of those who started behind from losing more.',
    population: 'Young male soccer players aged 11–16 at one summer camp.',
    effect: { type: 'count', numerator: 95, denominator: 107, denominatorScope: 'young male soccer players checked before practice' },
    limitations: ['One camp, boys only', 'Urine-based markers', 'Warm conditions'],
    forbiddenInterpretations: ['no_prevalence', NO_PERSONAL],
  }),
  claim('overdrinking-risk', {
    sourceIDs: ['E109'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Drinking well beyond thirst is one of the most common causes of exercise-associated hyponatremia, a dangerous drop in blood sodium that has caused deaths, including after high school football practice; the authors recommend drinking according to thirst.',
    population: 'Athletes and active people.', limitations: ['Narrative review', 'Thirst advice framed for temperate conditions'],
  }),
  claim('diet-variety', {
    sourceIDs: ['E110'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Adequacy, balance, moderation and diversity are the core of a healthy diet, and its exact make-up varies with the person, cultural context, locally available foods and dietary customs.',
    population: 'The general population.', limitations: ['Not sports-specific'],
  }),
  claim('unsaturated-fat', {
    sourceIDs: ['E110'], evidenceClass: 'guidance', ...QUAL,
    statement: 'Unsaturated fat, as in fish, avocado, nuts and plant oils such as olive or sunflower oil, is preferable to saturated fat.',
    population: 'The general population.', limitations: ['Not sports-specific', 'A preference within a varied diet, not a reason to remove fat'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.heat-help', evidenceClass: 'concept', chartType: 'flow',
    title: 'Unwell in the heat',
    caption: 'A teaching model, not a symptom checker: when in doubt, treat it as an emergency.',
    altText: 'Someone feels unwell during exercise in the heat. If they are confused, collapse or act strangely: emergency help now and tell the athletic trainer or coach. Otherwise: stop, get to shade, and tell an adult.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Unwell during exercise in the heat' }, { title: 'Confused, collapsed or acting strangely?' }],
    branches: [
      { label: 'Yes, or not sure', title: 'Emergency help now · tell the athletic trainer or coach', safety: true },
      { label: 'No', title: 'Stop · shade · tell an adult · don’t carry on alone' },
    ],
  },
  {
    id: 'athle.visual.event-day-questions', evidenceClass: 'concept', chartType: 'columns',
    title: 'A long event day: questions first',
    caption: 'A planning example, a teaching model: questions to ask, not a menu.',
    altText: 'Three columns. Ask before: is there food on site, how long between events, where can food stay cool. Pack: familiar food you’ve had before training, water bottle, something for allergies. On the day: eat what you know, refill, tell someone if you feel unwell.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Ask before', items: ['Is there food on site?', 'How long between events?', 'Where can food stay cool?', 'How do we get there and back?'] },
      { title: 'Pack', items: ['Familiar food you’ve had before training', 'A water bottle', 'Anything an allergy needs'] },
      { title: 'On the day', items: ['Eat what you know', 'Refill when you can', 'Tell someone if you feel unwell'] },
    ],
  },
  {
    id: 'athle.visual.food-access-questions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Fitting fuel to real life',
    caption: 'An example of useful questions, a teaching model: no menus, amounts or rules.',
    altText: 'Four columns of questions. School: when is there a chance to eat between classes and practice. Travel: what will be available on the way. Faith and culture: what does my practice ask of me, and who can help me plan training around it. Budget: what affordable familiar foods do I already have.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'School', items: ['When can I eat between class and practice?', 'Can I keep a snack in my bag or locker?'] },
      { title: 'Travel', items: ['What will be on the way?', 'What can I bring that keeps?'] },
      { title: 'Faith and culture', items: ['What does my practice ask of me?', 'Who can help me plan training around it?'] },
      { title: 'Budget', items: ['Which affordable foods do I already know?', 'Who at school or in the club could help?'] },
    ],
  },
  {
    id: 'athle.visual.body-comment-reply', evidenceClass: 'concept', chartType: 'flow',
    title: 'When someone comments on your body',
    caption: 'A teaching model with example steps, not a script you must follow.',
    altText: 'A comment about weight or shape. Step one: you don’t have to agree or change anything now. Step two: ask what it’s based on and who assessed it. Step three: bring in a trusted adult, doctor or sports dietitian. If food or your body already feels stressful: talk to someone you trust soon.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'A comment about weight or shape' },
      { title: 'You don’t have to agree now' },
      { title: 'Ask what it’s based on' },
      { title: 'Bring in a qualified person' },
    ],
    branches: [
      { label: 'Food or your body already feels stressful', title: 'Talk to someone you trust soon', safety: true },
    ],
  },
  {
    id: 'athle.visual.carb-context', evidenceClass: 'concept', chartType: 'columns',
    title: 'Same athlete, different fuel days',
    caption: 'A teaching model: context to think about, not amounts.',
    altText: 'Two columns. Days that draw more fuel: a long tournament day, two sessions in one day, hard conditioning or a long run. Days that draw less: a short technical practice, a rest day, easy mobility. Below both: the questions are how long, how hard, how soon the next effort, and when can I eat.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Draws more fuel', items: ['A long tournament day', 'Two sessions in one day', 'Hard conditioning or a long run'] },
      { title: 'Draws less', items: ['A short technical practice', 'A rest day', 'Easy mobility'] },
      { title: 'Questions either way', items: ['How long and how hard?', 'How soon is the next effort?', 'When can I eat?'] },
    ],
  },
  {
    id: 'athle.visual.pre-practice-questions', evidenceClass: 'concept', chartType: 'columns',
    title: 'Before practice: four questions',
    caption: 'An example of useful questions, a teaching model: no menu and no fixed times.',
    altText: 'Four columns. Timing: how long since I last ate. Comfort: what sits well when I run and jump. Access: what can I get between class and practice. Familiarity: have I had this before training.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Timing', items: ['How long since I last ate?'] },
      { title: 'Comfort', items: ['What sits well when I run, jump or get hit?'] },
      { title: 'Access', items: ['What can I get between class and practice?'] },
      { title: 'Familiar', items: ['Have I had this before training?'] },
    ],
  },
  {
    id: 'athle.visual.recovery-flow', evidenceClass: 'concept', chartType: 'flow',
    title: 'After practice: how soon matters',
    caption: 'A teaching model, not a deadline: the next session decides how soon food and drink matter.',
    altText: 'Practice ends. Is the next hard session soon, like a second game today or an early session tomorrow? If yes: eat and drink something familiar sooner, and plan it. If no: your next normal meal, drinks and a night’s sleep do the job.',
    sourceIDs: [], claimIDs: [],
    steps: [{ title: 'Practice ends' }, { title: 'Is the next hard session soon?' }],
    branches: [
      { label: 'Yes', title: 'Eat and drink something familiar sooner · plan it ahead' },
      { label: 'No', title: 'Your next normal meal, drinks and sleep do the job' },
    ],
  },
  {
    id: 'athle.visual.hydration-context', evidenceClass: 'concept', chartType: 'columns',
    title: 'Why two athletes drink differently',
    caption: 'A teaching model: what changes the need, and signs to use loosely. No counter, no quota.',
    altText: 'Three columns. Raises the need: heat and humidity, sun, heavy kit or pads, long or hard sessions, heavy or salty sweat. Rough signs: thirst, pale or dark urine, headaches or dizziness after hot sessions. Ask for help: dizziness that keeps coming back, or anyone confused or collapsing in the heat is an emergency.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Raises the need', items: ['Heat and humidity', 'Sun and heavy kit or pads', 'Long or hard sessions', 'Heavy or salty sweat'] },
      { title: 'Rough signs', items: ['Thirst', 'Pale or dark urine', 'Headaches or dizziness after hot sessions'] },
      { title: 'Ask for help', items: ['Dizziness that keeps coming back', 'Confused or collapsed in the heat: emergency'] },
    ],
  },
];

export const NU_HEAT_HELP = {
  id: 'nu-heat-help', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Unwell in the heat: help first, questions later', subcategory: 'nutrition', minutes: 5, stage: 'apply', age: all,
  concepts: ['nutrition.heat-and-help'], safetyTags: ['nutrition', 'emergency'],
  tags: ['heat', 'hydration', 'emergency'], related: ['hydration', 'nu-electrolytes', 'nu-hydration-check'],
  blocks: [
    opening('Drinking enough matters on hot days. But when someone becomes confused or collapses while training in the heat, the question is no longer how much they drank. It is how fast they get help.'),
    explain('Why heat is different from thirst', 'Working hard in the heat makes the body produce heat faster than it can lose it, especially in humid weather, heavy kit or the first hot days of a season. Most of the time that means feeling tired, hot and thirsty, and it gets better with rest, shade and a drink. Sometimes the body’s temperature keeps rising, and then it affects the brain. That is when it becomes an emergency, and nobody should be quizzed about their water bottle first.'),
    evidence('How serious it can be', 'Exertional heat stroke is one of the leading causes of sudden death during sport. Its key warning signs include problems with how the brain is working, such as confusion or collapse. Trained staff treat it by cooling the athlete first, before transport, and they follow an emergency plan practised for that place.',
      ['heat-stroke-serious', 'heat-stroke-signs-and-care'], { cls: 'guidance', simple: 'Confusion or collapse in the heat is an emergency. Fast cooling by trained people saves lives.' }),
    visual('heat-help'),
    explain('Signs that mean get help now', 'Confusion, slurred or strange speech, acting out of character, stumbling, collapsing, or not responding normally. You don’t have to be sure what it is. If you notice any of these, stop the activity for them, call the athletic trainer, coach or emergency number, and stay with them. Being wrong about an emergency is far better than waiting.'),
    safety('If someone is confused, collapses or isn’t responding normally while exercising in the heat, call your local emergency number and get the athletic trainer or coach now. Stay with them.', 'emergency'),
    example('A made-up practice', 'It is the first hot week of preseason. Sam, 15, starts answering questions strangely and drifts away from the drill. A teammate says “just drink some water”. Another tells the coach straight away. The coach stops Sam, calls the athletic trainer, and follows the team’s plan. The water bottle can wait.'),
    explain('Before the hot days', 'The useful questions come earlier and are for the whole team: Is there shade and water at every session? Who is responsible for first aid today? Is there an emergency plan for this place, and does everyone know who to call? Is the first hot week planned more gently? You can ask these questions even if you are the youngest on the team.'),
    scenario([
      node('a', 'At a summer tournament, a teammate sits down, seems confused and doesn’t answer your question properly. What first?', [
        ['Get the coach or athletic trainer and call for emergency help; stay with them.', 'best', 'Confusion in the heat is a warning sign of a medical emergency. Getting trained help fast is the job.'],
        ['Ask how much water they drank today.', 'unsafe', 'That turns an emergency into a quiz. Their drinking can be discussed much later.'],
        ['Let them rest alone in the changing room.', 'unsafe', 'Someone who is confused shouldn’t be left alone, and rest alone doesn’t bring help.'],
      ], 'b'),
      node('b', 'Another day, you feel dizzy and very hot, but you’re thinking clearly. What helps?', [
        ['Stop, get into shade, drink, and tell your coach or an adult how you feel.', 'best', 'You stop the heat building and make sure someone knows, in case it gets worse.'],
        ['Push through to finish the drill.', 'unsafe', 'Pushing on while overheating can make it worse fast.'],
        ['Stop and sit down somewhere quiet without telling anyone.', 'more_info', 'Stopping is right, but someone needs to know so they can check on you.'],
      ]),
    ]),
    retrieve('Who should be told if an athlete becomes confused or collapses in the heat?', 'The athletic trainer or coach straight away, and the emergency services. Someone stays with them. Questions about drinking come later, if at all.', 'It’s just dehydration, so a drink will fix it.'),
    reflect('Do you know who is responsible for first aid at your practices? If not, who could you ask?'),
    closing('In the heat, noticing and telling someone is the most useful thing a teammate can do.'),
  ],
};

export const NU_GAME_DAY = {
  id: 'nu-game-day', revision: 2, replaces: 'nu-game-day', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'A long event day starts with questions', subcategory: 'nutrition', minutes: 5, stage: 'apply', age: all,
  concepts: ['nutrition.tournament-logistics'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'competition', 'planning'], related: ['nu-pre-practice', 'recovery-eating', 'hydration'],
  changeSummary: 'Rewritten around the practical questions of a long event day (food on site, gaps, storage, allergies, transport); kept familiar food and no new foods on the day; removed fixed timings.',
  blocks: [
    opening('A tournament or meet can last all day. Whether you have food you can actually eat often depends less on knowledge than on a few questions asked the week before.'),
    explain('Familiar beats “optimal”', 'Competition day isn’t the day to try something new. Food your stomach already knows from training days is a safer choice than whatever is advertised as best. Between events, easy-to-eat food and drinks help on long or hot days; afterwards, a proper meal and fluids start recovery for the next round. None of that needs counting. It needs food to be there when you need it.'),
    explain('Logistics are part of fuel', 'Is there food on site, and what kind? How long are the gaps between events, and do you know the schedule yet? Where can food stay cool and safe on a hot day? What does an allergy or a dietary need mean for what you bring? How do you get there and home, and will you be stuck somewhere without food? These are planning questions, and they are fair to ask an organiser, a coach or a parent.'),
    visual('event-day-questions'),
    evidence('Why this matters', 'Enough energy, fluids and a range of nutrients support training and recovery, and practical nutrition is individual. That is why a list of questions is more useful here than a menu: your sport, schedule, stomach, culture, budget and any allergies all change what fits.',
      ['fuel-supports-training'], { cls: 'guidance', simple: 'Fuel helps; what fits you is individual, so plan the practical side.' }),
    example('Two made-up tournament days', 'Marcus, 16, ate whatever the food stand had between games and felt heavy in the third. The next tournament he asked the coach about the schedule, packed familiar food and water in a cool bag and knew when the gaps were. Aisha, 14, has a nut allergy; she asked the organiser what would be sold on site, packed safe food and told her coach where her medicine was.'),
    scenario([
      node('a', 'Your club has a meet across town with events from morning to evening. You don’t know if food is sold there. What’s the most useful next step?', [
        ['Ask the coach or organiser what will be on site and how long the gaps are, then pack familiar food that keeps.', 'best', 'It solves the real problem: whether you’ll have food you can eat when you need it.'],
        ['Skip breakfast so you feel light.', 'unsafe', 'Starting a long day under-fuelled works against you, and feeling light isn’t the goal.'],
        ['Buy a new energy product advertised for competitions.', 'more_info', 'It doesn’t answer the food question, and new products belong in practice, not competition day.'],
      ], 'b'),
      node('b', 'It’s a hot day and your bag will sit in the sun. What do you ask or do?', [
        ['Find out where food can stay cool, or pack things that keep, and bring a bottle to refill.', 'best', 'Food safety and water are logistics too.'],
        ['Hope it’s fine.', 'more_info', 'Food left warm all day can make you ill. A quick question avoids it.'],
      ]),
    ]),
    retrieve('What would you ask the organiser before a day with several events?', 'What food and water are available on site, how long the gaps are, where food can be kept cool, and anything an allergy or dietary need requires; plus how you get there and back.'),
    reflect('What is one question you could ask before your next long event day?'),
    closing('A good competition day is often decided the week before, by someone asking a simple question.'),
  ],
};

export const NU_FOOD_ACCESS = {
  id: 'nu-food-access', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Fuel that fits the life you have', subcategory: 'nutrition', minutes: 6, stage: 'apply', age: all,
  concepts: ['nutrition.food-access-and-cultural-flexibility'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'access', 'culture'], related: ['fuel-basics', 'nu-pre-practice', 'nu-growth'],
  blocks: [
    opening('Sports nutrition advice often assumes a full fridge, time to cook and a family that eats like the pictures. Many athletes don’t have that. Good fuelling starts with the food and support you actually have.'),
    explain('No single right menu', 'Rice, flatbread, beans, potatoes, pasta, porridge, tortillas, noodles: fuel looks different in every kitchen and every culture. A familiar family meal is usually a good base, not something to replace with foods from a sports advert. The questions are practical: when can you eat, what is available, what can you afford, and what fits your beliefs and your family.'),
    evidence('Food access is a real barrier', 'Studies of college athletes in the USA found that not having reliable access to enough food was common in some groups, with rates from 9.9 % to 65 % across 18 articles. The main reasons were money, time, meal plans and where athletes lived. That is about circumstances, not discipline, and it shows why it is reasonable to ask for help.',
      ['food-insecurity-college'], { simple: 'Lots of athletes struggle to get enough food, usually because of money and time.' }),
    evidence('Why individual matters', 'Enough energy and a range of nutrients support training and recovery, and practical nutrition is individual. Culture, budget, school schedules and medical needs are all part of what “individual” means.',
      ['fuel-supports-training'], { cls: 'guidance', simple: 'There is no one menu that fits everyone.' }),
    visual('food-access-questions'),
    explain('Faith and fasting', 'Some athletes fast or follow food rules for religious reasons. That is part of who they are, not a problem to fix. If your practice affects when you can eat around training, a coach, a doctor or a sports dietitian can help you plan the timing and intensity of sessions. You decide what your faith asks of you; they help training fit around it.'),
    example('Three made-up athletes', 'Jamal, 15, has practice straight after school and nothing until dinner at eight. He asks whether he can keep a snack in his locker. Priya, 16, travels for an away game and asks a parent what they can bring that keeps. Leo, 17, notices there isn’t always enough food at home at the end of the month and talks to his coach, who knows about a school programme. None of them needed a perfect plan; each needed one question.'),
    rule('What ATHLE does', 'ATHLE never asks what you eat, how much, or what your family can afford. Campus explains ideas; your answers to these questions stay in your head.'),
    scenario([
      node('a', 'A teammate says real athletes eat only special “clean” foods, and your family’s usual meals don’t look like that. What’s the most useful response?', [
        ['Your family’s familiar meals can fuel training well; if you want to adjust timing around practice, ask a coach or dietitian.', 'best', 'It respects the food you have and keeps the useful question: timing and access.'],
        ['Stop eating family meals and buy special foods.', 'unsafe', 'It costs money, can leave you eating less, and isn’t needed.'],
        ['Feel embarrassed and keep quiet.', 'more_info', 'Understandable, but the teammate’s idea is the problem, not your family’s food.'],
      ], 'b'),
      node('b', 'You often don’t have enough to eat on training days because of money. Who could help?', [
        ['Tell a coach, school counsellor or another trusted adult; many schools and clubs have quiet ways to help.', 'best', 'Asking is practical. It isn’t your fault, and adults can often solve it more easily than you think.'],
        ['Train less so you need less food.', 'more_info', 'It might be a short-term fix, but the real problem stays, and you deserve support.'],
      ]),
    ]),
    safety('If you or your family often don’t have enough food, a trusted adult, your school or a local support service can help. You don’t have to explain everything at once.', 'support'),
    retrieve('How can a plan respect the food and support actually available?', 'By starting from the food, schedule, budget and beliefs you really have, asking practical questions about timing and access, and getting help from adults or qualified people instead of copying someone else’s menu.'),
    reflect('Which part of your day makes eating around training hardest: school, travel, money or something else? Who could help with it?', { sensitivity: 'sensitive' }),
    closing('The best fuel plan is one that works in your actual kitchen and your actual week.'),
  ],
};

export const NU_BODY_COMMENTS = {
  id: 'nu-body-comments', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'When someone comments on your body', subcategory: 'nutrition', minutes: 6, stage: 'apply', age: all,
  concepts: ['nutrition.body-comments-and-boundaries'], safetyTags: ['nutrition'],
  tags: ['body image', 'coaching', 'boundaries'], related: ['nu-food-worries', 'nu-growth', 'fuel-basics'],
  blocks: [
    opening('A coach, teammate or relative says you should be lighter, leaner or smaller. You can take it seriously without agreeing, and without changing anything on the spot.'),
    explain('A comment is not an assessment', 'Your body is still growing and changing, and so is your strength. A remark about how you look tells you what someone thinks, not what your body needs. A real assessment comes from a doctor or a registered sports dietitian who knows your health, your growth and your sport. Until then, a comment is just a comment.'),
    evidence('What guidance for teenagers says', 'Paediatric guidance says the focus for teenagers should be on a healthy lifestyle rather than on weight, because trying to lose weight can lead some teenagers into an eating disorder. Recommendations for adolescents include discouraging unhealthy dieting, supporting a positive body image and talking less about weight.',
      ['lifestyle-not-weight', 'less-weight-talk'], { cls: 'guidance', simple: 'Guidance for teenagers says: focus on healthy habits, not on weight.' }),
    evidence('Why under-fuelling is a real risk', 'Too little energy for too long can harm health and performance. It can’t be diagnosed from a comment or from how someone looks; that is a clinician’s job.',
      ['reds-low-energy'], { cls: 'guidance', simple: 'Eating too little for your training can harm you, and nobody can see it by looking.' }),
    visual('body-comment-reply'),
    explain('Words you can use', 'Try one of these, in your own words: “I’d rather focus on training and performance.” “Who would assess that, and on what basis?” “I’d like to talk to a doctor or a sports dietitian before I change anything.” “Please don’t comment on my body.” If the person has power over your place on the team, you can bring a parent or another trusted adult into the conversation. These are our examples, not phrases guaranteed to work.'),
    example('A made-up conversation', 'Coach: “You’d be quicker if you dropped a few kilos.” Nia, 15: “I want to be quicker too. Could we look at that with the athletic trainer or a sports dietitian, rather than me just eating less?” Afterwards she tells her mum what was said. Nia didn’t argue, didn’t agree, and didn’t start a diet that evening.'),
    scenario([
      node('a', 'A coach tells you to lose weight before the season, without any assessment. What can you say?', [
        ['“I’d like a doctor or sports dietitian to look at that with me before I change anything.”', 'best', 'You take the goal seriously and ask for a qualified assessment instead of a guess.'],
        ['Start skipping meals to show commitment.', 'unsafe', 'Cutting food on a comment, while growing and training, can harm health and performance.'],
        ['Say nothing and hope it goes away.', 'more_info', 'Understandable, but telling a trusted adult protects you if the comments keep coming.'],
      ], 'b'),
      node('b', 'A teammate starts skipping lunch and talking a lot about their weight after the same coach’s comments. What helps?', [
        ['Tell a trusted adult you’re worried; you don’t have to fix it yourself.', 'best', 'Adults can get the right help. Early help works better.'],
        ['Watch what they eat and comment on it.', 'unsafe', 'More comments about food usually make things worse.'],
        ['Join them so they don’t feel alone.', 'unsafe', 'It puts you at risk too and doesn’t help them.'],
      ]),
    ]),
    safety('If food, eating or your body has started to feel stressful, or a teammate worries you, talk to a parent, athletic trainer, school counsellor or doctor. Eating problems are treatable, and earlier help works better.', 'support'),
    retrieve('A coach says to become lighter without assessment. What can the athlete say?', 'Something short that neither argues nor agrees: that they want a doctor or sports dietitian to assess it before changing anything, and that they would like to focus on training. A trusted adult can join the conversation.', 'If the coach says it, it must be right for me.'),
    reflect('Who would you go to if comments about your body started to bother you? You don’t have to answer anywhere; nothing is saved.', { sensitivity: 'sensitive' }),
    closing('Your body is doing the work of growing and training. It deserves fuel and respect, not a verdict.'),
  ],
};

export const NU_CARBS = {
  id: 'nu-carbs', revision: 2, replaces: 'nu-carbs', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Carbohydrate is working fuel', subcategory: 'nutrition', minutes: 6, stage: 'understand', age: all,
  concepts: ['nutrition.carbohydrate-is-working-fuel'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'carbohydrate', 'energy'], related: ['fuel-basics', 'nu-pre-practice', 'recovery-eating', 'nu-game-day'],
  changeSummary: 'Rewritten around context: what a long tournament day and a short technical practice ask of fuel. Kept that carbohydrate fuels hard training and that cutting it leaves practices flat; removed “bigger portion” rules; added sourced evidence on carbohydrate availability.',
  blocks: [
    opening('Carbohydrate is often talked about as if it were a problem. For an athlete it is mostly working fuel: the fuel that hard, fast and long efforts lean on.'),
    explain('What it does', 'Your body stores carbohydrate in the muscles and the liver, and your brain runs on it too. Sprints, repeated jumps, hard conditioning and long, intense practices draw on it heavily. When the stores run low, athletes often describe feeling flat, heavy and slow to react. It comes in many everyday foods: rice, bread, pasta, potatoes, oats, tortillas, noodles, fruit, milk, yoghurt and beans. No single one of them is required, and none of them is a bad food.'),
    explain('Context, not a number', 'The same athlete needs different amounts of fuel on different days. A long tournament day or two sessions in one day draw much more than a short technical practice or a rest day. So the useful questions are about the day: how long and how hard, how soon the next effort comes, and when you will actually get a chance to eat. You don’t need to count anything. ATHLE never sets carbohydrate amounts; a sports dietitian can, if you have a real reason to need one.'),
    evidence('What sports nutrition research says', 'A review on carbohydrate for training and competition describes it as availability: whether what an athlete has eaten, and when, keeps enough fuel there for the session. Eating carbohydrate in the hours before, during long events and when refuelling between sessions raises it, and that matters most in competition and high-intensity training. In sustained hard sport lasting about an hour, even small amounts helped performance. The review is about athletes in general and is written for professionals who set individual plans, not as amounts for a teenager to copy.',
      ['carb-availability', 'carb-scaled-to-event'], { cls: 'guidance', simple: 'Hard and long efforts run on carbohydrate. How much matters depends on the day.' }),
    evidence('Individual by design', 'A joint position statement on nutrition for athletes says enough energy, fluids and a range of nutrients support training and recovery, and that practical nutrition is individual. That is why this lesson gives you questions, not amounts.',
      ['fuel-supports-training'], { cls: 'guidance', simple: 'Fuel helps training; what fits you is individual.' }),
    visual('carb-context'),
    example('Two made-up athletes', 'Daniel, 16, cut out bread, rice and pasta after a video said carbohydrate makes you slow. Within a week his practices felt flat and his legs heavy on sprints. He talked to his athletic trainer and went back to his family’s usual meals; his energy at practice came back. Lina, 15, plays volleyball. On a tournament Saturday with five matches she packs familiar food for the gaps. On a one-hour technical practice midweek she just eats her normal meals. Same athlete, different days, no counting.'),
    scenario([
      node('a', 'A video says athletes should cut carbohydrate to get lean. You have hard practice five days a week. What is most useful?', [
        ['Keep your usual meals with their carbohydrate, and ask a sports dietitian if you have a real question.', 'best', 'Carbohydrate is the main fuel for the hard work you are doing, and a qualified person can answer a real question for you.'],
        ['Cut bread, rice and pasta for a few weeks and see what happens.', 'unsafe', 'Removing a main fuel while training hard and growing often leaves athletes flat, and getting leaner isn’t a goal ATHLE helps with.'],
        ['Cut it only on rest days and count it carefully.', 'more_info', 'Counting turns food into a test, and rest days still pay for growing and recovering. The question isn’t worth the worry.'],
      ], 'b'),
      node('b', 'Compare a long tournament day with a short technical practice. What context matters most?', [
        ['How long and hard the day is, how soon the next effort comes, and when you can eat.', 'best', 'That is the whole lesson: fuel follows the day.'],
        ['Nothing; every day should be the same.', 'more_info', 'Regular meals are a good base, but a long tournament day draws far more fuel than a short drill session.'],
        ['Only the carbohydrate number on food labels.', 'more_info', 'Labels don’t know your schedule. The day decides what helps.'],
      ]),
    ]),
    retrieve('Compare a long tournament day with a short technical practice: what context matters?', 'How long and how hard each day is, how soon the next effort comes, and when you can actually eat. A long tournament day draws much more fuel and needs food planned for the gaps; a short technical practice usually needs nothing beyond normal meals.', 'Carbohydrate makes athletes slow.'),
    reflect('On your hardest training day of the week, is there a long stretch without a chance to eat? What could make that easier?'),
    closing('Carbohydrate isn’t a reward or a risk. It is what hard work runs on.'),
  ],
};

export const NU_PROTEIN = {
  id: 'nu-protein', revision: 2, replaces: 'nu-protein', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Protein without obsession', subcategory: 'nutrition', minutes: 6, stage: 'compare', age: all,
  concepts: ['nutrition.protein-without-obsession'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'protein', 'marketing'], related: ['fuel-basics', 'recovery-eating', 'nu-carbs'],
  changeSummary: 'Rewritten to put training first and protein second. Kept repair, growth and spreading protein over regular meals; removed the palm-sized portion rule; added adult evidence on what extra protein adds and a protein marketing scenario.',
  blocks: [
    opening('Protein bars, protein cereal, protein water. Marketing makes it look as if every food needs extra protein before it counts. Your body has a simpler job for it.'),
    explain('What protein does', 'After training, your body repairs muscle and adapts so the next session feels a little easier. Protein supplies the building material for that, and for growing, which teenagers are doing a lot of. The signal to adapt comes from the training itself. Protein is in many everyday foods: eggs, milk, yoghurt, cheese, beans, lentils, tofu, fish, meat, nuts and seeds. Having some in your usual meals through the day, rather than almost none until dinner, is an easy habit, not a rule.'),
    explain('What protein alone is missing', 'Protein doesn’t build strength by itself. Strength comes from training that challenges you, enough total food to pay for training and growing, sleep, and time. If the total isn’t enough, the body uses more of the protein for energy instead of repair. That is why a shake can’t make up for skipped meals, and why a bar labelled high protein isn’t automatically a better food.'),
    evidence('What extra protein added in studies', 'A meta-analysis of 49 studies with 1,863 healthy adults doing resistance training found that protein supplements added a small amount of fat-free mass and a little one-rep-max strength on average, on top of what the training did. Training was always there; the supplement added a little to it. These are adult group averages, not a dose for teenagers, and fat-free mass is not all muscle.',
      ['protein-ffm', 'protein-1rm'], { simple: 'Training does most of the work. Extra protein added a little, on average, in adults.' }),
    example('A made-up athlete', 'Nora, 15, saw a fitness influencer and started drinking a protein shake after every practice, while still skipping breakfast because mornings were rushed. She felt tired in afternoon practices. Her coach asked what her day looked like and suggested talking to the school’s athletic trainer. Nora went back to eating breakfast, yoghurt and toast on the way to school, and stopped buying the powder. Her afternoon practices felt better; the change was the meal she had been missing.'),
    explain('When to ask someone', 'If you don’t eat meat or dairy, have an allergy, or simply eat little, a doctor or a registered sports dietitian can check whether your meals cover what you need. That is a better answer than guessing from adverts. Supplements, including protein powders, have their own risks; the supplements lessons go into those.'),
    scenario([
      node('a', 'An influencer says protein alone builds strength and you should add powder to everything. What is missing from that claim?', [
        ['The training itself, enough total food, sleep and time. Protein supports those; it doesn’t replace them.', 'best', 'Strength is built by training and paid for by enough food and rest. Protein is one part of it.'],
        ['Nothing; replace a meal with a shake to get more protein.', 'unsafe', 'A shake can’t replace the fuel, fats, fibre and energy of a meal, and skipping meals works against training and growing.'],
        ['Buy the powder just to be safe.', 'more_info', 'Regular, varied meals usually include protein. If you are unsure, a sports dietitian can check, and powders carry their own risks.'],
      ], 'b'),
      node('b', 'You’re vegetarian and a teammate says you can’t get strong without meat. What is a good answer?', [
        ['Beans, lentils, tofu, dairy, eggs and nuts all bring protein; if I’m unsure, I can ask a sports dietitian.', 'best', 'Plenty of foods bring protein, and a qualified person can check your meals if you want.'],
        ['Accept you’ll be weaker and skip strength training.', 'more_info', 'Training is what builds strength, and it works for vegetarian athletes too.'],
      ]),
    ]),
    retrieve('An influencer says protein alone builds strength. What is missing?', 'Training that challenges you, enough total food, sleep and time. Protein supports repair, but in studies of adults extra protein only added a little on top of what training did.', 'More protein always means more muscle.'),
    reflect('Where did your ideas about protein come from: a coach, family, a video, an advert? Which of those sources was selling something?'),
    closing('Protein is part of the meal, not the point of it. Training does the building.'),
  ],
};

export const NU_FATS = {
  id: 'nu-fats', revision: 2, replaces: 'nu-fats', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Fat and variety belong on the plate', subcategory: 'nutrition', minutes: 5, stage: 'understand', age: all,
  concepts: ['nutrition.dietary-fat-and-variety'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'fat', 'variety'], related: ['fuel-basics', 'nu-pre-practice', 'nu-food-access'],
  changeSummary: 'Rewritten around variety and why cutting a whole nutrient group isn’t a sensible default. Kept fat’s jobs, everyday sources and keeping big fatty meals away from right before training; added WHO guidance on variety and on unsaturated fat.',
  blocks: [
    opening('Fat has been called the enemy, then a superfood, then the enemy again. For a growing athlete the steadier idea is variety: fat is one of the things a normal, varied way of eating includes.'),
    explain('What fat does', 'Fat gives energy for daily life and longer, easier efforts. It is part of every cell in your body and helps you absorb vitamins A, D, E and K. It also makes meals filling, which helps busy athletes eat enough overall. It comes in nuts, seeds, olive and other plant oils, avocado, fish, eggs, milk and cheese, and in the way your family cooks.'),
    explain('A timing question, not a cutting question', 'Fat digests slowly, so a very fatty meal right before training can sit heavy in your stomach. That is a reason to think about when, not a reason to remove fat. Earlier in the day or after practice, the same meal is fine.'),
    explain('Why removing a whole group isn’t a default', 'Cutting a whole nutrient group narrows what you eat, makes it harder to eat enough for training and growing, and often removes the dishes of your family or culture. When there is a real reason to avoid something, such as an allergy, a medical condition or your faith, it is planned with the right people so that what is left still covers your needs.'),
    evidence('What public health guidance says', 'The World Health Organization’s healthy diet guidance, written for the general population rather than athletes, puts adequacy, balance, moderation and diversity at the core of a healthy diet, and says its exact make-up varies with the person, cultural context, locally available foods and dietary customs. It says unsaturated fat, as in fish, avocado, nuts and plant oils such as olive or sunflower oil, is preferable to saturated fat. That is a preference within variety, not a reason to remove fat.',
      ['diet-variety', 'unsaturated-fat'], { cls: 'guidance', simple: 'Healthy eating is varied, fits your culture, and includes fat.' }),
    evidence('Why enough matters', 'Too little energy for too long can harm health and performance, and only a clinician can say whether that is happening to someone.',
      ['reds-low-energy'], { cls: 'guidance', simple: 'Eating too little for your training can harm you.' }),
    example('A made-up athlete', 'Tom, 17, read that fat slows you down and stopped eating anything with oil, nuts or cheese. He was hungry all the time and faded in late practices. His athletic trainer suggested a talk with a sports dietitian. Tom went back to his family’s cooking and kept a handful of nuts in his bag for long school days, and kept heavy meals away from the hour before practice. His energy evened out.'),
    scenario([
      node('a', 'A teammate says cutting out all fat makes you faster. What is a sensible default?', [
        ['Keep a varied way of eating that includes fats, and keep big fatty meals away from right before training.', 'best', 'You keep what fat does for you and solve the real issue, which is timing.'],
        ['Remove fat completely for a month.', 'unsafe', 'Removing a whole group makes eating enough harder and takes away foods your body uses.'],
        ['Cut only the foods with fat you like most.', 'more_info', 'It still turns food into a test without a reason. Variety, not cutting, is the default.'],
      ], 'b'),
      node('b', 'You have a nut allergy and worry you are missing out on good fats. What helps?', [
        ['Other foods bring fat too, like fish, eggs, dairy and plant oils that are safe for me; my doctor or a dietitian can help plan around the allergy.', 'best', 'Variety without the allergen, planned with someone qualified.'],
        ['Try a little nut butter to see whether the allergy is still there.', 'unsafe', 'Never test an allergy yourself. That is for your doctor.'],
        ['Stop thinking about fat and eat a varied range of foods that are safe for you.', 'reasonable', 'Often enough. A doctor or dietitian can confirm if you want to be sure.'],
      ]),
    ]),
    retrieve('Why is removing a whole nutrient group not a sensible default?', 'Each group has jobs, a varied pattern makes it easier to eat enough for training and growing, and cutting a group often takes away family and cultural foods. Real reasons to avoid a food are planned with a qualified person.', 'Fat in food makes you slow.'),
    reflect('Which dishes from your family or culture would a “cut this group” rule take away? What would you lose besides the nutrient?'),
    closing('Variety isn’t a compromise. It is the plan.'),
  ],
};

export const NU_PRE_PRACTICE = {
  id: 'nu-pre-practice', revision: 2, replaces: 'nu-pre-practice', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Before practice: familiar, comfortable, possible', subcategory: 'nutrition', minutes: 6, stage: 'apply', age: all,
  concepts: ['nutrition.before-practice'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'practice-fuel', 'timing'], related: ['nu-carbs', 'nu-game-day', 'nu-food-access', 'recovery-eating'],
  changeSummary: 'Rewritten around four considerations: timing, comfort, access and familiarity. Kept not training on empty, easy snacks closer to practice and nothing new on competition day; removed the fixed hour windows; added evidence on stomach complaints and practising food in training.',
  blocks: [
    opening('Practice after a long school day with nothing since lunch is training with the fuel light on. What helps before practice is less about a perfect food and more about four questions.'),
    explain('Four questions', 'How long has it been since I last ate? What sits well in my stomach when I run, jump or get hit? What can I actually get between my last class and practice? Have I had this before training? The answers are different for everyone, and they change with your timetable, your sport and how nervous you are.'),
    explain('Timing, as a rule of thumb', 'Many athletes find a normal meal a few hours before practice comfortable, and if it has been a while, something small and easy closer to the start: fruit, toast, a yoghurt, a cereal bar, a rice cake or whatever your stomach knows. Very fatty, very high-fibre or spicy food right before can sit heavy for some people. This is a rule of thumb, not a rule; your stomach is the judge.'),
    visual('pre-practice-questions'),
    evidence('Stomach trouble is common, and practice helps', 'A review of stomach and gut problems during exercise reports that studies suggest 30–50 % of athletes have such complaints, especially in endurance sport, and that most are mild. The authors say practising nutrition in training and choosing food well can reduce the risk, while evidence for special products is still lacking. The range comes from many different studies and is not a prediction for you.',
      ['gi-common', 'gi-practice-in-training'], { simple: 'Stomach trouble during exercise is common. Try food out in training, not on the big day.' }),
    explain('Nothing new on the big day', 'A new drink or bar before a final may be marketed as optimal, but nobody can tell you how your stomach will react to it while you are nervous and working hard. Familiar food removes that uncertainty. If you are curious about something new, try it before an ordinary practice first.'),
    example('A made-up athlete', 'Sophie, 15, has lunch at 11:30 and practice at 4 p.m. She kept feeling dizzy halfway through. She asked her coach whether she could keep a banana and a yoghurt drink in the team fridge and have them after her last class. The dizziness stopped. She didn’t need a special product; she needed food she could get at the right time.'),
    scenario([
      node('a', 'Before a final, a stand hands out a new drink marketed as the optimal pre-game fuel. You have never had it. What do you do?', [
        ['Stick with what you know works, and try the new drink at an ordinary practice if you are curious.', 'best', 'You avoid the real uncertainty: how your stomach reacts on the day that matters most.'],
        ['Drink it because it’s free and promises to be optimal.', 'more_info', 'Free and optimal on the label don’t tell you how your stomach will react under pressure.'],
        ['Drink several to make sure it works.', 'unsafe', 'More of something untested multiplies the risk of a bad stomach right before you compete.'],
      ], 'b'),
      node('b', 'You have practice straight after school and lunch is early. What is most useful?', [
        ['Plan a small, familiar snack you can carry or keep somewhere, and ask if you need a place to store it.', 'best', 'It solves the timing and access problem with food your stomach knows.'],
        ['Eat a bit more at lunch if that sits well with you.', 'reasonable', 'That can work for some athletes, especially if a snack later isn’t possible.'],
        ['Train on empty to feel light.', 'unsafe', 'A long gap before hard practice often leaves athletes dizzy and flat.'],
      ]),
    ]),
    safety('If you feel dizzy, faint or unwell during practice, stop and tell your coach or athletic trainer. If it keeps happening, see a doctor.', 'support'),
    retrieve('A new food before a final is marketed as optimal. What uncertainty would you avoid?', 'How your stomach and body react to it under effort and nerves. Nobody can promise optimal for you; familiar food removes that uncertainty, and new things are tried in practice.', 'The newest product is the best pre-game food.'),
    reflect('What is the hardest part of fuelling before your practices: time, access, appetite or nerves? Who could help with one part of it?'),
    closing('Before practice, familiar and possible beats perfect.'),
  ],
};

export const RECOVERY_EATING = {
  id: 'recovery-eating', revision: 2, replaces: 'recovery-eating', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'After practice: no magic window', subcategory: 'nutrition', minutes: 6, stage: 'understand', age: all,
  concepts: ['nutrition.after-practice'], safetyTags: ['nutrition'],
  tags: ['nutrition', 'recovery', 'timing'], related: ['nu-protein', 'nu-carbs', 'nu-pre-practice', 'hydration'],
  changeSummary: 'Rewritten to replace the idea of a deadline with “how soon is the next session”. Kept carbohydrate and protein after training and the warning against crash diets; moved pre-practice timing to its own lesson; added evidence on protein timing and refuelling between sessions.',
  blocks: [
    opening('Adverts talk about a recovery window that slams shut minutes after training. Recovery is slower and kinder than that: ordinary food, drinks and sleep, over hours and days.'),
    explain('What recovery needs', 'After practice your body refills its carbohydrate fuel, uses protein to repair and adapt, replaces the water and salt you sweated out, and does a lot of its rebuilding while you sleep. A normal meal does almost all of that: a sandwich and fruit, rice with beans or chicken, pasta, a family dinner, yoghurt with cereal. Nothing about it needs a special product.'),
    explain('When sooner matters', 'How soon you eat matters most when the next hard session is close: two practices in a day, a second game at a tournament, an early morning session after a late one. Then eating and drinking something familiar soon helps you be ready. If your next hard session is tomorrow afternoon, your next normal meal and a night’s sleep do the job. Missing a marketed deadline isn’t a loss.'),
    evidence('What the trials found about timing', 'A meta-regression of randomised resistance-training trials asked whether eating protein right around the session changes results. In the muscle-size analysis (23 studies, 525 subjects) a simple pooled look showed a small to moderate effect, but once total protein and other differences were accounted for, timing made no clear difference to strength or muscle size. Enough total protein together with the training was what mattered. The trials were not in teenagers specifically.',
      ['protein-timing'], { simple: 'Enough food over the day matters more than a minute-by-minute deadline.' }),
    evidence('When the next session is close', 'Sports nutrition guidance says refuelling between sessions raises the fuel available for the next one, which matters most in competition and high-intensity training. For fluids, the aim after exercise is to replace what was lost, faster when the next session is soon.',
      ['carb-availability', 'fluid-start-hydrated'], { cls: 'guidance', simple: 'If the next hard effort is soon, eat and drink sooner.' }),
    visual('recovery-flow'),
    example('Two made-up athletes', 'Chris, 17, wrestles and has late practices. He used to skip dinner because it was late and felt drained the next day. Now he eats the family dinner when he gets home, even late, and sometimes a sandwich on the bus. Ana, 15, missed the “30-minute window” an advert talked about because her bus was late and panicked that the session was wasted. Her coach explained that her dinner and a good night’s sleep would do the job, and that the window matters more on tournament days.'),
    scenario([
      node('a', 'You got stuck after practice and couldn’t eat for over an hour. A post says your gains are lost. What do you do?', [
        ['Eat your next normal meal when you can and sleep well; recovery happens over hours.', 'best', 'Trials found total food and training matter far more than a deadline. Nothing is lost.'],
        ['Skip dinner, since the window has closed anyway.', 'unsafe', 'Skipping the meal is what would actually slow recovery.'],
        ['Start carrying a recovery shake everywhere, just in case.', 'more_info', 'You can, but ordinary food does the same job. The worry is the thing to drop.'],
      ], 'b'),
      node('b', 'At a tournament your second game is in a few hours. What helps?', [
        ['Eat and drink something familiar soon after the first game.', 'best', 'With the next effort close, refuelling sooner is when timing really matters.'],
        ['Wait until dinner after the last game.', 'more_info', 'Fine on a normal day, but here the next game is soon and you will start it short of fuel.'],
      ]),
    ]),
    safety('If you often feel drained, get ill a lot or keep getting injured, talk to a parent, athletic trainer or doctor. Those can have many causes, including not having enough energy, and they are worth checking.', 'support'),
    retrieve('The athlete missed a marketed recovery deadline. How can the explanation reduce panic?', 'Recovery happens over hours and days through ordinary meals, drinks and sleep. Trials found total protein with training mattered, not exact timing. Eating sooner matters mainly when the next hard session is close.', 'If I don’t eat within minutes, the training is wasted.'),
    reflect('After your latest practices of the week, what gets in the way of a proper meal: travel, time or appetite? What is one small fix?'),
    closing('Recovery isn’t a race against a clock. It is food, drink and sleep, done well enough, often.'),
  ],
};

export const HYDRATION = {
  id: 'hydration', revision: 2, replaces: 'hydration', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Hydration without a counter', subcategory: 'nutrition', minutes: 7, stage: 'compare', age: all,
  concepts: ['nutrition.hydration-without-a-counter'], safetyTags: ['nutrition'],
  tags: ['hydration', 'heat', 'fluids'], related: ['nu-hydration-check', 'nu-electrolytes', 'nu-heat-help', 'recovery-eating'],
  changeSummary: 'Rewritten without fixed quotas: why needs differ with weather, kit, session and sweat. Kept starting hydrated, urine colour as a rough sign, salt on long or sweaty days and the warning against forcing down water; removed the sip-every-few-minutes rule; added evidence on individual sweat, starting behind and overdrinking.',
  blocks: [
    opening('No single number of bottles is right for every athlete. Two teammates in the same drill can need very different amounts, and the same athlete needs different amounts in winter and in summer.'),
    explain('What changes the need', 'Heat, humidity and sun. Heavy kit or pads. How long and how hard the session is. How much you sweat, and how salty your sweat is; some athletes leave white marks on their shirts. Indoors or outdoors, a quiet technique session or a hard conditioning day. All of these move how much you lose, which is why a fixed quota fits almost nobody.'),
    evidence('Why there is no universal amount', 'The American College of Sports Medicine’s position stand on fluids says sweat rates and the salt in sweat vary considerably between people, so it recommends customised plans rather than one amount for everyone. It also says the aim is to start activity well hydrated, with normal meals and drinks and, when needed, extra drinks several hours before.',
      ['fluid-needs-vary', 'fluid-start-hydrated'], { cls: 'guidance', simple: 'People sweat very differently, so one amount can’t fit everyone.' }),
    evidence('Starting behind is common in the heat', 'At a summer camp in warm weather, 95 of 107 young male soccer players aged 11–16 were under-hydrated by a urine test before practice even started, and drinking freely during practice didn’t stop most of those who started behind from losing more. It was one camp, with boys only, so it shows what can happen, not what happens on every team.',
      ['young-players-start-behind'], { simple: 'Many young players at one hot camp arrived already behind, and the bottle at practice didn’t catch them up.' }),
    evidence('More isn’t better', 'A review of exercise-associated hyponatremia, a dangerous drop in blood sodium, says drinking well beyond thirst is one of its most common causes, and that it has caused deaths, including after high school football practice. The authors recommend drinking according to thirst. Their advice is framed for temperate conditions; very long or very hot sessions are worth planning with your athletic trainer.',
      ['overdrinking-risk'], { cls: 'guidance', simple: 'Forcing down far more than you need can be dangerous. Thirst is a good guide.' }),
    visual('hydration-context'),
    explain('Signs to use loosely', 'During exercise, thirst is a useful guide. Through the day, pale urine usually means you are fine and dark urine means drink something; that is a rough sign, not a test. Headaches, dizziness or feeling wiped out after hot sessions, again and again, are worth telling your athletic trainer about. If you sweat heavily or see salty marks, an athletic trainer can help you work out a plan for hot days. All of this is a rule of thumb, not a counter.'),
    rule('What ATHLE does', 'ATHLE never counts your drinks, sets a daily amount or sends drink reminders. Campus explains how needs change; the plan for hot days is yours, with your athletic trainer.'),
    example('Two made-up athletes', 'Aisha, 15, plays tennis and got headaches after long summer matches. She started drinking with breakfast and lunch instead of trying to catch up on court, and her coach suggested a salty snack for the longest days. Ben, 16, swims in an indoor pool in winter and is rarely thirsty in training. He drinks when he is thirsty and with meals. Neither copied the other’s plan, and neither needed a number.'),
    scenario([
      node('a', 'One athlete swims indoors in winter; another plays football outdoors in August in full pads. Should their hydration plans match?', [
        ['No: heat, kit, sweat and session length differ, so each needs a plan for their own conditions.', 'best', 'That is why customised plans are recommended rather than one amount.'],
        ['Yes: everyone should drink the same set amount every day.', 'more_info', 'A fixed quota ignores the things that change sweat the most.'],
      ], 'b'),
      node('b', 'A teammate challenges you to drink as much water as you can before a match to be fully hydrated. What do you do?', [
        ['Decline; drink normally with your meals and to thirst.', 'best', 'Forcing down large amounts can be dangerous, and it doesn’t make you more ready.'],
        ['Accept, since more water can’t hurt.', 'unsafe', 'Drinking far beyond thirst is a known cause of a dangerous drop in blood sodium.'],
      ], 'c'),
      node('c', 'You keep getting headaches and feel dizzy after hot practices. What helps most?', [
        ['Tell your athletic trainer or coach so they can look at it with you.', 'best', 'Something that keeps coming back deserves a proper look, and they can help with a plan for hot days.'],
        ['Drink with your meals the day before and bring a bottle, and say nothing.', 'more_info', 'Starting hydrated is a good idea, but someone should know if it keeps happening.'],
        ['Push through; it’s just part of summer training.', 'unsafe', 'Symptoms that repeat in the heat aren’t something to train through.'],
      ]),
    ]),
    safety('If someone is confused, collapses or isn’t responding normally while training in the heat, it is an emergency: call your local emergency number and get the athletic trainer or coach now. A drink isn’t the treatment.', 'emergency'),
    retrieve('Why might two athletes in different weather need different plans?', 'Heat, humidity, kit, session length and each person’s own sweat change how much they lose, and sweat rates vary a lot between people. So plans are customised, thirst is a useful guide, and forcing down extra water isn’t safer.', 'Everyone needs the same number of bottles a day.'),
    reflect('Think of your hottest or longest session. What makes drinking hard there: no bottle, no breaks, nowhere to refill?'),
    closing('Hydration is a plan that fits the day, not a number to hit.'),
  ],
};

export default {
  sources, claims, visuals,
  lessons: [NU_HEAT_HELP, NU_GAME_DAY, NU_FOOD_ACCESS, NU_BODY_COMMENTS, NU_CARBS, NU_PROTEIN, NU_FATS, NU_PRE_PRACTICE, RECOVERY_EATING, HYDRATION],
};
