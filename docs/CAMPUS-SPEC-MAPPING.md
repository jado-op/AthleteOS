# Campus specification → app: how it maps, what's done, what isn't

The owner's Campus Master Specification (December 2026) asks for 156 lesson concepts across the
existing four sections and eleven subcategories, an evidence layer that keeps research, guidance,
made-up examples, our own writing and heuristics apart, native visuals, and links to the twin,
the plan, the check-in and the reflection. This file says how that landed in the code and what is
still open. Live numbers per concept: `docs/CAMPUS-STATUS.md` (generated; a test fails when stale).

## Where things live
| Piece | Place |
|---|---|
| Sources, claims, visuals (first batch) | `content/src/campus/sources.js`, `claims.js`, `visuals.js` |
| The 18 worked manuscripts (first batch, reference examples) | `content/src/campus/lessons-mind.js`, `lessons-body.js` |
| Expansion, one file per subcategory | `content/src/campus/batches/*.js` (rules: `batches/README.md`) |
| The 156 concepts, objectives, transfer questions, old-lesson mapping | `content/src/campus/curriculum.js` |
| Validator (structure, numbers, safety, completeness) | `content/src/campus/validate.js`, run by `npm test` and the build |
| Status per concept | `content/scripts/campus-status.mjs` → `docs/CAMPUS-STATUS.md` |
| Bundled pack | build → `app/Shared/Sources/Generated/CampusPackContent.swift` (canonical JSON + sha256) |
| Decoding, lookups, review questions, "Updated" tracking | `app/Shared/Sources/CampusPack.swift` |
| Reader (blocks, evidence drawer, charts + tables, scenarios, retrieval, reflection, safety, sources) | `app/Shared/Sources/CampusReader.swift` |
| Recommendation that explains today's plan | `LessonPicker` (`CampusToday.swift`): plan reasons from `TodayEngine.decision` |
| Tests | `content/test/campus.test.js`, `app/StudentAthleteTests/Sources/CampusPackTests.swift` (engine harness) |

## Decisions taken while mapping (reversible)
- **No duplicates, history kept.** A manuscript that teaches what an old lesson teaches becomes that
  lesson's next revision (same id, `replaces`, revision ≥ 2, a change summary). The athlete keeps it as
  learned; the reader says "Updated: …" once if they learned the older version. New concepts get new ids.
- **Old short lessons stay** until their full manuscript exists; they are counted as "implemented, old
  short lesson", never as fully authored.
- **Held, not hidden by accident.** Nutrition, supplement, substance, pain and emergency lessons are
  written fully but kept out of the pack until an outside domain review has happened; the older lesson
  stays visible in the meantime.
- **Reflections are never saved** (a private scratch field), so no new journaling store or privacy surface.
- **The daily allowance is unchanged:** a new lesson counts when finished; replays and revisits are free.
- **Campus explains the plan, never changes it.** The recommendation reads the plan's own reasons.

## Not done yet (honest list)
- **All 156 concepts are fully authored and source-checked** (2026-12-09, second session finished the last 42
  in the same batches). 37 are held for an outside domain review (nutrition, supplements, substances, pain,
  emergency); where a held lesson upgrades an old one, the old short lesson stays visible until the review.
- **No outside expert or domain review** has happened for any lesson. "Source-checked" means numbers were
  checked against the source's own abstract or text.
- The specification's companion files (package README, JSON appendices, schemas, chart data) weren't in
  the repository; the mapping was built from the specification text itself.
- **The pack is served signed** (owner, 2026-12-09): the backend serves `/packs/campus/manifest.json` (an
  Ed25519 signature over the manifest text: release, schema, sha256, size) and `/packs/campus/pack.json`;
  the app checks signature → limits → size and sha256 → decodes, keeps the last pack, and uses a downloaded
  pack only when its release is higher than the bundled one (`content/src/campus/release.json`, raised by the
  build; commit it). Private key: `backend/secrets/campus-signing.pem` on the server only. Not built:
  revocation stubs (§7.10) — a withdrawn lesson needs a new release.
- Done since: the library shows "Updated · read the new version" for a learned lesson with a newer full
  version; sleep and body-signals lessons end with "See your sleep / recovery in your twin" (the reading,
  one level down); lessons route to the check-in through their `checkin` route. Not built: an evening-
  reflection entry point per lesson.
