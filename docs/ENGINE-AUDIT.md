# Workout engine audit (simulation lab, phase 1)

2026-12-11. Scope: everything that decides a training day, from the stores to the
built session, and what the developer portal's scenario lab could already test.
Companion: `docs/SIMULATION-BASELINE.md` (what the new long-term simulator found).

## 1. The decision path today

```
stores (check-in, pain, schedule, games, logged sets, Health, Tell)        ← app only (SwiftData, UserDefaults)
  └─ TodayEngine.trainingDay / kit / GymHistoryBuilder.history+request      ← app only, reads the stores
       └─ TrainingDay ──► PlanningRules.evaluate (safety gate)              ← Foundation (KnowledgeSystem.swift)
                      ──► GymAdvisor.advise → GymRequest                     ← Foundation
                      ──► SessionPlanner.decide → SessionDecision            ← Foundation (WorkoutEngine.swift)
                      ──► SessionBuilder.build → GeneratedSession            ← Foundation
       └─ TodayEngine.todaysPick: routing (sick/game/rest/busy → nothing; light → mobility;
          travel; practice day → after practice; customized slot; else the engine)
PlanStore.rebuild ─► WeeklyPlan.generate: PlanGenerator → PlanCustomizer → Deload → TaperApplier
                     → WeekPlacement.align (was WeeklyPlan.alignToSchedule) → BusyDays.moveOff
                     → each day rebuilt by TodayEngine.session → ExamWeek.fewer → Deload
```

"One brain" holds: Home, Workout, Watch and widgets only read `todaysPick` / `PlanStore`.

## 2. What was testable before this pass

- `tools/engine-harness.sh`: unit tests of the Foundation files (rules, builder, twin…).
- Dev portal lab (`aos-engine plan`): **one day**, inputs typed by hand (recent days, gym
  history, readiness). No memory between days, no week plan, no safety gate, no taper or
  deload, no progression. A plan could only be judged a day at a time.

## 3. Changes in this pass (implemented)

| Change | Why |
|---|---|
| `WeekPlacement.align` (new Foundation file, body moved verbatim from `WeeklyPlan.alignToSchedule`, which now calls it) and `ExamWeek` moved beside it | The week's gym-day placement was app-only; the simulator now runs the real one. Behaviour unchanged; existing tests call the old names. |
| `KnowledgeSystem`, `TaperCalculator`, `TaperApplier`, `PainLevel`/`PainReport` added to `tools/engine-sources.sh` | The safety gate, the taper and pain reports compile on Linux (harness + portal). Harness green. |
| `devportal/engine/Sources/aos-engine/Simulation.swift`: `aos-engine simulate` / `suite` | Day-by-day simulation over 1–24+ weeks on the real engine (see baseline doc). |
| `devportal/sim/make-scenarios.mjs` → 22 fictional athletes in `devportal/sim/scenarios/` | The athlete library. |
| `.github/workflows/simulation.yml` | Runs every scenario on each engine change; fails on any safety violation; results as an artifact. |
| **Bug fix** `SessionBuilder.pickAnchor` | When both top candidates for an anchor slot had stalled, the stall filter emptied the list and `% 0` crashed the app (found by the 24-week powerlifter). Now it keeps both. |

## 4. Findings about the engine's structure

1. **Day assembly lives in the app layer.** `TodayEngine.trainingDay`, `.kit`, `.load(of:)`
   and `GymHistoryBuilder` read SwiftData and UserDefaults directly, so no test can run them
   off the phone. The simulator mirrors them (each mirror names the function it copies).
   Risk: drift. Proposal: extract a Foundation `DayAssembly(facts) -> TrainingDay` that both
   call (the pattern `TrainingCalendar.items(Facts)` already uses).
2. **Dead second planner.** `WeekPlanner.gymSessions/gymDays` (WorkoutEngine.swift) is only
   used by tests. The live rule is `PlanGenerator.sessionsPerWeek` + `WeekPlacement`. They
   disagree (WeekPlanner caps beginners at 2 and counts practice days). Proposal: delete it
   or make it the one rule, after the owner decides which.
3. **The day doesn't know the week's volume.** On a day the week plan left free,
   `SessionPlanner` still picks `conditioning` when `conditioningRemaining ≥ 20` and an
   after-practice session on every practice day (`todaysPick` asks for it). Nothing caps the
   sessions in a week except `SCHED-REST-07` (seven days in a row), which then removes a
   *planned* gym day. See baseline finding B2.
4. **Deload on today's session (to verify).** `WeeklyPlan` applies `Deload` to planned
   sessions; `todaysPick` builds today fresh through the engine and no `Deload` call was
   found on that path (`LiveSessionView` applies it to progression targets only). If so, the
   deload week's volume cut never reaches the session the athlete does.
5. **Morning congestion rule.** `SCHED-CONGESTION-05` blocks any added training on a practice
   day before a game while the practice effort is unknown — which it always is in the
   morning. Conservative by design; worth an owner decision.
6. **Pain filter is muscle-based.** `PainFilter.loads` checks the item's muscles against an
   area's list. Shoulder lists deltoids/rotator cuff but not the lats, so hanging and overhead
   pulls (band-assisted pull-up: lats 0.8, biceps 0.5) pass with an open shoulder pain.
   Needs a review by a clinician/S&C coach before changing (baseline finding B1).

## 5. Evidence audit (classification, no new citations)

The engine's sources are in `docs/TRAINING-RESEARCH.md`, `docs/GYM-ALGORITHM-RESEARCH.md`,
`docs/WEEK-BALANCE-RESEARCH.md` and the rule labels in `KnowledgeSystem.swift`. This pass
classified the rules the simulator exercises; nothing new was cited.

| Rule | Label in code / doc | Class |
|---|---|---|
| SAFE-CONCUSSION-01 (head = no training) | guidance (R30, R31) | Research-supported (consensus statements) |
| SAFE-ILLNESS-02, SAFE-PAIN-03/04 | guidance (R03) | Indirectly supported (general youth-sport guidance) |
| ELIG-SUPERVISION-03 | guidance (R05) | Indirectly supported |
| SCHED-REST-07 (≥1 day off in 7) | guidance (R03, R04) | Indirectly supported |
| SCHED-CONGESTION-05, SCHED-SCHOOL-10, SCHED-COMPETITION-06, RETURN-ILLNESS-08/09 | heuristic | Coaching heuristic |
| DATA-UNKNOWN-04 | product | Product rule |
| Pain return 1–3 / 4–7 / 8–10 day stages (`PainReturn`) | CLAUDE.md, no study | Coaching heuristic — **requires review** |
| Anchors fixed for 4-week blocks, stall → sibling | GYM-ALGORITHM-RESEARCH | Indirectly supported |
| Two steady sessions → step; APRE (`ProgressionEngine`) | GYM-ALGORITHM-RESEARCH A-rules | Research-supported (APRE), youth step sizes heuristic |
| Leg cardio holds (run ≥ 90 min at 6+ → 2 days) | WEEK-BALANCE-RESEARCH | Coaching heuristic |
| Weekly set ceilings (12/14/18, in season ≤ 12) | WEEK-BALANCE-RESEARCH | Indirectly supported |
| Pull ≥ push balance | TRAINING-RESEARCH | Indirectly supported |
| Weekly jump-contact caps by age | PlanGenerator | Coaching heuristic — **requires review** |
| Pain area ↔ muscle lists (`PainFilter`) | none | **Requires review** |

## 6. Remaining uncertainties

- The simulator's synthetic athlete does every session offered, reaches every rep, and its
  starting loads are invented. Progression results show the logic, never real adaptation.
- The realistic-duration model is a second opinion with stated assumptions, not a measurement.
- Twin insights (learned patterns) aren't simulated: only the sleep and flat-days steers.
- Not simulated yet: Tell parsing, practice kinds (dry land), customized plan slots, the
  readiness band applier, push-up counter load.
