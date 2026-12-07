# Motion with a purpose: research and plan (2026-12-07)

Owner's ask: "make the app look really nice by adding for example moving objects, but only if they have a
purpose — do your research first." This doc is the research, the rules that follow from it, and the plan. It keeps
the owner's earlier motion rules (2026-11-30: motion only answers a tap or data arriving, nothing loops; the twin's
three boxes are the one exception; Reduce Motion drops movement).

## What the sources say

1. **Apple HIG, Motion** — add motion purposefully, not for its own sake; gratuitous motion distracts and can make
   people feel disconnected or physically uncomfortable. Feedback motion follows the gesture; brief, precise feedback
   beats prominent animation; never make people wait for an animation; pair motion with haptics so it isn't the only
   signal. ([HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion),
   [HIG Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback))
2. **NN/g, Animation purpose** — animation is most often right as subtle feedback for microinteractions, not to
   delight; it helps people build a mental model (where did this come from, where did it go); it must be unobtrusive,
   brief and subtle; parallax usually costs more than it gives.
   ([Animation purpose](https://www.nngroup.com/articles/animation-purpose-ux/),
   [Microinteractions](https://www.nngroup.com/articles/microinteractions/))
3. **Material motion** — three jobs: *informative* (relationships, what's possible, what happened), *focused*
   (draws attention to what matters, no noise), *expressive* (marks the few moments that matter). When a card opens
   into its detail, a **container transform** keeps it one object; Google's study found people preferred it.
   ([Material motion](https://material.io/design/motion),
   [Container transform research](https://m2.material.io/blog/motion-research-container-transform))
4. **Health apps (Oura, WHOOP)** — motion keeps spatial context while moving between depths (glance → trend →
   detail); the calm is deliberate: no celebratory step-goal animations, the athlete looks at data rather than
   reacting to it. ([Instrument: Oura](https://www.instrument.com/work/oura-app),
   [WHOOP breakdown](https://www.925studios.co/blog/whoop-design-breakdown))
5. **Attention research** — motion in the periphery triggers an orienting response even when it isn't wanted; looping
   motion keeps pulling the eye; slow fades are the least distracting. ([Peripheral awareness, Georgia Tech](https://repository.gatech.edu/entities/publication/2c5ad11d-4d8f-45e4-8420-4c63d77686a9),
   [In-vehicle animations](https://openaccess.cms-conferences.org/publications/book/978-1-964867-24-3/article/978-1-964867-24-3_60))
6. **Accessibility (WCAG 2.3.3)** — motion started by an interaction must be possible to turn off unless essential;
   vestibular triggers are scroll-linked motion, parallax, large moving areas; honour the system's Reduce Motion.
   ([WCAG 2.3.3](https://www.w3.org/WAI/WCAG21/Understanding/animation-from-interactions))
7. **SwiftUI craft** — springs keep continuity (also when a gesture hands over velocity); bounce 0 is the default,
   small bounce (≈0.15) only for something that "lands"; `duration`/`bounce` replace hand-tuned values. Many moving
   marks belong in one `Canvas` driven by `TimelineView`, at a low rate when motion is slow; over-invalidating views
   costs battery. ([Animate with springs](https://developer.apple.com/videos/play/wwdc2023/10158/))

## Rules for AthleteOS

- **Every movement answers one of four questions**: *where did this come from / go* (orientation), *did my tap work*
  (feedback), *what changed* (data arriving, cause → effect), *where do I look* (one focus point). If it answers none,
  it doesn't move.
- **One-shot, never loops** (owner rule). Exceptions only where time itself is the content: a running clock or rest
  ring, the breathing guide, the twin's three boxes.
- **Short**: feedback 0.15–0.25 s, transitions 0.3–0.45 s, a reveal ≤ 0.8 s. Never blocks a tap.
- **Springs, bounce 0**; a small bounce (0.15) only for an object landing in place (a check, a saved set).
- **Haptic with it** where it confirms an action (already: Start, pick, rest end).
- **Small areas**: no full-screen motion, no parallax, nothing tied to scrolling.
- **Reduce Motion**: movement becomes a cross-fade or nothing; information never depends on the motion.
- **No decoration**: no floating particles, confetti, looping glows or blobs. Celebration stays calm (a check that
  lands, a number that rolls).

## Plan (in order of value)

1. **Cards open into what they are** (container transform, iOS 18 `navigationTransition(.zoom)`, iOS 17 a plain
   sheet): Home's glance tiles → twin / games hub / training calendar; the today card → its preview; Campus's
   continue card → the lesson; a twin box → its changes list. *Orientation*: the detail is the card, grown.
2. **The plan visibly reacts to the athlete**: after a check-in, Tell or Edit week, the rows of today's card that
   changed slide in place (removed rows fade out, new ones rise, the minutes roll) and a one-line "Changed: …"
   fades in. *Cause → effect*: the answer moved the plan.
3. **Question flows move along one axis**: next question slides in from the trailing edge, back from the leading
   edge (shared axis), the progress bar grows with it. *Orientation* in a multi-step flow.
4. **Pressed surfaces respond**: glass rows, tiles and pills dip to 0.97 with a quick spring while pressed (the
   primary pill already darkens). *Feedback* that the tap landed, before the next screen comes.
5. **Charts draw once in time's direction**: a line chart's line draws left → right (0.6 s) the first time it shows,
   its last point lands with the spark ring. *Data arriving*, and it reads like a timeline.
6. **Live workout set saved**: the saved set's segment fills and the next set's values slide up into the card; a new
   best is the one place the spark ring pulses once. *What changed* + *where to look*.
7. **The twin body takes the week's training**: after a workout is logged, the next time the twin shows, the trained
   regions' dots fade up from the outline (already the stage reveal, extended to the week view and Home's body tile).

Not planned on purpose: background particles or animated mist, scroll parallax, animated gradients on cards, idle
"breathing" buttons, celebratory confetti, a heartbeat that pulses at the athlete's heart rate (a loop with no
action to take).

## Done (2026-12-07)

- Plan 4: every `.plain` row, tile and card button is `.pressable` (0.97 + dim, spring without bounce; Reduce Motion
  keeps only the dim).
- Plan 1 (first step): the twin's three boxes zoom into their list of changes, like the readings into theirs
  (`zoomSource` / `zoomDestination`, generic over the id).
- Plan 5: `drawIn()` on the twin reading chart, the twin week's number charts and Health's detail line — drawn once,
  left to right, 0.7 s.
- Plan 5 (more): the exercise progress, performance, benchmark and test-detail line charts draw in the same way.
- Plan 3: in the morning check-in and the evening reflection only the question moves; the bar and the button stay
  still (`questionFlowHost` / `questionFlowPage`: each page keeps their room and hands what they say to the host, which
  draws the current step's; the progress bar grows with the step). Other one-page flows keep their own bar.
- Plan 6 already holds: a saved set's segment fills (0.4 s), the set ring steps, the values roll (`numericText`) and a
  new best gives the done haptic between sets.
- Plan 1 (rest): Home's body tile zooms into the check-in and its game tile into the games hub (only when opened from
  the tile — the zoom source is the thing tapped); the today card's workout preview grows out of the card; Campus's
  Continue card grows into the lesson. The body and week tiles that switch tabs keep the tab switch (a tab can't zoom).
- Plan 2: after a sheet closes (check-in, Tell, day status, hub…), if today's workout changed, the plan's rows that
  went fade out, new ones rise in (8 pt), the minutes roll, and one quiet line says "Changed: Legs → Upper body" /
  "Changed: 45 → 30 min" (VoiceOver announces it). Only within 10 s of an input — engine reshuffles stay silent.
- Plan 7: the twin stage replays its reveal when the week's heat changed (a logged workout), so the trained regions
  arrive on the resting body; the week view fades the heat onto the resting halftone as its lines draw.

