import { APP_STORE, DASHBOARD, TESTFLIGHT, appStoreButton, phoneShot } from './parts.mjs';
import { SPORT_VENUE, VENUES } from './world.mjs';

export const SPORTS = ['Archery', 'Badminton', 'Baseball', 'Basketball', 'BMX', 'Boccia', 'Bowling', 'Climbing', 'Color Guard', 'Competitive Dance / Drill', 'Competitive Cheer / Spirit', 'Cross Country', 'Strength & Conditioning Team', 'Cycling', 'Disc Golf', 'Equestrian', 'Esports (Physical Conditioning)', 'Fencing', 'Field Hockey', 'Flag Football', 'Football', 'Goalball', 'Golf', 'Gymnastics', 'Ice Hockey', 'Indoor Track & Field', 'Judo', 'Lacrosse', 'Marching Band (Physical Conditioning)', 'Mountain Biking', 'Netball', 'Orienteering', 'Pickleball', 'Powerlifting', 'Racquetball', 'Rifle', 'Rowing / Crew', 'Rugby', 'Sailing', 'Skateboarding', 'Skiing', 'Snowboarding', 'Soccer', 'Softball', 'Spikeball (Roundnet)', 'Squash', 'Step / Dance Team', 'Surfing', 'Swimming', 'Table Tennis', 'Team Handball', 'Tennis', 'Track & Field', 'Triathlon', 'Ultimate (Frisbee)', 'Unified Sports', 'Volleyball', 'Water Polo', 'Weightlifting', 'Wrestling'];

const esc = (s) => s.replace(/&/g, '&amp;');

// The big sentence: <b>…</b> stays white, the rest is dimmed (the app's Headline).
const say = (size, html, tag = 'h2') => `<${tag} class="say ${size}"><span>${html.replace(/<b>/g, '</span>').replace(/<\/b>/g, '<span>')}</span></${tag}>`;

const tile = (dot, title, text) => `<div class="tile reveal"><h3>${dot ? `<i class="dot ${dot}"></i>` : ''}${title}</h3><p>${text}</p></div>`;
const rows = (items) => `<dl class="rows">${items.map(([t, d]) => `<div class="reveal"><dt>${t}</dt><dd>${d}</dd></div>`).join('')}</dl>`;
const list = (items, cls = '') => `<ul class="list ${cls}">${items.map((t) => `<li><span>${t}</span></li>`).join('')}</ul>`;
const faq = (items) => `<div class="faq">${items.map(([q, a]) => `<details class="reveal"><summary>${q}</summary><div>${a}</div></details>`).join('')}</div>`;
const shot = (name, alt, tone = '', eager = false) => `<div class="stage ${tone} reveal">${phoneShot(name, alt, eager)}</div>`;

const cta = (title = '<b>Your season,</b> planned around you.', text = 'Free to download. The check-in, your plan, every workout and Campus lessons every day stay free.') => `
<section class="band tight cta"><div class="wrap"><div class="aura training reveal">
  ${say('l', title)}
  <p class="lede">${text}</p>
  <div class="ctas">${appStoreButton()}<a class="btn" href="/features/">How it works <span class="arrow">→</span></a></div>
</div></div></section>`;

// ---------------------------------------------------------------- Home
export const home = {
  path: '/',
  title: 'AthleteOS — Training built around your real life',
  description: 'AthleteOS is the training app for student athletes 13+: one plan built around your practice, games, school and sleep, a digital twin that learns you, and Campus lessons that teach you why.',
  body: `
<section class="hero">
  <div class="wrap">
    <div>
      <p class="kicker"><i class="dot training"></i>For student athletes 13+</p>
      ${say('xl', '<b>Train around</b> your real life.', 'h1')}
      <p class="lede">Practice, games, exams, a short night. AthleteOS decides today's training once, around all of it, and tells you why.</p>
      <div class="ctas">${appStoreButton()}<a class="btn" href="#loop">How it works <span class="arrow">→</span></a></div>
      <p class="hero-note">iPhone · Works with any watch through Apple Health · No ads, no tracking</p>
    </div>
    <div class="stage">${phoneShot('workout', "AthleteOS Workout tab: today's training, how long it takes and why", true)}</div>
  </div>
</section>

<div class="sports-band" aria-hidden="true"><div class="sports-track">${[0, 1].map((copy) => `<div${copy ? ' aria-hidden="true"' : ''}>${SPORTS.map((s) => `<span>${esc(s)}</span>`).join('')}</div>`).join('')}</div></div>

<section class="band tight" id="loop"><div class="wrap">
  <p class="quote reveal">Prepare in the morning. Perform at practice and in the gym. Reflect in the evening. <span>Tomorrow adapts.</span></p>
  <div class="loop reveal" style="margin-top:56px">
    <div><b><i class="dot body"></i>Prepare</b><p>A morning check-in, one question at a time. On a usual day it's one tap.</p></div>
    <div><b><i class="dot training"></i>Perform</b><p>Strength after practice, a gym day, conditioning or mobility. Whatever today calls for.</p></div>
    <div><b><i class="dot mind"></i>Reflect</b><p>The evening asks about the day you actually had: the game, the practice, your body.</p></div>
    <div><b><i class="dot game"></i>Adapt</b><p>Hard practice, a game tomorrow, a short night. The next plan already knows.</p></div>
  </div>
</div></section>

<section class="band"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot training"></i>Workout</p>
    ${say('l', '<b>One plan.</b> Everything reads it.')}
    <p class="lede">Home, the Workout tab and the Lock Screen all show the same decision. Change the week and every day says what moved and why.</p>
    ${list(['<b>Edit week:</b> tap a day you can\'t train, add a game, and the week rebuilds around it.', '<b>Gym by focus:</b> upper, legs, core or full body in 30, 60 or 90 minutes, or let it pick.', '<b>Talk mid-workout:</b> "that was heavy", "two more", "skip". Any pain word stops the exercise.', '<b>The week behind it:</b> runs, rides, games and push-ups count toward what your legs and shoulders can take.'])}
  </div>
  ${shot('live', 'A live AthleteOS workout: one exercise, the set and a single action', 'calm')}
</div></section>

<section class="band"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Academy</p>
    ${say('l', '<b>A twin</b> that learns you.')}
    <p class="lede">Your digital twin reads your own check-ins, games, sets, sleep and evenings and says what it has learned. Every line shows its evidence. Never a score.</p>
    ${list(['<b>How are you performing, changing, thinking:</b> three questions, answered with your data.', '<b>Compared only with you:</b> your usual sleep, your usual resting heart rate, your best games.', '<b>It changes the plan</b> only toward more rest, and says so.', '<b>Yours alone:</b> never shown to coaches, parents or teammates. Encrypted before backup.'])}
  </div>
  ${shot('twin', 'The AthleteOS digital twin: a body lit by the week, with sleep, recovery and training readings', 'mind')}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="figures reveal">
    <div><b class="num">60</b><span>sports, in their own words: race, match, meet, round</span></div>
    <div><b class="num">1,000+</b><span>exercises and drills, each with a how-to</span></div>
    <div><b class="num">~100</b><span>short Campus lessons, plus long reads</span></div>
    <div><b class="num">0</b><span>ads, trackers or scores from your wellness data</span></div>
  </div>
</div></section>

<section class="band"><div class="wrap">
  <div class="head reveal">${say('l', '<b>Three tabs.</b> One job each.')}</div>
  <div class="shot-row">
    <figure class="reveal">${phoneShot('home', 'AthleteOS Home: the day, what is next, and three glance tiles')}<figcaption>Home: the day and the next step</figcaption></figure>
    <figure class="reveal">${phoneShot('workout', "AthleteOS Workout: today's training and the week")}<figcaption>Workout: today and this week</figcaption></figure>
    <figure class="reveal">${phoneShot('twin', 'AthleteOS Academy: the digital twin')}<figcaption>Academy: your twin</figcaption></figure>
    <figure class="reveal">${phoneShot('campus', 'AthleteOS Campus: lessons, long reads and your sport')}<figcaption>Campus: learn why</figcaption></figure>
  </div>
</div></section>

<section class="band"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Schedule</p>
    ${say('l', '<b>Your calendar</b> writes the plan.')}
    <p class="lede">Connect a team, school or phone calendar once. Games, practices and exams come in by themselves.</p>
    ${list(['<b>Practice cancelled?</b> It becomes a gym day.', '<b>Exam week?</b> Two shorter gym sessions at most.', '<b>Game Saturday?</b> Heavy legs stay early in the week.', '<b>Sick or away?</b> One tap and the plan backs off, then eases you back in.'])}
  </div>
  ${shot('schedule', 'AthleteOS schedule: practice days, team and school calendars, usual game start', 'body')}
</div></section>

<section class="band"><div class="wrap">
  <div class="head center reveal">${say('l', '<b>Safety first.</b> Private by design.')}</div>
  <div class="tiles">
    ${tile('danger', 'It never plays doctor', 'Pain means stop and get checked. A head knock pauses training, and a doctor decides when you are back.')}
    ${tile('', 'No diet culture', 'No calorie counting, no food log, no weight goals. Fuel is something you learn about, not something you track.')}
    ${tile('', 'No ads. No tracking.', 'No ad SDKs, no analytics companies, nothing sold. Apple Health data stays on your phone.')}
  </div>
  <div class="ctas" style="justify-content:center"><a class="btn" href="/safety/">How we keep athletes safe <span class="arrow">→</span></a></div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Good to know.</b>')}</div>
  ${faq([
    ['Is AthleteOS free?', 'Yes. The check-in, your plan, every workout, logging, safety, three new Campus lessons a day, sport guides and teams are free. The Academy is free during the beta. <a href="/pricing/">AthleteOS Pro</a> adds the workout editor, unlimited lessons, your whole history and more.'],
    ['Who is it for?', 'Middle school, high school and college athletes from 13 up, in any of 60 sports, with a full gym or nothing but a park.'],
    ['Which watches work?', 'Any watch or band that writes to Apple Health: Apple Watch, Garmin, Polar, Suunto, Fitbit, Oura, WHOOP and others. AthleteOS reads Health; it never sends that data to a server.'],
    ['Does it replace my coach?', 'No. It works with your coach and fills the gap between practices. If you join your coach\'s team, you see exactly what they will see before you say yes.'],
    ['Do I need an account?', 'No. Everything works on your phone. Sign in with Apple when you want a backup, a team or the parent summary.'],
  ])}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- How it works
export const features = {
  path: '/features/',
  title: 'How it works',
  description: 'How AthleteOS works: a morning check-in, one plan built around practice, games and school, workouts that adapt, an evening reflection, a digital twin that learns you, and Campus lessons.',
  body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker">How it works</p>
  ${say('xl', '<b>Everything</b> between practices.', 'h1')}
  <p class="lede">Three pillars in one loop: the workout builds you, Campus teaches you, the reflection lets tomorrow adapt.</p>
</div></section>

<section class="band tight"><div class="wrap">
  <div class="pillars">
    <div class="tile reveal"><h3><i class="dot training"></i>Workout</h3><p class="q">What should I do today?</p><p>A session built around practice, games, the season and how you feel, with the reason it looks this way.</p></div>
    <div class="tile reveal"><h3><i class="dot mind"></i>Academy</h3><p class="q">What should I understand about me?</p><p>Your twin reads your own data and finds what holds you back. Campus teaches the why.</p></div>
    <div class="tile reveal"><h3><i class="dot body"></i>Reflection</h3><p class="q">How should tomorrow adapt?</p><p>The evening follows the day you had. What you say moves tomorrow's plan.</p></div>
  </div>
</div></section>

<section class="band" id="morning"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Morning</p>
    ${say('l', '<b>Decided</b> before you look.')}
    <p class="lede">The plan is ready when you wake up, on Home and on your Lock Screen. The check-in asks one question at a time and only what's different today.</p>
    ${list(['<b>Pain and illness are always asked.</b> Everything else defaults to your usual, marked as such.', '<b>Your body signs:</b> resting heart rate, heart rate variability, breathing and wrist temperature from Health, each against your own usual.', '<b>Two signs together</b> bring a calm question, never an alarm. Your answer moves the plan, never the heart data alone.'])}
  </div>
  ${shot('checkin', 'The AthleteOS morning check-in: one question at a time', 'body')}
</div></section>

<section class="band" id="training"><div class="wrap">
  <div class="head reveal">
    <p class="kicker"><i class="dot training"></i>Training</p>
    ${say('l', '<b>Workouts</b> that fit the day.')}
  </div>
  <div class="tiles">
    ${tile('training', 'After practice', 'A short strength dose when you have already trained with the team, away from the next game.')}
    ${tile('training', 'Gym day', 'Upper, legs, core or full body in 30, 60 or 90 minutes. Anchors hold for four weeks; accessories rotate.')}
    ${tile('mobility', 'Mobility', 'A quick wake-up before practice or an easy day when the legs need it.')}
    ${tile('', 'Your sport, your position', 'Only general exercises and drills of your own sport. Position drills only for your position.')}
    ${tile('', 'Effort, not failure', 'Every set has reps in reserve. New lifters and athletes coming back start shorter.')}
    ${tile('', '1,000+ exercises', 'Each with set-up, cues, common mistakes, easier and harder versions and an animated how-to.')}
  </div>
</div></section>

<section class="band" id="live"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot training"></i>In the gym</p>
    ${say('l', '<b>One exercise.</b> One action.')}
    <p class="lede">The live workout shows the set, the weight and one button. Rest runs a ring, timed holds run a clock, and every set can be undone.</p>
    ${list(['<b>Talk to it:</b> "too easy", "two more", "done". On-device speech only.', '<b>"Something hurts?"</b> is always one tap away and stops the exercise.', '<b>The week counts:</b> pushing vs pulling, runs and rides, and weekly sets keep the next session balanced.'])}
  </div>
  ${shot('gym', 'AthleteOS gym setup: choose upper body, legs, core or full body, or let it pick', 'training')}
</div></section>

<section class="band" id="schedule"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Schedule</p>
    ${say('l', '<b>Games, practice,</b> exams.')}
    <p class="lede">Paste the calendar link from your team app or school site, or pick a phone calendar. Everything after that is automatic.</p>
    ${list(['Works with TeamSnap, GameChanger, SportsEngine, school sites, Google and iCloud calendar links', 'A training calendar with four kinds and four colours: workout, practice, game, mobility', 'The past shows only what happened. The future shows what is planned.', 'Every sport in its own words: a race, a meet, a match, a round.'])}
  </div>
  ${shot('calendar', 'The AthleteOS training calendar: a month of workouts, practices and games', 'body')}
</div></section>

<section class="band" id="academy"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Academy</p>
    ${say('l', '<b>What I know</b> about you.')}
    <p class="lede">The twin writes short sentences about your body, training, games, mind and habits, each with the count it rests on. It waits until it is sure.</p>
    ${list(['<b>"Games leave you sore for a day — far more than training does."</b> With the evidence, every value.', '<b>"Goes with", never "causes".</b> A pattern has to hold now and before.', '<b>"Not right?"</b> hides a line. A monthly letter says what it learned.'])}
  </div>
  ${shot('know', 'AthleteOS: what the twin knows about you, with the evidence', 'mind')}
</div></section>

<section class="band" id="campus"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Campus</p>
    ${say('l', '<b>Learn</b> what makes you better.')}
    <p class="lede">About 100 short lessons in nine areas, long reads of about ten minutes, mental skills and a guide to your sport. Spaced review so it sticks.</p>
    ${list(['Training science, recovery, sleep, mindset, fuel, injury prevention and more', 'Long reads with chapters, your own chart, an example and one protocol to try', 'Three new lessons a day free; review is always free'])}
  </div>
  ${shot('campus', 'AthleteOS Campus: lessons, review and your sport', 'mind')}
</div></section>

<section class="band" id="evening"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Evening</p>
    ${say('l', '<b>The evening</b> follows the day.')}
    <p class="lede">After a game it asks how it went. After practice, how hard it was. On a rest day it asks less. Then it says tomorrow's plan.</p>
    ${list(['<b>Tell AthleteOS:</b> type "dry land was brutal" or "we won 3-1" and it proposes the change. Nothing happens until you confirm.', '<b>Health workouts count:</b> a run or a practice from your watch is asked about once, then it is training.', '<b>Competitions:</b> the next game, your own chance (never a prediction), and what to work on until then.'])}
  </div>
  ${shot('reflection', 'The AthleteOS evening reflection: how did practice go?', 'calm')}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- Coaches
export const coaches = {
  path: '/coaches/',
  title: 'For coaches & athletic trainers',
  description: 'AthleteOS for coaches and athletic trainers: a free readiness board from morning check-ins, a return-to-play log, announcements, private notes and workouts, on iPhone, iPad and the web.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker"><i class="dot game"></i>For coaches &amp; athletic trainers</p>
    ${say('xl', '<b>Know your team</b> before practice.', 'h1')}
    <p class="lede">Your athletes check in every morning. You see who is ready, who is tired and who didn't check in, without a group chat.</p>
    <div class="ctas"><a class="btn primary" href="${DASHBOARD}">Open the coach dashboard <span class="arrow">→</span></a><a class="btn" href="${APP_STORE}" rel="noopener">Get the app</a></div>
  </div>
  ${shot('coach', 'AthleteOS coach mode: create a team and share the code', 'game', true)}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('l', '<b>Code in.</b> Done.')}</div>
  <div class="tiles">
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">1</span></h3><p class="q">Create a team</p><p>In the app: Me → Coach mode → New team. You get a six-character code, a link and a QR code.</p></div>
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">2</span></h3><p class="q">Athletes join</p><p>They scan or type the code and see exactly what you will see before they say yes. No emails, no rosters.</p></div>
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">3</span></h3><p class="q">Watch the board</p><p>Morning check-ins fill the board, on your phone, an iPad on the sideline or the web dashboard.</p></div>
  </div>
</div></section>

<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('l', '<b>Free</b> for every coach.')}</div>
  ${rows([
    ['Readiness board', 'Today\'s readiness in words (never a number), a 14-day trend, missed check-ins, and training this week.'],
    ['Sideline mode', 'Full-screen tiles on an iPad or laptop that refresh every minute and keep the screen on.'],
    ['Announcements', 'One-way messages on every athlete\'s Home for 14 days. No replies, no chat to moderate.'],
    ['Private notes', 'A specific note to one athlete: one a week each on free, as many as you like with Pro.'],
    ['Send workouts', 'Pick exercises from the library and send them for a day; they appear ready to start. (Pro)'],
    ['CSV export', 'Download the week from the web dashboard for your own records.'],
  ])}
</div></section>

<section class="band" id="trainers"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot danger"></i>For athletic trainers</p>
    ${say('l', '<b>A return-to-play log</b> athletes see.')}
    <p class="lede">The coach makes an athletic-trainer code; you join with it. You see health, and only health, for athletes who chose to share it.</p>
    ${list(['<b>Pain reports:</b> where, how much, and how many days in the last two weeks', '<b>Training pauses</b> after a head injury, with the date', '<b>The return-to-play step</b> (1–6) with a note, shown in the athlete\'s app', '<b>History</b> of every recorded step'])}
    <p class="faint" style="margin-top:20px">You decide the step. AthleteOS only records it and never clears anyone to play.</p>
  </div>
  <div class="tile reveal">
    <p class="kicker" style="margin-bottom:6px">Return to play</p>
    <h3 style="font-size:28px">Jordan</h3>
    <p class="faint" style="margin-bottom:20px">Paused since Mon, Sep 28</p>
    <div class="mock">
      ${[[1, "Everyday activity that doesn't make symptoms worse", ''], [2, 'Light exercise', ''], [3, 'Sport-specific exercise', 'on'], [4, 'Non-contact training drills', 'off'], [5, 'Full-contact practice, after a doctor clears them', 'off'], [6, 'Back to games', 'off']]
    .map(([n, t, s]) => `<div class="row ${s}"><b class="n">${n}</b><span>${t}</span></div>`).join('')}
    </div>
  </div>
</div></section>

<section class="band tight"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker">Privacy for your athletes</p>
    ${say('l', '<b>They share</b> what they choose.')}
    ${list(['By joining, an athlete shares a nickname, check-in status, readiness word and how much they trained.', 'Health is <b>off by default</b>. Each athlete turns it on per team.'])}
    ${list(['Coaches never see notes, reflections, the twin or anything an athlete wrote.', 'No ads, no data sold, no third-party trackers.'], 'no')}
  </div>
  <div class="aura game reveal" style="--fx:85%;--fy:20%">
    <p class="kicker" style="color:rgba(255,255,255,.8)">Web dashboard</p>
    ${say('m', '<b>No password.</b> Ever.', 'h3')}
    <p style="margin-top:16px">Open the dashboard on any computer, scan the QR code with your iPhone and approve it in AthleteOS. You're signed in for 12 hours, and a photo of the screen can't sign anyone else in.</p>
    <a class="btn primary" href="${DASHBOARD}" style="margin-top:14px">Open the dashboard <span class="arrow">→</span></a>
  </div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Coaches ask.</b>')}</div>
  ${faq([
    ['What does it cost a coach?', 'Nothing for the readiness board, sideline mode, the web dashboard, announcements, notes and the athletic-trainer log. Sending workouts to the team is part of AthleteOS Pro. For a whole program, <a href="/support/">ask us about team codes</a>.'],
    ['How many athletes and teams?', 'Up to 80 athletes per team and 10 teams per coach, with up to 5 staff.'],
    ['Can athletes see each other?', 'No. Only the coach and athletic trainer see the board. Athletes see announcements and their own private notes.'],
    ['Do my athletes need Pro?', 'No. Everything a team needs from an athlete (the check-in, the plan, workouts you send) is free for them.'],
    ['Is it a medical tool?', 'No. It shows what athletes report and what the athletic trainer records. It never diagnoses, predicts injury or clears anyone to return to play.'],
  ])}
</div></section>
${cta('<b>Bring your team</b> onto one screen.', 'Download AthleteOS, open Coach mode, and give your athletes the code.')}`,
};

// ---------------------------------------------------------------- Parents
export const parents = {
  path: '/parents/',
  title: 'For parents',
  description: 'AthleteOS for parents: age-appropriate training for athletes 13+, a weekly numbers-only summary, no ads, no tracking, no diet culture, and safety rules that never play doctor.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker">For parents</p>
    ${say('xl', '<b>Training</b> that\'s right for their age.', 'h1')}
    <p class="lede">Your athlete gets a plan that respects school, sleep and a growing body. You get a weekly summary and a clear picture of what the app does and doesn't do.</p>
    <div class="ctas">${appStoreButton()}</div>
  </div>
  ${shot('parent', 'AthleteOS parent summary settings', 'calm', true)}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="tiles">
    ${tile('', 'Age-appropriate', 'Exercises carry a minimum age. New lifters start short; every set stops with reps in reserve, nothing is maxed out.')}
    ${tile('', 'No diet culture', 'No calorie counting, no food log, no weight-loss goals, no body measurements.')}
    ${tile('body', 'School and sleep first', 'Exam weeks get fewer, shorter sessions. A short night means no heavy legs the next day.')}
    ${tile('danger', 'Head injury rules', 'A head knock pauses training. The return-to-play steps are explained, and a doctor decides, never the app.')}
    ${tile('', 'No ads, no tracking', 'No advertising, no analytics companies, no data sold. It works without an account.')}
    ${tile('', 'Rest never breaks anything', 'No guilt, no leagues, no levels. A day off is part of the plan.')}
  </div>
</div></section>

<section class="band tight"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>The weekly summary</p>
    ${say('l', '<b>In the loop,</b> not in their diary.')}
    <p class="lede">Your athlete adds your email in the app (Me → Parent summary). You confirm once, then get a short email every Sunday. One link stops it.</p>
    ${list(['Workouts and minutes trained', 'Average sleep and check-ins', 'Upcoming games', 'Lessons, as counts'])}
    ${list(['Reflections, game notes, moods or anything they wrote', 'The digital twin'], 'no')}
  </div>
  <div class="aura body reveal" style="--fx:80%;--fy:85%">
    <p class="faint" style="margin:0 0 6px;font-size:13px;color:rgba(255,255,255,.7)">Sunday 6:00 PM · from AthleteOS</p>
    ${say('m', '<b>Maya\'s week</b>', 'h3')}
    <div class="tiles two" style="margin-top:22px">
      ${[['4', 'workouts · 140 min'], ['7h 50m', 'average sleep'], ['6 of 7', 'morning check-ins'], ['Sat', 'next game']].map(([n, l]) => `<div style="padding:18px;border-radius:20px;background:rgba(0,0,0,.22)"><b class="num" style="font-size:36px;display:block">${n}</b><span style="font-size:14px;color:rgba(255,255,255,.75)">${l}</span></div>`).join('')}
    </div>
  </div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Parents ask.</b>')}</div>
  ${faq([
    ['How old does my child need to be?', '13 or older. The app asks for a birth date at the start and keeps training age-appropriate.'],
    ['What data does it collect?', 'The minimum: an anonymous Apple sign-in ID (if they sign in), birth date, training and check-in data. Never their name, email, phone number, contacts, photos or location. Apple Health data stays on the phone. <a href="/privacy/">Read the privacy policy</a>.'],
    ['Can strangers contact my child?', 'No. There is no chat and no messaging. Coaches can send one-way announcements and private notes to teams your child joined with a code.'],
    ['What does Pro cost?', '$2.99 a month or $24.99 a year, with an introductory offer for new subscribers. It is billed through Apple, so Family Sharing\'s "Ask to Buy" works. <a href="/pricing/">See what\'s free</a>.'],
    ['How do we delete everything?', 'In the app: Me → Delete account. It deletes everything on our server right away; encrypted nightly backups roll over within 30 days. Free, never behind a subscription.'],
  ])}
</div></section>
${cta('<b>A healthier season</b> starts here.', 'Free to download. No ads, no tracking, no diet culture.')}`,
};

// ---------------------------------------------------------------- Safety
export const safety = {
  path: '/safety/',
  title: 'Safety & privacy',
  description: 'How AthleteOS keeps student athletes safe: it never plays doctor, pauses training after a head knock, has no diet culture, and collects the minimum data with no ads or tracking.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker"><i class="dot danger"></i>Safety &amp; privacy</p>
    ${say('xl', '<b>The rules</b> we don\'t break.', 'h1')}
    <p class="lede">An app for teenagers has to earn trust. These are built into how AthleteOS works, not settings you have to find.</p>
  </div>
  ${shot('safety', 'The AthleteOS Safety Center: pain, head injury, when to stop, heat, returning after illness', 'calm', true)}
</div></section>

<section class="band tight"><div class="wrap">
  ${rows([
    ['It never plays doctor', 'AthleteOS never diagnoses, never predicts injury and never clears anyone to return to play. When something sounds medical, it says who to talk to.'],
    ['A head knock pauses training', 'One tap pauses the plan. The return-to-play steps are explained, step 5 and up need a doctor, and the athletic trainer records the step.'],
    ['Pain changes the plan', 'Pain means stop and get checked. The plan keeps that area out. Pain that comes back says: show it to an athletic trainer, physio or doctor. That line can\'t be hidden.'],
    ['Fuel, don\'t diet', 'No calorie counting, no food log, no weight-loss goals, no body measurements.'],
    ['Readiness is a word', 'Never a score or a percentage from wellness data. No leagues, no XP, no rankings.'],
    ['Rest is part of the plan', 'Rest never breaks a streak. Sick days ease back in. Exams and short nights lighten the load.'],
    ['Only ever more rest', 'Your own data can make the plan more careful, never less. No injury-risk number is ever shown.'],
    ['Need to talk to someone?', 'Every country\'s support line is one tap away in the app.'],
  ])}
</div></section>

<section class="band tight"><div class="wrap split">
  <div class="reveal">
    <p class="kicker">Privacy</p>
    ${say('l', '<b>The minimum,</b> nothing more.')}
    ${list(['<b>Works without an account.</b> Everything stays on the phone.', '<b>Sign in with Apple</b> only for backup and teams. We never ask for a name or email.', '<b>Apple Health stays on the phone.</b> Heart, sleep and workouts are never sent to our server.', '<b>Encrypted on the phone</b> before backup: reflections, pain notes and the twin. The key lives in your iCloud Keychain, not with us.', '<b>Delete everything</b> in the app, free. "Delete twin" deletes its backup for real.'])}
    ${list(['No ads or advertising IDs', 'No analytics SDKs or trackers', 'No location, contacts or photos', 'No data sold or shared'], 'no')}
    <div class="ctas"><a class="btn" href="/privacy/">Read the privacy policy <span class="arrow">→</span></a></div>
  </div>
  <div class="tile reveal">
    <p class="kicker">Community</p>
    ${say('m', '<b>No chat.</b> No strangers.', 'h3')}
    <p style="margin-top:16px">There are no direct messages and no public rankings. Teams are private and joined only with a code, after the athlete sees exactly what the coach will see. Names are checked when they're saved; anything can be reported and is reviewed within 24 hours.</p>
    <p>Health is shared with a team only if the athlete turns it on, and turning it off deletes what was shared.</p>
  </div>
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- Pricing
const yes = '<td class="y" aria-label="Included">●</td>';
const no = '<td class="n" aria-label="Not included">—</td>';
const row = (label, free, pro) => `<tr><td>${label}</td>${free ? yes : no}${pro ? yes : no}</tr>`;
export const pricing = {
  path: '/pricing/',
  title: 'Pricing',
  description: 'AthleteOS is free to start: the daily check-in, your plan, every workout and Campus lessons. AthleteOS Pro is $2.99/month or $24.99/year.',
  body: `
<section class="page-hero center"><div class="wrap">
  <p class="kicker">Pricing</p>
  ${say('xl', '<b>The habit</b> is free.', 'h1')}
  <p class="lede">Check in, get your plan and train, every day, for free. Pro is a plan that's fully yours and unlimited learning.</p>
</div></section>

<section class="band tight" style="padding-top:24px"><div class="wrap">
  <div class="plans">
    <div class="tile plan reveal">
      <h3>Free</h3><p class="muted">Everything you need every day.</p>
      <div class="price"><b class="num">$0</b></div><p class="note">Forever</p>
      ${list(['Check-in and the daily plan', 'Every kind of workout and logging', 'Apple Health from any watch', '3 new Campus lessons a day', 'The Academy (free in the beta)', 'Sport guides, competitions and teams', 'Safety and the parent summary'])}
      ${appStoreButton()}
    </div>
    <div class="tile plan selected reveal">
      <h3>Pro Monthly</h3><p class="muted">Everything, month to month.</p>
      <div class="price"><b class="num">$2.99</b><small>/ month</small></div><p class="note">New subscribers: $0.99/month for the first 3 months</p>
      ${list(['Everything in Free', 'Change every exercise, set and rep', 'As many own workouts as you like, shareable', 'Unlimited lessons and skill plans', 'Your whole history and every trend', 'Every team, club and school calendar'])}
      <a class="btn primary" href="${APP_STORE}" rel="noopener">Start in the app <span class="arrow">→</span></a>
    </div>
    <div class="tile plan reveal">
      <h3>Pro Yearly</h3><p class="muted">A whole season and off-season.</p>
      <div class="price"><b class="num">$24.99</b><small>/ year</small></div><p class="note">Free for 7 days, then about $2.08 a month</p>
      ${list(['Everything in Pro Monthly', 'Covers a full year of seasons'])}
      <a class="btn" href="${APP_STORE}" rel="noopener">Start in the app <span class="arrow">→</span></a>
    </div>
  </div>
  <p class="faint" style="text-align:center;margin-top:24px;font-size:14px">US prices. You see your local price in the app before you buy. Billed through your Apple ID; renews automatically unless cancelled at least 24 hours before the period ends. A parent may need to approve the purchase.</p>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Free vs Pro.</b>')}</div>
  <div class="table-wrap reveal"><table class="compare">
    <thead><tr><th>Feature</th><th>Free</th><th>Pro</th></tr></thead>
    <tbody>
      ${row('Morning check-in and the daily plan', 1, 1)}
      ${row('After practice, gym and mobility workouts', 1, 1)}
      ${row('Swap exercises, edit the week', 1, 1)}
      ${row('Logging, Apple Health, the live workout', 1, 1)}
      ${row('One team or school calendar', 1, 1)}
      ${row('Campus: 3 new lessons a day, review always', 1, 1)}
      ${row('Academy: the digital twin (free in the beta)', 1, 1)}
      ${row('Sport guides, competitions and teams', 1, 1)}
      ${row('Safety Center and the parent summary', 1, 1)}
      ${row('Coach readiness board and athletic-trainer log', 1, 1)}
      ${row('Change every exercise, set and rep', 0, 1)}
      ${row('Build, keep and share your own workouts', 0, 1)}
      ${row('Unlimited lessons and skill plans', 0, 1)}
      ${row('Your whole history, every trend and exercise chart', 0, 1)}
      ${row('Every team, club and school calendar', 0, 1)}
      ${row('Detailed practice tracking', 0, 1)}
      ${row('Camera jump test and game-day visualization', 0, 1)}
      ${row('Several sports', 0, 1)}
      ${row('Export all your data', 0, 1)}
      ${row('Coaches: send workouts, unlimited private notes', 0, 1)}
    </tbody>
  </table></div>
</div></section>

<section class="band tight"><div class="narrow">
  ${faq([
    ['Can I cancel any time?', 'Yes, in iPhone Settings → your name → Subscriptions. You keep Pro until the end of the period you paid for.'],
    ['Does my child need my approval to buy?', 'With Family Sharing and "Ask to Buy", yes. Purchases go through Apple, so its parental controls apply.'],
    ['Is there a price for whole teams or schools?', 'Yes, with team codes. <a href="/support/">Get in touch</a> with how many athletes you have.'],
  ])}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- Sports
export const sports = {
  path: '/sports/',
  title: 'All 60 sports',
  description: 'AthleteOS supports 60 sports with their formats and positions, from soccer, basketball and football to fencing, rowing and skiing.',
  body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker"><i class="dot game"></i>Sports</p>
  ${say('xl', '<b>60 sports.</b> Yours too.', 'h1')}
  <p class="lede">Each with its drills, formats and positions, in its own words, and a plan built around how that sport stresses the body. Pick a place on the campus.</p>
</div></section>
<section class="band tight" style="padding-top:16px"><div class="wrap">
  <div class="venues">${VENUES.map((v) => `<a class="venue reveal" href="${v.path}"><img src="/assets/world/${v.id}.png" alt="" width="252" height="168" loading="lazy"><span class="venue-name">${v.short}</span><span class="venue-sports">${SPORT_VENUE[v.id].map(esc).join(' · ')}</span></a>`).join('')}</div>
</div></section>
<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('m', '<b>Every sport,</b> A to Z.')}</div>
  <div class="sports reveal">${SPORTS.map((s) => `<span>${esc(s)}</span>`).join('')}</div>
  <p class="faint" style="margin-top:28px">Content not yet reviewed by an expert is marked as a draft in the app.</p>
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- One page per venue
const others = (id) => VENUES.filter((v) => v.id !== id);
export const venuePages = VENUES.map((v) => {
  const list = SPORT_VENUE[v.id];
  const names = list.length === 1 ? list[0] : `${list.slice(0, -1).join(', ')} and ${list[list.length - 1]}`;
  return {
    path: v.path,
    title: `${v.short}: ${list.length === 1 ? list[0] : `${list.length} sports`}`,
    description: `AthleteOS plans training for ${names}: drills of your own sport and position, built around your practice, games and school week.`,
    body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker"><i class="dot game"></i><a class="textlink" href="/sports/">Sports</a> · ${v.short}</p>
  ${say('xl', v.line, 'h1')}
  <p class="lede">${list.length === 1 ? `${esc(list[0])} plans hold` : 'Plans for every sport here hold'} general exercises plus drills of your own sport and position, and bend around your practice and games.</p>
  <div class="ctas">${appStoreButton()}</div>
</div></section>
<section class="band tight" style="padding-top:16px"><div class="wrap">
  <div class="sports reveal">${list.map((s) => `<span>${esc(s)}</span>`).join('')}</div>
</div></section>
<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('m', '<b>Other places</b> on the campus.')}</div>
  <div class="venues small">${others(v.id).map((o) => `<a class="venue reveal" href="${o.path}"><img src="/assets/world/${o.id}.png" alt="" width="252" height="168" loading="lazy"><span class="venue-name">${o.short}</span></a>`).join('')}</div>
</div></section>
${cta()}`,
  };
});

// ---------------------------------------------------------------- 404
export const notFound = {
  path: '/404.html',
  title: 'Page not found',
  description: 'This page does not exist.',
  noindex: true,
  body: `
<section class="page-hero center" style="min-height:70vh;display:grid;align-items:center"><div class="wrap">
  <p class="kicker">404</p>
  ${say('xl', '<b>Off</b> the field.', 'h1')}
  <p class="lede">This page doesn't exist. Maybe it moved, or the link has a typo.</p>
  <div class="ctas" style="justify-content:center"><a class="btn primary" href="/">Back home <span class="arrow">→</span></a><a class="btn" href="/support/">Support</a></div>
</div></section>`,
};

// ---------------------------------------------------------------- NFC / Universal Link
// https://athleteos.lejacob.dev/open — the link on the NFC card. With the app
// installed, iOS opens AthleteOS straight away (apple-app-site-association,
// applinks:athleteos.lejacob.dev). Without it, this page sends the visitor to
// the TestFlight beta.
export const open = {
  path: '/open/',
  title: 'Open AthleteOS',
  description: 'Open AthleteOS on your iPhone, or join the beta.',
  noindex: true,
  head: `<meta http-equiv="refresh" content="2;url=${TESTFLIGHT}">\n`,
  body: `
<section class="page-hero center" style="min-height:80vh;display:grid;align-items:center"><div class="wrap">
  ${say('xl', '<b>AthleteOS</b> isn\'t on this phone yet.', 'h1')}
  <p class="lede">Taking you to the beta on TestFlight. Install it, then tap the card again and the app opens.</p>
  <div class="ctas" style="justify-content:center"><a class="btn primary" href="${TESTFLIGHT}" rel="noopener">Join the beta <span class="arrow">→</span></a></div>
</div></section>
<script>setTimeout(function () { location.replace(${JSON.stringify(TESTFLIGHT)}); }, 600);</script>`,
};
