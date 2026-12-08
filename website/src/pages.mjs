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

// Copy voice (owner, 2026-12-08: "nothing should read as AI-written"): plain sentences a person would say,
// specific examples over slogans, contractions, varied length. Avoid staccato fragments ("Code in. Done."),
// "not X, it's Y" turns, stacks of "No …, no …, no …", lists of three by reflex, em dashes and hype words.
const cta = (title = '<b>Get ATHLE</b> before your next season starts.', text = 'It\'s free to download. Checking in, your daily plan, every workout and three Campus lessons a day don\'t cost anything.') => `
<section class="band tight cta"><div class="wrap"><div class="aura training reveal">
  ${say('l', title)}
  <p class="lede">${text}</p>
  <div class="ctas">${appStoreButton()}<a class="btn" href="/features/">How it works <span class="arrow">→</span></a></div>
</div></div></section>`;

// ---------------------------------------------------------------- Home
export const home = {
  path: '/',
  title: 'ATHLE | Training app for student athletes',
  description: 'ATHLE is a training app for athletes 13 and up. It plans your gym work around practice, games, school and sleep, and explains every change it makes.',
  body: `
<section class="hero">
  <div class="wrap">
    <div>
      <p class="kicker"><i class="dot training"></i>For athletes 13 and up</p>
      ${say('xl', '<b>Train around</b> your schedule.', 'h1')}
      <p class="lede">Add your practices, games and exams once. Every morning ATHLE picks the right workout for that day and tells you why it picked it.</p>
      <div class="ctas">${appStoreButton()}<a class="btn" href="#loop">How it works <span class="arrow">→</span></a></div>
      <p class="hero-note">For iPhone. Reads any watch that syncs with Apple Health. No ads or tracking.</p>
    </div>
    <div class="stage">${phoneShot('workout', "ATHLE Workout tab: today's training, how long it takes and why", true)}</div>
  </div>
</section>

<div class="sports-band" aria-hidden="true"><div class="sports-track">${[0, 1].map((copy) => `<div${copy ? ' aria-hidden="true"' : ''}>${SPORTS.map((s) => `<span>${esc(s)}</span>`).join('')}</div>`).join('')}</div></div>

<section class="band tight" id="loop"><div class="wrap">
  <p class="quote reveal">You check in when you wake up, you train, and at night you tell the app how the day went. <span>Tomorrow's plan takes all of that into account.</span></p>
  <div class="loop reveal" style="margin-top:56px">
    <div><b><i class="dot body"></i>Morning</b><p>A few quick questions about sleep, soreness and how you feel. If nothing has changed, it's one tap.</p></div>
    <div><b><i class="dot training"></i>Training</b><p>Depending on the day, that's a short lift after practice, a full gym session, conditioning or mobility.</p></div>
    <div><b><i class="dot mind"></i>Evening</b><p>It asks about the day you actually had, like how the game went or whether practice ran harder than usual.</p></div>
    <div><b><i class="dot game"></i>Next day</b><p>If practice was brutal or there's a game tomorrow, the next plan has already been adjusted.</p></div>
  </div>
</div></section>

<section class="band"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot training"></i>Workout</p>
    ${say('l', '<b>One plan,</b> and the whole app uses it.')}
    <p class="lede">Home, the Workout tab and the Lock Screen widget always show the same workout. When your week changes, each day lists what moved and why.</p>
    ${list(['<b>Edit week:</b> mark the days you can\'t train or add a game, and the rest of the week gets rearranged.', '<b>Gym by focus:</b> choose upper body, legs, core or full body, then 30, 60 or 90 minutes. Or let ATHLE choose for you.', '<b>Voice:</b> say "that was heavy", "two more" or "skip" mid-workout. If you mention pain, the exercise stops.', '<b>The whole week counts:</b> a hard run, a game or a big push-up day changes what your legs or shoulders get next.'])}
  </div>
  ${shot('live', 'A live ATHLE workout: one exercise, the set and a single action', 'calm')}
</div></section>

<section class="band"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Academy</p>
    ${say('l', '<b>A digital twin</b> built from your own data.')}
    <p class="lede">The twin looks at your check-ins, games, lifts, sleep and evening answers and writes down what it notices. Tap any line to see the numbers behind it. You won't get a score.</p>
    ${list(['<b>Three questions:</b> how you\'re performing, how your body is changing and how your head is doing.', '<b>Your own baseline:</b> it compares you with your normal sleep, your normal resting heart rate and your best games.', '<b>It can only add rest to your plan,</b> and it tells you when it does.', '<b>Private:</b> coaches, parents and teammates can\'t see it. It\'s encrypted on your phone before it gets backed up.'])}
  </div>
  ${shot('twin', 'The ATHLE digital twin: a body lit by the week, with sleep, recovery and training readings', 'mind')}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="figures reveal">
    <div><b class="num">60</b><span>sports, each in its own terms: a race, a match, a round</span></div>
    <div><b class="num">1,000+</b><span>exercises and drills with instructions</span></div>
    <div><b class="num">~100</b><span>short lessons in Campus, plus longer reads</span></div>
    <div><b class="num">0</b><span>ads or third-party trackers</span></div>
  </div>
</div></section>

<section class="band"><div class="wrap">
  <div class="head reveal">${say('l', '<b>Here\'s what</b> the app looks like.')}</div>
  <div class="shot-row">
    <figure class="reveal">${phoneShot('home', 'ATHLE Home: the day, what is next, and three glance tiles')}<figcaption>Home: today and what's next</figcaption></figure>
    <figure class="reveal">${phoneShot('workout', "ATHLE Workout: today's training and the week")}<figcaption>Workout: today's session and your week</figcaption></figure>
    <figure class="reveal">${phoneShot('twin', 'ATHLE Academy: the digital twin')}<figcaption>Academy: your twin</figcaption></figure>
    <figure class="reveal">${phoneShot('campus', 'ATHLE Campus: lessons, long reads and your sport')}<figcaption>Campus: the lessons</figcaption></figure>
  </div>
</div></section>

<section class="band"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Schedule</p>
    ${say('l', '<b>Connect your calendar</b> and the plan follows it.')}
    <p class="lede">Link your team app, your school calendar or a calendar on your phone. From then on, games, practices and exams show up on their own.</p>
    ${list(['<b>Practice cancelled?</b> You get a gym day instead.', '<b>Exam week?</b> You\'ll have two short gym sessions at most.', '<b>Game on Saturday?</b> Heavy leg work moves to early in the week.', '<b>Sick or traveling?</b> Tap it once. The plan backs off and brings you back slowly.'])}
  </div>
  ${shot('schedule', 'ATHLE schedule: practice days, team and school calendars, usual game start', 'body')}
</div></section>

<section class="band"><div class="wrap">
  <div class="head center reveal">${say('l', '<b>How we handle</b> safety and privacy.')}</div>
  <div class="tiles">
    ${tile('danger', 'It doesn\'t diagnose', 'If something hurts, the app tells you to stop and get it checked. After a hit to the head, training pauses until a doctor says you\'re good to go.')}
    ${tile('', 'No calorie counting', 'There\'s no food log and there are no weight goals. Fueling comes up in the lessons, but you never track what you eat.')}
    ${tile('', 'No ads or trackers', 'We don\'t use ad networks or analytics companies, and we don\'t sell data. Apple Health data never leaves your phone.')}
  </div>
  <div class="ctas" style="justify-content:center"><a class="btn" href="/safety/">More on safety <span class="arrow">→</span></a></div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Questions</b> we get a lot')}</div>
  ${faq([
    ['Is ATHLE free?', 'Yes. Check-ins, your daily plan, every workout, logging, the safety features, three new Campus lessons a day, sport guides, teams, the Academy and editing workouts are all free. <a href="/pricing/">ATHLE Pro</a> adds workouts you build and share yourself, unlimited lessons, your full history and a few other things.'],
    ['Who is it for?', 'Anyone 13 or older who plays a sport, whether that\'s middle school, high school, college or a club team. It covers 60 sports and works whether you have a full gym or no equipment at all.'],
    ['Which watches work?', 'Anything that syncs with Apple Health, including Apple Watch, Garmin, Polar, Suunto, Fitbit, Oura and WHOOP. ATHLE reads that data on your phone and doesn\'t upload it anywhere.'],
    ['Does it replace my coach?', 'No. It\'s for the time between practices. If you join your coach\'s team in the app, you\'ll see exactly what they can see before you agree.'],
    ['Do I need an account?', 'No, the app works without one. You only need Sign in with Apple if you want backups, a team or the weekly parent email.'],
  ])}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- How it works
export const features = {
  path: '/features/',
  title: 'How it works',
  description: 'A walkthrough of ATHLE: the morning check-in, how the daily plan gets made, the workouts, the evening questions, the digital twin and Campus lessons.',
  body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker">How it works</p>
  ${say('xl', '<b>How ATHLE</b> works', 'h1')}
  <p class="lede">The app has three parts: your workouts, the Academy and the evening reflection. Each of them feeds into the next day's plan.</p>
</div></section>

<section class="band tight"><div class="wrap">
  <div class="pillars">
    <div class="tile reveal"><h3><i class="dot training"></i>Workout</h3><p class="q">What should I do today?</p><p>A session planned around practice, games, the point in your season and how you feel, with a short explanation of why it looks the way it does.</p></div>
    <div class="tile reveal"><h3><i class="dot mind"></i>Academy</h3><p class="q">What should I know about myself?</p><p>Your twin looks for patterns in your own data, like what your best games have in common. Campus explains the training science behind it.</p></div>
    <div class="tile reveal"><h3><i class="dot body"></i>Reflection</h3><p class="q">What should change tomorrow?</p><p>At night the app asks about the day you actually had, and your answers change tomorrow's plan.</p></div>
  </div>
</div></section>

<section class="band" id="morning"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Morning</p>
    ${say('l', '<b>Your plan is ready</b> when you wake up.')}
    <p class="lede">It's on Home and on your Lock Screen before you even open the app. The check-in asks one question at a time and skips anything that hasn't changed.</p>
    ${list(['<b>It always asks about pain and illness.</b> Anything you skip gets your usual answer and is marked that way.', '<b>Body signals from Apple Health:</b> resting heart rate, HRV, breathing rate and wrist temperature, each compared with your own normal.', '<b>If two of them are off,</b> the check-in asks how you feel. Your answer changes the plan. Heart data on its own doesn\'t.'])}
  </div>
  ${shot('checkin', 'The ATHLE morning check-in: one question at a time', 'body')}
</div></section>

<section class="band" id="training"><div class="wrap">
  <div class="head reveal">
    <p class="kicker"><i class="dot training"></i>Training</p>
    ${say('l', '<b>Different days</b> need different workouts.')}
  </div>
  <div class="tiles">
    ${tile('training', 'After practice', 'A short strength session on days you\'ve already practiced with your team, kept away from game day.')}
    ${tile('training', 'Gym day', 'Upper body, legs, core or full body in 30, 60 or 90 minutes. Your main lifts stay the same for four weeks while the accessory work changes.')}
    ${tile('mobility', 'Mobility', 'A quick routine before practice, or an easy day when your legs need a break.')}
    ${tile('', 'Your sport and position', 'Plans use general exercises plus drills from your own sport. Position drills only show up if they\'re for your position.')}
    ${tile('', 'Stop before failure', 'Every set leaves a few reps in the tank. If you\'re new to lifting or coming back after a break, your first sessions are shorter.')}
    ${tile('', '1,000+ exercises', 'Each one comes with setup, cues, common mistakes, easier and harder versions, and pictures of every position.')}
  </div>
</div></section>

<section class="band" id="live"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot training"></i>In the gym</p>
    ${say('l', '<b>During a workout</b> you see one exercise at a time.')}
    <p class="lede">The screen shows the current set, the weight and a single button. Rest has a countdown ring, timed holds have a clock, and you can undo any set.</p>
    ${list(['<b>Voice commands:</b> "too easy", "two more", "done". Your speech is processed on the phone.', '<b>"Something hurts?"</b> is always one tap away and stops the exercise.', '<b>It keeps track of your week:</b> how much you\'ve pushed versus pulled, your runs and rides, and your total sets all shape the next session.'])}
  </div>
  ${shot('gym', 'ATHLE gym setup: choose upper body, legs, core or full body, or let it pick', 'training')}
</div></section>

<section class="band" id="schedule"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Schedule</p>
    ${say('l', '<b>Games, practices and exams</b> in one calendar.')}
    <p class="lede">Paste the calendar link from your team app or school website, or pick a calendar on your phone. After that it keeps itself up to date.</p>
    ${list(['Works with links from TeamSnap, GameChanger, SportsEngine, school websites, Google Calendar and iCloud', 'Workouts, practices, games and mobility each have their own color', 'Past days show what you actually did, and the days ahead show the plan', 'Each sport uses its own words, so runners get races and golfers get rounds'])}
  </div>
  ${shot('calendar', 'The ATHLE training calendar: a month of workouts, practices and games', 'body')}
</div></section>

<section class="band" id="academy"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Academy</p>
    ${say('l', '<b>What the twin</b> has learned about you.')}
    <p class="lede">It writes short sentences about your body, training, games, mindset and habits, and shows how many data points each one is based on. Until it has enough data, it doesn't say anything.</p>
    ${list(['<b>"Games leave you sore for a day, much more than training does."</b> Tap a line like this to see every value behind it.', '<b>It says "goes with", not "causes".</b> A pattern only shows up if it held both recently and before that.', '<b>If a line is wrong,</b> you can fix the data behind it or delete it. Once a month you get a short letter about what it learned.'])}
  </div>
  ${shot('know', 'ATHLE: what the twin knows about you, with the evidence', 'mind')}
</div></section>

<section class="band" id="campus"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot mind"></i>Campus</p>
    ${say('l', '<b>Learn why</b> your plan looks the way it does.')}
    <p class="lede">There are about 100 short lessons in nine areas, long reads that take around ten minutes, mental skills and a guide to your sport. Lessons come back for review so you actually remember them.</p>
    ${list(['Topics include training science, recovery, sleep, mindset, fueling and injury prevention', 'Long reads have chapters, a chart with your own data, an example and one thing to try', 'Three new lessons a day on the free plan, and reviewing is always free'])}
  </div>
  ${shot('campus', 'ATHLE Campus: lessons, review and your sport', 'mind')}
</div></section>

<section class="band" id="evening"><div class="wrap split flip">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>Evening</p>
    ${say('l', '<b>The evening questions</b> depend on your day.')}
    <p class="lede">After a game it asks how you played. After practice it asks how hard it was. On a rest day it asks less. Then it shows you tomorrow's plan.</p>
    ${list(['<b>Tell ATHLE:</b> type something like "dry land was brutal" or "we won 3-1" and it suggests a change. Nothing changes until you confirm it.', '<b>Workouts from your watch count:</b> the app asks about a run or a practice once and then logs it as training.', '<b>Competitions:</b> see your next game, rate your own chances (the app doesn\'t make predictions) and see what to work on before then.'])}
  </div>
  ${shot('reflection', 'The ATHLE evening reflection: how did practice go?', 'calm')}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- Coaches
export const coaches = {
  path: '/coaches/',
  title: 'For coaches & athletic trainers',
  description: 'ATHLE for coaches and athletic trainers: a free readiness board built from your athletes\' morning check-ins, a return-to-play log, announcements, private notes and workouts on iPhone, iPad and the web.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker"><i class="dot game"></i>For coaches &amp; athletic trainers</p>
    ${say('xl', '<b>See how your team</b> is doing before practice.', 'h1')}
    <p class="lede">Your athletes check in every morning. You can see who's ready, who's tired and who hasn't checked in yet, without texting anyone.</p>
    <div class="ctas"><a class="btn primary" href="${DASHBOARD}">Open the coach dashboard <span class="arrow">→</span></a><a class="btn" href="${APP_STORE}" rel="noopener">Get the app</a></div>
  </div>
  ${shot('coach', 'ATHLE coach mode: your teams, their codes and the web dashboard', 'game', true)}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('l', '<b>Getting started</b> takes three steps.')}</div>
  <div class="tiles">
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">1</span></h3><p class="q">Create a team</p><p>In the app, go to Me → Coach mode → New team. You'll get a six-character code, a link and a QR code.</p></div>
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">2</span></h3><p class="q">Your athletes join</p><p>They scan or type the code, and before joining they see exactly what you'll be able to see. You don't need their emails or a roster.</p></div>
    <div class="tile reveal"><h3><span class="num" style="font-size:40px">3</span></h3><p class="q">Check the board</p><p>Morning check-ins show up on your phone, on an iPad at the field or in the web dashboard.</p></div>
  </div>
</div></section>

<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('l', '<b>What coaches get,</b> mostly for free.')}</div>
  ${rows([
    ['Readiness board', 'Each athlete\'s readiness as a word (we don\'t use numbers for this), a 14-day trend, missed check-ins and this week\'s training.'],
    ['Sideline mode', 'Full-screen tiles for an iPad or laptop. They refresh every minute, and the screen stays on.'],
    ['Announcements', 'A message that sits on every athlete\'s Home screen for 14 days. Athletes can\'t reply, so there\'s no chat for you to keep an eye on.'],
    ['Private notes', 'A note to one athlete. On the free plan that\'s one note per athlete a week; with Pro there\'s no limit.'],
    ['Send workouts', 'Pick exercises from the library and assign them to a day. They show up in the athlete\'s app ready to start. This one needs Pro.'],
    ['CSV export', 'Download the week from the web dashboard for your own records.'],
  ])}
</div></section>

<section class="band" id="trainers"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot danger"></i>For athletic trainers</p>
    ${say('l', '<b>A return-to-play log</b> your athletes can see.')}
    <p class="lede">The coach creates an athletic-trainer code and you join with it. You only see health information, and only for athletes who chose to share it.</p>
    ${list(['<b>Pain reports:</b> where it hurts, how bad it is and on how many days in the last two weeks', '<b>Training pauses</b> after a head injury, with the date', '<b>The return-to-play step</b> (1 to 6) and your note, which the athlete sees in their app', '<b>A history</b> of every step you\'ve recorded'])}
    <p class="faint" style="margin-top:20px">You set the step and ATHLE records it. The app never clears anyone to play.</p>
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
    ${say('l', '<b>Athletes choose</b> what they share.')}
    ${list(['When an athlete joins, you see a nickname, whether they checked in, a readiness word and how much they trained.', 'Health information stays <b>off</b> unless the athlete turns it on for your team.'])}
    ${list(['You won\'t see their notes, reflections, twin or anything else they wrote.', 'We don\'t run ads, sell data or use third-party trackers.'], 'no')}
  </div>
  <div class="aura game reveal" style="--fx:85%;--fy:20%">
    <p class="kicker" style="color:rgba(255,255,255,.8)">Web dashboard</p>
    ${say('m', '<b>There\'s no password</b> to remember.', 'h3')}
    <p style="margin-top:16px">Open the dashboard on any computer, scan the QR code with your iPhone and approve it in ATHLE. You stay signed in for 12 hours. Someone who takes a photo of your screen can't use it to sign in.</p>
    <a class="btn primary" href="${DASHBOARD}" style="margin-top:14px">Open the dashboard <span class="arrow">→</span></a>
  </div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Questions</b> from coaches')}</div>
  ${faq([
    ['What does it cost a coach?', 'The readiness board, sideline mode, the web dashboard, announcements, notes and the athletic-trainer log are free. Sending workouts to your team needs ATHLE Pro. If you want ATHLE for a whole program, <a href="/support/">ask us about team codes</a>.'],
    ['How many athletes and teams can I have?', 'Up to 80 athletes on a team and 10 teams per coach, with up to 5 staff.'],
    ['Can athletes see each other?', 'No. Only the coach and the athletic trainer see the board. Athletes see announcements and the notes written to them.'],
    ['Do my athletes need Pro?', 'No. Everything an athlete does for the team, like checking in and doing the workouts you send, is free for them.'],
    ['Is it a medical tool?', 'No. It shows what athletes report and what the athletic trainer writes down. It doesn\'t diagnose anything, predict injuries or clear anyone to play.'],
  ])}
</div></section>
${cta('<b>Get your whole team</b> on one screen.', 'Download ATHLE, open Coach mode and give your athletes the team code.')}`,
};

// ---------------------------------------------------------------- Parents
export const parents = {
  path: '/parents/',
  title: 'For parents',
  description: 'What parents should know about ATHLE: training suited to athletes 13 and up, a weekly email with the numbers, no ads or tracking, no calorie counting, and clear rules for pain and head injuries.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker">For parents</p>
    ${say('xl', '<b>Training</b> that suits their age.', 'h1')}
    <p class="lede">Your athlete gets a plan that works around school and sleep and goes easy on a body that's still growing. You can get a short email every week, and this page explains what the app does and what it doesn't.</p>
    <div class="ctas">${appStoreButton()}</div>
  </div>
  ${shot('parent', 'ATHLE parent summary: the private link and the Sunday email', 'calm', true)}
</div></section>

<section class="band tight"><div class="wrap">
  <div class="tiles">
    ${tile('', 'Suited to their age', 'Every exercise has a minimum age. Beginners start with short sessions, and no set is taken to failure or to a one-rep max.')}
    ${tile('', 'No calorie counting', 'There\'s no food log, no weight-loss goal and no body measurements anywhere in the app.')}
    ${tile('body', 'School and sleep come first', 'Exam weeks have fewer and shorter sessions. After a short night, there\'s no heavy leg work the next day.')}
    ${tile('danger', 'Head injuries', 'A hit to the head pauses training. The app explains the return-to-play steps, and a doctor makes the call.')}
    ${tile('', 'No ads or tracking', 'We don\'t show ads, use analytics companies or sell data. The app also works without an account.')}
    ${tile('', 'Days off are part of the plan', 'There are no leagues or levels, and a rest day never breaks a streak.')}
  </div>
</div></section>

<section class="band tight"><div class="wrap split">
  <div class="reveal">
    <p class="kicker"><i class="dot body"></i>The weekly summary</p>
    ${say('l', '<b>Stay in the loop</b> without reading their diary.')}
    <p class="lede">Your athlete enters your email in the app under Me → Parent summary. You confirm it once and then get a short email every Sunday. One link in the email turns it off.</p>
    ${list(['Workouts and minutes trained', 'Average sleep and number of check-ins', 'Upcoming games', 'How many lessons they finished'])}
    ${list(['Reflections, game notes, moods or anything else they wrote', 'The digital twin'], 'no')}
  </div>
  <div class="aura body reveal" style="--fx:80%;--fy:85%">
    <p class="faint" style="margin:0 0 6px;font-size:13px;color:rgba(255,255,255,.7)">Sunday 6:00 PM · from ATHLE</p>
    ${say('m', '<b>Maya\'s week</b>', 'h3')}
    <div class="tiles two" style="margin-top:22px">
      ${[['4', 'workouts · 140 min'], ['7h 50m', 'average sleep'], ['6 of 7', 'morning check-ins'], ['Sat', 'next game']].map(([n, l]) => `<div style="padding:18px;border-radius:20px;background:rgba(0,0,0,.22)"><b class="num" style="font-size:36px;display:block">${n}</b><span style="font-size:14px;color:rgba(255,255,255,.75)">${l}</span></div>`).join('')}
    </div>
  </div>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Questions</b> from parents')}</div>
  ${faq([
    ['How old does my child need to be?', 'At least 13. The app asks for a birth date during setup and adjusts the training to the athlete\'s age.'],
    ['What data does it collect?', 'As little as we can: an anonymous Apple sign-in ID if they sign in, their birth date, and their training and check-in data. We never collect names, email addresses, phone numbers, contacts, photos or location. Apple Health data stays on the phone. <a href="/privacy/">Read the privacy policy</a>.'],
    ['Can strangers contact my child?', 'No. There\'s no chat or messaging in the app. Coaches can only send one-way announcements and private notes, and only to teams your child joined with a code.'],
    ['What does Pro cost?', '$2.99 a month or $24.99 a year, with a lower intro price for new subscribers. Payment goes through Apple, so Ask to Buy in Family Sharing works. <a href="/pricing/">See what\'s free</a>.'],
    ['How do we delete everything?', 'In the app, go to Me → Delete account. That deletes everything on our server right away, and our encrypted nightly backups are overwritten within 30 days. Deleting is free and doesn\'t need a subscription.'],
  ])}
</div></section>
${cta('<b>Try ATHLE</b> this season.', 'It\'s free to download, with no ads and no calorie counting.')}`,
};

// ---------------------------------------------------------------- Safety
export const safety = {
  path: '/safety/',
  title: 'Safety & privacy',
  description: 'How ATHLE handles safety and privacy for student athletes: no diagnoses, a training pause after a head injury, no calorie counting, as little data as possible and no ads or tracking.',
  body: `
<section class="page-hero"><div class="wrap split">
  <div>
    <p class="kicker"><i class="dot danger"></i>Safety &amp; privacy</p>
    ${say('xl', '<b>Rules</b> the app always follows.', 'h1')}
    <p class="lede">Athletes as young as 13 use ATHLE, so these rules are part of how the app works. They aren't settings, and you can't turn them off.</p>
  </div>
  ${shot('safety', 'The ATHLE Safety Center: pain, head injury, when to stop, heat, returning after illness', 'calm', true)}
</div></section>

<section class="band tight"><div class="wrap">
  ${rows([
    ['It doesn\'t act like a doctor', 'ATHLE doesn\'t diagnose, predict injuries or clear anyone to play. When something sounds medical, it tells you who to talk to.'],
    ['A head injury pauses training', 'One tap pauses the plan. The app walks you through the return-to-play steps. Step 5 and later need a doctor\'s OK, and the athletic trainer records each step.'],
    ['Pain changes the plan', 'If something hurts, stop and get it checked. Workouts leave that area out. If the same pain comes back, the app tells you to see an athletic trainer, physio or doctor, and that message can\'t be hidden.'],
    ['No dieting', 'There\'s no calorie counting, no food log, no weight-loss goal and no body measurement in the app.'],
    ['Readiness is a word', 'We describe readiness in words, never as a score or a percentage. There are no leagues, XP or rankings either.'],
    ['Rest counts', 'Rest days don\'t break streaks. After being sick you ease back in, and exams or short nights mean lighter training.'],
    ['Your data only adds rest', 'Your own data can make the plan more careful but never pushes it harder. You\'ll never see an injury-risk number.'],
    ['Someone to talk to', 'The app has your country\'s support line one tap away.'],
  ])}
</div></section>

<section class="band tight"><div class="wrap split">
  <div class="reveal">
    <p class="kicker">Privacy</p>
    ${say('l', '<b>We collect</b> as little as we can.')}
    ${list(['<b>You don\'t need an account.</b> Without one, everything stays on the phone.', '<b>Sign in with Apple</b> is only for backups and teams. We don\'t ask for a name or an email.', '<b>Apple Health data stays on the phone.</b> Heart rate, sleep and workouts never go to our server.', '<b>Encrypted before backup:</b> reflections, pain notes and the twin are encrypted on the phone. The key is in your iCloud Keychain, so we can\'t read them.', '<b>You can delete everything</b> in the app for free, and "Delete twin" deletes its backup too.'])}
    ${list(['Ads or advertising IDs', 'Analytics SDKs or trackers', 'Location, contacts or photos', 'Selling or sharing your data'], 'no')}
    <div class="ctas"><a class="btn" href="/privacy/">Read the privacy policy <span class="arrow">→</span></a></div>
  </div>
  <div class="tile reveal">
    <p class="kicker">Community</p>
    ${say('m', '<b>No chat</b> and no strangers.', 'h3')}
    <p style="margin-top:16px">There are no direct messages and no public rankings. Teams are private, and you can only join one with a code, after you've seen exactly what the coach will see. Names are checked when they're saved, anything can be reported, and we review reports within 24 hours.</p>
    <p>Health data only goes to a team if the athlete turns sharing on. Turning it off deletes what was shared.</p>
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
  description: 'ATHLE is free, including the daily check-in, your plan, every workout and Campus lessons. ATHLE Pro costs $2.99 a month or $24.99 a year.',
  body: `
<section class="page-hero center"><div class="wrap">
  <p class="kicker">Pricing</p>
  ${say('xl', '<b>The everyday stuff</b> is free.', 'h1')}
  <p class="lede">Checking in, getting your plan and training don't cost anything. Pro adds your own workouts and unlimited lessons.</p>
</div></section>

<section class="band tight" style="padding-top:24px"><div class="wrap">
  <div class="plans">
    <div class="tile plan reveal">
      <h3>Free</h3><p class="muted">What you need day to day.</p>
      <div class="price"><b class="num">$0</b></div><p class="note">No time limit</p>
      ${list(['Check-in and daily plan', 'Every type of workout, plus logging', 'Apple Health from any watch', '3 new Campus lessons a day', 'The Academy and your digital twin', 'Sport guides, competitions and teams', 'Safety Center and the parent email'])}
      ${appStoreButton()}
    </div>
    <div class="tile plan selected reveal">
      <h3>Pro Monthly</h3><p class="muted">Pay month to month.</p>
      <div class="price"><b class="num">$2.99</b><small>/ month</small></div><p class="note">New subscribers pay $0.99 a month for the first 3 months</p>
      ${list(['Everything in Free', 'Build and share as many workouts as you want', 'Unlimited lessons and skill plans', 'Your full history and all trends', 'Every team, club and school calendar'])}
      <a class="btn primary" href="${APP_STORE}" rel="noopener">Start in the app <span class="arrow">→</span></a>
    </div>
    <div class="tile plan reveal">
      <h3>Pro Yearly</h3><p class="muted">Covers the season and the off-season.</p>
      <div class="price"><b class="num">$24.99</b><small>/ year</small></div><p class="note">Free for 7 days, then about $2.08 a month</p>
      ${list(['Everything in Pro Monthly', 'Billed once a year'])}
      <a class="btn" href="${APP_STORE}" rel="noopener">Start in the app <span class="arrow">→</span></a>
    </div>
  </div>
  <p class="faint" style="text-align:center;margin-top:24px;font-size:14px">Prices in US dollars. The app shows your local price before you buy. Payment goes through your Apple ID, and the subscription renews automatically unless you cancel at least 24 hours before the period ends. A parent may need to approve the purchase.</p>
</div></section>

<section class="band tight"><div class="narrow">
  <div class="head reveal">${say('m', '<b>Free and Pro</b> side by side')}</div>
  <div class="table-wrap reveal"><table class="compare">
    <thead><tr><th>Feature</th><th>Free</th><th>Pro</th></tr></thead>
    <tbody>
      ${row('Morning check-in and the daily plan', 1, 1)}
      ${row('After-practice, gym and mobility workouts', 1, 1)}
      ${row('Change any exercise, set or rep, and edit the week', 1, 1)}
      ${row('Logging, Apple Health and the live workout screen', 1, 1)}
      ${row('One team or school calendar', 1, 1)}
      ${row('Campus: 3 new lessons a day, unlimited review', 1, 1)}
      ${row('Academy: the digital twin', 1, 1)}
      ${row('Sport guides, competitions and teams', 1, 1)}
      ${row('Safety Center and the parent email', 1, 1)}
      ${row('Coach readiness board and athletic-trainer log', 1, 1)}
      ${row('Build, save and share your own workouts', 0, 1)}
      ${row('Unlimited lessons and skill plans', 0, 1)}
      ${row('Your full history, every trend and exercise chart', 0, 1)}
      ${row('Every team, club and school calendar', 0, 1)}
      ${row('Detailed practice tracking', 0, 1)}
      ${row('Camera jump test and game-day visualization', 0, 1)}
      ${row('More than one sport', 0, 1)}
      ${row('Export all your data', 0, 1)}
      ${row('For coaches: send workouts, unlimited private notes', 0, 1)}
    </tbody>
  </table></div>
</div></section>

<section class="band tight"><div class="narrow">
  ${faq([
    ['Can I cancel any time?', 'Yes. Go to iPhone Settings → your name → Subscriptions. Pro stays active until the end of the period you paid for.'],
    ['Does my child need my approval to buy?', 'If you use Family Sharing with Ask to Buy, yes. Purchases go through Apple, so its parental controls apply.'],
    ['Is there pricing for whole teams or schools?', 'Yes, through team codes. <a href="/support/">Get in touch</a> and tell us how many athletes you have.'],
  ])}
</div></section>
${cta()}`,
};

// ---------------------------------------------------------------- Sports
export const sports = {
  path: '/sports/',
  title: 'All 60 sports',
  description: 'ATHLE covers 60 sports, including their formats and positions, from soccer, basketball and football to fencing, rowing and skiing.',
  body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker"><i class="dot game"></i>Sports</p>
  ${say('xl', '<b>60 sports,</b> probably including yours.', 'h1')}
  <p class="lede">Every sport has its own drills, formats and positions and uses its own terms. Its plans are based on how that sport loads the body. Pick a spot on the campus to see which sports live there.</p>
</div></section>
<section class="band tight" style="padding-top:16px"><div class="wrap">
  <div class="venues">${VENUES.map((v) => `<a class="venue reveal" href="${v.path}"><img src="/assets/world/${v.id}.png" alt="" width="252" height="168" loading="lazy"><span class="venue-name">${v.short}</span><span class="venue-sports">${SPORT_VENUE[v.id].map(esc).join(' · ')}</span></a>`).join('')}</div>
</div></section>
<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('m', '<b>All 60,</b> from A to Z')}</div>
  <div class="sports reveal">${SPORTS.map((s) => `<span>${esc(s)}</span>`).join('')}</div>
  <p class="faint" style="margin-top:28px">Sport content that an expert hasn't reviewed yet is labeled as a draft in the app.</p>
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
    description: `ATHLE plans training for ${names}, with drills for your own sport and position, built around your practices, games and school week.`,
    body: `
<section class="page-hero"><div class="wrap">
  <p class="kicker"><i class="dot game"></i><a class="textlink" href="/sports/">Sports</a> · ${v.short}</p>
  ${say('xl', v.line, 'h1')}
  <p class="lede">${list.length === 1 ? `${esc(list[0])} plans include` : 'Plans for these sports include'} general exercises plus drills for your sport and position, and they adjust around your practices and games.</p>
  <div class="ctas">${appStoreButton()}</div>
</div></section>
<section class="band tight" style="padding-top:16px"><div class="wrap">
  <div class="sports reveal">${list.map((s) => `<span>${esc(s)}</span>`).join('')}</div>
</div></section>
<section class="band tight"><div class="wrap">
  <div class="head reveal">${say('m', '<b>More places</b> on the campus')}</div>
  <div class="venues small">${others(v.id).map((o) => `<a class="venue reveal" href="${o.path}"><img src="/assets/world/${o.id}.png" alt="" width="252" height="168" loading="lazy"><span class="venue-name">${o.short}</span></a>`).join('')}</div>
</div></section>
${cta()}`,
  };
});

// ---------------------------------------------------------------- 404
export const notFound = {
  path: '/404.html',
  title: 'Page not found',
  description: 'This page doesn\'t exist.',
  noindex: true,
  body: `
<section class="page-hero center" style="min-height:70vh;display:grid;align-items:center"><div class="wrap">
  <p class="kicker">404</p>
  ${say('xl', '<b>This page</b> doesn\'t exist.', 'h1')}
  <p class="lede">It may have moved, or there's a typo in the link.</p>
  <div class="ctas" style="justify-content:center"><a class="btn primary" href="/">Back to the home page <span class="arrow">→</span></a><a class="btn" href="/support/">Support</a></div>
</div></section>`,
};

// ---------------------------------------------------------------- NFC / Universal Link
// https://athleteos.lejacob.dev/open — the link on the NFC card. With the app
// installed, iOS opens ATHLE straight away (apple-app-site-association,
// applinks:athleteos.lejacob.dev). Without it, this page sends the visitor to
// the TestFlight beta.
export const open = {
  path: '/open/',
  title: 'Open ATHLE',
  description: 'Open ATHLE on your iPhone, or join the beta.',
  noindex: true,
  head: `<meta http-equiv="refresh" content="2;url=${TESTFLIGHT}">\n`,
  body: `
<section class="page-hero center" style="min-height:80vh;display:grid;align-items:center"><div class="wrap">
  ${say('xl', '<b>ATHLE</b> isn\'t installed on this phone yet.', 'h1')}
  <p class="lede">We're sending you to the TestFlight beta. Install the app, then tap the card again to open it.</p>
  <div class="ctas" style="justify-content:center"><a class="btn primary" href="${TESTFLIGHT}" rel="noopener">Join the beta <span class="arrow">→</span></a></div>
</div></section>
<script>setTimeout(function () { location.replace(${JSON.stringify(TESTFLIGHT)}); }, 600);</script>`,
};
