/**
 * Campus expansion batch: substances. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: E180–E209 (batches/README.md).
 *
 * Every source below was checked on 9 December 2026 against its own abstract or page (the url
 * in the record), including its erratum. No lesson asks whether the reader uses anything.
 * E181–E183 against their PubMed abstracts, E184 against the FDA's own press release.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from '../blocks.js';

const CHECKED = '2026-12-09';
const all = { minAge: 13 };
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

const sources = [
  source('E180', {
    authors: 'Graham et al.', year: 2024, title: 'A Vaping Cessation Text Message Program for Adolescent E-Cigarette Users: A Randomized Clinical Trial',
    url: 'https://pubmed.ncbi.nlm.nih.gov/39110436/', pmid: '39110436', doi: '10.1001/jama.2024.11057',
    kind: 'trial', design: 'Double-blind, individually randomised clinical trial with follow-up at 1 and 7 months',
    population: 'US teenagers aged 13 to 17 who had vaped in the past 30 days and wanted to quit within 30 days, recruited through social media.',
    studyCount: 1, studyCountMissing: null, participantCount: 1503, participantCountMissing: null,
    countScope: '1,503 randomised (759 text program, 744 assessment only); 70.8 % followed up at 7 months',
    finding: 'Self-reported 30-day abstinence at 7 months: 37.8 % (95 % CI 34.4 %–41.3 %) with the text program versus 28.0 % (95 % CI 24.9 %–31.3 %) with assessment only; relative risk 1.35 (95 % CI 1.17–1.57). Missing answers counted as still vaping.',
    limitation: 'Self-reported quitting; teenagers who wanted to quit; one program, studied by researchers at the nonprofit that offers it; US only.',
    corrections: ['Erratum 2025: the description of adverse childhood experiences scoring (not the main result)'],
  }),
  source('E181', {
    authors: 'Grant & Dawson', year: 1997,
    title: 'Age at onset of alcohol use and its association with DSM-IV alcohol abuse and dependence: results from the National Longitudinal Alcohol Epidemiologic Survey',
    url: 'https://pubmed.ncbi.nlm.nih.gov/9494942/', pmid: '9494942', doi: '10.1016/s0899-3289(97)90009-2',
    kind: 'observational', design: 'Cross-sectional national survey (1992), adults asked about the age they started drinking',
    population: 'US adults aged 18 and over who were current or former drinkers.',
    studyCount: 1, studyCountMissing: null, participantCount: 27616, participantCountMissing: null,
    countScope: '27,616 current and former drinkers interviewed in one national survey',
    finding: 'Lifetime alcohol dependence fell from more than 40 % among people who started drinking at 14 or younger to roughly 10 % among those who started at 20 or older; after adjusting for potential confounders, the odds of dependence decreased by 14 % with each later year of starting.',
    limitation: 'An association from one survey in 1992, with the starting age remembered by adults; it can’t show that starting early is the cause, and it can’t predict anyone’s future.',
  }),
  source('E182', {
    authors: 'DiFranza, Rigotti, McNeill, Ockene, Savageau, St Cyr & Coleman', year: 2000,
    title: 'Initial symptoms of nicotine dependence in adolescents',
    url: 'https://pubmed.ncbi.nlm.nih.gov/10982576/', pmid: '10982576', doi: '10.1136/tc.9.3.313',
    kind: 'observational', design: 'Prospective cohort followed for one year with three confidential interviews',
    population: 'Seventh-grade students aged 12–13 at seven schools in two small cities in Massachusetts, USA.',
    studyCount: 1, studyCountMissing: null, participantCount: 681, participantCountMissing: null,
    countScope: '681 students followed; 95 of them started occasional smoking',
    finding: 'Of the 95 who started occasional smoking, 22 % reported a symptom of nicotine dependence within four weeks of starting monthly smoking, and 60 (63 %) reported one or more symptoms; 62 % of those 60 had their first symptom before smoking daily or began daily smoking only when it came.',
    limitation: 'Cigarettes, not vapes or pouches; one region of the US around 2000; a small group of starters; self-reported symptoms.',
  }),
  source('E183', {
    authors: 'Scott, Slomiak, Jones, Rosen, Moore & Gur', year: 2018,
    title: 'Association of Cannabis With Cognitive Functioning in Adolescents and Young Adults: A Systematic Review and Meta-analysis',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29710074/', pmid: '29710074', doi: '10.1001/jamapsychiatry.2018.0335',
    kind: 'meta_analysis', design: 'Systematic review and meta-analysis of cross-sectional studies',
    population: 'Adolescents and young adults (mean age 26 and younger) who used cannabis frequently or heavily, compared with people with minimal use.',
    studyCount: 69, studyCountMissing: null, participantCount: 8727, participantCountMissing: null,
    countScope: '69 studies; 2,152 cannabis users and 6,575 comparison participants (8,727 in all)',
    finding: 'Frequent or heavy use went with a small reduction in cognitive functioning (d −0.25, 95 % CI −0.32 to −0.17). In the 15 studies (n = 928) that required more than 72 hours without use, the difference (d −0.08, 95 % CI −0.22 to 0.07) was not significantly different from 0, and smaller than in the 54 studies (n = 7,799) with shorter abstinence (d −0.30).',
    limitation: 'Cross-sectional studies can’t show cause; it did not look at psychosis or other mental-health outcomes; the authors suggest the deficits may reflect recent use or withdrawal.',
  }),
  source('E184', {
    authors: 'U.S. Food and Drug Administration', year: 2025,
    title: 'FDA Authorizes Marketing of 20 ZYN Nicotine Pouch Products after Extensive Scientific Review',
    url: 'https://www.fda.gov/news-events/press-announcements/fda-authorizes-marketing-20-zyn-nicotine-pouch-products-after-extensive-scientific-review',
    kind: 'guidance', design: 'Regulator press announcement (16 January 2025)',
    population: 'Adults 21 and older who use tobacco; statements about youth.',
    finding: 'The products have substantially lower amounts of harmful constituents than cigarettes and most smokeless tobacco products; the authorization does not mean they are safe or FDA approved; there is no safe tobacco product, and youth should not use tobacco products. In the 2024 National Youth Tobacco Survey, 1.8 % of US middle and high school students reported currently using nicotine pouches.',
    limitation: 'One regulator’s decision about one brand, for adults; it compares pouches with cigarettes, not with using nothing.',
  }),
];

const claims = [
  claim('teen-vaping-text-support', {
    sourceIDs: ['E180'], evidenceClass: 'empirical', chartable: true, editorialStatus: 'context_limited',
    statement: 'Teenagers who wanted to quit vaping and got a free text-message support program were more likely to report having quit seven months later than those who only answered surveys.',
    population: 'US teenagers aged 13–17 who vaped and wanted to quit.', outcome: 'Self-reported 30-day abstinence at 7 months',
    comparator: 'Assessment-only messages',
    effect: { type: 'ratio', kind: 'risk', value: 1.35, interval: ci95(1.17, 1.57), nullValue: 1 },
    sample: { studies: 1, totalParticipants: 1503, outcomeParticipants: 1503 },
    limitations: ['Self-reported', 'One program in one country', 'Only teenagers who already wanted to quit'],
    forbiddenInterpretations: ['no_percentage_conversion', 'no_personal_prediction'],
  }),
  claim('alcohol-judgement-coordination', {
    sourceIDs: ['E026'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'Drinking too much too fast can seriously impair coordination, decision-making and impulse control; even small rises in blood alcohol can cloud judgement and raise the risk of injuries such as falls or car crashes. Teenagers and young adults who drink may be at particular risk of alcohol overdose.',
    population: 'Anyone who drinks, with teenagers and young adults named.',
    limitations: ['Government guidance, not a measured effect size', 'No safe amount for anyone'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('alcohol-bac-keeps-rising', {
    sourceIDs: ['E026'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'Blood alcohol can keep rising after someone stops drinking or passes out. Cold showers, hot coffee and walking don’t reverse an overdose; call emergency services at once, don’t leave the person alone, and if they are lying down, roll them onto their side.',
    population: 'Anyone who may have drunk too much.',
    limitations: ['Teaches what to do in an emergency, never a safe amount'],
  }),
  claim('alcohol-early-start-association', {
    sourceIDs: ['E181'], evidenceClass: 'empirical', effect: null, chartable: false, editorialStatus: 'context_limited',
    statement: 'In a 1992 US survey of 27,616 adult current and former drinkers, lifetime alcohol dependence was more than 40 % among those who had started drinking at 14 or younger and roughly 10 % among those who started at 20 or older; after adjusting for other factors, the odds of dependence fell by 14 % with each later year of starting.',
    population: 'US adults who were current or former drinkers.',
    sample: { studies: 1, totalParticipants: 27616, outcomeParticipants: 27616 },
    limitations: ['An association, not proof that the early start caused it', 'Adults remembering when they started', 'One survey, decades ago'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction'],
  }),
  claim('nicotine-dependence-early-symptoms', {
    sourceIDs: ['E182'], evidenceClass: 'empirical', effect: null, chartable: false, editorialStatus: 'context_limited',
    statement: 'In a one-year study of 681 seventh-graders aged 12–13, 60 (63 %) of the 95 who started occasional smoking reported at least one symptom of nicotine dependence, 22 % of them within four weeks of starting monthly smoking, and most of those with symptoms had them before smoking daily.',
    population: 'US seventh-graders aged 12–13.',
    sample: { studies: 1, totalParticipants: 681, outcomeParticipants: 95 },
    limitations: ['Cigarettes, not vapes or pouches', 'A small group of starters in one region', 'Self-reported symptoms'],
    forbiddenInterpretations: ['no_personal_prediction', 'no_prevalence'],
  }),
  claim('nicotine-feel-okay', {
    sourceIDs: ['E025'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'Over time nicotine changes how the brain works, so that it can seem you need nicotine just to feel okay; craving can bring anxiety, irritability and trouble concentrating or sleeping. A brain that is still developing can get addicted more easily than an adult’s. Most young people don’t vape, and most students who vape want to quit; free quit support exists.',
    population: 'Teenagers and young adults.',
    limitations: ['Government guidance; no personal performance number'],
  }),
  claim('vape-aerosol-not-harmless', {
    sourceIDs: ['E025'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'Vape aerosol is not harmless water vapour: most vapes contain nicotine, and the aerosol can carry other harmful substances, including chemicals known to cause cancer, and tiny particles that can harm the lungs. It isn’t safe for young people to use any tobacco product that contains nicotine, vapes included.',
    population: 'Children, teenagers and young adults.',
    limitations: ['Government guidance, not a measured personal risk'],
  }),
  claim('pouches-lower-not-safe', {
    sourceIDs: ['E184'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'When the US FDA allowed one brand of nicotine pouches to be sold to adults 21 and older, it said they have substantially lower amounts of harmful constituents than cigarettes and most smokeless tobacco, and in the same announcement that this doesn’t make them safe or FDA approved, that there is no safe tobacco product, and that youth should not use tobacco products.',
    population: 'Adults who use tobacco; a statement about youth.',
    limitations: ['Compared with cigarettes, not with using nothing', 'One regulator, one brand'],
    forbiddenInterpretations: ['no_head_to_head_ranking'],
  }),
  claim('cannabis-hours-driving', {
    sourceIDs: ['E027'], evidenceClass: 'guidance', effect: null, chartable: false,
    statement: 'Cannabis lowers concentration and attention, impairs coordination and slows reaction time; depending on how and how much it is used, the effects can last at least six hours or longer, and using it and driving raises the risk of a crash. Young people are more likely to be harmed because the brain keeps developing until around the age of 25; regular use that starts in the teens goes with a higher chance of addiction and of mental-health problems.',
    population: 'Young people aged 13–17.',
    limitations: ['Government guidance', 'Short-term impairment and long-term associations are different things'],
    forbiddenInterpretations: ['no_personal_prediction'],
  }),
  claim('cannabis-cognition-youth', {
    sourceIDs: ['E183'], evidenceClass: 'empirical', chartable: false, editorialStatus: 'context_limited',
    statement: 'Across 69 cross-sectional studies of adolescents and young adults, frequent or heavy cannabis use went with a small reduction in thinking skills (d −0.25); in the 15 studies that required more than 72 hours without use, the difference was not clearly different from none, which suggests much of it reflects recent use or withdrawal.',
    population: 'Adolescents and young adults (mean age 26 and younger), 2,152 users and 6,575 comparison participants.',
    outcome: 'Neurocognitive test scores', comparator: 'People with minimal cannabis use',
    effect: { type: 'standardized', metric: 'd', value: -0.25, interval: ci95(-0.32, -0.17), nullValue: 0 },
    sample: { studies: 69, totalParticipants: 8727, outcomeParticipants: 8727 },
    limitations: ['Cross-sectional, so not cause and effect', 'Did not look at psychosis or other mental-health outcomes'],
    forbiddenInterpretations: ['no_causal_language', 'no_personal_prediction'],
  }),
];

const visuals = [
  {
    id: 'athle.visual.quit-support', evidenceClass: 'empirical', chartType: 'interval',
    title: 'Support while quitting',
    caption: 'One trial of 1,503 US teenagers who wanted to quit vaping: a risk ratio for reporting no vaping at seven months, text support versus surveys only. 1 means no difference. Not a personal forecast.',
    altText: 'One estimate on a ratio scale with 1 marked as no difference: risk ratio 1.35, 95 % confidence interval 1.17 to 1.57, above 1.',
    sourceIDs: ['E180'], claimIDs: ['athle.claim.teen-vaping-text-support'],
    populationLabel: 'US teenagers aged 13–17 who wanted to quit', limitationLabel: 'Self-reported; one program',
    panels: [{
      label: 'Risk ratio', metric: 'riskRatio', nullValue: 1, scale: 'log', units: null,
      rows: [{ label: 'Quit at seven months', claimID: 'athle.claim.teen-vaping-text-support', value: 1.35, lower: 1.17, upper: 1.57, intervalType: 'confidence' }],
    }],
  },
  {
    id: 'athle.visual.after-a-lapse', evidenceClass: 'concept', chartType: 'flow',
    title: 'After something happened',
    caption: 'A teaching model: a next step, not a judgement.',
    altText: 'Something happened. Is anyone in danger now? If yes, emergency help. If not: notice what led to it, pick one person or service to ask, and ask what stays private before you share.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Something happened' },
      { title: 'Notice what led to it', text: 'Place, people, feeling' },
      { title: 'Pick one person or service' },
      { title: 'Ask what stays private', text: 'Before you share' },
    ],
    branches: [
      { label: 'Someone is in danger now', title: 'Emergency help first', safety: true },
    ],
  },
  {
    id: 'athle.visual.alcohol-two-paths', evidenceClass: 'concept', chartType: 'flow',
    title: 'At a party: two different questions',
    caption: 'A teaching model: an emergency comes first; everything else is a plan you can make ahead.',
    altText: 'Start: someone has been drinking. First question: can they be woken, and are they breathing normally? If not, emergency help now and stay with them. If they are, the second question is how everyone gets home safely: a sober driver, a parent, a taxi or staying over.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Someone has been drinking' },
      { title: 'Can they be woken? Breathing normally?' },
      { title: 'How does everyone get home?', text: 'A sober driver, a parent, a taxi, staying over' },
    ],
    branches: [
      { label: 'Hard to wake or breathing strangely', title: 'Emergency help now · stay with them', safety: true },
    ],
  },
  {
    id: 'athle.visual.nicotine-loop', evidenceClass: 'concept', chartType: 'flow',
    title: 'How the loop builds',
    caption: 'A teaching model of dependence: the pull comes from the loop, not from a weak character.',
    altText: 'Nicotine, then a short lift, then it wears off, then craving and restlessness, then nicotine again to feel okay. A branch: support and a plan make the loop easier to break.',
    sourceIDs: [], claimIDs: [],
    steps: [
      { title: 'Nicotine' }, { title: 'A short lift' }, { title: 'It wears off' },
      { title: 'Craving, restless, hard to focus' }, { title: 'Nicotine again, just to feel okay' },
    ],
    branches: [
      { label: 'Want out of the loop', title: 'Support and a plan make it easier' },
    ],
  },
  {
    id: 'athle.visual.smoke-free-not-risk-free', evidenceClass: 'concept', chartType: 'columns',
    title: 'Smoke-free is not risk-free',
    caption: 'A teaching model: what leaving out the smoke changes, and what it doesn’t.',
    altText: 'Two columns. Gone without smoke: burning tobacco and smoke. Still there: nicotine, the pull of dependence, and with vapes other substances in the aerosol.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'Gone without smoke', items: ['Burning tobacco', 'Smoke'] },
      { title: 'Still there', items: ['Nicotine', 'The pull of dependence', 'Other substances in vape aerosol'] },
    ],
  },
  {
    id: 'athle.visual.cannabis-sport-skills', evidenceClass: 'concept', chartType: 'columns',
    title: 'What a sport asks, what cannabis slows',
    caption: 'A teaching model: the skills a session or a drive needs are the ones cannabis impairs.',
    altText: 'Two columns. What training and driving ask: attention, coordination, quick reactions, good decisions. What cannabis impairs for hours: the same four.',
    sourceIDs: [], claimIDs: [],
    columns: [
      { title: 'What training and driving ask', items: ['Attention', 'Coordination', 'Quick reactions', 'Good decisions'] },
      { title: 'What cannabis impairs for hours', items: ['Attention', 'Coordination', 'Reaction time', 'Judgement'] },
    ],
  },
];

export const SUB_AFTER_A_LAPSE = {
  id: 'sub-after-a-lapse', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Asking for help after a slip', subcategory: 'substances', minutes: 6, stage: 'apply', age: all,
  concepts: ['substances.asking-for-help-after-a-lapse'], safetyTags: ['substances'],
  tags: ['substances', 'help', 'nicotine'], related: ['sub-saying-no', 'sub-nicotine', 'sub-alcohol'],
  blocks: [
    opening('Maybe you said yes to something you meant to say no to, or something you’d stopped started again. That moment is information about a situation, not a verdict on who you are. The next step can be small.'),
    explain('A slip is not an identity', 'People who try to change a habit often have setbacks along the way. A slip tells you something useful: where you were, who you were with, how you felt, what made it easy. That is what you need to plan the next time. Calling yourself weak or hopeless doesn’t make the next time easier; understanding what happened can.'),
    explain('Help comes in sizes', 'Asking for help doesn’t have to mean telling everyone everything. It can be one question to a doctor, a school nurse or counsellor, a helpline, or a quit program. You choose how much to share and when. A good first question is often about privacy itself: “What stays between us, and when would you have to tell someone?” Rules about confidentiality differ by country and age, so asking first is fair and sensible.'),
    evidence('Support helps people quit', 'In a trial with 1,503 US teenagers aged 13 to 17 who vaped and wanted to quit, those who got a free text-message support program were more likely to report not vaping seven months later: 37.8 % versus 28.0 % of those who only answered surveys (relative risk 1.35, 95 % CI 1.17–1.57). Quitting was self-reported, it was one program in one country, and everyone in it already wanted to quit.',
      ['teen-vaping-text-support'], { simple: 'Teenagers who had support to quit vaping did better than those who tried without it.' }),
    visual('quit-support'),
    evidence('Why nicotine is hard to stop', 'Nicotine is addictive and can harm the developing teenage brain. Finding it hard to stop is what addiction does; it says nothing about how strong or good a person is.',
      ['nicotine-youth'], { cls: 'guidance', simple: 'Nicotine is addictive. Struggling to stop isn’t a weakness.' }),
    visual('after-a-lapse'),
    example('A made-up evening', 'Kai, 16, stopped vaping a month ago. At a party, a friend passes one over and Kai takes it. The next morning Kai feels like the whole month was wasted. It wasn’t: Kai now knows that parties with that group, late at night, are the hard moment. Kai asks the school nurse one question, what stays private, and then about quit support. Next time, Kai plans a lift home and a sentence to say.'),
    rule('What ATHLE never does', 'Nothing in this lesson asks whether you use anything, and nothing you think or answer here is saved or sent to a parent, coach or anyone else. Your plan and your twin never use it.'),
    scenario([
      node('a', 'A teammate tells you they started vaping again after quitting and feel like a failure. What helps most?', [
        ['“That sounds hard. One slip doesn’t undo what you did. Do you want to find out what support there is?”', 'best', 'You treat the slip as information and point to support, without shame.'],
        ['“Then you were never really serious.”', 'unsafe', 'Shame makes asking for help harder and explains nothing.'],
        ['“I’ll tell the coach so they can sort it out.”', 'more_info', 'If there is no danger, it is their choice who to tell. Offer to help them find support instead.'],
      ], 'b'),
      node('b', 'You want to ask a professional about quitting but worry your parents will be told. What could you do first?', [
        ['Ask the doctor, nurse or helpline at the start what stays private and when they would have to tell someone.', 'best', 'You get the answer you need before deciding what to share.'],
        ['Say nothing to anyone until it gets worse.', 'more_info', 'Waiting is understandable, but support works better earlier, and asking about privacy costs nothing.'],
      ]),
    ]),
    safety('If you or a friend are in danger after using something, such as not waking up, breathing strangely or being seriously unwell, call your local emergency number. If you are struggling and want to talk to someone, Campus can show you support options.', 'support'),
    retrieve('What is one confidential question you could ask a qualified professional?', 'For example: “What stays between us, and when would you have to tell someone?” or “What support is there to help me stop?” You choose how much more to share.', 'If I ask for help, everyone will find out.'),
    reflect('If you ever needed support with something like this, who is one person or service you could ask? You don’t need to write it down; nothing is saved.', { sensitivity: 'sensitive' }),
    closing('Asking for help after a slip is a practical next step, and it is still a step forward.'),
  ],
};

export const SUB_ALCOHOL = {
  id: 'sub-alcohol', revision: 2, replaces: 'sub-alcohol', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Alcohol and decisions', subcategory: 'substances', minutes: 7, stage: 'apply', age: all,
  concepts: ['substances.alcohol-and-decisions'], safetyTags: ['substances'],
  tags: ['substances', 'alcohol', 'decisions', 'safety'], related: ['sub-alcohol-recovery', 'sub-saying-no', 'sub-after-a-lapse'],
  changeSummary: 'Rewritten around decisions and safety: what alcohol does to judgement and coordination, why a ride home is the decision to plan, and what to do when someone can’t be woken. The early-start survey is kept as an association with its real figures (14 or younger versus 20 or older, not before 15 versus 21) and its limits. No recovery percentage and no “safe amount”.',
  blocks: [
    opening('Most of what goes wrong around alcohol isn’t about the drink itself. It is a decision made while judgement is blurred: getting into the wrong car, leaving a friend alone, doing something risky that seemed fine at the time. The useful skill is planning those decisions before anyone drinks.'),
    explain('What alcohol changes', 'Alcohol slows the brain down. Within minutes it changes judgement, reaction time, balance and mood, and the person drinking is often the last to notice. That is why decisions made later in an evening deserve a plan made earlier, when everyone is clear-headed.'),
    evidence('Judgement and coordination', 'US government guidance on alcohol overdose explains that drinking too much too fast can seriously impair coordination, decision-making and impulse control, and that even small rises in blood alcohol can cloud judgement and raise the risk of injuries such as falls or car crashes. It names teenagers and young adults who drink as being at particular risk of overdose. It is guidance, not a measured effect for any one person, and it gives no safe amount.',
      ['alcohol-judgement-coordination'], { cls: 'guidance', simple: 'Alcohol blurs judgement and coordination, which is why the ride home needs a plan.' }),
    explain('The decision to plan: getting home', 'The most important alcohol decision for most teenagers is not whether to drink but how everyone gets home. A driver who has been drinking can feel fine and still be impaired. Agree before the evening who is driving and that they stay sober, save a parent’s or taxi number, and know that staying over or calling for a lift is always allowed. A plan made in advance means nobody has to argue with a friend at midnight.'),
    visual('alcohol-two-paths'),
    evidence('When it becomes an emergency', 'Blood alcohol can keep rising after someone stops drinking or passes out, so “sleeping it off” isn’t safe. Someone who can’t be woken or is breathing abnormally needs emergency help, not a quiet room. Cold showers, coffee and walking don’t reverse an overdose. Call emergency services at once, don’t leave the person alone, and if they are lying down, roll them onto their side.',
      ['alcohol-overdose-emergency', 'alcohol-bac-keeps-rising'], { cls: 'guidance', simple: 'Someone who can’t be woken after drinking needs emergency help now.' }),
    evidence('Why age is part of the picture', 'In a 1992 US survey of 27,616 adult current and former drinkers, lifetime alcohol dependence was more than 40 % among people who had started drinking at 14 or younger and roughly 10 % among those who started at 20 or older; after adjusting for other factors, the odds fell by 14 % with each later year of starting. This is an association from adults remembering when they started, not proof that the early start caused it, and it can’t predict what happens to you.',
      ['alcohol-early-start-association'], { simple: 'People who started drinking young were more often dependent later. It is a link, not a fate.' }),
    rule('In ATHLE', 'Drinking is illegal under 18 in most countries, and many teams have their own rules. Nothing in this lesson asks whether you drink, and nothing you think or answer here is saved or sent to a parent, coach or anyone else.'),
    example('A made-up Saturday', 'Lena, 17, goes to a party after a tournament. Before leaving home she agreed with her friend Jonas that he drives and stays sober, and her dad knows he might get a call. At eleven, Jonas has had two beers after all and says he’s fine to drive. Lena doesn’t argue about the beers; she says “Dad’s picking us up, it’s already sorted” and calls. Later a boy from the other team can’t be woken on the sofa. Lena’s friend calls the emergency number while Lena stays with him, rolled onto his side, until help arrives.'),
    scenario([
      node('a', 'After a party, a teammate who has been drinking offers to drive you and two others home. He says he feels fine. What do you do?', [
        ['Say no to the ride and arrange another: a parent, a taxi, a sober driver or staying over. Offer the same to the others.', 'best', 'Feeling fine isn’t the same as being able to drive. A safe ride protects everyone in the car and him too.'],
        ['Go with him but ask him to drive slowly.', 'unsafe', 'Driving slower doesn’t fix blurred judgement or slow reactions.'],
        ['Take his keys and drive yourself, even though you’ve had a drink too.', 'unsafe', 'Then two people are impaired, and one of them is driving.'],
      ], 'b'),
      node('b', 'Before the next party, what one thing would make that moment easier?', [
        ['Agree on the ride home before the evening starts, and save a number you can call at any hour.', 'best', 'A plan made while everyone is clear-headed means nobody has to win an argument later.'],
        ['Decide you’ll sort it out on the night.', 'more_info', 'That leaves the decision to the moment when judgement is worst.'],
      ], 'c'),
      node('c', 'A friend has passed out and you can’t wake her. Her breathing looks slow. Someone says to let her sleep it off. What now?', [
        ['Call emergency services now, stay with her, and roll her onto her side.', 'best', 'Someone who can’t be woken is an emergency; blood alcohol can still be rising.'],
        ['Let her sleep and check in the morning.', 'unsafe', 'Unconscious is not asleep. Waiting can cost the time that matters.'],
        ['Give her coffee and a cold shower.', 'unsafe', 'Neither reverses an overdose, and both can make things worse.'],
      ]),
    ]),
    safety('If someone can’t be woken, is breathing slowly or strangely, has a seizure or is vomiting while barely conscious, call your local emergency number now and stay with them. Getting help matters more than anyone getting into trouble.', 'emergency'),
    retrieve('A teammate offers to drive after drinking. What safe alternative can you arrange?', 'A parent or another adult, a taxi or ride service, a driver who hasn’t drunk at all, or staying where you are. Best of all: agree on it before the evening starts.',
      'If he says he feels fine, he can drive.'),
    reflect('Who is one person you could call for a lift at any hour, no questions asked? You don’t need to write it down; nothing is saved.', { sensitivity: 'sensitive' }),
    closing('You don’t have to win an argument at midnight. Plan the ride home early, and call for help the moment someone can’t be woken.'),
  ],
};

export const SUB_NICOTINE = {
  id: 'sub-nicotine', revision: 2, replaces: 'sub-nicotine', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Nicotine and dependence', subcategory: 'substances', minutes: 7, stage: 'understand', age: all,
  concepts: ['substances.nicotine-and-dependence'], safetyTags: ['substances'],
  tags: ['substances', 'nicotine', 'dependence', 'support'], related: ['sub-vapes-pouches', 'sub-after-a-lapse', 'sub-saying-no'],
  changeSummary: 'Rewritten around how dependence works and how to support someone without shame. Vapes and pouches moved to their own lesson (sub-vapes-pouches). Dropped two unsourced lines: that a pod or pouch can hold as much nicotine as a pack, and the carbon-monoxide explanation. Keeps “a teenage brain gets hooked more easily” (now sourced) and the pouch example.',
  blocks: [
    opening('People often talk about nicotine as if quitting were just a matter of willpower. It isn’t. Dependence is something nicotine does to a brain, and understanding how it works makes it easier to support someone, including yourself, without shame.'),
    explain('How dependence builds', 'Nicotine gives a short lift. When it wears off, the body notices: restlessness, irritability, trouble focusing, a strong urge for more. Taking nicotine again removes those feelings, so it seems to help, when it mostly fixes a gap it created. Repeat that often enough and the brain adapts to expect it. That loop is dependence. It says nothing about how good, strong or disciplined someone is.'),
    visual('nicotine-loop'),
    evidence('Why it happens to young people', 'US government guidance says nicotine is addictive and can harm the developing teenage brain, and that a brain still developing can get addicted more easily than an adult’s. Over time nicotine changes how the brain works, so that it can seem you need it just to feel okay; craving brings anxiety, irritability and trouble concentrating or sleeping. The same guidance notes that most young people don’t vape and that most students who vape want to quit.',
      ['nicotine-youth', 'nicotine-feel-okay'], { cls: 'guidance', simple: 'Nicotine is addictive, more easily for a young brain. Most young people who use it want to stop.' }),
    evidence('Sooner than people expect', 'A one-year study followed 681 seventh-graders aged 12–13. Of the 95 who started smoking now and then, 60 (63 %) reported at least one symptom of dependence, such as craving or finding it hard to stop, and 22 % of the starters had one within four weeks of smoking monthly; most had a symptom before they ever smoked daily. It studied cigarettes, not vapes or pouches, in one US region around the year 2000, so it shows that dependence can start early, not how likely it is for anyone today.',
      ['nicotine-dependence-early-symptoms'], { simple: 'Signs of dependence can appear within weeks of occasional use, before anyone uses daily.' }),
    explain('Support works better than shame', 'Telling someone they are weak or disgusting doesn’t loosen the loop; it makes them hide it and ask for help later. What helps is treating it as something that happened to them, which it partly is: listening, not lecturing, and pointing to real support. Quitting is hard for almost everyone, so a slip is part of the process, not the end of it.'),
    evidence('Support helps people quit', 'In a trial with 1,503 US teenagers who vaped and wanted to quit, those who got a free text-message support program were more likely to report not vaping seven months later than those who only answered surveys (relative risk 1.35, 95 % CI 1.17–1.57). It was self-reported, one program in one country, and everyone in it already wanted to quit.',
      ['teen-vaping-text-support'], { simple: 'Teenagers with quit support did better than those who tried alone.' }),
    example('A made-up season', 'Mats, 16, started using pouches because older players on his hockey team did. By spring he needed one before every practice and felt restless and snappy without it. A teammate noticed and said, “You seem wound up when you don’t have one. Want to look at how to stop together?” Mats felt relief rather than shame. He talked to his doctor, used a quit program on his phone and told one friend his plan. The first two weeks were the hardest, and he slipped once at a tournament. He counted it as information about tournaments, not a reason to give up.'),
    rule('In ATHLE', 'Nothing in this lesson asks whether you use nicotine, and nothing you think or answer here is saved or sent to a parent, coach or anyone else. Your plan and your twin never use it.'),
    scenario([
      node('a', 'A teammate who uses pouches every day says, “I could stop any time, I just don’t want to.” Others laugh at him. What helps most?', [
        ['Later, in private: “Seems like it’s got a hold on you. If you ever want to stop, I’ll help you find something that works.”', 'best', 'Private, calm and practical: it leaves the door open without shaming him in front of the team.'],
        ['Join in: tell him he’s an addict in front of everyone.', 'unsafe', 'Public shame makes people defend the habit and hide it.'],
        ['Say nothing ever; it’s his business.', 'reasonable', 'It is his choice. A quiet offer of support costs little, though, and he may take it later.'],
      ], 'b'),
      node('b', 'He tries to stop and is irritable and can’t focus at practice for a few days. A coach asks what’s wrong with him. What fits?', [
        ['Let him decide what to tell the coach, and remind him that this feeling usually passes and support makes it easier.', 'best', 'Withdrawal is temporary and common. It’s his story to share, and encouragement keeps him going.'],
        ['Tell the coach he’s withdrawing from nicotine.', 'more_info', 'Unless someone is in danger, it isn’t yours to share. Ask him first.'],
        ['Tell him that if it feels this bad he should just keep using.', 'unsafe', 'The bad days are the loop letting go; they don’t mean quitting is wrong.'],
      ]),
    ]),
    safety('If you or a friend want to talk to someone about nicotine or anything else, Campus can show you support options. Feeling unwell after a large amount of nicotine, especially a young child swallowing liquid or pouches, is an emergency: call your local emergency or poison number.', 'support'),
    retrieve('How can a teammate offer support rather than shame?', 'Talk privately, describe what you notice without labels, listen more than lecture, offer to help find support, and treat a slip as part of quitting, not proof of failure.',
      'People who can’t stop just don’t want it enough.'),
    reflect('If someone you care about wanted to stop something hard, what is one thing you could say that would help rather than shame? Nothing is saved.', { sensitivity: 'sensitive' }),
    closing('Dependence is a loop, not a character flaw. Support loosens it; shame tightens it.'),
  ],
};

export const SUB_VAPES_POUCHES = {
  id: 'sub-vapes-pouches', revision: 1, publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Vapes and pouches: smoke-free isn’t risk-free', subcategory: 'substances', minutes: 6, stage: 'compare', age: all,
  concepts: ['substances.vapes-and-pouches'], safetyTags: ['substances'],
  tags: ['substances', 'nicotine', 'vaping', 'pouches'], related: ['sub-nicotine', 'sub-saying-no', 'sub-after-a-lapse'],
  blocks: [
    opening('Vapes and nicotine pouches are often sold as the clean, modern option: no smoke, no smell, sweet flavours, easy to hide. Some of that is true. The question for someone who doesn’t use nicotine at all is a different one: less harmful than what?'),
    explain('Two different comparisons', 'For an adult who already smokes, switching to a product without smoke can mean less exposure to the burning tobacco that does much of the damage. That is a comparison between two nicotine products. For a young person who uses nothing, the real comparison is a pouch or vape against using nothing at all, and against that, both add nicotine and its pull, and vapes add an aerosol in the lungs.'),
    visual('smoke-free-not-risk-free'),
    evidence('What is in a vape', 'US government guidance on youth vaping says vape aerosol is not harmless water vapour. Most vapes contain nicotine, and the aerosol can carry other harmful substances, including chemicals known to cause cancer, and tiny particles that can harm the lungs. It says it isn’t safe for young people to use any tobacco product that contains nicotine, vapes included. This is guidance, not a measured risk for any one person.',
      ['vape-aerosol-not-harmless', 'nicotine-youth'], { cls: 'guidance', simple: 'A vape cloud isn’t water vapour, and nicotine isn’t safe for young people in any form.' }),
    evidence('Pouches: lower than cigarettes is not safe', 'In 2025 the US FDA allowed one brand of nicotine pouches to be sold to adults 21 and older. It said they have substantially lower amounts of harmful constituents than cigarettes and most smokeless tobacco, and in the same announcement that this doesn’t make them safe or FDA approved, that there is no safe tobacco product, and that youth should not use tobacco products. In its 2024 youth survey, 1.8 % of US middle and high school students said they currently used pouches. The comparison was with cigarettes, not with using nothing.',
      ['pouches-lower-not-safe'], { cls: 'guidance', simple: 'Regulators called pouches less harmful than cigarettes and, in the same breath, not safe, and not for young people.' }),
    explain('Why sport makes these common', 'Pouches and vapes travel well in a kit bag, leave no smell in the changing room, and in some teams older players use them openly. That makes them feel normal and harmless. Neither is a reason to think the nicotine works differently: the loop of lift, wearing off and craving is the same whatever it comes in.'),
    rule('In ATHLE', 'Nothing in this lesson asks whether you use anything, and nothing you think or answer here is saved or sent to anyone. Your plan and your twin never use it.'),
    example('A made-up bus ride', 'On the way to an away game, an older player offers Emil, 15, a pouch: “It’s not smoking, it’s basically nothing, everyone does it.” Emil has never used nicotine. He thinks about it this way: compared with smoking, maybe less bad; compared with what he does now, which is nothing, it only adds something that is hard to stop. He says, “Nah, I’m good,” and puts his headphones back in. Nobody mentions it again.'),
    scenario([
      node('a', 'A friend who has never used nicotine says vaping is fine because “it’s only water vapour and flavour”. What is accurate?', [
        ['Most vapes contain nicotine, and the aerosol carries other harmful substances too; it isn’t just water.', 'best', 'That is what the guidance says, without exaggerating.'],
        ['One puff will ruin your lungs forever.', 'more_info', 'That overstates it, and scare stories tend to backfire. The accurate point is that it isn’t harmless.'],
        ['He’s right if it’s a nicotine-free flavour.', 'more_info', 'Most vapes do contain nicotine, and the aerosol itself isn’t just water either.'],
      ], 'b'),
      node('b', 'An older teammate says pouches are “approved” now, so they must be safe. What fits?', [
        ['The regulator said they are lower in harmful substances than cigarettes, and also that they are not safe and not for young people.', 'best', 'Both halves of the statement matter; less harmful than cigarettes is a comparison for adult smokers.'],
        ['Approved means safe, so there’s no reason not to.', 'unsafe', 'The regulator said explicitly that the decision doesn’t make them safe.'],
      ]),
    ]),
    retrieve('Does smoke-free mean risk-free?', 'No. Taking away the smoke removes the burning, but the nicotine and its pull stay, and vapes add other substances in the aerosol. “Less harmful than cigarettes” is a comparison for smokers, not for someone who uses nothing.',
      'If something is less harmful than cigarettes, it is safe.'),
    reflect('When someone says a product is “basically nothing”, what question could you ask yourself? Nothing is saved.'),
    closing('Less harmful than smoking and harmless are different claims. For someone who uses nothing, the safest comparison is still nothing.'),
  ],
};

export const SUB_CANNABIS = {
  id: 'sub-cannabis', revision: 2, replaces: 'sub-cannabis', publish: 'held_domain_review', reviewState: 'source_checked',
  title: 'Cannabis and coordination', subcategory: 'substances', minutes: 7, stage: 'understand', age: all,
  concepts: ['substances.cannabis-and-coordination'], safetyTags: ['substances'],
  tags: ['substances', 'cannabis', 'coordination', 'safety'], related: ['sub-saying-no', 'sub-after-a-lapse', 'su-risks'],
  changeSummary: 'Rewritten around the acute effects that matter in sport and on the road: attention, coordination, reaction time, for hours. Adds a meta-analysis that keeps the long-term story honest (a small difference that shrinks after a few days without use) and keeps the youth-specific caution. Dropped the unsourced potency trend and “banned in competition” as a fixed fact; anti-doping rules are now taught as date- and sport-dependent.',
  blocks: [
    opening('Sport runs on attention, timing and quick decisions. Those are exactly the skills cannabis slows down, and the effect lasts longer than many people expect.'),
    explain('What it does in the moment', 'THC, the part of cannabis that makes people high, acts on the brain systems that handle attention, coordination, memory and timing. In the hours after use, people react later, track a moving ball or car less well and judge distances and risks worse, often while feeling relaxed and confident. That gap between how impaired someone is and how impaired they feel is what makes training, contact sport, climbing, swimming and driving risky.'),
    visual('cannabis-sport-skills'),
    evidence('For how long, and why age matters', 'Health Canada’s facts for youth say cannabis lowers concentration and attention, impairs coordination and slows reaction time. Depending on how and how much is used, the effects can last at least six hours or longer, and using it and driving raises the risk of a crash. It says young people are more likely to be harmed because the brain keeps developing until around the age of 25, and that regular use starting in the teens goes with a higher chance of addiction and mental-health problems. This is guidance; short-term impairment and long-term links are different things.',
      ['cannabis-impairment', 'cannabis-hours-driving'], { cls: 'guidance', simple: 'Cannabis slows attention, coordination and reactions for hours, and young brains are more vulnerable.' }),
    evidence('What the long-term studies show', 'A meta-analysis of 69 studies compared 2,152 adolescents and young adults who used cannabis frequently or heavily with 6,575 who barely used it. Users scored a little lower on thinking tests (d −0.25, 95 % CI −0.32 to −0.17). In the 15 studies that required more than 72 hours without use, the difference was not clearly different from 0, which suggests much of it reflects recent use or withdrawal. These were cross-sectional studies, so they can’t show cause, and they didn’t look at psychosis or other mental-health outcomes.',
      ['cannabis-cognition-youth'], { simple: 'Long-term differences in thinking were small and mostly faded after a few days without use; the acute effects are the clearer risk.' }),
    explain('Why both points matter', 'Being accurate cuts both ways. Cannabis doesn’t make every user permanently slower, and scare stories that say so make people stop listening. It does impair the skills sport and driving need for hours after use, and young people carry more of the risk. Training, competing or driving while impaired puts you and others in danger, whatever you feel like at the time.'),
    evidence('Anti-doping rules', 'If you compete under anti-doping rules, what is banned depends on the date, the substance, how it is taken and the sport, and the list changes between years. Only the current official list can answer whether something is allowed; a lesson can’t.',
      ['anti-doping-current-list'], { cls: 'guidance', simple: 'Anti-doping rules change; check the current official list.' }),
    rule('In ATHLE', 'Nothing in this lesson asks whether you use anything, and nothing you think or answer here is saved or sent to a parent, coach or anyone else. If you ever train feeling off or unsteady for any reason, the check-in is the place to say so, and pain or a head knock always stops the session.'),
    example('A made-up evening', 'Jay, 18, is at a friend’s place on a Friday night when someone passes a joint around. Jay has an early lifting session and a game on Sunday. He passes it on without a speech: “Not this weekend.” Later, the friend who offered says he’ll drive everyone to get food. Jay knows the effects last hours and the friend still looks slow, so he suggests ordering in. When the friend insists, Jay calls his sister for a lift.'),
    scenario([
      node('a', 'A teammate used cannabis a couple of hours ago and wants to join a training session with heavy lifts and sprints. He says he feels great. What fits?', [
        ['Suggest he sits this one out or does nothing risky; feeling great doesn’t mean his coordination and reactions are normal.', 'best', 'Impairment lasts hours and people often feel more capable than they are; heavy bars and sprints leave no room for slow reactions.'],
        ['Let him lift; it’s his body.', 'more_info', 'Others spot him and play alongside him, so it isn’t only his risk.'],
        ['Tell the whole team what he did.', 'more_info', 'The safety point is not training impaired. Shaming him publicly doesn’t make anyone safer.'],
      ], 'b'),
      node('b', 'Later, he offers to drive you home. He used cannabis earlier and says he’s fine now. What do you do?', [
        ['Say no and arrange another way home: a parent, a taxi, a sober driver or staying over.', 'best', 'Cannabis raises the risk of a crash, and feeling fine doesn’t show you’re unimpaired.'],
        ['Go with him if he drives slowly.', 'unsafe', 'Driving slowly doesn’t fix slow reactions or poor judgement.'],
      ]),
    ]),
    safety('If someone is very confused, has chest pain, a racing heart, is panicking badly or can’t be woken after using something, call your local emergency number. If you want to talk to someone about cannabis, Campus can show you support options.', 'emergency'),
    retrieve('Why is training or driving while impaired unsafe?', 'Cannabis slows attention, coordination and reaction time for hours, often while the person feels fine. A sport or a road that needs fast, accurate responses then puts them and others at risk.',
      'If I feel relaxed and confident, I’m safe to train or drive.'),
    reflect('What could you say if someone wanted you to train or ride with them while impaired? Nothing is saved.', { sensitivity: 'sensitive' }),
    closing('The clearest cannabis risk in sport is the next few hours. Don’t train, compete or drive impaired, and don’t ride with someone who is.'),
  ],
};

export default {
  sources, claims, visuals,
  lessons: [SUB_AFTER_A_LAPSE, SUB_ALCOHOL, SUB_NICOTINE, SUB_VAPES_POUCHES, SUB_CANNABIS],
};
