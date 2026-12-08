// ATHLE developer portal: everything as a top-down tree.
import { layersHTML, wire, renderTree } from './tree.js';

const $ = (sel, el = document) => el.querySelector(sel);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const human = (code) => String(code ?? '').replace(/([a-z])([A-Z])/g, '$1 $2').replace(/_/g, ' ').toLowerCase().replace(/^./, (c) => c.toUpperCase());
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

const TYPE = {
  gymDevelopment: { de: 'Gym-Entwicklung', color: '#FB7A35' },
  afterPractice: { de: 'Nach dem Training', color: '#F5C451' },
  primer: { de: 'Spiel-Vorabend', color: '#A3D9A5' },
  conditioning: { de: 'Kondition', color: '#6E9BFF' },
  recovery: { de: 'Regeneration', color: '#5FD3E0' },
  mobility: { de: 'Mobilität', color: '#5FD3E0' },
  travel: { de: 'Unterwegs', color: '#E879C0' },
  rest: { de: 'Ruhe', color: '#8a8a93' },
};
const typeChip = (t) => `<span class="chip c" style="background:${(TYPE[t] || {}).color || '#888'}">${esc((TYPE[t] || {}).de || t)}</span>`;
const CAP_DE = { strength: 'Kraft', upperStrength: 'Oberkörperkraft', power: 'Power', speed: 'Schnelligkeit', acceleration: 'Antritt',
  deceleration: 'Abbremsen', agility: 'Agilität', coordination: 'Koordination', balance: 'Gleichgewicht', aerobic: 'Ausdauer',
  repeatedEffort: 'Wiederholte Sprints', mobility: 'Mobilität', trunk: 'Rumpf', resilience: 'Belastbarkeit', anaerobic: 'Anaerob' };
const cap = (c) => CAP_DE[c] || human(c);

// Which input card a reason comes from, and what it means.
const REASON = {
  PRACTICE_TODAY: ['practice', 'Heute Training'], HARD_TEAM_PRACTICE: ['practice', 'Hartes Teamtraining'], LIGHT_TEAM_PRACTICE: ['practice', 'Leichtes Teamtraining'],
  NO_PRACTICE_TODAY: ['practice', 'Kein Training heute'], SPORT_PROVIDES_CONDITIONING: ['practice', 'Sport liefert schon Kondition'],
  PRACTICE_COVERED_CONDITIONING: ['practice', 'Training deckte Kondition ab'], WEEK_STRENGTH_AFTER_PRACTICE: ['practice', 'Kraft nach dem Training'],
  DRY_LAND_TODAY: ['practice', 'Heute Trockentraining'],
  GAME_TODAY: ['games', 'Spiel heute'], GAME_TOMORROW: ['games', 'Spiel morgen'], GAME_WITHIN_48H: ['games', 'Spiel in 48 h'], GAME_YESTERDAY: ['games', 'Spiel gestern'],
  TAPER: ['season', 'Turnier naht: weniger Volumen'],
  LOW_READINESS: ['body', 'Bereitschaft niedrig'], BELOW_NORMAL_READINESS: ['body', 'Bereitschaft unter normal'], SORE_LEGS: ['body', 'Muskelkater Beine'],
  PAIN_REPORTED: ['body', 'Schmerz gemeldet'], RETURN_AFTER_ILLNESS: ['body', 'Zurück nach Krankheit'], REFLECTION_VERY_HARD: ['body', 'Gestern sehr hart'],
  REFLECTION_SOMETHING_HURT: ['body', 'Gestern tat etwas weh'], HIGH_LOWER_BODY_FATIGUE: ['body', 'Beine sehr müde'], LOWER_BODY_FATIGUE: ['body', 'Beine müde'],
  HIGH_UPPER_BODY_FATIGUE: ['body', 'Oberkörper sehr müde'], PAIN_RETURN: ['body', 'Nach Schmerz: Bereich kommt langsam zurück'],
  IN_SEASON: ['season', 'In der Saison'], PRE_SEASON: ['season', 'Pre-Season'], OFF_SEASON: ['season', 'Off-Season'], POST_SEASON: ['season', 'Nach der Saison'],
  IN_SEASON_KEEP_INTENSITY: ['season', 'Saison: Intensität halten, Volumen runter'],
  EXAM_OR_LONG_SCHOOL_DAY: ['context', 'Prüfung / langer Schultag'], LIMITED_TIME: ['context', 'Wenig Zeit'], AVAILABLE_TIME_TODAY: ['context', 'Zeit heute begrenzt'],
  TRAVELLING: ['context', 'Unterwegs'], PLANNED_REST_DAY: ['context', 'Geplanter Ruhetag'], ATHLETE_CHOSE_GYM: ['context', 'Athlet will Gym'],
  ATHLETE_CHOSE_LIGHT: ['context', 'Athlet will etwas Leichtes'], ATHLETE_CHOSE_REST: ['context', 'Athlet will Ruhe'],
  ATHLETE_CHOSE_GYM_MADE_LIGHTER: ['context', 'Gym gewünscht, aber leichter'], TWIN_SLOW_GAME_RECOVERY: ['context', 'Twin: langsame Erholung nach Spielen'],
  TWIN_LOAD_SPIKE: ['context', 'Twin: Belastungssprung'], TWIN_SPEED_FOCUS: ['context', 'Twin: Schnelligkeit zuerst'],
  TWIN_SHORT_SLEEP: ['context', 'Twin-Agent: kurze Nächte für dich'], TWIN_FLAT_DAYS: ['context', 'Twin-Agent: flache Tage, Körper bestätigt'],
  MANY_DAYS_IN_A_ROW: ['week', 'Viele Tage am Stück'], CONDITIONING_GAP: ['week', 'Kondition fehlt diese Woche'],
  LOWER_BODY_TRAINED_RECENTLY: ['week', 'Beine kürzlich trainiert'], LANDINGS_CAPPED: ['week', 'Sprünge gedeckelt'], JUMPS_YESTERDAY: ['week', 'Gestern Sprünge'],
  WEEKLY_HEAVY_LEGS: ['week', 'Schwere Beine diese Woche fällig'], RECENT_HIGH_SPRINT_EXPOSURE: ['week', 'Viele Sprints zuletzt'],
  HARD_LEG_CARDIO: ['week', 'Harter Lauf / Ritt gestern'], WEEK_PULL_BEHIND: ['week', 'Ziehen hängt hinter Drücken'], WEEK_SETS_FULL: ['week', 'Wochensätze voll'],
  FIRST_SESSIONS_BACK: ['week', 'Erste Einheiten zurück'],
  NEW_TO_LIFTING: ['athlete', 'Neu im Krafttraining'], DEVELOPMENT_GOAL: ['athlete', 'Entwicklungsziel'], YOUNG_ATHLETE: ['athlete', 'Junger Athlet'],
  STAGE_FOUNDATION: ['athlete', 'Stufe: Grundlagen'], STAGE_PERFORMANCE: ['athlete', 'Stufe: Leistung'], STRENGTH_BEFORE_CARDIO: ['athlete', 'Kraft vor Ausdauer'],
  SPORT_INJURY_RISK: ['athlete', 'Verletzungsvorbeugung der Sportart'], PULL_BALANCES_PUSH: ['athlete', 'Ziehen gleicht Drücken aus'],
  LIMITED_EQUIPMENT: ['athlete', 'Wenig Ausrüstung'],
};
const reasonInfo = (code) => REASON[code] || ['context', human(code)];

// ------------------------------------------------------------------ Tabs
function show(tab) {
  document.querySelectorAll('nav button').forEach((b) => b.classList.toggle('on', b.dataset.tab === tab));
  document.querySelectorAll('.tab').forEach((s) => s.classList.toggle('on', s.id === tab));
  if (tab !== 'lab') history.replaceState(null, '', '#' + tab);
  else if (last) history.replaceState(null, '', '#lab?' + encodeURIComponent(JSON.stringify(toRequest(readForm()))));
  requestAnimationFrame(() => window.dispatchEvent(new Event('resize')));
}
document.querySelectorAll('nav button').forEach((b) => b.addEventListener('click', () => show(b.dataset.tab)));

let META = null;

// ------------------------------------------------------------------ Algorithmus-Baum: inputs
const DEFAULTS = {
  sport: 'soccer', position: '', format: '', age: 16, experience: 'intermediate', equipment: 'fullGym', trainsUnderCoach: false, goals: [],
  phase: 'IN_SEASON', daysToKeyEvent: '',
  practice: '',
  gameToday: false, daysToNextGame: '', daysSinceLastGame: '',
  readiness: 'normal', soreLegs: false, painAreas: [], illnessReturnDay: '', painReturnArea: '', painReturnDay: '', reflectionDayFelt: '', reflectionBodyFelt: '',
  recent: [], daysTrainedInARow: 0, lowerDaysAgo: '', upperDaysAgo: '', coreDaysAgo: '', jumpedYesterday: false, contactsLeft: 100,
  availableMinutes: '', plannedGymDay: true, travelling: false, examOrLongDay: false, beforeSession: false, evening: false, said: [], twin: [],
  gymFocus: 'auto', gymLength: '', requested: '', seed: '1',
};
const FIELD_GROUP = {
  sport: 'athlete', position: 'athlete', format: 'athlete', age: 'athlete', experience: 'athlete', equipment: 'athlete', trainsUnderCoach: 'athlete', goals: 'athlete',
  phase: 'season', daysToKeyEvent: 'season', practice: 'practice', gameToday: 'games', daysToNextGame: 'games', daysSinceLastGame: 'games',
  readiness: 'body', soreLegs: 'body', painAreas: 'body', illnessReturnDay: 'body', painReturnArea: 'body', painReturnDay: 'body', reflectionDayFelt: 'body', reflectionBodyFelt: 'body',
  recent: 'week', daysTrainedInARow: 'week', lowerDaysAgo: 'week', upperDaysAgo: 'week', coreDaysAgo: 'week', jumpedYesterday: 'week', contactsLeft: 'week',
  availableMinutes: 'context', plannedGymDay: 'context', travelling: 'context', examOrLongDay: 'context', beforeSession: 'context', evening: 'context',
  said: 'context', twin: 'context', gymFocus: 'gym', gymLength: 'gym', requested: 'gym', seed: 'gym',
};
const opt = (v, l, cur) => `<option value="${esc(v)}" ${String(cur ?? '') === String(v) ? 'selected' : ''}>${esc(l)}</option>`;
const PHASE_DE = { OFF_SEASON: 'Off-Season', PRE_SEASON: 'Pre-Season', IN_SEASON: 'In der Saison', POST_SEASON: 'Nach der Saison' };
const READY_DE = { low: 'Niedrig', belowNormal: 'Unter normal', normal: 'Normal', good: 'Gut' };
const PAIN_DE = { head: 'Kopf', neck: 'Nacken', shoulder: 'Schulter', chest: 'Brust', arm: 'Arm', back: 'Rücken', core: 'Bauch', hip: 'Hüfte', leg: 'Bein', knee: 'Knie', ankle: 'Knöchel', other: 'Anderes' };
const SAID_DE = { practice: 'Training', gym: 'Gym', game: 'Spiel', light: 'Leicht', rest: 'Ruhe', auto: 'Egal' };
const TWIN_DE = { slowGameRecovery: 'Langsame Erholung', loadSpike: 'Belastungssprung', strengthNotSpeed: 'Kraft ohne Tempo',
  shortSleepRun: 'Kurze Nächte (eigener Schnitt)', flatDays: 'Flache Tage + Körpersignale' };
const DAY_OPTS = [['', '–'], ['light', 'Training leicht'], ['normal', 'Training'], ['hard', 'Training hart'], ['game', 'Spiel'], ['heavy', 'Harte Beine'], ['cond', 'Kondition']];

const num = (name, ph, min, max) => `<input type="number" name="${name}" min="${min}" max="${max}" placeholder="${ph}">`;
const field = (label, control) => `<label class="f"><span>${label}</span>${control}</label>`;
const check = (name, label) => `<label class="ck"><input type="checkbox" name="${name}"><span>${label}</span></label>`;
const multi = (key, values, labels) => `<div class="multi" data-multi="${key}">${values.map((x) => `<label><input type="checkbox" value="${x}"><span>${esc(labels[x] || human(x))}</span></label>`).join('')}</div>`;

function inputCards() {
  const c = META.choices;
  const sports = META.sports;
  const cards = [
    ['athlete', 'Athlet', `
      ${field('Sportart', `<select name="sport">${sports.map((s) => opt(s.slug, s.name)).join('')}</select>`)}
      ${field('Position', '<select name="position"></select>')}
      ${field('Format', '<select name="format"></select>')}
      ${field('Alter', num('age', '16', 13, 25))}
      ${field('Erfahrung', `<select name="experience">${opt('beginner', 'Anfänger')}${opt('intermediate', 'Fortgeschritten')}${opt('experienced', 'Erfahren')}</select>`)}
      ${field('Ausrüstung', `<select name="equipment">${opt('fullGym', 'Volles Gym')}${opt('home', 'Zuhause')}${opt('bodyweight', 'Körpergewicht')}</select>`)}
      ${check('trainsUnderCoach', 'Unter Coach')}
      <div class="sub">Ziele</div>${multi('goals', c.capacity, CAP_DE)}`],
    ['season', 'Saison', `
      ${field('Phase', `<select name="phase">${c.phase.map((x) => opt(x, PHASE_DE[x] || x)).join('')}</select>`)}
      ${field('Turnier in Tagen', num('daysToKeyEvent', 'keins', 0, 60))}`],
    ['practice', 'Training heute', `
      ${field('Teamtraining', `<select name="practice">${opt('', 'Keins')}${opt('light', 'Leicht')}${opt('normal', 'Normal')}${opt('hard', 'Hart')}</select>`)}`],
    ['games', 'Spiele', `
      ${check('gameToday', 'Spiel heute')}
      ${field('Nächstes in Tagen', num('daysToNextGame', 'keins', 0, 30))}
      ${field('Letztes vor Tagen', num('daysSinceLastGame', '–', 0, 30))}`],
    ['body', 'Körper', `
      ${field('Bereitschaft', `<select name="readiness">${c.readiness.map((x) => opt(x, READY_DE[x] || x)).join('')}</select>`)}
      ${check('soreLegs', 'Muskelkater Beine')}
      ${field('Nach Krankheit, Tag', num('illnessReturnDay', '–', 1, 14))}
      ${field('Nach Schmerz: Bereich', `<select name="painReturnArea">${opt('', '–')}${c.painArea.filter((x) => x !== 'head' && x !== 'other').map((x) => opt(x, PAIN_DE[x] || x)).join('')}</select>`)}
      ${field('Nach Schmerz: Tag (1–10)', num('painReturnDay', '–', 1, 10))}
      ${field('Gestern: Tag (1–4)', num('reflectionDayFelt', '–', 1, 4))}
      ${field('Gestern: Körper (1–4)', num('reflectionBodyFelt', '–', 1, 4))}
      <div class="sub">Schmerz</div>${multi('painAreas', c.painArea, PAIN_DE)}`],
    ['week', 'Letzte 7 Tage', `
      <div class="days" id="days">${[7, 6, 5, 4, 3, 2, 1].map((d) => `<label class="day"><span>-${d}</span><select data-day="${d}">${DAY_OPTS.map(([v, l]) => opt(v, l)).join('')}</select></label>`).join('')}</div>
      ${field('Tage am Stück', num('daysTrainedInARow', '0', 0, 14))}
      ${field('Beine zuletzt vor', num('lowerDaysAgo', '>14', 0, 14))}
      ${field('Oberkörper vor', num('upperDaysAgo', '>14', 0, 14))}
      ${field('Core vor', num('coreDaysAgo', '>14', 0, 14))}
      ${check('jumpedYesterday', 'Gestern Sprungblock')}
      ${field('Sprünge übrig', num('contactsLeft', '100', 0, 200))}`],
    ['context', 'Kontext', `
      ${field('Minuten verfügbar', num('availableMinutes', 'offen', 5, 120))}
      ${check('plannedGymDay', 'Geplanter Gym-Tag')}
      ${check('travelling', 'Unterwegs')}
      ${check('examOrLongDay', 'Prüfung / langer Tag')}
      ${check('beforeSession', 'Vor dem Training')}
      ${check('evening', 'Abends')}
      <div class="sub">Athlet sagt</div>${multi('said', c.dayChoice, SAID_DE)}
      <div class="sub">Twin</div>${multi('twin', c.twinSteer, TWIN_DE)}`],
    ['gym', 'Gym', `
      ${field('Fokus', `<select name="gymFocus">${c.gymFocus.map((x) => opt(x, x === 'auto' ? 'Algorithmus' : ({ upper: 'Oberkörper', lower: 'Beine', core: 'Core', full: 'Ganzkörper' }[x] || x))).join('')}</select>`)}
      ${field('Länge', `<select name="gymLength">${opt('', 'Algorithmus')}${c.gymLength.map((x) => opt(x, x + ' Min')).join('')}</select>`)}
      ${field('Einheit erzwingen', `<select name="requested">${opt('', 'Nein')}${c.sessionType.map((x) => opt(x, (TYPE[x] || {}).de || x)).join('')}</select>`)}
      ${field('Variante', '<input type="text" name="seed">')}`],
  ];
  $('#inputs').innerHTML = cards.map(([id, title, body]) => `<div class="tnode input" data-id="in-${id}"><div class="ntitle">${title}</div>${body}</div>`).join('');
  $('#inputs').addEventListener('change', onInput);
  $('#inputs').addEventListener('input', (e) => { if (e.target.matches('input[type=number], input[type=text]')) onInput(e); });
}

function fillPositions(slug, pos = '', fmt = '') {
  const s = META.sports.find((x) => x.slug === slug) || { positions: [], formats: [] };
  $('[name=position]').innerHTML = opt('', 'Keine') + s.positions.map((p) => opt(p.slug, p.name, pos)).join('');
  $('[name=format]').innerHTML = opt('', 'Standard') + s.formats.map((p) => opt(p.slug, p.name, fmt)).join('');
}

function setForm(s) {
  const f = $('#inputs');
  f.querySelector('[name=sport]').value = s.sport;
  fillPositions(s.sport, s.position, s.format);
  for (const [k, v] of Object.entries(s)) {
    const el = f.querySelector(`[name="${k}"]`);
    if (el && k !== 'sport') { if (el.type === 'checkbox') el.checked = !!v; else el.value = v ?? ''; }
    const m = f.querySelector(`[data-multi="${k}"]`);
    if (m) m.querySelectorAll('input').forEach((i) => { i.checked = (v || []).includes(i.value); i.closest('label').classList.toggle('on', i.checked); });
  }
  const byDay = Object.fromEntries((s.recent || []).map((r) => [r.daysAgo, r]));
  f.querySelectorAll('[data-day]').forEach((sel) => {
    const r = byDay[sel.dataset.day] || {};
    sel.value = r.game ? 'game' : r.heavyLower ? 'heavy' : r.conditioningMinutes ? 'cond' : (r.practice || '');
  });
}

function readForm() {
  const f = $('#inputs');
  const s = {};
  for (const el of f.querySelectorAll('[name]')) s[el.name] = el.type === 'checkbox' ? el.checked : el.value;
  f.querySelectorAll('[data-multi]').forEach((m) => { s[m.dataset.multi] = [...m.querySelectorAll('input:checked')].map((i) => i.value); });
  s.recent = [...f.querySelectorAll('[data-day]')].map((sel) => {
    const v = sel.value, d = +sel.dataset.day;
    if (!v) return null;
    if (v === 'game') return { daysAgo: d, game: true };
    if (v === 'heavy') return { daysAgo: d, heavyLower: true };
    if (v === 'cond') return { daysAgo: d, conditioningMinutes: 30 };
    return { daysAgo: d, practice: v };
  }).filter(Boolean);
  return s;
}

function toRequest(s) {
  const out = {};
  const ints = ['age', 'daysToNextGame', 'daysSinceLastGame', 'daysToKeyEvent', 'illnessReturnDay', 'painReturnDay', 'daysTrainedInARow', 'availableMinutes',
    'reflectionDayFelt', 'reflectionBodyFelt', 'gymLength', 'lowerDaysAgo', 'upperDaysAgo', 'coreDaysAgo', 'contactsLeft'];
  for (const [k, v] of Object.entries(s)) {
    if (v === '' || v === undefined || (Array.isArray(v) && !v.length)) continue;
    out[k] = ints.includes(k) ? Number(v) : v;
  }
  return out;
}

let timer = null;
function onInput(e) {
  if (e.target.name === 'sport') fillPositions(e.target.value);
  if (e.target.closest('.multi')) e.target.closest('label').classList.toggle('on', e.target.checked);
  clearTimeout(timer);
  timer = setTimeout(run, 280);
}

// ------------------------------------------------------------------ Algorithmus-Baum: run + tree
let last = null, base = null, runId = 0;

async function run() {
  const id = ++runId;
  const scenario = readForm();
  const request = toRequest(scenario);
  history.replaceState(null, '', '#lab?' + encodeURIComponent(JSON.stringify(request)));
  $('#lab-tree').classList.add('busy');
  try {
    const res = await fetch('/api/plan', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(request) });
    const out = await res.json();
    if (!res.ok) throw new Error(out.error || res.statusText);
    if (id !== runId) return;
    const compare = base || last;
    renderLab({ request, out }, compare);
    last = { request, out };
  } catch (e) {
    $('#lab-out').innerHTML = `<p class="err">Fehler: ${esc(e.message)}</p>`;
  } finally {
    if (id === runId) $('#lab-tree').classList.remove('busy');
  }
}

function changedGroups(a, b) {
  if (!b) return new Set();
  const keys = new Set([...Object.keys(a), ...Object.keys(b)]);
  return new Set([...keys].filter((k) => !same(a[k], b[k])).map((k) => FIELD_GROUP[k]).filter(Boolean));
}

function itemsByBlock(out) {
  const blocks = [];
  for (const it of out.items) {
    const key = it.blockTitle || 'Weitere';
    let b = blocks.find((x) => x.key === key); if (!b) blocks.push(b = { key, items: [] });
    b.items.push(it);
  }
  return blocks;
}

const STRENGTH_BLOCKS = ['Main strength', 'Secondary strength', 'Trunk & resilience', 'Power & speed'];
const BLOCK_DE = { 'Movement prep': 'Vorbereitung', 'Power & speed': 'Power & Tempo', 'Your sport': 'Deine Sportart', 'Main strength': 'Hauptkraft',
  'Secondary strength': 'Nebenkraft', 'Trunk & resilience': 'Rumpf & Belastbarkeit', Conditioning: 'Kondition', Mobility: 'Mobilität', 'Cool-down': 'Cool-down' };

function renderLab(cur, cmp) {
  const out = cur.out, d = out.decision, prev = cmp?.out, pd = prev?.decision;
  const groups = changedGroups(cur.request, cmp?.request);
  document.querySelectorAll('#inputs .input').forEach((el) => el.classList.toggle('changed', groups.has(el.dataset.id.slice(3))));
  $('#diff-against').textContent = base ? 'Verglichen mit dem gemerkten Ausgangspunkt' : 'Verglichen mit dem letzten Lauf';

  const edges = [];
  // 2 · Was der Algorithmus liest
  const codes = out.reasons.map((r) => r.code);
  const prevCodes = prev ? prev.reasons.map((r) => r.code) : codes;
  const reasonNode = (code, cls) => {
    const [group, label] = reasonInfo(code);
    edges.push([`in-${group}`, `r-${code}`, cls === 'removed' ? 'removed' : cls]);
    edges.push([`r-${code}`, 'decision', cls === 'removed' ? 'removed' : cls]);
    return { id: `r-${code}`, cls: `reason ${cls}`, html: `<span class="dot g-${group}"></span>${esc(label)}<small>${esc(code)}</small>` };
  };
  const reasonNodes = [
    ...codes.map((c) => reasonNode(c, prev && !prevCodes.includes(c) ? 'added' : '')),
    ...prevCodes.filter((c) => !codes.includes(c)).map((c) => reasonNode(c, 'removed')),
  ];

  // 3 · Entscheidung
  const typeChanged = pd && pd.sessionType !== d.sessionType;
  const minsChanged = prev && (prev.minutes ?? pd.durationTarget) !== (out.minutes ?? d.durationTarget);
  const decision = {
    id: 'decision', cls: `decision ${typeChanged || minsChanged ? 'changed' : ''}`,
    html: `<div>${typeChip(d.sessionType)}</div>
      <div class="dtitle">${esc(out.title || (TYPE[d.sessionType] || {}).de)}</div>
      <div class="dfigs"><span><b>${out.minutes ?? d.durationTarget}</b> Min</span><span><b>${out.items.length}</b> Übungen</span><span>Stufe <b>${esc(human(out.stage))}</b></span><span>Bein-Budget <b>${d.legBudget}</b></span></div>
      ${typeChanged || minsChanged ? `<div class="was">vorher: ${esc((TYPE[pd.sessionType] || {}).de || pd.sessionType)}, ${prev.minutes ?? pd.durationTarget} Min</div>` : ''}
      ${out.summary ? `<div class="dsum">${esc(out.summary)}</div>` : ''}`,
  };

  // 4 · Was daraus folgt
  const targets = [...d.primaryTargets.map(cap), ...d.maintain.map((m) => 'halten: ' + cap(m))];
  const pTargets = pd ? [...pd.primaryTargets.map(cap), ...pd.maintain.map((m) => 'halten: ' + cap(m))] : targets;
  const avoid = out.avoid.map((a) => a.text), pAvoid = prev ? prev.avoid.map((a) => a.text) : avoid;
  const chips = (now, before) => [...now.map((x) => `<span class="chip ${before.includes(x) ? '' : 'added'}">${esc(x)}</span>`),
    ...before.filter((x) => !now.includes(x)).map((x) => `<span class="chip removed">${esc(x)}</span>`)].join('') || '<span class="muted">nichts</span>';
  const next = [
    { id: 'n-targets', cls: same(targets, pTargets) ? '' : 'changed', html: `<div class="ntitle">Ziele</div><div class="chips">${chips(targets, pTargets)}</div>` },
    { id: 'n-avoid', cls: same(avoid, pAvoid) ? '' : 'changed', html: `<div class="ntitle">Heute gemieden</div><div class="chips">${chips(avoid, pAvoid)}</div>` },
  ];
  edges.push(['decision', 'n-targets'], ['decision', 'n-avoid']);
  const gymish = ['gymDevelopment', 'afterPractice', 'primer'].includes(d.sessionType);
  if (out.gym && gymish) {
    const g = out.gym, pg = prev?.gym;
    const gChanged = pg && (pg.chosenFocus !== g.chosenFocus || pg.chosenLength !== g.chosenLength);
    const FOCUS = { upper: 'Oberkörper', lower: 'Beine', core: 'Core', full: 'Ganzkörper' };
    next.push({ id: 'n-gym', cls: gChanged ? 'changed' : '', html: `<div class="ntitle">Gym-Berater</div>
      <div class="big">${esc(FOCUS[g.chosenFocus] || g.chosenFocus)} · ${g.chosenLength} Min</div>
      <div class="small">${esc(g.reason)}</div>
      ${Object.keys(g.notToday).length ? `<div class="small muted">Heute nicht: ${Object.entries(g.notToday).map(([k, v]) => `${esc(FOCUS[k] || k)} (${esc(v)})`).join(' · ')}</div>` : ''}
      ${gChanged ? `<div class="was">vorher: ${esc(FOCUS[pg.chosenFocus] || pg.chosenFocus)} · ${pg.chosenLength} Min</div>` : ''}` });
    edges.push(['decision', 'n-gym']);
  }
  if (d.conditioning) {
    next.push({ id: 'n-cond', cls: pd && (pd.conditioning !== d.conditioning || pd.conditioningMinutes !== d.conditioningMinutes) ? 'changed' : '',
      html: `<div class="ntitle">Kondition</div><div class="big">${esc(human(d.conditioning))}</div><div class="small">${d.conditioningMinutes} Min</div>` });
    edges.push(['decision', 'n-cond']);
  }

  // 5 · Blöcke und Übungen
  const blocks = itemsByBlock(out), pBlocks = prev ? itemsByBlock(prev) : blocks;
  const allKeys = [...blocks.map((b) => b.key), ...pBlocks.map((b) => b.key).filter((k) => !blocks.some((b) => b.key === k))];
  const blockNodes = allKeys.map((key, i) => {
    const b = blocks.find((x) => x.key === key), pb = pBlocks.find((x) => x.key === key);
    const items = b?.items || [], pItems = pb?.items || [];
    const pSlugs = new Set(pItems.map((x) => x.slug));
    const rows = [
      ...items.map((it) => {
        const before = pItems.find((x) => x.slug === it.slug);
        const cls = !prev ? '' : !pSlugs.has(it.slug) ? 'added' : before && before.dose !== it.dose ? 'changed' : '';
        return `<li class="${cls}" title="${esc(it.rationale)}"><b>${esc(it.name)}</b><span>${esc(it.dose)}</span>${cls === 'changed' ? `<em>vorher ${esc(before.dose)}</em>` : ''}</li>`;
      }),
      ...pItems.filter((x) => !items.some((y) => y.slug === x.slug)).map((x) => `<li class="removed"><b>${esc(x.name)}</b><span>${esc(x.dose)}</span></li>`),
    ];
    const cls = !b ? 'removed' : !pb && prev ? 'added' : '';
    const id = `b-${i}`;
    edges.push(['n-targets', id, cls]);
    if (STRENGTH_BLOCKS.includes(key)) edges.push(['n-gym', id, cls]);
    if (key === 'Conditioning') edges.push(['n-cond', id, cls]);
    return { id, cls: `block ${cls}`, html: `<div class="ntitle">${esc(BLOCK_DE[key] || key)}</div><ul>${rows.join('')}</ul>` };
  });
  if (!blockNodes.length) blockNodes.push({ id: 'b-rest', cls: 'block', html: `<div class="ntitle">Keine Übungen</div><div class="small">${d.sessionType === 'rest' ? 'Ruhe ist Teil des Plans.' : 'Leere Einheit.'}</div>` });

  const layers = [
    { title: '2 · Was der Algorithmus daraus liest', nodes: reasonNodes },
    { title: '3 · Entscheidung', nodes: [decision] },
    { title: '4 · Was daraus folgt', nodes: next },
    { title: '5 · Die Einheit', nodes: blockNodes },
  ];
  $('#lab-out').innerHTML = layersHTML(layers) + (out.explanation.length ? `
    <details class="panel why"><summary>„Warum dieser Plan?“ wie in der App</summary>${out.explanation.map((p) => `<div class="qa"><b>${esc(p.question)}</b><span>${esc(p.answer)}</span></div>`).join('')}</details>` : '')
    + `<details class="panel why"><summary>Rohdaten (JSON)</summary><pre>${esc(JSON.stringify(out, null, 2))}</pre></details>`;
  wire($('#lab-tree'), edges);
}

$('#baseline').onclick = () => { if (!last) return; base = last; $('#unbaseline').hidden = false; $('#baseline').hidden = true; run(); };
$('#unbaseline').onclick = () => { base = null; $('#unbaseline').hidden = true; $('#baseline').hidden = false; run(); };
$('#reset').onclick = () => { setForm(DEFAULTS); run(); };
$('#share').onclick = async () => { await navigator.clipboard.writeText(location.href).catch(() => {}); $('#share').textContent = 'Kopiert'; setTimeout(() => ($('#share').textContent = 'Link kopieren'), 1500); };

// ------------------------------------------------------------------ Ökosystem-Baum
const ECO_LAYERS = [
  ['Quellen', [
    ['catalogue', 'Übungskatalog', '871 Grundübungen → 1.022', 'Jede Übung mit Muskeln, Qualitäten, Equipment, Untergrund, Mindestalter, Dosis und eigenem 3D-Bewegungsmuster.', ['content/src/catalogue.js', 'content/src/profiles.js', 'content/src/poses/*']],
    ['guides', 'Sport-Guides', '60 Sportarten, 29 recherchiert', 'Anforderungen, Positionen, Formate, Drills und die Wörter jeder Sportart.', ['content/src/guides/*.js', 'app/Shared/Sources/SportLanguage.swift']],
    ['academy-content', 'Academy-Inhalte', 'Briefings, Interview, Campus', 'Lange Coach-Briefings, das Twin-Interview und ~100 Campus-Lektionen.', ['content/src/academy/', 'app/Shared/Sources/CampusLibrary.swift']],
    ['athlete', 'Athlet', 'Check-in, Abend, Tell, Kalender', 'Morgen-Check-in, Abend-Reflexion, Tell ATHLE, Trainingsplan, Spiele, Ergebnisse.', ['app/Shared/Sources/HomeView.swift', 'app/Shared/Sources/TellParser.swift', 'app/Shared/Sources/AthleteContext.swift']],
    ['health', 'Apple Health', 'Schlaf, Herz, Workouts', 'Jede Uhr über HealthKit. Bleibt auf dem Handy.', ['app/Shared/Sources/HealthKitManager.swift', 'app/Shared/Sources/HealthWorkoutInbox.swift']],
  ]],
  ['Aufbereitung', [
    ['content-build', 'Content-Build', 'Packs + generierter Swift-Code', 'node scripts/build.mjs baut Sport-Packs, animations.json und Generated/*.swift.', ['content/scripts/build.mjs', 'content/dist/']],
    ['context', 'Kontext & Speicher', 'Was der Athlet gesagt hat', 'AthleteContext (Müdigkeit, Belastungen, Zeit, Ausrüstung), Check-ins, Trainings-Logs, Push-ups.', ['app/Shared/Sources/AthleteContext.swift', 'app/Shared/Sources/DailyLoop.swift']],
    ['health-pipe', 'Health-Pipeline', 'Nächte, Herzzeichen, Workouts', 'HealthDataRepository, HeartSignals (4 Körperzeichen), Health-Workouts werden Training.', ['app/Shared/Sources/HealthDataRepository.swift', 'app/Shared/Sources/HeartSignals.swift']],
    ['twin-analysis', 'Twin-Analyse', 'Muster aus eigenen Daten', 'TwinAnalysis und TwinKnowledge finden, was zum Athleten gehört — nie ein Score.', ['app/Shared/Sources/TwinAnalysis.swift', 'app/Shared/Sources/TwinKnowledge.swift']],
  ]],
  ['Gehirn', [
    ['today', 'TodayEngine', 'Ein Gehirn: todaysPick', 'Baut den TrainingDay aus allen Daten. Home, Workout, Widgets und Uhr zeigen nur, was hier entschieden wird.', ['app/Shared/Sources/TodayEngine.swift']],
    ['week-balance', 'Woche dahinter', 'Ziehen/Drücken, Beinlast, Sätze', 'WeekBalance liest die letzten 7 Tage: Zug hinter Druck, harte Läufe, volle Wochensätze.', ['app/Shared/Sources/WeekBalance.swift', 'app/Shared/Sources/GymStore.swift']],
  ]],
  ['Entscheidung', [
    ['planner', 'SessionPlanner', 'Welche Einheit, wie lang, was meiden', 'Regelbasiert nach docs/TRAINING-RESEARCH.md: Typ, Dauer, Ziele, Gemiedenes, Gründe.', ['app/Shared/Sources/WorkoutEngine.swift', 'app/Shared/Sources/SportDemands.swift']],
    ['gym', 'Gym-Berater', 'Fokus + Länge', 'Erholung je Region, Spiele, Training, Schlaf, Ziele, Twin-Ruhe.', ['app/Shared/Sources/GymFocus.swift']],
  ]],
  ['Bauen', [
    ['builder', 'SessionBuilder', 'Übungen in Blöcken', 'Nur allgemeine Übungen und Drills der eigenen Sportart, passend zu Ausrüstung, Alter, Schmerz. Dazu „Warum dieser Plan?“.', ['app/Shared/Sources/SessionBuilder.swift', 'app/Shared/Sources/PlanExplanation.swift']],
    ['plan-store', 'PlanStore', 'Eine Woche, alle lesen sie', 'Heute + 7 Tage als PlanRecord; Planänderungen werden einmal gesagt.', ['app/Shared/Sources/PlanRecord.swift', 'app/Shared/Sources/PlanChanges.swift']],
  ]],
  ['Bildschirme', [
    ['home', 'Home', 'Jetzt, Kacheln, Plan', 'Fester Aufbau: der jetzige Schritt, drei Kacheln, heute + morgen + warum, Hinweise.', ['app/Shared/Sources/HomeView.swift']],
    ['workout', 'Workout', 'Live-Session, Woche, Kalender', 'Gym-Auswahl, Live-Workout, Push-ups, Trainingskalender, Woche bearbeiten.', ['app/Shared/Sources/WorkoutTabView.swift', 'app/Shared/Sources/LiveSessionView.swift']],
    ['academy', 'Academy · Twin', 'Analyse + Campus', 'Twin-Bühne mit Körper, drei Boxen, Evidenz; Campus-Lektionen.', ['app/Shared/Sources/TwinPage.swift', 'app/Shared/Sources/CampusPage.swift']],
    ['lock', 'Sperrbildschirm', 'Morgenkarte, Widgets', 'Die Karte für morgen wird am Abend geschrieben.', ['app/Widgets/']],
  ]],
  ['Server & Werkzeuge', [
    ['backend', 'Backend', 'Sync, Teams, Eltern', 'Express + Prisma + Postgres. Twin verschlüsselt. Liefert Packs und Animationen aus.', ['backend/']],
    ['ci', 'CI & TestFlight', 'Jeder Push gebaut', 'check.yml, testflight.yml (täglich 06:00 UTC), screenshots.yml.', ['.github/workflows/']],
    ['portal', 'Dieses Portal', 'Echter Algorithmus', 'Kompiliert dieselben Engine-Dateien wie der Test-Harness.', ['devportal/', 'tools/engine-sources.sh']],
    ['agents', 'Claude-Agenten', 'Sync, Content, Release', 'Berichten als GitHub-Issues.', ['~/athleteos-agents']],
  ]],
];
const ECO_EDGES = [
  ['catalogue', 'content-build'], ['guides', 'content-build'], ['academy-content', 'content-build'],
  ['athlete', 'context'], ['athlete', 'twin-analysis'], ['health', 'health-pipe'], ['health-pipe', 'twin-analysis'],
  ['content-build', 'builder'], ['content-build', 'backend'], ['content-build', 'portal'],
  ['context', 'today'], ['context', 'week-balance'], ['health-pipe', 'today'], ['twin-analysis', 'today'], ['twin-analysis', 'academy'],
  ['today', 'planner'], ['today', 'gym'], ['week-balance', 'gym'], ['week-balance', 'planner'],
  ['planner', 'builder'], ['gym', 'builder'], ['planner', 'plan-store'], ['planner', 'portal'],
  ['builder', 'workout'], ['plan-store', 'home'], ['plan-store', 'lock'], ['plan-store', 'workout'], ['builder', 'home'],
  ['home', 'backend'], ['academy', 'backend'], ['workout', 'ci'],
];
function renderEco() {
  const layers = ECO_LAYERS.map(([title, nodes]) => ({ title, nodes: nodes.map(([id, t, sub]) => ({ id, cls: 'eco', html: `<b>${esc(t)}</b><span>${esc(sub)}</span>` })) }));
  renderTree($('#eco-tree'), { layers, edges: ECO_EDGES });
  $('#eco-tree').addEventListener('click', (e) => {
    const n = e.target.closest('.tnode'); if (!n) return;
    const node = ECO_LAYERS.flatMap(([, ns]) => ns).find((x) => x[0] === n.dataset.id);
    const ins = ECO_EDGES.filter(([, b]) => b === node[0]).map(([a]) => a), outs = ECO_EDGES.filter(([a]) => a === node[0]).map(([, b]) => b);
    const name = (id) => (ECO_LAYERS.flatMap(([, ns]) => ns).find((x) => x[0] === id) || [])[1];
    const d = $('#eco-detail'); d.classList.add('on');
    d.innerHTML = `<h3>${esc(node[1])}</h3><p>${esc(node[3])}</p>
      <div class="flowline">${ins.map((x) => `<span class="chip">${esc(name(x))}</span>`).join('') || '<span class="muted">Quelle</span>'}<span class="arrow">→</span><span class="chip c" style="background:#fff">${esc(node[1])}</span><span class="arrow">→</span>${outs.map((x) => `<span class="chip">${esc(name(x))}</span>`).join('') || '<span class="muted">Ende</span>'}</div>
      <ul>${node[4].map((f) => `<li><code>${esc(f)}</code></li>`).join('')}</ul>`;
  });
  const c = META.counts;
  $('#counts').innerHTML = [[c.featuredSports, 'Hauptsportarten'], [c.sports, 'Sportarten'], [c.items, 'Übungen'],
    [META.choices.sessionType.length, 'Einheitstypen'], [META.choices.planReason.length, 'Entscheidungsgründe']]
    .map(([v, l]) => `<div class="count"><b>${v}</b><span>${l}</span></div>`).join('');
}

// ------------------------------------------------------------------ Sportarten-Baum
const SCENARIOS = [
  ['offseason-gym', 'Off-Season, kein Training', { phase: 'OFF_SEASON' }],
  ['preseason-gym', 'Pre-Season, kein Training', { phase: 'PRE_SEASON' }],
  ['inseason-after-practice', 'Saison, nach dem Training', { phase: 'IN_SEASON', practice: 'normal', daysToNextGame: 3 }],
  ['game-eve', 'Saison, morgen Spiel', { phase: 'IN_SEASON', daysToNextGame: 1 }],
  ['day-after-game', 'Tag nach dem Spiel', { phase: 'IN_SEASON', daysToNextGame: 6, daysSinceLastGame: 1 }],
  ['tired', 'Müde, Muskelkater Beine', { phase: 'IN_SEASON', readiness: 'low', soreLegs: true }],
];
function fillSportPick() {
  const only = $('#sport-featured').checked;
  const cur = $('#sport-pick').value || 'soccer';
  $('#sport-pick').innerHTML = META.sports.filter((s) => !only || s.featured).map((s) => opt(s.slug, s.name, cur)).join('');
}
async function renderSport() {
  const slug = $('#sport-pick').value;
  const s = META.sports.find((x) => x.slug === slug);
  let cells = META.matrix[slug];
  if (!cells) {
    $('#sport-tree').innerHTML = '<p class="muted">Algorithmus läuft…</p>';
    cells = await Promise.all(SCENARIOS.map(async ([id, , sc]) => {
      const o = await fetch('/api/plan', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ sport: slug, ...sc }) }).then((r) => r.json());
      return { scenario: id, sessionType: o.decision.sessionType, minutes: o.minutes, exercises: o.items.map((i) => i.name), reasons: o.reasons.map((r) => r.code) };
    }));
  }
  const weights = Object.entries(s.weights).sort((a, b) => b[1] - a[1]).slice(0, 6);
  const max = weights[0]?.[1] || 1;
  const layers = [
    { nodes: [{ id: 'sport', cls: 'decision', html: `<div class="dtitle">${esc(s.name)}</div><div class="dfigs"><span>${s.featured ? 'Hauptsportart' : 'Sportart'}</span><span><b>${s.drills}</b> eigene Drills</span><span><b>${s.exercisesThatFit}</b> passende Übungen</span><span>Saison ${esc(human(s.season))}</span></div>` }] },
    { title: 'Was die Sportart braucht', nodes: [
      ...weights.map(([k, v]) => ({ id: `w-${k}`, cls: 'weight', html: `<b>${esc(cap(k))}</b><i style="width:${(v / max) * 100}%"></i><small>${v.toFixed(2)}</small>` })),
      { id: 'practice', cls: '', html: `<div class="ntitle">Teamtraining liefert</div><div class="small">Kondition ${s.practiceConditioning}/3 · Beine ${s.practiceLegLoad}/3</div><div class="small muted">${s.weeklyConditioningWithoutPractice} Min Kondition/Woche ohne Training</div>` },
      { id: 'positions', cls: '', html: `<div class="ntitle">Positionen</div><div class="chips">${s.positions.map((p) => `<span class="chip">${esc(p.name)}</span>`).join('') || '<span class="muted">keine</span>'}</div>` },
    ] },
    { title: 'Typische Situationen → was der Algorithmus plant', nodes: SCENARIOS.map(([id, title]) => {
      const c = cells.find((x) => x.scenario === id) || {};
      return { id: `s-${id}`, cls: 'situation', html: `<div class="ntitle">${esc(title)}</div>${typeChip(c.sessionType)}<div class="small">${c.minutes ? c.minutes + ' Min · ' : ''}${(c.exercises || []).length} Übungen</div>
        <ul class="mini">${(c.exercises || []).slice(0, 4).map((x) => `<li>${esc(x)}</li>`).join('')}</ul><button class="quiet inline" data-open="${id}">Im Baum öffnen</button>` };
    }) },
  ];
  const edges = [
    ...weights.map(([k]) => ['sport', `w-${k}`]), ['sport', 'practice'], ['sport', 'positions'],
    ...weights.slice(0, 3).flatMap(([k]) => [[`w-${k}`, 's-offseason-gym'], [`w-${k}`, 's-preseason-gym']]),
    ['practice', 's-inseason-after-practice'], ['practice', 's-game-eve'], ['practice', 's-day-after-game'], ['practice', 's-tired'],
  ];
  renderTree($('#sport-tree'), { layers, edges });
  $('#sport-tree').querySelectorAll('[data-open]').forEach((b) => b.onclick = () => {
    const sc = SCENARIOS.find((x) => x[0] === b.dataset.open)[2];
    setForm({ ...DEFAULTS, sport: slug, ...sc }); base = null; last = null; show('lab'); run();
  });
}
$('#sport-featured').addEventListener('change', () => { fillSportPick(); renderSport(); });
$('#sport-pick').addEventListener('change', renderSport);

// ------------------------------------------------------------------ Doku
async function loadDocs() {
  const files = await fetch('/api/docs').then((r) => r.json());
  $('#doc-list').innerHTML = files.map((f) => `<button data-f="${esc(f)}">${esc(f.replace(/\.md$/, ''))}</button>`).join('');
  $('#doc-list').onclick = (e) => { const b = e.target.closest('button'); if (b) openDoc(b.dataset.f); };
  if (files.length) openDoc(files.includes('CLAUDE.md') ? 'CLAUDE.md' : files[0]);
}
async function openDoc(f) {
  document.querySelectorAll('#doc-list button').forEach((b) => b.classList.toggle('on', b.dataset.f === f));
  const text = await fetch('/api/docs/' + encodeURIComponent(f)).then((r) => r.text());
  $('#doc-body').innerHTML = window.marked ? window.marked.parse(text.replace(/</g, '&lt;')) : `<pre>${esc(text)}</pre>`;
}

// ------------------------------------------------------------------ Start
(async function start() {
  fetch('/api/info').then((r) => r.json()).then((i) => { $('#build').textContent = 'Stand ' + String(i.commit).slice(0, 7); }).catch(() => {});
  try {
    META = await fetch('/api/meta').then((r) => { if (!r.ok) throw new Error('meta ' + r.status); return r.json(); });
  } catch (e) {
    $('#lab-out').innerHTML = `<p class="err">Algorithmus nicht erreichbar: ${esc(e.message)}</p>`; return;
  }
  inputCards();
  let initial = DEFAULTS;
  const [tab, query] = location.hash.slice(1).split('?');
  if (tab === 'lab' && query) { try { initial = { ...DEFAULTS, ...JSON.parse(decodeURIComponent(query)) }; } catch {} }
  setForm(initial);
  renderEco();
  fillSportPick(); renderSport();
  show(['lab', 'overview', 'sports', 'docs'].includes(tab) ? tab : 'lab');
  run();
  loadDocs().catch(() => {});
})();
