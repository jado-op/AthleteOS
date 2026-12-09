/**
 * Campus's four sections and eleven subcategories, as the app shows them
 * (`GrowArea` and `campusTopics` in app/Shared/Sources). The ids are the app's
 * topic ids; changing one would move athletes' progress, so they never change.
 */
export const SECTIONS = [
  { id: 'nutrition', title: 'Nutrition', subcategories: ['nutrition', 'supplements', 'substances'] },
  { id: 'recovery', title: 'Recovery', subcategories: ['sleep', 'body-signals', 'digital'] },
  { id: 'mental', title: 'Mental', subcategories: ['psychology', 'long-term'] },
  { id: 'training', title: 'Training', subcategories: ['training-science', 'injury-anatomy', 'tactics'] },
];

export const SUBCATEGORIES = {
  nutrition: 'Nutrition & hydration',
  supplements: 'Supplements & performance',
  substances: 'Alcohol, nicotine & co.',
  sleep: 'Sleep & recovery',
  'body-signals': 'Your body’s signals',
  digital: 'Digital performance',
  psychology: 'Sports psychology',
  'long-term': 'Self-coaching',
  'training-science': 'Training science',
  'injury-anatomy': 'Anatomy & movement',
  tactics: 'Sport IQ',
};

/** Topics whose lessons need an outside domain review before they're published (specification §10.1). */
export const HIGH_STAKES_TAGS = ['nutrition', 'supplements', 'substances', 'pain', 'emergency'];
