/**
 * Campus expansion batch: substances. Lessons, plus the sources, claims and visuals
 * only they use. Source ids for this file: E180–E209 (batches/README.md).
 *
 * Every source below was checked on 9 December 2026 against its own abstract (the url
 * in the record), including its erratum. No lesson asks whether the reader uses anything.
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

export default {
  sources, claims, visuals,
  lessons: [SUB_AFTER_A_LAPSE],
};
