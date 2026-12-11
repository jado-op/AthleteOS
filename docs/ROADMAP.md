# ATHLE roadmap

First proposed 2026-09-26 (61 items). Rewritten 2026-12-11 to show the real state: almost every item is built.
What's left waits on Apple, Google, an outside review or the owner. The launch dates live in `docs/LAUNCH-ROADMAP.md`.

## Still open

**Waiting on Apple**
- App Store review of 1.0 (submitted 2026-12-08 with the ATHLE Pro subscriptions). While it is in review,
  App Store Connect takes no new metadata or screenshots.
- #52 team codes: Apple only issues offer codes once the app is live and the subscription is approved
  (then `asc-team-codes.yml`). Creator codes (10 %, `asc-creator-code.yml`) the same; the wording of the
  renewal price for creators is still to be written.
- #54 product page A/B tests: only on a live app.

**Waiting on an outside review**
- Campus: 37 full lessons (nutrition, supplements, alcohol/nicotine, pain, emergency) are written and
  source-checked but held until a real domain review; until then the app shows the old short lessons for
  27 of these concepts and nothing for 10. No lesson has had an outside expert review yet.
  Live numbers: `docs/CAMPUS-STATUS.md`.

**Waiting on the owner**
- Fitbit / Pixel Watch: the Google Health connection is built but hidden until the build has an iOS OAuth
  client (`GOOGLE_HEALTH_CLIENT_ID` in `app/project.yml`); more than 100 test users need Google's review.
- #61 off-machine backups: nightly encrypted backups and uptime checks run; the Blomp login for the
  off-machine copy is still missing.
- App privacy labels: entered by hand in the App Store Connect web UI (no API).

**Not checked lately** (built in parts, no full pass since V9)
- #48 a full VoiceOver and Dynamic Type pass on every screen.
- #50 iPad layout.
- #53 onboarding that shows value before sign-in.

## On hold or not doing (owner's decisions)
- Apple Watch app (#14 and everything else on the Watch): on hold, it only has to keep compiling.
- #22 filmed or AI technique videos: could teach wrong form.
- #47 more app languages: English for now (Tell ATHLE reads German and Spanish).
- #30, #31 meal logging and hydration reminders: no nutrition tracking; nutrition stays learning only.
- #51 free trial on the yearly plan: replaced by the intro offer ($0.99/month for 3 months).
- Garmin direct: no usable API; Garmin Connect writes to Apple Health.

## Built

| Area | Items |
|---|---|
| Version 3 | 1 first name · 2 training experience changes the plan · 3 movement prep · 4–5 Campus rewritten (full lessons, calm reader) · 6–7 text cuts, no PRO badges · 8–9 store texts and screenshots |
| Wearables and Health | 10 Health workouts as training load · 11 practice from the watch · 12 heart rate and effort · 13 bedtime from sleep and schedule · 15 Live Activity for a running workout · Google Health for Fitbit/Pixel |
| Training quality | 16 progressive overload · 17 deloads · 18 warm-up in every workout · 19 plan from the free time · 20 season phases · 21 back after pain · 23 1,020 catalogue items |
| Daily loop | 24 quiet reminders · 25 week review · 26 rest and frozen days never break the streak · 27 test goals · 28 new bests · 29 widgets and the Lock Screen morning card |
| Recovery | 32 game-day fuel briefing · 33 tournament and travel mode |
| Team, coach, parents | 34 coach dashboard (with consent) · 35 coach workouts · 36 one-way announcements · 37 parent email · 38 athletic trainers |
| Campus | 39 lessons recommended from the day and the twin · 40 read aloud · 41 your-position lessons · 42 review questions in the evening |
| Progress and data | 43 test progress · 44 season review · 45 printable report · 46 recruiting profile |
| Reach and business | 49 kg/lb everywhere · 55 rating prompt after a good moment · 56 on-phone counts only |
| Reliability | 57 MetricKit crash reports · 58 offline daily loop test · 59 CI keeps building after errors · 60 snapshot tests · 61 uptime monitoring |
