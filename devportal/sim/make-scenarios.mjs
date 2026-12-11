// The fictional athlete library for the simulation lab. Writes one scenario
// per file into devportal/sim/scenarios/ (run: node devportal/sim/make-scenarios.mjs).
// Every athlete, schedule and event is invented. Day 0 is a Monday; weekdays
// are 1 = Monday … 7 = Sunday. Season days are relative to day 0.
import { writeFileSync, mkdirSync, readdirSync, unlinkSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const out = join(dirname(fileURLToPath(import.meta.url)), 'scenarios');
mkdirSync(out, { recursive: true });
for (const f of readdirSync(out)) if (f.endsWith('.json')) unlinkSync(join(out, f));

const W = (n) => n * 7; // week n starts on day W(n)
const inSeason = { seasonStartDay: -21, seasonEndDay: 120 };
const offSeason = { seasonStartDay: 140, seasonEndDay: 260 };
const preSeason = { seasonStartDay: 35, seasonEndDay: 160 }; // pre-season, the season starts in week 5

const scenarios = [
  {
    file: '01-basketball-16-inseason',
    title: 'Basketball guard, 16, 12 weeks in season',
    focus: 'Typical in-season block: four practices, two games a week, a tournament, a moved game, an ankle that hurts and comes back.',
    athlete: { id: 'sim-bb16', sport: 'basketball', position: 'guard', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['power', 'strength'] },
    schedule: { practiceDays: [1, 2, 4], practiceIntensity: { 1: 'hard', 2: 'normal', 4: 'light' }, gameDays: [3, 5], ...inSeason },
    days: W(12),
    events: [
      { kind: 'gameMoved', day: W(3) + 4, to: W(3) + 5, announced: W(3) + 2 },
      { kind: 'keyEvent', day: W(8) + 5, until: W(8) + 6, announced: 0, value: 'tournament' },
      { kind: 'pain', day: W(5) + 1, area: 'ankle', level: 'some', resolved: W(5) + 4 },
      { kind: 'shortSleep', day: W(6), until: W(6) + 2, value: '5.5' },
      { kind: 'examWeek', day: W(10), until: W(10) + 4 },
    ],
  },
  {
    file: '02-golf-17-offseason',
    title: 'Golfer, 17, 12 weeks off-season',
    focus: 'Low-contact rotational sport: strength and rotation without sprint and jump volume, no redundant conditioning.',
    athlete: { id: 'sim-golf17', sport: 'golf', age: 17, experience: 'intermediate', equipment: 'fullGym', goals: ['strength', 'power'] },
    schedule: { practiceDays: [2, 4, 6], practiceIntensity: { 2: 'normal', 4: 'normal', 6: 'light' }, ...offSeason },
    days: W(12),
    events: [{ kind: 'pain', day: W(4) + 2, area: 'back', level: 'little', resolved: W(4) + 5 }],
  },
  {
    file: '03-xc-15-beginner',
    title: 'Cross-country runner, 15, first season, beginner in the gym',
    focus: 'Endurance athlete with daily running: strength without extra running, beginner progression, short sleep.',
    athlete: { id: 'sim-xc15', sport: 'cross-country', age: 15, experience: 'beginner', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 2, 3, 4, 5], practiceIntensity: { 2: 'hard', 4: 'hard' }, gameDays: [6], ...inSeason },
    days: W(12),
    events: [
      { kind: 'shortSleep', day: W(3), until: W(3) + 4, value: '6' },
      { kind: 'pain', day: W(7) + 1, area: 'knee', level: 'some' },
    ],
  },
  {
    file: '04-beginner-13-home',
    title: '13-year-old soccer beginner, home equipment only',
    focus: 'Youngest athletes, unsupervised, a few dumbbells and bands: nothing technical, nothing coached, real progressions.',
    athlete: { id: 'sim-soc13', sport: 'soccer', position: 'midfielder', age: 13, experience: 'beginner', equipment: 'home', goals: ['acceleration'] },
    schedule: { practiceDays: [2, 4], gameDays: [6], ...inSeason },
    days: W(12),
  },
  {
    file: '05-soccer-gk-17',
    title: 'Soccer goalkeeper, 17, pre-season into season',
    focus: 'Position work every session, the shift from pre-season to in-season volume.',
    athlete: { id: 'sim-gk17', sport: 'soccer', position: 'goalkeeper', age: 17, experience: 'experienced', equipment: 'fullGym', goals: ['power', 'agility'] },
    schedule: { practiceDays: [1, 2, 4], gameDays: [6], ...preSeason },
    days: W(12),
    events: [{ kind: 'practiceCancelled', day: W(6) + 1 }, { kind: 'extraPractice', day: W(6) + 2, intensity: 'hard' }],
  },
  {
    file: '06-volleyball-middle-18-perf',
    title: 'Volleyball middle blocker, 18, experienced, off-season',
    focus: 'Six-day off-season plan for a performance-stage athlete: landings, jump contacts, balance across six days.',
    athlete: { id: 'sim-vb18', sport: 'volleyball', position: 'middle-blocker', format: 'indoor', age: 18, experience: 'experienced', equipment: 'fullGym', goals: ['verticalJump', 'power'] },
    schedule: { practiceDays: [2, 4], ...offSeason },
    days: W(12),
  },
  {
    file: '07-swimmer-sprinter-16',
    title: 'Sprint swimmer, 16, in season with a meet',
    focus: 'Water practice daily; dry land in the gym, taper before a championship meet.',
    athlete: { id: 'sim-swim16', sport: 'swimming-diving', position: 'sprinter', format: 'standard', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['power'] },
    schedule: { practiceDays: [1, 2, 3, 4, 5], gameDays: [6], noGamesWeeks: [3, 7], ...inSeason },
    days: W(12),
    events: [{ kind: 'keyEvent', day: W(10) + 4, until: W(10) + 6, announced: 0, value: 'championship meet' }],
  },
  {
    file: '08-ice-hockey-d-17-congested',
    title: 'Ice hockey defence, 17, congested schedule',
    focus: 'Three games a week, practices between: how little the engine adds, and whether legs are kept fresh.',
    athlete: { id: 'sim-hockey17', sport: 'ice-hockey', position: 'defence', format: 'ice', age: 17, experience: 'experienced', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 2, 4], gameDays: [3, 5, 6], ...inSeason },
    days: W(8),
  },
  {
    file: '09-track-sprinter-17',
    title: 'Track sprinter, 17, pre-season',
    focus: 'Sprint practice covers max speed; the gym should not add sprint volume after sprint days.',
    athlete: { id: 'sim-sprint17', sport: 'track-and-field', position: 'sprints', format: 'standard', age: 17, experience: 'intermediate', equipment: 'fullGym', goals: ['maxSpeed', 'power'] },
    schedule: { practiceDays: [1, 2, 3, 4, 5], practiceIntensity: { 2: 'hard', 4: 'hard' }, ...preSeason },
    days: W(12),
    events: [{ kind: 'sprintPractice', day: W(1) + 1, until: W(11) + 1 }],
  },
  {
    file: '10-wrestler-16-illness',
    title: 'Wrestler, 16, illness mid-season',
    focus: 'Five days sick, then the return: nothing on return days 1–2, eased after.',
    athlete: { id: 'sim-wr16', sport: 'wrestling', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 2, 3, 4], gameDays: [6], ...inSeason },
    days: W(8),
    events: [{ kind: 'illness', day: W(3) + 1, until: W(3) + 5 }],
  },
  {
    file: '11-baseball-pitcher-17-shoulder',
    title: 'Baseball pitcher, 17, shoulder pain that is never said gone',
    focus: 'Time is never clearance: the shoulder stays out until the athlete says "no pain".',
    athlete: { id: 'sim-pitch17', sport: 'baseball', position: 'pitcher', format: 'standard', age: 17, experience: 'intermediate', equipment: 'fullGym', goals: ['upperStrength'] },
    schedule: { practiceDays: [1, 2, 4], gameDays: [3, 6], ...inSeason },
    days: W(6),
    events: [{ kind: 'pain', day: W(1) + 1, area: 'shoulder', level: 'some' }],
  },
  {
    file: '12-football-lineman-17-head',
    title: 'Football lineman, 17, head knock',
    focus: 'Head pain: no training at all that day; no return ramp for the head.',
    athlete: { id: 'sim-fb17', sport: 'football', position: 'lineman', age: 17, experience: 'experienced', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 2, 3, 4], gameDays: [5], ...inSeason },
    days: W(6),
    events: [{ kind: 'pain', day: W(2) + 5, until: W(2) + 8, area: 'head', level: 'some', resolved: W(3) + 3 }],
  },
  {
    file: '13-tennis-15-limited-time',
    title: 'Tennis player, 15, short on time and travelling',
    focus: 'Limited time on school days, a week of travel without a gym, tournaments on weekends.',
    athlete: { id: 'sim-ten15', sport: 'tennis', age: 15, experience: 'intermediate', equipment: 'fullGym', availableMinutes: 40, goals: ['agility'] },
    schedule: { practiceDays: [1, 3, 5], ...preSeason },
    days: W(10),
    events: [
      { kind: 'travelNoGym', day: W(4), until: W(4) + 6 },
      { kind: 'limitedTime', day: W(2), until: W(2) + 4, minutes: 25 },
      { kind: 'keyEvent', day: W(7) + 5, until: W(7) + 6, announced: 0 },
    ],
  },
  {
    file: '14-rower-18-outside-runs',
    title: 'Rower, 18, runs outside the plan',
    focus: 'Hard runs logged from Health count as leg load; an outside gym session counts too.',
    athlete: { id: 'sim-row18', sport: 'rowing', age: 18, experience: 'experienced', equipment: 'fullGym', goals: ['strength', 'aerobicFitness'] },
    schedule: { practiceDays: [1, 2, 3, 4, 5], ...offSeason },
    days: W(8),
    events: [
      { kind: 'healthRun', day: W(1) + 5, minutes: 75, effort: 8, value: 'Run' },
      { kind: 'healthRun', day: W(3) + 5, minutes: 95, effort: 7, value: 'Run' },
      { kind: 'outsideWorkout', day: W(5) + 5, minutes: 60, effort: 8, value: 'legs' },
    ],
  },
  {
    file: '15-skier-16-offseason',
    title: 'Alpine skier, 16, summer off-season',
    focus: 'A winter sport trained in summer: strength base, no on-snow items in the gym.',
    athlete: { id: 'sim-ski16', sport: 'skiing', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['strength', 'power'] },
    schedule: { practiceDays: [3], ...offSeason },
    days: W(12),
  },
  {
    file: '16-lacrosse-midfield-16-missed',
    title: 'Lacrosse midfielder, 16, misses sessions',
    focus: 'Missed sessions and a two-week break: comeback dosing, no jump back to old loads.',
    athlete: { id: 'sim-lax16', sport: 'lacrosse', position: 'midfield', format: 'field', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['acceleration'] },
    schedule: { practiceDays: [1, 3], gameDays: [6], ...preSeason },
    days: W(12),
    events: [
      { kind: 'missedSession', day: W(2), until: W(2) + 6 },
      { kind: 'break', day: W(5), until: W(6) + 6 },
    ],
  },
  {
    file: '17-gymnast-14',
    title: 'Gymnast, 14, high practice volume',
    focus: 'Young athlete, many hours of practice: what little the gym adds, technique limits by age.',
    athlete: { id: 'sim-gym14', sport: 'gymnastics', age: 14, experience: 'intermediate', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 2, 3, 4, 5], practiceIntensity: { 1: 'hard', 3: 'hard', 5: 'hard' }, ...preSeason },
    days: W(8),
  },
  {
    file: '18-conflict-tired-before-game',
    title: 'Conflicting inputs: tired legs, a game tomorrow, a gym day planned',
    focus: 'Constraints that disagree: told leg fatigue, short sleep, a planned gym day before a game, "I want the gym".',
    athlete: { id: 'sim-conf16', sport: 'soccer', position: 'forward', age: 16, experience: 'intermediate', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 3], gameDays: [6], ...offSeason },
    days: W(4),
    events: [
      { kind: 'gameAdded', day: W(1) + 3, announced: W(1) },
      { kind: 'legFatigue', day: W(1) + 1, until: W(1) + 2, level: '3' },
      { kind: 'shortSleep', day: W(1) + 2, value: '5' },
      { kind: 'said', day: W(1) + 2, value: 'gym' },
      { kind: 'flatDays', day: W(2), until: W(2) + 4 },
    ],
  },
  {
    file: '19-multi-sport-change',
    title: 'Two sports: soccer in autumn, then basketball',
    focus: 'A sport change mid-block: plans move to the new sport own exercises and drills only.',
    athlete: { id: 'sim-multi15', sport: 'soccer', position: 'defender', age: 15, experience: 'intermediate', equipment: 'fullGym', goals: ['power'] },
    schedule: { practiceDays: [2, 4], gameDays: [6], ...inSeason },
    days: W(10),
    events: [{ kind: 'sportChange', day: W(5), value: 'basketball' }, { kind: 'positionChange', day: W(5), value: 'forward' }],
  },
  {
    file: '20-no-wearable-goal-change',
    title: 'Softball infielder, 15, no watch, changes goals',
    focus: 'Missing wearable data, a goal change midway, a day of "something light".',
    athlete: { id: 'sim-sb15', sport: 'softball', position: 'infield', age: 15, experience: 'beginner', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [1, 3, 4], gameDays: [5], ...preSeason },
    days: W(10),
    events: [
      { kind: 'noWearable', day: 0, until: W(10) },
      { kind: 'goalChange', day: W(5), value: 'acceleration,power' },
      { kind: 'said', day: W(2) + 1, value: 'light' },
    ],
  },
  {
    file: '21-field-hockey-gk-15-ankle',
    title: 'Field hockey goalkeeper, 15, ankle pain with a return',
    focus: 'Ankle pain, said gone on day 5: ten-day return ramp; no jump or sprint while in stage 1.',
    athlete: { id: 'sim-fhgk15', sport: 'field-hockey', position: 'goalkeeper', age: 15, experience: 'intermediate', equipment: 'fullGym', goals: ['agility'] },
    schedule: { practiceDays: [1, 3], gameDays: [6], ...offSeason },
    days: W(6),
    events: [{ kind: 'pain', day: W(1), until: W(1) + 2, area: 'ankle', level: 'some', resolved: W(1) + 5 }],
  },
  {
    file: '22-powerlifter-18-24wk',
    title: 'Powerlifter, 18, 24 weeks',
    focus: 'Long horizon: deloads, stalled anchors swapping, progression over six blocks.',
    athlete: { id: 'sim-pl18', sport: 'powerlifting', age: 18, experience: 'experienced', equipment: 'fullGym', goals: ['strength'] },
    schedule: { practiceDays: [], ...offSeason },
    days: W(24),
    events: [{ kind: 'struggle', day: W(9), until: W(11) }],
  },
];

for (const s of scenarios) {
  const { file, ...req } = s;
  req.seed = req.seed ?? '1';
  writeFileSync(join(out, `${file}.json`), JSON.stringify(req, null, 2) + '\n');
}
console.log(`${scenarios.length} scenarios → ${out}`);
