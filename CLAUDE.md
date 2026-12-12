# AthleteOS — notes for Claude

Carried over from the long-running build session's memory (2026-09-22 → 09-26).
The repo is public: no secrets, key IDs or server internals go in this file.

## Working together — READ FIRST, every session (owner, 2026-11-17)
Two people work on this repo with Claude at the same time (one Claude Team
account), all on `master`. Only one Claude session may change master at a time.
The lock is `WORK-LOCK.md` on the remote master; `tools/work-lock.sh` reads and
writes it (never edit it by hand).
1. **Before changing any file**: `tools/work-lock.sh take "short task"`.
   - exit 0: you hold the lock — go ahead.
   - exit 1 (busy: someone else is working): **pause, don't edit**. Tell the user
     who holds it and since when, then run `tools/work-lock.sh wait "short task"`
     in the background (Bash `run_in_background`); it polls every minute and takes
     the lock the moment it is free. Carry on only after it exits 0.
2. Before every push: `git pull --rebase origin master`, then push. Never force-push
   master. If a rebase conflicts, keep both sides' work — never drop the other
   person's changes; ask the user if unsure.
3. **When done** (pushed, or abandoning the task): `tools/work-lock.sh release`.
   Also release before ending a turn that waits on the user or a long CI run, so
   the other person isn't blocked; take it again before the next edit.
4. Working longer than ~2 hours: `take` again to refresh the time. A lock older
   than 3 hours counts as abandoned (a crashed session) and can be taken over.
Reading files, CI logs or the GitHub API needs no lock.

## What this is
- iOS + watchOS training companion for athletes 13 and up, no upper age limit (owner, 2026-12-08), mostly high-school and college,
  built end to end from the owner's own spec, `docs/BUILD-PLAN.md` (§22 milestones,
  §23 decisions already made — check there before asking). The owner wrote that doc;
  treat it as their instructions. Roadmap: `docs/ROADMAP.md`.
- Sport first, gym second. Original gym-companion ideas (muscle picker, balance
  advice, progress charts, 1,000+ exercises) must exist too, but secondary.
- No nutrition tracking (owner, 2026-11-18: "not our product right now"): no food log,
  water counter, meal cards or hydration reminders. Nutrition stays as learning only
  (Campus lessons, sport-guide fuel paragraphs, the game-day fuel briefing) and safety text.
  **Track performance. Teach nutrition. Develop independence.** (team, 2026-12-11; position paper "Ernährungskompetenz
  statt Ernährungskontrolle": no calorie budgets, macro trackers, calorie barcode scanners, mandatory food diaries or meal
  ratings; food is never earned or paid off by training; the Nutrition Campus is where the effort goes.) Ask "what do we
  really need?" before building. A food-logging foundation exists (`FoodLog.swift`, USDA database) behind a build switch
  that stays **off** (`FoodFeature.isEnabled`; FOOD_LOGGING=1 / testflight.yml `food_logging`) — Jacob: keep the code, never
  delete it, only disable. Don't build its UI or switch it on without Jacob; if ever, only a plain "what I ate" log, never tracking.
- Focus cut (owner, 2026-11-18): no habit badges, partner "Train together", Wind down
  screen, offline Downloads row, Mindset season goals, separate Off-season program or
  "Build a new gym plan". One place per job: games live in the Competitions hub, one
  Trends block, PRs/tests in the twin's Performances, one Season review.
- Layout: `app/` (Swift, XcodeGen `project.yml`), `content/` (Node: catalogue, sport
  guides, 3D rig → generated Swift + packs), `backend/` (Express + Prisma + Postgres),
  `tools/asc.mjs` (App Store Connect API client).

## Languages (owner, 2026-12-11: "mach alles in verschiedenen Sprachen… in vollem Ausmaß… Tell ATHLE vollständig übersetzt")
- English, German, Spanish, French, Portuguese (Brazil), Italian, Japanese; the app follows the iPhone, Me → Settings →
  Language picks another (`AppLanguage`, `ui.language`; the whole app redraws at once). Everything is translated — UI,
  engine sentences, Campus, guides, briefings, exercise names, Tell ATHLE. Machine translation without native review is
  accepted by the owner (pain and emergency text included).
- One system (`Localization.swift`, works on Linux too): the English sentence is the key. `Text`/`Button`/`Toggle`/`Label`/
  `navigationTitle`/`accessibilityLabel` given a `String` look it up themselves; a sentence with values is written
  `tr("Ready in \(days) days")` (key keeps `%@`). Never build a sentence from pieces when one `tr` fits. Never wrap
  code strings (headers, keys, URLs) in `tr`.
- `node tools/l10n.mjs extract` → `l10n/en.json` (commit it); translations in `l10n/<lang>.json`; `node tools/l10n.mjs build`
  writes every target's `<lang>.lproj/Localizable.strings`; `status` shows what's open; `wrap` marks new interpolated
  sentences. After adding UI text: extract, translate the new keys, build.
- Content (Campus pack, briefings, guides, sports, exercise packs) stays English JSON; `ContentL10n.localize` swaps each
  shown text from `<lang>.lproj/Content.strings` before decoding (code keys like id/slug/kind stay — one list in Swift and
  in `l10n.mjs`, keep them alike); packs are re-decoded per language (`PerLanguage`). extract writes `l10n/content-en.json`,
  translations `l10n/<lang>.content.json`. A value inside `tr()` that is itself a key is translated too (sport words).
  Permission prompts and Siri phrases: `l10n/system.json`. Translate in parts: `l10n.mjs batches <lang> ui|content <dir>`
  → agents write `.out.json` → `merge`. A language's files ship only once its app text exists.

## Name, version, identity
- Name **ATHLE** (owner, 2026-12-07: "AthleteOS already exists more than 5 times"; was AthleteOS / AOS until then).
  App Store name "ATHLE: Train & Learn" (`tools/asc-metadata.mjs` NAMES). Bundle IDs stay `com.studentathlete.app*`;
  PRODUCT_NAME is ATHLE (owner, 2026-12-09: no old names in the upload either; was Sportvisor); internal paths, keys, file and conf names with
  "athleteos" stay. Logo: the A is two chevrons on one baseline (inner = outer moved in by weight + gap, edges
  parallel), "THLE" in Michroma (OFL, `website/art/fonts/`), A weight 9 % of cap height — `website/logo.py` writes
  `src/assets/logo/athle.svg`; the app icon draws the same A (`tools/make-app-icon.py`, 10.5 %).
  In-app logo = Apple's renders (`Logo` / `LogoWinter` imagesets with dark variants, `AppLogo.assetName`); every body
  figure is the V9 halftone (`MuscleMapView` draws through `TrainingBodyView`; the old shaded mannequin is gone).
  **Winter edition** (owner, 2026-12-07): snow (always plain white, no outline) on the A's outer peak only, uneven snow line, white dots
  on the icon; shown December–February only, the usual logo the rest of the year — website `html[data-season=winter]`
  (`athle-winter-web.svg`), app `WinterIcon` (alternate icon `AppIconWinter.icon`, Me → "Winter icon in winter" turns it off).
- Addresses (2026-12-07): website **athle.lejacob.dev** (athleteos.lejacob.dev keeps `/open` — the NFC card — and the
  AASA, everything else redirects; `website/deploy/*.conf`); API **api.lejacob.dev/athle** (`/athleteos` and `/fitness`
  stay aliases forever); scheme **athle://** (`athleteos://` and `aos://` still open the app).
- **Stays version 1.0 in App Store Connect** — owner's decision; V3 ships as new builds
  of 1.0. Build number = the workflow's `github.run_number`. Don't bump without asking.

## Product rules (owner's decisions — don't re-litigate)
- Never remove a sport: variants merge into the main sport as a *format*. 29 featured
  sports get researched guides and real workouts.
- Plans only ever contain general exercises + drills of the athlete's **own** sport.
  Position drills (goalkeeper etc.) only for that position, at least one per session.
  Filter with `CatalogueItem.fits(sport:position:)`.
- **Version 6 (owner's brief, `docs/VERSION-6.md`) leads everything**: three pillars —
  Workout (build the athlete), Campus (teach), Reflection (understand and adapt) — in the
  loop prepare → perform → reflect → adapt. Priority: workout quality, schedule
  adaptation, reflection, Campus, progress, gamification last. Copy sounds like a calm
  performance coach (no "unlock your potential"); never guilt about streaks or rest.
- Six areas (owner, 2026-11-17 — was five; a deliberate exception): Home, Campus
  (9 categories × 5 levels, ~100 lessons; `CampusLibrary.swift`), **Academy**, Workout,
  Progress, Me. Since 2026-11-19 (owner) Campus is a page inside the Academy (see Navigation).
- Academy = the **Digital Twin as an analysis of the athlete** (owner, 2026-11-18 — not a
  quiz, not scores, no figure): `TwinAnalysis.swift` reads their own check-ins, games, logged
  sets, tests, reflections and an intake interview (about mindset, never right/wrong) and
  finds insights; rule-based on the phone, every number traceable. The coach assigns a
  **briefing** for each insight: long reads (~10 min, chapters, the athlete's own chart, an
  example, one protocol) for ambitious athletes — quality over quick. The twin also holds
  **performances** (PRs from logged sets and tests, plus anything the athlete adds). Content:
  `content/src/academy/` (briefings, intake, validator). Look: V8 widgets (owner, 2026-11-19 —
  "the twin isn't really a twin"): the Twin page answers three questions with the athlete's own
  data — how are you performing (lift strength trend, performances, tests), how are you changing
  (body map trained/fresh, training minutes per week, sleep and readiness words), how is your
  mind evolving (calm and how training felt, week by week) — each with its insights and the
  coach's briefing (`TwinWidgets.swift`). (Scores allowed since V10, see below.) With Apple Health data (owner, 2026-11-19) "More
  insights into your health" (see Apple Health below) leads "How are you changing?" — since the 2026-11-27 reshape
  (owner OK) one level down, under The evidence. It replaces the sleep/readiness widget when Health has sleep.
- Layout pass (owner, 2026-11-26: "before you fix it, delete it"): one door for input — Home's "+" sheet is gone,
  everything the athlete adds goes through Tell AthleteOS (with one-tap starters); the training calendar (Progress)
  left the Academy for the Workout tab ("Training calendar" row, `WorkoutNavigation`); "Exercises by muscle" was
  deleted (the library's body-map filter does it). Don't bring these back as separate entry points.
- Architecture pass (owner, 2026-11-26: "yes do all of it", from NN/g, Apple HIG, Oura/WHOOP/Strava and adaptive-UI
  research): **one brain** — today's workout is decided once, `TodayEngine.todaysPick`, and Home, Workout, the Watch and
  the widgets only display it (never add a second decision path). **One home per thing** — Trends lives in the twin's
  "How are you changing?" (`TrendsSheet`), the calendar in Workout, mental skills in Campus; search jumps to that home
  (`AcademyNavigation.pendingTwinSheet`) instead of opening a copy. **Home is a fixed skeleton**: the now slot (a
  workout left open, else the day's next step), three glance tiles (body today → twin or check-in, next competition →
  hub, this week → training calendar; `GlanceTile`), today's plan + tomorrow + why, then notices (pain, low energy, coach
  note, schedule) — slots never move, only their content changes. Told practice saves a `PracticeLog` (went 0 = not
  said). Deleted: "Muscle workouts" (MuscleBuilderView, its Pro allowance), the exercise-minutes % ring, Home's week bar.
- "Invention" pass (owner, 2026-11-27, picked from a list): **Morning card** — a Lock Screen widget (`MorningCardWidget`,
  rectangular/inline/small) with today's pick and a short because (`PlanExplanation.because`); the app writes tomorrow's
  card the evening before (`WidgetSnapshot.tomorrow*`), so it's right at wake-up; taps open `athleteos://checkin` /
  `athleteos://workout` (`IntentRoute.open`). **Decided before you look** — Home's check-in moment shows the plan already
  made; on a usual day one tap "Feeling normal, no pain" (`QuickCheckIn`: the athlete's own median answers of the last two
  weeks, watch sleep, illness no) — only when no pain is open, no follow-up waits, status active, ≥3 recent check-ins.
  **Edit week** — the button under the Workout tab's week strip → `WeekBendView`: tap a day (can't train → `BusyDays`, add/remove a game) and the week
  rebuilds with each changed day labelled (`WeekBend.changes`), one-tap undo; gym days move off busy days
  (`BusyDays.moveOff` in `WeeklyPlan.generate`). **Talk mid-workout** — mic in the workout (`WorkoutVoiceListener`,
  on-device speech only, no fallback to a server): "that was heavy", "too easy", "two more", "skip", "done"; any pain
  word stops the exercise with the stop-and-get-checked prompt and saves today's pain (`WorkoutVoiceCommand`, EN + DE).
- **Twin agent** (owner, 2026-12-08: "Agent on Twin ecosystem in cooperation with workout, Bodyhealth" — picked "the twin
  steers on its own", no chat): `TwinAgent` (Foundation, harness) decides each morning what the twin changes, with one line in
  the athlete's own numbers — the old steers plus `shortSleepRun` (2 of the last 3 nights an hour under their own usual, last
  night one of them, usual = median of 28 nights, needs 14) and `flatDays` (`HeartSignals.flat`: body signs and their own
  flatter answers). Both only ease (shorter, nothing all-out; flat also no hard conditioning or impact), reasons
  `TWIN_SHORT_SLEEP` / `TWIN_FLAT_DAYS` are private (never on the Lock Screen). `TodayEngine.twinDecisions` is the one place it
  runs; the Twin page and Home's Body tile show it (`TwinPage.effects`). **The workout shows it** (owner: "workout workflow
  improvement based on twin"): `TwinShapedNote` before the exercises in the workout preview, tap → the twin.
- **Health workouts editable later** (owner, 2026-12-08: "watch workouts more editable: select what done"): the pencil on a
  Health workout shows what it was and what it trained → "Change" reopens the check (`WorkoutCheckSheet(editing:)`: practice?,
  what it was, effort, distance or regions/exercises, never pain again) starting from the saved answer;
  `HealthWorkoutInbox.save(replacing:)` makes the exercises exactly the picked ones. Every exercise in the pencil sheet can
  take sets ("Add a set", reps/weight/time), Health ones included (they stay on the phone).
- Training calendar (owner, 2026-11-27: "rework the whole calendar feed… it is pretty confusing"): one per-day model,
  `TrainingCalendar.items(Facts)` (Foundation, harness), read by the month grid, the Workout week strip, Edit week and the day sheet
  (`CalendarSource` gathers the facts once per draw). Rules: the past shows only what happened (never "planned"; an
  unlogged scheduled practice shows half-filled "from your schedule"); today = done + `todaysPick` (one brain); ahead =
  games, scheduled practice, this week's planned workouts, days off (`BusyDays`, sick, away). Four kinds, four colours
  (workout ember incl. after-practice, practice blue, game green, mobility cyan); one mark per kind under a day: filled
  done, ring coming up, dash day off. "This week" = workouts of planned + practices · games, no mixed total.
  One week, one place (owner, 2026-11-27: "three types of this week each saying something different"): the strip is
  the only "This week" (the calendar lost its week card and "Next 7 days"; Home's tile opens the Workout tab), with
  **Edit week** under it (not "Bend"), whose rows use the same words.
  The Workout tab's week strip reads the same model: seven tiles Mon–Sun, same marks and words; today = the card above;
  a workout day opens that workout, any other day the day sheet.
- One plan everything reads (owner, 2026-11-27: "make the ecosystem way better", research `docs/PLAN-CHANGES-RESEARCH.md`):
  `PlanStore.rebuild` (called by `MainTabView.regenerate` and Edit week) is the only place a plan is made: this week and
  next (`WeeklyPlan.generate(weekOf:)`), then today + 7 days as `PlanRecord`/`PlannedDay` (calendar items, minutes,
  because, `publicBecause`), saved in the App Group. Home's Tomorrow, the Lock Screen card, Edit week and the evening
  message read it — never work a day out again. A day off or a game leads the day (`PlannedDay.main`); a record not
  built today isn't used. **Plan changes** (`PlanChanges`): only a day after today gaining or losing a workout,
  practice, game or day off is told (engine reshuffles stay silent), one line "Thursday: Legs → Match · match added",
  merged per day, >3 days = one summary; Home's notices show `PlanChangeCard` until dismissed; Edit week rebuilds with
  `announce: false`; after a gap of more than a day nothing is told. **One evening message**: the evening reflection
  says "Tomorrow: <plan>" (+ practice time, + bedtime; wind-down folds in), game eves keep only the game note.
  Lock Screen and notifications never show body, health or mood words (`PlanExplanation.privateReasons`; sick/away = "Rest day").
- Twin knows the athlete (owner, 2026-11-27: "more information and knowledge about him inside of it"; research
  `docs/TWIN-RESEARCH.md`, rules T1–T15): **What I know about you** (`TwinKnowledgeEngine`, Foundation/harness;
  `TwinKnowledgeStore` gathers data; `TwinKnowledgeView`, card under "Your last 7 days") — short sentences by area
  (body, training, games, mind, habits) with their basis in counts, and "Still learning: 4 of 10 rated games". Nothing
  before its minimum; the athlete only vs their own usual; fixed factor lists; a pattern must hold now and before the
  last 3 cases; "goes with", never "causes"; never a direction that invites less sleep or heavy legs before games.
  Best games use the athlete's own rating (≥10 rated), never win/loss. Pain in one area on 2 separate occasions in 8
  weeks → "show it to an athletic trainer, physio or doctor" (can't be hidden). Legs: ≥4 hard leg sessions with
  check-ins after; a longer personal recovery lengthens the gym planner's leg rest (`GymHistoryBuilder`, T10: only
  ever longer). "Not right?" hides a line (`AcademyState.knowledgeHidden`) — since 2026-12-03 (owner) one "⋯" per line (`LineMenu`):
  "What's wrong?" → fix what it read (training lines and legs → the logged workouts with their pencils, game lines → the
  games hub; `LineFix`), "It's not true for me — delete it", "See the evidence"; never on a pain line; a monthly letter (first 10 days) lists
  what was learned; days 7–13 after joining, "Your first week" letter (counts, up to 3 known lines, the closest still
  learning; `TwinKnowledgeStore.weekOneLetter`). "What I know about you" shows 3 entries until "See all" (pain never cut). Not built on purpose: "you progress better on 3 vs 4 days" (T11), illness alerts from heart data.
- Twin page order (owner, 2026-11-27: "shape the twin page around the ecosystem"; rules in `TwinPage.swift`, harness):
  name + meta, then **one hero line** with what it's read from — fixed priority, each only while its cause lasts: pain
  that came back → a twin plan change touching this week (`TwinPlanEffect.now`) → a line learned this week → the top
  insight (+ its briefing) → the coach's read; then the twin stage and the three boxes (see Twin rework below), the monthly letter, **What I know
  about you** inline (one portrait: knowledge lines + `TwinAnalysis` insights + strengths by area, pain first, lines that
  steer the plan first with "In your plan: …"; an older insight saying the same as a knowledge line is dropped,
  `TwinPage.sameSubject`), the goals as one line, and **Learning next** inside it as slim rows (interview first while open,
  then the 2–3 closest to known, each with the one action that adds what's missing: check in, rate your last game), then
  one quiet footer
  (help link, how it reads + privacy, Delete twin). The heart note never leads the page (it lives in the check-in). Don't
  bring back the separate Coach's read card, "Your training", "What's working" or the knowledge sheet.
  Calmer pass (owner, 2026-11-28: "busy / not organised"): the header is the name + one line (sport · phase · season date ·
  "N weeks of your data") — the hero has no counts footnote; no intro paragraphs under section titles. Campus (embedded):
  one header sentence with the lesson count → "Campus asks" → next lesson / review → Your sport → Long reads + Mental
  skills → "Lessons by area" as a two-column tile grid → "What you've told Campus" (interview answers) at the bottom.
- **Twin rework** (owner, 2026-12-02: "Iron Man… the more you press the more you see"; research + review
  `docs/TWIN-DESIGN-RESEARCH.md`, §8 review and §9 owner decisions win): three depths, never more. **Page**: the hero is a lit
  sentence, not a card; the **stage** (`TwinStage`) is the real anatomy body lit by the week's heat with four readings pinned
  by thin lines — head Sleep, chest Recovery (owner OK to have the recovery word on the page; no watch → the check-in's word),
  core This week, legs Legs (`TwinReadings`, harness) — each a value/word + a band glyph; only Sleep and Recovery may light, and
  only by the engine's own rule (sleep an hour under the usual, two body signs); training and legs never light. Tap a reading →
  `TwinReadingView` (the body zooms to the part, a chart against the athlete's own band `TwinBand`: median + middle half, plus
  the engine's line where one exists; 7 d / 4 wk / 3 mo; scrub with a selection haptic; recovery lists its four signs; "What the
  twin reads here"). Tap the body → the reading of that part (owner, 2026-12-08: head Sleep, chest Recovery, arms/core This week, hips down Legs;
  the pucks are buttons too; was: always This week, 2026-12-02 — never the old `TwinWeekView`). The profile button sits on the same
  pixel on every tab (every scroll content starts `Space.xs` down, every bar 44 pt; no extra padding in a tab's bar). The readings always sit
  beside the body (a narrow phone shrinks the body, never stacks them); every chart is a line with dots, never bars (owner). **Look pass** (owner, 2026-12-03: "still doesn't
  look super great"; review against the mockup + WHOOP/Oura/HIG research): the body is the one hero — the hero sentence is 22
  regular in two tones (`TwinPage.keyRanges`: numbers and days white, the rest dimmed; no eyebrow except safety and plan), its
  action an 8 % pill. Leader lines are straight, from the reading's value to its anchor, a tick at the slot and a dot at the
  body (a still ring when lit); the stage builds once per new reading (`ui.twinStageRevealed`: heat fades onto the outline,
  lines draw, slots rise; Reduce Motion: none). Each slot says its state in words ("Sleep · short", `TwinReading.slotState`);
  glyphs have a fixed span (sleep ± 2.5 h, resting heart ± 10) with ticks at low/usual/high, the week's dot is a ring (so
  far); learning readings and the legs show a day ruler (`TwinReading.progress`). Charts: straight segments, a ring on lit
  points, scale labels only top/bottom in short form, from/to dates under the plot, the unit's own step. A reading zooms out
  of its slot (iOS 18) and picks its range on a pill track. "What I know about you" is plain text (a tap opens the evidence);
  only plan-steering and pain lines are cards. **Three boxes** (`TwinDoors`) under the stage: Performing / Changing / Mind,
  each rotating through its top four changes every ~4 s — the owner's one exception to "nothing loops"; Reduce Motion stops it —
  a tap lists every change biggest first (`TwinChanges`, harness; `TwinChangesView`), each row opens every step and "What goes
  with it" → its evidence; the list ends in the old performing / changing incl. Health / mind pages. **Evidence**
  (`TwinEvidenceView`): every knowledge line with data carries `TwinEvidence` (points, or two groups with every value, n, halves
  agree; never stored, never on pain lines) — a paired dot plot or a series, the counts, the raw readings. Population values
  gone: sleep marks and the sleep strength (`sleepBase`: steady around the athlete's own usual, owner OK) use the athlete's usual.
- The twin across the app (owner, 2026-11-27: "everything turns into the twin and ecosystem. But everything solves a
  purpose"): **one place works out what the twin changes** (`TwinKnowledgeStore.planEffects`) — the Twin page and Home's
  Body tile ("Ready · Legs ready Sunday") read it. **After an input** (check-in, game rating — only inputs that move
  something that day; a practice answer or workout check doesn't yet) one line says what it taught the twin
  (`TwinLearned`, harness; `TwinPulse`: each line belongs to its input — Home's notices for a check-in, the games hub for a
  rating — shown once, gone on the next input, never after a pain answer; tap opens it in the twin); a finished workout
  whose own sets trained legs says when they're ready again (and that it's the twin's longer rest when it is). **Every why from the twin opens it**:
  the plan's "What does your twin change?" links to the Twin page (`AcademyNavigation.openTwin`); the gym advisor's legs
  reason names the twin's days (`GymHistory.legsHeldByTwin`). The games hub shows what the athlete's best games share
  before the next one, once known. Pain never goes through these lines (its own safety path).
- Twin priors (owner, 2026-11-27: "make the algorithm crazy good… the app not busy"; research + second opinion
  `docs/TWIN-PRIORS-RESEARCH.md`, its review section wins): research sets **starting values and noise widths, never the
  athlete's level**; personal data only ever adds rest (floors never move); no population value is shown. Done: no peer
  copy in the sleep card; a check-in item whose history never moved gets an assumed one-point swing, capped so one item alone never makes red (`ReadinessEngine`);
  the day-two game caution needs the athlete's own day-two mornings (`TwinSteer.from([TwinInsight])`) and is one rule
  read by the planner and the gym advisor (`TrainingDay.twinHoldsLegsAfterGame`; steps aside in a two-games week when
  legs haven't been heavy for a week). The leg-recovery blend was dropped on purpose. First sessions back: the first two
  strength sessions for a new lifter or after 14+ days without one (`TrainingDay.isComeback`, `gymComeback`) are ~10 min
  shorter, two sets at most, "stop with 3–4 reps left", less leg volume (reason `FIRST_SESSIONS_BACK`). Sleep has two
  jobs: plan floors stay fixed (< 6 h no heavy legs, < 7 h shorter), twin lines use "short for you" = an hour under the
  athlete's own usual (median of 28 nights, needs 14; `TwinAnalysis.usualSleep`, `TwinKnowledge` the same); Apple Health's
  last four weeks of nights are read once a day (`MeasuredSleepStore.backfill`, finished nights only, kept 120 days on the
  phone) so the usual is known on day one. Not built on purpose: heart widths and load-spike width — both would let
  personal data make a caution fire less, against "only ever adds rest".
- Check-ins (owner, 2026-11-27: "shape the check-ins so the twin learns more… the check-in changes on what you did";
  research + second opinion `docs/CHECKIN-RESEARCH.md`, its review section wins): **nothing is preset or made up** — a watch
  practice has no "went", a game result form starts empty (rating 0 = not said), minutes only when known; one-tap "Feeling
  normal" days are marked (`OneTapCheckIns`, sealed `safety.`) and left out of the readiness spread, the twin's felt-answer
  patterns (`TwinInput.Morning.assumed`), the mind trend and the low-energy check; sleep quality starts "like yesterday", not
  from hours. A history that barely moved (spread < 0.5) reads with the assumed one-point swing, capped (one item never red).
  **Easier check-ins** (owner, 2026-11-28: "more easy… more convenient"; `docs/CHECKIN-UX-RESEARCH.md`, review wins): no long
  summary page — one question at a time, ordered scales as one column of words (`ScaleList`), the usual as a "your usual"
  marker, never preselected. With a usual (≥3 answered check-ins in 14 days): pain → illness (always asked) → "What's
  different this morning?" (sleep, energy, soreness, mood, today's plan) → only those; the rest is saved as the usual and
  marked per item (`OneTapCheckIns.setItems`; whole one-tap days leave the readiness history; per item the usual median,
  the low-energy check and the twin read only answered values, `TwinAnalysis.Context.answered(_:)`; a reopened morning keeps
  what was answered and starts the rest empty; Next on a shown value counts as an answer). Either heart sign always asks energy and blocks
  the one-tap. Reopening a one-tap day starts empty. Reminder taps open the check-in / reflection (`userInfo["route"]`);
  Home offers the morning reminder once (`ReminderOfferCard`). Evening: went well + to improve on one optional page; the
  Campus question has "Not now". Not built (review): notification/widget answers — the data stores aren't reachable there.
  **The evening follows the day** (`ReflectionSheet`, the reflected day = yesterday until 05:00): game not rated yet → "Did you
  play?" (team sports; `GameEvening.Played` has no `none`/`some` case on purpose), "How did you play?" (= the game's rating,
  `CompetitionStore.rating(for:)`; the hub shows it, never asks again), how hard 0–10; practice → how it went (or "Didn't go"),
  how hard 0–10 with minutes from watch/schedule — saved as the day's `PracticeLog` (rpe), so the morning card stays quiet;
  "How hard did today feel?" only when no effort is known (an unanswered watch guess isn't one) — the day's hardness follows
  from the efforts; body; "Something hurt" asks where + how much once (head = pause at once, open pain keeps its areas out of
  the next workouts); went well / to improve only after a practice or game. The twin counts practice and rated games as
  minutes × effort, says the usual practice ("about 1 h 30 min at 6 of 10 — hard", ≥6 rated) and a big week in hours (never a
  percent or risk). An evening that rated a practice or game can say what it taught (`TwinLearned.Input.evening`, Home's
  notices). Sunday evening asks once "Next week looks… normal / exams or busy with school" (not when already known): busy marks
  it an exam week — two shorter gym sessions at most (`ExamWeek.fewer` in the engine path too) and its nights out of the twin.
- Heart data (owner, 2026-11-27: "heart data is important information"; `docs/TWIN-RESEARCH.md` §3): `HeartStore` keeps
  daily resting HR and HRV from Health **per device** on the phone only (`health.` keys, never backed up); `HeartSignals`
  (harness) compares one device with itself (the source with most days this week — a new watch learns its own usual).
  Usual = median of 28 days, needs 14. Raised = resting HR ≥ usual + max(3 bpm, 5%) on the two latest days (today +
  yesterday, else the two before). HRV low = the 3 complete days to yesterday ≥ 10% under its usual. **Two signs (raised +
  HRV low)** → a calm note in the check-in ("…higher than your usual for two nights (58, usually 52). That often comes
  with hard training, short sleep, stress or a cold starting. How do you feel?"). One sign alone stays quiet. Either way
  energy isn't pre-filled and the one-tap normal check-in isn't offered — the athlete's answer moves the plan, never the
  heart alone. Energy is pre-filled "good" only with a usual and both recent days measured. No push, no illness alert,
  no HRV value called good or bad. The twin says the usual resting HR and a 2-month change of 3+ bpm (same device only).
  The twin Health section's recovery word reads the same (owner OK, 2026-11-27): two signs = "Take it easy", one = "A bit tired",
  neither = "Recovered" (`WearableRead.recovery(HeartMorning)`, fed `HeartStore.morning()` in the app).
  **More body signs** (owner, 2026-12-02: "D is fine too"; `docs/HEALTH-DATA-RESEARCH.md` D–F): breathing rate during sleep
  (last two nights ≥ usual + 1 breath/min, a fixed floor) and wrist temperature (last two nights ≥ usual + 0.5 °C)
  join resting HR and HRV; HRV is also low when the 7-day rolling ln(HRV) is under the 28 days before by more than max(half the
  athlete's spread, 5 %) — only an extra way to the same sign. **Any two of the four** → the same calm check-in note (no alert, no
  illness word); any one sign asks energy and blocks the one-tap check-in (`HeartMorning.signs`) — temperature never counts on
  its own anywhere. The recovery card lists the signs behind its word. A night = readings 18:00 → noon.
  Nights stored per device by morning (`health.night.*`, never backed up). The twin says the usual HRV on this watch and a 2-month
  change of 10 %+ (`body.hrv`, never good/bad, never leads the page). **Flat days**: two+ signs and the athlete's own answered
  energy ≤ usual − 1 on 3 of their last 5 check-ins → twin line `body.flat` "…felt flatter than usual, and your body signs agree.
  An easier few days may help. If it keeps going, talk to your athletic trainer or a doctor." (`HeartSignals.flat`).
  **The twin knows more from Health** (owner, 2026-12-02, research G–I; information only, nothing here moves the plan):
  `habits.bedtime` — when they usually fall asleep and how steady (10 of 14 nights; a clock time and minutes, never an index);
  `habits.activeSleep` — days above their own median steps vs that night's bedtime, 20+ pairs in 8 weeks, ≥ 20 min apart and the
  same way in the older and newer half (goes with; steps are never load); `training.distance` — km per activity in 4 weeks (3+
  sessions with a distance); `body.easyRuns` — median heart rate on runs within 5 % of their usual pace, last 4 weeks vs 6–12 weeks
  ago (3+ each, one device: the one with most runs), said at a 3 %+ change, never leads the twin page. Only workouts still
  in training count (removed or practice ones drop out); bedtimes only from nights of 3 h+ starting 18:00–06:00. Data: `MeasuredSleepStore.bedtimes/steps` (`sleep.bedtime`, `health.steps.daily`),
  `HealthWorkoutInbox.cardioLog` (`health.cardioLog.v1`, 6 months; takes the athlete's named activity and typed distance) — phone
  only. Not built: VO2 max in the twin (Apple's estimate stays a Health tile), cadence (no steps per run kept), a bedtime-vs-wake-ups
  pattern (watch wake detection too rough).
- Practice data (P14–P17): Home asks about yesterday's unlogged scheduled practice once ("Went · normal / Went · hard
  / Didn't go"; `PracticeRoutine`, `PracticeCards.swift`) and offers a weekday logged in 3 of the last 4 weeks as a
  practice day (Yes / Not quite / No = 6 weeks quiet; never with a team calendar). A Health workout during practice
  time already counts as that practice (`ExternalWorkoutStore.refresh`).
- Workout volume (owner, 2026-11-27): experienced athletes 16+ (performance stage) get **6 gym days off-season**
  (`PlanGenerator.sessionsPerWeek`, Mon–Sat); others 3 off/pre-season, 2 in season. Gym-day placement
  (`WeeklyPlan.alignToSchedule`): free days away from games → practice days ≥ 2 days from a game → days next to a game.
  A planned gym day on a practice day = `TrainingDay.strengthAfterPractice`: after a normal/light practice, away from
  the game, a real strength dose (+13 min, up to 45, leg budget 2, no high leg volume; reason `strengthAfterPractice`).
  In-season gym sessions stay short on purpose (≤ 2 sets per main lift: intensity kept, volume cut).
- Navigation (owner, 2026-11-18, replaces the five-tab layout): tabs **Home · Academy · Workout**.
  The Academy has a **Twin · Campus** switch at the top (Progress moved to Workout 2026-11-26) (owner, 2026-11-19;
  `AcademyTabView`, `AcademyNavigation`). Campus (`CampusPage.swift`) asks the interview
  questions one at a time ("Campus asks", answers in `AcademyStore`), shows what it knows about
  the athlete, and holds the ~100 short lessons, the long reads (briefings), mental skills and the
  sport guide. The training calendar is in the Workout tab. Routes to `AppTab.campus` / `.progress` / `.me`
  are redirected in `MainTabView` (Me = profile-button sheet).
- Academy privacy: the twin and every answer belong to the athlete alone — never coaches,
  parents, scouts or other users; backed up only to their own account, encrypted on the
  phone; "Delete twin" deletes the server backup for real (not an overwrite). Done (2026-11-18):
  `CloudSeal` seals the `mindset.`, `safety.` and `academyTwin.` groups (AES-GCM, key in the
  athlete's iCloud Keychain, never on our server); `CloudSync.deleteTwin` + `DELETE /sync/state/:key`.
  The parent page/email never shows anything the athlete wrote (game notes included). Events
  (`AcademyEvent`: twin_viewed, body_zone_tapped, lesson_completed, reflection_submitted,
  twin_born) are on-phone counts only — never answers or reflection text. "Need to talk to
  someone?" is configured per country in `SupportResources.swift` (Germany: Nummer gegen
  Kummer 116 111). Parental consent (owner, 2026-12-05: "on the phone only until a parent confirms"):
  under 16 with the phone's region in the EU/EEA or CH (`ParentConsent`, harness), every request that
  sends data up is held back in `APIClient.perform` (reads, deletes, asking a parent and reports pass);
  sign-in, team join and the parent page show `ParentConsentCard` ("Ask a parent"). The parent decides on
  an emailed link (`backend/src/routes/consent.js`, mailed by the parent-email cron); the yes is linked
  to the account at sign-in and deleted with it. Log out keeps it on the phone; delete forgets it.
- Competitions (owner, 2026-11-18): Home's trophy button opens the hub (`CompetitionViews.swift`):
  next competition with countdown and the athlete's own chance (self-rated, never a prediction),
  "until the next one" focus points (`CompetitionCoach`: last result's "to improve" + twin insights),
  last result form, record. "Tell AthleteOS" (`TellParser`, EN + DE, on the phone): free text →
  proposed changes (competition, pain, exam week, day status, goals), applied only when confirmed.
- Under-18 safety: no calorie counting as primary UI, pain =
  "stop and get checked", never a diagnosis.
- Back after pain (roadmap #21, `PainReturn.swift`, harness): only from the athlete's own "no pain" in the check-in
  (`PainFollowUp.resolvedDays`; never from time alone) does a pain area come back, over 10 days (that day = day 1):
  1–3 light (nothing heavy, all-out, jumping or sprinting loading it, ≤ 2 sets, 4+ reps left; the gym advisor won't
  focus that half), 4–7 one set fewer and nothing all-out, 8–10 no max sprints, no new bests. `TrainingDay.painReturn`
  → reason `PAIN_RETURN` (private: never on the Lock Screen). New pain there = the pain path again. Never the head.
- App audit (owner, 2026-11-18, "do all of that") — don't bring these back: no Athlete Score
  (V10's Recovery %, Strain and muscle readiness are the only scores); no leagues, XP, levels, Campus streak or Campus
  badges (Campus = a calm library sheet with the learned count and spaced review); no Home
  "level" widgets; one streak only (`AthleteStats.streak`, Me profile only) and rest never
  breaks it (up to two days off in a row, frozen days any length). The twin is the one
  analyst and the one reading recommender (Home's "Next step · read" = the coach's unread
  briefing; short lessons are follow-ups). Joining a team shows exactly what the coach sees
  and needs an explicit OK. Coach workouts are Pro on the server too.
- Pricing: Pro Monthly $2.99 with an intro offer $0.99/mo for 3 months, Pro Yearly
  $24.99. Change prices only with the owner's say-so (`asc-pricing.yml`). The paywall
  lists only features that really are gated. The daily habit stays free (check-in, plan,
  all workout modes, logging, Watch, safety, Campus 3 lessons/day, sport guides, teams).
  Academy: free in the beta behind a flag (`AcademyAccess`), never counts toward Campus's limit.
  Editing any workout's exercises (swap, add, remove, reorder, sets/reps/rest) is free, for good (owner, 2026-12-08: "free,
  forever"): every workout preview has "Edit exercises" (`SessionPreviewSheet`; plan slots save, other previews edit that start).
  Coach notes: free coaches one private note per athlete a week, Pro unlimited (owner, 2026-10-10;
  enforced server-side from `proUntil`).

## V10 — the owner's notebook (2026-12-08; wins over older rules where they differ)
- **Scores are allowed** (owner: "Yes delete the rule"): `BodyScores` (Foundation, harness) —
  **Recovery 1–99 %** (z-scores against the athlete's own usual: HRV 0.35, resting heart 0.2, sleep 0.2, check-in 0.25 →
  logistic; 67+ Recovered, 34–66 Moderate, ≤33 Low; nil with sleep alone; sick/head injury caps it at 33),
  **Strain 0–10** (10·(1−e^(−Σ minutes×RPE/450)), unrated minutes at RPE 4), **muscle readiness 1–4 for Legs, Core,
  Upper body — 1 = ready, 4 = most tired** (share of the region's rest passed; leg cardio counts; told fatigue ≥ 3).
  App side `BodyScoresStore.today` → `BodyToday`; the progress display is `DotProgressBar` (10 dots = checkpoints, a glass
  capsule covers the reached ones like a highlighter).
- **Tabs Home · Twin · Campus · Workout**; Home shows **no tab bar** (it has the doors). Twin = `AcademyHomeView`
  (`AppTab.academy`), Campus = `CampusPage` (`AppTab.campus`); the old Twin·Campus switch is gone.
- **Home**: two swiped screens — (1) the message: "11 Dec · Good afternoon, Sam" + "You slept 7 h 40 min and your recovery is
  72 %." + the plan's sentence (the plan lives in the message) + its one action; (2) Sleep and Recovery with the dotted bars
  and the sun "Morning check-in" button (leads before the check-in) — then three doors Twin · Campus · Workout, then a
  quiet list (open workout, notices, next competition, tomorrow, why, extras), empty on most days.
- **Twin page**: the body with readings (Sleep at the head, Recovery %, Strain, Muscle readiness rows) → widgets Sleep,
  HRV, Strength, Improvements (rotating; they replace the three boxes) → **Talk to ATHLE** (Tell ATHLE moved here from
  Home: biometrics, schedule, workouts) → "Extra information" (letter, What I know about you, every change, footer).
  Nothing shows twice.
- **Campus "Keep growing"**: `GrowArea` (Foundation, harness `CampusGrowthTests`) puts every topic in one of four sections —
  Nutrition (nutrition, supplements, **Alcohol, nicotine & co.**), Recovery (sleep, **Your body's signals**: HRV, resting
  heart, Recovery and Strain, trends; digital), Mental (psychology, self-coaching), Training (training science, anatomy,
  Sport IQ) — shown as a 2×2 aura grid (`GrowAreaView` → topics → lessons by level). **Read recommended** (`CampusRecommend`):
  the twin's readings first (HRV under the usual, raised resting heart, a night an hour short for you, Recovery ≤ 33,
  Strain ≥ 8; only unread lessons), then the day (`LessonPicker`), pain always first. Facts with their source as a big
  number on the first card after the hook (`CampusFacts`, `CampusFactCard`); **Read next** after a lesson (`CampusLinks`:
  hand-picked, then shared tags in another section). Substance and supplement lessons teach, never prescribe (no doses,
  "take this"); `su-checklist` = how to research one before using it. Still no food log or nutrition tracking.
  **Research pass** (owner, 2026-12-09: "way more research than before"): `CampusLessonsResearch.swift` — 16 lessons (nutrition `nu-`,
  recovery `rc-`, mental `ps-`, training `tr-`), each number checked against the study's own abstract; every Campus fact names its
  source in `CampusFacts`. Population numbers teach, never describe the athlete. "70 % quit by 13" has no study behind it — don't use it.
- **Campus specification** (owner, 2026-12-09: 156 concepts, evidence layer, worked manuscripts; "the 18 worked lessons are
  reference examples, not the finished scope"): content in `content/src/campus/` (sources → claims → visuals → lessons, plus one
  `batches/<subcategory>.js` per subcategory), validated by `validate.js` (every number in an evidence block comes from its cited
  claims; a finished lesson has explanation, example or visual, evidence or `evidenceNotApplicable`, a scenario with feedback,
  retrieval, an optional never-saved reflection), built into `Generated/CampusPackContent.swift`, read by `CampusPack.swift` and
  shown by `CampusReader.swift`. Upgrading an old lesson keeps its id (`replaces`, revision ≥ 2). Nutrition, supplement, substance,
  pain and emergency lessons stay `held_domain_review` until an outside review really happened — never mark one reviewed.
  `docs/CAMPUS-STATUS.md` (generated by `content/scripts/campus-status.mjs`, a test fails when stale) tracks implemented / fully
  authored / source-checked / review pending apart; old short lessons never count as authored. Mapping and gaps: `docs/CAMPUS-SPEC-MAPPING.md`.

## Design (V9, owner 2026-12-07 — supersedes V8 where they differ; `docs/DESIGN-V9.md`)
- From the owner's 14 reference shots ("redesign the whole app after these pictures"; the twin "in the exact same style"
  as the dotted footprints): a **light misty canvas** (`MistBackground`), dark ink, pastel aura cards — training lemon
  (light card, dark ink), body lilac→violet, mind coral→magenta, games slate→green (dark cards, white ink), calm frosted
  glass — with a smoky top haze and fine grain; thin big numbers, small units; glass for everything pressable, a charcoal
  primary pill; one accent, the lemon spark (`AppTheme.spark`), only for a lit point.
- **Ink tokens are dynamic** (`Color.dynamic(light:dark:)`): the app runs light; a dark card sets the dark scheme on its
  content (`AuraCard`, or `.environment(\.colorScheme, .dark)` on a custom dark surface) so the same token reads white
  there. Never `Color.white`/`.black` for text, lines or fills (exceptions: glass edges, the jump-test camera overlay,
  the printable report, QR codes). Quiet tiles = `AppTheme.tile`, glass = `AppTheme.glass`/`glassEdge`.
- **Dot language** (`DesignV9.swift`): the body is a halftone (`HalftoneAnatomy`/`HalftoneFigure`, drawn by
  `TrainingBodyView` everywhere — heat = dot size and strength, hardest work in the spark), glass pucks (`GlassPuck`) on
  points that matter, dotted guides with end nodes (`DottedPath`/`DottedGuide`). The twin stage is the footprint card:
  lilac aura card, halftone body, dotted crosshair, readings pinned by dotted guides to pucks; the three boxes are small
  aura tiles in their area's tone. The Watch stays dark with its V8 card colours.
- Where V8 below says black canvas, white type, white primary button or "one aura per screen", V9 wins.
- **Dark mode is opt-in** (owner, 2026-12-07: "only when the user turns it on, default light"): app Me → Settings → Dark mode
  (`AppAppearance.storageKey` = `ui.darkMode`, `.preferredColorScheme` in `AthleApp` plus `AppAppearance.apply` on
  every window so an open sheet switches at once — owner, 2026-12-08); the dynamic ink tokens,
  `MistBackground` and the calm aura follow the scheme. Website: the moon button (`data-theme="dark"`, localStorage `aos-theme`).
- **App icon V9** (owner, 2026-12-07: "real native Apple Liquid Glass… use Icon Composer, don't recreate it"): an Icon
  Composer document `app/ATHLE/Resources/AppIcon.icon` (iPhone and Watch), written by `tools/make-app-icon.py`
  (lemon gradient, two glass chevrons, dark variant). `.github/workflows/app-icon.yml` renders it with Apple's `ictool` on
  macOS (all appearances) → artifact `app-icon-renders`; `tools/icon-renders.py` copies them into `Logo.imageset` and
  `website/art/icon/`, then `website/make-icons.py` makes the web icons and og.png. Never draw the glass by hand.
- **Website V9** (owner, 2026-12-07): light mist look like the app; the pixel world is an opt-in side feature (header pixel
  button, localStorage `aos-world`; no WebGL or world image loads until it is on); Lenis stays; the sports band is a CSS
  marquee (never scroll-driven). Deploy after every website edit (`sh website/deploy.sh`).

## Design (V8, owner 2026-11-18 — supersedes V7 and V5 where they differ)
- Reference: big, short sentences with impact that carry the whole message, tap to dig
  deeper (`Headline`: key words white, connecting words dimmed, inline SF Symbols);
  vivid coloured cards where colour has a job (`AuraTone`: training ember, body/readiness
  blue, mind/twin/reflection magenta, games green, calm dark) with the aura placed behind
  the one number the eye should land on (`AuraCard`, `AuraBackground`, `MetricTile`);
  big light numbers (`BigFigure`); black canvas; white primary button; floating pill tab
  bar (`PillTabBar`). No decoration without a function. Pieces in `DesignV8.swift`.
- Owner's inspiration: Dribbble "Veri Mobile – Smart Health Tracking" (aura cards,
  tiles) and "Time Tracking & Productivity" (big sentence greeting, orange cards,
  ring timer). Don't copy; make it more useful.
- **V8 only** (owner, 2026-11-19: "I only want the new one"): no violet, no monospaced
  telemetry face, no numbered sections or hairline section rules, no grey number boxes, no
  starfield. The old component names now render V8 (`SpaceSection`/`SectionHeader` = big
  plain labels, `Font.telemetry` = regular face with monospaced digits, `GlassMetric` = big
  light number without a box); old colour tokens carry V8 colours (`brand`/`brightRed`/`red`
  = training ember #FB7A35, `purple` = mind magenta, `orange` = practice in body blue).
  Activity colours: gym ember, practice blue, after-practice yellow, mobility cyan, game green.
  The V7 and V5 sections below are history: where they name violet, telemetry or starfield,
  V8 wins.

- Unslop polish pass (owner, 2026-12-01: "/unslop the whole app", polish mode; the Twin left for its rework): **one aura per
  screen** — Home's now slot, Workout's training card, Campus's continue card, the gym advice card. Home's glance tiles and the
  Workout week tiles are quiet surfaces (`white 0.05`, today a step up), a tile's tone only a 6 pt dot. Question flows have no
  colour wash (`QuestionGlow` gone; the tone stays in the progress bar). Effort 0–10 and the region effort words are one
  neutral row, the pick lit white (no rainbow). Icons in rows (Me, Campus, check-in, list rows) are one quiet colour
  (`secondaryText`), only a warning keeps red. No sparkles (the advisor's "You pick" is `list.bullet.clipboard`). Weights:
  semibold at most outside the Twin; no uppercase tracked labels; no exclamation marks; quiet text instead of coloured price
  badges on the paywall. Don't bring back tinted icon tiles, washes or extra auras.

- Website + icon (owner, 2026-12-03: "überarbeite die komplette seite zu der neuen ui wie in der app… production ready"; "redo the
  app icon to be more like the current app ui"): `website/` is V8 — black canvas, big two-tone sentences (`say()` in
  `pages.mjs`), aura cards only where colour has a job, quiet tiles, white primary button, a floating pill bar, real V8
  screenshots only (`website/screens.py` from the `screenshots` artifact), scroll scenes like lejacob.dev (owner, 2026-12-05: Lenis + GSAP in `src/site.js`; Reduce Motion = static); a per-page CSP with script hashes
  (`build.mjs`). Copy follows the product rules (no cut features). The app icon: see V9 (`AppIcon.icon`); the site's logo, favicons and og.png come
  from its Apple renders (`website/make-icons.py`). **NFC card / Universal Link**: `https://athleteos.lejacob.dev/open` opens the app on Home
  (`applinks:athleteos.lejacob.dev`; the AASA is written by `build.mjs` only when the server gives `APPLE_TEAM_ID` or
  `/root/.config/athleteos/apple-team-id` — never in the repo); without the app `/open/` sends people to the TestFlight beta.
  Deploy: `sudo sh website/deploy.sh` on the server (also installs the vhost when it changed). App Store listing:
  `tools/metadata/v8.json` via `asc-metadata-edit` (subtitle and URLs included).
- Website world (owner, 2026-12-06: "anime in pixel art… click on the door to the gym and then going to the gym… like a video
  game, the camera flies into the new spot"): every page is a place in one sports building/campus, drawn as dusk pixel art
  (scenes generated from the owner's prompts, then `website/art/pixelize.py` → `cleanup.py` → `depth.py` → `world.py`; real
  252 × 168 pixels + a depth map in `src/assets/world/`). `src/world.mjs` is the map: page → scene, its doors (`spots`, % rects),
  sport → venue (all 60 exactly once, checked by the build), one page per venue (`/sports/<venue>/`). `src/world-engine.js`:
  WebGL depth parallax, hover label + ember corners on a door, click = the camera flies into it and the next place morphs in
  without a reload (history works, every URL is a real page), 8 fps sprite effects (twinkling lights, dust in sun shafts, water
  glints); Map button = every place. Reduce Motion / no WebGL: the still picture and plain links.

## Design (V7, owner 2026-11-18: "space", done smart — superseded by V8)
- Deep space, not decoration: `AppBackground` is a quiet seeded starfield (`Starfield`) with two
  faint nebulae, coloured by the time of day (`SkyPalette`: dawn plum/rose, day deep blue with dimmer stars,
  dusk violet with a warm edge, night near-black; always dark); no light-field glows, no sport geometry behind content (`SportAtmosphere` unused).
  Surfaces are hairline plates (`glassSurface`), not frosted cards. Sections start on a hairline
  (`SectionHeader`, numbered `SpaceSection(1, "Today")`). Numbers in the monospaced telemetry face
  (`Font.telemetry`, `TelemetryStat`); words stay in the regular face. Primary button = "starlight"
  (bright #EEEAFE plate, dark type); violet stays light, never a fill. Less text at first sight:
  explanations open on a tap ("Why this workout?", "The numbers"). No planets, no glow everywhere.

## Design (V5: "cinematic premium sports performance")
- Always dark (`.preferredColorScheme(.dark)`): near-black #050608 space with soft violet
  light fields (`AppBackground`, `.appScreen(.hero, sportSlug:)` on the main tabs).
  **Signature colour is violet** (owner, 2026-10-07; was red): #8B5CF6 / #A78BFA / deep
  #6D28D9 (tokens still named `brand`, `brightRed`, `crimson`, `red`) is **light** — glows,
  edges, the selected tab — never a flat fill. Real red `AppTheme.danger` only for warnings
  (pain, head injury, emergency, stop). Mind/sleep/reflection accent `AppTheme.purple` is
  indigo #818CF8 so it never reads as the brand. App icon: see V9.
  Website and coach dashboard are violet too (dashboard keeps `--danger` red for go easy,
  paused, pain). Website images are real screenshots only (`website/screens.py` from the
  `screenshots` workflow artifact, `website/dashboard-shot.mjs` for the dashboard); publish
  with `sh website/deploy.sh`. Three layers: atmosphere, frosted glass (`glassSurface`, `glassCapsule`), type.
- Sport atmosphere = abstract geometry at 2–8% opacity (retired; no sport geometry), never photos.
- V6 component levels: one **hero** per screen (big type, open), **information panels**
  (glass) for important data, flat **utility rows** for the rest — not every block in a
  card. Sentence case, not all-caps (eyebrows, buttons, labels). Big numbers, few icons,
  section spacing 48–72. Primary button = glass lit violet (`.primary`, `HeroCTALabel("…")` →);
  secondary = outlined. Data on glass: `GlassMetric` (asymmetric heights).
- Activity colours: gym violet (`AppTheme.red`), practice orange, after-practice yellow, mobility cyan, game
  green; a day with several splits the dot (`PieDot`). Campus categories have their own
  accent (`CampusView.color(for:)`). Readiness is a word + `ReadinessScale` (V10 adds Recovery %).
- Strongest treatment only on Home, Workout hero, Campus hero, Academy twin, Progress overview, Me header;
  settings, logging, lists and safety stay calm and readable. Motion smooth, never bouncy.
- Tokens: `app/Shared/Sources/DesignSystem.swift`; Home pieces in `HomeDay.swift`.
- ~30–40% less text; each block answers one question. No lock icons: Pro features explain
  the benefit with one Upgrade button (`.proFeature(...)`). Insights neutral.
- Wording: Development Goals, Today's Focus, Recommended Training, Practice Log,
  Training History, Quick Log / Detailed Log.

## Workout engine (V6)
- `WorkoutEngine.swift` (TrainingDay → `SessionPlanner.decide` → `SessionDecision`: type,
  duration, targets, what to avoid, reason codes), `SportDemands.swift` (what practice
  already gives, per sport/position), `ConditioningEngine.swift`, `SessionBuilder.swift`
  (blocks by movement pattern and role from `ExerciseProfile`), `PlanExplanation.swift`
  ("Why this plan?"). App side: `TodayEngine.swift` builds the TrainingDay from real data
  and caches sessions; Home, Workout, week plan, Watch and widgets all use it.
- Exercise profiles are authored in `content/src/profiles.js` (hand table for every base
  exercise) and shipped in the packs.
- Evidence base (2026-11-18): `docs/TRAINING-RESEARCH.md` — every engine rule maps to a verified
  source ("Rules the engine now follows"). Profiles carry `quality`, `energy`, `muscles` (coach muscle
  words over the anatomical list); `TrainingStage` (foundation / development / performance), effort
  by reps in reserve (never to failure), landing caps, `InjuryPrevention` per sport, pull ≥ push,
  strength before running. Workout tab shows what each exercise trains; the library filters by muscle on a body map.
- Gym by focus (owner, 2026-11-19): tap Gym → upper / legs / core / full body / "you pick", 30 / 60 / 90 min
  (`GymFocus.swift`, `GymStore.swift`, `GymSetupView.swift`). Anchors (one push + one pull, squat + hinge,
  anti-extension + anti-rotation) hold for a four-week block; accessories rotate every session; a stalled anchor
  swaps to its sibling. "You pick" (`GymAdvisor`) reads region recency (legs 72 h, upper 48 h), games, practice,
  soreness, goals and watch-measured sleep. Evidence: `docs/GYM-ALGORITHM-RESEARCH.md` (rules first).
  Part 2 (athlete-population studies only, rules A1–A28) adds: legs allowed but short two days before a game;
  in season legs come back after ~8 days without a heavy exposure; the sport's Nordic/Copenhagen ride on leg days
  and shoulder work on upper days (fixed, even in a 30-min session); easy finisher after heavy legs for trained
  athletes; one-step-up after two reps past target (APRE); watch-measured short sleep holds the weight; a tournament or meet within 10 days
  halves the gym sets (taper; weekly games don't).
  Never compute or show an acute:chronic ratio or injury-risk number (A28). 48 h between jump blocks (A10):
  the day after 20+ landings the fast work is throws.
- Live workout screen (owner, 2026-11-29: "when you do a workout it's too busy… make sure it doesn't only look good but
  works perfectly"; research `docs/WORKOUT-UX-RESEARCH.md`, rules W1–W12): one hero and one full-width action per state.
  Top bar = X (the only exit) · clock · ⋯ (swap, skip, add, all exercises, how to, talk/mic, something hurts, kg/lb); the
  segments open the list; no "Close", no list/mic buttons, no "Up next" row, no ‹ › (moving goes through the list). The
  card's hero is the set's values ("8 reps · 60 kg", tap = steppers; a loaded lift with no weight yet opens them itself);
  weight row only for real load (`LiveSet.showsWeight`, harness) or a weight used before, else "Add weight"; set ring only
  with more than one set; one effort line and one "Then: …". Timed sets run a clock (`HoldClock`: side 1, 5 s switch, side 2;
  read from the start time, so a locked phone keeps it right), save themselves at zero, "Done" saves the time held. Rest:
  ring, a new best (told between sets), the next set's values (editable), −15/+15, Skip rest — rest never logs a set.
  "Something hurts?" is always one tap (bottom bar, ⋯, end dialog) → area picker (head first) → the stop prompt; voice
  still works. After every set "Saved · Undo" for 6 s (removes the set; open sessions never sync, so nothing leaks).
  The muscle map lives in "How to do it", not on the figure card.
- Push-ups (owner, 2026-11-29: "always add ten push-ups and then you see a chart since tracking… no streak"): a card in the
  Workout tab between today's training and "This week" (`PushUpCard`): today's count, "+ 10 push-ups", "−10" to take a tap back, one bar
  chart from the first counted day (zero days shown; per week after 10 weeks; `PushUpLog`, harness), `progress.pushUps`
  (backed up). No goal, no streak, no reminder; it doesn't feed the twin. Push-up sets logged in a workout (real push-up
  variations with reps, not push-up plus or holds; `PushUpLog.workoutSlugs`) go into the counter by themselves
  (`SessionLogger.logSet` → `PushUpStore.addWorkoutSet`, once per set); Undo and a discarded workout take them back; the week's
  count takes them as the workout's sets and only the taps on top from the counter (counted once). Load (owner, 2026-12-01: "put the push-ups into the
  workout load"; `PushUpLoad`, harness): under 100 a day changes nothing; 100+ that is ≥1.5× the athlete's usual (median of the
  previous 28 days with push-ups, needs 14; never shown) or with no usual yet, or 200+ any day, = a hard upper-body day — the gym
  advisor gives the upper body its 48 h and names it ("160 push-ups yesterday — upper body gets its rest"). Only ever adds rest
  (`PushUpLoad.merge`); never in minutes × effort (no rating, nothing made up).
  Motion (owner, 2026-11-30): only answering a tap or data arriving, nothing loops — the number rolls, an ember glow
  behind it breathes once, "+10" rises, today's bar is lit and grows; the bars rise once on show. Reduce Motion: none of it.
- The week behind the session (owner, 2026-12-01: pull balance, runs/rides as leg load, weekly volume — "really dig deep";
  `WeekBalance.swift`, harness; research `docs/WEEK-BALANCE-RESEARCH.md`). Read once in `GymHistoryBuilder` (last 7 days incl.
  today) and handed to `TrainingDay` (`pullBehind`, `legCardio`, `setsFull`). **Pull balance**: upper strength/accessory sets sort
  into push (chest, front delts, triceps) or pull (lats, upper back, rear delts, rotator cuff); push-ups add one push set per "+10".
  Pulling is behind at push − pull ≥ 6 and push ≥ 1.5 × pull → an upper session's anchors are row, vertical pull, press (quick
  keeps the two pulls), pull families lead its accessories, the planner's own mix pulls, the advisor leans upper and says
  "pulling first: 18 pushing sets this week, 4 pulling" (`WEEK_PULL_BEHIND`). **Runs, rides, games**: a Health
  workout that works the legs (impact: run, track, hike, stairs, rope, field sport; smooth: ride, row, elliptical, ski, climb; swim
  none) holds heavy legs when hard (effort 7+ ≥ 30 min, or ≥ 75 min; effort = heart rate or the athlete's rating): impact through the
  next day (an easy long one, effort < 5, only the same day), a run ≥ 90 min at effort 6+ through the second day, smooth not the
  same day; games stay at the next day (day two is the twin's call). No answer needed. It is leg *load*, never leg strength: it
  doesn't touch `daysSince`, so leg day never becomes less due — even after the check is answered (it pre-ticks legs); picked leg
  exercises are sets and count as a lift. Told workouts are never leg cardio (their title isn't an activity). Planner: no heavy/jumping/max-sprint
  legs (`HARD_LEG_CARDIO`); advisor: "Your run yesterday was hard on the legs — ready tomorrow". **Weekly sets**: working sets
  (primary/secondary/accessory, credit-weighted per muscle group like the body map; Health strength workouts by their region
  sets; told workouts; push-ups from workouts as their sets — counter taps count for push/pull only, never toward the ceiling,
  `PushUpLoad` covers them) for quads/glutes/hamstrings and chest/upper back/shoulders against a ceiling — foundation 12,
  development 14, performance 18, in/post season ≤ 12; a region with < 4 sets of room is full: the advisor looks elsewhere (need −0.8), and a
  session training it keeps its anchors, cuts accessories to 1 (2 in a full session), smaller work one set lighter (the sport's
  prevention staples keep theirs), no growing back (`WEEK_SETS_FULL`). Only ever less load or more rest; no number is a score.
- Every sport in its own words (owner, 2026-12-01: "skiing can be dry land or on snow… not a match but a race. Do that for
  every sport"; `SportLanguage.swift`, harness, all 60 sports + formats): event/events ("race", "meet", "match", "tournament",
  "round", "regatta", "show", "contest"), verb/past ("Did you race?", "You raced yesterday"), practice word ("practice",
  "training", "rehearsal"), practice kinds with what each covers (skiing On snow / Dry land, swimming In the pool / Dry land,
  rowing On the water / Erg / Dry land, ice hockey On ice / Off-ice…), result kind, position label ("Event group",
  "Discipline", "Weight class", "Weapon", "Seat"). `AcademyContent.family(forSport:)` returns the family in the sport's own
  event words, so every existing `family.tokens["Event"]` call follows. The engine's reasons read `TrainingDay.event / events /
  eventPast / practiceWord` (set in `TodayEngine`): "Race tomorrow — legs stay fresh". Swimming says "race", golf "round"
  (owner kept these, 2026-12-01). **Practice kinds**: Schedule → each practice weekday gets its usual kind
  (`PracticeSchedule.kinds`); a day can differ (`setKind`, from the evening's one-tap switch or Tell "dry land was brutal" —
  only when the message names one kind). The evening asks "How did dry land go?"; Home's "Yesterday's dry land" card. Saved as
  `PracticeLog.kind` (never in `types`, so the stats don't count it), only when the athlete said or set it
  (`statedKind`; never the sport's first kind as a guess). The plan reads `kind(on:)` (falls back to the first kind):
  dry land → that day's session is easy movement (`DRY_LAND_TODAY`, also over Home's routine "after practice" request) and the
  week plan puts no gym day on it; erg / indoor trainer → no hard conditioning. Tell: dry-land words start the pre-season only
  in a sentence about the season starting.
  **Results form** (owner, 2026-12-02: "results form please"; `ResultEntry`, harness): the hub's form follows
  `SportLanguage.result` — team games Won/Draw/Lost + your score and theirs (typed, the score decides the outcome), racket /
  combat Won/Lost + sets, races a place and a time, judged sports a score and a place, golf strokes, lifting/shooting/bowling
  a total, a regatta the place (all optional, nothing preset; place-based results save as `.placed`). "How it went", not "How
  you played". A tournament adds "Placed" to the chips.
- Small motion, Home + Workout (owner, 2026-11-30; the twin side waits for its rework): `riseIn(order)` (one fade + 10 pt
  rise on first show, staggered: glance tiles, week tiles), `.notice` transition for Home's notices, glance values and
  "N of M done" roll (`numericText`), a done step's check pops in, the day-complete check bounces once per run, Start
  gives a firm haptic, "Train as planned instead" changes the card in place. Nothing loops; Reduce Motion drops movement.
- Gym sessions stay in the gym (owner, 2026-11-19: a skier got on-snow drills mid-workout). Item surfaces
  include `snow`, `water`, `outdoors`; `CatalogueItem.venue` reads the compiled `itemSurfaceBySlug`
  (generated into `Equipment.swift`, so it works with older downloaded packs). Every session except a
  conditioning one is indoor: no snow/ice/water/trail items, sport drills on a gym floor only (a field drill
  only when the sport/position has no gym-floor drill, e.g. goalkeepers), at most one item outside on a
  field or track; warm-up skips don't count.
- Adaptive context (owner, 2026-11-23: "never make the athlete tell it twice; never ignore what it was told"):
  one shared context layer, `AthleteContext.swift` (Foundation, harness) + `AthleteContextStore` (sealed `safety.`
  group). Events: fatigue by region (open until answered "back to normal", superseded, or 4 days without word),
  exposures (practice character, sprints, conditioning, jumps; the athlete's own workouts by pattern), temporary
  equipment and time (end by themselves). Reported facts are kept apart from derived tags; never invented numbers.
  Inputs: Tell AthleteOS (`TellParser` reads fatigue, practice reports, own workouts, equipment, time; still
  confirm-to-apply, then "Plan adjusted: before / now / why"), the evening reflection (body very tired), the Health
  workout check (a very hard part), the check-in answers. The morning check-in opens with at most 2 follow-ups
  (`AthleteContext.questions`) that can change the plan; a legs follow-up replaces the soreness question; pain is
  always asked separately and keeps its safety path. TodayEngine → `TrainingDay.context` (`ContextSignals`) →
  SessionPlanner rules + reason codes (`HIGH_LOWER_BODY_FATIGUE`, `RECENT_HIGH_SPRINT_EXPOSURE`,
  `PRACTICE_COVERED_CONDITIONING`, `LIMITED_EQUIPMENT`, `AVAILABLE_TIME_TODAY`…) → `PlanExplanation.contextLines`.
  Told time picks the gym length that fits (recomposed, not cut); told equipment replaces the kit for those days;
  reported workouts count in RecentLoad and the advisor's region recency. No chatbot, no score, no cloud.
- Edit a logged workout (owner, 2026-12-03: "a pencil at the side of a logged workout where you can change stuff"):
  `EditPencil` beside each finished workout in the history and on its detail page → `SessionEditSheet`: effort (a Health
  workout's answer follows, `HealthWorkoutInbox.changeRating`), minutes, each set's reps/weight/time, remove a set (undo
  before saving; a Health or told workout: effort and minutes only, and it never syncs). Saving re-sends the session; the server drops sets the app no longer has (never on an empty set list);
  the push-up counter follows changed push-up sets on the day they were counted (`PushUpStore.changeWorkoutSet`, never a set it didn't count); the plan and twin re-read.
- **Tell ATHLE reads like a person** (owner, 2026-12-08: "way way way more vocabulary… detect everything with misspelling"):
  `TellSpelling` runs first (aliases like tmrw/prac, umlauts typed as ae/oe/ue, stretched letters, number words before a unit,
  typos by edit distance — only towards a word the parser knows, never a real word from its `common` list, a tie = no change,
  names after vs/gegen kept); `tools/tell-words.py` refreshes its list of the parser's own words after editing TellParser.
  New kinds: `busy` (no training that day → `BusyDays`), `pushUps` (the counter), `competitionOff` (cancelled/postponed → removed),
  `wellAgain` (not sick anymore → active, `IllnessReturn` eases back). **Server words without an app update** (owner, 2026-12-08:
  "update Tell ATHLE through the backend… everything offline keeps working"): `content/src/tell/lexicon.json` → build →
  `/packs/tell-lexicon.json`; the app loads its last copy at launch (`TellLexiconStore.loadCached`) and refreshes with the
  animations (ETag). It only ever adds words to the built-in lists (keys checked by `content/scripts/tellLexicon.mjs` and again
  in `TellLexicon.cleaned`); new behaviour still needs an app build. Ship a word list: edit, raise `version`, push, redeploy the backend.
  Owner, 2026-12-08: "von Anfang an in voller Größe… weitere Vokabeln und Sprachen auf das Backend laden": the same file is
  built into the app (`Generated/TellLexiconBundled.swift`, written by the content build), so everything works offline from
  the first launch; a download is used only when its `version` is at least the built-in one. **Languages** (`languages.<code>`:
  name + lowercase phrases → the English the parser reads, longest phrase first, `TellSpelling.translate`) run before spelling,
  so a new language is data only; Spanish ships built in. English and German stay in the code.
- Told = saved (owner, 2026-11-24: "I put in a workout, but it didn't save anywhere"): a told workout is also a
  Session (`HealthWorkoutInbox.logTold`, already answered, merged per day, joins a same-day Health workout); "we won 3-1"
  saves a `CompetitionResult`; Tell after the check-in updates that day's `DayChoiceStore` answer; Tell lists what it
  remembers (removable). Siri "Tell AthleteOS" (`TellIntent`). Calendars: a phone calendar can be picked
  (`PhoneCalendars`, EventKit, read only, feed url `phone:<id>`); practice titles like Scrimmage/Walkthrough set
  practice intensity (`ScheduleClassifier.practiceCharacter`). No coach-reported practice (owner: "I hate the idea").
- Foundation-only files (engine, reflection insights, Campus content) can be compiled and
  tested locally: `tools/engine-harness.sh` (Docker `swift:6.0`). Everything else: CI.

## Apple Watch (owner, 2026-11-19)
- **Watch V9** (owner, 2026-12-11: "mach die Apple Watch komplett neu im neuen Design und mit so vielen Features wie
  möglich" — ends the hold): black canvas (OLED), each page lit by its aura tone (`WatchTone`, `WatchTheme.swift`), thin big
  numbers, glass buttons, the lemon spark for the one primary action, the dot language (`WatchDotBar`). Home = vertical pages:
  Today (greeting, plan on the lemon card + its because, Start; game / done / rest), Body (Recovery %, sleep vs usual, Strain,
  muscle readiness — from the phone's `BodyScoresStore`), the next days (`PlanStore` record), push-ups +10 (the phone counts
  the Watch's running total once, `PushUpStore.applyWatch`), today's Campus read (`CampusRecommend` + `CampusFacts`), Breathe
  (box breathing with haptics); "…" = check-in, evening, track an activity (only a Health workout — the phone asks what it
  was), Something hurts (area → stop prompt, sent to the phone), emergency card. The live workout follows the phone's W1–W12:
  reps and weight on the crown, timed sets run their clock, Undo 6 s, rest −15/+15, skip, pause, heart zone, summary.
  Complications: Today (+ done) and Push-ups — never body or health words (Lock Screen rule). Payload fields are optional so
  older phone builds still decode. It must keep compiling: Shared/Sources builds into it (wrap iPhone-only SwiftUI like
  `Menu` in `#if os(iOS)`).
- Don't hold TestFlight for `check.yml`'s "Watch app build" job (owner, 2026-12-02: "Fuck the watch build"): when the
  iPhone build, tests and UI tests are green and only the Watch job failed or was cancelled, dispatch anyway.

## Working rules
- Every milestone ships with real, reachable UI — no headless engine code, no
  placeholder or debug text.
- **Code goes to master** (owner, 2026-09-27; again 2026-11-17: "always put everything on
  main"): commit and push everything straight to `master`, even when the session was handed
  another branch — no feature branches, no PRs. `testflight.yml` also builds master by itself every day at
  06:00 UTC, and TestFlight installs the highest build number — so anything not on master
  gets replaced on the owner's phone by an older app the next morning.
- **Always build TestFlight** (owner, 2026-09-27): after every push that goes green in
  `check.yml`, dispatch `testflight.yml` on master and watch it to a real upload; then
  carry on without waiting.
- **One TestFlight build at a time, from one session** (owner, 2026-11-18; two sessions
  once dispatched the same build in the same second). Only the session whose commit is the
  **newest code commit** on master dispatches (`work-lock:` commits don't count). If the
  other session pushed code after yours, don't dispatch: its green run covers your commit
  too, and it builds. Right before dispatching, list `testflight.yml` runs and look at each
  run's commit (`head_sha`), not just its status: a run builds master as it was when it was
  created, never later pushes. Don't dispatch only if a run (queued, in progress or
  succeeded) already has the newest code commit. A run on an older commit doesn't count —
  dispatch anyway: `concurrency: testflight` queues yours behind it (a newer queued run
  replaces an older queued one), and the higher build number wins on the phone. A duplicate
  you started by mistake: cancel your own run, never the other session's.
- "UPLOAD SUCCEEDED" ≠ in TestFlight. Apple can process for an hour; check with
  `asc-inspect.yml` ("Recent uploads": PROCESSING / COMPLETE / FAILED) before diagnosing.
- CI is the only compiler for the app (~8 min per round), except the Foundation-only
  files `tools/engine-harness.sh` covers. So:
  - grep the real `Generated/*.swift` for exact names before using them;
  - pick the conservative pattern when unsure of Swift/SwiftData/concurrency behaviour;
  - any XCTestCase touching a `@MainActor` type must itself be `@MainActor` — grep every
    test file when adding one; a file absent from one failed build's errors isn't clean;
  - never compare `Optional<Enum>` to `.none` when the enum has a `none` case;
  - bound loops with `for _ in 0..<n`; a test step that hangs twice on the same commit is
    a bug in the diff, not flakiness;
  - "Unable to find a device" = runner image drift; pick a destination from the log.
- Read the real CI result (job/step status, failed-step log), never a summary.
- Don't re-add the "Simulator screenshots" step to `check.yml` (slow, flaky, gated nothing).
- Signing: TestFlight archives use MANUAL signing with profiles recreated each run by
  `tools/asc.mjs app-store-profiles`. If manual ever fails, switching back to automatic is OK.
- ASC credentials live in GitHub Actions secrets. Privacy labels have no API — the owner
  enters them in the ASC web UI.

## Content and animations
- Catalogue (2026-09-26): 869 base items expanding to 1,020 (`BASE_ITEMS` / `CATALOGUE`
  in `content/src/catalogue.js`), each with its own 3D rig pattern. Maths `content/src/rig3d.js`,
  drawing `rigDraw.js`, patterns `content/src/poses/*`, assignments `poseAssignments/*`.
  Swift ports `RigEngine.swift` / `RigShapes.swift` must stay line-for-line
  (`RigEngineTests` compare against golden samples from `build.mjs`).
- Review an animation (from `content/`): `KEYFRAMES=1 node --max-old-space-size=6000 tools/renderRig.mjs out.png slug`
  and look at the PNG; floor penetration: `node tools/whereLow.mjs slug`.
- Animation fixes ship without an app build: `content/dist/animations.json` is served by the
  backend and downloaded by the app at launch. New joints, a new poseModelVersion or new
  drawing kinds still need an app build.
- How the app shows a pattern (owner kept stills, 2026-11-13; research pass 2026-12-05): its stills cross-fade, the motion between
  them is never played. Library and "How to do it" name the position under the figure ("Start", "Middle", "End of the rep";
  none for cyclic movements) with step dots, and a tap steps to the next position and holds it 5 s (`RigPoseView(detailed:)`);
  the live workout's figure stays quiet. Reduce Motion: the stills side by side, nothing moves. Each pattern's `view` is
  chosen to show the main fault (side for depth, hinges, rows, presses, planks; front/three-quarter for knee tracking and
  lateral moves).
- Sport guides: `content/src/guides/*.js`; cite only from `sources.js` (each verified).

## Backend
- Live at `https://api.lejacob.dev/athleteos` (owner, 2026-12-03; `AppConfig.backendBaseURL`, `DeepLink.webBase`,
  `CoachDashboard.url`, backend `PUBLIC_BASE_URL`); `/fitness` stays an alias forever (older builds, links, QR codes, the App Store notification URL;
  the AASA lists both). Docker Compose on the owner's one server, shared with the Hunting Game backend (it owns "/" of
  api.lejacob.dev — never touch it); AthleteOS's paths come in through one Include line
  (`backend/deploy/apache/athleteos-locations.conf`). Redeploy = `docker compose up -d --build` in `backend/` **on that
  server** — cloud sessions can't reach it (port 22 closed); say so instead. Rebuild after a lost folder:
  `sudo sh backend/deploy/restore-on-server.sh` (looks only) then `… run` (keeps the DB volume, takes passwords/keys
  from the old container, dumps the DB first).
- **Signed Campus pack** (owner, 2026-12-09): `backend/src/routes/campus.js` signs the built pack's manifest
  (Ed25519, key `backend/secrets/campus-signing.pem` on the server, never in the repo; the app holds the public
  key in `CampusPackUpdater`). A Campus content change raises `content/src/campus/release.json` on build —
  commit it (a content test fails while stale); a downloaded pack is used only when its release is higher.
- Every page the API serves (coach dashboard `backend/web/dashboard`, parent page, consent, invite links, legal, support,
  QR login) is V9 (owner, 2026-12-08): light mist, glass cards, charcoal pill, the wordmark — shared shell `backend/src/lib/webPage.js`.
- Apache on that server: `systemctl restart apache2`, never reload/graceful. DB passwords
  in connection URLs: hex only. `ProxyPass` target must not end in `/` when the
  `<Location>` has none (see `backend/deploy/apache/`).

- **Google Health API for Fitbit / Pixel Watch** (owner, 2026-12-08: "add the API from Google and Garmin… a watch that
  is not from Apple or does not write to Apple Health"; picked: Google built now, Garmin stays on Apple Health): Fitbit and
  Pixel Watch don't write to Health, so Me → Apple Health has "Connect with Google" (`GoogleHealthSync`: system-browser
  sign-in, PKCE, three read-only scopes; refresh token in this phone's keychain only; the phone calls
  `health.googleapis.com/v4` itself — **never through our server**). `GoogleHealth` (Foundation, harness) turns its answers
  into the app's own things: workouts → `ExternalWorkoutStore` (one copy per session with Health's), main sleep →
  `MeasuredSleepStore.merge(google:)` (only mornings Health doesn't have), resting HR / HRV / breathing / temperature →
  `HeartStore.merge` as their own device. Read at most every 20 min on app open. Disconnect revokes at Google and forgets the
  readings. Hidden until the build has an iOS OAuth client (`GOOGLE_HEALTH_CLIENT_ID` in project.yml → Info.plist
  `GoogleHealthClientID`); every Google Health scope is restricted: Google's review (privacy policy section "Fitbit and Pixel
  Watch (Google)" with the Limited Use sentence) before more than 100 test users. **Garmin**: no API (data only reaches a
  server, and Garmin's program was paused) — Garmin Connect writes to Health; the same page shows the three taps to turn it on.
- Apple Health is otherwise the only wearable integration (owner, 2026-11-19: "remove the Suunto API… HealthKit becomes the
  single source of truth"; then "the same with the Google Fitbit side" — reversed for Google on 2026-12-08, see above). No brand APIs and no brand-specific code: the
  Suunto Cloud connection, `SuuntoLink`, Me → Suunto, Me → Fitbit Air and the "Google Health = Fitbit" rule were
  removed (migration `remove_suunto_link`). Apple Watch, Garmin, Suunto, Fitbit, Polar, Oura, WHOOP… all arrive through
  Health and are read the same way; `WearableBrand` only names a source in a sentence from its own name.
  Layers: `HealthKitManager` (+ `HealthKitInsights.swift`: daily statistics per `HealthMetric` — sums merged across
  sources by Health so steps aren't double-counted — newest sample, nights, workouts with routes, observer queries
  + background delivery, an anchored workout query) → `HealthDataRepository` (actor; in-memory snapshot, re-reads
  only parts HealthKit reported changed, shares overlapping refreshes) → `HealthInsightsViewModel` → views.
  Model + rules are Foundation-only and in the harness: `HealthMetric.swift` (17 metrics, summaries against the
  athlete's own usual, workout de-duplication across sources, nights, sleep rhythm) and `HealthWidgetRegistry.swift`
  (every widget kind; a widget exists only when its data is recent; derived ones — recovery word, sleep rhythm,
  wrist temperature difference — only when their inputs exist). Twin (in "How are you changing?"): `HealthInsightsSection` (first cards + "All
  your health insights") → `MoreHealthInsightsView` (sections, tiles, detail sheets, route maps). Me → Apple Health:
  `HealthConnectionView`. Never invent a value; demo data only under `-demoData` (`HealthDemo`). Screenshots:
  `-tab academy -sheet health|health2|healthAll`. Energy (kcal) and body weight stay low-key tiles, never goals.
- Health workouts are training (owner, 2026-11-20): a counting workout from Health (strength/cardio/sport ≥ 15 min,
  light ≥ 45, not during practice) is logged as a Session at once (`HealthWorkoutInbox`, never pushed to the server), so
  Home and the Workout tab show "Training done". Next app open (within 24 h) `WorkoutCheckSheet` asks: CR-10 effort, what
  it trained (regions or exact exercises), per-region effort when several, anything hurt. Effort sets each region's
  recovery for the gym planner (`WorkoutTagging`, `GymHistory.recoveryOverride`). Evidence: `docs/WORKOUT-CHECK-RESEARCH.md`.
  Answers feed the twin too: body map (`HealthWorkoutInbox.bodyMapSets`), "Ready for hard work again", weekly minutes × effort.
  Health's "Other" ("Workout") counts from 15 min only with a working heart rate (average ≥ 60% of max), else 45 min like a
  walk (owner, 2026-12-01: "counting a 15 minute walk as a workout is not really good"); the import covers today + 2 days (`importDays`). Me → Apple Health lists the
  last 3 days of Health workouts with where each stands (`HealthWorkoutInbox.status`: in your training / practice /
  under N min / removed / older) and "Count it" (`countAnyway`, logs it whatever its type or length; not for practice-time ones).
  **Health data, step 1** (owner, 2026-12-02: "do all of it", `docs/HEALTH-DATA-RESEARCH.md` A–C): every sport has its Health
  name (fencing, squash, cricket… never "Workout"); board/water sports are no leg load, ski/snowboard/skate smooth
  (`WeekBalance.legImpact`). Effort without a rating: the athlete's own Workout-app rating (`workoutEffortScore`, iOS 18,
  their answer — the check skips the effort question), else time in heart-rate zones from the workout's HR series
  (`WorkoutTagging.byMinute` / `zoneEffort`, Edwards, needs a series with no gap > 2 min), never below the average-HR
  effort (`measuredEffort`; `ExternalWorkout.effort(age:)`). One copy per session, from any source or the same one twice (owner, 2026-12-02: Health can write a
  workout twice; same id, > 50 % overlap or the same start and end — `HealthWorkouts.distinct`, applied when
  `ExternalWorkoutStore.recent` is saved; richest copy first). A Health workout that was a game (timed overlap, or a sport workout that day) goes to the game, never a
  workout (`HealthWorkoutInbox.gameWorkouts`: its minutes and effort feed the twin's weekly load; the athlete's own effort
  wins). One night definition everywhere (`healthNights(from:to:)`, longest sleep, naps never add); `TwinAnalysis` reads
  Health nights; Health and twin sleep cards show no population values (no "Teens need 8–10", no 8 h line, no WHO goal line). Effort zones use 208 − 0.7 × age (not an observed max: that could only lower efforts). Typed distances are stored with the answer for the twin's runs and rides (step 3). Not fixed on purpose: the Watch's older energy pre-fill (Watch on hold). New Health workouts
  import as they arrive (`ExternalWorkoutStore.changed`). **What did you do?** (owner: "apple shares you did a 30 min
  exercise… the app will ask you what did you do"): "Workout"/"Cardio"/"Cross training" ask Gym · Run · Bike ride · Swim ·
  Other cardio · Mobility; gym → muscles or exercises; run/ride/swim/walk/hike/row → "How far?" when the watch saved no
  distance (km, swims in m, with pace; skippable) instead of the muscle question. The session takes the named activity.
  **Was it practice?** (owner, 2026-12-02: "it could be that the workout was the team practice on that day so you should ask
  that"): a Health workout outside the practice window is asked "Was this your practice?" first (sport's words; one row per
  kind, "Yes · Dry land") when that day could have had practice — a schedule practice day, no schedule yet, or a sport
  workout — never on a game day, under 20 min, for walk/yoga/pilates/mobility, or when another watch workout already is that
  day's practice (`PracticeRoutine.mightBePractice`, harness). Yes → effort → hurt → it becomes that day's `PracticeLog`
  (keeps what was said, watch minutes, effort as rpe, the kind only when tapped, also `PracticeSchedule.setKind`), the day
  counts as practice, the workout is deleted as the sheet closes and never re-imported (`HealthWorkoutInbox.saveAsPractice`,
  `health.workoutPractice`). Never both a practice and a workout.
- "Your last 7 days" (owner, 2026-11-20): tapping the body on the twin stage opens `TwinWeekView` — the body figure
  lit by this week's training, the week's numbers floating around it (sleep → head, heart → chest, steps → legs,
  training → core), dashed lines to the body, tap a number for its 7-day chart, tap the body to turn it around. Rules in
  `TwinWeek.swift` (harness). Screenshot: `-tab academy -sheet week`. Muscles are coloured by how hard they worked
  (owner: "by colour"): `MuscleTraining.week` (sets × effort, light/solid/very hard) on `HeatScale` (one warm hue,
  rising lightness, never a rainbow). Tap a muscle for its week. Look rules: `docs/TWIN-WEEK-DESIGN.md`.
- Server jobs (root cron, scripts in `backend/deploy/`): parent emails every 10 min
  (`parent-emails.py`, host sendmail), nightly encrypted DB backup (`backup.sh`; Blomp via an
  rclone remote once configured), uptime + backup check every 5 min (`uptime.sh`). A weekly restore test (`restore-test.sh`, Sunday 04:45) loads the newest backup into a
  throwaway database; `.github/workflows/uptime.yml` checks the API and website from outside every 15 min. The API limits
  requests per client (`src/lib/rateLimit.js`, client = CF-Connecting-IP — `req.ip` is a Cloudflare edge). Their
  secrets and the alert address live in `/root/.config`, never in the repo.

## Developer portal (owner, 2026-12-03)
- `devportal/` on Render (`render.yaml`, free plan, password `DEVPORTAL_PASSWORD` set in Render only): ecosystem,
  sports, a workout matrix and a scenario lab that runs the app's real engine (`devportal/engine/Sources/aos-engine/main.swift`
  compiled with the app's sources). `tools/engine-sources.sh` holds the one list of Foundation-only engine files for both
  the portal and `tools/engine-harness.sh`: a new engine file goes there. A new `TrainingDay` input belongs in the lab too
  (`Scenario` in main.swift, the form in `devportal/public/app.js`).
- Everything is a top-down tree (owner, 2026-12-03: "more a fan of diagrams than text"; `devportal/public/tree.js`):
  the **Algorithmus-Baum** (inputs as editable cards on top → reasons, each wired to the input that causes it via
  `REASON` in app.js → decision → targets / avoided / gym advisor / conditioning → blocks with exercises; every change
  re-runs and colours what changed, what's new and what dropped, against the last run or a kept baseline), the
  **Ökosystem** tree (hover lights a node's whole path) and the **Sportarten** tree. A new reason code gets its
  input card and German label in `REASON`.

- **Simulation lab** (owner's spec, 2026-12-11): `aos-engine simulate` / `suite` (`devportal/engine/Sources/aos-engine/Simulation.swift`)
  runs fictional athletes day by day for weeks on the real engine (safety gate, week plan, taper, deload, pain return, progression);
  the app-only glue (`TodayEngine.trainingDay`, `.kit`, `GymHistoryBuilder`) is mirrored there — change one, change both.
  Athletes in `devportal/sim/make-scenarios.mjs` (writes `scenarios/`), CI `simulation.yml` fails on any safety violation.
  Twelve dimensions, never one score. Findings: `docs/ENGINE-AUDIT.md`, `docs/SIMULATION-BASELINE.md`.

## Cloud sessions (claude.ai/code)
- No `gh` CLI: use the GitHub MCP tools (e.g. dispatch `testflight.yml` via actions_run_trigger).
- Node 22 is available: `npm test` in `content/` and `backend/` runs locally.
