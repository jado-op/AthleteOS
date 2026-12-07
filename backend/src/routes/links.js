import fs from 'node:fs';
import path from 'node:path';

import express from 'express';

import { CODE } from '../lib/codes.js';
import { shell } from '../lib/webPage.js';

function escape(value) {
  return String(value ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
}

/** "3 sets of 8 reps", as the app says it (DoseFormatter.text). */
export function doseText(dose = {}) {
  const side = dose.perSide ? ' each side' : '';
  const sets = dose.sets === 1 ? '1 set' : `${dose.sets} sets`;
  const duration = (s) => (s < 60 ? `${s} seconds` : (s % 60 === 0 ? `${s / 60} min` : `${Math.floor(s / 60)} min ${s % 60} s`));
  switch (dose.kind) {
    case 'reps': return `${sets} of ${dose.reps ?? 0} reps${side}`;
    case 'time': return `${sets} of ${duration(dose.seconds ?? 0)}${side}`;
    case 'distance': return `${dose.sets === 1 ? '1 time' : `${dose.sets} times`} ${Math.round(dose.metres ?? 0)} m`;
    case 'contacts': return `${sets} of ${dose.contacts ?? 0} jumps`;
    default: return sets;
  }
}

/** Exercise names from the content packs (slug → name), read once. */
function nameLookup(packsDir) {
  let names = null;
  return (slug) => {
    if (!names) {
      names = new Map();
      try {
        for (const file of fs.readdirSync(packsDir ?? '')) {
          if (!file.endsWith('.json') || file === 'manifest.json') continue;
          const pack = JSON.parse(fs.readFileSync(path.join(packsDir, file), 'utf8'));
          for (const item of pack.items ?? []) names.set(item.slug, item.name);
        }
      } catch {
        // No packs (tests, a fresh checkout): names fall back to the slug.
      }
    }
    return names.get(slug) ?? slug.split('-').map((w, i) => (i === 0 ? w[0].toUpperCase() + w.slice(1) : w)).join(' ');
  };
}

/**
 * Every code is also a link. These are the public pieces behind that:
 *
 *   GET /.well-known/apple-app-site-association
 *       Apple's list of the app's links, so https://api.lejacob.dev/fitness/
 *       team|workout|c/<code> opens the app when it's installed.
 *       Apache serves it at the domain root (deploy/apache/aasa-location.conf).
 *   GET /codes/:code          → { kind: team|workout, name }
 *   GET /team|workout|c/:code
 *       The page a link opens when the app isn't installed (or the link was
 *       typed into Safari): the code, "Open in ATHLE" and the App Store.
 */
export function linksRouter({
  prisma,
  packsDir = process.env.PACKS_DIR,
  // <TeamID>.<bundle id>, from the server's environment only (the Team ID never sits in this public repo).
  appIDs = (process.env.APPLE_APP_IDS ?? '').split(',').map((s) => s.trim()).filter(Boolean),
  appStoreId = process.env.APP_STORE_ID ?? '6814844837',
}) {
  const router = express.Router();
  const nameOf = nameLookup(packsDir);

  const aasa = {
    applinks: {
      details: [{
        appIDs,
        // /athle since 2026-12-07; /athleteos (2026-12-03) and /fitness stay for links and QR codes made before.
        components: ['athle', 'athleteos', 'fitness'].flatMap((base) => ['team', 'workout', 'c', 'login']
          .map((kind) => ({ '/': `/${base}/${kind}/*`, comment: kind === 'login' ? 'coach dashboard sign-in' : `${kind} codes` }))),
      }],
    },
  };
  const sendAASA = (_req, res) => {
    res.set('Cache-Control', 'public, max-age=3600');
    res.type('application/json').send(JSON.stringify(aasa));
  };
  router.get('/.well-known/apple-app-site-association', sendAASA);
  router.get('/apple-app-site-association', sendAASA);

  async function lookUp(code) {
    if (!CODE.test(code)) return null;
    const workout = await prisma.sharedWorkout.findUnique({ where: { code } });
    if (workout) return { kind: 'workout', name: workout.title, workout };
    const team = await prisma.team.findUnique({ where: { code } });
    if (team) return { kind: 'team', name: team.name };
    return null;
  }

  router.get('/codes/:code', async (req, res) => {
    const found = await lookUp(String(req.params.code).toUpperCase());
    if (!found) {
      res.status(404).json({ error: 'not_found' });
      return;
    }
    res.json({ kind: found.kind, name: found.name });
  });

  for (const kind of ['team', 'workout', 'c']) {
    router.get(`/${kind}/:code`, async (req, res) => {
      res.set('Cache-Control', 'no-store');
      res.set('X-Robots-Tag', 'noindex, nofollow');
      const code = String(req.params.code).toUpperCase();
      const found = await lookUp(code);
      if (!found || (kind !== 'c' && found.kind !== kind)) {
        res.status(404).type('html').send(page({
          title: 'Code not found',
          body: '<section><p>No team or workout has this code. Check it with whoever sent it — codes are 6 letters and numbers.</p></section>',
          appStoreId,
        }));
        return;
      }
      const appLink = `aos://${found.kind}/${code}`;
      const heading = {
        team: `Join the team “${escape(found.name)}”`,
        workout: `Workout: “${escape(found.name)}”`,
      }[found.kind];
      const how = {
        team: 'In the app: Me → My team → enter the code.',
        workout: 'In the app: Workout → My workouts → Add with a code.',
      }[found.kind];
      const exercises = found.kind === 'workout'
        ? `<section><h2>${found.workout.items.length} exercises</h2><ol>${found.workout.items
          .map((item) => `<li><b>${escape(nameOf(item.itemSlug))}</b> — ${escape(doseText(item.dose))}</li>`).join('')}</ol></section>`
        : '';
      res.type('html').send(page({
        title: heading,
        appStoreId,
        appArgument: `https://api.lejacob.dev/athle/${found.kind}/${code}`,
        body: `<section class="code"><div class="big">${code}</div>
<a class="button" href="${appLink}">Open in ATHLE</a>
<p>${how}</p></section>
${exercises}
<section><p>Don't have ATHLE yet? <a href="https://apps.apple.com/app/id${escape(appStoreId)}">Get it on the App Store</a>, then open this link again or enter the code.</p></section>`,
      }));
    });
  }

  return router;
}

function page({ title, body, appStoreId, appArgument }) {
  const banner = appStoreId
    ? `<meta name="apple-itunes-app" content="app-id=${escape(appStoreId)}${appArgument ? `, app-argument=${escape(appArgument)}` : ''}">`
    : '';
  return shell({ title, body, head: `<meta name="robots" content="noindex, nofollow">\n${banner}` });
}
