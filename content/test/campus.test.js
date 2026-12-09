import assert from 'node:assert/strict';
import { test } from 'node:test';
import { BATCHES, CLAIMS, SOURCES, VISUALS, WORKED_LESSONS } from '../src/campus/all.js';
import { CONCEPTS } from '../src/campus/curriculum.js';
import { campusManifest, campusPayload, campusRelease, existingLessonIDs, LESSONS, tableFor, validateCampus } from '../src/campus/index.js';
import { validateClaims, validateLessons, validateSources, validateVisuals } from '../src/campus/validate.js';

const known = existingLessonIDs(new URL('../../app/Shared/Sources', import.meta.url).pathname);
const clone = (x) => structuredClone(x);
const claim = (id) => CLAIMS.find((c) => c.id === `athle.claim.${id}`);
const visual = (id) => VISUALS.find((v) => v.id === `athle.visual.${id}`);

test('the Campus pack validates against the app’s real lessons', () => {
  assert.equal(known.size >= 125, true);
  assert.deepEqual(validateCampus({ knownLessonIDs: known }), []);
});

test('the first batch has 40 sources and the curriculum 156 concepts in 11 subcategories', () => {
  const batchSources = Object.values(BATCHES).reduce((n, b) => n + b.sources.length, 0);
  assert.equal(SOURCES.length - batchSources, 40);
  assert.equal(CONCEPTS.length, 156);
  assert.equal(new Set(CONCEPTS.map((c) => c.subcategory)).size, 11);
  assert.equal(WORKED_LESSONS.length, 18);
  assert.equal(new Set(SOURCES.map((s) => s.id)).size, SOURCES.length);
});

test('MCII point and interval are exact; the adjusted estimate is a labelled sensitivity analysis', () => {
  const e = claim('mcii-goal-attainment').effect;
  assert.deepEqual([e.value, e.interval.lower, e.interval.upper, e.interval.type], [0.336, 0.229, 0.443, 'confidence']);
  const s = claim('mcii-trim-and-fill');
  assert.equal(s.sensitivityOf, 'athle.claim.mcii-goal-attainment');
  assert.deepEqual([s.effect.value, s.effect.interval.lower, s.effect.interval.upper], [0.242, 0.143, 0.342]);
  assert.equal(visual('mcii-interval').panels[0].rows[1].sensitivity, true);
});

test('protein outcomes keep separate panels and units', () => {
  const v = visual('protein-panels');
  assert.equal(v.panels.length, 2);
  assert.deepEqual(v.panels.map((p) => p.units), ['kg', 'kg']);
  assert.deepEqual(v.panels.map((p) => p.rows.length), [1, 1]);
});

test('a ratio’s null line is 1 on a log scale; a standardised difference’s is 0', () => {
  for (const p of visual('injury-subgroups').panels) { assert.equal(p.nullValue, 1); assert.equal(p.scale, 'log'); }
  assert.equal(visual('plyometric-jump').panels[0].nullValue, 0);
  assert.equal(claim('injury-prevention-strength').effect.nullValue, 1);
});

test('a missing N is null with a reason, never 0', () => {
  const e031 = SOURCES.find((s) => s.id === 'E031');
  assert.equal(e031.participantCount, null);
  assert.equal(e031.participantCountMissing, 'not_extracted');
  const bad = clone(SOURCES); bad.find((s) => s.id === 'E031').participantCount = 0; bad.find((s) => s.id === 'E031').participantCountMissing = null;
  assert.match(validateSources(bad).join('\n'), /never 0/);
});

test('119 of 467 is 25.5 % of those recruited, not of those who installed', () => {
  const table = tableFor(visual('phone-block-funnel'));
  assert.deepEqual(table.rows.at(-1), ['Met the compliance rule', '119', '25.5 %']);
  assert.equal(claim('phone-block-compliance').effect.denominatorScope, 'recruited');
});

test('the illustrative HRV week is synthetic, cites nothing and has a gap', () => {
  const v = visual('hrv-missing-day');
  assert.equal(v.synthetic, true);
  assert.deepEqual(v.claimIDs, []);
  assert.equal(v.points[2].value, null);
  assert.match(v.caption, /illustrative/i);
});

test('the validator catches broken evidence', () => {
  const claims = clone(CLAIMS);
  claims.find((c) => c.id.endsWith('mcii-goal-attainment')).effect.interval.lower = 0.5;
  assert.match(validateClaims(claims).join('\n'), /contain its point/);
  const ratio = clone(CLAIMS);
  ratio.find((c) => c.id.endsWith('injury-prevention-strength')).effect.nullValue = 0;
  assert.match(validateClaims(ratio).join('\n'), /ratio is 1/);
  const visuals = clone(VISUALS);
  visuals.find((v) => v.id.endsWith('mcii-interval')).panels[0].rows[0].value = 0.34;
  assert.match(validateVisuals(visuals).join('\n'), /digit for digit/);
  const caption = clone(VISUALS);
  caption.find((v) => v.id.endsWith('hrv-missing-day')).caption = 'Seven mornings.';
  assert.match(validateVisuals(caption).join('\n'), /illustrative/);
});

test('the validator catches unsafe lessons', () => {
  const lessons = clone(LESSONS);
  delete lessons.find((l) => l.id === 'fuel-basics').publish;
  assert.match(validateLessons(lessons, { knownLessonIDs: known }).join('\n'), /stay unpublished until a domain review/);
  const numbers = clone(LESSONS);
  numbers.find((l) => l.id === 'sc-wish-plan').blocks.find((b) => b.type === 'evidence').text += ' It helped 40 % of people.';
  assert.match(validateLessons(numbers, { knownLessonIDs: known }).join('\n'), /the number 40 isn’t|the number 40 isn't/);
  const food = clone(LESSONS);
  food.find((l) => l.id === 'fuel-basics').blocks.find((b) => b.type === 'reflection').prompt = 'What did you eat today?';
  assert.match(validateLessons(food, { knownLessonIDs: known }).join('\n'), /never ask about food/);
  const shame = clone(LESSONS);
  shame[0].blocks[0].text = 'No excuses.';
  assert.match(validateLessons(shame, { knownLessonIDs: known }).join('\n'), /shaming/);
  const dup = clone(LESSONS);
  delete dup.find((l) => l.id === 'confidence').replaces;
  assert.match(validateLessons(dup, { knownLessonIDs: known }).join('\n'), /already used by an existing lesson/);
});

test('held lessons are validated but not shipped; the pack is canonical', () => {
  const payload = campusPayload();
  const ids = payload.lessons.map((l) => l.id);
  for (const held of ['fuel-basics', 'su-marketing', 'sub-saying-no']) assert.equal(ids.includes(held), false);
  const shipped = LESSONS.filter((l) => (l.publish ?? 'published') === 'published');
  assert.equal(ids.length, shipped.length);
  assert.equal(WORKED_LESSONS.filter((l) => ids.includes(l.id)).length, 15);
  const a = JSON.stringify(campusPayload()), b = JSON.stringify(campusPayload());
  assert.equal(campusManifest(a).sha256, campusManifest(b).sha256);
  for (const l of payload.lessons) {
    const own = LESSONS.find((x) => x.id === l.id);
    if (!own.evidenceNotApplicable) assert.equal(l.sourceIDs.length > 0, true, l.id);
  }
  assert.match(payload.reviewNote, /Not yet reviewed by an outside expert/);
});

test('docs/CAMPUS-STATUS.md is up to date with the content (run node scripts/campus-status.mjs)', async () => {
  const { campusStatusMarkdown } = await import('../scripts/campus-status.mjs');
  const fs = await import('node:fs');
  const written = fs.readFileSync(new URL('../../docs/CAMPUS-STATUS.md', import.meta.url), 'utf8');
  assert.equal(written, `${campusStatusMarkdown()}\n`);
});

test('release.json matches the pack (run npm run build and commit it)', () => {
  // The served pack is taken by the app only when its release is higher than the bundled one; a pack
  // change without a new release number would never reach phones that already have that number.
  const r = campusRelease(JSON.stringify(campusPayload()));
  assert.equal(r.stored.sha256, r.sha256, 'the Campus pack changed: npm run build raises content/src/campus/release.json');
  assert.equal(Number.isInteger(r.release) && r.release >= 1, true);
});
