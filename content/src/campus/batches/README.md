# Campus expansion batches

One file per subcategory. Each exports
`{ sources: [], claims: [], visuals: [], lessons: [] }` and is merged by `../all.js`.
Run `npm test` and `node scripts/campus-status.mjs` from `content/` after a change; the content
build refuses to run while the validator reports a problem.

## What a finished lesson has (validator-enforced unless `publish: 'draft'`)
opening → explanation(s) → a worked example or visual → evidence (or `evidenceNotApplicable: '<why>'`
when the lesson is a skill or heuristic with no study behind its claims) → a decision scenario
with feedback on every choice (at least one `best`) → retrieval (think, then reveal) → an optional
reflection (never saved) → closing. Depth fits the topic, not a word count.

## Kinds of writing, kept apart (`class`)
- `original_writing`: our teaching. No numbers.
- `illustrative`: made-up athletes and situations. Says so where it shows numbers.
- `empirical` / `guidance`: an evidence block citing claims. **Every number in it must appear in a
  cited claim or its source record.** Say what was studied, in whom, and the limit.
- `product_rule`: how ATHLE works (pain → stop and get checked, check-in, Tell ATHLE).
- Heuristics are original writing and say they are a rule of thumb.

## Sources (never invented)
Each source is checked against its own abstract or full text (PubMed / Europe PMC / the publisher):
authors, year, title, DOI, design, population, the exact numbers used. Unknown counts are `null` with a
reason (`not_reported`, `not_extracted`, `not_applicable`, `approximate_only`), never 0. A claim's
`participantCount` must match its source. Never fabricate an interval, an N or a review state; when the
abstract doesn't give it, leave it out (`intervalMissing`).

Source id ranges, so files never collide (base batch uses E001–E099):

| File | Ids |
|---|---|
| nutrition | E100–E139 |
| supplements | E140–E179 |
| substances | E180–E209 |
| sleep | E210–E249 |
| body-signals | E250–E289 |
| digital | E290–E319 |
| psychology | E320–E379 |
| long-term | E380–E419 |
| training-science | E420–E479 |
| injury-anatomy | E480–E529 |
| tactics | E530–E559 |

## Old lessons
An old short lesson (Swift, `app/Shared/Sources/CampusLessons*.swift`, `CampusContent.swift`) is upgraded
in place: same `id`, `replaces: id`, `revision: 2`, a `changeSummary`. The athlete keeps it as learned.
Keep what was right in the old text; fix what wasn't. A new concept gets a new id that no lesson uses.

## Publishing
Nutrition, supplements, substances, pain and emergency lessons are written fully but stay
`publish: 'held_domain_review'` until an outside domain review has really happened. Never set
`reviewState: 'domain_reviewed'` without one.
