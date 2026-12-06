// The website is a sports building you walk through: every page is a place,
// drawn in pixel art (website/art/), and the things in each picture are doors
// to other pages. This file is the map: which place each page shows, what in
// the picture can be clicked, and which sports train at which venue.
//
// Spot rectangles are [x, y, w, h] in percent of the scene picture (252 x 168).

export const SPORT_VENUE = {
  court: ['Basketball', 'Volleyball', 'Badminton', 'Team Handball', 'Netball', 'Goalball', 'Boccia', 'Unified Sports', 'Esports (Physical Conditioning)', 'Bowling'],
  rink: ['Ice Hockey'],
  field: ['Soccer', 'Football', 'Flag Football', 'Rugby', 'Lacrosse', 'Field Hockey', 'Ultimate (Frisbee)', 'Spikeball (Roundnet)', 'Marching Band (Physical Conditioning)'],
  track: ['Track & Field', 'Indoor Track & Field', 'Cross Country', 'Triathlon'],
  pool: ['Swimming', 'Water Polo'],
  tennis: ['Tennis', 'Pickleball', 'Squash', 'Racquetball', 'Table Tennis'],
  gymnastics: ['Gymnastics', 'Competitive Cheer / Spirit', 'Competitive Dance / Drill', 'Step / Dance Team', 'Color Guard'],
  dojo: ['Wrestling', 'Judo', 'Fencing'],
  weights: ['Powerlifting', 'Weightlifting', 'Strength & Conditioning Team'],
  mountain: ['Skiing', 'Snowboarding'],
  water: ['Rowing / Crew', 'Sailing', 'Surfing'],
  diamond: ['Baseball', 'Softball'],
  outdoors: ['Golf', 'Disc Golf', 'Cycling', 'Mountain Biking', 'BMX', 'Skateboarding', 'Climbing', 'Equestrian', 'Orienteering', 'Archery', 'Rifle'],
};

// Venue pages, in the order the campus lists them.
export const VENUES = [
  { id: 'court', path: '/sports/court/', name: 'The gym hall', short: 'Gym hall', line: '<b>The gym hall.</b> Courts, nets and a hardwood floor.' },
  { id: 'field', path: '/sports/field/', name: 'The stadium field', short: 'Stadium field', line: '<b>The field.</b> Grass, lines and floodlights.' },
  { id: 'track', path: '/sports/track/', name: 'The track', short: 'Track', line: '<b>The track.</b> Lanes, blocks and the long way round.' },
  { id: 'pool', path: '/sports/pool/', name: 'The pool', short: 'Pool', line: '<b>The pool.</b> Lanes, blocks and a diving tower.' },
  { id: 'tennis', path: '/sports/tennis/', name: 'The racket courts', short: 'Racket courts', line: '<b>The courts.</b> A net, a fence and a basket of balls.' },
  { id: 'gymnastics', path: '/sports/gymnastics/', name: 'The gymnastics hall', short: 'Gymnastics hall', line: '<b>The gymnastics hall.</b> Beam, bars, rings and chalk.' },
  { id: 'dojo', path: '/sports/mat-room/', name: 'The mat room', short: 'Mat room', line: '<b>The mat room.</b> Mats, a ring and a fencing strip.' },
  { id: 'rink', path: '/sports/ice-rink/', name: 'The ice rink', short: 'Ice rink', line: '<b>The rink.</b> Fresh ice before practice.' },
  { id: 'weights', path: '/sports/weight-room/', name: 'The weight room', short: 'Weight room', line: '<b>The weight room.</b> Where strength is the sport.' },
  { id: 'diamond', path: '/sports/diamond/', name: 'The diamond', short: 'Diamond', line: '<b>The diamond.</b> Dirt, chalk and a batting cage.' },
  { id: 'water', path: '/sports/water/', name: 'The boathouse', short: 'Boathouse', line: '<b>The boathouse.</b> Still water at the end of the day.' },
  { id: 'mountain', path: '/sports/mountain/', name: 'The mountain', short: 'Mountain', line: '<b>The mountain.</b> Snow, a lift and a long way down.' },
  { id: 'outdoors', path: '/sports/outdoors/', name: 'The outdoors', short: 'Outdoors', line: '<b>Out on the course.</b> Greens, trails, roads and rock.' },
];

const toCampus = (r) => ({ to: '/sports/', label: 'Out to the campus', r });

// The place each page shows, and its doors. `edges` are ways out of the
// picture: places that lie beyond its left or right side, shown as buttons on
// that side of the screen (`y` = how far down, in % of the screen). `fx` is where the picture keeps
// its centre when a narrow screen crops it (0 = left edge, 1 = right edge).
export const PLACES = {
  '/': { scene: 'locker', name: 'Locker room', fx: 0.62, spots: [
    { to: '/sports/court/', label: 'Into the gym hall', r: [50, 30, 22, 36] },
    { to: '/features/', label: 'What the app does', r: [84, 14, 14, 72] },
    toCampus([0, 0, 40, 38]),
  ] },
  '/open/': { scene: 'locker', name: 'Locker room', fx: 0.62, spots: [] },
  '/features/': { scene: 'weights', name: 'Weight room', fx: 0.55, spots: [
    { to: '/sports/field/', label: 'Out to the field', r: [9, 16, 52, 42] },
    { to: '/sports/weight-room/', label: 'Strength sports', r: [66, 0, 34, 95] },
  ] },
  '/sports/': { scene: 'campus', name: 'Campus', fx: 0.5, spots: [
    { to: '/sports/field/', label: 'Stadium field', r: [2, 52, 44, 12] },
    { to: '/sports/track/', label: 'Track', r: [47, 54, 10, 8] },
    { to: '/sports/court/', label: 'Gym hall', r: [44, 36, 18, 18] },
    { to: '/sports/gymnastics/', label: 'Gymnastics hall', r: [28, 40, 14, 14] },
    { to: '/sports/mat-room/', label: 'Mat room', r: [65, 40, 13, 14] },
    { to: '/sports/pool/', label: 'Pool', r: [79, 40, 21, 17] },
    { to: '/sports/tennis/', label: 'Racket courts', r: [57, 64, 33, 14] },
    { to: '/sports/mountain/', label: 'The mountain', r: [22, 17, 78, 13] },
    { to: '/sports/water/', label: 'The waterfront', r: [1, 40, 26, 11] },
    { to: '/sports/outdoors/', label: 'Golf course & trails', r: [93, 64, 7, 14] },
  ], edges: [
    { to: '/sports/diamond/', label: 'The diamond', side: 'left', y: 24 },
    { to: '/sports/ice-rink/', label: 'Ice rink', side: 'right', y: 25 },
  ] },
  '/coaches/': { scene: 'office', name: "Coach's office", fx: 0.45, spots: [
    { to: '/sports/court/', label: 'Down to the court', r: [28, 3, 45, 50] },
    { to: '/coach/', label: 'Coach dashboard', r: [26, 54, 22, 22] },
  ] },
  '/parents/': { scene: 'stands', name: 'The stands', fx: 0.55, spots: [
    { to: '/sports/court/', label: 'Down to the court', r: [22, 24, 78, 50] },
  ] },
  '/safety/': { scene: 'trainer', name: "Athletic trainer's room", fx: 0.55, spots: [
    toCampus([60, 12, 25, 36]),
    { to: '/pricing/', label: 'Out to the hallway', r: [92, 0, 8, 95] },
  ] },
  '/pricing/': { scene: 'hallway', name: 'Hallway', fx: 0.4, spots: [
    { to: '/sports/court/', label: 'Into the gym hall', r: [77, 50, 14, 26] },
    { to: '/sports/', label: 'All the sports', r: [0, 8, 37, 80] },
  ] },
  '/404.html': { scene: 'storage', name: 'Storage room', fx: 0.6, spots: [
    { to: '/', label: 'Back to the locker room', r: [73, 16, 15, 62] },
  ] },
  '/sports/court/': { spots: [
    toCampus([16, 6, 58, 32]),
    { to: '/', label: 'Locker room', r: [33, 46, 8, 18] },
    { to: '/coaches/', label: "Up to the coach's office", r: [68, 23, 14, 13] },
  ], edges: [
    { to: '/sports/weight-room/', label: 'Weight room', side: 'left', y: 24 },
    { to: '/sports/gymnastics/', label: 'Gymnastics hall', side: 'right', y: 18 },
    { to: '/sports/mat-room/', label: 'Mat room', side: 'right', y: 25 },
    { to: '/safety/', label: "Athletic trainer's room", side: 'right', y: 32 },
  ] },
  '/sports/ice-rink/': { spots: [toCampus([9, 10, 90, 28])] },
  '/sports/field/': { spots: [toCampus([0, 0, 55, 30]), { to: '/sports/mountain/', label: 'The mountain', r: [18, 26, 24, 8] }, { to: '/parents/', label: 'The stands', r: [57, 20, 43, 32] }] },
  '/sports/track/': { spots: [toCampus([0, 0, 60, 30]), { to: '/sports/field/', label: 'Stadium field', r: [0, 30, 28, 16] }, { to: '/sports/mountain/', label: 'The mountain', r: [20, 22, 30, 8] }, { to: '/sports/court/', label: 'Gym hall', r: [65, 25, 35, 25] }] },
  '/sports/pool/': { spots: [toCampus([0, 0, 65, 48])] },
  '/sports/tennis/': { spots: [toCampus([0, 0, 50, 26]), { to: '/sports/mountain/', label: 'The mountain', r: [50, 22, 40, 10] }] },
  '/sports/gymnastics/': { spots: [toCampus([0, 0, 35, 55])] },
  '/sports/mat-room/': { spots: [toCampus([65, 18, 35, 22])] },
  '/sports/weight-room/': { spots: [{ to: '/sports/field/', label: 'Out to the field', r: [9, 16, 52, 42] }, { to: '/features/', label: 'How the app trains you', r: [66, 0, 34, 95] }] },
  '/sports/diamond/': { spots: [toCampus([30, 0, 40, 25]), { to: '/sports/mountain/', label: 'The mountain', r: [50, 24, 45, 10] }] },
  '/sports/water/': { spots: [toCampus([75, 20, 25, 30]), { to: '/sports/mountain/', label: 'The mountain', r: [35, 18, 35, 14] }] },
  '/sports/mountain/': { spots: [toCampus([0, 0, 70, 28])] },
  '/sports/outdoors/': { spots: [toCampus([0, 0, 40, 30]), { to: '/sports/mountain/', label: 'The mountain', r: [20, 22, 40, 12] }] },
};
for (const v of VENUES) Object.assign(PLACES[v.path], { scene: v.id, name: v.short, fx: PLACES[v.path].fx ?? 0.5 });

// Every page with a place can be reached by walking from the campus, and
// every place leads somewhere (checked by build.mjs).
export function unreachable() {
  const seen = new Set(['/sports/']), q = ['/sports/'];
  while (q.length) {
    const p = q.shift();
    for (const d of [...(PLACES[p]?.spots ?? []), ...(PLACES[p]?.edges ?? [])]) if (PLACES[d.to] && !seen.has(d.to)) { seen.add(d.to); q.push(d.to); }
  }
  return Object.keys(PLACES).filter((p) => !seen.has(p) && !['/open/', '/404.html'].includes(p));
}

// Small pixel animations per scene, in scene pixels. Lights that twinkle are
// found in the picture itself; these add dust in sun shafts, a flickering tube
// and moving light on water.
export const FX = {
  locker: { motes: [[30, 34], [58, 30], [196, 140], [160, 156]], flicker: [138, 28, 31, 3] },
  court: { motes: [[40, 20], [150, 20], [217, 150], [67, 160]] },
  gymnastics: { motes: [[20, 20], [90, 15], [200, 150], [60, 160]] },
  stands: { motes: [[60, 10], [170, 10], [240, 120], [120, 130]] },
  pool: { water: [20, 87, 232, 57] },
  rink: { water: [40, 100, 212, 63] },
  water: { water: [102, 93, 150, 64] },
};

// The map: every place, grouped like the building.
export const MAP = [
  ['The building', ['/', '/features/', '/coaches/', '/parents/', '/safety/', '/pricing/']],
  ['The campus', ['/sports/', ...VENUES.map((v) => v.path)]],
];

// Everything the browser needs, shipped as /assets/world.js.
export function worldScript() {
  const places = {};
  for (const [p, v] of Object.entries(PLACES)) places[p] = { scene: v.scene, name: v.name, fx: v.fx ?? 0.5 };
  return `window.AOS_WORLD=${JSON.stringify({ places, fx: FX })};\n`;
}
