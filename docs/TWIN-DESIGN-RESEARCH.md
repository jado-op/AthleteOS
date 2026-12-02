# The Twin page — design research (2026-12-02)

The owner asked (2026-12-02): an "Iron Man movie" twin — "at first it looks cool in a logic way and the more you press
the more you see with logic graphs and lots of data". The first mockup "looks very cheap". Before anything is built: how
to make it look great with the data we really have, smart and good-looking at once.

Three research tracks:

1. An inventory of the twin's real data and existing visual pieces (the code).
2. How the best health and performance apps make dense data look premium.
3. How the film HUD makers work, which products borrowed the look and stayed usable, the information-design research,
   and the iOS craft.

The rules come first. The evidence and sources follow. A second-opinion review checked the draft against CLAUDE.md and
the code; its fixes are folded in, and §8 lists them. **Where anything here disagrees with §8, §8 wins.**

---

## 1. Why the first mockup looked cheap

Each point is a known tell from the research.

- **Fake, perfect data.** The curves were sine waves. Apple: "real data is rarely this neat" (WWDC22 110340). Real nights
  have gaps, outliers and plateaus, and that irregularity is what makes a chart look true.
- **A stick figure instead of the body.** The app already has a real anatomy map: about 50 muscles, front and back,
  drawn from vector paths (`MuscleMapPaths.swift`, `TrainingBodyView`). The mockup drew lines and blobs.
- **No hierarchy.** Too many things were the same size: four readings, three rows, a card. A HUD reads as intelligent
  because one thing is lit and the rest is quiet context (Hansen; Furnas's focus + context).
- **Decoration without a job.** A scanning sweep and a glow behind the stage. "A bunch of circles and random text" is
  what Hansen calls the cheap version.
- **The levels changed shape.** The row's sparkline didn't become the chart on the next screen, and the colours
  changed. Apple's chart guidance: "you can add information, but showing something different can be disorienting".
- **Charts said nothing on their own.** There was no takeaway in the title, no n, and no label on the band.

## 2. The idea in one paragraph

The twin is an **instrument, not a poster**. The first screen shows one sentence and the athlete's body as the "suit",
with a few live readings pinned to it in fixed places. Each reading is a word against the athlete's **own usual band**,
the signature visual that replaces every score other apps use. A tap zooms that reading open into its chart: the same
band, the same colours, now with axes, the factors behind the word, and a scrubber. One more tap opens the **evidence**:
the athlete's own data points behind an insight, both groups side by side, n printed, "goes with" wording, and the raw
readings. Density grows with depth and the first screen stays calm. It feels like Iron Man because everything on screen
is live, purposeful, pinned to the body and explorable, not because it glows.

## 3. Design rules

Each rule cites its source tag; the tags are listed in §7. Rules marked † are already house rules (CLAUDE.md, V8) and
are repeated only because the HUD direction tempts us to break them.

### Structure

- **D1. Three depths, never more.**
  - **Page:** the overview.
  - **Reading:** one metric or question, focused.
  - **Evidence:** exploratory, every point.

  NN/g: "designs that go beyond 2 disclosure levels typically have low usability". Oura's three-level visual framework
  is the model. Each tap goes down exactly one level. [NNG-PD, INSTR-OURA, SHNEID]
- **D2. Fixed slots.** Every reading always lives in the same place on the page and on the body. Only content changes:
  "the pilot knows where each piece of data lives". The Iron Man HUD's five persistent icons are the same idea. This
  matches Home's fixed skeleton. [HANSEN, NOESSEL-HUD]
- **D3. One hero per screen.** One sentence or figure is lit; everything else is quiet context in the same view, not
  hidden. There is one aura per screen.† [OURA-25, FURNAS, COLERAN]
- **D4. Glanceable in two seconds.** The page's top answer reads as one sentence. The HUD density lives one tap down.
  [HANSEN, FLIGHTY]
- **D5. Label every way down with what it shows.** Write "Sleep · 4 weeks", never "More" or a bare chevron.
  [NNG-PD]

### The signature visual: your usual band

- **D6. Every time series is drawn against the athlete's own band:** median ± spread over 28 days. The band is soft and
  low-contrast; the recent values are crisp marks on top.
  - **Inside the band:** marks are neutral white.
  - **Outside it:** marks take the area tone. This is the only place colour lights up.

  There is never a population line or a score.† Garmin HRV Status, Apple Vitals and Gentler Streak's Activity Path (an
  Apple Design Award winner) all do this. [GARMIN-HRV, VITALS, GENTLER, FEW-BULLET]
- **D7. Every reading starts with a state word:** "usual", "higher than usual", "lower than usual". The value sits next
  to it, smaller ("58 bpm, usually 52"). Before the minimum is reached, show "Still learning · 9 of 14 nights" as empty
  slots, never a guess. [VITALS, GARMIN-HRV]
- **D8. A word always shows its factors.** Under "Take it easy", list the signs behind it, each tappable to its chart:
  resting HR above usual on two nights, HRV low for three days. These are Garmin's contributing factors without the
  gauge. [GARMIN-TR, VITALS]

### Charts

- **D9. The same chart at every depth.** The page shows a glyph or sparkline; the reading screen shows the same shape,
  colours and band, enlarged with a zoom transition (`navigationTransition(.zoom)`). The evidence screen adds marks; it
  never swaps the chart type. [WWDC22-110342, HIG-CHARTS, WWDC24-10145]
- **D10. Small charts carry no grid, no axes and no interaction.** That promises the detail is a tap away. The reading
  screen adds axis labels and a scrubber covering the full chart height, with a selection haptic while scrubbing. The
  evidence screen may add about four hairline gridlines at round values. [WWDC22-110342, WWDC23-10037]
- **D11. The title is the takeaway,** the twin's own sentence: "Sleep has been 50 min shorter than your usual this
  week", not "Sleep". [WWDC22-110342, STOKES]
- **D12. Label things directly, never with a legend.** "usual" sits at the band's right edge, and "this week" at the
  line's end. Values are printed only on the latest and the extreme points. [NNG-CLUTTER, STOKES]
- **D13. Pick the mark by the shape of the data.**
  - Bars from 0 for totals: minutes, sets, push-ups.
  - A line plus dots for dense daily series: heart, HRV, sleep.
  - Dots only for sparse series: games, tests, lift days.
  - Range capsules for nights, from bedtime to wake.
  - The body map is our one novel form. It is taught once and drawn the same everywhere.

  [WWDC22-110340]
- **D14. Show the real points and print n.** A dot strip of the athlete's own data behind each insight, the points that
  make the claim lit, and "from 11 rated games". Quantile dot plots are the form lay readers read best on a phone.
  [KAY, STOKES]
- **D15. Show "goes with" as a comparison, never a combined index.** On the evidence screen this is either:
  - two groups side by side (best games vs. the others, short nights vs. usual nights), each with its own median tick
    and its own n; or
  - an overlay of a second metric on the same time axis, in a second neutral tone.

  Add "Held in your older and your newer weeks" where the engine checked both halves. [BEVEL, OURA-24]
- **D16. Gaps stay gaps.** A missing night is not interpolated. Data from different devices is never joined into one
  line. [WWDC22-110340]

### Type, colour, depth, motion

- **D17. One big size jump, then stop.**
  - Hero figure 56–64 pt light.
  - Reading word 28 pt.
  - Sentence 17 pt.
  - Meta 13 pt.
  - Semibold at most.†
  - Digits use `.monospacedDigit()` in the regular face (no telemetry font†).
  - Units are smaller and dimmer than the figure.
  - Precision is fixed: HRV whole ms, sleep "7 h 42", never "7.7 h".

  [925, REFACTORING-UI, V8]
- **D18. Colour means one thing everywhere.** Body/sleep/heart is blue, training ember, mind magenta, games green.
  Inside the band is neutral, and red is only pain and stop.† The whole screen never changes colour with the body's
  state; that reads as a verdict on a teenager's body. [OBLIVION, WHOOP-BRAND, MATERIAL-DARK]
- **D19. Depth comes from surface lightness, not shadow or glow.** The canvas is black, a card is one step lighter, and
  a reading sheet is one step more. Liquid Glass is for controls only and never sits behind data or chart labels.
  [HIG-DARK, LIQUID-GLASS, NNG-GLASS]
- **D20. Motion only explains a change of depth or the arrival of data.**
  - **On open,** when data arrives, play the "twin reads you" moment once: leader lines draw in, numbers roll
    (`numericText`), the body's heat fades up.
  - **A tap** is a zoom transition into the reading.
  - **Nothing loops:** no scanning sweep, no rotating rings, no pulse.†
  - **Reduce Motion** keeps dissolves only. Reduce Transparency puts solid surfaces back.

  [SUBSTACK-HUD, HIG-MOTION, NNG-GLASS]
- **D21. Thin strokes, on purpose.** Leader lines from a reading to the body part it describes (1 pt, dashed, about 30%
  white) and the band's edge are the HUD language that has a job. Use no reticles, corner brackets, hex text or tick
  rings without data. Uppercase tracked labels stay banned.† [HANSEN, GMUNK, NOESSEL-1P]
- **D22. Tactile, rarely.** A selection haptic while scrubbing and one firm impact when a reading opens; nothing else.
  [SENSORY, NOTBORING as the upper bound]
- **D23. Every number can be traced.** A sentence links to its chart, and the chart links to its points. A derived
  number with no visible evidence reads as made up (F1's tyre percentages). [F1-TYRES, STRAVA-AI]
- **D24. Accessibility is part of the design.**
  - Every custom chart gets an `AXChartDescriptor`, which also gives audio graphs.
  - Labels say the sentence with the date first: "1 December, resting heart rate 58, usually 52".
  - The band and its markers must read without colour.
  - The layout reflows with Dynamic Type.

  [WWDC21-10122, HIG-CHARTS]

## 4. The page, depth by depth

### Depth 0: the page (one screen and a bit)

1. **Name and one line.** "Mia · Soccer · in season · 9 weeks of your data." This is unchanged.
2. **The hero sentence.** The priority is unchanged: pain that came back, then a plan change, then a line learned this
   week, then the top insight, then the coach's read. It is a 22 pt sentence with no box. It is the only lit text.
3. **The twin stage.** This is the centrepiece and the "suit".
   - **The body:** the real anatomy body from the existing paths, front by default. Tap it to turn it to the back.
     Muscles are lit by this week's training on the one-hue heat scale. The page's one aura sits behind it.
   - **Four fixed slots,** each joined to its body part by a leader line:
     - head → **Sleep** ("7 h 42 · usual")
     - chest → **Recovery** (the existing word: "Recovered", "A bit tired" or "Take it easy", from `HeartMorning`).
       This is a proposal that needs the owner's OK, because the recovery word moved one level down on 2026-11-27.
       Without a watch it falls back to the check-in's readiness word, labelled "from your check-in".
     - core → **This week** ("5 h 40 trained")
     - legs → **Legs** ("Ready Sunday", or "Fresh")
   - **Each slot holds** a 13 pt label, a 22 pt light value or word, and a **band glyph**: a 40 pt bullet graph with
     the usual band as a soft bar and today as a dot. Each slot is a tap target of at least 44 pt.
   - **Colour:** only the Sleep and Recovery slots may light, and only when the engine's own sign fires. This week and
     Legs stay neutral both ways, so they are never a load warning and never guilt about rest.
   - **Large text:** at accessibility text sizes, the slots become a plain list under the body.
   - **Provenance:** one quiet line on the stage, for example "Read 07:12 · watch, 6 check-ins".
   - **A slot with too little data** shows "Learning · 9 of 14" with empty dots, never a blank.
4. **Three doors under the stage:** Performing · Changing · Mind. They are one row of three labelled doors with no
   charts, and they replace the "The evidence" rows (the owner put these blocks one level down on 2026-11-27; they stay
   there).
5. **What I know about you,** as it is now:
   - plain sentences;
   - pain first, never cut, with its own safety text, no dot strip and no "Not right?";
   - lines that steer the plan first, with "In your plan: …";
   - 3 entries until "See all";
   - "Not right?" and the hidden lines;
   - the goals line;
   - **Learning next:** the interview row first while it is open, then the closest items drawn as empty slots that fill
     up ("4 of 10 rated games").
6. **A quiet footer** with the help link, one line ("Only on your phone · How the twin reads"), then Delete twin.

**Kept as they are:**
- the Twin · Campus switch at the top;
- the monthly letter and "Your first week" letter, under the stage when due;
- the briefing link inside the hero when the hero is an insight;
- every briefing also reachable from its insight at depth 1.

The stage replaces the "Your last 7 days" card and absorbs `TwinWeekView` (one home per thing). Steps and VO2 max move
into the Changing door.

**Depth 0 holds no charts except the slots' band glyphs.** Dot strips and sparklines start at depth 1.

### Depth 1: a reading (zoom transition from its slot or frame)

- The title is the takeaway sentence.
- The big state word plus the value and its usual.
- The chart from the slot, enlarged:
  - range 7 d · 4 w · 3 m (heart and HRV keep 100 days);
  - the band labelled "your usual";
  - a scrubber with a selection haptic;
  - device changes marked, never joined.
- **The factors:** for Recovery, the four signs (resting HR, HRV, breathing, temperature). Each is a mini band row,
  lit only if it is raised.
- **"What the twin reads here":** the knowledge lines and insights for this area. Each one opens depth 2.
- For Legs: the body turned to the region, recovery days, this week's sets against the ceiling, and runs and rides as
  leg load. For This week: practice, gym, games and runs as stacked bars, and push and pull.

### Depth 2: the evidence (from one line or insight)

- The finding as the headline, with "goes with" wording.
- A **paired dot plot**: the two groups (for example nights before your best games vs. other games), every real point,
  each group's median tick, and each group's n.
- The basis as three big figures: the pairs, the weeks of data, and "older and newer weeks agree" where the engine
  checked both halves.
- An optional **overlay**: a second metric on the same time axis, in a neutral tone.
- **The raw readings,** day by day, as a table.
- One line on how it was read: "Only against your own usual, on this phone. Goes with, never causes."

## 5. What this needs underneath (from the code inventory)

The visual pieces are mostly there, but the twin doesn't hand its evidence to the screen yet.

- **Evidence payloads on knowledge lines (engine, harness tests).** `KnowledgeLine` carries only text and a counts
  string. `TwinInsight` already carries a `TwinEvidence` (points, marks, caption, a comparison series), so the gap is
  only on knowledge lines. The engines already compute what depth 2 needs and throw it away:
  - practice/sleep pairs;
  - the older and newer halves;
  - the leg-recovery episodes;
  - best vs. other game factor values;
  - bedtime spread.

  Extend the existing `TwinEvidence` with groups, n and whether the halves agree, then attach it to `KnowledgeLine`.
  Don't create a second type. This is the biggest piece
  of work and the most important one: without it, depth 2 would be decoration.
- **One band model.** It must expose each metric's own threshold from the same function the engine uses: sleep is
  short at usual − 1 h; resting HR is raised at usual + max(3 bpm, 5 %). A generic ± spread would light marks the
  engine calls normal. "Usual and spread over the last N days, minimum M" is computed in five places (`HeartSignals`,
  `TwinKnowledge`, `HealthSummary`, `PushUpLoad`, `ReadinessEngine`). Make one Foundation helper, read by every chart,
  so a band always means the same thing.
- **Long heart series per device.** `HeartStore` keeps 100 days per device, but the Health views fetch about 28 days
  and have no band. The Recovery reading reads `HeartStore` directly.
- **Chart grammar (SwiftUI, one file).** Four shared pieces, so every depth draws the same way:
  - `BandGlyph` (the bullet);
  - `BandChart` (line or bars, plus the band, plus the scrubber);
  - `DotStrip`;
  - `PairedDots`.

  Today there are about 15 separate charts. `HealthChart` already has the `RuleMark` usual and the scrubbing to start
  from.
- **Body stage.** Reuse `TrainingBodyView` (`BodyFigureCanvas` is private in it; open it up) with
  `Generated/MuscleMapPaths.swift`, and `TwinWeek`'s leader lines and columns. `TwinWeekView`
  already proves the layout. Turning to the back stays a Y flip with depth for hierarchy only (no fake 3D).
- **Population values to remove,** found in the inventory, which break the rule "no population value is shown":
  - `TwinTrends.sleep` marks nights under 8 h;
  - `TwinAnalysis.sleepBase` needs an average of 8 h or more;
  - `HealthMetric.dailyGoal` uses WHO's 60 minutes.

  These change to the athlete's own usual. The owner should confirm the `sleepBase` strength, which currently praises
  8 h+.

**Not built, on purpose:**
- gauges, rings or dials for values with no real maximum (they imply a score);
- any 0–100 figure, "body age" or "pace of aging";
- an acute:chronic ratio or a risk word for load (rule A28; we say it in hours);
- push notifications for outliers;
- colour changing with the body's state;
- a monospaced telemetry face;
- looping scans.

## 6. Steps if the owner says go

Feasibility notes:
- **Zoom transitions:** the app targets iOS 17. `navigationTransition(.zoom)` needs iOS 18, so wrap it in
  `#available` with a dissolve fallback.
- **Small charts:** glyphs and strips are drawn with `Canvas`/`Path`. Swift Charts are used at depths 1 and 2 only, for
  scrolling performance.
- **Accessibility:** no chart has an `AXChartDescriptor` today, and `HealthChart` is hidden from VoiceOver. D24 is new
  work.
- **Removing the WHO goal:** `HealthChart` draws `goal ?? usual`, so removing it also changes that line.

1. **A high-fidelity mockup that follows these rules.** It uses the real anatomy paths, irregular realistic data with
   gaps, all three depths, and the zoom between them. The owner judges the look before any app code. This replaces the
   first mockup.
2. **Engine:** the band model and evidence payloads on knowledge lines (harness tests), plus removing the population
   values.
3. **Chart grammar:** `BandGlyph`, `BandChart`, `DotStrip`, `PairedDots`, with accessibility descriptors.
4. **Depth 0:** the new page (stage, slots, three questions, knowledge with dot strips).
5. **Depths 1 and 2:** reading screens and evidence screens, zoom transitions, haptics.

Each step: implement → independent review → fixes → push → CI → TestFlight.

## 7. Sources

**Products**
- **INSTR-OURA:** Instrument's case study for the Oura app (progressive disclosure; three visual levels).
  https://instrument.com/work/oura-app
- **OURA-24:** Oura's Oct 2024 redesign (Vitals against your own baseline). https://ouraring.com/blog/new-oura-app-experience/
- **OURA-25:** Oura's Nov 2025 redesign ("One Big Thing"). https://ouraring.com/blog/new-app-design/
- **WHOOP:** the new WHOOP home screen. https://www.whoop.com/thelocker/the-all-new-whoop-home-screen
  - **925** *(secondary)*: a breakdown of WHOOP's design. https://www.925studios.co/blog/whoop-design-breakdown
  - **WHOOP-BRAND:** WHOOP's brand guide.
    https://developer.whoop.com/assets/files/WHOOP%20-%20Brand%20&%20Design%20Guidelines-bdea3554e94b4ea09e68695b1e8dc8e7.pdf
- **VITALS:** Apple's Vitals app (typical range; flags when two or more metrics are outside it). https://support.apple.com/120142
- **GARMIN-HRV:** Garmin HRV Status (baseline band; no status for about three weeks).
  https://www8.garmin.com/manuals/webhelp/GUID-BD965919-30AA-4EB5-95D7-A899658C50EB/EN-US/GUID-9282196F-D969-404D-B678-F48A13D8D0CB.html
- **GARMIN-TR:** Garmin Training Readiness (contributing factors).
  https://www8.garmin.com/manuals/webhelp/GUID-64328278-25D1-45C2-BF05-6EC0CFD000D0/EN-US/GUID-C21BE0C8-A08E-4DA1-B6C6-2E0E2DDDB372.html
- **GENTLER:** Gentler Streak (Apple Design Award 2024; the Activity Path band).
  https://developer.apple.com/news/?id=3m0ht22s and https://apps.apple.com/us/app/gentler-streak-workout-tracker/id1576857102
- **BEVEL** *(secondary)*: overlays in Bevel. https://screensdesign.com/showcase/bevel-health-performance
- **STRAVA-AI:** a review of Strava's AI insights, showing confident errors.
  https://www.cyclingweekly.com/news/strava-says-its-new-ai-feature-is-not-a-novelty-but-i-think-its-pointless
- **FLIGHTY:** Apple's Behind the Design on Flighty ("boringly obvious"; departure boards). https://developer.apple.com/news/?id=970ncww4
- **HALIDE:** Apple's Behind the Design on Halide (a teaching camera). https://developer.apple.com/news/?id=wezczlc6
- **NOTHING:** the evolution of Nothing OS (its dot-matrix identity scaled back for readability).
  https://nothing.community/d/61774-nothing-os-evolution
- **F1-TYRES:** why F1's tyre-wear graphic misleads.
  https://www.autosport.com/f1/feature/9696/why-f1-misleading-tyre-graphic-is-better-than-you-think
- **NOTBORING:** Apple Design Awards 2022 ((Not Boring) apps). https://developer.apple.com/design/awards/2022/

**Film UI makers**
- **HANSEN:** interview with Jayse Hansen ("all the graphics had a purpose"; negative space; "a bunch of circles and
  random text"). https://www.pushing-pixels.org/?p=7447
- **COLERAN:** interview with Mark Coleran (film UI "is not an interface"; composition is what transfers).
  https://www.pushing-pixels.org/?p=18414
- **TERRITORY:** interview with David Sheldon-Hicks of Territory Studio.
  https://www.pushing-pixels.org/2014/08/07/the-craft-of-screen-graphics-and-movie-user-interfaces-interview-with-david-sheldon-hicks-of-territory-studio.html
- **GMUNK / OBLIVION:** an evaluation of Oblivion's interface design (dot grid; red only for alerts).
  https://fuzzymath.com/blog/evaluating-interface-design-of-oblivion
- **NOESSEL-HUD:** a breakdown of the Iron Man HUD. https://scifiinterfaces.com/2015/07/01/iron-man-hud-a-breakdown/
- **NOESSEL-1P:** the Iron Man HUD's first-person view (cryptic labels; layering).
  https://scifiinterfaces.com/2015/07/21/iron-man-hud-1-person-view/
- **SUBSTACK-HUD:** designing a real HUD ("start with no animation").
  https://spatialandimmersivedesign.substack.com/p/designing-a-real-hud-heads-up-display

**Information design**
- **SHNEID:** Shneiderman 1996, "overview first, zoom and filter, details on demand".
  https://webspace.science.uu.nl/~telea001/uploads/VACourse/Shneiderman96.pdf
- **NNG-PD:** NN/g on progressive disclosure. https://www.nngroup.com/articles/progressive-disclosure/
- **NNG-CLUTTER:** NN/g on clutter in charts. https://www.nngroup.com/articles/clutter-charts/
- **FURNAS / COCKBURN:** a survey of focus + context views.
  https://www.microsoft.com/en-us/research/wp-content/uploads/2008/01/cockburn-ComputingSurveys09.pdf
- **TUFTE:** sparkline theory and practice. https://www.edwardtufte.com/notebook/sparkline-theory-and-practice-edward-tufte/
- **FEW-BULLET:** the bullet graph. https://en.wikipedia.org/wiki/Bullet_graph
- **STOKES:** Stokes et al., IEEE VIS 2023 (readers prefer heavily annotated charts). https://vis.csail.mit.edu/pubs/vis-text-balance
- **KAY:** Kay et al., CHI 2016 (dot plots for lay readers on mobile). https://idl.uw.edu/papers/when-ish-is-my-bus
- **REFACTORING-UI:** "Labels are a last resort". https://www.refactoringui.com/previews/labels-are-a-last-resort
- **MATERIAL-DARK:** Material Design's dark theme. https://m2.material.io/design/color/dark-theme

**Apple**
- **HIG-CHARTS:** https://developer.apple.com/design/human-interface-guidelines/charting-data
- **HIG-DARK:** https://developer.apple.com/design/human-interface-guidelines/dark-mode
- **HIG-MOTION:** https://developer.apple.com/design/human-interface-guidelines/motion
- **WWDC22-110340** (Design an effective chart): https://developer.apple.com/videos/play/wwdc2022/110340/
- **WWDC22-110342** (Design app experiences with charts): https://developer.apple.com/videos/play/wwdc2022/110342/
- **WWDC23-10037** (chart selection and scrolling): https://developer.apple.com/videos/play/wwdc2023/10037/
- **WWDC24-10145** (zoom transitions): https://developer.apple.com/videos/play/wwdc2024/10145/
- **WWDC21-10122** (accessibility for charts): https://developer.apple.com/videos/play/wwdc2021/10122/
- **SENSORY** (`sensoryFeedback`): https://developer.apple.com/documentation/swiftui/view/sensoryfeedback(_:trigger:condition:)
- **LIQUID-GLASS** (WWDC25 219): https://developer.apple.com/videos/play/wwdc2025/219/
- **NNG-GLASS:** NN/g, "Liquid Glass Is Cracked, and Usability Suffers in iOS 26".
  https://www.nngroup.com/articles/liquid-glass/

## 8. Second-opinion review (2026-12-02) — wins over the text above

**Already folded in above:**
- Depth 0 no longer brings back the three question charts. The owner put them one level down; they are now three
  doors.
- The full list of what the Twin page order requires is kept.
- The stage absorbs `TwinWeekView`.
- The band uses the engine's own thresholds.
- Colour lights only on sleep and recovery, and only when the engine's sign fires.
- Recovery at depth 0 is marked as a proposal for the owner, with a no-watch fallback.
- `TwinEvidence` already exists and is extended, not duplicated.
- iOS 17 fallbacks.
- `Canvas` for small charts.
- 13 pt minimum, 44 pt targets, and a list layout at large text sizes.

**Also from the review:**
- **One hero:** the hero sentence is the lit text and the aura sits behind the body. The 56–64 pt figure in D17 is for
  depth 1 only.
- **One time format:** use the twin's own "7 h 40 min".
- **Paired plots:** the best vs. other games plots follow the T-rules. They need ≥10 rated games, they are drawn only
  while the pattern holds before the last 3 cases, and they never show a direction that invites less sleep or heavier
  legs before games.
- **Pain** is never drawn in the training heat on the body.
- **The signature moment** is the stage persisting: tapping a slot zooms the body into that region, and the reading
  assembles around it (focus + context on one object). This is better than a generic pushed sheet. It also means a
  strict alignment grid: slot columns at fixed x positions and leader lines ending at exact anatomical anchors.
- **The data-arrival moment** plays at most once per new data, not on every open.
- **Haptics:** a selection haptic while scrubbing only. Drop the firm impact on open.
- **Upper-body sports** may need an upper-body slot. Decide in the mockup.

## 9. Owner decisions (2026-12-02)

- **The Recovery word on the body (chest slot) is OK** at depth 0. This reverses the 2026-11-27 rule that put it one
  level down. Without a watch, the slot uses the check-in's readiness word.
- **`TwinAnalysis.sleepBase`** changes from "average 8 h or more" to "steady around your own usual". This finishes
  removing population values from the twin.
- **Next step:** a high-fidelity mockup that follows these rules, at https://claude.ai/artifact/NcnqUgiRjjLTy19BKjzqGE
  (private to the owner).
