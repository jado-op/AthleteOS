import express from 'express';

/**
 * §20/§21: the privacy policy, terms and support pages App Review requires
 * and the app's Me tab links to. Plain server-rendered HTML — no tracking, no
 * third-party scripts, no fonts from anywhere else, matching the app's own
 * "no third parties" rule.
 */

export const UPDATED = '18 November 2026';

function page(title, body) {
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title} — AthleteOS</title>
<style>
  :root { color-scheme: light dark; --bg: #f4f4f6; --card: #fff; --ink: #111; --muted: #6e6e73; }
  @media (prefers-color-scheme: dark) { :root { --bg: #000; --card: #1c1c1e; --ink: #fff; --muted: #9a9aa0; } }
  body { margin: 0; background: var(--bg); color: var(--ink); font: 16px/1.55 -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif; }
  main { max-width: 720px; margin: 0 auto; padding: 32px 20px 64px; }
  h1 { font-size: 34px; margin: 0 0 4px; letter-spacing: -0.02em; }
  .updated { color: var(--muted); margin: 0 0 24px; }
  section { background: var(--card); border-radius: 24px; padding: 20px 22px; margin: 0 0 16px; box-shadow: 0 4px 12px rgba(0,0,0,.05); }
  h2 { font-size: 19px; margin: 0 0 8px; }
  p, li { color: var(--ink); opacity: .9; }
  ul { padding-left: 20px; margin: 8px 0; }
  a { color: var(--ink); }
  nav { display: flex; gap: 16px; margin-bottom: 28px; font-weight: 600; }
  nav a { text-decoration: none; color: var(--muted); }
</style>
</head>
<body><main>
<nav><a href="privacy">Privacy</a><a href="terms">Terms</a><a href="support">Support</a></nav>
<h1>${title}</h1>
<p class="updated">Last updated ${UPDATED}</p>
${body}
</main></body></html>`;
}

export const PRIVACY_BODY = `
<section><h2>The short version</h2>
<p>AthleteOS is a training app for athletes aged 13 and up. We collect the minimum needed to keep your training plan and history safe across devices. We never sell your data, never show ads, never use third-party analytics or trackers, and never share anything with anyone.</p></section>
<section><h2>What we store</h2>
<ul>
<li><strong>Your Apple sign-in identifier</strong> — the anonymous ID Apple gives us. We never request your name or email.</li>
<li><strong>Your date of birth</strong> — only to keep training age-appropriate and to confirm you are 13 or older.</li>
<li><strong>Your training data</strong> — your sport, position, season dates, equipment, games, logged sessions and sets, and effort ratings.</li>
<li><strong>Your daily check-ins</strong> — sleep, soreness, energy and stress scores, and the readiness result calculated from them.</li>
<li><strong>Your app progress and settings</strong> — Campus lessons, test results, day status, practice days and reminder times — so they come back on a new phone.</li>
<li><strong>Your private notes, encrypted</strong> — evening reflections, season goals, pain notes and your Academy twin (interview answers, briefings read, performances you added) are encrypted on your phone before they are backed up, with a key kept in your own iCloud Keychain. Our server stores them only in a form it cannot read. In the Academy, <strong>Delete twin</strong> deletes the twin's backup from our server for real.</li>
<li><strong>Calendar links you connect</strong> — the link to a team or school calendar, so your phone can read games, practices and exams from it.</li>
<li><strong>Teams you join</strong> — the nickname you choose and which team you're in. A coach whose team you join sees your nickname, whether you checked in, your readiness band and how many workouts and minutes you logged that week. Never anything you wrote.</li>
<li><strong>Workouts you share</strong> — when you share a workout with a code, its name and exercises are stored under that code, and anyone who has the code, link or QR code can open it. Nothing else about you is attached. Stop sharing it any time, or delete your account.</li>
<li><strong>Health shared with your team</strong>, only if you turn it on for that team (off by default) — the days you reported pain, where (for example "knee") and how much, and when training was paused after a head injury and when it resumed. Your coach and the team's athletic trainer can see it; nothing you wrote is shared. Turning sharing off for every team deletes what we kept.</li>
<li><strong>Team announcements</strong> — short messages your coach sends to the team (one-way, no replies).</li>
<li><strong>A parent's email address</strong>, if you add one — used only to send that parent this week's numbers every Sunday, after they confirm the address. Every email has a link to stop it; removing the address in the app deletes it.</li>
<li><strong>A parent summary link</strong>, if you make one — a private link to a page with this week's numbers (training, sleep, check-ins, upcoming games — dates only — and Campus and Mindset counts; never anything you wrote). You can switch it off at any time.</li>
<li><strong>Push notification token</strong>, if you allow notifications and are in a team — the device token Apple gives your phone and which kinds of team updates you muted, so we can send you team updates (workouts from your coach, announcements, notes). Your daily reminders are scheduled on your phone and need no server. Logging out or deleting your account removes the token.</li>
<li><strong>Training together</strong> — when you start or join a workout with friends by code, we store the workout, the nickname you choose and how many exercises you have done, so the others can see it. It is deleted after a day.</li>
<li><strong>Coach dashboard sign-ins</strong> — to sign in on a computer, the browser shows a QR code and you approve it in the app. We store the browser and computer type (for example "Chrome on Mac") so you can recognise it, and when it was approved or denied. The sign-in request is deleted within about an hour and the computer stays signed in for at most 12 hours.</li>
</ul></section>
<section><h2>What we never collect</h2>
<ul><li>Your name, email address, phone number, contacts or photos. Jump-test videos are filmed and measured on your phone and never uploaded.</li>
<li>Your location.</li>
<li>Advertising identifiers, or any data for advertising or marketing.</li></ul></section>
<section><h2>Apple Health</h2>
<p>If you allow it, the app reads what your watch, band and phone write to Apple Health (sleep and its stages, heart rate, resting heart rate, heart-rate variability, activity such as steps and exercise minutes, workouts and their routes, and measurements such as VO2 max, blood oxygen, respiratory rate, temperature and body weight) to pre-fill your check-in, adapt your plan and show your health insights in the app, and writes your finished workouts back to Apple Health. AthleteOS connects to no watch or band maker directly: Apple Health is the only way this data comes in. Hours slept are stored with your check-in; everything else is only used on your phone and never sent to our server. Health data is used only inside the app to support your training. It is never used for advertising, never shared with third parties, and never sold.</p></section>
<section><h2>Microphone and speech</h2>
<p>If you turn on talking during a workout ("that was heavy", "skip", "done"), the app uses the microphone and Apple's speech recognition on your phone only. No audio or transcript leaves your phone, nothing is recorded or kept, and it stops when the workout ends.</p></section>
<section><h2>Using the app without an account</h2>
<p>If you continue without an account, everything stays on your device and nothing is sent to our server. Signing in with Apple later backs it up.</p></section>
<section><h2>Under 16 in the EU</h2>
<p>If you are under 16 and live in the EU, the EEA or Switzerland, AthleteOS works on your phone only until a parent agrees: no account, backup, team or parent summary, and nothing about you is sent to our server. When you ask a parent, we store their email address and their answer, send them one email that explains what we store, and delete the request if it is not used. A parent's yes is kept with your account and deleted with it; a parent can withdraw it on the same page at any time.</p></section>
<section><h2>Reports and messages</h2>
<p>If you report content, we store what you reported and when, linked to your account, to review it; deleting your account deletes your reports. Messages sent through the Support page are stored with the email address you give, only to answer you.</p></section>
<section><h2>Where your data lives</h2>
<p>Everything is stored on your device first and works offline. When you are online it is backed up to our own server so it survives a new phone. The server is operated by the developer; no third-party processors are used.</p></section>
<section><h2>Deleting your data</h2>
<p>You can delete your account at any time in the app: <strong>Me → Delete account</strong>. This permanently deletes your account and every check-in, session, set, plan, game, backup, team membership, shared workout, shared health note, return-to-play step, report, training-together workout, push token, parent link and parent email stored on our server, revokes Sign in with Apple, and removes the copy on your device. Our nightly server backups are encrypted and kept for at most 30 days, so a deleted account is gone from them within 30 days. It is free and never behind a subscription. <strong>Me → Log out</strong> backs everything up and removes it from the device without deleting your account.</p></section>
<section><h2>Not medical advice</h2>
<p>AthleteOS provides general training information. It never predicts injury, diagnoses anything, or clears anyone to return to play — its concussion page explains the usual steps and says a doctor decides. Always follow your coach, athletic trainer or doctor.</p></section>
<section><h2>Changes</h2><p>If this policy changes, the new version will be posted here with a new date.</p></section>
`;
const PRIVACY = page('Privacy Policy', PRIVACY_BODY);

export const TERMS_BODY = `
<section><h2>Who can use the app</h2><p>You must be at least 13 years old. If you are under 18, use the app with the knowledge of a parent or guardian.</p></section>
<section><h2>Training information, not medical advice</h2>
<p>Plans, readiness suggestions, coaching messages and nutrition lessons are general information. They are not medical advice and do not replace your coach, athletic trainer, doctor or a registered dietitian. Stop exercising and tell an adult if something hurts. You train at your own discretion.</p></section>
<section><h2>Subscriptions</h2>
<p>Some features require AthleteOS Pro (monthly or yearly). Prices are shown in the app in your currency before you buy. Payment is charged to your Apple ID at confirmation of purchase. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period; your account is charged for renewal within 24 hours before the end of the period. Manage or cancel any time in your App Store account settings. An introductory price, when offered, applies once to new subscribers and is followed by the regular price. The daily check-in, your plan and all three kinds of workout, logging, the Apple Watch app, safety features, daily Campus lessons, sport guides and teams are free.</p></section>
<section><h2>Community rules</h2>
<p>Nicknames, team and workout names and coach notes can be seen by other people. There is no tolerance for objectionable content or abusive users: no insults, hate, harassment, sexual content, or anything you wouldn't say in front of your team. Names are checked when you save them. You can report a name, team or shared workout, and leave a team at any time; reports are reviewed within 24 hours, objectionable content is removed and accounts that break these rules are closed.</p></section>
<section><h2>Your content</h2><p>Your training data belongs to you. You can export it from Me → Export my data, and delete it at any time.</p></section>
<section><h2>Acceptable use</h2><p>Don't attempt to access other people's data, interfere with the service, or reverse-engineer it for that purpose. Follow the community rules above.</p></section>
<section><h2>Contact</h2><p>Questions or problems: use the form on the <a href="support">Support page</a>.</p></section>
<section><h2>Availability</h2><p>The app is designed to work offline. The backup service is provided as-is and may occasionally be unavailable.</p></section>
`;
const TERMS = page('Terms of Use', TERMS_BODY);

export const SUPPORT_BODY = `
<section><h2>Getting started</h2>
<p>Pick your sport and position, set your season and practice days, and do the two-tap morning check-in. Your workouts are built around your practices, games and exams — and you can change any of them.</p></section>
<section><h2>Common questions</h2>
<ul>
<li><strong>Do I need an account?</strong> No — tap "Continue without an account". Sign in with Apple any time in Me → Account to back up, join a team and share workouts.</li>
<li><strong>Where are my workouts?</strong> The Workout tab: after practice, gym day, and stretching &amp; mobility. "See it" shows a workout, "Change it" lets you swap exercises.</li>
<li><strong>My workout is lighter today.</strong> Your check-in was below your normal, so it was eased. You can switch back to the full version on the Workout tab.</li>
<li><strong>How do I add a game or practice?</strong> The Progress tab → Schedule &amp; events, or connect your team's calendar link.</li>
<li><strong>How do I join my coach's team?</strong> Me → My team → enter the code, or open the link or QR code your coach sent.</li>
<li><strong>How do I report someone?</strong> Teams and shared workouts have a Report button, and you can leave a team at any time.</li>
<li><strong>Does it work offline?</strong> Yes. Everything is saved on your phone and backs up next time you're online.</li>
<li><strong>How do I delete my account?</strong> Me → Delete account. It deletes everything, immediately.</li>
<li><strong>How do I cancel Pro?</strong> iPhone Settings → your name → Subscriptions.</li>
</ul></section>
<section><h2>Contact us</h2>
<p>Write to us here — we read every message and reply within a few days if you leave your email address.</p>
<form method="post" action="support/messages">
<p><label>Your email (optional)<br><input type="email" name="email" autocomplete="email" style="width:100%;font:inherit;padding:10px;border-radius:12px;border:1px solid #999"></label></p>
<p><label>Message<br><textarea name="message" rows="6" required minlength="5" style="width:100%;font:inherit;padding:10px;border-radius:12px;border:1px solid #999"></textarea></label></p>
<p><button type="submit" style="font:inherit;font-weight:700;padding:12px 22px;border-radius:999px;border:0;background:#111;color:#fff">Send</button></p>
</form></section>
`;
const SUPPORT = page('Support', SUPPORT_BODY);

export function legalRouter() {
  const router = express.Router();
  const send = (html) => (_req, res) => {
    res.set('Cache-Control', 'public, max-age=3600');
    res.type('html').send(html);
  };
  router.get('/privacy', send(PRIVACY));
  router.get('/terms', send(TERMS));
  router.get('/support', send(SUPPORT));
  return router;
}
