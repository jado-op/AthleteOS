# Apple Health and the twin — research (2026-12-02)

Owner, 2026-12-02: "when you have the heart data, run data, etc. you can do so much with it… research what data we can
get from Apple Health rn and how it works, for example when you record a run on your watch. After that research what we
can do better in our twin data ecosystem and how we can use the data even better."

Three parts: (1) what HealthKit gives a third-party app today, (2) what AthleteOS reads and uses now (code audit),
(3) what the sports-science evidence supports. Then the proposals, ranked, each checked against the fixed rules:
no score or 0–100 figure; no injury-risk number or acute:chronic ratio; personal data only ever adds rest; the athlete
vs their own usual only; "goes with", never "causes"; never a diagnosis; Health data stays on the phone.
Sources marked *[unverified]* could only be traced to third parties or forums; papers marked *[memory]* were not
re-opened in this session and need their DOI checked before a rule cites them.

## 1. What Apple Health gives us

### A run recorded on the Apple Watch (Workout app)
One `HKWorkout`: activity type, start/end, duration, totals (energy, distance) and `statistics(for:)` per quantity
(average, min, max, sum). Inside it:
- **Activities** (`HKWorkoutActivity`, iOS 16): every workout has at least one; intervals and multisport (swim → bike →
  run) are separate activities, each with its own statistics.
- **Events**: pause/resume, auto-pause, lap, segment, marker.
- **Route** (`HKWorkoutRoute`): GPS points with altitude, own permission.
- **Samples linked to the workout** (`HKQuery.predicateForObjects(from: workout)`): heart rate, measured continuously
  during the workout and 3 minutes after (every ~5 s per tests *[unverified by Apple]*); active energy; distance;
  running speed and running power (outdoor, SE/Series 6+); stride length, vertical oscillation, ground contact time;
  steps. There is no running-cadence type: cadence = steps ÷ time. Elevation gain is workout metadata
  (`HKMetadataKeyElevationAscended`) and route altitude.
- **After the workout**: cardio recovery (`heartRateRecoveryOneMinute`, the drop 1 min after the end), and on a
  qualifying outdoor walk/run/hike (flat, good GPS and HR) a **VO2 max** estimate (`vo2Max`, 14–60 ml/kg/min).
- **Effort** (iOS 18): `workoutEffortScore` (the athlete's own 1–10 rating in the Workout app) and
  `estimatedWorkoutEffortScore` (Apple's estimate), linked to the workout; readable (documentation is thin).
- **Heart-rate zones** (iOS 27): `HKWorkoutZoneGroup` — time in each HR (or cycling-power) zone per workout, and the
  athlete's zone setup (`preferredWorkoutZoneConfiguration`). Before iOS 27 zones had to be computed from the HR series.
- Old samples are condensed after a few months (read with statistics or `HKQuantitySeriesSampleQuery`).

Other sports: cycling adds speed, power, cadence (sensor) and an estimated FTP; swimming adds strokes, lap length,
pool/open water, stroke style and SWOLF per lap; team sports (soccer, basketball…) record **heart rate, energy, and
distance/route when GPS is used — nothing sport-specific**.

### Every day, without a workout
Resting HR (daily, revised for today and yesterday), HRV as **SDNN** from short spot readings the system schedules
(iOS 27 adds an RMSSD type; which watches write it is unclear), walking HR average, respiratory rate and wrist
temperature during sleep (temperature Series 8+/Ultra, one value a night), sleep stages (core/deep/REM/awake), breathing
disturbances, blood oxygen (US status unclear), steps, flights, exercise and stand minutes, METs (`physicalEffort`),
time in daylight, mobility (walking speed, steadiness), events (high/low HR, irregular rhythm, low cardio fitness),
State of Mind logs (iOS 18), and the Activity ring goals.

**Not available to any app:** Apple's Training Load, Readiness (Series 12), Sleep Score and Workout Buddy. We can
rebuild a load ourselves from effort × minutes (which the twin already does).

### Other watches through Health
Garmin, Polar, Oura, WHOOP, Fitbit (since Aug 2026), Suunto and COROS write workouts with totals almost everywhere.
**Workout heart-rate series and routes are only sometimes there, and HRV almost never comes from non-Apple devices**
(Polar: workout HR yes, continuous no; WHOOP: no in-workout HR, no HRV; Garmin: sleep stages, limited workout HR
*[unverified]*). So every new rule needs a fallback that works with totals only, and baselines stay per device
(`HKSource`/`HKDevice`), as `HeartSignals` already does.

### Mechanics
Read permission per type, and a denied read looks like "no data" (users can also grant only recent history). Observer
queries with background delivery (steps hourly; workouts/sleep caps not documented). Health is encrypted while the phone
is locked, so background reads can fail.

## 2. What AthleteOS does today (audit)

The app asks to read sleep, workouts, routes and 17 metrics. **Only four streams reach the plan or the twin**:
- sleep hours (`MeasuredSleepStore`, 120 days);
- resting HR and HRV per device (`HeartStore`; HRV only in the check-in's "two signs" and the recovery word — no twin line);
- the workout header (`ExternalWorkout`: start, end, activity, **average** HR, source).

Everything else — steps, VO2 max, HR recovery, respiratory rate, wrist temperature, sleep stages and schedule, workout
distance/routes — is shown in the Health insights and used for nothing. Inside a workout we never read the HR series,
pace, power, laps, activities or Apple's effort score. Effort without a rating = average HR against 208 − 0.7 × age.

### Bugs found on the way (fix regardless of the proposals)
1. **Sports that arrive as "Workout"**: `activityName` has no case for fencing, squash, racquetball, pickleball,
   archery, sailing, equestrian, bowling, cricket, disc sports — so they count as "light" (45 min to count, no leg
   load). Paddle, surf, skate, snowboard and dance fall to "sport" and so count as **impact** leg load.
2. **A recorded game counts twice**: the import skips practice time but not games; the twin also adds the game as
   60 min × effort 8 when the evening gave no load.
3. **No cross-source de-duplication on import** (one run from the watch and again via Strava may both import).
4. **Two definitions of a night**: the plan adds everything asleep 18:00–noon (a nap counts); the Health card keeps the
   longest sleep.
5. **`TwinAnalysis` sleep** reads only the check-in's rounded hours and needs 14 check-ins; the backfilled Health nights
   are ignored there (`TwinKnowledge` uses them).
6. **Population values in Health copy** ("Teens need 8–10", WHO 60 min) — against "no population value is shown".
7. **Background wakes don't import** new Health workouts (only an app open does).
8. Dead code (`sleepStages`, `dailyRestingHeartRate`, `dailyVariability`); the Watch's energy pre-fill uses an older,
   harsher heart rule than `HeartSignals`.

## 3. What the evidence supports

- **Self-report first.** Subjective wellness tracks load and fatigue more sensitively than HR, HRV or blood markers
  (Saw, Main & Gastin 2016, BJSM, doi:10.1136/bjsports-2015-094758). Objective signs should prompt a question, not decide.
  The current design already does this.
- **Session RPE in youth** is valid on its own (meta-analysis, r = 0.74 with HR load; Liu 2023, doi:10.1186/s13102-023-00712-5).
  **Average HR underweights intermittent team work** — sprints with standing in between; time in HR zones (Edwards)
  catches it better (Buchheit 2014, Front Physiol, doi:10.3389/fphys.2014.00073). Wrist HR drops beats in intervals.
- **Apple Watch heart data**: resting HR agrees well (MAPE ~6%); SDNN poorly (MAPE ~29%, limits −54 to +37 ms) —
  trends within a person only (O'Grady 2024, doi:10.3390/s24196220). Single-day HRV is noise; 7-day rolling means are
  the practice (Plews 2012/2013 *[memory]*). HRV-guided training brings small, adult-only gains and would let good HRV
  *add* intensity — not for us.
- **Illness**: resting HR rises more than HRV falls (d 0.97 vs 0.47; Altini & Plews 2021, doi:10.3390/s21237932).
  Respiratory rate and skin temperature rose before symptoms in adult and NCAA studies (Natarajan 2020, Mishra 2020,
  Smarr 2020 *[memory]*; a WHOOP NCAA D1 study, 14 athletes analysable). Confounded by hard training, alcohol, heat
  and the menstrual cycle (temperature) — never alone, never a diagnosis.
- **Sleep regularity**: steadier bedtimes go with better sleep efficiency in athletes (Halson 2022,
  doi:10.1186/s40798-022-00470-7; Teece 2024, doi:10.1186/s40798-024-00709-5); mixed, but leaning positive.
  **Sleep stages** from the watch are off (deep sleep −43 min vs polysomnography; doi:10.3390/s24206532) — don't use.
- **Teens' active days** go with earlier, longer sleep (Master 2019, doi:10.1038/s41598-019-44059-9).
- **Too noisy or adult-only — don't build:** decisions from HR recovery (typical error ~25%); VO2 max for planning
  (MAPE 13–16%, biased low in fit people, no youth or trend validation; Caserman 2024, Lambe 2025); fatigue or injury
  rules from ground contact, vertical oscillation, power or HR drift (adult, heat-driven; no youth data); sleep-stage
  numbers; any TRIMP, Sleep Regularity Index or VO2 category shown (scores or population comparisons).
- **Fitness trend that is real**: HR at a fixed easy pace has a small typical error (~3%; Buchheit 2014) — a within-person
  fitness marker for runners, as information only.

## 4. Proposals, ranked

Common rules for every new signal: a usual needs ≥ 14 days in 28; per device; a sign needs ≥ 2 readings, never one
night; it must pass a physiological floor and the athlete's own day-to-day spread; new signs only **add** to existing
cautions (OR), never replace one; nothing is shown as a score; the athlete's answer decides.

**A. Fix the eight bugs above** (sports names and leg impact, games counted twice, cross-source duplicates, one night
definition, `TwinAnalysis` on Health nights, population copy, background import, dead code). Foundation for everything else.

**B. Effort from the heart-rate series** (when the athlete hasn't rated it): read the workout's HR samples (or iOS 27
zones), time in zones of the athlete's **own** max — the highest HR the watch has seen in the last 6 months, never under
the age formula — → an effort; take the higher of zone effort and today's average-HR effort (only adds load). Falls back
to the average with no series (Garmin, WHOOP). Better leg-load and "hard workout" calls for team sessions with sprints.
Also read **Apple's own effort score**: if the athlete already rated the workout on the watch (`workoutEffortScore`),
that *is* their answer — the check asks one question less.

**C. A recorded game fills the game in**: a Health workout during a game becomes that game's minutes and measured
effort (instead of the fixed 60 min × 8), and is never imported as an extra workout.

**D. More signs for the calm check-in note**: respiratory rate (≥ usual + max(1 breath/min, the athlete's spread) on the
last night) and wrist temperature (≥ +0.5 °C over their usual on 2 nights) join resting HR and HRV; **any two of four**
→ the same calm note ("…often comes with hard training, short sleep, stress or a cold starting. How do you feel?").
Temperature never counts alone. Only more chances to ask; no alert, no illness word. *Needs the owner's OK*: CLAUDE.md
says "Not built on purpose: … illness alerts from heart data" — this is no alert, it only adds a question.

**E. HRV, the sturdier way**: a 7-day rolling HRV below the usual (≥ 4 days with readings) as an *additional* trigger for
the HRV sign, and an HRV line in the twin like resting HR ("Your usual HRV on this watch: 62 ms; steady over 2 months"),
same device only, no good/bad word.

**F. "Your body agrees" — flat days**: two or more body signs **and** the athlete's own energy or mood under their usual
on 3 of 5 days → the twin says once: "The last few days you've felt flatter than usual and your body signs agree — an
easier few days may help. If it keeps going, talk to your athletic trainer or a doctor." Adds rest only; no label.

**G. Sleep timing in the twin**: bedtime spread over 14 nights (from Health's sleep times) and the athlete's own pattern
("Weeks with steadier bedtimes go with fewer wake-ups for you", only when their data shows it, T-rules); a Campus lesson
on regular sleep. No index number.

**H. Run and ride details in the twin** (information only, never moves the plan): distance and pace per week next to
minutes; for runners "Your easy runs cost about 5 fewer beats than in October" (median HR at their usual easy pace,
flat outdoor runs, ≥ 6 comparable runs, ≥ 3% change); usual cadence on easy runs (steps ÷ time). VO2 max only as
"Apple's estimate", a slow same-device trend, changes ≥ 3 ml/kg/min.

**I. Active days and sleep** (twin line, only from the athlete's own data): "Your more active days go with earlier sleep
for you." Steps never count as training load.

**Not building:** HR-recovery decisions, VO2 max in the plan, running-form injury or fatigue rules, sleep-stage numbers,
HRV-guided hard/easy days, State of Mind or cycle data, any shown score.

Suggested order: A → B + C (the data the plan already uses, done right) → D + E + F (the twin's body signs) → G + H + I
(the twin knowing more about the athlete).
