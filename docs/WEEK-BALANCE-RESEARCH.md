# The week behind the session — research (2026-12-01)

Owner, 2026-12-01: "work on the workout algorithm… pull balance, runs and rides as leg load, weekly volume check — really
dig deep into all of that so it works really good." Rules in `app/Shared/Sources/WeekBalance.swift` (engine harness:
`WeekBalanceTests`). Every source below was checked in its abstract or full text; claims marked *judgement* have no
direct trial behind them and were set conservatively (only ever more rest or less load).

## 1. Push vs pull

Evidence:
- Kolber 2009, *J Strength Cond Res* 23(1), doi:10.1519/JSC.0b013e31818eafb4: recreational lifters (n = 60) had larger
  agonist/antagonist shoulder strength ratios and less mobility than controls. The authors blame training biased toward the
  chest and front delts.
- Cools 2005, *J Athl Train* 40(2): overhead athletes with impingement had weaker protractors (the serratus anterior, a
  pushing muscle). So pushing must never drop to zero, and the serratus work stays.
- Calatayud 2015, *J Strength Cond Res* 29(1), doi:10.1519/JSC.0000000000000589 (banded 6RM push-ups), and Kikuchi & Nakazato
  2017, doi:10.1016/j.jesf.2017.06.003: push-ups matched to bench-press load give the same strength and chest/triceps growth.
  Push-ups are real pushing volume.
- No trial shows that pull ≥ push prevents shoulder pain in youth. That is expert consensus from cross-sectional ratios.

Rules (WeekBalance.Sides):
- **P1.** Upper-body working sets (primary, secondary, accessory) sort into push (chest, front delts, triceps) or pull (lats,
  upper back, rear delts, rotator cuff). A movement that works both, like the push-up plus, counts as neither.
- **P2.** Push-ups add one push set per "+10".
- **P3.** Pulling is behind when push − pull ≥ 6 and push ≥ 1.5 × pull. This is lenient on purpose (*judgement*): a few sets
  either way is noise.
- **P4.** While behind, the next upper session leads with the row, adds a vertical pull as an anchor and presses last; pull
  families lead the accessories. Pressing stays in every standard or full session (Cools). A quick session keeps the two pulls.

## 2. Runs, rides and field sport as leg load

Evidence:
- Sporer & Wenger 2003, *J Strength Cond Res* 17(4) (aerobic cycling): leg-press reps were down 4 h and 8 h after, back at
  24 h. Bench press was untouched. The effect is local to the muscles used.
- Millet & Lepers 2004, *Sports Med*, doi:10.2165/00007256-200434020-00004: running causes more muscle damage and central
  fatigue than cycling, from the braking (eccentric) work.
- Hayashi & Tanaka 2024, doi:10.20463/pan.2024.0029: after 45 min of downhill running, knee-extensor torque and jumps were
  down at 24 h and soreness lasted to 48 h. Metra 2026, *Med Sci Sports Exerc*, doi:10.1249/MSS.0000000000004200: after a
  marathon, voluntary activation recovered later still.
- Wilson 2012 meta (running interferes more than cycling); Schumann 2022 *Sports Med* update: little interference with
  maximal strength, but explosive strength suffers, mainly in the same session.

Rules (WeekBalance.legBand, LegCardio):
- **R1.** Impact (run, track, hike, stairs, rope, field sport) vs smooth (ride, row, elliptical, ski, climb) vs none (swim).
- **R2.** Only a hard one counts: effort 7+ for ≥ 30 min, or ≥ 75 min of anything. Effort comes from heart rate
  (`WearableLoad.effort`) or the athlete's rating. Nothing has to be answered.
- **R3.** Smooth: no heavy legs the same day (Sporer). Impact: through the next day; a long easy one (effort < 5, a slow
  hike) only the same day. A run of ≥ 90 min at effort 6+: through the second day after (Hayashi, Metra). Games and field
  sport stay at the next day: day two after a game is the twin's call, from the athlete's own mornings. (48/72 h are
  *judgement* — the evidence says ≥ 24 h, 48 h when sore.)
- **R4.** While it holds: no heavy, jumping or max-sprint leg work. Light leg work and upper body stay (Sporer: local).
- **R5.** It is load, not strength. It never counts as a leg session, so leg day doesn't become less due, and the in-season
  weekly heavy-legs rule still fires. The workout check pre-ticks legs for a run, so its answer can't turn a run into a
  lift; leg exercises the athlete picked are sets and do count.

## 3. Hard sets per muscle group a week

Evidence:
- Schoenfeld 2017, *J Sports Sci* 35(11), doi:10.1080/02640414.2016.1210197; Pelland 2025/26, *Sports Med* 56(2),
  doi:10.1007/s40279-025-02344-w (67 studies): more sets bring more growth and strength, with diminishing returns, much more
  so for strength. Indirect sets count as half.
- Baz-Valle 2022, *J Hum Kinet* 81, doi:10.2478/hukin-2022-0017: 12–20 sets a week for trained young men; above 20 helped
  only the triceps.
- Schoenfeld 2019, *Med Sci Sports Exerc*, doi:10.1249/MSS.0000000000001764: 1, 3 or 5 sets per exercise gave the same
  strength gain.
- Lloyd 2014, *Br J Sports Med* 48, doi:10.1136/bjsports-2013-092952; Faigenbaum 2009 (NSCA): youth start at 1–2 sets per
  exercise, then 2–4 sets of 6–12 reps, 2–3 sessions a week on non-consecutive days.
- Lesinski 2016, *Br J Sports Med* 50, doi:10.1136/bjsports-2015-095497: youth athletes; no frequency difference (1–3 a week);
  high risk of bias.
- Spiering 2021, *J Strength Cond Res* 35(5), doi:10.1519/JSC.0000000000003964: strength is kept with 1 session and 1 set per
  exercise a week when the load stays.

Rules (WeekBalance.ceiling, fullRegions):
- **V1.** Working sets are credit-weighted per muscle group like the body map (main mover 1, clear helper about 0.5,
  stabilisers 0), over the last 7 days with today. Health strength and told workouts count by their region sets. Push-ups
  logged in a workout are that workout's sets; counter taps count for push vs pull only, never toward the ceiling (a day
  under 100 changes nothing, and a big day already rests the upper body through `PushUpLoad`).
- **V2.** Ceiling per watched group (quads, glutes, hamstrings; chest, upper back, shoulders): foundation 12, development 14,
  performance 18 (under Baz-Valle's 20), in or after season ≤ 12 (Spiering: keeping needs far less). These numbers are
  *judgement*, inside the ranges above.
- **V3.** A region with less than 4 sets of room is full (one more session would clearly pass the ceiling):
  - the advisor looks elsewhere first;
  - a session that trains it keeps its anchors, with at most 1 accessory (2 in a full session) and smaller work one set
    lighter (the sport's prevention staples keep theirs);
  - it isn't grown back to fill the time.

  The heavy sets stay because intensity, not volume, keeps strength (Spiering; Schoenfeld 2019).
- **V4.** There is no floor rule: the gap rules (`GymRegion.targetGap`, in-season legs after 8 days) already make a missing
  region due.
