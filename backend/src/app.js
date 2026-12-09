import fs from 'node:fs';

import express from 'express';

import { createAppleKeyStore } from './lib/appleIdentity.js';
import { createAppStoreVerifier } from './lib/appStoreJws.js';
import { installAsyncRejectionForwarding } from './lib/asyncRejection.js';
import { athleteRouter } from './routes/athlete.js';
import { authRouter } from './routes/auth.js';
import { billingRouter } from './routes/billing.js';
import { communityRouter } from './routes/community.js';
import { consentRouter } from './routes/consent.js';
import { legalRouter } from './routes/legal.js';
import { linksRouter } from './routes/links.js';
import { parentRouter } from './routes/parent.js';
import { knowledgeRouter } from './routes/knowledge.js';
import { partnerRouter } from './routes/partner.js';
import { stateRouter } from './routes/state.js';
import { syncRouter } from './routes/sync.js';
import { teamsRouter } from './routes/teams.js';
import { workoutsRouter } from './routes/workouts.js';
import { webLoginRouter } from './routes/weblogin.js';
import { createAppleRevoker } from './lib/appleRevoke.js';
import { createApns } from './lib/apns.js';
import { createNotifier } from './lib/notifier.js';
import { pushRouter } from './routes/push.js';
import { campusRouter } from './routes/campus.js';
import { rateLimit } from './lib/rateLimit.js';

// §19: this must run before any route is registered. Installing it here, at
// module scope and above every import that registers routes, is deliberate.
installAsyncRejectionForwarding();

export function createApp({
  prisma,
  appleBundleId = process.env.APPLE_BUNDLE_ID,
  sessionSecret = process.env.SESSION_SECRET,
  appleKeyStore = createAppleKeyStore(),
  packsDir = process.env.PACKS_DIR,
  // The signed Campus pack (routes/campus.js): built pack + its private key, both optional.
  campusDir = process.env.CAMPUS_DIR,
  campusKeyPath = process.env.CAMPUS_SIGNING_KEY_PATH ?? '/run/secrets/siwa/campus-signing.pem',
  appStoreVerifier = createAppStoreVerifier(),
  appleRevoker = createAppleRevoker(),
  webDir = process.env.WEB_DIR ?? new URL('../web', import.meta.url).pathname,
  apns = createApns(),
  notifier = prisma ? createNotifier({ prisma, apns }) : null,
} = {}) {
  const app = express();

  app.disable('x-powered-by');
  app.set('trust proxy', 1);
  app.use(express.json({ limit: '1mb' }));
  // Every response: no MIME sniffing, never framed (the consent and parent pages can't be clickjacked), no referrer.
  app.use((_req, res, next) => {
    res.set('X-Content-Type-Options', 'nosniff');
    res.set('X-Frame-Options', 'DENY');
    res.set('Referrer-Policy', 'no-referrer');
    next();
  });

  // Flood control per client (CF-Connecting-IP): a generous ceiling for
  // everything, tighter ones where a request guesses a code or signs in.
  app.use(rateLimit({ name: 'all', max: 600 }));
  const guess = rateLimit({ name: 'codes', max: 30 });
  app.get(['/codes/:code', '/team/:code', '/workout/:code', '/c/:code', '/workouts/shared/:code'], guess);
  app.post(['/teams/join', '/teams/join-staff', '/partner/:code/join'], guess);
  app.use('/auth', rateLimit({ name: 'auth', max: 20 }));
  // Asking a parent needs no account, so it is held to a few an hour.
  app.post('/consent/requests', rateLimit({ name: 'consent', max: 5, windowMs: 3_600_000 }));
  app.post(['/consent/:token/approve', '/consent/:token/decline'], guess);

  // Liveness: no database. Answers "is the process up" for the container check.
  app.get('/health', (_req, res) => {
    res.json({ ok: true, service: 'student-athlete', version: process.env.APP_VERSION ?? 'dev' });
  });

  // The bare API address: a browser goes to the website, anything else gets
  // a short pointer instead of a 404.
  app.get('/', (req, res) => {
    if (req.accepts(['json', 'html']) === 'html') {
      res.redirect(302, 'https://athle.lejacob.dev/');
      return;
    }
    res.json({ service: 'ATHLE API', website: 'https://athle.lejacob.dev/', health: 'health' });
  });

  // Readiness: touches the database, so a redeploy against an unmigrated or
  // unreachable database fails the check instead of serving errors.
  app.get('/ready', async (_req, res) => {
    if (!prisma) {
      res.status(503).json({ ok: false, error: 'no_database' });
      return;
    }
    await prisma.$queryRaw`SELECT 1`;
    res.json({ ok: true });
  });

  app.use(legalRouter());

  if (prisma && appleBundleId && sessionSecret) {
    app.use('/auth', authRouter({ prisma, keyStore: appleKeyStore, appleBundleId, sessionSecret, appleRevoker }));
  }

  // §18: the only writer of proUntil. Mounted at the spec's path and at the
  // shorter one configured in App Store Connect.
  if (prisma) {
    const billing = billingRouter({ prisma, verifier: appStoreVerifier, bundleId: appleBundleId });
    app.use('/billing/appstore/notify', billing);
    app.use('/appstore/notifications', billing);
  }

  if (prisma && sessionSecret) {
    app.use('/sync', syncRouter({ prisma, sessionSecret }));
    app.use('/sync', stateRouter({ prisma, sessionSecret }));
    app.use('/athlete', athleteRouter({ prisma, sessionSecret, appleRevoker }));
    app.use('/teams', teamsRouter({ prisma, sessionSecret, notifier }));
    app.use('/push', pushRouter({ prisma, sessionSecret }));
    app.use('/workouts', workoutsRouter({ prisma, sessionSecret }));
    app.use(communityRouter({ prisma, sessionSecret }));
    app.use(parentRouter({ prisma, sessionSecret }));
    app.use(knowledgeRouter({ prisma }));
    app.use('/partner', partnerRouter({ prisma, sessionSecret }));
    app.use(webLoginRouter({ prisma, sessionSecret }));
  }

  // Codes as links: Apple's app-links file, the code lookup, and the pages a
  // link opens when the app isn't installed. Public; no sign-in.
  if (prisma) {
    app.use(linksRouter({ prisma, packsDir }));
    // Parent consent (GDPR Art. 8): public, no sign-in.
    app.use(consentRouter({ prisma }));
  }

  // §3: "content packs, per-sport bundles, versioned and served over HTTPS
  // with an ETag" — express.static's conditional-GET support (ETag,
  // If-None-Match, 304) is exactly this, so there is no hand-rolled caching
  // logic here. packsDir is built by content/scripts/build.mjs; when it does
  // not exist (a dev environment that has never run `npm run build` in
  // content/) this route simply 404s every request rather than crashing the
  // whole app, since packs are one of four responsibilities, not a
  // precondition for the other three to work.
  app.use(campusRouter({ campusDir, keyPath: campusKeyPath }));
  if (packsDir && fs.existsSync(packsDir)) {
    app.use('/packs', express.static(packsDir, { etag: true, index: false }));
  }

  // The coach dashboard (a static page; it calls this API with a session
  // from the QR sign-in). /dashboard → /dashboard/ so relative paths work.
  if (webDir && fs.existsSync(webDir)) {
    app.get('/dashboard', (req, res, next) => (req.path.endsWith('/') ? next() : res.redirect(301, 'dashboard/')));
    app.use('/dashboard', express.static(`${webDir}/dashboard`, {
      etag: true,
      setHeaders: (res) => {
        res.set('Cache-Control', 'no-cache');
        res.set('X-Frame-Options', 'DENY');
        res.set('Referrer-Policy', 'no-referrer');
        res.set('Content-Security-Policy', "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; font-src 'self'; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'");
      },
    }));
  }

  app.use((_req, res) => {
    res.status(404).json({ error: 'not_found' });
  });

  // Error middleware is last and takes four arguments. The message is never
  // echoed to the client: a stack or a Prisma error can quote row contents, and
  // this database holds minors' wellness data (§20).
  app.use((err, _req, res, _next) => {
    const status = Number.isInteger(err?.status) ? err.status : 500;
    if (status >= 500) {
      console.error('[error]', err?.code ?? err?.name ?? 'unknown', err?.message ?? '');
    }
    res.status(status).json({ error: err?.publicCode ?? 'internal' });
  });

  return app;
}
