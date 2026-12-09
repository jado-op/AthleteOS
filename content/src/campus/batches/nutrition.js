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

export default {
  sources, claims, visuals,
  lessons: [NU_HEAT_HELP, NU_GAME_DAY, NU_FOOD_ACCESS, NU_BODY_COMMENTS],
};
