#!/usr/bin/env node
// The app's languages (owner, 2026-12-11). See app/Shared/Sources/Localization.swift for how lookup works.
//
//   node tools/l10n.mjs extract   collect every user-facing English sentence from the Swift sources → l10n/en.json
//                                 (and l10n/needs-tr.txt: interpolated sentences not yet written as tr("…"))
//   node tools/l10n.mjs status    per language: how many keys are translated, how many words are still open
//   node tools/l10n.mjs build     l10n/<lang>.json → app/<Target>/Resources/<lang>.lproj/Localizable.strings
//   node tools/l10n.mjs todo <lang> [n]   the next n open keys for a language (JSON, for translating in batches)
//   node tools/l10n.mjs batches <lang> <ui|content> <dir> [words]   open texts as numbered batch files to translate
//   node tools/l10n.mjs merge <lang> <ui|content> <dir>             read the translated .out.json files back
// extract also writes l10n/content-en.json: every shown text in the content JSON (lessons, guides, sports, exercise
// packs), translated in l10n/<lang>.content.json and built into the app's <lang>.lproj/Content.strings.
//
// l10n/<lang>.json is { "English key": "translation" }. A missing key falls back to English in the app.
import fs from 'node:fs';
import path from 'node:path';

const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const DIR = path.join(ROOT, 'l10n');
const LANGS = ['de', 'es', 'fr', 'pt-BR', 'it', 'ja'];
const SOURCES = ['app/Shared/Sources', 'app/ATHLE/Sources', 'app/ATHLEWatch/Sources', 'app/ATHLEWidget/Sources', 'app/ATHLEWatchWidget/Sources'];
// Targets whose bundle gets the .strings (Shared/Sources is compiled into each).
const TARGETS = ['app/ATHLE/Resources', 'app/ATHLEWatch/Resources', 'app/ATHLEWidget/Resources', 'app/ATHLEWatchWidget/Resources'];
// Word lists the parsers read (never shown), and Siri phrases (App Intents localize those themselves).
const SKIP_FILES = /(TellParser|TellSpelling|TellLexicon|TellModelReader|WorkoutVoice|ScheduleClassifier|AppShortcuts|Localization)\.swift$/;
// Intent titles and descriptions are looked up by iOS in Localizable.strings: extract them, but never wrap the Siri
// phrases ("\(.applicationName)" stays; their translations live in <lang>.lproj/AppShortcuts.strings, written by hand).
const SKIP_EXTRACT = /(TellParser|TellSpelling|TellLexicon|TellModelReader|WorkoutVoice|ScheduleClassifier|Localization)\.swift$/;

function swiftFiles(dir) {
  const abs = path.join(ROOT, dir);
  if (!fs.existsSync(abs)) return [];
  const out = [];
  for (const entry of fs.readdirSync(abs, { withFileTypes: true })) {
    const p = path.join(abs, entry.name);
    if (entry.isDirectory()) out.push(...swiftFiles(path.relative(ROOT, p)));
    else if (entry.name.endsWith('.swift')) out.push(p);
  }
  return out;
}

// A small Swift lexer: yields every string literal with its parts (text and interpolations), skipping comments.
function* literals(src) {
  let i = 0;
  const n = src.length;
  while (i < n) {
    const c = src[i];
    if (c === '/' && src[i + 1] === '/') { while (i < n && src[i] !== '\n') i++; continue; }
    if (c === '/' && src[i + 1] === '*') { const e = src.indexOf('*/', i + 2); i = e < 0 ? n : e + 2; continue; }
    if (c === '"') {
      const start = i;
      const multi = src.startsWith('"""', i);
      const res = readString(src, i, multi);
      i = res.end;
      yield { start, parts: res.parts, multi };
      continue;
    }
    i++;
  }
}

function readString(src, i, multi) {
  const parts = [];
  let text = '';
  i += multi ? 3 : 1;
  const n = src.length;
  while (i < n) {
    const c = src[i];
    if (multi ? src.startsWith('"""', i) : c === '"') { i += multi ? 3 : 1; break; }
    if (!multi && c === '\n') break;
    if (c === '\\') {
      const d = src[i + 1];
      if (d === '(') {
        // interpolation: balance parentheses, skipping nested strings
        let depth = 1; let j = i + 2;
        while (j < n && depth > 0) {
          if (src[j] === '"') { j = readString(src, j, src.startsWith('"""', j)).end; continue; }
          if (src[j] === '(') depth++;
          else if (src[j] === ')') depth--;
          j++;
        }
        parts.push({ text }); text = '';
        parts.push({ expr: src.slice(i + 2, j - 1) });
        i = j;
        continue;
      }
      const map = { n: '\n', t: '\t', '"': '"', '\\': '\\', "'": "'", '0': '\0' };
      if (d === 'u' && src[i + 2] === '{') {
        const e = src.indexOf('}', i);
        text += String.fromCodePoint(parseInt(src.slice(i + 3, e), 16));
        i = e + 1;
        continue;
      }
      text += map[d] ?? d;
      i += 2;
      continue;
    }
    text += c;
    i++;
  }
  parts.push({ text });
  return { parts: parts.filter((p) => p.expr !== undefined || p.text !== ''), end: i };
}

// What the code around a literal says it is for.
const CODE_CONTEXT = /(forKey|forResource|named|systemName|systemImageName|systemImage|imageName|identifier|kind|key|id|slug|suiteName|withExtension|ofType|keyPath|entityName|accessibilityIdentifier|scheme|path|url|URL|route|host|queryItem|Logger|subsystem|category|print|fatalError|precondition|assert|assertionFailure|NSLog|debugPrint|os_log|log|Notification\.Name|UTType|forHTTPHeaderField|httpMethod|format|dateFormat|regex|Regex|pattern|range\(of|hasPrefix|hasSuffix|contains|replacingOccurrences|components|split|lowercased\(\) ==|== |!= |case )\s*[:(]?\s*$/;

function looksHuman(s) {
  const t = s.trim();
  if (t.length < 2) return false;
  if (!/\p{L}/u.test(t)) return false;
  if (/^https?:|^mailto:|^tel:|^athle:|^athleteos:|^aos:|^[a-z]+:\/\//.test(t)) return false;
  if (/^[a-z0-9_.\-\/:+#]+$/.test(t)) return false;            // keys, slugs, symbols, paths
  if (/^[A-Z0-9_]+$/.test(t) && t.includes('_')) return false;   // REASON_CODES
  if (/^[a-z]+[A-Z][A-Za-z0-9]*$/.test(t)) return false;         // camelCase
  if (/^[A-Za-z0-9]+(\.[A-Za-z0-9]+)+$/.test(t)) return false;   // dotted names
  if (/^%[@dlfs.0-9]+$/.test(t)) return false;
  if (/^#?[0-9A-F]{3,8}$/i.test(t)) return false;              // colours
  if (/^[\p{Ll}\s'-]+$/u.test(t) && /[äöüß]/.test(t)) return false;   // German parser words
  if (/^\s*[{[<]/.test(t)) return false;                         // JSON, HTML
  if (/^[MLCQZHVmlcqzhv0-9 .,\-]+$/.test(t) && /\d/.test(t)) return false;  // SVG path data
  if (/\\[bdswBDSW]|\(\?[:=!<]|\[[^\]]*-[^\]]*\]|\|.*\|/.test(t)) return false; // regular expressions
  if (/^[dMyHhmsaEL .:,'\/-]+$/.test(t) && /[dMyHhm]/.test(t) && !/\s[a-z]{3,}/.test(t)) return false; // date formats
  if (/^[A-Z0-9]{1,12}$/.test(t) && t.length <= 12 && !/^(OK|ACL|MCL|HRV|BPM|RPE|PR|PRS)$/.test(t)) return false; // codes, enums
  return true;
}

function extract() {
  const keys = new Map();      // key -> first file:line
  const needsTr = new Map();
  for (const dir of SOURCES) {
    for (const file of swiftFiles(dir)) {
      if (SKIP_EXTRACT.test(file)) continue;
      const src = fs.readFileSync(file, 'utf8');
      const rel = path.relative(ROOT, file);
      for (const lit of literals(src)) {
        const before = src.slice(Math.max(0, lit.start - 40), lit.start);
        const lineNo = src.slice(0, lit.start).split('\n').length;
        const isTr = /\btr\(\s*$/.test(before);
        const hasExpr = lit.parts.some((p) => p.expr !== undefined);
        if (isTr || hasExpr) {
          const key = lit.parts.map((p) => (p.expr !== undefined ? '%@' : p.text.replace(/%/g, '%%'))).join('');
          const english = lit.parts.map((p) => p.text ?? '').join('');
          if (!looksHuman(english.replace(/%@/g, ''))) continue;
          if (isTr) { if (!keys.has(key)) keys.set(key, `${rel}:${lineNo}`); }
          else if (!CODE_CONTEXT.test(before)) needsTr.set(key, `${rel}:${lineNo}`);
          // The literal parts of an interpolation can be shown alone too ("Ready " + day): not keys.
          continue;
        }
        const text = lit.parts.map((p) => p.text).join('');
        const asked = /AppLanguage\.t\([^)]*$/.test(before);   // looked up on purpose: always a key
        // A sport's own words ("race", "raced", "training") go into sentences as values: they need keys too.
        const sportWord = file.endsWith('SportLanguage.swift') && /^[A-Za-z][A-Za-z &'’]*$/.test(text)
          && !/^\s*:/.test(src.slice(readString(src, lit.start, false).end, readString(src, lit.start, false).end + 3));
        if (!asked && !sportWord && (!looksHuman(text) || CODE_CONTEXT.test(before))) continue;
        if (!keys.has(text)) keys.set(text, `${rel}:${lineNo}`);
      }
    }
  }
  fs.mkdirSync(DIR, { recursive: true });
  const sorted = Object.fromEntries([...keys.keys()].sort().map((k) => [k, keys.get(k)]));
  fs.writeFileSync(path.join(DIR, 'en.json'), JSON.stringify(sorted, null, 1) + '\n');
  fs.writeFileSync(path.join(DIR, 'needs-tr.txt'), [...needsTr.entries()].sort((a, b) => a[1].localeCompare(b[1])).map(([k, w]) => `${w}\t${k}`).join('\n') + '\n');
  const words = [...keys.keys()].reduce((s, k) => s + k.split(/\s+/).length, 0);
  console.log(`${keys.size} keys, ${words} words → l10n/en.json; ${needsTr.size} interpolated sentences to convert → l10n/needs-tr.txt`);
  extractContent(new Set(keys.keys()));
}

// ---- Content (Campus, briefings, guides, sports, exercise packs): JSON in English, translated by ContentL10n.swift ----

// Same lists and rule as ContentL10n in app/Shared/Sources/ContentLocalization.swift — keep both alike.
const CODE_KEYS = new Set([
  'id', 'slug', 'slugs', 'baseSlug', 'startPose', 'endPose', 'url', 'tags', 'group', 'sourceIDs', 'sourceLocator', 'doi',
  'visualID', 'exercises', 'pmid', 'related', 'equipment', 'secondary', 'primary', 'progressions', 'regressions',
  'substitutes', 'commonLoadAreas', 'pattern', 'quality', 'qualities', 'kind', 'type', 'role', 'prop', 'metric',
  'forbiddenInterpretations', 'insight', 'key', 'stage', 'season', 'modality', 'editorialStatus', 'verdict', 'topic',
  'contactLevel', 'unilateralPosePattern', 'unilateralStabilityQuality', 'evidenceClass', 'class', 'regions', 'energy',
  'constraintAxes', 'axis', 'totalParticipantsMissing', 'route', 'sensitivity', 'next', 'scale', 'side', 'chartType',
  'surface', 'subcategory', 'legacyID', 'governing', 'reviewState', 'intervalMissing', 'supervisionLevel', 'sport',
  'position', 'positions_slugs', 'authors', 'journal', 'event', 'events', 'defaultFamily', 'sportFamilies', 'merged',
  'changeSummary', 'contentVersion', 'checked', 'claimIDs', 'claimID', 'lessonID', 'lessonIDs', 'replaces', 'venue',
  'variant', 'muscles', 'qualityProfile', 'format', 'formats', 'icon', 'symbol', 'color', 'tone', 'answerKey',
]);
const SKIPPED_SUBTREES = new Set(['sources']);

function translatable(key, value) {
  if (key != null && CODE_KEYS.has(key)) return false;
  const t = value.trim();
  if ([...t].length < 2 || !/\p{L}/u.test(t)) return false;
  if (/^https?:\/\//.test(t) || t.startsWith('10.')) return false;
  if (/^[a-z0-9]+([-_./][a-z0-9]+)*$/.test(t) && /[-_./]/.test(t)) return false;
  if (/^[A-Z0-9_]{1,12}$/.test(t) && /[0-9_]/.test(t)) return false;
  return true;
}

// Every content JSON the app decodes: the generated Swift payloads and the exercise packs the server serves.
const CONTENT_SWIFT = ['CampusPackContent', 'AcademyContent', 'SportGuides', 'AllSports'];
const PACK_DIR = 'content/dist';
const PACK_SKIP = new Set(['manifest.json', 'animations.json', 'tell-lexicon.json']);

function contentSources() {
  const out = [];
  for (const name of CONTENT_SWIFT) {
    const src = fs.readFileSync(path.join(ROOT, 'app/Shared/Sources/Generated', `${name}.swift`), 'utf8');
    const m = src.match(/#"""\n([\s\S]*?)\n"""#/);
    if (m) out.push([name, JSON.parse(m[1])]);
  }
  const dir = path.join(ROOT, PACK_DIR);
  for (const f of fs.readdirSync(dir).sort()) {
    if (!f.endsWith('.json') || PACK_SKIP.has(f)) continue;
    try { out.push([f, JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'))]); } catch { /* not a pack */ }
  }
  return out;
}

function extractContent(uiKeys) {
  const found = new Map();
  const walk = (v, key, where) => {
    if (typeof v === 'string') { if (translatable(key, v) && !found.has(v)) found.set(v, where); }
    else if (Array.isArray(v)) v.forEach((x) => walk(x, key, where));
    else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) if (!SKIPPED_SUBTREES.has(k)) walk(x, k, where);
  };
  for (const [name, json] of contentSources()) walk(json, null, name);
  const sorted = Object.fromEntries([...found.keys()].sort().map((k) => [k, found.get(k)]));
  fs.writeFileSync(path.join(DIR, 'content-en.json'), JSON.stringify(sorted, null, 1) + '\n');
  const words = [...found.keys()].filter((k) => !uiKeys.has(k)).reduce((s, k) => s + k.split(/\s+/).length, 0);
  console.log(`${found.size} content texts (${words} words not already UI keys) → l10n/content-en.json`);
}

// {event}, {sleepGap} … must survive translation.
const tokens = (s) => (s.match(/\{[A-Za-z]+\}/g) || []).sort().join(',');

// Wrap every interpolated user-facing sentence in tr(…) so its key keeps %@ for each value. Skips literals whose
// values aren't plain (an Image, a format: or specifier: label) — those stay as they are for a hand look.
function wrap() {
  let total = 0;
  for (const dir of SOURCES) {
    for (const file of swiftFiles(dir)) {
      if (SKIP_FILES.test(file)) continue;
      const src = fs.readFileSync(file, 'utf8');
      const edits = [];
      for (const lit of literals(src)) {
        if (lit.multi) continue;
        const before = src.slice(Math.max(0, lit.start - 40), lit.start);
        if (/\btr\(\s*$/.test(before) || CODE_CONTEXT.test(before)) continue;
        if (/(#Preview|@available|\.init\(|Image\(\s*$)/.test(before)) continue;
        const exprs = lit.parts.filter((p) => p.expr !== undefined).map((p) => p.expr);
        if (!exprs.length) continue;
        if (exprs.some((e) => /Image\(|Text\(|format:|specifier:|style:|^\s*\w+\s*:[^:]/.test(e))) continue;
        const english = lit.parts.map((p) => p.text ?? '').join('');
        if (/^Bearer\b/.test(english)) continue;
        if (!looksHuman(english) && !(/^[a-z]{2,}$/.test(english.trim()) && /\s/.test(english))) continue;
        const end = readString(src, lit.start, false).end;
        edits.push([lit.start, end]);
      }
      if (!edits.length) continue;
      let out = src;
      for (const [a, b] of edits.reverse()) out = out.slice(0, a) + 'tr(' + out.slice(a, b) + ')' + out.slice(b);
      fs.writeFileSync(file, out);
      total += edits.length;
    }
  }
  console.log(`wrapped ${total} sentences in tr(…)`);
}

function load(lang) {
  const p = path.join(DIR, `${lang}.json`);
  return fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : {};
}

function status() {
  const en = load('en');
  const all = Object.keys(en);
  for (const lang of LANGS) {
    const t = load(lang);
    const open = all.filter((k) => !(k in t));
    const words = open.reduce((s, k) => s + k.split(/\s+/).length, 0);
    const content = Object.keys(load('content-en'));
    const tc = load(`${lang}.content`);
    const copen = content.filter((k) => !(k in tc) && !(k in t));
    const cwords = copen.reduce((s, k) => s + k.split(/\s+/).length, 0);
    console.log(`${lang.padEnd(6)} UI ${all.length - open.length}/${all.length} (${words} words open) · content ${content.length - copen.length}/${content.length} (${cwords} words open)`);
  }
}

function placeholders(s) { return (s.match(/%(\d\$)?@/g) || []).length; }

function escapeStrings(s) {
  return s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n');
}

function build() {
  const en = load('en');
  let bad = 0;
  for (const lang of LANGS) {
    const t = load(lang);
    const lines = [];
    for (const key of Object.keys(en)) {
      const value = t[key];
      if (typeof value !== 'string' || value === '') continue;
      if (placeholders(value) !== placeholders(key)) { console.error(`${lang}: placeholder count differs: ${JSON.stringify(key)}`); bad++; continue; }
      lines.push(`"${escapeStrings(key)}" = "${escapeStrings(value)}";`);
    }
    for (const target of TARGETS) {
      const dir = path.join(ROOT, target, `${lang}.lproj`);
      if (!lines.length) { fs.rmSync(dir, { recursive: true, force: true }); continue; }
      fs.mkdirSync(dir, { recursive: true });
      fs.writeFileSync(path.join(dir, 'Localizable.strings'), `/* Generated by tools/l10n.mjs build — edit l10n/${lang}.json */\n` + lines.join('\n') + '\n');
    }
    // Content.strings: only the app shows lessons, guides and exercises (the Watch gets them from the phone).
    const content = load('content-en');
    const tc = load(`${lang}.content`);
    const clines = [];
    for (const key of Object.keys(content)) {
      const value = tc[key] ?? t[key];
      if (typeof value !== 'string' || value === '' || value === key && !(key in tc)) continue;
      if (tokens(value) !== tokens(key) || placeholders(value) !== placeholders(key)) { console.error(`${lang} content: tokens differ: ${JSON.stringify(key).slice(0, 80)}`); bad++; continue; }
      clines.push(`"${escapeStrings(key)}" = "${escapeStrings(value)}";`);
    }
    const cfile = path.join(ROOT, 'app/ATHLE/Resources', `${lang}.lproj`, 'Content.strings');
    if (clines.length && lines.length) fs.writeFileSync(cfile, `/* Generated by tools/l10n.mjs build — edit l10n/${lang}.content.json */\n` + clines.join('\n') + '\n');
    else fs.rmSync(cfile, { force: true });
    // What iOS shows itself: permission prompts and Siri phrases (l10n/system.json).
    const system = load('system')[lang] ?? {};
    const writeTable = (target, name, table) => {
      if (!table || !lines.length) return;
      const dir = path.join(ROOT, target, `${lang}.lproj`);
      fs.mkdirSync(dir, { recursive: true });
      const body = Object.entries(table).map(([k, v]) => `"${escapeStrings(k)}" = "${escapeStrings(v)}";`).join('\n');
      fs.writeFileSync(path.join(dir, name), `/* Generated by tools/l10n.mjs build — edit l10n/system.json */\n${body}\n`);
    };
    writeTable('app/ATHLE/Resources', 'InfoPlist.strings', system.InfoPlist);
    writeTable('app/ATHLEWatch/Resources', 'InfoPlist.strings', system.WatchInfoPlist);
    writeTable('app/ATHLE/Resources', 'AppShortcuts.strings', system.AppShortcuts);
    console.log(`${lang}: ${lines.length} strings, ${clines.length} content texts${system.InfoPlist ? ', system texts' : ''}`);
  }
  if (bad) process.exit(1);
}

// Batches for translating: <dir>/<lang>.<ui|content>.NNN.in.json = { "1": "English", … } (~words each); a translator
// writes NNN.out.json = { "1": "translation", … }; merge reads every .out.json back into l10n/<lang>[.content].json.
function batches(lang, kind, dir, words = 6000) {
  const en = Object.keys(load(kind === 'content' ? 'content-en' : 'en'));
  const t = load(kind === 'content' ? `${lang}.content` : lang);
  const ui = kind === 'content' ? load(lang) : {};
  const open = en.filter((k) => !(k in t) && !(k in ui));
  fs.mkdirSync(dir, { recursive: true });
  let n = 0, batch = {}, count = 0, id = 0;
  const flush = () => { if (!Object.keys(batch).length) return; n++; fs.writeFileSync(path.join(dir, `${lang}.${kind}.${String(n).padStart(3, '0')}.in.json`), JSON.stringify(batch, null, 1)); batch = {}; count = 0; };
  for (const k of open) { batch[++id] = k; count += k.split(/\s+/).length; if (count >= Number(words)) flush(); }
  flush();
  console.log(`${lang} ${kind}: ${open.length} texts in ${n} batches → ${dir}`);
}

function merge(lang, kind, dir) {
  const file = kind === 'content' ? `${lang}.content` : lang;
  const t = load(file);
  let added = 0, missing = 0;
  for (const f of fs.readdirSync(dir).filter((f) => f.startsWith(`${lang}.${kind}.`) && f.endsWith('.in.json')).sort()) {
    const out = path.join(dir, f.replace('.in.json', '.out.json'));
    if (!fs.existsSync(out)) { console.error(`no ${path.basename(out)}`); continue; }
    const src = JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'));
    const tr = JSON.parse(fs.readFileSync(out, 'utf8'));
    for (const [id, english] of Object.entries(src)) {
      const v = tr[id];
      if (typeof v !== 'string' || !v.trim()) { missing++; continue; }
      if (placeholders(v) !== placeholders(english) || tokens(v) !== tokens(english)) { missing++; continue; }
      t[english] = v; added++;
    }
  }
  const sorted = Object.fromEntries(Object.keys(t).sort().map((k) => [k, t[k]]));
  fs.writeFileSync(path.join(DIR, `${file}.json`), JSON.stringify(sorted, null, 1) + '\n');
  console.log(`${lang} ${kind}: ${added} merged, ${missing} missing or with broken placeholders`);
}

function todo(lang, n = 300) {
  const en = load('en');
  const t = load(lang);
  const open = Object.keys(en).filter((k) => !(k in t)).slice(0, Number(n));
  console.log(JSON.stringify(open, null, 1));
}

const [cmd, ...args] = process.argv.slice(2);
const commands = { extract, status, build, wrap, todo: () => todo(...args), batches: () => batches(...args), merge: () => merge(...args) };
if (commands[cmd]) commands[cmd]();
else console.log('usage: node tools/l10n.mjs extract|status|build|todo <lang> [n]');
