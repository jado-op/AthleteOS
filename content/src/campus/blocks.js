/**
 * Small builders for Campus lesson blocks, so a lesson file reads like the lesson.
 * Each block says what kind of writing it is (`class`):
 *   original_writing  our own teaching or motivation (never given a source)
 *   illustrative      a made-up athlete or situation
 *   empirical         points at claims from studies (claimIDs required)
 *   guidance          points at claims from official guidance (claimIDs required)
 *   product_rule      how ATHLE itself works (a product decision, not a study)
 */

export const opening = (text) => ({ type: 'opening', class: 'original_writing', text });
export const explain = (heading, text, cls = 'original_writing') => ({ type: 'explanation', class: cls, heading, text });
export const example = (heading, text) => ({ type: 'example', class: 'illustrative', heading, text });
export const rule = (heading, text) => ({ type: 'explanation', class: 'product_rule', heading, text });
/** Evidence: what kind of research, who was studied, what it found, the limit. `simple` is the plain line every reader sees first. */
export const evidence = (heading, text, claimIDs, { simple, cls = 'empirical' } = {}) =>
  ({ type: 'evidence', class: cls, heading, text, claimIDs: claimIDs.map((id) => `athle.claim.${id}`), simple: simple ?? null });
export const visual = (id) => ({ type: 'visual', visualID: `athle.visual.${id}` });
export const scenario = (nodes, { personalRoute = null } = {}) => ({ type: 'scenario', class: 'illustrative', nodes, personalRoute });
/** One step of a scenario. choices: [text, verdict, why]; verdict best | reasonable | more_info | unsafe. */
export const node = (id, prompt, choices, next = null) => ({
  id, prompt, next,
  choices: choices.map(([text, verdict, why]) => ({ text, verdict, why })),
});
export const retrieve = (prompt, reveal, misconception = null) =>
  ({ type: 'retrieval', prompt, responseMode: 'think_then_reveal', reveal, misconception });
export const reflect = (prompt, { sensitivity = 'personal' } = {}) =>
  ({ type: 'reflection', prompt, sensitivity, persistenceDefault: 'not_saved', canSkip: true });
export const safety = (text, route) => ({ type: 'safety', class: 'product_rule', text, route });
export const closing = (text) => ({ type: 'closing', class: 'original_writing', text });
