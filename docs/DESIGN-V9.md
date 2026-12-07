# Design V9: light, misty, dotted

The owner sent 14 reference shots on 2026-12-07: a half-marathon running app concept with a glowing athlete,
pastel cards and dotted footprints. Their brief: "Redesign the whole App after these pictures… the foot graphic: put
the twin overview into the exact same style… really think through how to do it the smartest way possible."

## What the reference does

| Element | In the shots | What it does for the reader |
|---|---|---|
| Canvas | Pale lilac-grey (≈ #ECEBF1), a white bloom high up, soft colour light low down | Calm and airy. The cards carry all the colour. |
| Hero figure | A white, glowing athlete, blurred into the canvas | Says "this is about you" without a photo. |
| Aura cards | Squircles (~34 pt radius) with a soft vertical pastel gradient: lemon, lilac to violet, coral to magenta, slate to green. A smoky haze on the top edge, fine film grain, a bright inner edge, a soft drop shadow | Each card has one colour and one job. The haze and grain make it read as a lit object, not a flat fill. |
| Numbers | Very large and thin ("21K", "171", "29.60"), with a small light unit beside them ("SPM", "KM") | The number is the message; the unit stays quiet. |
| Labels | Small, light, sentence case ("Cadence", "Contact time") | They name things and step back. |
| Dot language | Footprints drawn as halftone dots; dotted crosshair guides with small end nodes; dotted arcs (the HRV tile); dotted gauges | One drawing language for data, so it all reads as one instrument. |
| Glass pucks | A frosted lens with a bright rim and a white centre dot, on the points that matter (heel and toe pressure, route position) | Shows exactly where to look. One accent colour, lemon, marks a lit point. |
| Controls | Round glass icon buttons in a side rail; frosted day pills with a check puck; a charcoal "Next step →" pill | Glass for everything you can press; one dark pill for the action. |

## How it maps to AthleteOS (the smart way: tokens first, screens follow)

The app has about 70k lines of SwiftUI, and CI is the only compiler. Redrawing each screen by hand would take weeks and
drift apart. Instead, V9 changes what every screen already reads:

1. **Dynamic ink.** Every ink token (`AppTheme.ink`, `secondaryText`, `fill`, `hairline`, `accent`, `onAccent`…) has a
   light value and a dark value. The app runs in the light scheme. A dark aura card sets the dark scheme on its own
   content (`AuraCard`, `environment(\.colorScheme, …)`), so the same token reads near-black on the mist and white on a
   violet card. The dark V8 design used white as its ink, so about 300 hard-coded whites became `AppTheme.ink`.
   That one change carries the light redesign into every screen.
2. **Aura tones keep their jobs, with new colours.**
   - Training is lemon (the run card).
   - Body is lilac to violet (the footprint and HRV cards).
   - Mind is coral to magenta (the oscillation card).
   - Games are slate to green (the contact-time disc).
   - Calm is frosted glass.

   Lemon is a light card with dark ink; the others are dark cards with white ink. Each tone also has a small mark colour
   that works on both surfaces (mustard, violet, magenta, green on the mist).
3. **Glass for everything pressable.** Secondary and quiet buttons, chips, choice rows and round icon buttons are frosted
   glass with a bright edge. The primary button is the charcoal pill. The tab bar is a glass pill with a charcoal capsule
   on the open tab.
4. **One dot language** (`DesignV9.swift`):
   - `HalftoneAnatomy` and `HalftoneFigure` draw the body as a staggered dot grid. Each dot knows the muscle under it,
     so the training heat is shown by dot size and strength, with the hardest work in the lemon spark.
   - `GlassPuck` is the lens.
   - `DottedPath` / `DottedGuide` are the guides with end nodes.
5. **The twin is the footprint card.** The stage is a lilac aura card with the halftone body and a dotted crosshair
   (down the middle, across the hips). The four readings are pinned by dotted guides to glass pucks on the body. The
   values are thin 26 pt numbers. A lit reading turns its puck's centre and its value lemon, with a still ring.
   - Every body map in the app (the week view, muscle training, the reading zoom) uses the same halftone, because
     `TrainingBodyView` draws it.
   - The three boxes under the stage are small aura tiles in their area's tone (Performing lemon, Changing lilac,
     Mind coral), like the reference's HRV and body tiles.
6. **Type.** Headlines and questions drop to regular weight, section labels to medium. Big figures of 48 pt and up are
   thin, smaller ones light. Units are small and regular.

## Rules (V9)

- The canvas is the mist (`MistBackground`), never black. The Watch stays dark and keeps its V8 card colours (on hold).
- Colour lives in aura cards and only where it has a job. Several tiles in one place are fine when each is a different
  kind (the twin's three boxes). Never two cards of the same tone side by side for decoration.
- Use the ink tokens, never `Color.white`/`.black` for text, lines or fills. Exceptions:
  - glass highlights and edges (white by nature);
  - a camera overlay (the jump test);
  - the printable report;
  - QR codes.
- A drawing on a dark card sets the dark scheme on itself, so tokens resolve white.
- One accent, the lemon spark (`AppTheme.spark`), and only for a lit point: a lit reading or the hardest-worked dots.
  It never fills a button.
- Dots are for data (halftone, guides, sparkline points). Never decorative dot patterns.
- Nothing loops (the twin boxes' rotation stays the owner's one exception). The stage builds once per new reading:
  the heat fades onto the halftone, the guides draw, the pucks settle. Reduce Motion skips all of it.

## Component pass (design audit, 2026-12-07)

- Contrast on the mist:
  - `secondaryText` is ink at 0.68 and `quietText` ink at 0.62. Headline soft words are ink at 0.52.
  - On a dark card, `secondaryText` is white at 0.85 and `quietText` white at 0.75.
  - Every tone colour's light value is text-safe (4.5:1 or better): mustard #7A6200, green #177A42, cyan #0E6F88,
    magenta #A8336F, amber #8A5A00, danger #C02626.
  - `mutedText` is only for disabled controls and decoration.
- The app tint is charcoal (`AppTheme.accent`), so system controls (toggles, date pickers, links, the cursor) are
  charcoal, never mustard or green.
- Chosen answers:
  - Rows and answers (`OptionRow`, the check-in `ScaleList`, chips) are glass. The chosen one gets the brighter plate,
    an ink edge and a check puck (`CheckPuck`).
  - Compact value grids (effort 0–10, weekday circles, ratings) keep the charcoal fill: one tap, one glyph, no room for
    a puck.
- Buttons and controls:
  - Charcoal is for the action, the tab bar's open tab, the segment thumb and those compact grids.
  - One segmented switch, `SegmentSwitch`: a glass track and a charcoal thumb that slides.
  - Toolbar ✕ is a 36 pt glass circle; toolbar ✓ is a charcoal circle. Both sit in a 44 pt target.
  - Compact pills (`.primaryCompact`, `.secondaryCompact`) for actions inside cards. Quiet buttons are 44 pt high.
- Tiles:
  - The Workout week tiles and Home's glance tiles are glass. Today's week tile is the selected plate.
  - The past keeps full contrast; only its words step back.
  - Glance values are thin 28 pt numbers.
- `Tag`: ink text, with a dot and a wash in its colour.
- The rest ring's track is a ring of dots.

## Rhythm (owner, 2026-12-07: "uneven spacing and stuff like this is all over the app … everything really thought through")

Every distance, size and radius comes from one scale (`Space`, `Layout`, `Radius` in `DesignV9.swift`). A number
outside the scale needs a reason in a comment next to it (an optical correction, a drawing's own geometry).

- **Spacing scale**: 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 (`Space.xxs … Space.xxxl`). No 3, 5, 6, 7, 10, 14, 18, 22, 26, 28.
  Exceptions: 0 and 1–2 pt inside a tightly set number/unit pair or a hairline.
- **Page margin**: 20 on every screen, sheet and flow (`Layout.page`, `.pageMargins()`). Never 16, 18, 24 or 28.
- **Page rhythm**: title block → first section 24 (`Space.xl`); section → section 32 (`Layout.section`); a section's
  title → its content 12; cards/rows/tiles of one section 12 apart; a footer (help text, privacy, delete) 40 above.
- **Inside cards**: every card (glass or aura) has 20 inside (`Layout.card`) on all sides; compact tiles (glance tiles,
  week tiles, grid tiles, rows in a list card) 16 (`Layout.tile`). Groups inside a card 16 apart; a text pair (title →
  detail, number → label) 4; meta lines 8.
- **Radii**: card 28 (`Radius.card`, aura cards too), tile 20 (`Radius.tile`: a tile in a grid or nested in a card),
  control 14 (`Radius.control`: text fields, option rows, value cells), small 8 (marks, bars), capsules for pills and
  chips. A nested surface is always rounder-to-tighter: card 28 → tile inside it 20 → control 14.
- **Top bars**: a custom popup or flow starts with `SheetTopBar` (✕ or ‹ left, a progress bar or a centred title, at
  most one round button right), 44 pt round buttons (`CircleIconButton`, `ConfirmCircleButton`). A navigation-bar
  popup uses `CloseToolbarItem` / `ConfirmToolbarItem` (on iOS 26 the bar's own glass, our glyph inside). Never a
  second ✕, never a "Cancel"/"Done" text button next to a ✕.
- **Titles**: a page title is `ScreenTitle` (34 regular); a question in a flow is `QuestionTitle` (30 medium) — every
  one-question page, whatever flow it is in; a section is `SectionHeader` (22 medium); a card's title 20 medium
  (`.scaledFont(size: 20, weight: .medium, relativeTo: .title3)`); a row title 17 medium; body `.body`; details
  `.subheadline` in `secondaryText`; meta `.footnote`/`.caption` in `quietText`. Eyebrows above card titles are
  `.footnote` medium in `secondaryText`, sentence case.
- **Rows**: a list card's rows share one leading edge for the glyph (28 pt column) and one for the text; a hairline
  divider starts at the text's edge, never under the glyph; rows at least 56 pt tall; the chevron is `.footnote`
  medium in `secondaryText`.
- **Bottom action**: full width, `Layout.page` from the sides, `Layout.actionBottom` (16) above the safe area;
  secondary text actions under it centred, 44 pt tall.
- **Grids**: equal columns, equal gaps (12), cells the same height in a row; no orphan in the last row when the
  count allows (0–10 effort: 0–5 over 6–10 with 6 equal columns, or one row that fits).
- **Alignment**: text inside a card starts at the card's padding; nothing hangs 2–4 pt off the shared edge; numbers
  and their units share a baseline; icons are optically centred on the first text line.
