/**
 * Worked lessons from the owner's Campus specification (chapter 5): Mental.
 * L001–L004 and L007 are Self-coaching or psychology lessons; where an existing
 * lesson teaches the same idea, the manuscript becomes that lesson's next revision
 * (same id, the athlete keeps it as learned; `replaces` names what it took over).
 * Scenario people are made up. Sources back the narrow facts only, never the story.
 */
import { closing, evidence, example, explain, node, opening, reflect, retrieve, rule, safety, scenario, visual } from './blocks.js';

const mental = { minAge: 13 };

export const L001 = {
  id: 'sc-future-self', specID: 'L001', revision: 1, title: 'Your future self', subcategory: 'long-term', minutes: 6,
  stage: 'understand', age: mental, concepts: ['long-term.your-future-self', 'long-term.values-before-borrowed-ambition'],
  tags: ['motivation', 'goals'], related: ['sc-wish-plan', 'sc-discipline', 'ps-identity'],
  blocks: [
    opening('Imagine meeting yourself several years from now. You don’t need to picture a champion, a particular body or an impressive job. Picture someone who has learned a little more about what matters to them. What would you like that person to have had a chance to explore?'),
    explain('Not an exam you’re failing', 'Perhaps it’s a sport you love. Perhaps it’s the courage to ask for help, the ability to learn something difficult or a friendship you want to protect. Your future is partly shaped by your choices, partly by opportunities, and partly by things you can’t control.\n\nYou may have heard a warning about waking up at thirty and realising you never explored your potential. There’s a useful question inside that warning, but thirty isn’t a deadline and potential isn’t a debt. The question is: are you giving yourself a fair chance to find out what matters to you?'),
    explain('A direction, then an action', 'A distant ambition gets more useful when it connects to something you can choose now. “Become an excellent athlete” is a direction. “Ask my coach which part of my first step needs work” is an action. “Never waste a day” is an impossible demand. “Get my kit ready tonight so tomorrow starts easier” is a workable choice. Rest, school, friends and changing direction can be choices your future self is glad about too.'),
    evidence('What research can and can’t say', 'Future-self experiments have looked at money decisions, like saving. They don’t show that imagining an older self makes you a better athlete. Research on pairing a wish with its obstacle and an if-then plan is a more direct basis for turning intentions into action. Neither can predict your future. The story in this lesson is our own writing, not a forecast.',
      ['future-self-saving', 'mcii-goal-attainment'], { simple: 'Researchers studied groups of people. The average result doesn’t tell anyone what will happen to you.' }),
    visual('future-self-map'),
    scenario([
      node('a', 'You want to become more dependable at practice. You also have an important competition tomorrow, you’re exhausted after training and you still have schoolwork. Which response fits the facts best?', [
        ['Add a hard session to prove the ambition matters.', 'unsafe', 'This confuses commitment with adding work, the day before a competition and while exhausted.'],
        ['Follow the recovery-focused plan, get ready for tomorrow, and ask for help with the schedule if you need it.', 'best', 'It gives the ambition a practical shape without ignoring tiredness. It isn’t a promise that recovery guarantees a good result.'],
        ['Decide the ambition was meaningless because today is hard.', 'unsafe', 'One hard day turns into a verdict. A hard day is information, not a judgement.'],
      ]),
    ]),
    safety('If something hurts, the stop-and-get-checked route comes first, whatever your plan says. If your schedule keeps making recovery impossible, the next step may be a conversation, not a new habit.', 'checkin'),
    retrieve('Without looking back: what’s the difference between a direction and a next action?', 'A useful answer names something broad you care about and one specific, doable thing you could do this week, and leaves room to change either.'),
    reflect('What would you like to give yourself a chance to learn? What’s one step small enough to fit this week?'),
    closing('You don’t need to prove your whole future today.'),
  ],
};

export const L002 = {
  id: 'sc-discipline', specID: 'L002', revision: 1, title: 'Discipline without punishment', subcategory: 'long-term', minutes: 5,
  stage: 'apply', age: mental, concepts: ['long-term.discipline-without-punishment', 'long-term.a-lapse-is-information', 'long-term.environment-design'],
  tags: ['motivation', 'plan', 'fatigue'], related: ['sc-adjusting', 'sc-wish-plan', 'tr-practice-counts'],
  blocks: [
    opening('A plan can help you act when you don’t feel like it. It can also turn into a rule you keep following after the situation has changed. The skill is telling the two apart.'),
    example('Maya’s changed day', 'Maya planned a gym session after practice. Practice turned out much harder than usual, and her legs feel unusually tired. She worries that changing the session means she lacks discipline. A friend calls rest “making excuses”. Neither comment says what the session is supposed to do today.'),
    explain('A commitment with a purpose and a boundary', '“I’ll prepare consistently” leaves room to adapt to a game, illness, pain or school. “I must finish the original workout no matter what” removes judgement. Self-regulation means choosing, noticing and adjusting, not obeying a plan at any cost. A plan that survives real life usually has a smaller version and a reason to stop.'),
    evidence('What the research supports', 'If-then plans have been studied across many kinds of goals and helped people act on their intentions on average. That supports learning a clear cue and response. It doesn’t make every rigid promise a good one.',
      ['if-then-goal-attainment'], { simple: 'A study average can’t tell you what to do today.' }),
    rule('Pain is not a test of discipline', 'In ATHLE, pain always goes to “stop and get checked”. That’s a safety rule of the app, not an exception you have to earn.'),
    example('A plan with room in it', 'Direction: arrive prepared. Cue: after packing school things. Action: put training kit by the door. Boundary: if pain or illness changes the plan, use the safety route. Alternative: if travel gets in the way, check the schedule and ask what kit will be there. None of this needs a streak.'),
    visual('plan-check'),
    scenario([
      node('a', 'Maya can hide her fatigue and finish the old session, tell the app what changed so the plan can adapt, or cancel the whole week in frustration. Which fits best?', [
        ['Hide it and finish the old session.', 'unsafe', 'The plan was made before practice changed. Finishing it anyway ignores what actually happened.'],
        ['Tell the app what changed, in the check-in or Tell ATHLE, and read why the plan changes.', 'best', 'The plan can only respond to what it knows. Telling it keeps the purpose and fits today.'],
        ['Cancel the whole week.', 'unsafe', 'One changed day doesn’t make the week worthless.'],
      ]),
    ], { personalRoute: 'checkin' }),
    retrieve('Name one case where doing less can serve a serious goal. Explain the purpose, not just the permission.', 'For example: a game tomorrow, so legs stay fresh; or a practice that already gave the conditioning the gym would have added. The purpose is arriving ready, not avoiding work.'),
    reflect('Which of your commitments helps you, and which wording makes it harder to use judgement? Try rewriting one absolute sentence as a purposeful one you can adjust.'),
    closing('Being reliable includes responding to what is actually happening.'),
  ],
};

export const L003 = {
  id: 'sc-wish-plan', specID: 'L003', revision: 1, title: 'Turn a wish into a plan', subcategory: 'long-term', minutes: 5,
  stage: 'apply', age: mental, concepts: ['long-term.if-then-plans', 'long-term.wish-obstacle-plan'],
  tags: ['goals', 'motivation'], related: ['ps-goals', 'sc-discipline', 'sc-read-claims'],
  blocks: [
    opening('“I want to improve” can be completely sincere and still change nothing about tomorrow. What helps is recognising the moment when a useful action becomes possible.'),
    explain('Wish, why, obstacle, plan', 'Pick a goal small enough for the next week. Picture why it would matter. Then name a realistic obstacle. An obstacle isn’t always a flaw in you: it might be transport, kit, a late practice or a workload you didn’t choose. Decide whether you can change it alone, need support, or whether it makes the goal unrealistic for now.'),
    example('Sam’s question', 'Sam wants to ask more useful questions at practice. The obstacle: forgetting the question once the session starts. The plan: “If practice ends and the coach has a moment, I’ll ask which cue to use next session.” If the coach is busy, Sam writes the question down privately and asks next time. Nothing needs to be posted, and no one needs proof of motivation.'),
    evidence('What the studies found', 'A review brought together 24 effects from 21 articles with 15,907 people. Pairing a wish with its obstacle and an if-then plan helped people reach goals on average: Hedges’ g 0.336, 95 % confidence interval 0.229 to 0.443. A check for publication bias suggested the effect may be smaller. This is an average across very different goals, not a percentage and not a promise for a teenage athlete.',
      ['mcii-goal-attainment', 'mcii-trim-and-fill'], { simple: 'On average it helped, a little. Averages don’t predict what happens to one person.' }),
    visual('mcii-interval'),
    scenario([
      node('a', 'Which plan is the most usable?', [
        ['“I will be disciplined.”', 'more_info', 'It names a wish but no moment and no action, so it’s hard to start.'],
        ['“Whenever anything goes wrong, I’ll train harder.”', 'unsafe', 'Training harder isn’t always safe, for example when you’re hurt or exhausted.'],
        ['“After I check tomorrow’s timetable, I’ll pack what I need.”', 'best', 'It has a cue you’ll notice and an action you can actually do.'],
      ]),
    ]),
    explain('Room to change it', 'A good plan can also say: “If this can’t fit safely, I’ll ask for help changing it.” Writing your plan down is optional, and nothing here turns into a reminder or a goal tracker.'),
    retrieve('What makes a cue easy to recognise? Then name something that would make your action impractical.', 'A good cue is a moment you’ll definitely notice, like finishing a class or checking a timetable. An action becomes impractical when it needs kit, time or help you won’t have.'),
    reflect('What would you change if the plan didn’t happen?'),
    closing('A plan is a guess about what will help, not a test of your worth.'),
  ],
};

export const L004 = {
  id: 'sc-read-claims', specID: 'L004', revision: 1, title: 'Read the claim before believing the chart', subcategory: 'long-term', minutes: 7,
  stage: 'compare', age: mental,
  concepts: ['long-term.confidence-in-a-claim', 'long-term.relative-and-absolute-effects', 'long-term.reading-a-study', 'long-term.correlation-and-causation'],
  tags: ['evidence', 'marketing', 'supplements'], related: ['su-evidence', 'su-marketing', 'su-checklist'],
  blocks: [
    opening('A chart can be accurate and still lead you to the wrong conclusion. The first question isn’t whether it looks scientific. It’s what the numbers actually stand for.'),
    example('“Cuts risk by half”', 'A made-up advert says a routine “cuts risk by half”. In the made-up numbers, one group has 2 events among 100 people and the other has 1. The relative drop is half. The absolute difference is 1 event per 100 people. Both describe the same example. Neither tells you whether the study was fair or whether it applies to you.'),
    visual('relative-absolute'),
    explain('Five questions', 'Who was studied? What was compared? What was measured? How uncertain is the result? What might make it less relevant to you?\n\nA change in a lab marker isn’t automatically a change in sport performance. A finding in adults isn’t automatically advice for teenagers. An influencer’s improvement doesn’t prove what caused it: their training, sleep and many other things may have changed too.'),
    explain('Two things people mix up', '“Not proven” and “proven not to work” are different: the first can mean nobody has tested it well yet. And a confidence interval is about how uncertain an average is. It is not the range of results individual people got.'),
    evidence('Why we teach this', 'Studies of teaching critical thinking directly found students’ critical-thinking scores improved on average. That’s our reason for teaching the questions with real cases. The five questions themselves are our own framework, not a tested instrument.',
      ['critical-thinking-teaching'], { simple: 'Thinking skills can be taught. Our five questions are a tool we wrote, not a test.' }),
    scenario([
      node('a', 'A supplement company shares a study where adults improved on a strength test. It claims the product guarantees faster sprinting for teenagers. What’s the most sensible response?', [
        ['Believe it: there’s a study.', 'unsafe', 'The study doesn’t match the claim: different people and a different outcome.'],
        ['Ask which product was tested, who took part and whether sprinting was measured.', 'best', 'The strength result answers none of the three. That doesn’t prove the product does nothing; the advert asks the evidence to carry more than it can.'],
        ['Decide all supplement research is fake.', 'more_info', 'Rejecting every source is as unhelpful as believing every claim.'],
      ], 'b'),
      node('b', 'Now the company adds a study in teenage sprinters, using the same product. What changed?', [
        ['The population and the outcome now match the claim better.', 'best', 'Closer. You’d still ask how big and how uncertain the effect was, and about side effects and rules.'],
        ['Nothing changed.', 'more_info', 'Who was studied and what was measured matter a lot for whether it applies to you.'],
      ]),
    ]),
    retrieve('Why are “not proven” and “proven ineffective” different? And why isn’t a confidence interval the range of individual results?', '“Not proven” can mean too little good research; “proven ineffective” needs good studies that found nothing. A confidence interval shows uncertainty about the average, while individual people can land far outside it.'),
    reflect('Pick one claim you believe right now. What evidence would make you more confident, and what would make you change your mind?'),
    closing('You can be open-minded without accepting every claim, and sceptical without rejecting every source.'),
  ],
};

export const L005 = {
  id: 'ps-reset', specID: 'L005', revision: 2, replaces: 'ps-reset', title: 'A reset after a mistake', subcategory: 'psychology', minutes: 5,
  stage: 'apply', age: mental, concepts: ['psychology.after-a-mistake'],
  tags: ['mistakes', 'pressure', 'focus'], related: ['mistakes', 'ps-self-talk', 'confidence'],
  changeSummary: 'Rewritten with a four-step reset, the evidence and its limits, and a practice scenario.',
  blocks: [
    opening('The mistake has already happened. The next task hasn’t. You don’t have to like the mistake to choose where your attention goes next.'),
    example('Two moments', 'A tennis player misses an easy return and starts replaying the swing. A basketball player loses the ball and stays angry while the other team attacks. In both cases a full technical analysis may help later, but right now it’s badly timed. The job now is picking the next useful action.'),
    explain('A reset to practise', 'Notice what happened, in plain words. Let one comfortable breath happen if it helps. Orient to something relevant: your position, a target, a teammate, your next role. Choose one action.\n\nThis is a routine to rehearse in practice, not a clinical technique and not a guarantee. If breathing exercises aren’t for you, use a look at a spot, a tap or another familiar physical reset instead.'),
    visual('reset-steps'),
    evidence('What the research says, honestly', 'Studies of short, task-focused self-talk found benefits on average for sport tasks, depending on the task and practice. Newer reviews show that evidence for mental-skills programs varies a lot in quality, with certainty generally very low. So we don’t promise this exact sequence prevents choking or treats anxiety.',
      ['self-talk', 'psych-interventions-limited', 'psych-credibility'], { simple: 'Short task cues help some people some of the time. Nothing here is guaranteed.' }),
    scenario([
      node('a', 'After a turnover, three cues come to mind. Which one gives you a next task?', [
        ['“Don’t mess up again.”', 'more_info', 'It keeps your attention on the thing you’re afraid of and says nothing about what to do.'],
        ['“I’m the best player here.”', 'more_info', 'It might not feel believable right now, and it doesn’t name an action.'],
        ['“Find my defensive assignment.”', 'best', 'It points to the next job. In another sport the useful cue changes; there’s no universal phrase.'],
      ]),
    ]),
    retrieve('When is the right time to analyse what went wrong technically?', 'Usually later, in a debrief, not in the next play. A coach may still give a quick safety or technique instruction in the moment.'),
    reflect('What short cue would fit a mistake you often make? Try it in a normal practice before relying on it in competition.'),
    closing('A reset doesn’t erase the last play. It helps you arrive at the next one.'),
  ],
};

export const L006 = {
  id: 'confidence', specID: 'L006', revision: 2, replaces: 'confidence', title: 'Confidence when certainty is impossible', subcategory: 'psychology', minutes: 5,
  stage: 'understand', age: mental, concepts: ['psychology.confidence-from-preparation', 'psychology.acting-with-nerves'],
  tags: ['confidence', 'pressure', 'game-day'], related: ['pressure', 'ps-nerves-excitement', 'ps-routines'],
  changeSummary: 'Rewritten: confidence from preparation, with an honest look at the evidence.',
  blocks: [
    opening('Confidence doesn’t require knowing you’ll win. Nobody has that information. It can mean knowing what you’ve prepared and what you’ll do when things get difficult.'),
    example('Alex before a competition', 'Alex is nervous before a competition and decides that must mean they aren’t ready. But nervousness is a feeling, not a full report on preparation. Alex has practised the opening routine, knows the equipment and has talked through a task cue with the coach. Those facts stay true when the feeling changes.'),
    explain('Three lists', 'Make three lists, in your head or privately: what I’ve practised; what I can choose during the event; who can help if something changes. Skip made-up reassurance. “I’ll definitely win” isn’t evidence. “I’ve rehearsed the first sequence” is. If preparation is incomplete, confidence can include admitting that and choosing a sensible next step.'),
    visual('know-cannot-know'),
    evidence('What the research can tell you', 'The sports-psychology research doesn’t support one guaranteed confidence method: most findings are weak and certainty is generally low. This lesson teaches a way to think about preparation, not a treatment for distress and not a claim that thoughts control results.',
      ['psych-interventions-limited', 'psych-credibility'], { simple: 'No single confidence trick is proven. Preparation is something you can point to.' }),
    evidence('When it’s more than nerves', 'Worry that keeps going and gets in the way of daily life deserves support beyond an app lesson. Getting that support is a professional’s job, not a test you pass alone.',
      ['mental-health-care'], { cls: 'guidance' }),
    scenario([
      node('a', 'You feel nervous but have a clear routine. What do you do?', [
        ['Wait until the nerves disappear.', 'more_info', 'They may not disappear before the start, and you don’t need them to.'],
        ['Force yourself to feel invincible.', 'more_info', 'Forcing a feeling rarely works and isn’t needed to perform.'],
        ['Start the routine and let the feeling be there.', 'best', 'A practical option. It isn’t the only acceptable experience, and you can ask for support.'],
      ]),
    ], { personalRoute: 'support' }),
    explain('If your body feels wrong', 'If the feeling comes with worrying physical symptoms, this lesson can’t tell what’s causing them. Tell a coach, athletic trainer or doctor.'),
    retrieve('Give an example of realistic confidence that makes no prediction about winning.', 'For example: “I’ve practised my start ten times this week and I know my cue for after a mistake.” It points to preparation, not to the result.'),
    reflect('What evidence of your preparation do you overlook when you’re nervous?'),
    closing('You can take a prepared action without first becoming certain.'),
  ],
};

export const L007 = {
  id: 'ps-identity', specID: 'L007', revision: 2, replaces: 'ps-identity', title: 'Your identity has more than one role', subcategory: 'psychology', minutes: 6,
  stage: 'understand', age: mental, concepts: ['psychology.injury-and-identity', 'long-term.identity-beyond-sport'],
  tags: ['identity', 'injury', 'support'], related: ['ps-mental-health', 'ps-bad-games', 'sc-future-self'],
  changeSummary: 'Rewritten around roles, a teammate scenario and where to find support.',
  blocks: [
    opening('Sport can matter deeply without being the only thing that makes you matter. A result can change a season. It doesn’t sum up a person.'),
    example('A paused season', 'Imagine an athlete whose season pauses because of injury, selection or a change at home. “I can’t do my usual role today” is a hard fact. “There’s nothing valuable about me now” is a much bigger conclusion, and the fact doesn’t support it.'),
    explain('Name your roles', 'Think of roles you already have, including ordinary ones: friend, student, sibling, teammate, curious beginner, someone who keeps promises or makes others laugh. You don’t have to be great at each. This isn’t another checklist to achieve. It’s noticing that life has several sources of connection and meaning.'),
    visual('roles'),
    evidence('Where this comes from', 'Youth sport guidance puts health, education and social development inside athletic development. The 2026 mental-health guidance also talks about transitions and professional support. This lesson doesn’t claim that listing roles prevents mental illness. It’s an invitation to widen the conversation.',
      ['youth-development', 'mental-health-care'], { cls: 'guidance' }),
    scenario([
      node('a', 'An injured teammate says they feel useless. Which response is most supportive?', [
        ['“At least it’s not worse.”', 'more_info', 'It brushes past how they feel.'],
        ['“You’re still part of the team. What support would be useful?”', 'best', 'It makes room for their experience without shrinking it or adding pressure.'],
        ['“Use the time to be productive at everything else.”', 'more_info', 'It swaps one pressure for another.'],
      ]),
    ], { personalRoute: 'support' }),
    safety('If a teammate seems unsafe or seriously distressed, involve an adult or professional support. Don’t rely on a lesson.', 'support'),
    retrieve('How can a result be important without deciding what you’re worth?', 'A result tells you about one performance on one day. It can matter for your goals, while your worth comes from who you are across your roles and relationships.'),
    reflect('Who knows you beyond your results? Is there a relationship or interest you’d like to make room for?'),
    closing('Changing direction can be a thoughtful decision. You can stay a whole person while caring seriously about sport.'),
  ],
};
