# Check-ins that are easy to answer: research and proposal

Research for AthleteOS, 2026-11-28. Read-only pass; no repo files changed. Companion to `docs/CHECKIN-RESEARCH.md`, which covers *what* to ask. This pass covers *how* answering feels: taps, screens, defaults, surfaces and timing. Where this proposal touches an owner rule in CLAUDE.md, it is marked **[owner]** and left as a question, not changed.

## Bottom line

1. **The cheapest gain is reach, not fewer questions.** On a usual day the check-in is already one tap (`QuickCheckIn`). But that tap only exists inside the app, on Home. Two changes make it reachable from where the athlete already is:
   - an **actionable morning notification** ("Usual day" / "Something's different");
   - a **Home Screen widget button**, backed by the same `AppIntent`.

   Apple designed actionable notifications for exactly this: answering "without launching the corresponding app". The single-tap, glance-and-answer pattern (μEMA) roughly doubled response rates against a full phone survey, even at 8× more prompts.
2. **An unusual day should ask only what is different.** Today, "Something's different" restarts the whole 8–10-page flow. Proposed instead:
   - one screen that asks pain explicitly (safety, never assumed);
   - then "What's different?" as a few chips;
   - then one auto-advancing page for each chip tapped.

   About 4–6 taps instead of about 10. Items not tapped are saved as *assumed usual* and marked per item, the same idea as `OneTapCheckIns`, so the readiness spread and the twin leave them out.
3. **Show yesterday as a marker, don't pick it.** The summary page preselects soreness, mood and sleep quality "like yesterday". Panel-survey research on "dependent interviewing" (preloading the last answer) finds two things:
   - it cuts spurious change but creates **spurious stability**;
   - respondents **confirm wrong preloads**.

   The app already has the right pattern in `EffortScale`, where the watch's estimate is a dot and nothing is picked. Use it for every "usual" or "yesterday" hint. (Sleep quality "like yesterday" is an owner rule. **[owner]**)
4. **Scales should look like scales.** `ChoiceGrid` lays four ordered options out 2×2 (`GridItem(.adaptive(minimum: 140))`), so "Poor · Okay / Good · Great" reads as two rows, not one line. Use one full-width column of four rows, low on the screen in thumb reach, with the same "good for training" end every time. Today soreness and mood list the good answer first, while sleep and energy list it last. Keep words. No sliders: they cause more break-offs and slower answers. No emoji-only faces: emoji anchors were less reliable than word anchors in one school-age study.
5. **The evening stays in the app, with a shorter tail.** Its answers need numbers (effort 0–10), or are body words that must not appear on the Lock Screen. The gains come from:
   - merging "What went well?" and "What should improve?" into one optional page;
   - opening the deep link straight on the first question.
6. **Privacy holds everywhere.** Notification and Lock Screen text stays free of body, health and mood words (CLAUDE.md; Apple HIG agrees). "Usual day" is neutral, and its meaning is taught in the app. The action needs the phone unlocked, because the check-in is sealed data and a friend shouldn't be able to answer it for the athlete. Mood is never written to Apple Health's State of Mind.

---

## 1. What exists (confirmed in code)

| Piece | Where | How it feels today |
|---|---|---|
| Home "now" slot | `HomeView.swift:1152` `decidedHero` / `fullCheckInHero` | When `QuickCheckIn.isOffered`: "Already planned for you", the plan, **"Feeling normal, no pain"** (1 tap) and "Something's different". Otherwise "How do you feel? 30 sec" → sheet |
| One-tap save | `CheckInCard.swift:633` `QuickCheckIn.save` | Saves the 14-day median, watch sleep hours, `IllnessStore.set(.no)` and the one-tap mark. **The label says nothing about illness**, but "not ill" is saved |
| Summary page | `CheckInCard.swift:404` `summaryPage` | Shown whenever a watch filled sleep, or an earlier check-in exists, so almost every day after the first. Context follow-ups, then 6–7 chip rows on one long scrolling page (sleep, quality, energy or list rows, soreness, pain, ill, mood, what's on today + practice intensity), then Confirm, then "Edit step by step". Progress bar at 0 |
| Step-by-step | `CheckInCard.swift:93` `steps` | ≤2 context pages, "What's on today?" (multi-select + Next), sleep hours, quality, energy, soreness, pain (→ where + how much), ill, mood, then the result page and Done. Auto-advance 220 ms after a tap |
| Prefill | `CheckInCard.swift:356` `loadHealth` | Sleep hours from Health (a measured fact, labelled). Sleep quality, soreness and mood **preselected from the last answered check-in** ("like yesterday — tap to change"). Energy preselected "good" from the heart only under the T12 rules. **Line 374 still derives sleep quality from hours** when there is no earlier check-in, which conflicts with CLAUDE.md "sleep quality starts 'like yesterday', not from hours" |
| Options | `DailyLoop.swift:150` `CheckInOptions` | 4 words each (sleep hours 6). The good end is last for sleep and energy, **first** for soreness and mood |
| Layout | `DesignSystem.swift:755` `ChoiceGrid` | Adaptive 2-column grid, 56 pt rows, `.isSelected` trait. Good targets; poor scale reading |
| Evening | `MindsetViews.swift:184` `ReflectionSheet.steps` | Game played → rating → effort; practice → effort + minutes; hardness (only when unknown); body; pain (where/how much); went well; needs work; Sunday next week. Auto-advance; "Skip today" on the first page; Campus review at the end |
| Reminders | `ReminderScheduler.swift` | Local notifications. Morning at a fixed time (weekends +75 min), body "30 seconds: how did you sleep?…". Evening ≈1 h after practice ("Tomorrow: <plan>…"). **No `categoryIdentifier`, no actions**: every reminder means open app, then find the card |
| Widgets | `StudentAthleteWidgetBundle.swift` `MorningCardWidget` | Rectangular, inline and small widgets with `widgetURL` → `athleteos://checkin`. Not interactive. Deployment target iOS 17.0, so `Button(intent:)` is available |
| App Intents | `StudentAthlete/Sources/AppShortcuts.swift` | `CheckInIntent` and `ReflectionIntent` only open the app (`openAppWhenRun`). `TodaysPlanIntent` answers in Siri without opening |

**Current cost, measured from the code (taps; time estimated, not measured):**
- Usual day via Home: open app, then 1 tap. About 5–8 s.
- Summary day, no watch: sleep hours, energy, pain, ill, Confirm, Done = **6 taps plus scrolling** a long page. About 20–30 s.
- Step-by-step: 9–11 taps (+2–3 for pain detail). About 30–45 s.
- Evening, practice day: practice, effort, Next, body, went-well (+Next), needs-work (+Next), Done. About 8–9 taps, 30–60 s.

---

## 2. Findings

### A. Burden and completion (EMA, youth, athletes)

- **Prompts a day matter more than study length.**
  - Youth mobile-EMA compliance averages 78%.
  - Non-clinical youth answered 91.7% at 2–3 prompts a day, against 74–75% at 4–6 a day.
  - Study length didn't moderate compliance. Age and gender didn't either.
  - The review could not test item count or effort per prompt, because studies didn't report it.
  (Wen et al. 2017, *JMIR*, full text.) So: two touchpoints a day (morning, evening) stays right. Never add a third daily prompt for the check-in.
- **Glance-and-tap answers get answered.**
  - Microinteraction EMA (one question, answerable "with a quick glance and a tap") had significantly higher compliance and first-prompt response than phone EMA, despite 8× more interruptions, and felt less distracting (Intille et al. 2016, UbiComp, abstract).
  - In a later validity pilot, answers took **5.4 s** on average and were not careless taps (2021 pilot, abstract).
  - Caveat: the 2016 comparison mixes "one question" with "smartwatch"; a 2017 follow-up asks which one caused the gain (not read).
  - Design reading: a one-tap answer from the notification is the phone version of this.
- **Phone state predicts answering.** In the TIME study (young adults, 12 months, 77% completion), the screen being on when the prompt arrived sharply raised the odds of answering. Compliance fell over the year (JMIR mHealth 2025, search summary). So: ask when the phone is already in hand, which means right after waking, after the alarm. Make the answer reachable from the notification itself.
- **Athletes say "the more clicks, the less compliant".** They copy answers "day after day", shade the truth, and do better when they see their answers used (Saw, Main & Gastin 2015; already in `CHECKIN-RESEARCH.md`). That argues for fewer taps, for not making yesterday the easy answer, and for keeping `TwinPulse` feedback.
- **One question per page vs one page.**
  - Item-by-item layouts reduce straightlining (same answer down a column) compared with grids.
  - A 2023 study (n = 4,644; Vehovar, Couper, Čehovin) recommends item-by-item over grids on phones and PCs.
  - Grids *feel* faster and are sometimes completed faster (search summaries; Mavletova, Couper & Lebedev 2017 appendix only).
  - Today's summary page is a grid in effect (many chip rows, most preselected): the format most prone to straightlining.
  - Reading: **one question per screen with auto-advance for the items that are actually asked.** A summary is fine only for *reviewing*, not as the main input.
- **Auto-advance.** No primary study was found on its effect on accuracy (unverified). It is standard in fast mobile surveys and already used here. Keep it at 200–250 ms with visible selection, and always offer Back.
- **Progress indicators.** Not researched further here. The literature is mixed (they can slow people when progress looks slow; not verified in this pass). With 1–4 screens a progress bar adds little. Show "1 of 3" only when there are 3 or more pages.
- **Defaults and prefill.**
  - Defaults bias answers measurably (2019 online experiment, n = 864, search summary).
  - Slider start positions act as anchors (ISR Michigan, four experiments, n = 3,744, title and summary only).
  - Panel surveys that preload the last answer ("dependent interviewing") reduce spurious change but can **increase spurious stability**. Respondents **confirmed a wrong welfare preload** in large numbers (Eggs & Jäckle 2015, *Survey Research Methods*; Jäckle & Eckman 2016 working paper; search summaries, full texts blocked).
  - The best-performing wording was "reminding respondents of their previous answer and then asking 'Is that still the case?'" (*JSSAM* 2020, search summary, authors not confirmed).
  - Reading: show "last time: Mild" as a reminder, **unselected**, and let one tap confirm it. The athlete still makes the choice, but doesn't have to recall.
- **Streaks.** Broken streaks reduce later engagement (Silverman & Barasch, *JCR*; INSEAD summary). Users of fitness apps describe missed targets and lost streaks with avoidance and guilt (UCL/Loughborough 2025, *Br J Health Psychol*, 59k posts, news summary). Reading: the check-in never shows a streak, a missed-day count or a "you missed yesterday". This is consistent with CLAUDE.md: one streak, Me only, rest never breaks it.

### B. How leading apps make daily logging fast

| App | Pattern | What to take |
|---|---|---|
| **Daylio** | "Two taps": a 5-step mood scale (rad → awful, faces plus words), then activity icons, note optional (daylio.net, App Store, reviews) | Lead with the one item that varies most; everything else optional |
| **Apple State of Mind** (iOS 17 Health, watchOS 10 Mindfulness) | One valence control from Very Unpleasant to Very Pleasant, colour-coded, then optional label words and "what's affecting you" (MacRumors; WWDC24 *Explore wellbeing APIs*: valence −1…1, labels, associations) | Step 1 is a single control; detail is optional and comes after. **Don't** copy the continuous slider (see D) and **don't** write mood to `HKStateOfMind`: it would leave the sealed area and become readable by every app the athlete has authorised |
| **WHOOP Journal** | Prompt each morning *after sleep is processed*. Yes/no toggles for chosen behaviours; insights need ≥5 yes and ≥5 no in 90 days (whoop.com Locker) | Prompt when the data is ready (after the watch's night lands). Binary answers are fastest. Minimum counts before insights (the app's twin already works this way) |
| **Oura** | Suggests tags at the first morning sync only when the Sleep Score is unusually high or low (Oura support) | **Ask only when something is unusual.** This is the "decided before you look" idea, already here |
| **Bevel** | Journal custom tags are yes/no. Users ask for an *interactive widget* to fill the day's journal without opening the app (feedback board, "planned") | Users of this category want widget logging |
| **Athlytic** | A Bevel user says they skip its journal because it "takes too much mental effort to remember" (secondhand) | The reminder and the reach matter as much as the form |
| **Bearable** | 1–10 mood and energy, calibrated to your own baseline. Factors are tap-to-toggle; up to 4 blocks a day (bearable.app support) | Toggle factors = the "What's different?" chip idea |
| **Teamworks AMS (Smartabase), Catapult AMS, TeamBuildr** | Sliders, drop-downs and body diagrams; "once per day… as early as you can after waking". One AIS form has just two sliders, Recovered and Stressed. TeamBuildr logs pain location, severity and status (vendor and AIS help pages) | Pro systems converge on: once a day, right after waking, a body map for pain. Two-item forms exist in elite practice |

Finch and Welltory: not found or not verified in this pass.

### C. iOS surfaces

| Surface | Can it take an answer? | Notes for AthleteOS |
|---|---|---|
| **Actionable notification** (`UNNotificationCategory` + `UNNotificationAction`) | **Yes.** "Respond to a delivered notification without launching the corresponding app… the app processes the action in the background." `.authenticationRequired` means unlocked only; `.foreground` opens the app (Apple docs, read) | Apple warns that actions can arrive while the phone is locked, when `FileProtectionType.complete` files are unavailable: "save changes temporarily and integrate them later." SwiftData and sealed `safety.` data → write to a small pending queue, or use `.foreground`. Actions show on long-press or expand. Text input exists (`UNTextInputNotificationAction`) but isn't for this |
| **Interactive widget** (iOS 17 `Button(intent:)`, `Toggle`) | Yes: only Button and Toggle with App Intents (WWDC23 *Bring widgets to life*) | Home Screen is behind unlock, so it is the safest widget answer surface. Whether accessory (Lock Screen) widgets run intents while locked is **not verified**. App Intents have an `authenticationPolicy` (`alwaysAllowed` / `requiresAuthentication` / `requiresLocalDeviceAuthentication`), but its availability by iOS version is not verified, so check before relying on it |
| **Lock Screen widget** (`MorningCardWidget`) | Read-only today, deep link | Keep it as a door (`athleteos://checkin`). For privacy, add the Data Protection capability to the widget extension, so content is hidden while locked after restart. `privacySensitive()` alone was unreliable in forum reports (Apple Platform Security guide; dev forums) |
| **Control Center / Lock Screen controls / Action button** (iOS 18 `ControlWidgetButton`) | A button runs an AppIntent or OpenIntent (WWDC24, Apple docs) | Needs `if #available(iOS 18)` (target is 17). Fits "Check in" as an **OpenIntent** (one press → app on the first question). Forum reports of `perform` not running: test on device |
| **Siri / Shortcuts** | `CheckInIntent` opens the app | A spoken "usual day" intent is possible, but Siri speaks the answer back aloud, and a parameterised spoken check-in is slower than a tap. Low priority |
| **Live Activities** | Buttons in the expanded and Lock Screen presentation | Wrong tool: a check-in is a moment, not an ongoing activity |
| **StandBy** | Shows widgets | Interactivity in StandBy not verified. Nothing extra to build |
| **Apple Watch** | Fastest μEMA surface | On hold (CLAUDE.md). Note for later only |

**Privacy (CLAUDE.md + HIG).** Apple HIG: "Avoid including sensitive, personal, or confidential information in a notification." Always On guidance says to redact health data. So:
- Titles, bodies and **action titles** never contain body, health or mood words.
- "Usual day" and "Something's different" are fine.
- "No pain", "Tired" and "Sore" are not.

### D. Scale design for speed and accuracy (teens)

- **Words on every point.** Children matched objective judgments better with word anchors than numbers (Mellor & Moore 2014; in `CHECKIN-RESEARCH.md`). A grade 3–5 study found word anchors more reliable and valid than emoji anchors; with emoji, children used the top categories more. Adult UX studies show no advantage for faces (search summaries). → Words lead. A small glyph may decorate, never replace.
- **No sliders.**
  - Sliders produced more break-offs (OR 6.9) and longer response times, worst in less-educated respondents (Funke, Reips & Thomas 2011).
  - Visual analogue scales had more missing data and took longer, with no distribution gain (Couper et al. 2006).
  - A 2021 MeasuringU study: slower, with no clear data-quality gain.
  - Funke 2016: "avoid slider scales".
  - Apple's continuous valence control is the one place a slider is tempting. Don't.
- **Four options in one line of thought.** Keep 4 words (storage stays 1–5, per the research doc), laid out as **one column of four full-width rows**:
  - Hoober 2013: 49% of touches were one-handed. The lower-middle of the screen is the easy thumb zone.
  - Orientation itself didn't change data quality (Funke 2011).
  - Put the options near the bottom, keep the question at the top, and put the *same* end (best for training) at the same place for every item, with the order in words matching.
- **Targets and feedback.**
  - Rows ≥ 56 pt (HIG minimum 44 pt; today's 56 is good).
  - `.sensoryFeedback(.selection)` on each tap; `.success` on save (exists).
  - The selected state must show by more than colour: a checkmark plus a fill.
- **Accessibility.**
  - Each option's VoiceOver label reads "Energy, Good, 3 of 4", with the `.isSelected` trait (exists).
  - At accessibility Dynamic Type sizes the column simply grows, which a 2×2 grid handles worse (it wraps words).
  - Auto-advance must not fire under VoiceOver until the user moves on: announce "Saved, next question" and move focus to the new heading.
  - Respect Reduce Motion (cross-fade instead of slide).

### E. Timing

- **Morning: right after waking, when the phone is already in hand.**
  - Keep the athlete-set time; the weekend delay exists.
  - Add "after my first alarm" as wording in settings only. iOS doesn't expose the alarm, so the athlete still sets the time.
  - With a watch, an option worth testing: fire at the set time but **not before the night has synced** (WHOOP pattern). Unverified whether background delivery of sleep is reliable enough. Fallback: the fixed time.
- **Evening:** ≈1 h after practice ends exists and matches session-RPE timing (Foster/Uchida, in the research doc).
- **One reminder per touchpoint, never a second nag.**
  - A missed morning check-in stays on Home until noon as a calm option, then quietly goes. No "you missed", no count.
  - The next day's plan simply uses what it knows (it already does).
- **Never at school time.** If the set time falls in the school window (from the schedule), move it earlier rather than later. Design call.

---

## 3. Design rules

- **U1. Two touchpoints a day, at most one notification each.** No follow-up nags, no missed-day counts, no streak near a check-in. (Wen 2017; CLAUDE.md)
- **U2. Answerable where the athlete is.** The usual-day answer must be possible from the morning notification and from a Home Screen widget, not only inside the app. (Apple actionable notifications; μEMA)
- **U3. Ask only what changed.** A usual day is 1 tap. An unusual day asks pain, then "what's different", then only those items. Each item is one auto-advancing page.
- **U4. Pain and illness are always an explicit answer.** They are never assumed by omission inside "What's different?". The one-tap usual day states "no pain, not ill" in its label in the app.
- **U5. Nothing preselected that the athlete didn't measure or say.**
  - Measured facts (watch sleep hours, practice minutes) may be filled in and labelled with their source.
  - Remembered or estimated values (yesterday's soreness, the usual, the heart's energy guess) show as an **unselected marker** ("last time", "your usual", "watch suggests") that one tap confirms.
  - (Dependent-interviewing evidence; the `EffortScale` pattern.)
- **U6. Assumed is marked per item.** Anything saved without being answered (one-tap, or unselected-as-usual) carries a per-item assumed flag. The readiness spread, the twin and the mind trend skip it. (Extends `OneTapCheckIns`.)
- **U7. One question per screen while answering; a summary only for reviewing.** No long multi-row input pages. (Item-by-item vs grids)
- **U8. Scales are one column of word options, in thumb reach, with the same "good for training" end every time.** No sliders, no emoji-only, no numbers alone for wellness items (0–10 effort keeps its words).
- **U9. Tap feedback in under 250 ms, auto-advance, Back always there.** Selection haptic per tap; success haptic on save.
- **U10. Neutral words outside the app.**
  - Notification titles, bodies, action titles and Lock Screen widgets never carry body, health or mood words.
  - Answering from a notification needs the phone unlocked.
  - The widget extension uses Data Protection.
- **U11. Same answer, same meaning, every surface.** The notification action, widget button, Home button and Siri all call one intent (`QuickCheckIn.save` behind one `AppIntent`), and all re-check `QuickCheckIn.isOffered` at the moment of answering.
- **U12. Every answer visibly matters, briefly.**
  - After saving: today's plan in one line (and `TwinPulse` when it applies). Nothing more.
  - An undo ("Change") is visible for the rest of the morning on Home.
- **U13. Accessibility is part of "fast".** VoiceOver labels say the question, the option and its position. Auto-advance waits under VoiceOver and Switch Control. Dynamic Type grows the column. Reduce Motion is respected.
- **U14. No mood or body data leaves the sealed store for convenience.** No `HKStateOfMind` writes, and no notification text built from answers.

---

## 4. Proposal

### Morning check-in

**Doors (all lead to the same three paths):**

1. **Notification**, category `checkin.quick` when `QuickCheckIn.isOffered` was true the evening before, else `checkin.full`.
   - Title "Morning check-in". Body neutral: "Your plan for today is ready." Never the plan's body reasons.
   - Actions for `checkin.quick`:
     - **"Usual day"**: `.foreground` in v1. The app opens on Home showing the saved check-in with Change. The unlock comes with it, and this avoids writing SwiftData or sealed data while the phone is locked.
     - **"Something's different"**: `.foreground` → opens on the "What's different?" screen.
   - `checkin.full` has no actions; a tap opens the check-in.
   - v2 option: "Usual day" as a background action with `.authenticationRequired`, writing to an App Group pending queue that the app merges on next launch (Apple's locked-device note). It must re-check `isOffered`; if that fails, it saves nothing and the app asks on next open.
2. **Home Screen widget** (small or medium; new, interactive): "Today is planned" plus the plan title, a **"Usual day"** button (`Button(intent:)`, same intent) and a "Something's different" link.
   - After a tap the widget shows "Checked in", and the app opens on its next launch with Change.
   - Lock Screen `MorningCardWidget` stays a read-only door (deep link), no answer button: lock-state behaviour is unverified, and the privacy risk sits there.
3. **Home** (exists): `decidedHero`.
   - Change the button to **"Usual day · no pain, not ill"**, or keep "Feeling normal, no pain" with the subline "Not ill, no pain, energy like usual." The illness part must be said, because it is saved.
4. **Control Center / Action button** (iOS 18 only, later): an "AthleteOS check-in" OpenIntent → opens on the right first screen.

**Path A: usual day (one-tap offered).** 1 tap.
- What is saved stays exactly as today: the athlete's own 14-day median, watch hours, illness no, `PainFollowUp.markResolved`, the one-tap mark.
- Confirmation on Home: "Checked in · usual day. Today: 45 min · Legs." plus **Change**, which opens path B with nothing preselected.
- Estimate: **1 tap, about 3–6 s** from the notification (Face ID included). Today it is about 5–8 s, because the athlete must open the app and reach Home.

**Path B: something's different.** One screen, then one page per chosen item.

- **Screen 1: "What's different today?"**
  - Top row, always explicit: **"Anything hurt?" No / Yes**. Yes → the existing where + how much page and the head path, unchanged.
  - Below, multi-select chips: Slept badly · Low energy · Sore · Stressed or a lot going on · Feeling ill · Today's plan changed. ("Feeling ill" opens the existing ill / told to hold back / not sure question. "Today's plan changed" opens the "What's on today?" picker.)
  - Context follow-ups (`AthleteContext.questions`, ≤2) come *before* this screen as today, because they can change the plan.
  - Button: "Next" (or "Save" when no chip is tapped and pain is No, which is the same as a usual day but chosen by hand).
- **Then one page for each chosen item**, existing wording, one column of 4 words, auto-advance. Each page shows "Last time: Mild" as an unselected marker.
- **What happens to items not chosen:**
  - The four wellness items not tapped are saved as the athlete's usual (median) with a **per-item assumed flag**. This is U6, a model change: today the one-tap mark is per day.
  - Illness not tapped is saved as "no" only because the screen says it in so many words: "Not tapped = like usual, not ill." If the owner prefers, keep illness as its own explicit row next to pain. **[owner]**
- **Result:** today's readiness word and reason (`ReadinessBlock`) inline at the bottom of the last page, instead of a separate result page with its own Done. Saves one tap.
- Estimate: pain No + 1–2 chips + Next + 1–2 item pages = **4–6 taps, about 12–20 s**. Today it is 9–11 taps, 30–45 s.

**Path C: full check-in.** Used for the first week (fewer than 3 answered check-ins), open pain, open follow-ups, or the heart's two signs.
- Same pages as today, but:
  - one column of options;
  - markers instead of preselection;
  - the summary page is retired as an *input* page. A short "Your morning" review appears at the end, editable by tapping a line.
  - Sleep hours from the watch become a stated fact ("Apple Health: 7 h 40 min · Change"), not a page.
- Estimate: 7–9 taps, about 25–35 s (about 6–8 with a watch).

**Prefill, shown honestly:**

| Item | Today | Proposed |
|---|---|---|
| Sleep hours | Filled from Health, labelled | Same (a measured fact) |
| Sleep quality | Preselected "like yesterday" (and from hours on the very first watch day: `CheckInCard.swift:374`) | Marker "Last time: Good", unselected. **[owner]** CLAUDE.md says "starts 'like yesterday'". The hours fallback should go either way, because it contradicts the rule |
| Energy | Preselected "good" from the heart under strict rules | Marker "Your watch: like your usual", unselected (the `EffortScale` dot pattern). **[owner]** (heart rule) |
| Soreness, mood | Preselected "like yesterday" | Marker "Last time", unselected. In path B, only asked when chosen |
| What's on today | From the schedule (a fact, editable) | Same, shown as a line. Only a page when "Today's plan changed" is tapped |
| Pain, illness | Never preset (illness is day-scoped) | Unchanged: always explicit |

### Evening reflection

**Doors:** the existing notification (≈1 h after practice, "Tomorrow: <plan>"), deep-linked straight to the first question, with no intermediate Home step. **No notification actions**: the answers need 0–10 effort or body words, neither fits nor is allowed on the Lock Screen.

**Changes:**
1. **One column of options** for game rating, practice, hardness and body (the same `ChoiceGrid` change). Effort keeps the 0–10 tiles with words (`EffortScale`).
2. **Practice minutes** stay a stated fact ("About 90 min · from your schedule"), already on the effort page. No change.
3. **Merge "What went well?" and "What should improve?" into one optional page:** two chip rows plus one optional note, with **"Done"** as the main button and the result shown below it. Saves 2–3 taps and one screen.
4. **Campus review at the end:** offer it as an optional "One quick question?" card on the done page, not a step. It shouldn't stand between the athlete and "Day done".
5. **"Skip today"** stays on the first page. Skipping is calm, uncounted and unremarked.
6. **Sunday "Next week looks…"** stays one tap (already auto-advances).

**Estimates:**

| Day type | Taps | Time |
|---|---|---|
| Rest day | body (1), done | ≈1–2 taps, 5 s |
| Gym day (effort known) | body (1) | ≈1–2 taps, 5–8 s |
| Practice day | practice (1) + effort (1) + Next (1) + body (1) + optional page (Done 1) | ≈5 taps, 20–25 s (today ≈8–9) |
| Game day | played (1) + rating (1) + effort + Next (2) + body (1) + optional (1) | ≈6 taps, 25 s |
| "Something hurt" | + where/how much | +2–3 taps, unchanged |

### What to drop

- The **summary page as an input form**: a long chip grid with most rows preselected.
- **Preselection from yesterday** for soreness and mood. Sleep quality pending the owner.
- **Sleep quality derived from hours** (`CheckInCard.swift:374`).
- The separate **result page + Done** in the morning: show the readiness inline at the end.
- The **separate "needs work" page** in the evening, and the Campus review as a forced step.
- The **2×2 grid** for ordered scales.

### What must not change

- **Pain path:** always an explicit Yes/No, never assumed. Yes → where + how much. Head → pause at once with `HeadKnockNote`; "stop and get checked"; open pain keeps its areas out of workouts. Pain never goes through a notification action, a widget or `TwinPulse`.
- **Nothing preset as a real answer** (CLAUDE.md check-in rules): game rating starts empty, 0 = not said; watch practice has no "went"; minutes only when known; a watch effort guess is not an effort.
- **One-tap days are marked** (`OneTapCheckIns`, sealed `safety.`), and per-item assumed flags extend this. They stay out of the readiness spread, twin patterns, the mind trend and the low-energy check.
- **`QuickCheckIn.isOffered` conditions** (no open pain, no follow-up, status active, ≥3 recent check-ins, heart not two signs) apply on **every** surface, re-checked at answer time.
- **Readiness in words, never a score.** No streak in or near the check-in.
- **Storage scales (1–5) and option meanings**, so 28-day baselines stay valid.
- **Lock Screen and notifications: no body, health or mood words** (`PlanExplanation.privateReasons`).
- **Under-18:** no mental-health screening, no State of Mind export, nothing shared with coach or parent.

---

## 5. Risks

1. **Prefill bias, both ways.**
   - Preselection invites spurious stability; markers reduce it but don't remove it (a one-tap confirm is still easy).
   - The opposite risk: asking only "what's different" makes small changes unreported, because the athlete feels "nothing big".
   - Mitigation: path B keeps a full check-in at least once a week (e.g. Monday, or after a game). That is planned missingness, an idea already in the research doc (Silvia 2014). The twin uses only answered items.
2. **"Usual day" from the Lock Screen.**
   - Someone else could tap it, so require unlock.
   - The meaning ("no pain, not ill") isn't visible on the Lock Screen. Mitigation: teach it once in the app the first time the action appears ("'Usual day' means feeling like usual, no pain, not ill"), and confirm it on Home with Change.
3. **Writing while locked.** SwiftData and sealed data may be unavailable. Use `.foreground` actions (v1), or a pending queue merged at launch (v2). Test the background action and the widget intent with the phone locked: forum reports show surprises (the `perform` not called from a ControlWidget, unlock prompts).
4. **Too easy = less thought.** A one-tap usual day every day could drift from reality. The weekly full check-in, the heart's two-sign rule (removes the one-tap) and open-pain rules guard this.
5. **Under-18.**
   - No streaks or guilt.
   - The notification stays neutral, because parents and friends see phones.
   - Mood stays a training input, routed to "Need to talk to someone?" by the existing rules, never scored.
   - A Lock Screen widget showing the plan is fine. Showing readiness or pain is not.
6. **iOS version.** Interactive widgets need iOS 17 (OK). Controls and the Action button need iOS 18 (`#available`). `authenticationPolicy` availability is unverified.
7. **Evidence strength.** Most numbers come from general EMA and survey research, not athlete check-ins. The μEMA studies used a watch and adults. Tap and second estimates in this doc are counted from the code and the proposal, not measured: time them in TestFlight.

---

## 6. Code findings (fix whatever is decided)

1. `CheckInCard.swift:374`: sleep quality is derived from Health hours when there's no earlier check-in. This contradicts CLAUDE.md ("sleep quality starts 'like yesterday', not from hours") and the research doc (never derive quality from hours).
2. `HomeView.swift:1170` "Feeling normal, no pain" saves `IllnessStore.set(.no)` (`CheckInCard.swift:670`) without saying "not ill".
3. `CheckInCard.swift:385–386`: soreness and mood are preselected from the last check-in on the summary page (spurious-stability risk).
4. `DesignSystem.swift:769`: `ChoiceGrid` puts 4 ordered options in 2 columns. `DailyLoop.swift:157–162`: the good end flips between items (last for sleep and energy, first for soreness and mood).
5. `ReminderScheduler.swift` (morning content, around line 224 of the file): no `categoryIdentifier`, so no notification actions. `AppShortcuts.swift`: `CheckInIntent` is open-only, and there is no intent that saves the usual day (needed for widget, notification and control reuse).
6. `CheckInCard.swift:404`: the summary shows `progress: 0`, and it is the default path on almost every day after the first (watch or earlier check-in).

## 7. Owner questions

1. Sleep quality "like yesterday": keep it preselected, or show it as an unselected marker like everything else (U5)?
2. The heart's energy "good": preselect it (today), or show it as a marker?
3. In "What's different?", may *illness not tapped* count as "not ill" (the screen says so)? Or keep illness as its own explicit row next to pain?
4. Notification "Usual day": open the app to confirm (v1, safer), or save in the background with unlock required (v2, faster)?
5. A weekly full check-in day: Monday, or the day after a game?

---

## Sources

Opened or read (abstract or summary unless noted):
- Apple. Declaring your actionable notification types. https://developer.apple.com/documentation/usernotifications/declaring-your-actionable-notification-types [full text]
- Apple. UNNotificationActionOptions / authenticationRequired. https://developer.apple.com/documentation/usernotifications/unnotificationactionoptions [search summary]
- Apple. WWDC23 *Bring widgets to life* (10028). https://developer.apple.com/videos/play/wwdc2023/10028 ; Adding interactivity to widgets and Live Activities. https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities [search summaries]
- Apple. Creating controls to perform actions across the system (iOS 18); WWDC24 10157. https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system [search summary]
- Apple. IntentAuthenticationPolicy. https://developer.apple.com/documentation/appintents/intentauthenticationpolicy [search summary; page did not render]
- Apple Platform Security, WidgetKit security. https://support.apple.com/guide/security/secbb0a1f9b4/web ; dev forum reports on `privacySensitive` (threads 717197, 741465) [search summaries]
- Apple HIG: Notifications. https://developer.apple.com/design/human-interface-guidelines/notifications ; Always On. https://developer.apple.com/design/human-interface-guidelines/always-on [search summaries]
- Apple. WWDC24 *Explore wellbeing APIs in HealthKit* (10109). https://developer.apple.com/videos/play/wwdc2024/10109/ ; MacRumors, iOS 17 State of Mind. https://www.macrumors.com/how-to/track-mood-with-apple-health/
- Wen CKF, Schneider S, Stone AA, Spruijt-Metz D. 2017. Compliance with mobile EMA protocols in children and adolescents. *JMIR* 19(4):e132. https://pmc.ncbi.nlm.nih.gov/articles/PMC5425774 [full text]
- Intille S et al. 2016. μEMA: microinteraction-based ecological momentary assessment using a smartwatch. UbiComp. https://doi.org/10.1145/2971648.2971717 ; Ponnada A et al. 2022, *JMIR Form Res* (TIME μEMA). https://pubmed.ncbi.nlm.nih.gov/35138253/ ; Northeastern μEMA project page.
- TIME study compliance, *JMIR mHealth* 2025. https://mhealth.jmir.org/2025/1/e67117 [search summary]
- Saw AE, Main LC, Gastin PB. 2015. Monitoring athletes through self-report. *J Sports Sci Med* 14:137–146. https://pmc.ncbi.nlm.nih.gov/articles/PMC4306765 [from the research doc]
- Jäckle A, Eckman S. 2016. Is that still the same? Has that changed? Understanding Society WP 2016-06. https://www.understandingsociety.ac.uk/wp-content/uploads/working-papers/2016-06.pdf [search summary; 403]
- Eggs J, Jäckle A. 2015. Dependent interviewing and sub-optimal responding. *Survey Research Methods*. https://ojs.ub.uni-konstanz.de/srm/article/view/5860 [search summary; PDF unreadable]
- Default effects: Bleichrodt et al. 2019 (incentives and defaults). https://rse.anu.edu.au/sites/default/files/2020-05/bleichrodt-paper-2019.pdf ; "Where should I start? On default values for slider questions in web surveys" (ISR Michigan) [search summaries]
- Mavletova A, Couper MP, Lebedev D. 2017. Grid and item-by-item formats in PC and mobile web surveys. *Soc Sci Comput Rev* [appendix record only]; Vehovar, Couper, Čehovin 2023 (n = 4,644). https://journals.sagepub.com/doi/10.1177/08944393221132644 [search summary]
- Couper MP et al. 2006. Evaluating the effectiveness of visual analog scales. *Soc Sci Comput Rev* [search summary]
- Funke F, Reips U-D, Thomas RK. 2011. Sliders for the smart. *Soc Sci Comput Rev* 29:221–231. https://iscience.uni-konstanz.de/wp-content/uploads/2011/09/2011FunkeReipsThomas_final.pdf ; Funke 2016 [search summaries]
- Lewis JR, Sauro J. 2021. Completion times and preference for sliders vs numeric scales. https://measuringu.com/time-and-preference-numeric-slider-desktop-mobile/
- Mellor D, Moore KA. 2014. *J Pediatr Psychol* 39:369 [from the research doc]; emoji vs verbal anchors, grades 3–5 (2021). https://journals.sagepub.com/doi/abs/10.1177/07342829211047677 [search summary]
- Hoober S. 2013. How do users really hold mobile devices? UXmatters. https://uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php [search summary]
- Silverman J, Barasch A. On or off track: how broken streaks affect consumer decisions. *JCR* (INSEAD summary). https://www.insead.edu/faculty-research/publications/journal-articles/or-track-how-broken-streaks-affect-consumer ; UCL/Loughborough 2025. https://www.ucl.ac.uk/news/2025/oct/emotional-strain-fitness-and-calorie-counting-apps-revealed
- Apps: Daylio https://daylio.net/ ; WHOOP Journal https://www.whoop.com/us/en/thelocker/the-whoop-journal/ ; Oura tags https://support.ouraring.com/hc/en-us/articles/360038676993-Using-Tags ; Bevel feedback https://feedback.bevel.health/feature-requests/p/interactive-widgets-for-journal ; Bearable https://bearable.app/support/howto/configure-and-enter-data-into-bearable/ ; AIS AMS Wellness https://support.sportsintel.ausport.gov.au/hc/en-us/articles/9612727024015-AMS-WELLNESS ; Teamworks AMS App Store https://apps.apple.com/app/id1639825572 ; TeamBuildr https://blog.teambuildr.com/posts/using-teambuildr-create-ready-work-assessment

Not verified: whether Lock Screen accessory widgets run intents while locked; StandBy interactivity; `authenticationPolicy` iOS availability; auto-advance and progress-bar effects on accuracy; Finch and Welltory patterns; the Drexl 2025 youth-EMA update (page didn't render); all time estimates (counted, not measured).


## Second opinion (independent review, 2026-11-28) — this section wins where it disagrees

Review of `CHECKIN-UX-research.md`, 2026-11-28. Read-only; no repo files changed. Checked against `app/Shared/Sources` and `app/StudentAthlete*` at HEAD, Apple's documentation (JSON doc endpoints, read in full) and the primary or secondary sources named below. **Where this review disagrees with the report, this review wins.**

### Verdict in five lines

1. **The in-app part is right and is where the gain is.** Retire the summary page as the main input form, add "What's different?", stop preselecting soreness and mood, and drop sleep quality from hours. Build these first.
2. **The "reach" part is oversold as written.** A `.foreground` "Usual day" action saves almost nothing over a notification tap that opens Home (the action needs a long-press, then the app opens anyway). Notification taps go nowhere in particular today, and morning reminders are **off by default**. The cheap reach fix is to route the tap and offer the reminder, not to add actions.
3. **The widget plan doesn't work as specified.** A widget `Button(intent:)` runs in the widget extension. There, the SwiftData store, `UserDefaults.standard` (`OneTapCheckIns`, `IllnessStore`, `PainStore`) and the morning heart read are all out of reach, so `QuickCheckIn.save` and `isOffered` can't run.
4. **Safety mostly holds, with three gaps.** (a) Folding the result page into the last question would lose the head-pause and Safety-centre prompts (`PainNote`) on pain days. (b) `isOffered` checks only the raised resting HR, not "either sign" as CLAUDE.md reads, and the report calls it "two signs". (c) Re-opening the check-in after a one-tap day **already today** turns the assumed medians into "answered" ones.
5. **Per-item assumed flags are the right model** but touch about 8 readers. Ship them as an extension of the existing `safety.oneTapDays` key, with a conservative fallback.

---

### 1. Code claims

| Report claim | Verdict | Evidence |
|---|---|---|
| Home `decidedHero` / `fullCheckInHero`, "Feeling normal, no pain" + "Something's different" | **Confirmed** | HomeView.swift:1152–1191 |
| `QuickCheckIn.save` saves 14-day median, watch hours, `IllnessStore.set(.no)`, one-tap mark, `PainFollowUp.markResolved` | **Confirmed** | CheckInCard.swift:668–684 |
| `isOffered` conditions "no open pain, no follow-up, active, ≥3 recent, **heart not two signs**" | **Partly wrong** | CheckInCard.swift:649–655 checks `!HeartStore.morning().raised`, which is one sign (resting HR), and ignores `variabilityLow`. CLAUDE.md: "One sign alone stays quiet. **Either way** … the one-tap normal check-in isn't offered", and `energyPrefill` already excludes both signs (HeartSignals.swift:121). So HRV-low alone still offers the one-tap today. Likely a bug; see §4 |
| Summary page shown whenever watch sleep or an earlier check-in exists; `progress: 0` | **Confirmed** | CheckInCard.swift:134–137, 405 |
| Line 374 derives sleep quality from hours | **Confirmed** | CheckInCard.swift:373–375 (`WearablePrefill.sleepQuality`). It fires only on the first-ever check-in with a watch (no `lastCheckIn`), but it contradicts CLAUDE.md and `CHECKIN-RESEARCH.md` C2 |
| Soreness and mood preselected from the last answered check-in | **Confirmed** | CheckInCard.swift:383–387. The earlier review (CHECKIN-RESEARCH.md §3) already flagged this class ("answer nobody gave"), and it is still open |
| `ChoiceGrid` 2-column adaptive, 56 pt, `.isSelected` | **Confirmed** | DesignSystem.swift:755–786. **Missed:** `ChoiceGrid` has 14 call sites, including the 12-option pain-area picker. Changing it globally to one column would make pain areas a 12-row scroll. Add a `columns:` parameter or a separate `ScaleColumn` used only for ordered scales |
| Good end last for sleep and energy, first for soreness and mood | **Confirmed but misframed** | DailyLoop.swift:157–162. Every item is already ordered **low → high of the thing asked** (Poor→Great, Low→Great, None→High, Calm→Very stressed). Flipping soreness to "High … None" breaks natural reading for a 13-year-old, and mixed polarity is a known guard against straightlining. **Don't reorder** |
| Step-by-step auto-advance 220 ms | **Confirmed** | CheckInCard.swift:328–333 |
| Reminders: no `categoryIdentifier`, no actions | **Confirmed**, and incomplete | ReminderScheduler.swift:221–227. **Missed:** (a) local reminders carry no `userInfo`, so `NotificationRouter.didReceive` (AppDelegate.swift:55) routes nothing, and a tap opens the app wherever it was last; (b) `Settings.default.checkInEnabled == false` (ReminderScheduler.swift:117), and the only switch is in SettingsSheets.swift:23. Most athletes never get a morning notification at all |
| Category `checkin.quick` "when `isOffered` was true the evening before" | **Not workable** | Reminders are scheduled **14 days ahead** in one pass (ReminderScheduler.swift:209–228). The category is fixed at schedule time and can't reflect a later day's state. Use one category always and re-check at answer time |
| `MorningCardWidget` rect/inline/small, `widgetURL`, not interactive; target iOS 17 | **Confirmed** | StudentAthleteWidgetBundle.swift:383–438; project.yml:23. **Missed:** a Home Screen `TodayWidget` (small/medium) already exists with "Check in" (lines 140–262). Add any button there, not in a new widget ("one place per job") |
| `CheckInIntent`/`ReflectionIntent` open-only; `TodaysPlanIntent` answers in Siri | **Confirmed** | AppShortcuts.swift |
| Evening steps (game → practice → hardness → body → pain → went well → needs work → next week), Skip on first page, Campus review | **Confirmed** | MindsetViews.swift:183–206, 371–383, 651–661. The review comes **after** the answers are saved and has a close button, so it doesn't stand between the athlete and saving; it only delays "Day done" |
| Tap counts | **Roughly right** | Summary day without a watch: pain, ill (when not set today), sleep hours, energy, Confirm, Done = 6. Correct |

**Missed by the report, relevant to the redesign:**

- **One-tap → re-open overwrites the mark.** `CheckInSheet.init` preselects every item from *today's* check-in (CheckInCard.swift:75–83), and `save()` calls `OneTapCheckIns.set(false)` (line 563). After a one-tap morning, opening the check-in again (search "Morning check-in", or the Lock Screen card's `athleteos://checkin` when the snapshot is stale) and confirming turns all four assumed medians into "answered" values. The report's "Change" button would make this path common. Fix it before building Change.
- **A weekly full check-in already exists implicitly.** `QuickCheckIn.usual` needs ≥3 *answered* (non-one-tap) check-ins in the last 14 days. An athlete who taps "usual" every day loses the one-tap after about 10–11 days and gets a full check-in roughly every 4–5 days after that. So Risk 1's "full check-in once a week" and owner question 5 are already answered by the code. What's missing is a calm one-liner explaining the full check-in on that day.
- **The result page carries safety.** `resultPage` shows `PainNote` with the head pause (`DayStatusStore.set(.concussion)`) and the Safety-centre button (CheckInCard.swift:588–608).

### 2. Sources (spot checks)

| Source | Verdict |
|---|---|
| Wen 2017 (*JMIR*) | **Accurate.** Pooled 78.3%. Non-clinical 2–3/day 91.7%, 4–5/day 74.4%, 6+/day 75.0%. No length, age or gender moderation. Item count not assessable. Note: in clinical samples, 6+/day was *highest* (89.3%), so "fewer prompts = better" holds for non-clinical youth only. That is fine for this app |
| Intille 2016 μEMA | **Direction confirmed, numbers not.** The paper exists (UbiComp 2016, DOI 10.1145/2971648.2971717); single yes/no taps take about 2 s. "Roughly doubled" and "8× more prompts" could not be confirmed from any readable source; treat them as unverified. Transfer is weak: adults, a smartwatch, one yes/no question per prompt. The 12-month TIME study fell to 67.6% compliance, so microinteractions don't stop decline. The 2021 pilot's 5.4 s is confirmed (secondary) |
| Funke, Reips & Thomas 2011 | **Accurate.** Break-off OR 6.92 for sliders, longer times, worst with lower formal education (N = 779). Desktop web, 2011, so transfer to touch is weaker. Moot, because no slider is proposed |
| Eggs & Jäckle 2015 | **Accurate, but it cuts against the report's fix.** Respondents confirmed a wrong welfare preload when they were *reminded of their previous answer and asked if it still held*. That is **proactive dependent interviewing, the same mechanism as the report's "Last time: Mild" marker plus one-tap confirm**. Confirmation was driven by task difficulty (complex benefit histories). "How sore are you now?" is an easy introspective question, so the bias is probably smaller here, but the marker is not a cure. The report's own Risk 1 half-admits this. The "Is that still the case?" wording matches |
| Jäckle & Eckman 2016 WP | Not opened (403 in the report too). Don't lean on it |
| Apple, actionable notifications | **Accurate quotes**, but the locked-device warning is misapplied. Apple: "Users can respond to actions while the device is locked, which would make files encrypted with the `complete` option unavailable… you may need to save changes temporarily." That applies to `FileProtectionType.complete`. The app sets no file protection: SwiftData's default store and `UserDefaults.standard` are "until first user authentication". And an action with `.authenticationRequired` only runs after unlock anyway. A background action runs **in the app's process** ("the system launches your app in the background"), so **no pending queue is needed** for v2 |
| Apple, widget interactivity | **Resolves two of the report's "not verified" items.** (1) "On a locked device, buttons and toggles are inactive and the system doesn't perform actions unless a person authenticates and unlocks their device", so Lock Screen and StandBy taps need unlock. (2) "By default, the system runs the app intent in the same process as the widget extension", unless `openAppWhenRun` (now deprecated) or `ForegroundContinuableIntent` / `LiveActivityIntent` / `AudioPlaybackIntent` |
| `IntentAuthenticationPolicy` / `AppIntent.authenticationPolicy` | **iOS 16.0+** (the report left this unverified). `.alwaysAllowed` runs while locked, so never use it here |

### 3. iOS feasibility for this app

**The SwiftData store is not in the App Group.** `AthleteStore.makeContainer` uses a default `ModelConfiguration`, and ModelContainerSetup.swift says the App Group is only for the widget snapshot. The check-in side stores (`OneTapCheckIns`, `IllnessStore`, `PainStore`, `AthleteContextStore`, `HeartStore`) use `UserDefaults.standard`, which is per process. So:

| Surface | Runs where | Can it save a usual day? | Verdict |
|---|---|---|---|
| Notification action `.foreground` | App | Yes, with full rules | Works, but **near-zero gain** over a routed notification tap followed by one tap on Home. The action is hidden behind a long-press that most teens don't know. **Skip it**; route the default tap instead |
| Notification action, background + `.authenticationRequired` | App, in background, unlocked | Yes. `NotificationRouter` needs the app's `ModelContainer` (make it a shared static) and must `await HeartStore.refresh()` before `isOffered`. No pending queue needed | The only true "answer without opening" path. Worth it **after** the in-app work, if TestFlight shows people use reminders |
| Widget `Button(intent:)`, extension process | Widget extension | **No.** No SwiftData, wrong defaults, no morning heart read. It would need an App Group pending record, merged and re-validated at the next launch, while the plan, `TwinPulse`, `PlanStore` and widget snapshot stay stale until then | Too much machinery for one tap. Defer |
| Widget `Button(intent:)` with `ForegroundContinuableIntent` / `openAppWhenRun` | App | Yes | Saves one tap over `widgetURL`; low value |
| Widget `Link` to `athleteos://checkin/usual` | App | Technically yes | **Don't.** Any web page or app can open a custom URL scheme, and a URL that writes a check-in on open is an integrity hole |
| Control Center / Action button (iOS 18) | — | — | Later, as an open-only control |

**Lock Screen privacy.** The report is right that action titles must be neutral ("Usual day", "Something's different"). One side finding: the Home Screen `TodayWidget` shows the readiness word ("Reduced", "Recovery focus"), and Home Screen widgets show in StandBy on a locked phone. It isn't a body word in the strict sense, but it is a readiness read on a locked surface, so it is worth an owner glance. It isn't part of this redesign.

### 4. Safety and honest data in "What's different?"

- **Pain explicit on screen 1: yes.** It reuses `painDetail` and `HeadKnockNote` unchanged. Good.
- **Illness: keep it explicit**, as a second fixed row ("Ill or told to hold back? No / Yes / Not sure") next to pain. Don't fold it into "not tapped = not ill". `IllnessStore` drives `PlanningRules` holds, and "told to hold back" (a restriction) isn't covered by any chip. This answers owner Q3, so it isn't an owner question.
- **Keep the result page whenever pain was reported** or `PlanningRules` decided more than `.modifyOptionalWork`. Inline readiness on the last page only applies when there's no pain and no hold. Otherwise the head-pause and Safety-centre buttons disappear.
- **Heart:** make `isOffered` exclude `raised || variabilityLow` to match CLAUDE.md "either way" and `energyPrefill`. If the owner meant only two signs, the wording in CLAUDE.md should change instead; either way the two must agree. Every new surface re-checks `isOffered` at answer time, after a fresh `HeartStore.refresh()`.
- **Per-item assumed flags vs the day flag.** The day flag (`safety.oneTapDays`) is read in about 8 files (CheckInStore, TwinAnalysis, TwinInputBuilder, TwinKnowledge(+Store), AcademyHomeView, SafetyViews, CheckInCard). Lowest-risk route:
  - Extend the same sealed key with an optional item list per day (e.g. `2026-11-28` = all assumed; `2026-11-28|soreness,mood` = those items).
  - `OneTapCheckIns.contains(day)` keeps returning true when **any** item is assumed. That is conservative: a path-B day drops out of baselines and the twin, exactly like a one-tap day.
  - Add `assumedItems(day)` and migrate readers one by one (readiness spread and twin felt patterns first).
  - Restore from backup keeps working, because it is the same key.
  - Never set it to false on re-save unless the athlete actually touched the items (fixes the §1 overwrite bug).
- **Markers instead of preselection:**
  - Agree for soreness and mood.
  - For path C (first week, pain open, follow-ups, heart), the alternative "preselect, but flag untouched items as assumed" is just as honest and one tap faster per item. Given the Eggs & Jäckle finding, a confirmed marker isn't much more trustworthy than an untouched preselection.
  - **Default:** markers, because they make the athlete choose, and the cost is about 3 taps only on the rarer path-C days.
  - Sleep quality: keep "like yesterday" as the owner's rule but treat it the same way: marker, or untouched = assumed. Drop the hours fallback either way.

### 5. Simpler for a teen?

- **Simpler:** the usual day (unchanged), path B (1 screen + 1–2 pages vs 9–11 taps), no long summary page, one column for 4-word scales.
- **More concepts:**
  - "Usual day" (notification) next to "Feeling normal, no pain" (Home) is two names for one thing. Keep one label in the app; use "Usual day" only where privacy forces it, if at all.
  - A "weekly full check-in" rule is a new concept, and it already happens implicitly (§1).
  - A new interactive widget next to two existing ones breaks "one place per job".
  - The "Today's plan changed" chip overlaps Tell AthleteOS (the "one door for input"). It is acceptable because the check-in already owns "What's on today?", but make it open that same picker, nothing new.
- **Cheaper than the report's ideas:**
  1. Route the morning reminder tap to Home's check-in hero (`userInfo` route → `IntentRoute.set(.checkIn)` only when not offered; Home otherwise).
  2. Offer the morning reminder once, calmly, e.g. after the third check-in when one-tap becomes possible. It is off by default today.
  3. Say "No pain, not ill" as a subline under the owner's button label rather than renaming it.
  4. Merging "went well / to improve" saves one Next. Fine, but last in line.

### 6. Recommended build order (smallest valuable first)

1. **Fixes, no new UI:**
   - Drop sleep quality from hours (CheckInCard.swift:373–375).
   - Stop the one-tap mark being cleared on an untouched re-save.
   - `isOffered` also excludes `variabilityLow`.
   - Subline "No pain, not ill" under "Feeling normal, no pain".
2. **Route reminder taps:** morning → check-in, evening → reflection. Add a one-time calm offer to turn on the morning reminder.
3. **`ScaleColumn`** (one column, words, VoiceOver "Energy, Good, 3 of 4", selection haptic, auto-advance paused under VoiceOver) for ordered 4–6 option scales only. Keep the order. Keep `ChoiceGrid` for pain areas and chips.
4. **Per-item assumed flags** on the `safety.oneTapDays` key with the conservative `contains`. Harness-testable parts first.
5. **Path B "What's different?":**
   - Explicit pain and illness rows.
   - Chips: slept badly · low energy · sore · stressed or a lot going on · plans changed.
   - One page per chip, with markers.
   - Untouched items assumed.
   - Inline result only without pain or hold.
6. **Path C:** retire the summary as an input page (one page per item, measured facts as lines, review at the end), and markers for soreness and mood.
7. **Evening polish:** one column, merged went well / to improve, Campus review as an optional card.
8. **Later, only if TestFlight shows reminder use:**
   - A background "Usual day" notification action (`.authenticationRequired`, app process, shared container, fresh heart read, re-check `isOffered`, else save nothing and leave the hero).
   - After that, iOS 18 open-only control.
   - Widget-extension saving: not planned.

### 7. Owner questions: who really decides

| # | Report question | Needs owner? | Default |
|---|---|---|---|
| 1 | Sleep quality "like yesterday": preselect or marker | **Yes** (it's an owner-quoted rule) | Marker; drop the hours fallback now (that part already contradicts the rule) |
| 2 | Heart energy "good": preselect or marker | No | Marker ("watch: like your usual"), same as `EffortScale`'s dot |
| 3 | Illness by omission in "What's different?" | No | Its own explicit row next to pain |
| 4 | Notification "Usual day": foreground or background | No | Neither now. Route the default tap. Background with `.authenticationRequired` later, if reminder use justifies it |
| 5 | Weekly full check-in day | No | None. Keep the existing 3-answered-in-14-days rule; explain it in one line on that day |
| new | One sign (HRV low) also blocks the one-tap? | **Yes, briefly** (CLAUDE.md's "either way" reads yes, the code says no) | Yes: block on either sign |
| new | Readiness word on the Home Screen widget in StandBy | Optional glance | Leave as is; it isn't body, health or mood text |
