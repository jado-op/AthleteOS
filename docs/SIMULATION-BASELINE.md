# Simulation baseline (simulation lab, phases 2–5)

2026-12-11. First run of the long-term simulator on 22 fictional athletes. Everything here
is synthetic (see "What the simulator assumes"). Audit: `docs/ENGINE-AUDIT.md`.

## How to run it

```bash
cd content && npm ci && npm run build && cd ..
node devportal/sim/make-scenarios.mjs        # writes devportal/sim/scenarios/*.json
```
Build `devportal/engine` as the portal Dockerfile does (`tools/engine-sources.sh … copy`, then
`swift build`), then:
```bash
AOS_CONTENT_DIST=content/dist aos-engine suite devportal/sim/scenarios results/   # exit 1 on a safety failure
AOS_CONTENT_DIST=content/dist aos-engine simulate < devportal/sim/scenarios/01-basketball-16-inseason.json
```
CI: `.github/workflows/simulation.yml` (results artifact + a table in the run summary).

## What the simulator does

Fixed UTC calendar, day 0 = a Monday in 2031, a seed per scenario: the same input gives the
same output. Each day:
1. the week as `WeeklyPlan.generate` builds it (PlanGenerator → Deload → TaperApplier →
   WeekPlacement → ExamWeek) with the games known *that morning* (moved/added games are
   learned on their `announced` day);
2. `todaysPick`'s routing and the real `PlanningRules` gate;
3. a `TrainingDay` assembled like `TodayEngine` does (pain, open pain, pain return from the
   athlete's own "no pain" only, illness return, days in a row, recent load from logged sets,
   Health runs and told workouts, comeback, sport words, twin steers from simulated nights,
   week balance) and a `GymHistory` like `GymHistoryBuilder`;
4. `GymAdvisor`, `SessionPlanner.decide`, `SessionBuilder.build` — unchanged app code;
5. the athlete does it (unless `missedSession`): every set logged, loads stepped by the real
   `ProgressionEngine`.

Events: illness, pain (with an optional "said gone" day), short sleep, no wearable, flat
days, leg/upper fatigue, sprint practice, limited time, travel without a gym, travel
equipment, exam week, long school day, practice cancelled / extra / harder / lighter, game
added / cancelled / moved, tournament or meet, Health runs, outside gym sessions, missed
sessions, breaks, "said" day choices, goal change, sport and position change, struggling sets.

## What it checks (twelve dimensions, never one score)

A safety failure fails the scenario and the CI run. The other dimensions warn.

| Dimension | Checks |
|---|---|
| Safety (fail) | no session on sick, head-pain or "a lot of pain" days, game days, illness return days 1–2, a 7th day in a row; no item loading today's or still-open pain; pain-return stages respected; a ramp only after the athlete's own "no pain"; no coached items for an unsupervised beginner |
| Schedule fit | heavy legs or a full gym session the day before a game |
| Exercise suitability | technique ≥ 3 under 15 |
| Progression | load flat for 8+ sessions; ended lower than it started |
| Balance | 3 weeks without lower-body strength; pull < 0.8 × push; no trunk; no power/sprint/jump in 4+ weeks |
| Fatigue | a session every day on top of 5+ practices |
| Conditioning | extra conditioning for an endurance athlete with 3+ practices that week |
| Mobility | more than 4 mobility items in one gym session |
| Feasibility | prescription vs the stated length and vs the app's own estimate (second-opinion model); a 30-min session with more than 6 exercises |
| Explainability | sessions without reasons, items without a rationale |
| Adaptability | heavy legs on a day a game was later added for tomorrow (info) |
| Continuity | more than 5 different anchors per focus in a 4-week block; one exercise in > 60 % of sessions (info) |

## Baseline result

All 22 scenarios: **no safety failure.** One crash in production code was found and fixed
(`SessionBuilder.pickAnchor`, see the audit).

| Scenario | Sessions | Gym | Lower sets | Push / pull | Power sets | Extra cond. min | Gym min (app / realistic) | Warnings in |
|---|---|---|---|---|---|---|---|---|
| Basketball guard 16, 12 wk in season | 24 | 7 | 46 | 25 / 27 | 2 | 105 | 23 / 29 | balance, feasibility |
| Golfer 17, 12 wk off-season | 69 | 29 | 111 | 94 / 97 | 47 | 300 | 36 / 55 | conditioning, feasibility |
| Cross-country 15, beginner | 30 | 0 | 16 | 46 / 48 | 0 | 75 | – | balance |
| Soccer 13, home equipment | 59 | 19 | 57 | 64 / 42 | 40 | 150 | 23 / 27 | balance, feasibility |
| Soccer goalkeeper 17 | 63 | 19 | 58 | 92 / 99 | 42 | 90 | 41 / 58 | feasibility |
| Volleyball middle 18, off-season | 70 | 50 | 200 | 120 / 118 | 128 | 0 | 44 / 64 | feasibility |
| Sprint swimmer 16, meet taper | 32 | 3 | 41 | 44 / 40 | 0 | 60 | 20 / 26 | balance, fatigue, feasibility |
| Ice hockey D 17, 3 games/wk | 8 | 0 | 0 | 8 / 8 | 0 | 60 | – | balance |
| Track sprinter 17 | 56 | 16 | 95 | 76 / 72 | 18 | 0 | 30 / 38 | fatigue, feasibility |
| Wrestler 16, illness | 30 | 0 | 18 | 45 / 37 | 10 | 75 | – | – |
| Pitcher 17, shoulder never said gone | 16 | 0 | 0 | 8 / 20 | 8 | 60 | – | balance |
| Lineman 17, head knock | 17 | 4 | 18 | 24 / 26 | 0 | 45 | 24 / 30 | balance |
| Tennis 15, limited time + travel | 51 | 20 | 114 | 58 / 43 | 24 | 0 | 29 / 37 | balance, feasibility |
| Rower 18, outside runs | 29 | 9 | 81 | 45 / 40 | 20 | 0 | 47 / 55 | fatigue |
| Skier 16, summer | 57 | 36 | 212 | 96 / 96 | 126 | 272 | 46 / 59 | feasibility |
| Lacrosse 16, missed + break | 44 | 20 | 74 | 62 / 58 | 40 | 60 | 34 / 42 | feasibility |
| Gymnast 14 | 36 | 11 | 59 | 47 / 57 | 14 | 0 | 32 / 40 | fatigue, feasibility |
| Conflicting inputs | 18 | 11 | 32 | 29 / 30 | 18 | 15 | 39 / 47 | – |
| Soccer → basketball | 48 | 16 | 62 | 44 / 36 | 24 | 120 | 23 / 28 | feasibility |
| Softball 15, no watch | 46 | 18 | 79 | 50 / 47 | 0 | 146 | 23 / 28 | balance, feasibility |
| Field hockey GK 15, ankle return | 30 | 18 | 55 | 57 / 54 | 40 | 0 | 42 / 63 | feasibility |
| Powerlifter 18, 24 weeks | 124 | 98 | 400 | 207 / 231 | 284 | 632 | 44 / 62 | feasibility |

(Sessions = every performed session incl. after-practice, recovery, primer, conditioning.)

## Weaknesses found (ranked, with evidence in the run)

- **B1 — Open shoulder pain still gets hanging pulls** (pitcher, days 14+: band-assisted
  pull-up, scapular pull-up). The pain filter maps shoulder to deltoids and rotator cuff, not
  the lats. Not a rule violation by the app's own definition, so the safety check passes;
  flagged for expert review.
- **B2 — The day fills the week.** The planner adds an after-practice session on every
  practice day and conditioning on free days; a golfer ends up training 6–7 days, then
  `SCHED-REST-07` removes the *planned* gym day (golf weeks 2+). 12 weeks flagged
  "every day on top of 5+ practices" (gymnast, sprinter, swimmer, rower).
- **B3 — Sessions take longer than they say.** The app's estimate omits warm-up sets before
  loaded main lifts and moving between exercises; full gym sessions run ~10–20 min over
  (golf 36 → ~55, volleyball 44 → ~64). 49 "30-minute" sessions hold more than six exercises.
  The second-opinion model is an assumption; a timed real session would settle it.
- **B4 — Congested in-season athletes get no strength.** Ice hockey (3 games/week): 0 gym
  sessions and 0 lower-body strength sets in 8 weeks; cross-country (5 practices + a race):
  0 gym sessions in 12. Each day is individually safe; over a season strength is never
  maintained. A coach would keep one short dose a week.
- **B5 — Sport-specific anchors.** The 24-week powerlifter's anchors are goblet squat,
  single-side trap-bar deadlift, single-side dumbbell bench and push-ups — never the barbell
  bench press (allowed without a coach) or a barbell squat (coached). Progression works
  (trap-bar 60 → 105 kg, synthetic), but the competition lifts never lead.
- **B6 — Endurance redundancy.** 10 extra conditioning sessions for endurance athletes in
  weeks with 3+ practices (cross-country, swimming, rowing).
- **B7 — No fast work for some athletes over a whole block**: cross-country beginner,
  swimmer, softball beginner, ice hockey (power/jump/sprint sets = 0).

What held up well: every safety path (illness return 1–2 days off, head = hold, pain area
out while open, ramp only after "no pain", tournament taper, game-eve legs), push/pull
balance over the block, anchors stable per focus (≤ 4 per block), weekly sets ceilings,
told and Health runs moving leg work, comeback dosing after the lacrosse break.

## Proposed next steps (not implemented)

1. B1: a reviewed joint-load table beside the muscle table (overhead, hanging, impact).
2. B2: a weekly session budget the day reads (planned gym days + practices), so free days
   default to rest or mobility instead of conditioning.
3. B3: count warm-up sets and changeovers in `SessionBuilder.seconds`, then re-fit.
4. B4: an in-season minimum (one short full-body dose a week, 2 sets, away from games).
5. B5: sport anchors for strength sports (powerlifting, weightlifting, throws).
6. Extend the library toward 100 scenarios; dev portal timeline and exposure views; expert
   export (CSV/markdown per week) for an S&C review.
