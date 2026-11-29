# Live workout screen: research and proposal ("too busy")

Scope: `app/Shared/Sources/LiveSessionView.swift` (1,476 lines), screenshot `shots10/all/iPhone109ProMax-workout-live.png`.
Research date 2026-11-29. Verified = I read it in the cited source. [unverified] = from a secondary source, a summary, or my own knowledge of the app that I could not confirm in a primary source this pass.

---

## 1. What the screen does today (audit)

Screenshot (World's Greatest Stretch, a bodyweight mobility item, 1 set of 5):

| Zone | Content | Tappable |
|---|---|---|
| Top bar | X, 0:05 timer, mic, list, "Close" | 4 |
| Progress | 9 segments | 0 |
| Header | "1 of 9 · Hip mobility", name, ⋯ menu (swap, skip, add, how-to, kg/lb) | 1 |
| Figure card | 3D figure + small muscle map + cue line with chevron (opens how-to) | 1 |
| Ember card | ring "Set 1/1", "1 set of 5 reps", "Then: Standing Hip Circles", (+ effort line when set) | 0 |
| Steppers | Reps − 5 +, Weight added − Bodyweight + | 4 |
| Up next | "Up next Standing Hip Circles · 1 set of 6 reps ›" (opens the list) | 1 |
| Footer | ‹ back, "Complete set", › forward | 3 |

**15 tap targets, about 9 text strings and 3 figures on one screen.** That's the "busy" the owner feels. Findings in the code:

1. **Two buttons close the workout, and they behave differently.** `topBar` (l. 234–280): the X discards when nothing is logged, otherwise opens "End this session?" (Finish and save / Discard / Keep training). The "Close/Finish" text button discards, or goes straight to the RPE sheet. Same job, two controls, different outcomes.
2. **"Next" appears three times.** The ember card says "Then: Standing Hip Circles" (`workDetailLine`, l. 507). The "Up next" row says it again with its dose (`nextRow`, l. 598). The 9 segments show position too. The rest card adds a fourth ("Next: set 3 of 4", `restNextLine`).
3. **The dose appears twice.** It's in the card ("1 set of 5 reps") and in the steppers (5, Bodyweight). On a 1-set item the ring "1/1" is a third copy.
4. **Weight is shown for things that never take weight.** `doseControls` (l. 577) always shows "Weight added" for `kind == "reps"`. The catalogue says `defaultDose.load` is `"bodyweight"` for 520 of 869 base items. Mobility, prep and cooldown never load.
5. **Timed items have no timer.** For `kind == "time"` (230 base items: holds, stretches, planks) the screen shows a "Seconds 30" stepper and "Complete set". The athlete counts the seconds themselves while the app shows a number they can't use. This is the biggest functional gap. Every guided app (NTC, Ladder, Fitness+, Apple Watch intervals) shows a countdown for timed work.
6. **Per-side items have no switch.** `perSide` is only written in the dose text ("each side"). There's no "switch sides" moment.
7. **Pain has no tap path.** The pain alert (l. 176–190, "Stop this exercise" / "Stop training now" for head) can only be reached by **voice** (`applyVoice` → `.pain`). With the mic off, the only route is the X. Nothing on screen says "something hurts". So the brief's "safety one tap away" isn't true today.
8. **Mic is a permanent top-bar control** for a feature most sets don't use. It also explains itself in a toast every time it's turned on.
9. **The muscle map in the figure card** (58 pt wide) is decoration mid-set. The athlete picked or was given the exercise already. It belongs in how-to (it's already there, l. 521).
10. **‹ / › arrows plus the list plus "Up next" row** are three ways to navigate. The arrows sit beside the primary button in the thumb zone, so a sweaty miss-tap jumps the exercise (and silently ends a rest, `jump` → `endRest`).
11. Good things to keep: `prefill()` already does "prefilled target, tap to confirm" (last time, ProgressionEngine step, sleep hold). Rest follows `restEndsAt` and survives a locked phone. A Live Activity exists. Haptics fire on log and on rest end. Rest end **never logs a set**. The idle timer is off. Voice is on-device only, and pain is parsed first.

---

## 2. Findings: how other apps do it

### Log-style apps (Strong, Hevy, JEFIT, Alpha Progression, Caliber)
- **Hevy**: each set row shows the *previous* performance. Tapping the row's checkmark completes the set and starts that exercise's own rest timer. Rest can be adjusted ±15 s or skipped, and turned off per exercise for supersets/circuits. A Live Activity shows rest, current exercise, the next set and last time's numbers, and **sets can be completed from the Live Activity** on a locked phone. Verified: [Hevy rest timer](https://www.hevyapp.com/features/workout-rest-timer/), [Hevy Live Activity help](https://help.hevyapp.com/hc/en-us/articles/35649846517399-How-to-Use-Hevy-s-Live-Activity-on-iOS-and-Android). A review says repeating a set takes one tap and changing values takes two [unverified, via search summary: [Android Authority review](https://cellphoneplans.androidauthority.com/CellPhones/Guides/hevy-app-review)].
- **Strong**: previous sets of the same exercise are shown in the workout, there's a mark-complete per set, and an auto rest countdown. A plate calculator sits behind the weight [App Store listing, [Strong](https://apps.apple.com/gb/app/id464254577); layout details unverified].
- **JEFIT** (2025 redesign): "the timer automatically switches to the rest timer after logging, and the interval and rest displays do not show at the same time". Time is adjusted on the timer panel itself [JEFIT blog, via search summary: [JEFIT](https://www.jefit.com/blog/upcoming-enhancements-revamped-workout-tab-and-improved-exercise-screens); unverified in-app].
- **Alpha Progression**: "before each set, the app shows the weight and reps to go for", based on past workouts and today's fatigue. Weight, reps and RIR are logged "in two taps" [App Store listing / company guide, [Alpha Progression](https://alphaprogression.com/en/blog/alpha-progression-guide); tap count contested by a Hevy comparison].
- **Caliber**: tap an exercise, enter data per set, tap Complete. The rest timer starts on a tap when a rest target exists [[Caliber user guide](https://caliberstrong.freshdesk.com/support/solutions/articles/48001257776-caliber-app-user-guide), via search summary].
- **Fitbod**: logging a set starts a countdown with a tone/vibration at the end. Changing the timer mid-workout affects only the current rest [Fitbod help, via search summary: [Fitbod help](https://help.fitbod.me/hc/en-us/articles/360006340194); page returned 403 to me].

**Pattern:** the plan's numbers are already filled in. **Confirming is one tap.** Editing is the exception. Previous/target values are visible but quieter than the value you're about to confirm. A separate UX teardown recommends that target, previous and confirmed values look visibly different, and that prefilled values stay unconfirmed until tapped [[screensdesign tracker examples](https://screensdesign.com/articles/workout-tracker-app-design-examples/)].

### Guided apps (Nike Training Club, Ladder, Future, Apple Fitness+, Peloton, Tonal, Gymshark)
- **Ladder**: coach video looping, a countdown timer on screen, a progress bar, and a **voiceover announcing the next move**. Rest is a countdown over the background video with the top progress bar. Watch: pause/skip/rewind [[Garage Gym Reviews](https://www.garagegymreviews.com/ladder-app-review), [Bustle](https://www.bustle.com/wellness/ladder-app-review), [screensdesign teardown](https://screensdesign.com/apps/ladder-strength-training-plans/?vs=133063); via search summaries].
- **Future**: rep-based sets have no time limit, and the athlete moves on manually. The Watch shows the current movement and the rest length and **vibrates to mark start/stop**. Weights are adjusted between sets [[Connect The Watts review](https://connectthewatts.com/2021/09/27/future-app-review), verified].
- **NTC**: "You tick when you're done and it moves to the next exercise." Pause/skip are available [Nike page testimonial, anecdotal; [App Store](https://apps.apple.com/app/301521403)].
- **Peloton IQ**: the rep count sits at the **bottom centre**. Suggested weights are **accepted with one tap or by saying "Accept"**. Weight changes go through a tracker at the bottom [[Peloton blog](https://www.onepeloton.com/blog/peloton-iq-strength-training-features), verified]. A reviewer found the counter "difficult to see… didn't notice it until 5 minutes in" [[TechRadar](https://techradar.com/features/pelotons-ai-rep-tracking-feature-feels-like-a-personal-trainer-is-pushing-me-all-the-way), via search summary]. Lesson: an important number placed small at the bottom gets missed.
- **Tonal**: the rep counter sits beside the weight. A set ends by itself when the rep goal is hit. Releasing early after 50% of the reps asks "next move?". Form feedback and PRs are recapped **at the end of each set**, not during it [[Tonal knowledge base](https://knowledge.tonal.com/s/article/In-Workout-Controls), via search summary].
- **Apple Watch custom workouts**: work/recovery intervals by time, distance or open, with repeats and an "Up Next" view showing what's left and what's next [[Apple Support](https://support.apple.com/guide/watch/apd66fcd5c5c/watchos), verified]. Whether it auto-advances is unverified, though in practice timed intervals do.
- **WHOOP Strength Trainer**: about muscular load. It positions itself as "not a full training log". Logging is during or after the session [[WHOOP](https://whoop.com/thelocker/introducing-strength-trainer-a-new-way-to-quantify-the-impact-of-your-strength-training)]. Not a useful in-workout UI reference.
- **Gymshark Training**: prescribed workouts recommend rep or time targets, and the rest timer is a tap [[Gymshark support](https://support.gymshark.com/sv/article/the-gymshark-training-app); layout unverified].

**Pattern:** guided apps show **one thing**: the move (video/figure), one big number (time left or reps), and one control. Cues come by audio or before the set. Feedback and PRs come **between sets**.

### Rest-timer patterns ([screensdesign, 10 apps](https://screensdesign.com/articles/workout-app-rest-timer-controls-ux/))
- −15/+15 around Skip, so the change is visible before tapping. The next exercise/set stays visible during rest. Pause and skip are separate controls. A close icon never secretly skips. "Finishing the workout needs its own label." **"Timer completion should never log a set by accident."** One-off changes don't rewrite the default.

### Glanceability and touch, mid-exercise
- **Apple HIG, Workouts**: "Avoid distracting people from a workout with information that's not relevant." "When a session requires movement, use large font sizes, high-contrast colors, and arrange text so that the most important information is easy to read." "Provide workout controls that are easy to find and tap." "Provide a summary at the end of a session." Verified: [HIG Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts).
- **Apple HIG, Accessibility**: 44×44 pt is the default control size, 28×28 pt the minimum. About 12 pt of padding around bezelled controls, about 24 pt around unbezelled ones [[HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), verified]. The ‹ › arrows sit 12 pt from the primary button; that's the minimum.
- **Motion hurts accuracy**: while walking, only 14×14 mm buttons kept error rates low, and 8 mm still produced many errors (Conradi et al. 2015). Making targets 20% bigger helps significantly, and 40% almost cancels the walking penalty [[Schildbach & Rukzio, MobileHCI 2010](https://www.uni-ulm.de/fileadmin/website_uni_ulm/iui.inst.100/institut/Papers/Prof_Rukzio/2010/SchildbachMobileHCI2010.pdf)]. Evidence is from walking, not gym work. Breathless, shaky, sweaty or chalked hands between sets are a reasonable extrapolation, not a measured result.
- **Thumb zone**: 49% of people use a one-handed grip, more when hurried or distracted [[Hoober, UXmatters 2013](https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php)]. Mid-workout, the other hand often holds a dumbbell or bottle, so the primary action belongs at the bottom centre, big. Destructive or rare actions go top corners.
- **Progressive disclosure** (NN/g): defer rarely used features to a secondary screen, and keep it to about two layers [[NN/g](https://nngroup.com/articles/progressive-disclosure/), via summary]. **Hick's law**: decision time grows with the number of choices. 15 targets mid-set is a lot when the athlete needs exactly one ("done").

---

## 3. Design rules for the live workout (W1–W12)

- **W1 One hero per state.** Each state has one big thing. Working: the dose (reps × weight, or the countdown). Rest: the rest countdown. Done: the check. Everything else is quieter or behind a tap.
- **W2 One primary action, bottom centre, ≥ 56 pt tall, full width.** Working = "Done" (log), Rest = "Skip rest", Timed = "Start". No other control within 24 pt of it.
- **W3 The target is the default; confirm is one tap.** Show the plan's/prefill values as the hero. Editing happens by tapping the value (sheet or inline steppers), never as permanent steppers. Last time / target note is one quiet line.
- **W4 Show only what this exercise type can change.** Weight only when the item can be loaded (load ≠ bodyweight, or it's already been logged with weight, or the athlete adds it). Sets ring only when sets > 1. Steppers for seconds/metres/contacts only on edit.
- **W5 Time-based work runs a timer.** Timed holds and stretches get a "Start" → countdown → automatic end. Per-side items get "Switch sides" in between. The athlete chose to start it, so ending it can log the set (with Undo). A **rest** ending never logs anything.
- **W6 Say "next" once.** In work state, one quiet line inside the hero card ("Then: rest 90 s" / "Then: Hip Circles"). In rest state, the next set/exercise is the subtitle. No separate "Up next" row.
- **W7 One way out, labelled.** One X, top left, opens one sheet: Finish and save / Something hurts / Discard / Keep going. No second Close/Finish button. Auto-discard only when nothing is logged (HIG: discard very brief sessions).
- **W8 Navigation is rare: put it in the list.** Remove ‹ ›. Jumping goes through the exercise list (the progress bar opens it) and the ⋯ menu (Skip). Swipe on the figure can stay as a power-user gesture, never in the thumb zone.
- **W9 How-to is one tap on the figure, never on screen.** The figure stays big (it's the coach). One cue line can stay. The muscle map, all cues and mistakes go to the how-to sheet.
- **W10 Feedback between sets, not during.** Best/PR notes, "last time" and effort words show in the rest state or at the end (Tonal pattern), not crowding the work state.
- **W11 Safety is one tap and never hidden.** A visible "Something hurts" (quiet text, 44 pt tall) in both work and rest states, plus first in the X sheet, plus voice. It opens the same alert path with an area picker. Head → stop now. It never sits inside the ⋯ menu only.
- **W12 Optional features don't own chrome.** The voice mic moves into the ⋯ menu as "Talk to AthleteOS". While listening, a small waveform pill shows in the top bar and tapping it stops listening. Units (kg/lb) stay in ⋯.

---

## 4. Proposal: the screen, per state

### Always (chrome)
```
[X]   12:40                       [⋯]
▬▬▬▬▬▬▬▬ (segments: tap → "This workout" list)
```
- X = the one exit (W7). Timer stays (it's useful, and it shows the session is live, HIG).
- ⋯ = Swap, Skip, Add an exercise, How to do it, Talk to AthleteOS (mic), Weights in kg/lb.
- When the mic is on: a small "Listening" waveform pill replaces nothing, sitting next to the timer. Tap = stop.
- Removed from chrome: mic button, list button, "Close/Finish" text.

### Working set: weighted (barbell, dumbbell, kettlebell, machine, med ball…)
```
Main strength                  ← eyebrow: block title or "3 of 8"
Back Squat                      ← 30 pt bold name
┌───────────────────────────────┐
│   [ 3D figure, big ]          │  tap → how-to
│   Brace, sit between heels ›  │
└───────────────────────────────┘
┌ ember AuraCard ───────────────┐
│ ◯2/4   8 reps · 60 kg         │  ← hero values, BigFigure, tap = edit
│        Stop with 2 reps left  │  ← effort (or last time) — one line
│        Then: rest 2 min       │
└───────────────────────────────┘
        Something hurts?          ← quiet secondary text, 44 pt
[          Done  ✓            ]   ← full-width primary
```
- Tap "8 reps · 60 kg" → inline expansion (or a `.height` sheet) with the two existing `DoseStepper`s and a Done. It closes on log. Voice "heavier/lighter" keeps working.
- Ring only when sets > 1.

### Working set: bodyweight reps (520 base items, all mobility/prep/cooldown "reps" items)
Same as weighted, but the hero is **"5 reps"** (+ "each side" when perSide). **No weight.** Under the edit expansion, "Add weight" is a small link that reveals the weight stepper. Use it for weighted pull-ups etc. Show the weight row when the item was logged with weight before (`lastWeight > 0`) or `dose.load` isn't bodyweight/nil.
- One set only (e.g. World's Greatest Stretch 1×5): no ring. The hero reads "5 reps each side", the line reads "Then: Standing Hip Circles".

### Working set: timed / holds / mobility stretches (230 base items)
```
┌ ember card ───────────────────┐
│        0:30                   │  ← BigFigure; becomes a countdown ring
│   Set 1 of 2 · each side      │
└───────────────────────────────┘
[          Start              ]
```
- Start → the ring counts down (follow a `holdEndsAt` Date, like rest), the footer button becomes "Stop early" (secondary), and the haptic fires at 3-2-1.
- perSide: at 0 → "Switch sides" (5 s lead-in, haptic) → second side → done.
- At 0: logs the set with the planned seconds (or the elapsed seconds if stopped early), then a 3 s "Logged · Undo" pill, then rest/next as now (W5).
- Editing seconds: tap the big number before starting.

### Distance / contacts (sprints, jumps: 95 base items)
Hero "4 × 20 m" or "3 × 6 jumps". Done logs it. Edit by tap. No timer unless the item has seconds.

### Conditioning intervals (ConditioningEngine: work/rest reps, `restSec == 0` today)
Run them as a **continuous interval player**, not set-by-set logging:
- The hero is one countdown with the phase as the word: "Work · 0:40" (ember) → "Easy · 0:20" (body blue) → auto-advance. Show "Round 3 of 8" under it, with haptic + optional tone at each change.
- Primary = Pause/Resume. "End intervals" in ⋯. Log the rounds done at the end (they're time, not reps).
- Auto-advance is correct here (Apple Watch custom workouts, Ladder, JEFIT interval→rest). It stays wrong for rep sets (Future/NTC: the athlete taps when done).
- If this is too big for one pass, phase 1 = treat intervals as timed sets (Start/countdown) with the rest counting automatically.

### Rest state
```
┌ body-blue card ───────────────┐
│ ◯ 1:24        Next: set 3 of 4│
│               8 reps · 60 kg  │  ← the next set's values (Hevy LA pattern)
│   −15   +15                   │
└───────────────────────────────┘
  New best: 62.5 kg 🏆  (if just set)   ← W10 feedback lives here
        Something hurts?
[        Skip rest            ]
```
- Drop "Breathe. Shake it out." (it shows every set; after the third time it's noise) or show it only on the first rest.
- Add −15 next to +15 (Hevy, Zing, Boostcamp).
- Keep: no auto-log at the end, warning haptic, `RestAlarm` notification when locked, and the Live Activity.
- Allow editing the next set's values during rest (tap "8 reps · 60 kg"). This is the moment athletes actually change weight.
- Later idea: a Live Activity button "Set done" (Hevy does this) — App Intent in the widget extension.

### All done
Keep the green card. Primary "Finish workout". Fine as is.

### Safety (one tap, W11)
- Add `@State painPicker: Bool`. The "Something hurts?" text button (work + rest) opens a short sheet: "Where?" with `PainArea.allCases` as big rows, **Head first** → sets `painHeard = area` → the **existing** alert ("Stop this exercise" / "Stop training now"), `recordPain()`, `skipCurrent()`. No new rules, one entry point more.
- The same row is first in the X sheet: "Something hurts – stop".
- Voice keeps `.pain` → the same alert.
- Colour: `AppTheme.secondaryText` for the link (calm). The alert keeps `AppTheme.danger`/destructive. Real red only for the warning itself (CLAUDE.md V5/V8 rule).

### Tap targets after the change
Work state: X, timer (none), ⋯, segments, figure, hero value, Something hurts, Done = **7 targets (from 15)**, with one obvious action.

---

## 5. Exact removals and merges in LiveSessionView.swift

1. **Delete the "Close/Finish" text button** in `topBar` (l. 265–270). The X keeps the logic: nothing logged → discard; else `showingEndOptions`. Add "Something hurts" as the first action of that dialog (l. 223–227).
2. **Move the mic out of `topBar`** (l. 252–261) into `exerciseMenu` as "Talk to AthleteOS" / "Stop listening". Show a small listening pill in the top bar only while `voice.isListening` (tap = `voice.toggle()`).
3. **Delete the list button** in `topBar` (l. 263). Make `segments` a Button → `showingList = true` (44 pt tall hit area around the 5 pt bars, `.contentShape(Rectangle())`).
4. **Delete `nextRow`** (l. 598–621) and its call in `body`. Keep `workDetailLine` ("Then: …") as the single "next" in work state, and `restNextLine` in rest.
5. **Delete ‹ › in `bottomBar`** (l. 731–733, 744–746). The primary button goes full width. Jumping stays in the list sheet; skip stays in ⋯.
6. **Remove the muscle map from `figurePanel`** (l. 404–409). It stays in `howToSheet`.
7. **Stop showing `doseControls` permanently** (body l. 127–129). Render the values inside `workCard` as the hero text (e.g. "8 reps · 60 kg", "5 reps each side", "0:30"). Tapping it toggles `@State editingDose` → shows `doseControls(current)` under the card. Close it on `logSet`/`jump`.
8. **Hide weight for unloaded items**: in `doseControls` `case "reps"`, show the weight stepper only if `canLoad` = `current.dose.load` is not nil/"bodyweight"/"bodyweight, coached" **or** `weightKg > 0` (prefill found a last weight), else show "Add weight" as a link that sets `showWeight = true`.
9. **Ring only when `dose.sets > 1`** in `workCard`. On a single set, the hero text takes the full width.
10. **Merge the dose line and the values.** `DoseFormatter.text(current.dose)` ("1 set of 5 reps") goes away from the work card. Show the set position in the ring and the per-set values in the hero.
11. **Header note** (`bestNote` / `targetNote` / `lastTimeNote`, l. 330–342): keep **one** quiet line. Move `bestNote` to the rest card (W10). The effort line (`current.effort`) and the target note compete. Prefer effort in the card and drop the header note when an effort exists, or put target/last time into the edit expansion.
12. **Timed sets**: new `holdEndsAt`/`holdRemaining` state mirroring `restEndsAt`. `bottomBar` shows Start / Stop early for `kind == "time"`. At 0 → `logSet(current)` with `seconds` = planned (or elapsed if stopped early) → Undo pill (re-use the `voiceNote` overlay). Add a perSide switch phase.
13. **Rest card**: add −15 (floor at 0 → `endRest`). Drop "Breathe. Shake it out." after the first rest. Show the next set's values under `restNextLine`.
14. **Pain tap path**: new `painPicker` sheet (PainArea rows) feeding the existing `painHeard` alert. "Something hurts?" text button above the primary button in work and rest states, plus in the X dialog.
15. Keep as is: `prefill()`, `startRest`/`endRest` timing, `RestAlarm`, Live Activity, haptics, the all-done card, `ExercisePickerSheet`, `RPEPromptView`, `WorkoutVoiceCommand` rules.

Watch note: `Menu` is already `#if os(iOS)`. The mic-in-menu change must stay inside that block (CLAUDE.md: Watch keeps compiling).

---

## 6. Suggested order (smallest risk first)

1. Removals 1–6 + 9 (pure deletions/moves: biggest calm-down for little risk).
2. Pain tap path (14), so safety is right before anything else moves.
3. Hero values + tap-to-edit + hide weight (7, 8, 10, 11).
4. Timed sets with countdown and switch sides (12).
5. Rest card polish (13). Then the interval player and the Live Activity "Set done".
