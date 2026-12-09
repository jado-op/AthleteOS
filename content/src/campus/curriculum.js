/**
 * The Campus curriculum map: the 156 lesson concepts from the owner's Campus
 * specification (chapter 4), each with its objective and transfer question, mapped
 * to the lessons that exist (content audit, 9 December 2026).
 *
 * status: `worked` = a worked manuscript from the specification is the lesson;
 * `existing` = an existing lesson teaches it (not re-audited against the specification);
 * `partial` = an existing lesson touches it, a full lesson is still to write;
 * `brief` = an authoring brief only: nothing is published for it until a full
 * manuscript is written and checked.
 */
export const CONCEPTS = [
 {
  "id": "athle.concept.nutrition.food-has-several-jobs",
  "subcategory": "nutrition",
  "title": "Food has several jobs",
  "objective": "Explain fuel, repair and normal growth without sorting foods into moral categories.",
  "transfer": "A teammate calls a familiar staple a bad food. What useful question replaces that label?",
  "status": "existing",
  "lessons": [
   "fuel-basics"
  ]
 },
 {
  "id": "athle.concept.nutrition.carbohydrate-is-working-fuel",
  "subcategory": "nutrition",
  "title": "Carbohydrate is working fuel",
  "objective": "Connect carbohydrate availability to demanding activity without prescribing grams.",
  "transfer": "Compare a long tournament day with a short technical practice: what context matters?",
  "status": "existing",
  "lessons": [
   "nu-carbs"
  ]
 },
 {
  "id": "athle.concept.nutrition.protein-without-obsession",
  "subcategory": "nutrition",
  "title": "Protein without obsession",
  "objective": "Explain repair and adaptation while challenging the idea that every food needs added protein.",
  "transfer": "An influencer says protein alone builds strength. What is missing?",
  "status": "existing",
  "lessons": [
   "nu-protein"
  ]
 },
 {
  "id": "athle.concept.nutrition.dietary-fat-and-variety",
  "subcategory": "nutrition",
  "title": "Dietary fat and variety",
  "objective": "Recognize that a balanced food pattern includes fats and diverse foods.",
  "transfer": "Why is removing a whole nutrient group not a sensible default?",
  "status": "existing",
  "lessons": [
   "nu-fats"
  ]
 },
 {
  "id": "athle.concept.nutrition.before-practice",
  "subcategory": "nutrition",
  "title": "Before practice",
  "objective": "Discuss familiarity, comfort, timing and practical access as considerations.",
  "transfer": "A new food before a final is marketed as optimal. What uncertainty would you avoid?",
  "status": "existing",
  "lessons": [
   "nu-pre-practice"
  ]
 },
 {
  "id": "athle.concept.nutrition.after-practice",
  "subcategory": "nutrition",
  "title": "After practice",
  "objective": "Explain that recovery includes ordinary food, fluids and rest rather than a magic window.",
  "transfer": "The athlete missed a marketed recovery deadline. How can the explanation reduce panic?",
  "status": "existing",
  "lessons": [
   "recovery-eating"
  ]
 },
 {
  "id": "athle.concept.nutrition.tournament-logistics",
  "subcategory": "nutrition",
  "title": "Tournament logistics",
  "objective": "Identify transport, food access, allergies and storage as planning questions.",
  "transfer": "What would you ask the organizer before a day with several events?",
  "status": "partial",
  "lessons": [
   "nu-game-day"
  ]
 },
 {
  "id": "athle.concept.nutrition.hydration-without-a-counter",
  "subcategory": "nutrition",
  "title": "Hydration without a counter",
  "objective": "Explain fluid needs vary with conditions and activity; avoid fixed universal quotas.",
  "transfer": "Why might two athletes in different weather need different plans?",
  "status": "existing",
  "lessons": [
   "hydration",
   "nu-hydration-check"
  ]
 },
 {
  "id": "athle.concept.nutrition.heat-and-help",
  "subcategory": "nutrition",
  "title": "Heat and help",
  "objective": "Recognize that feeling unwell in heat requires immediate support rather than a hydration quiz.",
  "transfer": "Who should be told if an athlete becomes confused or collapses?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.nutrition.energy-availability",
  "subcategory": "nutrition",
  "title": "Energy availability",
  "objective": "Explain that growth and health need energy beyond the exercise itself.",
  "transfer": "Does a stable body weight rule out under-fueling? Explain the limitation.",
  "status": "existing",
  "lessons": [
   "nu-energy-availability",
   "nu-growth"
  ]
 },
 {
  "id": "athle.concept.nutrition.body-comments-and-boundaries",
  "subcategory": "nutrition",
  "title": "Body comments and boundaries",
  "objective": "Practice declining appearance-based advice and requesting qualified help.",
  "transfer": "A coach says to become lighter without assessment. What can the athlete say?",
  "status": "partial",
  "lessons": [
   "nu-food-worries"
  ]
 },
 {
  "id": "athle.concept.nutrition.food-access-and-cultural-flexibility",
  "subcategory": "nutrition",
  "title": "Food access and cultural flexibility",
  "objective": "Find useful questions for school, travel, religious practice and budget constraints.",
  "transfer": "How can a plan respect the food and support actually available?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.supplements.what-a-supplement-can-promise",
  "subcategory": "supplements",
  "title": "What a supplement can promise",
  "objective": "Separate an ingredient study from a finished-product sales claim.",
  "transfer": "Does an impressive ingredient result prove a mixed product works?",
  "status": "existing",
  "lessons": [
   "su-marketing",
   "su-what"
  ]
 },
 {
  "id": "athle.concept.supplements.creatine-literacy",
  "subcategory": "supplements",
  "title": "Creatine literacy",
  "objective": "Describe the studied role of creatine in repeated high-intensity activity without a dosing protocol.",
  "transfer": "What age, health and sport details would a qualified adviser need?",
  "status": "existing",
  "lessons": [
   "su-creatine"
  ]
 },
 {
  "id": "athle.concept.supplements.caffeine-and-energy-drinks",
  "subcategory": "supplements",
  "title": "Caffeine and energy drinks",
  "objective": "Discuss alertness, sleep tradeoffs and variability without recommending youth use.",
  "transfer": "Why is a late-session stimulant not simply free energy?",
  "status": "existing",
  "lessons": [
   "su-caffeine",
   "rc-caffeine-sleep"
  ]
 },
 {
  "id": "athle.concept.supplements.protein-powders",
  "subcategory": "supplements",
  "title": "Protein powders",
  "objective": "Explain convenience versus necessity and the role of ordinary food.",
  "transfer": "What would make convenience useful without making powder essential?",
  "status": "existing",
  "lessons": [
   "su-protein"
  ]
 },
 {
  "id": "athle.concept.supplements.beta-alanine",
  "subcategory": "supplements",
  "title": "Beta-alanine",
  "objective": "Identify task-specific evidence and the difference between sensation and efficacy.",
  "transfer": "Does tingling prove a product is improving performance?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.supplements.nitrate-and-beetroot",
  "subcategory": "supplements",
  "title": "Nitrate and beetroot",
  "objective": "Explain why protocol, training status and outcome matter.",
  "transfer": "Would a result in one endurance test establish benefit in every sport?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.supplements.bicarbonate",
  "subcategory": "supplements",
  "title": "Bicarbonate",
  "objective": "Teach why gastrointestinal effects and context complicate performance claims.",
  "transfer": "Why should a lesson not become a self-experiment dosing guide?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.supplements.iron-and-vitamin-d",
  "subcategory": "supplements",
  "title": "Iron and vitamin D",
  "objective": "Separate treating a confirmed deficiency from taking extra for performance.",
  "transfer": "Why is fatigue alone insufficient to choose a supplement?",
  "status": "existing",
  "lessons": [
   "nu-iron",
   "su-vitamins"
  ]
 },
 {
  "id": "athle.concept.supplements.bcaas-and-proprietary-blends",
  "subcategory": "supplements",
  "title": "BCAAs and proprietary blends",
  "objective": "Ask whether evidence adds benefit beyond adequate nutrition and what is undisclosed.",
  "transfer": "What can you conclude if ingredient amounts are missing?",
  "status": "partial",
  "lessons": [
   "su-marketing"
  ]
 },
 {
  "id": "athle.concept.supplements.pre-workout-stacking",
  "subcategory": "supplements",
  "title": "Pre-workout stacking",
  "objective": "Identify overlapping stimulants and unknown mixtures as reasons to seek qualified advice.",
  "transfer": "Two labels use different ingredient names: what might still overlap?",
  "status": "existing",
  "lessons": [
   "su-preworkout"
  ]
 },
 {
  "id": "athle.concept.supplements.contamination-and-certification",
  "subcategory": "supplements",
  "title": "Contamination and certification",
  "objective": "Explain third-party batch testing reduces some uncertainty but guarantees neither safety nor eligibility.",
  "transfer": "What does a quality seal fail to prove?",
  "status": "existing",
  "lessons": [
   "su-risks"
  ]
 },
 {
  "id": "athle.concept.supplements.anti-doping-dates",
  "subcategory": "supplements",
  "title": "Anti-doping dates",
  "objective": "Distinguish legality, medical appropriateness and sport eligibility.",
  "transfer": "Why must a current official source be checked before a medication decision?",
  "status": "partial",
  "lessons": [
   "su-risks"
  ]
 },
 {
  "id": "athle.concept.supplements.sarms-and-muscle-marketing",
  "subcategory": "supplements",
  "title": "SARMs and muscle marketing",
  "objective": "Reject supplement-like branding as evidence of approval or safety.",
  "transfer": "What should you do when an online seller calls a product research- only?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.supplements.reading-a-supplement-study",
  "subcategory": "supplements",
  "title": "Reading a supplement study",
  "objective": "Find population, comparator, outcome, uncertainty and conflicts of interest.",
  "transfer": "Would a short adult trial answer long-term safety for a teenager?",
  "status": "existing",
  "lessons": [
   "su-evidence",
   "su-checklist"
  ]
 },
 {
  "id": "athle.concept.substances.alcohol-and-decisions",
  "subcategory": "substances",
  "title": "Alcohol and decisions",
  "objective": "Discuss impairment and safety without inventing a recovery percentage.",
  "transfer": "A teammate offers to drive after drinking. What safe alternative can you arrange?",
  "status": "existing",
  "lessons": [
   "sub-alcohol"
  ]
 },
 {
  "id": "athle.concept.substances.overdose-is-not-sleep",
  "subcategory": "substances",
  "title": "Overdose is not sleep",
  "objective": "Recognize unresponsiveness and abnormal breathing as emergency concerns.",
  "transfer": "Why is waiting until morning an unsafe response?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.substances.nicotine-and-dependence",
  "subcategory": "substances",
  "title": "Nicotine and dependence",
  "objective": "Explain dependence without calling users weak or immoral.",
  "transfer": "How can a teammate offer support rather than shame?",
  "status": "existing",
  "lessons": [
   "sub-nicotine"
  ]
 },
 {
  "id": "athle.concept.substances.vapes-and-pouches",
  "subcategory": "substances",
  "title": "Vapes and pouches",
  "objective": "Separate reduced smoke exposure from harmlessness for a young non-user.",
  "transfer": "Does smoke-free mean risk-free?",
  "status": "existing",
  "lessons": [
   "sub-vapes-pouches"
  ]
 },
 {
  "id": "athle.concept.substances.cannabis-and-coordination",
  "subcategory": "substances",
  "title": "Cannabis and coordination",
  "objective": "Explain acute attention and coordination concerns with youth- specific caution.",
  "transfer": "Why is training or driving while impaired unsafe?",
  "status": "existing",
  "lessons": [
   "sub-cannabis"
  ]
 },
 {
  "id": "athle.concept.substances.saying-no-without-a-speech",
  "subcategory": "substances",
  "title": "Saying no without a speech",
  "objective": "Rehearse a short refusal, repeated boundary and exit with support.",
  "transfer": "What could you say if a friend keeps insisting?",
  "status": "existing",
  "lessons": [
   "sub-saying-no"
  ]
 },
 {
  "id": "athle.concept.substances.helping-a-friend",
  "subcategory": "substances",
  "title": "Helping a friend",
  "objective": "Distinguish immediate emergency action from a later supportive conversation.",
  "transfer": "When should you involve an adult even if a friend is embarrassed?",
  "status": "partial",
  "lessons": [
   "sub-saying-no"
  ]
 },
 {
  "id": "athle.concept.substances.asking-for-help-after-a-lapse",
  "subcategory": "substances",
  "title": "Asking for help after a lapse",
  "objective": "Treat support-seeking as a practical next step and avoid mandatory disclosure.",
  "transfer": "What is one confidential question you could ask a qualified professional?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.sleep.sleep-is-an-opportunity",
  "subcategory": "sleep",
  "title": "Sleep is an opportunity",
  "objective": "Explain sleep opportunity versus sleep achieved and the adolescent guidance range.",
  "transfer": "If time in bed increases, must measured sleep increase equally?",
  "status": "worked",
  "lessons": [
   "sr-how-much"
  ]
 },
 {
  "id": "athle.concept.sleep.your-sleep-schedule",
  "subcategory": "sleep",
  "title": "Your sleep schedule",
  "objective": "Identify school, travel, family and training constraints.",
  "transfer": "Which part of an evening can you influence and which requires support?",
  "status": "existing",
  "lessons": [
   "sr-school-stress"
  ]
 },
 {
  "id": "athle.concept.sleep.one-poor-night",
  "subcategory": "sleep",
  "title": "One poor night",
  "objective": "Avoid catastrophizing while respecting fatigue and the existing plan.",
  "transfer": "What would you tell a teammate who thinks one poor night guarantees failure?",
  "status": "worked",
  "lessons": [
   "sr-how-much"
  ]
 },
 {
  "id": "athle.concept.sleep.sleep-regularity",
  "subcategory": "sleep",
  "title": "Sleep regularity",
  "objective": "Compare patterns across nights without a perfect-bedtime streak.",
  "transfer": "How might an exam week change what is realistic?",
  "status": "existing",
  "lessons": [
   "sr-consistency"
  ]
 },
 {
  "id": "athle.concept.sleep.pre-game-nerves-at-night",
  "subcategory": "sleep",
  "title": "Pre-game nerves at night",
  "objective": "Offer a calm planning exercise without promising sleep on command.",
  "transfer": "What can be prepared earlier to reduce decisions in bed?",
  "status": "partial",
  "lessons": [
   "ps-nerves-excitement"
  ]
 },
 {
  "id": "athle.concept.sleep.naps-and-context",
  "subcategory": "sleep",
  "title": "Naps and context",
  "objective": "Discuss timing, opportunity and individual response without prescribing a universal duration.",
  "transfer": "What tradeoff might a late nap create for someone?",
  "status": "existing",
  "lessons": [
   "sr-naps"
  ]
 },
 {
  "id": "athle.concept.sleep.travel-and-unfamiliar-rooms",
  "subcategory": "sleep",
  "title": "Travel and unfamiliar rooms",
  "objective": "Plan practical support and routines while acknowledging limited control.",
  "transfer": "What can be packed or asked about before travel?",
  "status": "existing",
  "lessons": [
   "sr-travel"
  ]
 },
 {
  "id": "athle.concept.sleep.rest-days-are-training-decisions",
  "subcategory": "sleep",
  "title": "Rest days are training decisions",
  "objective": "Explain recovery as part of preparation rather than lost discipline.",
  "transfer": "How can you judge a rest decision without using guilt?",
  "status": "existing",
  "lessons": [
   "rest-days"
  ]
 },
 {
  "id": "athle.concept.sleep.soreness-is-not-the-objective",
  "subcategory": "sleep",
  "title": "Soreness is not the objective",
  "objective": "Separate an unpleasant sensation from evidence of productive adaptation.",
  "transfer": "Does a painless session necessarily fail to work?",
  "status": "existing",
  "lessons": [
   "ts-soreness"
  ]
 },
 {
  "id": "athle.concept.sleep.recovery-products",
  "subcategory": "sleep",
  "title": "Recovery products",
  "objective": "Distinguish comfort, readiness, long-term adaptation and sales claims.",
  "transfer": "What outcome would a recovery-device study need to measure?",
  "status": "partial",
  "lessons": [
   "rc-cold-water"
  ]
 },
 {
  "id": "athle.concept.sleep.when-sleep-needs-support",
  "subcategory": "sleep",
  "title": "When sleep needs support",
  "objective": "Explain that persistent difficulty or daytime impairment deserves qualified help.",
  "transfer": "Why can an app lesson not rule out a sleep disorder?",
  "status": "partial",
  "lessons": [
   "sr-how-much"
  ]
 },
 {
  "id": "athle.concept.sleep.recovery-and-relationships",
  "subcategory": "sleep",
  "title": "Recovery and relationships",
  "objective": "Include enjoyable non-sport activities without making leisure another optimization task.",
  "transfer": "What restores you without needing to become a metric?",
  "status": "partial",
  "lessons": [
   "sr-downshift"
  ]
 },
 {
  "id": "athle.concept.body-signals.what-hrv-measures",
  "subcategory": "body-signals",
  "title": "What HRV measures",
  "objective": "Explain variation in beat intervals without assigning good-person or fitness status.",
  "transfer": "Why is a friend's larger number not a target?",
  "status": "existing",
  "lessons": [
   "bs-hrv"
  ]
 },
 {
  "id": "athle.concept.body-signals.your-usual-has-context",
  "subcategory": "body-signals",
  "title": "Your usual has context",
  "objective": "Distinguish repeated comparable observations from one unusual reading.",
  "transfer": "What might change when measurement time or device changes?",
  "status": "worked",
  "lessons": [
   "bs-trends"
  ]
 },
 {
  "id": "athle.concept.body-signals.resting-heart-rate",
  "subcategory": "body-signals",
  "title": "Resting heart rate",
  "objective": "Discuss context and personal patterns without diagnosing from a number.",
  "transfer": "Why should a single reading not explain every symptom?",
  "status": "existing",
  "lessons": [
   "bs-resting-hr"
  ]
 },
 {
  "id": "athle.concept.body-signals.missing-is-not-zero",
  "subcategory": "body-signals",
  "title": "Missing is not zero",
  "objective": "Recognize unavailable, stale and not-authorized data as distinct states.",
  "transfer": "What should a chart show when no sleep data arrived?",
  "status": "worked",
  "lessons": [
   "bs-trends"
  ]
 },
 {
  "id": "athle.concept.body-signals.sleep-stage-estimates",
  "subcategory": "body-signals",
  "title": "Sleep-stage estimates",
  "objective": "Explain estimates from consumer devices and uncertainty.",
  "transfer": "If the watch says little deep sleep but you feel rested, what remains unknown?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.body-signals.recovery-and-strain-labels",
  "subcategory": "body-signals",
  "title": "Recovery and Strain labels",
  "objective": "Teach that vendor labels have proprietary definitions and are not interchangeable.",
  "transfer": "Can two brand scores be averaged into an Athle score?",
  "status": "existing",
  "lessons": [
   "bs-recovery-strain"
  ]
 },
 {
  "id": "athle.concept.body-signals.feelings-and-devices-disagree",
  "subcategory": "body-signals",
  "title": "Feelings and devices disagree",
  "objective": "Use symptoms, context and data together without dismissing the athlete.",
  "transfer": "Which input has safety priority when pain is reported?",
  "status": "worked",
  "lessons": [
   "bs-trends"
  ]
 },
 {
  "id": "athle.concept.body-signals.turning-measurement-down",
  "subcategory": "body-signals",
  "title": "Turning measurement down",
  "objective": "Normalize hiding optional metrics when they become unhelpful.",
  "transfer": "What would make a metric worth keeping in your routine?",
  "status": "partial",
  "lessons": [
   "healthy-data"
  ]
 },
 {
  "id": "athle.concept.digital.attention-has-a-direction",
  "subcategory": "digital",
  "title": "Attention has a direction",
  "objective": "Identify the task and the competing cue without fake brain diagrams.",
  "transfer": "What deserves your attention in the next short block?",
  "status": "worked",
  "lessons": [
   "dg-attention"
  ]
 },
 {
  "id": "athle.concept.digital.notifications-and-friction",
  "subcategory": "digital",
  "title": "Notifications and friction",
  "objective": "Try a voluntary environment change while preserving important contacts.",
  "transfer": "Which notification can wait and which cannot?",
  "status": "existing",
  "lessons": [
   "dg-notifications"
  ]
 },
 {
  "id": "athle.concept.digital.phone-free-practice-windows",
  "subcategory": "digital",
  "title": "Phone-free practice windows",
  "objective": "Make a bounded experiment instead of a permanent purity rule.",
  "transfer": "How will a teammate reach you if something urgent happens?",
  "status": "partial",
  "lessons": [
   "dg-before-games"
  ]
 },
 {
  "id": "athle.concept.digital.social-comparison",
  "subcategory": "digital",
  "title": "Social comparison",
  "objective": "Separate a selected highlight from a person's whole training life.",
  "transfer": "What information is missing from a perfect training clip?",
  "status": "existing",
  "lessons": [
   "dg-comparison"
  ]
 },
 {
  "id": "athle.concept.digital.the-bedtime-scroll",
  "subcategory": "digital",
  "title": "The bedtime scroll",
  "objective": "Notice displacement and arousal without claiming blue light explains everything.",
  "transfer": "Which part of the evening experiment is actually being changed?",
  "status": "existing",
  "lessons": [
   "dg-sleep"
  ]
 },
 {
  "id": "athle.concept.digital.study-and-retrieval",
  "subcategory": "digital",
  "title": "Study and retrieval",
  "objective": "Practice recalling instead of continually rereading.",
  "transfer": "Can you explain yesterday's concept before opening the notes?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.digital.multitasking-costs",
  "subcategory": "digital",
  "title": "Multitasking costs",
  "objective": "Compare task switching with genuinely parallel low-demand activities.",
  "transfer": "Why might a technique explanation and a message thread compete?",
  "status": "partial",
  "lessons": [
   "dg-attention"
  ]
 },
 {
  "id": "athle.concept.digital.algorithmic-persuasion",
  "subcategory": "digital",
  "title": "Algorithmic persuasion",
  "objective": "Recognize incentives, repetition and paid promotion.",
  "transfer": "Does seeing a claim repeatedly make it independent evidence?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.digital.online-conflict-and-abuse",
  "subcategory": "digital",
  "title": "Online conflict and abuse",
  "objective": "Prioritize safety, support and platform controls without requiring screenshots of private messages.",
  "transfer": "Who could help if online contact feels threatening?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.digital.a-personal-attention-experiment",
  "subcategory": "digital",
  "title": "A personal attention experiment",
  "objective": "Choose one small change, observe its usefulness and keep the right to stop.",
  "transfer": "What result would make you revise your first assumption?",
  "status": "worked",
  "lessons": [
   "dg-attention",
   "dg-intentional"
  ]
 },
 {
  "id": "athle.concept.psychology.control-and-influence",
  "subcategory": "psychology",
  "title": "Control and influence",
  "objective": "Distinguish controllable actions, influence and uncontrollable outcomes.",
  "transfer": "Which part of a selection decision can you prepare for?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.psychology.process-and-outcome-goals",
  "subcategory": "psychology",
  "title": "Process and outcome goals",
  "objective": "Translate an ambition into a task cue without dismissing winning.",
  "transfer": "What could you do on the next play even if the score is bad?",
  "status": "existing",
  "lessons": [
   "ps-goals"
  ]
 },
 {
  "id": "athle.concept.psychology.confidence-from-preparation",
  "subcategory": "psychology",
  "title": "Confidence from preparation",
  "objective": "Build a concrete evidence list rather than a forced affirmation.",
  "transfer": "What have you practiced that you can use today?",
  "status": "worked",
  "lessons": [
   "confidence"
  ]
 },
 {
  "id": "athle.concept.psychology.acting-with-nerves",
  "subcategory": "psychology",
  "title": "Acting with nerves",
  "objective": "Explain that uncomfortable feelings do not always prevent useful action.",
  "transfer": "Can you choose a cue without first eliminating every nervous feeling?",
  "status": "existing",
  "lessons": [
   "pressure",
   "ps-nerves-excitement",
   "confidence"
  ]
 },
 {
  "id": "athle.concept.psychology.a-pre-performance-routine",
  "subcategory": "psychology",
  "title": "A pre-performance routine",
  "objective": "Design a short flexible sequence rehearsed in practice.",
  "transfer": "How would the routine change if the start time moved?",
  "status": "existing",
  "lessons": [
   "ps-routines"
  ]
 },
 {
  "id": "athle.concept.psychology.instructional-self-talk",
  "subcategory": "psychology",
  "title": "Instructional self-talk",
  "objective": "Use a brief task-relevant cue with sport context.",
  "transfer": "Which phrase tells you what to do rather than what not to do?",
  "status": "existing",
  "lessons": [
   "ps-self-talk"
  ]
 },
 {
  "id": "athle.concept.psychology.motivational-self-talk",
  "subcategory": "psychology",
  "title": "Motivational self-talk",
  "objective": "Choose believable supportive words without magical promises.",
  "transfer": "What would you say to a teammate in the same moment?",
  "status": "existing",
  "lessons": [
   "ps-self-talk"
  ]
 },
 {
  "id": "athle.concept.psychology.after-a-mistake",
  "subcategory": "psychology",
  "title": "After a mistake",
  "objective": "Acknowledge, orient and return to the next task.",
  "transfer": "When is analysis useful and when does it distract?",
  "status": "worked",
  "lessons": [
   "ps-reset",
   "mistakes"
  ]
 },
 {
  "id": "athle.concept.psychology.attention-under-pressure",
  "subcategory": "psychology",
  "title": "Attention under pressure",
  "objective": "Select an external task cue when appropriate and avoid overloading conscious instructions.",
  "transfer": "What is the single useful thing to notice now?",
  "status": "existing",
  "lessons": [
   "ps-focus"
  ]
 },
 {
  "id": "athle.concept.psychology.imagery-as-rehearsal",
  "subcategory": "psychology",
  "title": "Imagery as rehearsal",
  "objective": "Imagine task details and coping, while acknowledging variable imagery ability.",
  "transfer": "What is an alternative if pictures in your mind are unclear?",
  "status": "existing",
  "lessons": [
   "ps-imagery"
  ]
 },
 {
  "id": "athle.concept.psychology.breathing-as-an-option",
  "subcategory": "psychology",
  "title": "Breathing as an option",
  "objective": "Offer comfortable breathing without breath holds or treatment claims.",
  "transfer": "When should you stop an exercise that makes you dizzy?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.psychology.acceptance-and-action",
  "subcategory": "psychology",
  "title": "Acceptance and action",
  "objective": "Allow a thought to be present without treating it as a command.",
  "transfer": "Does thinking you may fail require you to quit?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.psychology.perfectionism-and-standards",
  "subcategory": "psychology",
  "title": "Perfectionism and standards",
  "objective": "Separate careful preparation from impossible error-free demands.",
  "transfer": "What would a demanding but achievable standard look like?",
  "status": "existing",
  "lessons": [
   "ps-perfectionism"
  ]
 },
 {
  "id": "athle.concept.psychology.losing-without-a-verdict",
  "subcategory": "psychology",
  "title": "Losing without a verdict",
  "objective": "Describe an outcome before making claims about identity.",
  "transfer": "What did the result tell you and what did it not tell you?",
  "status": "existing",
  "lessons": [
   "ps-bad-games"
  ]
 },
 {
  "id": "athle.concept.psychology.feedback-conversations",
  "subcategory": "psychology",
  "title": "Feedback conversations",
  "objective": "Ask for one observable adjustment and clarify ambiguous language.",
  "transfer": "What does try harder mean in a specific movement?",
  "status": "existing",
  "lessons": [
   "feedback",
   "coach"
  ]
 },
 {
  "id": "athle.concept.psychology.conflict-with-a-teammate",
  "subcategory": "psychology",
  "title": "Conflict with a teammate",
  "objective": "Practice naming a behavior, its effect and a request.",
  "transfer": "How can you disagree without guessing their motives?",
  "status": "partial",
  "lessons": [
   "teammates"
  ]
 },
 {
  "id": "athle.concept.psychology.leadership-as-behavior",
  "subcategory": "psychology",
  "title": "Leadership as behavior",
  "objective": "Use listening, preparation and repair rather than dominance.",
  "transfer": "What can a quiet teammate contribute to leadership?",
  "status": "existing",
  "lessons": [
   "leadership"
  ]
 },
 {
  "id": "athle.concept.psychology.team-belonging",
  "subcategory": "psychology",
  "title": "Team belonging",
  "objective": "Identify supportive behaviors and boundaries around exclusion.",
  "transfer": "When is speaking to a responsible adult appropriate?",
  "status": "partial",
  "lessons": [
   "teammates"
  ]
 },
 {
  "id": "athle.concept.psychology.enjoyment-and-commitment",
  "subcategory": "psychology",
  "title": "Enjoyment and commitment",
  "objective": "Recognize that enjoyment can change and goals can be reconsidered.",
  "transfer": "What part of sport still matters to you?",
  "status": "existing",
  "lessons": [
   "ps-keep-it-fun",
   "ps-motivation"
  ]
 },
 {
  "id": "athle.concept.psychology.burnout-signals-and-support",
  "subcategory": "psychology",
  "title": "Burnout signals and support",
  "objective": "Teach that persistent distress deserves support without self- diagnosis.",
  "transfer": "Why is more discipline not a universal response to exhaustion?",
  "status": "partial",
  "lessons": [
   "overtraining",
   "ps-mental-health"
  ]
 },
 {
  "id": "athle.concept.psychology.injury-and-identity",
  "subcategory": "psychology",
  "title": "Injury and identity",
  "objective": "Recognize feelings during interruption without giving return-to-play clearance.",
  "transfer": "Which valued roles remain available during recovery?",
  "status": "worked",
  "lessons": [
   "ps-identity"
  ]
 },
 {
  "id": "athle.concept.psychology.pressure-from-others",
  "subcategory": "psychology",
  "title": "Pressure from others",
  "objective": "Separate another person's hopes from your own choices and safety.",
  "transfer": "What boundary would you like help communicating?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.psychology.competition-debrief",
  "subcategory": "psychology",
  "title": "Competition debrief",
  "objective": "Review facts, choices and one next experiment without replaying everything.",
  "transfer": "Which question will help you prepare for next time?",
  "status": "partial",
  "lessons": [
   "ps-bad-games"
  ]
 },
 {
  "id": "athle.concept.psychology.when-mental-skills-are-not-enough",
  "subcategory": "psychology",
  "title": "When mental skills are not enough",
  "objective": "Explain professional support and accessible help routes.",
  "transfer": "What makes asking for help different from failing at a routine?",
  "status": "existing",
  "lessons": [
   "ps-mental-health"
  ]
 },
 {
  "id": "athle.concept.long-term.your-future-self",
  "subcategory": "long-term",
  "title": "Your future self",
  "objective": "Explore a meaningful direction without making age thirty a deadline.",
  "transfer": "What would you like to give yourself a chance to discover?",
  "status": "worked",
  "lessons": [
   "sc-future-self"
  ]
 },
 {
  "id": "athle.concept.long-term.values-before-borrowed-ambition",
  "subcategory": "long-term",
  "title": "Values before borrowed ambition",
  "objective": "Distinguish a personally chosen goal from a copied status symbol.",
  "transfer": "Would this still matter if nobody could see it?",
  "status": "partial",
  "lessons": [
   "sc-future-self"
  ]
 },
 {
  "id": "athle.concept.long-term.motivation-changes",
  "subcategory": "long-term",
  "title": "Motivation changes",
  "objective": "Make a feasible plan that does not depend on constant excitement.",
  "transfer": "What is the smallest useful action on a low-energy day?",
  "status": "existing",
  "lessons": [
   "ps-motivation"
  ]
 },
 {
  "id": "athle.concept.long-term.discipline-without-punishment",
  "subcategory": "long-term",
  "title": "Discipline without punishment",
  "objective": "Use commitments with safety boundaries and revision rights.",
  "transfer": "When would keeping the original plan be the wrong decision?",
  "status": "worked",
  "lessons": [
   "sc-discipline"
  ]
 },
 {
  "id": "athle.concept.long-term.if-then-plans",
  "subcategory": "long-term",
  "title": "If-then plans",
  "objective": "Connect a recognizable cue to a small chosen action.",
  "transfer": "What exactly will remind you to begin?",
  "status": "worked",
  "lessons": [
   "sc-wish-plan"
  ]
 },
 {
  "id": "athle.concept.long-term.wish-obstacle-plan",
  "subcategory": "long-term",
  "title": "Wish obstacle plan",
  "objective": "Connect a desired future to a realistic obstacle and response.",
  "transfer": "Which obstacle can be changed and which needs help?",
  "status": "worked",
  "lessons": [
   "sc-wish-plan"
  ]
 },
 {
  "id": "athle.concept.long-term.environment-design",
  "subcategory": "long-term",
  "title": "Environment design",
  "objective": "Make useful actions easier without blaming character.",
  "transfer": "What could be prepared before the difficult moment?",
  "status": "partial",
  "lessons": [
   "sc-discipline"
  ]
 },
 {
  "id": "athle.concept.long-term.opportunity-cost",
  "subcategory": "long-term",
  "title": "Opportunity cost",
  "objective": "Choose among worthwhile activities and make tradeoffs explicit.",
  "transfer": "What are you saying no to when you say yes here?",
  "status": "partial",
  "lessons": [
   "balance"
  ]
 },
 {
  "id": "athle.concept.long-term.patience-and-time-horizons",
  "subcategory": "long-term",
  "title": "Patience and time horizons",
  "objective": "Distinguish slow learning from a plan that needs revision.",
  "transfer": "What evidence would justify waiting versus changing?",
  "status": "existing",
  "lessons": [
   "years"
  ]
 },
 {
  "id": "athle.concept.long-term.a-lapse-is-information",
  "subcategory": "long-term",
  "title": "A lapse is information",
  "objective": "Review what happened without treating one miss as a broken identity.",
  "transfer": "Which part of the plan was unrealistic?",
  "status": "partial",
  "lessons": [
   "sc-discipline"
  ]
 },
 {
  "id": "athle.concept.long-term.responsibility-and-limits",
  "subcategory": "long-term",
  "title": "Responsibility and limits",
  "objective": "Own a response without claiming control of every outcome.",
  "transfer": "Which factor belongs to the system or another person?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.long-term.becoming-a-beginner",
  "subcategory": "long-term",
  "title": "Becoming a beginner",
  "objective": "Practice asking for instruction and tolerating unfamiliarity.",
  "transfer": "What question would make the next attempt safer or clearer?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.long-term.learning-how-to-learn",
  "subcategory": "long-term",
  "title": "Learning how to learn",
  "objective": "Use retrieval, explanation and spaced revisits.",
  "transfer": "Can you teach the idea in your own words?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.long-term.confidence-in-a-claim",
  "subcategory": "long-term",
  "title": "Confidence in a claim",
  "objective": "Match certainty to evidence instead of sounding decisive.",
  "transfer": "What would change your mind?",
  "status": "worked",
  "lessons": [
   "sc-read-claims"
  ]
 },
 {
  "id": "athle.concept.long-term.correlation-and-causation",
  "subcategory": "long-term",
  "title": "Correlation and causation",
  "objective": "Identify an alternative explanation for a pattern.",
  "transfer": "Does buying a device cause success if successful athletes own it?",
  "status": "partial",
  "lessons": [
   "sc-read-claims"
  ]
 },
 {
  "id": "athle.concept.long-term.relative-and-absolute-effects",
  "subcategory": "long-term",
  "title": "Relative and absolute effects",
  "objective": "Interpret a relative claim using a clearly labeled hypothetical baseline.",
  "transfer": "What important denominator is missing from this advertisement?",
  "status": "worked",
  "lessons": [
   "sc-read-claims"
  ]
 },
 {
  "id": "athle.concept.long-term.reading-a-study",
  "subcategory": "long-term",
  "title": "Reading a study",
  "objective": "Locate population, comparator, outcome, duration and uncertainty.",
  "transfer": "Was the study actually about people like you?",
  "status": "worked",
  "lessons": [
   "sc-read-claims",
   "su-evidence"
  ]
 },
 {
  "id": "athle.concept.long-term.influencers-and-incentives",
  "subcategory": "long-term",
  "title": "Influencers and incentives",
  "objective": "Separate expertise, financial interest and evidence.",
  "transfer": "What is being sold alongside the claim?",
  "status": "partial",
  "lessons": [
   "sc-influencers"
  ]
 },
 {
  "id": "athle.concept.long-term.respectful-disagreement",
  "subcategory": "long-term",
  "title": "Respectful disagreement",
  "objective": "Ask for reasons and alternatives without automatic obedience or blanket distrust.",
  "transfer": "How can you question a painful drill safely?",
  "status": "partial",
  "lessons": [
   "coach"
  ]
 },
 {
  "id": "athle.concept.long-term.changing-your-mind",
  "subcategory": "long-term",
  "title": "Changing your mind",
  "objective": "Treat revision as a response to evidence rather than defeat.",
  "transfer": "Which new fact would alter your plan?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.long-term.identity-beyond-sport",
  "subcategory": "long-term",
  "title": "Identity beyond sport",
  "objective": "Name relationships, interests and roles outside performance.",
  "transfer": "What would still matter if your season paused?",
  "status": "worked",
  "lessons": [
   "ps-identity"
  ]
 },
 {
  "id": "athle.concept.long-term.school-money-and-time",
  "subcategory": "long-term",
  "title": "School money and time",
  "objective": "Discuss budgeting attention and resources without financial advice.",
  "transfer": "Which commitment needs a conversation before the week fills up?",
  "status": "existing",
  "lessons": [
   "balance"
  ]
 },
 {
  "id": "athle.concept.long-term.transitions-and-endings",
  "subcategory": "long-term",
  "title": "Transitions and endings",
  "objective": "Allow changing teams, sports or ambitions with support.",
  "transfer": "What might you carry forward from an experience you leave?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.long-term.your-own-definition-of-success",
  "subcategory": "long-term",
  "title": "Your own definition of success",
  "objective": "Write a flexible description of a life worth pursuing.",
  "transfer": "How will you know the goal still belongs to you?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.training-science.stimulus-recovery-adaptation",
  "subcategory": "training-science",
  "title": "Stimulus recovery adaptation",
  "objective": "Explain training as repeated exposures and recovery without a predictive curve.",
  "transfer": "Why is fatigue today not the same as improvement tomorrow?",
  "status": "existing",
  "lessons": [
   "adaptation"
  ]
 },
 {
  "id": "athle.concept.training-science.strength-and-skill",
  "subcategory": "training-science",
  "title": "Strength and skill",
  "objective": "Distinguish force capacity from learning a specific lift.",
  "transfer": "What else besides muscle size can change performance?",
  "status": "worked",
  "lessons": [
   "ts-specificity",
   "qualities"
  ]
 },
 {
  "id": "athle.concept.training-science.effort-and-reps-in-reserve",
  "subcategory": "training-science",
  "title": "Effort and reps in reserve",
  "objective": "Explain the existing non-failure product rule and honest uncertainty in effort estimates.",
  "transfer": "Why can stopping before failure still be a purposeful session?",
  "status": "partial",
  "lessons": [
   "ts-sets-reps"
  ]
 },
 {
  "id": "athle.concept.training-science.progression-is-conditional",
  "subcategory": "training-science",
  "title": "Progression is conditional",
  "objective": "Explain that adding load follows competence, recovery and context.",
  "transfer": "What would make holding a load a good decision?",
  "status": "partial",
  "lessons": [
   "adaptation",
   "ts-more-less"
  ]
 },
 {
  "id": "athle.concept.training-science.power-is-fast-force",
  "subcategory": "training-science",
  "title": "Power is fast force",
  "objective": "Distinguish moving forcefully from becoming exhausted.",
  "transfer": "Why might long rests support a power goal?",
  "status": "worked",
  "lessons": [
   "ts-power"
  ]
 },
 {
  "id": "athle.concept.training-science.jumping-and-landing",
  "subcategory": "training-science",
  "title": "Jumping and landing",
  "objective": "Teach that preparation and landing competence matter alongside jump output.",
  "transfer": "Why should a video not prescribe unlimited jumps?",
  "status": "existing",
  "lessons": [
   "landing"
  ]
 },
 {
  "id": "athle.concept.training-science.acceleration",
  "subcategory": "training-science",
  "title": "Acceleration",
  "objective": "Distinguish early speed development from maximum velocity.",
  "transfer": "Does a stronger squat replace practicing acceleration?",
  "status": "existing",
  "lessons": [
   "ts-acceleration"
  ]
 },
 {
  "id": "athle.concept.training-science.maximum-velocity",
  "subcategory": "training-science",
  "title": "Maximum velocity",
  "objective": "Explain a different task demand from starting quickly.",
  "transfer": "What makes a crowded gym unsuitable for a sprint demonstration?",
  "status": "existing",
  "lessons": [
   "ts-acceleration"
  ]
 },
 {
  "id": "athle.concept.training-science.deceleration-and-direction",
  "subcategory": "training-science",
  "title": "Deceleration and direction",
  "objective": "Separate braking, planned direction change and reactive agility.",
  "transfer": "What extra demand appears when the direction is unknown?",
  "status": "existing",
  "lessons": [
   "am-deceleration"
  ]
 },
 {
  "id": "athle.concept.training-science.aerobic-capacity",
  "subcategory": "training-science",
  "title": "Aerobic capacity",
  "objective": "Explain sustained energy delivery and recovery between efforts.",
  "transfer": "Why is conditioning more than running until exhausted?",
  "status": "existing",
  "lessons": [
   "ts-conditioning"
  ]
 },
 {
  "id": "athle.concept.training-science.repeated-high-intensity",
  "subcategory": "training-science",
  "title": "Repeated high intensity",
  "objective": "Discuss repeated efforts in a sport context without adding redundant fatigue.",
  "transfer": "What might practice already provide?",
  "status": "existing",
  "lessons": [
   "ts-conditioning"
  ]
 },
 {
  "id": "athle.concept.training-science.intervals-and-easy-work",
  "subcategory": "training-science",
  "title": "Intervals and easy work",
  "objective": "Compare purposes without declaring one method universally best.",
  "transfer": "What question should come before choosing intensity?",
  "status": "existing",
  "lessons": [
   "ts-conditioning"
  ]
 },
 {
  "id": "athle.concept.training-science.practice-already-counts",
  "subcategory": "training-science",
  "title": "Practice already counts",
  "objective": "Link sport exposure to the sport-first planning principle.",
  "transfer": "Why should a hard practice affect later gym choices?",
  "status": "worked",
  "lessons": [
   "tr-practice-counts"
  ]
 },
 {
  "id": "athle.concept.training-science.taper-and-competition",
  "subcategory": "training-science",
  "title": "Taper and competition",
  "objective": "Explain reducing fatigue while maintaining preparation.",
  "transfer": "Why can less gym volume before a tournament be intentional?",
  "status": "partial",
  "lessons": [
   "ts-in-season"
  ]
 },
 {
  "id": "athle.concept.training-science.variation-and-consistency",
  "subcategory": "training-science",
  "title": "Variation and consistency",
  "objective": "Distinguish useful repetition from random novelty.",
  "transfer": "What can you learn if every exercise changes every day?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.training-science.injury-prevention-evidence",
  "subcategory": "training-science",
  "title": "Injury prevention evidence",
  "objective": "Explain relative effects and uncertainty without personal risk scores.",
  "transfer": "Does a protective program guarantee no injuries?",
  "status": "existing",
  "lessons": [
   "tr-prevention-programs"
  ]
 },
 {
  "id": "athle.concept.training-science.testing-and-measurement-noise",
  "subcategory": "training-science",
  "title": "Testing and measurement noise",
  "objective": "Compare repeated tests under similar conditions.",
  "transfer": "Would one better result establish a lasting change?",
  "status": "partial",
  "lessons": [
   "what-matters"
  ]
 },
 {
  "id": "athle.concept.training-science.why-this-plan-today",
  "subcategory": "training-science",
  "title": "Why this plan today",
  "objective": "Read existing reason codes and connect them to context.",
  "transfer": "How can a good exercise be the wrong choice today?",
  "status": "partial",
  "lessons": [
   "tr-practice-counts",
   "check-ins"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.muscles-work-together",
  "subcategory": "injury-anatomy",
  "title": "Muscles work together",
  "objective": "Explain coordinated movement rather than isolated muscle ownership.",
  "transfer": "Why does a squat not belong to only one muscle?",
  "status": "existing",
  "lessons": [
   "am-muscles"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.bones-joints-and-tendons",
  "subcategory": "injury-anatomy",
  "title": "Bones joints and tendons",
  "objective": "Differentiate structures without diagnosing pain location.",
  "transfer": "Can pointing to a painful area identify the injured tissue?",
  "status": "existing",
  "lessons": [
   "body-basics",
   "am-joints"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.planes-and-directions",
  "subcategory": "injury-anatomy",
  "title": "Planes and directions",
  "objective": "Use simple movement examples to explain spatial language.",
  "transfer": "How would you describe a rotation without technical jargon?",
  "status": "partial",
  "lessons": [
   "am-patterns"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.squat-pattern",
  "subcategory": "injury-anatomy",
  "title": "Squat pattern",
  "objective": "Recognize the task and individual variation without one universal shape.",
  "transfer": "What equipment or body differences may change appearance?",
  "status": "existing",
  "lessons": [
   "am-squat-hinge"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.hinge-pattern",
  "subcategory": "injury-anatomy",
  "title": "Hinge pattern",
  "objective": "Distinguish hip movement from a rigid visual checklist.",
  "transfer": "What instruction would you ask a coach to demonstrate?",
  "status": "existing",
  "lessons": [
   "am-hinge"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.push-and-pull",
  "subcategory": "injury-anatomy",
  "title": "Push and pull",
  "objective": "Explain complementary upper-body patterns.",
  "transfer": "Why does the app pair patterns rather than chase one favorite movement?",
  "status": "existing",
  "lessons": [
   "am-push-pull"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.single-leg-tasks",
  "subcategory": "injury-anatomy",
  "title": "Single-leg tasks",
  "objective": "Discuss balance and force demands without labeling asymmetry as pathology.",
  "transfer": "Does a small difference automatically require correction?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.injury-anatomy.trunk-roles",
  "subcategory": "injury-anatomy",
  "title": "Trunk roles",
  "objective": "Explain resisting and producing movement with context.",
  "transfer": "Why are anti-rotation tasks still training the trunk?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.injury-anatomy.mobility-and-flexibility",
  "subcategory": "injury-anatomy",
  "title": "Mobility and flexibility",
  "objective": "Distinguish available range from control through that range.",
  "transfer": "Does more range always improve a particular sport task?",
  "status": "worked",
  "lessons": [
   "am-mobility-stability"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.stretching-claims",
  "subcategory": "injury-anatomy",
  "title": "Stretching claims",
  "objective": "Separate range-of-motion outcomes from soreness or injury claims.",
  "transfer": "What outcome did the stretching study actually measure?",
  "status": "worked",
  "lessons": [
   "am-mobility-stability"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.balance-and-coordination",
  "subcategory": "injury-anatomy",
  "title": "Balance and coordination",
  "objective": "Treat balance as task-dependent rather than a single trait.",
  "transfer": "Would standing still on one leg fully represent game balance?",
  "status": "existing",
  "lessons": [
   "am-coordination"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.growth-and-changing-movement",
  "subcategory": "injury-anatomy",
  "title": "Growth and changing movement",
  "objective": "Normalize developmental variation without predicting maturation.",
  "transfer": "When could a coach adapt instruction during rapid change?",
  "status": "existing",
  "lessons": [
   "tr-growth-spurts"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.technique-feedback",
  "subcategory": "injury-anatomy",
  "title": "Technique feedback",
  "objective": "Use one clear observation and safe supervised practice.",
  "transfer": "Which cue can be tested without guessing a diagnosis?",
  "status": "existing",
  "lessons": [
   "feedback",
   "technique-load"
  ]
 },
 {
  "id": "athle.concept.injury-anatomy.pain-is-a-separate-signal",
  "subcategory": "injury-anatomy",
  "title": "Pain is a separate signal",
  "objective": "Teach the existing safety route rather than a pain tolerance challenge.",
  "transfer": "What should happen before trying to push through pain?",
  "status": "existing",
  "lessons": [
   "pain"
  ]
 },
 {
  "id": "athle.concept.tactics.what-your-sport-asks",
  "subcategory": "tactics",
  "title": "What your sport asks",
  "objective": "Connect rules and actions to physical and perceptual demands.",
  "transfer": "Which demand comes from your position rather than the sport label alone?",
  "status": "partial",
  "lessons": [
   "game-plan"
  ]
 },
 {
  "id": "athle.concept.tactics.scan-before-the-action",
  "subcategory": "tactics",
  "title": "Scan before the action",
  "objective": "Practice noticing relevant cues in a static scene.",
  "transfer": "What would you want to know before receiving the ball?",
  "status": "existing",
  "lessons": [
   "reading"
  ]
 },
 {
  "id": "athle.concept.tactics.options-and-tradeoffs",
  "subcategory": "tactics",
  "title": "Options and tradeoffs",
  "objective": "Compare several plausible actions rather than one magic answer.",
  "transfer": "Which option fits the current space and teammate support?",
  "status": "existing",
  "lessons": [
   "positioning"
  ]
 },
 {
  "id": "athle.concept.tactics.anticipation-is-not-guessing",
  "subcategory": "tactics",
  "title": "Anticipation is not guessing",
  "objective": "Use contextual cues and acknowledge uncertainty.",
  "transfer": "What observation would change your first prediction?",
  "status": "partial",
  "lessons": [
   "iq-anticipation",
   "reading"
  ]
 },
 {
  "id": "athle.concept.tactics.position-and-role",
  "subcategory": "tactics",
  "title": "Position and role",
  "objective": "Separate team instructions from general sport principles.",
  "transfer": "Why can the right choice differ across positions?",
  "status": "existing",
  "lessons": [
   "positioning"
  ]
 },
 {
  "id": "athle.concept.tactics.attack-and-defend",
  "subcategory": "tactics",
  "title": "Attack and defend",
  "objective": "Compare how a changed objective alters useful information.",
  "transfer": "What becomes important immediately after possession changes?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.tactics.pacing-decisions",
  "subcategory": "tactics",
  "title": "Pacing decisions",
  "objective": "Apply context to endurance and repeated efforts without universal splits.",
  "transfer": "What information matters before choosing an early pace?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.tactics.opponent-patterns",
  "subcategory": "tactics",
  "title": "Opponent patterns",
  "objective": "Observe repeated behavior without overfitting one event.",
  "transfer": "How many examples would make you less uncertain?",
  "status": "partial",
  "lessons": [
   "game-plan"
  ]
 },
 {
  "id": "athle.concept.tactics.video-without-hindsight",
  "subcategory": "tactics",
  "title": "Video without hindsight",
  "objective": "Pause before the outcome and explain a decision.",
  "transfer": "Would you judge the same choice differently if it failed?",
  "status": "worked",
  "lessons": [
   "iq-decide-first"
  ]
 },
 {
  "id": "athle.concept.tactics.practice-transfer",
  "subcategory": "tactics",
  "title": "Practice transfer",
  "objective": "Compare a drill with the real perception-action demands.",
  "transfer": "What cue is missing from a cone drill?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.tactics.rules-and-fair-play",
  "subcategory": "tactics",
  "title": "Rules and fair play",
  "objective": "Use current official sport sources and safe conduct.",
  "transfer": "Where would you verify a disputed rule?",
  "status": "brief",
  "lessons": []
 },
 {
  "id": "athle.concept.tactics.a-sport-specific-review",
  "subcategory": "tactics",
  "title": "A sport-specific review",
  "objective": "Link to the existing guide and choose one practice question.",
  "transfer": "What should your coach help you test in the real environment?",
  "status": "partial",
  "lessons": [
   "game-plan"
  ]
 }
];
