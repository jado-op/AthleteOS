/**
 * The Campus validator. The content build refuses to write the app's Campus pack
 * while it reports a problem, and `npm test` runs it too.
 *
 * Beyond structure it checks the evidence itself: every number in an evidence block
 * must come from the claims it cites, every empirical chart row must equal its
 * claim digit for digit, intervals must contain their point, ratios stay positive,
 * an unknown count is null with a reason (never 0), made-up data says so, and
 * lessons on nutrition, supplements, substances, pain or emergencies stay
 * unpublished until an outside domain review has really happened.
 */
import { CLAIMS, SOURCES, VISUALS } from './all.js';
import { CONCEPTS } from './curriculum.js';
import { HIGH_STAKES_TAGS, SECTIONS, SUBCATEGORIES } from './taxonomy.js';

export const MISSING_REASONS = ['not_extracted', 'not_reported', 'not_applicable', 'approximate_only'];
export const REVIEW_STATES = ['draft', 'source_checked', 'editorial_checked', 'domain_reviewed', 'release_approved'];
export const EDITORIAL = ['supported', 'context_limited', 'contested', 'insufficient', 'withdrawn'];
export const PUBLISH = ['published', 'held_domain_review', 'draft'];
export const FORBIDDEN_INTERPRETATIONS = ['no_percentage_conversion', 'no_youth_dose', 'no_personal_prediction', 'no_causal_language',
  'no_head_to_head_ranking', 'no_prevalence'];
const BLOCK_TYPES = ['opening', 'explanation', 'evidence', 'example', 'visual', 'scenario', 'retrieval', 'reflection', 'safety', 'closing'];
const ROUTES = ['checkin', 'support', 'emergency'];
const VERDICTS = ['best', 'reasonable', 'more_info', 'unsafe'];
const CHART_TYPES = ['interval', 'guidance', 'counts', 'series', 'iconArray', 'flow', 'columns', 'circles', 'cards', 'pitch'];
const ID = /^[a-z0-9]+(-[a-z0-9]+)*$/;

/** Never in Campus text (specification §2.4, §3.4, house style). */
export const BANNED = [
  [/no excuses/i, 'shaming phrase'],
  [/future you will hate|wasting (your )?talent|everyone else is working/i, 'shaming phrase'],
  [/10,?000[- ]hours?/i, '10,000-hour rule'],
  [/dopamine/i, 'dopamine claims'],
  [/unlock your potential|unused potential|only use \d+ ?%/i, 'potential myths'],
  [/\b\d+(\.\d+)?\s*(mg|mcg|µg|g\/kg|mg\/kg|IU)\b/i, 'a dose'],
  [/\b(take|use) \d/i, 'a dose'],
  [/!/, 'exclamation mark'],
  [/TodayEngine|SessionPlanner|SessionBuilder|reason code|HealthKit/i, 'implementation words'],
];

/** Nutrition reflections never ask what or how much someone ate, or about their weight. */
const NUTRITION_INPUT = /what did you eat|how much (did )?you eat|your weight|weigh yourself|calorie|portion|food log|track(ing)? (your )?food/i;

const isInt = (n) => Number.isInteger(n);
const num = (n) => typeof n === 'number' && Number.isFinite(n);

/** Numbers as written in text: "15,907" → 15907, "25.5" stays, "0.336", "−1.002" → 1.002 (sign dropped for matching). */
export function numbersIn(text) {
  return (String(text).match(/\d[\d,]*(\.\d+)?/g) ?? []).map((s) => Number(s.replace(/,/g, ''))).filter((n) => Number.isFinite(n));
}

function textsOf(block) {
  const out = [];
  for (const key of ['text', 'heading', 'simple', 'prompt', 'reveal', 'misconception']) if (block[key]) out.push(block[key]);
  for (const n of block.nodes ?? []) {
    out.push(n.prompt);
    // A wrong option is allowed to say the wrong thing; its explanation isn't.
    for (const c of n.choices) {
      if (c.verdict === 'best' || c.verdict === 'reasonable') out.push(c.text);
      out.push(c.why);
    }
  }
  return out;
}

export function validateSources(sources = SOURCES) {
  const problems = [];
  const seen = new Set();
  for (const s of sources) {
    const at = `source ${s.id}`;
    if (!/^E\d{3}$/.test(s.id)) problems.push(`${at}: id must look like E001`);
    if (seen.has(s.id)) problems.push(`${at}: duplicate id`);
    seen.add(s.id);
    if (!isInt(s.revision) || s.revision < 1) problems.push(`${at}: revision`);
    if (!/^https:\/\//.test(s.url ?? '')) problems.push(`${at}: needs an https url`);
    for (const key of ['title', 'design', 'population', 'finding', 'limitation', 'kind']) if (!s[key]) problems.push(`${at}: missing ${key}`);
    if (s.year !== null && !isInt(s.year)) problems.push(`${at}: year must be a whole year or null`);
    if (!REVIEW_STATES.includes(s.reviewState)) problems.push(`${at}: reviewState ${s.reviewState}`);
    if (s.reviewState === 'domain_reviewed') problems.push(`${at}: nobody has domain-reviewed the register yet`);
    for (const field of ['participantCount', 'studyCount']) {
      const value = s[field], reason = s[`${field}Missing`];
      if (value === null) {
        if (!MISSING_REASONS.includes(reason)) problems.push(`${at}: ${field} is null without a reason`);
      } else {
        if (!isInt(value) || value <= 0) problems.push(`${at}: ${field} must be a positive whole number (unknown = null, never 0)`);
        if (reason !== null) problems.push(`${at}: ${field} has a value and a missing reason`);
      }
    }
  }
  return problems;
}

function validateInterval(at, interval, value) {
  const problems = [];
  if (!['confidence', 'credible'].includes(interval.type)) problems.push(`${at}: interval type must be confidence or credible`);
  if (!(interval.level > 0 && interval.level < 1)) problems.push(`${at}: interval level`);
  if (!(num(interval.lower) && num(interval.upper) && interval.lower <= value && value <= interval.upper)) {
    problems.push(`${at}: interval must contain its point (lower ≤ value ≤ upper)`);
  }
  return problems;
}

function validateSample(at, sample, source) {
  const problems = [];
  if (!sample) return problems;
  for (const key of ['totalParticipants', 'outcomeParticipants']) {
    if (!(key in sample)) continue;
    const value = sample[key];
    if (value === null) {
      if (!MISSING_REASONS.includes(sample[`${key}Missing`])) problems.push(`${at}: ${key} is null without a reason`);
    } else if (!isInt(value) || value <= 0) {
      problems.push(`${at}: ${key} must be a positive whole number`);
    }
  }
  if (num(sample.totalParticipants) && num(sample.outcomeParticipants) && sample.outcomeParticipants > sample.totalParticipants) {
    problems.push(`${at}: outcome participants can't exceed the total`);
  }
  if (source && num(sample.totalParticipants) && num(source.participantCount) && sample.totalParticipants !== source.participantCount) {
    problems.push(`${at}: total participants ${sample.totalParticipants} differ from ${source.id}'s ${source.participantCount}`);
  }
  return problems;
}

export function validateClaims(claims = CLAIMS, sources = SOURCES) {
  const problems = [];
  const sourceByID = new Map(sources.map((s) => [s.id, s]));
  const byID = new Map();
  for (const c of claims) {
    const at = `claim ${c.id}`;
    if (!/^athle\.claim\.[a-z0-9]+(-[a-z0-9]+)*$/.test(c.id)) problems.push(`${at}: id must be athle.claim.<slug>`);
    if (byID.has(c.id)) problems.push(`${at}: duplicate id`);
    byID.set(c.id, c);
    if (!c.sourceIDs?.length || c.sourceIDs.some((id) => !sourceByID.has(id))) problems.push(`${at}: unknown or missing source`);
    if (!['empirical', 'guidance'].includes(c.evidenceClass)) problems.push(`${at}: evidenceClass`);
    if (!EDITORIAL.includes(c.editorialStatus)) problems.push(`${at}: editorialStatus`);
    if (!REVIEW_STATES.includes(c.reviewState)) problems.push(`${at}: reviewState`);
    if (!c.statement || !c.population || !c.limitations?.length) problems.push(`${at}: needs a statement, population and limitations`);
    for (const f of c.forbiddenInterpretations ?? []) if (!FORBIDDEN_INTERPRETATIONS.includes(f)) problems.push(`${at}: unknown forbidden interpretation ${f}`);
    const e = c.effect;
    if (e) {
      switch (e.type) {
        case 'standardized':
          if (!['g', 'd', 'smd', 'es'].includes(e.metric)) problems.push(`${at}: metric`);
          // falls through
        case 'meanDifference':
          if (e.type === 'meanDifference' && !e.units) problems.push(`${at}: a mean difference needs units`);
          if (!num(e.value)) problems.push(`${at}: value`);
          if (e.nullValue !== 0) problems.push(`${at}: the no-difference line is 0`);
          if (e.interval) problems.push(...validateInterval(at, e.interval, e.value));
          else if (!MISSING_REASONS.includes(e.intervalMissing)) problems.push(`${at}: no interval and no reason`);
          break;
        case 'ratio':
          if (!['risk', 'odds', 'rate'].includes(e.kind)) problems.push(`${at}: ratio kind`);
          if (!(e.value > 0)) problems.push(`${at}: a ratio must be positive`);
          if (e.nullValue !== 1) problems.push(`${at}: the no-difference line for a ratio is 1`);
          if (!e.interval) problems.push(`${at}: ratio needs an interval`);
          else {
            problems.push(...validateInterval(at, e.interval, e.value));
            if (!(e.interval.lower > 0)) problems.push(`${at}: a ratio interval must stay positive`);
          }
          break;
        case 'guidance':
          if (!num(e.lower) || (e.upper !== null && !(num(e.upper) && e.upper > e.lower)) || !e.units || !e.ages) {
            problems.push(`${at}: guidance needs lower, upper (or null), units and ages`);
          }
          if (c.evidenceClass !== 'guidance') problems.push(`${at}: a guidance range must be guidance, not empirical`);
          break;
        case 'count':
          if (!isInt(e.numerator) || !isInt(e.denominator) || e.numerator < 0 || e.numerator > e.denominator || !e.denominatorScope) {
            problems.push(`${at}: a count needs 0 ≤ numerator ≤ denominator and the denominator's scope`);
          }
          break;
        default:
          problems.push(`${at}: unknown effect type ${e.type}`);
      }
    }
    if (c.chartable) {
      if (!e) problems.push(`${at}: chartable without an effect`);
      if (e && ['standardized', 'meanDifference', 'ratio'].includes(e.type) && !e.interval) problems.push(`${at}: chartable without an interval`);
      if (!c.sourceLocator) problems.push(`${at}: chartable without a source locator`);
    }
    problems.push(...validateSample(at, c.sample, sourceByID.get(c.sourceIDs?.[0])));
  }
  for (const c of claims) {
    if (!c.sensitivityOf) continue;
    const original = byID.get(c.sensitivityOf);
    if (!original) problems.push(`claim ${c.id}: sensitivityOf points nowhere`);
    else if (original.sourceIDs.join() !== c.sourceIDs.join()) problems.push(`claim ${c.id}: a sensitivity analysis must share its source`);
    if (!c.sensitivityMethod) problems.push(`claim ${c.id}: name the sensitivity method`);
  }
  return problems;
}

function close(a, b) { return Math.abs(a - b) < 1e-9; }

export function validateVisuals(visuals = VISUALS, claims = CLAIMS) {
  const problems = [];
  const claimByID = new Map(claims.map((c) => [c.id, c]));
  const seen = new Set();
  for (const v of visuals) {
    const at = `visual ${v.id}`;
    if (!/^athle\.visual\.[a-z0-9]+(-[a-z0-9]+)*$/.test(v.id)) problems.push(`${at}: id must be athle.visual.<slug>`);
    if (seen.has(v.id)) problems.push(`${at}: duplicate id`);
    seen.add(v.id);
    if (!CHART_TYPES.includes(v.chartType)) problems.push(`${at}: chartType ${v.chartType}`);
    for (const key of ['title', 'caption', 'altText']) if (!v[key]) problems.push(`${at}: missing ${key}`);
    const cited = (v.claimIDs ?? []).map((id) => claimByID.get(id));
    if (cited.some((c) => !c)) problems.push(`${at}: unknown claim`);
    switch (v.evidenceClass) {
      case 'empirical':
      case 'guidance': {
        if (!cited.length) { problems.push(`${at}: an ${v.evidenceClass} visual needs claims`); break; }
        if (!v.populationLabel || !v.limitationLabel) problems.push(`${at}: needs who was studied and the main limitation`);
        for (const c of cited) {
          if (!c?.chartable) problems.push(`${at}: claim ${c?.id} isn't chartable`);
          for (const s of c?.sourceIDs ?? []) if (!v.sourceIDs.includes(s)) problems.push(`${at}: lists claim ${c.id} but not its source ${s}`);
        }
        if (v.synthetic) problems.push(`${at}: real data can't be synthetic`);
        if (v.chartType === 'interval') {
          for (const panel of v.panels ?? []) {
            for (const row of panel.rows) {
              const c = claimByID.get(row.claimID);
              if (!c || !v.claimIDs.includes(row.claimID)) { problems.push(`${at}: row "${row.label}" has no listed claim`); continue; }
              const e = c.effect;
              if (!close(row.value, e.value) || !close(row.lower, e.interval.lower) || !close(row.upper, e.interval.upper)) {
                problems.push(`${at}: row "${row.label}" doesn't match ${c.id} digit for digit`);
              }
              if (row.intervalType !== e.interval.type) problems.push(`${at}: row "${row.label}" calls a ${e.interval.type} interval ${row.intervalType}`);
              if (panel.nullValue !== e.nullValue) problems.push(`${at}: panel "${panel.label}" null line must be ${e.nullValue}`);
              if (e.type === 'ratio' && panel.scale !== 'log') problems.push(`${at}: ratios use a log scale`);
              if (e.type === 'meanDifference' && panel.units !== e.units) problems.push(`${at}: panel units must be ${e.units}`);
            }
            const units = new Set(panel.rows.map((r) => claimByID.get(r.claimID)?.effect?.units ?? null));
            if (units.size > 1) problems.push(`${at}: different units share a panel; use separate panels`);
          }
        } else if (v.chartType === 'guidance') {
          for (const row of v.rows) {
            const e = claimByID.get(row.claimID)?.effect;
            if (!e || e.type !== 'guidance' || row.lower !== e.lower || row.upper !== e.upper) problems.push(`${at}: row "${row.label}" doesn't match its guidance claim`);
          }
        } else if (v.chartType === 'counts') {
          for (const row of v.rows) {
            if (!row.claimID) {
              if (row.value !== v.denominator) problems.push(`${at}: an unclaimed row must be the denominator`);
              continue;
            }
            const e = claimByID.get(row.claimID)?.effect;
            if (!e || e.type !== 'count' || row.value !== e.numerator || v.denominator !== e.denominator || v.denominatorLabel !== e.denominatorScope) {
              problems.push(`${at}: row "${row.label}" doesn't match its count claim and denominator`);
            }
          }
        } else {
          problems.push(`${at}: ${v.chartType} can't show ${v.evidenceClass} data`);
        }
        break;
      }
      case 'illustrative':
        if (!v.synthetic) problems.push(`${at}: made-up data must be marked synthetic`);
        if (!/illustrative/i.test(v.caption)) problems.push(`${at}: the caption must say it is illustrative`);
        if (cited.length) problems.push(`${at}: illustrative data can't cite claims`);
        if (JSON.stringify(v).match(/health(kit)?[_ ]?(id|uuid|source)/i)) problems.push(`${at}: illustrative data can't carry a Health id`);
        break;
      case 'concept':
        if (cited.length) problems.push(`${at}: a concept diagram can't cite claims`);
        if (!/teaching (model|map)|planning example|reasoning framework|an example/i.test(v.caption)) problems.push(`${at}: the caption must say it is a teaching model or example`);
        if (numbersIn(JSON.stringify({ steps: v.steps, columns: v.columns, branches: v.branches })).length) problems.push(`${at}: a concept diagram has no numbers`);
        break;
      default:
        problems.push(`${at}: evidenceClass ${v.evidenceClass}`);
    }
  }
  return problems;
}

/** Every concept id a lesson may name, as `<subcategory>.<slug>`. */
function conceptKeys(concepts) {
  return new Set(concepts.map((c) => c.id.replace(/^athle\.concept\./, '')));
}

export function validateLessons(lessons, { claims = CLAIMS, visuals = VISUALS, concepts = CONCEPTS, knownLessonIDs = null } = {}) {
  const problems = [];
  const claimByID = new Map(claims.map((c) => [c.id, c]));
  const visualIDs = new Set(visuals.map((v) => v.id));
  const keys = conceptKeys(concepts);
  const seen = new Set();
  const allIDs = new Set([...(knownLessonIDs ?? []), ...lessons.map((l) => l.id)]);
  for (const l of lessons) {
    const at = `lesson ${l.id}`;
    if (!ID.test(l.id ?? '')) problems.push(`${at}: id must be lowercase-with-dashes`);
    if (seen.has(l.id)) problems.push(`${at}: duplicate id`);
    seen.add(l.id);
    if (!SUBCATEGORIES[l.subcategory]) problems.push(`${at}: unknown subcategory ${l.subcategory}`);
    if (!l.title) problems.push(`${at}: title`);
    if (!isInt(l.minutes) || l.minutes < 2 || l.minutes > 15) problems.push(`${at}: minutes 2–15`);
    if (!isInt(l.revision) || l.revision < 1) problems.push(`${at}: revision`);
    if (l.replaces !== undefined) {
      if (l.replaces !== l.id) problems.push(`${at}: a merge keeps the existing id (replaces must equal id)`);
      if (l.revision < 2) problems.push(`${at}: a merged lesson is at least revision 2`);
      if (!l.changeSummary) problems.push(`${at}: a merged lesson says what changed`);
      if (knownLessonIDs && !knownLessonIDs.has(l.id)) problems.push(`${at}: replaces a lesson that doesn't exist`);
    } else if (knownLessonIDs?.has(l.id)) {
      problems.push(`${at}: id already used by an existing lesson; merge it (replaces) or pick a new id`);
    }
    const publish = l.publish ?? 'published';
    if (!PUBLISH.includes(publish)) problems.push(`${at}: publish ${publish}`);
    const reviewState = l.reviewState ?? 'source_checked';
    if (!REVIEW_STATES.includes(reviewState)) problems.push(`${at}: reviewState`);
    const highStakes = (l.safetyTags ?? []).some((t) => HIGH_STAKES_TAGS.includes(t)) || ['nutrition', 'supplements', 'substances'].includes(l.subcategory);
    if (highStakes && publish === 'published' && reviewState !== 'domain_reviewed') {
      problems.push(`${at}: nutrition, supplement, substance, pain and emergency lessons stay unpublished until a domain review has happened`);
    }
    if (!(l.age?.minAge >= 13 && l.age?.minAge <= 18)) problems.push(`${at}: age.minAge 13–18`);
    if (!l.concepts?.length) problems.push(`${at}: names no curriculum concept`);
    for (const c of l.concepts ?? []) if (!keys.has(c)) problems.push(`${at}: unknown concept ${c}`);
    for (const r of l.related ?? []) if (!allIDs.has(r)) problems.push(`${at}: related lesson ${r} doesn't exist`);
    const blocks = l.blocks ?? [];
    if (blocks[0]?.type !== 'opening') problems.push(`${at}: starts with an opening`);
    if (blocks.at(-1)?.type !== 'closing') problems.push(`${at}: ends with a closing line`);
    // A finished lesson (published, or held only for review) has every part the
    // specification asks for; a `draft` may still be missing some.
    if (publish !== 'draft') {
      const has = (type) => blocks.some((b) => b.type === type);
      if (!has('explanation')) problems.push(`${at}: needs an explanation`);
      if (!has('retrieval')) problems.push(`${at}: needs a retrieval question`);
      if (!has('scenario')) problems.push(`${at}: needs a decision scenario with feedback`);
      else if (!blocks.some((b) => b.type === 'scenario' && b.nodes.some((n) => n.choices.some((c) => c.verdict === 'best')))) problems.push(`${at}: its scenario needs a best choice`);
      if (!has('reflection')) problems.push(`${at}: needs an optional reflection`);
      if (!has('visual') && !has('example')) problems.push(`${at}: needs a visual or a worked example`);
      if (l.evidenceNotApplicable) {
        if (typeof l.evidenceNotApplicable !== 'string' || l.evidenceNotApplicable.length < 20) problems.push(`${at}: evidenceNotApplicable says why`);
        if (has('evidence')) problems.push(`${at}: has evidence, so evidenceNotApplicable doesn't apply`);
      } else if (!has('evidence')) {
        problems.push(`${at}: needs at least one evidence block (or evidenceNotApplicable with a reason)`);
      }
    }
    if (blocks.filter((b) => b.type === 'reflection').length > 1) problems.push(`${at}: one reflection at most`);
    for (const [i, b] of blocks.entries()) {
      const bat = `${at} block ${i} (${b.type})`;
      if (!BLOCK_TYPES.includes(b.type)) { problems.push(`${bat}: unknown type`); continue; }
      for (const text of textsOf(b)) {
        for (const [re, what] of BANNED) if (re.test(text)) problems.push(`${bat}: ${what}: "${text.slice(0, 60)}"`);
      }
      switch (b.type) {
        case 'evidence': {
          const cited = b.claimIDs.map((id) => claimByID.get(id));
          if (!cited.length || cited.some((c) => !c)) { problems.push(`${bat}: cites an unknown claim`); break; }
          const expected = cited.some((c) => c.evidenceClass === 'empirical') ? 'empirical' : 'guidance';
          if (b.class !== expected) problems.push(`${bat}: class should be ${expected} for its claims`);
          // Every number in the text must come from a cited claim (or its source record).
          const allowed = new Set(numbersIn(JSON.stringify(cited)).map((n) => Math.abs(n)));
          for (const c of cited) for (const s of c.sourceIDs) {
            const src = SOURCES.find((x) => x.id === s);
            for (const n of numbersIn(JSON.stringify(src))) allowed.add(n);
          }
          for (const n of numbersIn(`${b.text} ${b.simple ?? ''}`)) {
            if (!allowed.has(n)) problems.push(`${bat}: the number ${n} isn't in the claims it cites`);
          }
          break;
        }
        case 'opening':
        case 'closing':
          if (numbersIn(b.text).length) problems.push(`${bat}: no numbers in our own writing`);
          break;
        case 'explanation':
          if (!['original_writing', 'product_rule'].includes(b.class)) problems.push(`${bat}: class`);
          if (b.class === 'original_writing' && numbersIn(b.text).length) problems.push(`${bat}: numbers belong in evidence or a labelled example`);
          break;
        case 'example':
          if (b.class !== 'illustrative') problems.push(`${bat}: examples are illustrative`);
          break;
        case 'visual':
          if (!visualIDs.has(b.visualID)) problems.push(`${bat}: unknown visual ${b.visualID}`);
          break;
        case 'scenario': {
          if (b.personalRoute !== null && !ROUTES.includes(b.personalRoute)) problems.push(`${bat}: personalRoute`);
          const ids = new Set(b.nodes.map((n) => n.id));
          if (ids.size !== b.nodes.length) problems.push(`${bat}: duplicate node ids`);
          for (const n of b.nodes) {
            if (n.choices.length < 2) problems.push(`${bat}: node ${n.id} needs two choices`);
            if (!n.choices.some((c) => c.verdict === 'best' || c.verdict === 'reasonable')) problems.push(`${bat}: node ${n.id} has no defensible choice`);
            for (const c of n.choices) {
              if (!VERDICTS.includes(c.verdict)) problems.push(`${bat}: verdict ${c.verdict}`);
              if (!c.why) problems.push(`${bat}: every choice explains why`);
            }
            if (n.next && !ids.has(n.next)) problems.push(`${bat}: node ${n.id} goes to a missing node`);
          }
          break;
        }
        case 'retrieval':
          if (!b.prompt || !b.reveal) problems.push(`${bat}: needs a prompt and the explanation to reveal`);
          break;
        case 'reflection':
          if (b.canSkip !== true) problems.push(`${bat}: reflections can always be skipped`);
          if (b.persistenceDefault !== 'not_saved') problems.push(`${bat}: nothing is saved unless the athlete chooses to`);
          if (!['personal', 'sensitive'].includes(b.sensitivity)) problems.push(`${bat}: sensitivity`);
          if ((l.subcategory === 'nutrition' || (l.safetyTags ?? []).includes('nutrition')) && NUTRITION_INPUT.test(b.prompt)) {
            problems.push(`${bat}: nutrition reflections never ask about food eaten, amounts or weight`);
          }
          break;
        case 'safety':
          if (!ROUTES.includes(b.route)) problems.push(`${bat}: a safety block needs a route (${ROUTES.join(', ')})`);
          break;
        default:
      }
    }
  }
  return problems;
}

export function validateCurriculum(concepts = CONCEPTS, lessonIDs = null) {
  const problems = [];
  const seen = new Set();
  const subs = new Set();
  for (const c of concepts) {
    const at = `concept ${c.id}`;
    if (seen.has(c.id)) problems.push(`${at}: duplicate id`);
    seen.add(c.id);
    if (!SUBCATEGORIES[c.subcategory]) problems.push(`${at}: unknown subcategory`);
    subs.add(c.subcategory);
    if (!c.objective || !c.transfer?.includes('?')) problems.push(`${at}: needs an objective and a transfer question`);
    if (!['existing', 'partial', 'worked', 'brief'].includes(c.status)) problems.push(`${at}: status`);
    if (c.status !== 'brief' && !c.lessons.length) problems.push(`${at}: ${c.status} needs the lessons that cover it`);
    if (lessonIDs) for (const id of c.lessons) if (!lessonIDs.has(id)) problems.push(`${at}: lesson ${id} doesn't exist`);
  }
  for (const s of Object.keys(SUBCATEGORIES)) if (!subs.has(s)) problems.push(`curriculum: nothing in ${s}`);
  const inSections = SECTIONS.flatMap((s) => s.subcategories);
  if (inSections.length !== 11 || new Set(inSections).size !== 11) problems.push('taxonomy: four sections must hold the eleven subcategories once each');
  return problems;
}
