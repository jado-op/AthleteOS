# App Privacy answers for App Store Connect

Apple has no API for the App Privacy section, so the owner enters these by hand
(App Store Connect → the app → App Privacy → Edit). They follow the privacy policy
(`backend/src/routes/legal.js`, `PRIVACY_BODY`) and what the server really stores
(`backend/prisma/schema.prisma`). Re-check this page whenever either changes.

**Do you or your third-party partners collect data from this app?** Yes.
No third parties: no analytics, ads or crash SDKs (crash reports stay on the phone, MetricKit).

For every type below:
- **Used for tracking?** No. (Nothing is ever used for tracking; answer "No" to tracking everywhere.)
- **Linked to the user's identity?** Yes, except where marked: it is stored under the Sign in with Apple account.
- **Purpose:** App Functionality only. Never Third-Party Advertising, Developer's Advertising,
  Analytics, Product Personalization (in Apple's sense: that means ads/recommendations of products) or Other.

Data is collected only after Sign in with Apple. Without an account, nothing leaves the phone.

| Apple category → type | What it is in AthleteOS | Linked |
|---|---|---|
| Health & Fitness → **Health** | Daily check-ins (sleep, soreness, energy, stress, readiness band); pain reports and head-injury pauses shared with a team only if the athlete turns it on; encrypted backups of reflections and pain notes (the server can't read them, but they are still collected) | Yes |
| Health & Fitness → **Fitness** | Sport, position, season, logged sessions, sets, effort, games, practice logs, test results | Yes |
| Contact Info → **Email Address** | A parent's email, only if the athlete adds one (weekly summary). Support-form email, if someone writes in | Yes |
| Identifiers → **User ID** | The anonymous Sign in with Apple identifier | Yes |
| Identifiers → **Device ID** | The push-notification device token (to send reminders and team announcements) | Yes |
| User Content → **Other User Content** | Team nickname, shared workouts (name + exercises), reports of content | Yes |
| User Content → **Customer Support** | Messages sent through the support page | Yes |
| Other Data → **Other Data Types** | Date of birth (age check, age-appropriate training); calendar links the athlete connects | Yes |
| Purchases → **Purchase History** | The App Store subscription status (Pro until …), from Apple's server notifications | Yes |

**Not collected — leave unticked:** Name, Phone Number, Physical Address, Other Contact Info,
Precise or Coarse Location (routes are read from Health on the phone only, never uploaded),
Sensitive Info, Contacts, Emails or Text Messages, Photos or Videos (jump videos stay on the phone),
Audio Data (speech recognition in the workout runs on the phone), Gameplay Content, Browsing History,
Search History, Advertising Data, Crash Data, Performance Data, Other Diagnostic Data, Product Interaction,
Payment Info, Credit Info, Other Financial Info, Sensitive Info.

**Apple Health data itself** (heart rate, HRV, sleep stages, steps, workouts…) is read on the phone and is
not backed up to the server (`health.` keys are never synced). Don't tick it as collected unless that changes.

Before release, compare with `PRIVACY_BODY` again: anything stored on the server must be in both.
