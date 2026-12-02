// AthleteOS developer portal: tabs, ecosystem, sports, workout matrix, scenario lab, docs.
const $ = (sel, el = document) => el.querySelector(sel);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const human = (code) => String(code ?? '').replace(/([a-z])([A-Z])/g, '$1 $2').replace(/_/g, ' ').toLowerCase().replace(/^./, (c) => c.toUpperCase());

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

let META = null;

// ---------------------------------------------------------------- Tabs
function show(tab) {
  document.querySelectorAll('nav button').forEach((b) => b.classList.toggle('on', b.dataset.tab === tab));
  document.querySelectorAll('.tab').forEach((s) => s.classList.toggle('on', s.id === tab));
  if (location.hash.split('?')[0] !== '#' + tab) history.replaceState(null, '', '#' + tab + (tab === 'lab' && location.hash.includes('?') ? '?' + location.hash.split('?')[1] : ''));
}
document.querySelectorAll('nav button').forEach((b) => b.addEventListener('click', () => show(b.dataset.tab)));

// ---------------------------------------------------------------- Ökosystem
const ECO = [
  { col: 'Inhalte', nodes: [
    { id: 'catalogue', title: 'Übungskatalog', sub: '869 Grundübungen → 1.022 Varianten', accent: '#FB7A35',
      text: 'Jede Übung mit Muskeln, Qualitäten, Equipment, Untergrund, Mindestalter, Dosis und eigenem 3D-Bewegungsmuster.',
      files: ['content/src/catalogue.js', 'content/src/profiles.js', 'content/src/poses/*', 'content/src/rig3d.js'] },
    { id: 'guides', title: 'Sport-Guides', sub: '29 Hauptsportarten, recherchiert', accent: '#A3D9A5',
      text: 'Anforderungen, Positionen, Formate und Drills pro Sportart. Quellen nur aus sources.js.',
      files: ['content/src/guides/*.js', 'content/src/guides/sources.js'] },
    { id: 'academy', title: 'Academy-Inhalte', sub: 'Briefings, Interview, Campus', accent: '#E879C0',
      text: 'Lange Coach-Briefings (~10 Min), das Twin-Interview und ~100 Campus-Lektionen in 9 Kategorien.',
      files: ['content/src/academy/', 'app/Shared/Sources/CampusLibrary.swift'] },
    { id: 'build', title: 'Content-Build', sub: 'node scripts/build.mjs', accent: '#8a8a93',
      text: 'Baut die Sport-Packs (JSON), animations.json und generierten Swift-Code. Packs und Animationen liefert das Backend aus; Animations-Fixes brauchen kein App-Update.',
      files: ['content/scripts/build.mjs', 'content/dist/', 'app/Shared/Sources/Generated/'] },
  ] },
  { col: 'Algorithmus (auf dem Handy)', nodes: [
    { id: 'today', title: 'TodayEngine', sub: 'Baut den Tag aus echten Daten', accent: '#FB7A35',
      text: 'Liest Check-in, Kalender, Spiele, Training, Schmerz, Health, Twin und die letzten 7 Tage und macht daraus einen TrainingDay.',
      files: ['app/Shared/Sources/TodayEngine.swift', 'app/Shared/Sources/AthleteContext.swift'] },
    { id: 'planner', title: 'SessionPlanner', sub: 'Entscheidet: welche Einheit, wie lang, was meiden', accent: '#FB7A35',
      text: 'Regelbasiert nach docs/TRAINING-RESEARCH.md. Ergebnis: SessionDecision mit Typ, Dauer, Zielen, Verboten und Gründen.',
      files: ['app/Shared/Sources/WorkoutEngine.swift', 'app/Shared/Sources/SportDemands.swift', 'app/Shared/Sources/ConditioningEngine.swift'] },
    { id: 'gym', title: 'Gym-Planer', sub: 'Oberkörper / Beine / Core / Ganzkörper', accent: '#FB7A35',
      text: 'GymAdvisor wählt Fokus und Länge aus Erholung je Region, Spielen, Training, Schlaf und Zielen. Anker halten 4 Wochen, Zubehör rotiert.',
      files: ['app/Shared/Sources/GymFocus.swift', 'app/Shared/Sources/GymStore.swift', 'docs/GYM-ALGORITHM-RESEARCH.md'] },
    { id: 'builder', title: 'SessionBuilder', sub: 'Wählt die Übungen', accent: '#FB7A35',
      text: 'Füllt Blöcke (Vorbereitung, Power, Sport, Kraft, Rumpf, Kondition, Mobilität) mit Übungen, die zur Sportart, Position, Ausrüstung, zum Alter und zu Schmerzen passen. Dazu "Warum dieser Plan?".',
      files: ['app/Shared/Sources/SessionBuilder.swift', 'app/Shared/Sources/PlanExplanation.swift'] },
  ] },
  { col: 'App', nodes: [
    { id: 'home', title: 'Home', sub: 'Check-in, Plan des Tages, Wettkämpfe', accent: '#6E9BFF',
      text: 'Morgen-Check-in (Bereitschaft als Wort, nie als Zahl), heutiger Plan, Wettkampf-Hub, Tell AthleteOS.',
      files: ['app/Shared/Sources/HomeView.swift', 'app/Shared/Sources/CompetitionViews.swift'] },
    { id: 'workout', title: 'Workout', sub: 'Gym nach Fokus, Live-Session, Logs', accent: '#FB7A35',
      text: 'Gym-Auswahl, Live-Session mit Sätzen und Pausen, Körperkarte, Training-Historie.',
      files: ['app/Shared/Sources/WorkoutTabView.swift', 'app/Shared/Sources/LiveSessionView.swift', 'app/Shared/Sources/GymSetupView.swift'] },
    { id: 'twin', title: 'Academy · Twin', sub: 'Analyse des Athleten, keine Scores', accent: '#E879C0',
      text: 'TwinAnalysis findet Erkenntnisse aus den eigenen Daten; "Deine letzten 7 Tage" zeigt den Körper nach Belastung gefärbt. Campus und Fortschritt liegen auch hier.',
      files: ['app/Shared/Sources/TwinAnalysis.swift', 'app/Shared/Sources/TwinWeekView.swift', 'app/Shared/Sources/CampusPage.swift'] },
    { id: 'health', title: 'Apple Health', sub: 'Einzige Wearable-Quelle', accent: '#6E9BFF',
      text: 'Schlaf, Herz, Schritte, Workouts von jeder Uhr über HealthKit. Health-Workouts zählen als Training und werden kurz nachgefragt. Bleibt auf dem Handy.',
      files: ['app/Shared/Sources/HealthKitManager.swift', 'app/Shared/Sources/HealthWorkoutInbox.swift', 'app/Shared/Sources/HealthMetric.swift'] },
  ] },
  { col: 'Server & Werkzeuge', nodes: [
    { id: 'backend', title: 'Backend', sub: 'api.lejacob.dev/fitness', accent: '#A3D9A5',
      text: 'Express + Prisma + Postgres: Sync (Twin verschlüsselt), Teams und Coach-Dashboard, Eltern-E-Mails, Packs und Animationen. Deploy per docker compose auf eurem Server.',
      files: ['backend/', 'backend/deploy/'] },
    { id: 'ci', title: 'CI & TestFlight', sub: 'GitHub Actions', accent: '#8a8a93',
      text: 'check.yml baut und testet jeden Push; testflight.yml lädt Builds hoch (täglich 06:00 UTC); screenshots.yml; asc-*.yml für App Store Connect.',
      files: ['.github/workflows/', 'tools/asc.mjs'] },
    { id: 'agents', title: 'Claude-Agenten', sub: 'Team-Sync, Content-Check, Release', accent: '#E879C0',
      text: 'Laufen auf platform.claude.com: Team-Sync Mo/Mi/Fr, Content-Check montags, Release-Helfer bei Bedarf. Berichten als GitHub-Issues.',
      files: ['~/athleteos-agents (lokal)'] },
    { id: 'portal', title: 'Diese Seite', sub: 'Render, baut bei jedem Push', accent: '#FB7A35',
      text: 'Führt den echten Swift-Algorithmus der App aus (tools/engine-sources.sh kompiliert dieselben Dateien wie der Test-Harness).',
      files: ['devportal/', 'render.yaml', 'tools/engine-sources.sh'] },
  ] },
];

const FLOW = [
  ['Morgen-Check-in', 'Schlaf, Energie, Muskelkater, Stress, Schmerz → ReadinessLevel (low / below normal / normal / good).'],
  ['Der Tag wird gebaut', 'TodayEngine: Sportart, Position, Saisonphase, heute Training oder Spiel, Tage bis zum nächsten Spiel, Prüfungswoche, Reisen, Health-Schlaf, die letzten 7 Tage (RecentLoad).'],
  ['Twin & Reflexion lenken', 'Twin-Erkenntnisse (langsame Erholung, Belastungssprung, Kraft ohne Schnelligkeit) und die Abend-Reflexion verschieben die Entscheidung.'],
  ['Entscheidung', 'SessionPlanner.decide → Typ (Gym, nach dem Training, Vorabend, Kondition, Regeneration, Mobilität, Unterwegs, Ruhe), Dauer, Hauptziele, was heute gemieden wird, und die Gründe als Codes.'],
  ['Gym-Fokus', 'GymAdvisor: Oberkörper, Beine, Core oder Ganzkörper und 30/60/90 Min, aus Erholung je Region und den nächsten Spielen.'],
  ['Übungen', 'SessionBuilder füllt die Blöcke aus dem Katalog: nur allgemeine Übungen und Drills der eigenen Sportart/Position, passend zu Ausrüstung, Alter, Erfahrung und Schmerz.'],
  ['Erklärung', 'PlanExplanation beantwortet "Warum dieser Plan?" in zehn Fragen.'],
  ['Training & Rückfluss', 'Gelogte Sätze und Health-Workouts fließen in Körperkarte, Twin und den nächsten Tag zurück.'],
];

function renderOverview() {
  $('#eco').innerHTML = ECO.map((c) => `<div class="col"><h4>${esc(c.col)}</h4>${c.nodes.map((n) =>
    `<button class="node" data-node="${n.id}" style="--accent:${n.accent}"><b>${esc(n.title)}</b><span>${esc(n.sub)}</span></button>`).join('')}</div>`).join('');
  $('#eco').addEventListener('click', (e) => {
    const btn = e.target.closest('.node'); if (!btn) return;
    const node = ECO.flatMap((c) => c.nodes).find((n) => n.id === btn.dataset.node);
    document.querySelectorAll('.node').forEach((b) => b.classList.toggle('on', b === btn));
    const d = $('#eco-detail'); d.classList.add('on');
    d.innerHTML = `<h3>${esc(node.title)}</h3><p>${esc(node.text)}</p><ul>${node.files.map((f) => `<li><code>${esc(f)}</code></li>`).join('')}</ul>`;
  });
  $('#flow').innerHTML = FLOW.map(([t, s]) => `<li><div><b>${esc(t)}</b><span>${esc(s)}</span></div></li>`).join('');
}

function renderCounts() {
  const c = META.counts;
  $('#counts').innerHTML = [[c.featuredSports, 'Hauptsportarten'], [c.sports, 'Sportarten insgesamt'], [c.items, 'Übungen im Katalog'],
    [META.choices.sessionType.length, 'Einheitstypen'], [META.choices.planReason.length, 'Entscheidungsgründe']]
    .map(([v, l]) => `<div class="count"><b>${v}</b><span>${l}</span></div>`).join('');
}

// ---------------------------------------------------------------- Sportarten
let currentSport = null;
function renderSportList() {
  const q = $('#sport-search').value.trim().toLowerCase();
  const onlyFeatured = $('#sport-featured').checked;
  const list = META.sports.filter((s) => (!onlyFeatured || s.featured) && (!q || s.name.toLowerCase().includes(q)));
  $('#sport-list').innerHTML = list.map((s) => `<button data-slug="${s.slug}" class="${s.slug === currentSport ? 'on' : ''}">${esc(s.name)}<small>${s.drills} Drills</small></button>`).join('');
  if (!currentSport && list[0]) showSport(list[0].slug);
}
function showSport(slug) {
  currentSport = slug;
  document.querySelectorAll('#sport-list button').forEach((b) => b.classList.toggle('on', b.dataset.slug === slug));
  const s = META.sports.find((x) => x.slug === slug);
  const weights = Object.entries(s.weights).sort((a, b) => b[1] - a[1]);
  const max = Math.max(...weights.map((w) => w[1]), 1);
  const cells = META.matrix[slug];
  $('#sport-detail').innerHTML = `
    <h2 style="margin-top:0">${esc(s.name)} ${s.featured ? '<span class="chip">Hauptsportart</span>' : ''}</h2>
    <div class="kv">
      <div><b>${s.drills}</b><span>eigene Drills</span></div>
      <div><b>${s.exercisesThatFit}</b><span>passende Übungen gesamt</span></div>
      <div><b>${s.typicalSessionLength}</b><span>Min typisches Training</span></div>
      <div><b>${s.typicalWeeklyGames}</b><span>Spiele pro Woche</span></div>
      <div><b>${s.practiceConditioning}/3</b><span>Kondition durchs Training</span></div>
      <div><b>${s.practiceLegLoad}/3</b><span>Beinbelastung durchs Training</span></div>
      <div><b>${s.weeklyConditioningWithoutPractice}</b><span>Min Kondition/Woche ohne Training</span></div>
      <div><b>${esc(human(s.conditioningNeed))}</b><span>Konditionsbedarf</span></div>
    </div>
    <h3>Was die Sportart braucht (Gewichtung im Algorithmus)</h3>
    <div class="bars">${weights.map(([k, v]) => `<div class="bar">${esc(human(k))}<i style="width:${(v / max) * 100}%"></i><em>${v.toFixed(2)}</em></div>`).join('')}</div>
    <h3>Positionen</h3><div class="tags">${s.positions.map((p) => `<span class="chip">${esc(p.name)}</span>`).join('') || '<span class="muted">keine</span>'}</div>
    ${s.formats.length ? `<h3>Formate</h3><div class="tags">${s.formats.map((p) => `<span class="chip">${esc(p.name)}</span>`).join('')}</div>` : ''}
    <h3>Belastete Bereiche</h3><div class="tags">${s.commonLoadAreas.map((a) => `<span class="chip">${esc(a)}</span>`).join('')}</div>
    <p class="muted">Saison: ${esc(s.season)} · Kontakt: ${esc(s.contactLevel)}</p>
    ${cells ? `<h3>Was der Algorithmus typischerweise plant</h3>${cells.map((c) => `<p>${typeChip(c.sessionType)} ${esc(SCENARIO_DE[c.scenario] || scenarioTitle(c.scenario))}${c.minutes ? ` · ${c.minutes} Min` : ''}</p>`).join('')}` : ''}
    <p><button class="quiet" id="sport-to-lab">Im Labor ausprobieren</button></p>`;
  $('#sport-to-lab').onclick = () => { setForm({ ...DEFAULTS, sport: slug }); show('lab'); run(); };
}
$('#sport-search').addEventListener('input', renderSportList);
$('#sport-featured').addEventListener('change', renderSportList);
$('#sport-list').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) showSport(b.dataset.slug); });

// ---------------------------------------------------------------- Matrix
const scenarioTitle = (id) => (META.matrixScenarios.find((s) => s.id === id) || {}).title || id;
const SCENARIO_DE = {
  'offseason-gym': 'Off-Season, kein Training', 'preseason-gym': 'Pre-Season, kein Training',
  'inseason-after-practice': 'Saison, nach normalem Training', 'game-eve': 'Saison, morgen Spiel',
  'day-after-game': 'Tag nach dem Spiel', tired: 'Müde, Muskelkater in den Beinen',
};
const SCENARIO_FORM = {
  'offseason-gym': { phase: 'OFF_SEASON' }, 'preseason-gym': { phase: 'PRE_SEASON' },
  'inseason-after-practice': { phase: 'IN_SEASON', practice: 'normal', daysToNextGame: 3 },
  'game-eve': { phase: 'IN_SEASON', daysToNextGame: 1 },
  'day-after-game': { phase: 'IN_SEASON', daysToNextGame: 6, daysSinceLastGame: 1 },
  tired: { phase: 'IN_SEASON', readiness: 'low', soreLegs: true },
};
function renderMatrix() {
  $('#type-legend').innerHTML = Object.keys(TYPE).map(typeChip).join('');
  const sports = META.sports.filter((s) => META.matrix[s.slug]);
  $('#matrix-table').innerHTML = `<thead><tr><th>Sportart</th>${META.matrixScenarios.map((s) => `<th>${esc(SCENARIO_DE[s.id] || s.title)}</th>`).join('')}</tr></thead>
    <tbody>${sports.map((s) => `<tr><th>${esc(s.name)}</th>${META.matrix[s.slug].map((c, i) =>
      `<td data-sport="${s.slug}" data-i="${i}"><button class="cell">${typeChip(c.sessionType)}<small>${c.minutes ? c.minutes + ' Min · ' : ''}${c.exercises.length} Übungen</small></button></td>`).join('')}</tr>`).join('')}</tbody>`;
}
$('#matrix-table').addEventListener('click', (e) => {
  const td = e.target.closest('td[data-sport]'); if (!td) return;
  document.querySelectorAll('#matrix-table td').forEach((x) => x.classList.toggle('on', x === td));
  const c = META.matrix[td.dataset.sport][+td.dataset.i];
  const sport = META.sports.find((s) => s.slug === td.dataset.sport);
  const d = $('#matrix-detail'); d.classList.add('on');
  d.innerHTML = `<h3>${esc(sport.name)} · ${esc(SCENARIO_DE[c.scenario] || c.scenario)}</h3>
    <p>${typeChip(c.sessionType)} ${esc(c.title || '')} ${c.minutes ? '· ' + c.minutes + ' Min' : ''}</p>
    <p class="muted">Gründe: ${c.reasons.map(human).join(' · ') || '–'}</p>
    <ol>${c.exercises.map((x) => `<li>${esc(x)}</li>`).join('')}</ol>
    <button class="quiet" id="matrix-to-lab">Im Labor öffnen und verändern</button>`;
  $('#matrix-to-lab').onclick = () => { setForm({ ...DEFAULTS, sport: sport.slug, ...SCENARIO_FORM[c.scenario] }); show('lab'); run(); };
});

// ---------------------------------------------------------------- Labor
const DEFAULTS = {
  sport: 'soccer', position: '', format: '', age: 16, experience: 'intermediate', phase: 'IN_SEASON', goals: [],
  practice: '', gameToday: false, daysToNextGame: '', daysSinceLastGame: '', daysToKeyEvent: '',
  readiness: 'normal', soreLegs: false, painAreas: [], illnessReturnDay: '', examOrLongDay: false, daysTrainedInARow: 0,
  availableMinutes: '', plannedGymDay: true, travelling: false, beforeSession: false, evening: false,
  twin: [], said: [], reflectionDayFelt: '', reflectionBodyFelt: '', requested: '',
  gymFocus: 'auto', gymLength: '', lowerDaysAgo: '', upperDaysAgo: '', coreDaysAgo: '',
  equipment: 'fullGym', contactsLeft: 100, jumpedYesterday: false, trainsUnderCoach: false, seed: '1',
  recent: [],
};
const opt = (v, l, cur) => `<option value="${esc(v)}" ${String(cur) === String(v) ? 'selected' : ''}>${esc(l)}</option>`;
const PHASE_DE = { OFF_SEASON: 'Off-Season', PRE_SEASON: 'Pre-Season', IN_SEASON: 'In der Saison', POST_SEASON: 'Nach der Saison' };
const READY_DE = { low: 'Niedrig (Erholen)', belowNormal: 'Etwas unter normal', normal: 'Normal', good: 'Gut' };

function buildForm() {
  const c = META.choices;
  const sports = META.sports;
  $('#lab-form').innerHTML = `
    <fieldset><legend>Athlet</legend>
      <label class="field">Sportart<select name="sport">${sports.map((s) => opt(s.slug, s.name + (s.featured ? '' : ' ·'))).join('')}</select></label>
      <label class="field">Position<select name="position"></select></label>
      <label class="field">Format<select name="format"></select></label>
      <label class="field">Alter<input type="number" name="age" min="13" max="25"></label>
      <label class="field">Erfahrung<select name="experience">${c.experience.map((x) => opt(x, human(x))).join('')}</select></label>
      <label class="field">Ausrüstung<select name="equipment">${opt('fullGym', 'Volles Gym')}${opt('home', 'Zuhause (Hanteln, Bänder)')}${opt('bodyweight', 'Nur Körpergewicht')}</select></label>
      <label class="field">Trainiert unter Coach<input type="checkbox" name="trainsUnderCoach"></label>
      <div>Ziele<div class="multi" data-multi="goals">${c.capacity.map((x) => `<label><input type="checkbox" value="${x}">${esc(human(x))}</label>`).join('')}</div></div>
    </fieldset>
    <fieldset><legend>Der Tag</legend>
      <label class="field">Saisonphase<select name="phase">${c.phase.map((x) => opt(x, PHASE_DE[x] || x)).join('')}</select></label>
      <label class="field">Training heute<select name="practice">${opt('', 'Kein Training')}${opt('light', 'Leicht')}${opt('normal', 'Normal')}${opt('hard', 'Hart')}</select></label>
      <label class="field">Spiel heute<input type="checkbox" name="gameToday"></label>
      <label class="field">Tage bis zum nächsten Spiel<input type="number" name="daysToNextGame" min="0" max="30" placeholder="keins"></label>
      <label class="field">Tage seit dem letzten Spiel<input type="number" name="daysSinceLastGame" min="0" max="30" placeholder="–"></label>
      <label class="field">Tage bis Turnier/Meisterschaft<input type="number" name="daysToKeyEvent" min="0" max="60" placeholder="keins"></label>
      <label class="field">Verfügbare Minuten<input type="number" name="availableMinutes" min="5" max="120" placeholder="offen"></label>
      <label class="field">Geplanter Gym-Tag<input type="checkbox" name="plannedGymDay"></label>
      <label class="field">Unterwegs / Reise<input type="checkbox" name="travelling"></label>
      <label class="field">Prüfung / langer Tag<input type="checkbox" name="examOrLongDay"></label>
      <label class="field">Vor dem Training<input type="checkbox" name="beforeSession"></label>
      <label class="field">Abends<input type="checkbox" name="evening"></label>
      <label class="field">Tage am Stück trainiert<input type="number" name="daysTrainedInARow" min="0" max="14"></label>
      <div>Athlet sagt heute<div class="multi" data-multi="said">${c.dayChoice.map((x) => `<label><input type="checkbox" value="${x}">${esc(human(x))}</label>`).join('')}</div></div>
    </fieldset>
    <fieldset><legend>Körper</legend>
      <label class="field">Bereitschaft<select name="readiness">${c.readiness.map((x) => opt(x, READY_DE[x] || x)).join('')}</select></label>
      <label class="field">Muskelkater Beine<input type="checkbox" name="soreLegs"></label>
      <label class="field">Zurück nach Krankheit (Tag)<input type="number" name="illnessReturnDay" min="1" max="14" placeholder="–"></label>
      <div>Schmerz<div class="multi" data-multi="painAreas">${c.painArea.map((x) => `<label><input type="checkbox" value="${x}">${esc(human(x))}</label>`).join('')}</div></div>
      <label class="field">Reflexion: Tag war (1–4)<input type="number" name="reflectionDayFelt" min="1" max="4" placeholder="–"></label>
      <label class="field">Reflexion: Körper (1–4)<input type="number" name="reflectionBodyFelt" min="1" max="4" placeholder="–"></label>
      <div>Twin-Steuerung<div class="multi" data-multi="twin">${c.twinSteer.map((x) => `<label><input type="checkbox" value="${x}">${esc(human(x))}</label>`).join('')}</div></div>
    </fieldset>
    <fieldset><legend>Letzte 7 Tage</legend>
      <div class="recent" id="recent"></div>
    </fieldset>
    <fieldset><legend>Gym & Sonstiges</legend>
      <label class="field">Gym-Fokus<select name="gymFocus">${c.gymFocus.map((x) => opt(x, x === 'auto' ? 'Algorithmus wählt' : human(x))).join('')}</select></label>
      <label class="field">Gym-Länge<select name="gymLength">${opt('', 'Algorithmus wählt')}${c.gymLength.map((x) => opt(x, x + ' Min')).join('')}</select></label>
      <label class="field">Beine zuletzt vor (Tagen)<input type="number" name="lowerDaysAgo" min="0" max="14" placeholder="> 14"></label>
      <label class="field">Oberkörper zuletzt vor<input type="number" name="upperDaysAgo" min="0" max="14" placeholder="> 14"></label>
      <label class="field">Core zuletzt vor<input type="number" name="coreDaysAgo" min="0" max="14" placeholder="> 14"></label>
      <label class="field">Einheit erzwingen<select name="requested">${opt('', 'Nein, Algorithmus entscheidet')}${c.sessionType.map((x) => opt(x, (TYPE[x] || {}).de || x)).join('')}</select></label>
      <label class="field">Sprünge übrig diese Woche<input type="number" name="contactsLeft" min="0" max="200"></label>
      <label class="field">Gestern Sprungblock<input type="checkbox" name="jumpedYesterday"></label>
      <label class="field">Variante (Seed)<input type="text" name="seed" style="background:var(--panel2);border:1px solid var(--line2);color:var(--ink);border-radius:10px;padding:8px 10px"></label>
      <button type="button" class="quiet" id="reset">Zurücksetzen</button>
    </fieldset>`;
  $('#lab-form').addEventListener('change', (e) => {
    if (e.target.name === 'sport') { fillPositions(e.target.value); }
    if (e.target.closest('.multi')) e.target.closest('label').classList.toggle('on', e.target.checked);
  });
  $('#reset').onclick = () => { setForm(DEFAULTS); run(); };
}

function fillPositions(slug, pos = '', fmt = '') {
  const s = META.sports.find((x) => x.slug === slug) || { positions: [], formats: [] };
  $('[name=position]').innerHTML = opt('', 'Keine') + s.positions.map((p) => opt(p.slug, p.name, pos)).join('');
  $('[name=format]').innerHTML = opt('', 'Standard') + s.formats.map((p) => opt(p.slug, p.name, fmt)).join('');
}

function renderRecent(recent) {
  const byDay = Object.fromEntries((recent || []).map((r) => [r.daysAgo, r]));
  $('#recent').innerHTML = `<div class="row"><span></span><span>Training</span><span>Spiel / harte Beine</span><span>Kond.-Min</span></div>` +
    [1, 2, 3, 4, 5, 6, 7].map((d) => { const r = byDay[d] || {}; return `<div class="row" data-day="${d}">
      <span>vor ${d} T.</span>
      <select data-k="practice">${opt('', '–', r.practice || '')}${opt('light', 'leicht', r.practice)}${opt('normal', 'normal', r.practice)}${opt('hard', 'hart', r.practice)}</select>
      <select data-k="extra">${opt('', '–', '')}${opt('game', 'Spiel', r.game ? 'game' : '')}${opt('heavy', 'harte Beine', r.heavyLower && !r.game ? 'heavy' : '')}</select>
      <input type="number" data-k="cond" min="0" max="120" value="${r.conditioningMinutes || ''}" placeholder="0">
    </div>`; }).join('');
}

function setForm(s) {
  const f = $('#lab-form');
  f.querySelector('[name=sport]').value = s.sport;
  fillPositions(s.sport, s.position, s.format);
  for (const [k, v] of Object.entries(s)) {
    const el = f.querySelector(`[name="${k}"]`);
    if (el && k !== 'sport') { if (el.type === 'checkbox') el.checked = !!v; else el.value = v ?? ''; }
    const multi = f.querySelector(`[data-multi="${k}"]`);
    if (multi) multi.querySelectorAll('input').forEach((i) => { i.checked = (v || []).includes(i.value); i.closest('label').classList.toggle('on', i.checked); });
  }
  renderRecent(s.recent);
}

function readForm() {
  const f = $('#lab-form');
  const s = {};
  for (const el of f.querySelectorAll('[name]')) s[el.name] = el.type === 'checkbox' ? el.checked : el.value;
  f.querySelectorAll('[data-multi]').forEach((m) => { s[m.dataset.multi] = [...m.querySelectorAll('input:checked')].map((i) => i.value); });
  s.recent = [...f.querySelectorAll('#recent .row[data-day]')].map((row) => {
    const p = row.querySelector('[data-k=practice]').value, x = row.querySelector('[data-k=extra]').value, c = +row.querySelector('[data-k=cond]').value || 0;
    return { daysAgo: +row.dataset.day, practice: p || undefined, game: x === 'game', heavyLower: x === 'heavy', conditioningMinutes: c };
  }).filter((r) => r.practice || r.game || r.heavyLower || r.conditioningMinutes);
  return s;
}

// The form as the engine's request: numbers as numbers, blanks left out.
function toRequest(s) {
  const out = {};
  const ints = ['age', 'daysToNextGame', 'daysSinceLastGame', 'daysToKeyEvent', 'illnessReturnDay', 'daysTrainedInARow', 'availableMinutes',
    'reflectionDayFelt', 'reflectionBodyFelt', 'gymLength', 'lowerDaysAgo', 'upperDaysAgo', 'coreDaysAgo', 'contactsLeft'];
  for (const [k, v] of Object.entries(s)) {
    if (v === '' || v === undefined || (Array.isArray(v) && !v.length && k !== 'recent')) continue;
    out[k] = ints.includes(k) ? Number(v) : v;
  }
  return out;
}

let pinned = null, last = null;
async function run() {
  const scenario = readForm();
  history.replaceState(null, '', '#lab?' + encodeURIComponent(JSON.stringify(toRequest(scenario))));
  $('#result').innerHTML = '<p class="muted">Algorithmus läuft…</p>';
  try {
    const res = await fetch('/api/plan', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(toRequest(scenario)) });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || res.statusText);
    last = { scenario, out: data };
    $('#pin').disabled = false;
    renderResult();
  } catch (e) {
    $('#result').innerHTML = `<p class="err">Fehler: ${esc(e.message)}</p>`;
  }
}

function changedFields(a, b) {
  const keys = new Set([...Object.keys(a), ...Object.keys(b)]);
  return [...keys].filter((k) => JSON.stringify(a[k]) !== JSON.stringify(b[k]));
}

function resultCard(out, other) {
  const d = out.decision;
  const otherSlugs = other ? new Set(other.items.map((i) => i.slug)) : null;
  const blocks = [];
  for (const it of out.items) {
    const key = it.blockTitle || 'Weitere';
    let b = blocks.find((x) => x.key === key); if (!b) blocks.push(b = { key, items: [] });
    b.items.push(it);
  }
  const gone = other ? other.items.filter((i) => !out.items.some((x) => x.slug === i.slug)) : [];
  return `<div class="panel">
    <div class="res-head">
      <div>${typeChip(d.sessionType)}</div>
      <div class="type">${esc(out.title || (TYPE[d.sessionType] || {}).de || d.sessionType)}</div>
      ${out.summary ? `<div class="sum">${esc(out.summary)}</div>` : ''}
    </div>
    <div class="figs" style="margin-top:12px">
      <div><b>${out.minutes ?? d.durationTarget}</b><span>Minuten (Ziel ${d.durationTarget})</span></div>
      <div><b>${out.items.length}</b><span>Übungen</span></div>
      <div><b>${esc(human(out.stage))}</b><span>Trainingsstufe</span></div>
      <div><b>${d.legBudget}</b><span>Bein-Budget</span></div>
      ${d.conditioning ? `<div><b>${esc(human(d.conditioning))}</b><span>Kondition ${d.conditioningMinutes} Min</span></div>` : ''}
    </div>
    <h3>Warum (Gründe)</h3><div class="tags">${out.reasons.map((r) => `<span class="chip" title="${esc(r.code)}">${esc(human(r.code))}</span>`).join('') || '–'}</div>
    <h3>Ziele</h3><div class="tags">${d.primaryTargets.map((x) => `<span class="chip">${esc(human(x))}</span>`).join('')}${d.maintain.map((x) => `<span class="chip" style="opacity:.6">halten: ${esc(human(x))}</span>`).join('')}</div>
    ${out.avoid.length ? `<h3>Heute gemieden</h3><div class="tags">${out.avoid.map((a) => `<span class="chip">${esc(a.text)}</span>`).join('')}</div>` : ''}
    ${out.gym ? `<h3>Gym-Berater</h3><p class="muted">Vorschlag: <b>${esc(human(out.gym.focus))}</b>, ${out.gym.length} Min – ${esc(out.gym.reason)}${out.gym.chosenFocus !== out.gym.focus ? ` · gewählt: ${esc(human(out.gym.chosenFocus))}` : ''}</p>
      ${Object.keys(out.gym.notToday).length ? `<p class="muted">Heute nicht: ${Object.entries(out.gym.notToday).map(([k, v]) => `${esc(human(k))} (${esc(v)})`).join(' · ')}</p>` : ''}` : ''}
    ${d.gymNote && (!out.gym || d.gymNote !== out.gym.reason) ? `<p class="muted">${esc(d.gymNote)}</p>` : ''}
    ${blocks.map((b) => `<div class="block"><h4>${esc(b.key)}</h4>${b.items.map((it) => `
      <div class="item ${otherSlugs && !otherSlugs.has(it.slug) ? 'new' : ''}">
        <b>${esc(it.name)}</b><span class="dose">${esc(it.dose)}${it.restSec ? ` · ${it.restSec}s Pause` : ''}</span>
        <span class="why">${esc(it.rationale)}${it.effort ? ' · ' + esc(it.effort) : ''}${it.muscles.length ? ' · ' + esc(it.muscles.slice(0, 4).join(', ')) : ''}</span>
      </div>`).join('')}</div>`).join('')}
    ${gone.length ? `<div class="block"><h4>Im Vergleich weggefallen</h4>${gone.map((it) => `<div class="item gone"><b>${esc(it.name)}</b><span class="dose">${esc(it.dose)}</span></div>`).join('')}</div>` : ''}
    ${out.explanation.length ? `<details><summary>"Warum dieser Plan?" wie in der App</summary>${out.explanation.map((p) => `<div class="qa"><b>${esc(p.question)}</b><span>${esc(p.answer)}</span></div>`).join('')}</details>` : ''}
    <details><summary>Rohdaten (JSON)</summary><pre>${esc(JSON.stringify(out, null, 2))}</pre></details>
  </div>`;
}

function renderResult() {
  if (!last) return;
  if (pinned) {
    const changes = changedFields(toRequest(pinned.scenario), toRequest(last.scenario));
    $('#result').innerHTML = `<p class="diffnote">Verändert: <b>${changes.map(esc).join(', ') || 'nichts'}</b>. Links gemerkt, rechts aktuell; grün = neu, durchgestrichen = weggefallen.</p>
      <div class="cols two">${resultCard(pinned.out, null)}${resultCard(last.out, pinned.out)}</div>`;
  } else {
    $('#result').innerHTML = `<div class="cols">${resultCard(last.out, null)}</div>`;
  }
}

$('#run').onclick = (e) => { e.preventDefault(); run(); };
$('#pin').onclick = () => { pinned = last; $('#unpin').hidden = false; renderResult(); };
$('#unpin').onclick = () => { pinned = null; $('#unpin').hidden = true; renderResult(); };
$('#share').onclick = async () => { await navigator.clipboard.writeText(location.href).catch(() => {}); $('#share').textContent = 'Kopiert'; setTimeout(() => ($('#share').textContent = 'Link kopieren'), 1500); };
$('#lab-form').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); run(); } });

// ---------------------------------------------------------------- Doku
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

// ---------------------------------------------------------------- Start
(async function start() {
  renderOverview();
  fetch('/api/info').then((r) => r.json()).then((i) => { $('#build').textContent = 'Stand ' + String(i.commit).slice(0, 7); }).catch(() => {});
  try {
    META = await fetch('/api/meta').then((r) => { if (!r.ok) throw new Error('meta ' + r.status); return r.json(); });
  } catch (e) {
    $('#counts').innerHTML = `<p class="err">Algorithmus nicht erreichbar: ${esc(e.message)}</p>`; return;
  }
  renderCounts();
  renderSportList();
  renderMatrix();
  buildForm();
  let initial = DEFAULTS;
  const [tab, query] = location.hash.slice(1).split('?');
  if (tab === 'lab' && query) { try { initial = { ...DEFAULTS, ...JSON.parse(decodeURIComponent(query)) }; } catch {} }
  setForm(initial);
  if (tab) show(tab);
  if (tab === 'lab') run();
  loadDocs().catch(() => {});
})();
