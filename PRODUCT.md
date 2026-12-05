# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

Secondary surfaces, each treated as `web` when worked on: the website `website/` (athleteos.lejacob.dev) and the
coach dashboard (`backend/web/dashboard`). The Apple Watch app stays in the project but is on hold.

## Users

- **Primary: student athletes, 13 and up** (high school and college), in 60 sports. They train with a team, play
  games or races, go to school and sleep too little. They open the app in the morning (check-in, today's plan), in
  the gym or at practice (live workout), in the evening (reflection) and when they want to understand themselves
  (the twin, Campus). Under-18 safety rules apply everywhere.
- **Coaches**: create a team, share workouts, see only what athletes agree to (team code, web dashboard).
- **Parents**: a private parent page and a weekly email that never shows what the athlete wrote; under 16 in the
  EU/EEA/CH, a parent confirms by an emailed link before anything is sent to the server.

## Product Purpose

A training companion that decides today's workout from the athlete's own sport, schedule, games, sleep, body and
answers, teaches them why (Campus), and learns about them over time (the Digital Twin). Three pillars in one loop:
Workout (build the athlete), Campus (teach), Reflection (understand and adapt): prepare → perform → reflect → adapt.
Success: the athlete trains the right amount for where their season is, stays healthy, and understands their own
patterns. Priority order: workout quality, schedule adaptation, reflection, Campus, progress, gamification last.

## Positioning

Sport first, gym second: plans hold only general exercises plus drills of the athlete's own sport and position, and
bend around practice, games and the school week. One brain decides the day (`TodayEngine.todaysPick`) and every
surface only displays it. The Digital Twin is an analysis of the athlete against their own usual, never a score or a
comparison with others; every number is traceable to their own data, and it runs on the phone.

## Operating Context

- Mornings: one-question-at-a-time check-in, often one tap on a usual day; Lock Screen morning card.
- Gym: live workout screen used mid-set, sweaty hands, phone on the floor; voice commands on the device.
- Evenings: reflection that follows what the day held (practice, game, workout).
- Data arrives from Apple Health (any watch brand), the phone calendar and what the athlete tells the app in plain
  words (Tell AthleteOS). Health data never leaves the phone.

## Capabilities and Constraints

- iOS app (SwiftUI, XcodeGen), CI is the only compiler; content (1,000+ exercises with 3D stick-figure stills, sport
  guides, ~100 lessons) built in Node and shipped as packs; backend Express + Postgres for accounts, teams, backups.
- Exercise figures are stills that cross-fade; the motion between them is never played (owner's decision).
- Tabs: Home · Academy (Twin · Campus) · Workout; Me is a sheet from the profile button.
- No nutrition tracking, no calorie goals, no leagues, XP, levels or scores from wellness data, one streak only, rest
  never breaks it. Readiness is a word, never a percentage. Pain = "stop and get checked", never a diagnosis.
- Pricing: free daily habit; Pro $2.99/month or $24.99/year; the paywall lists only what is really gated.
- Stays version 1.0 in App Store Connect; new builds of 1.0 through TestFlight.

## Brand Commitments

- Name **AthleteOS** (one word, short form AOS); App Store name "AthleteOS: Train & Learn".
- Voice: a calm performance coach. Short, plain sentences; no hype ("unlock your potential"), no exclamation marks,
  no guilt about streaks or rest; every sport in its own words (race, meet, match, round).
- The visual system (V8) is set by the owner and recorded in CLAUDE.md, "Design (V8)"; it is binding for the app,
  the website and the dashboard. App icon: the ember training aura card.

## Evidence on Hand

- Research and rules: `docs/TRAINING-RESEARCH.md`, `docs/GYM-ALGORITHM-RESEARCH.md`, `docs/TWIN-RESEARCH.md`,
  `docs/WORKOUT-UX-RESEARCH.md`, `docs/CHECKIN-RESEARCH.md` and the other `docs/*-RESEARCH.md` files.
- Real screenshots from the `screenshots` workflow (demo data), used on the website (`website/src/assets/screens/`).
- In beta on TestFlight. No testimonials, user counts, studies of the app's effect or press: never invent them.

## Product Principles

1. One brain, one home per thing: a decision is made once and shown everywhere; each feature lives in one place.
2. The athlete against their own usual only; personal data may add rest, never take safety floors away.
3. Nothing preset or made up: no invented numbers, no pre-filled answers, "goes with", never "causes".
4. Calm over busy: less text at first sight, tap to dig deeper; motion only answers an action or new data.
5. Privacy is the athlete's: the twin and every answer belong to them alone; health data stays on the phone.

## Accessibility & Inclusion

Users are 13+ and may be minors: under-18 safety rules, GDPR Art. 8 parental consent under 16 in the EU/EEA/CH.
Dynamic Type for every V8 point size, VoiceOver labels, Reduce Motion respected (nothing moves, stills side by side),
English and German input understood (Tell AthleteOS, voice commands).
