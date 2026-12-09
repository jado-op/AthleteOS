# Launch and growth roadmap (owner, 2026-12-09)

From the owner's "Athle launch and growth roadmap" (planning date 9 December 2026, January–April 2027).
The dates are working targets that depend on product readiness: **if a quality gate fails, the next
promotion stage moves — exposure never grows on an unreliable app.**

| Stage | Dates (2027) | What happens | Quality gate before the next stage |
|---|---|---|---|
| Test launch | 11–24 Jan | A small invited athlete group; watch the whole daily journey, Campus included | The core training loop works; privacy and offline checks pass; major pilot problems fixed |
| Public launch + creator pilot | 25 Jan–7 Feb | Public App Store release; a few small/medium fitness and high-school creators, each with their own subscription code | Onboarding, payment, code redemption and support work; no known critical bug in the main journey |
| Expand what works | 8 Feb–7 Mar | More promotion only through creators whose audiences really use the app, step by step | New athletes come back and do meaningful things; acquisition cost fits the subscription economics; support stays manageable |
| Coach-focused press | 8 Mar–5 Apr | Interviews and stories pitched to outlets read by high-school and college coaches | Credible examples of athlete use, reviewed content, honest product claims; each outlet's audience verified |

Illustrative weekly active athletes (planning checkpoints, **not** a forecast, downloads, accounts or
subscribers): 25 (11 Jan) → 75 → 150 → 300 → 500 → 800 → 1,100 (5 Apr), two-week steps.

## Active athlete — how it is counted
An athlete with at least one meaningful training or learning action in the previous seven days, counted
inside the existing privacy rules, with no new tracking: `backend/src/scripts/activeAthletes.js`
(on the server: `docker compose exec api node src/scripts/activeAthletes.js [weeks]`). It counts accounts
with a synced workout session, a check-in, or Campus progress backed up in the week, and prints numbers only.
Blind spots, on purpose: under-16s in the EU/EEA/CH without a parent's yes send nothing up; Health and
told workouts stay on the phone; Campus progress keeps only its latest write (older weeks count training
and check-ins only). No analytics SDK, no per-user funnel.

## Creator codes
One App Store offer code per creator with a custom code they can say out loud:
`asc-creator-code.yml` (dispatch: code, offer, product, limit, days) → `tools/asc.mjs creator-code`.
Offer: `free:ONE_MONTH` (a free period) or `pay:0.99:3` (a reduced price for N periods); new subscribers
only; it prints the redemption link to share (`apps.apple.com/redeem?…&code=MAYA`). In the app: Paywall →
"Redeem a code" (Apple's sheet). Judge a creator by continued use and net subscription value (App Store
Connect offer-code reports + the active count), never redemptions alone.
**Decided (owner, 2026-12-09): 10 % off** (`pct:10`, the workflow's default): the monthly plan for its first 3
months, the yearly plan for its first year, new subscribers only, then the normal price. Still to word: how a
creator states the renewal price. While 1.0 and the subscriptions are still in review, App
Store Connect may refuse new offer codes; then make them once the app is live.

## After every stage
Review repeat user problems, onboarding failures, support demand (`SupportMessage`, the inbox script) and
content corrections; keep fixing. Weak retention or reliability → pause wider promotion and fix the cause.
