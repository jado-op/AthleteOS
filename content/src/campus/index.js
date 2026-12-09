/**
 * Campus evidence pack: the worked lessons, their claims, sources and visuals,
 * validated and compiled into one canonical JSON the app bundles (offline, always).
 */
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { CLAIMS, LESSONS, SOURCES, VISUALS } from './all.js';
import { CONCEPTS } from './curriculum.js';
import { SUBCATEGORIES } from './taxonomy.js';
import { validateClaims, validateCurriculum, validateLessons, validateSources, validateVisuals } from './validate.js';

export { LESSONS };

/** Bump: patch for a copy edit, minor for a new compatible lesson, major for a schema change. */
export const CONTENT_VERSION = '1.0.0';
export const SCHEMA_VERSION = 1;
export const CHECKED = '2026-12-09';
export const REVIEW_NOTE = 'Sources checked on 9 December 2026. Not yet reviewed by an outside expert.';

/** Lesson ids the app already has (its Swift lessons), so merges and links can be checked. */
export function existingLessonIDs(swiftDir) {
  const ids = new Set();
  for (const file of fs.readdirSync(swiftDir).filter((f) => /^Campus.*\.swift$/.test(f))) {
    const text = fs.readFileSync(path.join(swiftDir, file), 'utf8');
    for (const m of text.matchAll(/\b(?:campusLesson|lesson)\("([a-z0-9-]+)"/g)) ids.add(m[1]);
  }
  return ids;
}

export function validateCampus({ knownLessonIDs = null } = {}) {
  const ids = knownLessonIDs ? new Set([...knownLessonIDs, ...LESSONS.map((l) => l.id)]) : null;
  return [
    ...validateSources(SOURCES),
    ...validateClaims(CLAIMS, SOURCES),
    ...validateVisuals(VISUALS, CLAIMS),
    ...validateLessons(LESSONS, { knownLessonIDs }),
    ...validateCurriculum(CONCEPTS, ids),
  ];
}

const fmt = (n) => (n === null || n === undefined ? '' : String(n));

/** The accessible fallback: every visual as a small text table. */
export function tableFor(v) {
  switch (v.chartType) {
    case 'interval':
      return { columns: ['Estimate', 'Value', 'Lower', 'Upper', 'Interval'],
        rows: v.panels.flatMap((p) => p.rows.map((r) => [`${p.label}: ${r.label}`, fmt(r.value), fmt(r.lower), fmt(r.upper), `95 % ${r.intervalType}`])) };
    case 'guidance':
      return { columns: ['Group', 'From', 'To'], rows: v.rows.map((r) => [r.label, `${r.lower} ${v.units}`, r.upper === null ? 'no upper limit' : `${r.upper} ${v.units}`]) };
    case 'counts':
      return { columns: ['Step', 'People', `Share of ${v.denominatorLabel}`],
        rows: v.rows.map((r) => [r.label, fmt(r.value), `${((r.value / v.denominator) * 100).toFixed(1)} %`]) };
    case 'series':
      return { columns: ['Day', `Value (${v.units})`, 'Note'], rows: v.points.map((p) => [p.label, p.value === null ? 'missing' : fmt(p.value), p.note ?? '']) };
    case 'iconArray':
      return { columns: ['Group', 'Marked', 'Out of'], rows: v.panels.map((p) => [p.label, fmt(p.marked), fmt(p.total)]) };
    case 'columns':
      return { columns: v.columns.map((c) => c.title), rows: [v.columns.map((c) => c.items.join('; '))] };
    case 'flow':
      return { columns: ['Step'], rows: [...v.steps.map((s) => [s.text ? `${s.title}: ${s.text}` : s.title]), ...(v.branches ?? []).map((b) => [`${b.label} → ${b.title}`])] };
    case 'cards':
      return { columns: ['Card', 'Example'], rows: v.cards.map((c) => [c.title, c.placeholder]) };
    case 'circles':
      return { columns: ['Role'], rows: v.labels.map((l) => [l]) };
    case 'pitch':
      return { columns: ['Player', 'Across', 'Up'], rows: v.players.map((p) => [p.label, fmt(p.x), fmt(p.y)]) };
    default:
      return { columns: [], rows: [] };
  }
}

/** Keys sorted, so the same content always gives the same bytes and hash. */
export function canonical(value) {
  if (Array.isArray(value)) return value.map(canonical);
  if (value && typeof value === 'object') {
    return Object.fromEntries(Object.keys(value).sort().map((k) => [k, canonical(value[k])]).filter(([, v]) => v !== undefined));
  }
  return typeof value === 'string' ? value.normalize('NFC') : value;
}

/** What the app ships: published lessons only, and only the claims, sources and visuals they use. */
export function campusPayload() {
  const published = LESSONS.filter((l) => (l.publish ?? 'published') === 'published');
  const claimIDs = new Set(), visualIDs = new Set();
  for (const l of published) for (const b of l.blocks) {
    if (b.type === 'evidence') b.claimIDs.forEach((id) => claimIDs.add(id));
    if (b.type === 'visual') visualIDs.add(b.visualID);
  }
  const visuals = VISUALS.filter((v) => visualIDs.has(v.id)).map((v) => ({ ...v, table: tableFor(v) }));
  for (const v of visuals) v.claimIDs.forEach((id) => claimIDs.add(id));
  const claims = CLAIMS.filter((c) => claimIDs.has(c.id));
  const sourceIDs = new Set([...claims.flatMap((c) => c.sourceIDs), ...visuals.flatMap((v) => v.sourceIDs)]);
  const lessons = published.map((l) => ({
    id: l.id, revision: l.revision, title: l.title, subcategory: l.subcategory, subcategoryTitle: SUBCATEGORIES[l.subcategory],
    minutes: l.minutes, minAge: l.age.minAge, stage: l.stage, tags: l.tags ?? [], related: l.related ?? [],
    merged: l.replaces !== undefined, changeSummary: l.changeSummary ?? null, reviewState: l.reviewState ?? 'source_checked',
    sourceIDs: [...new Set(l.blocks.filter((b) => b.type === 'evidence').flatMap((b) => b.claimIDs)
      .flatMap((id) => CLAIMS.find((c) => c.id === id).sourceIDs))].sort(),
    blocks: l.blocks,
  }));
  return canonical({
    schemaVersion: SCHEMA_VERSION, contentVersion: CONTENT_VERSION, checked: CHECKED, reviewNote: REVIEW_NOTE,
    lessons, claims, visuals, sources: SOURCES.filter((s) => sourceIDs.has(s.id)),
  });
}

/**
 * The served pack's order (owner, 2026-12-09: "ja" to a signed pack from the server, spec §7.10):
 * `release.json` holds the last release number and its pack's sha256. A pack whose sha256 differs is
 * the next release (stored + 1) — the same number in the app's bundle (CI) and on the server (Docker
 * build) for the same commit, so the app only takes a server pack that is really newer. The build
 * writes the new pair back; commit it (a test fails while it is stale).
 */
export const RELEASE_FILE = path.join(path.dirname(new URL(import.meta.url).pathname), 'release.json');

export function campusRelease(json) {
  const sha256 = crypto.createHash('sha256').update(json, 'utf8').digest('hex');
  const stored = JSON.parse(fs.readFileSync(RELEASE_FILE, 'utf8'));
  return { release: stored.sha256 === sha256 ? stored.release : stored.release + 1, sha256, stored };
}

export function campusManifest(json) {
  const payload = JSON.parse(json);
  const { release } = campusRelease(json);
  return {
    release, schemaVersion: SCHEMA_VERSION, contentVersion: CONTENT_VERSION,
    sha256: crypto.createHash('sha256').update(json, 'utf8').digest('hex'),
    bytes: Buffer.byteLength(json, 'utf8'),
    lessons: payload.lessons.length, held: LESSONS.length - payload.lessons.length,
    claims: payload.claims.length, sources: payload.sources.length, visuals: payload.visuals.length,
    concepts: CONCEPTS.length,
  };
}
