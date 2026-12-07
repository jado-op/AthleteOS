import express from 'express';

import { forgetAccount, requireAuth } from '../lib/requireAuth.js';

/**
 * §20/§4: "Account deletion must never sit behind the paywall" and must be
 * real, not cosmetic. A single authenticated delete of the athlete's own
 * row — every child table (CheckIn, Session, SyncedState, …) is `onDelete: Cascade` in schema.prisma;
 * the few tables that hold the athlete's id without a relation (RtpEntry,
 * Report, PartnerProgress, PartnerSession, WebLogin) are cleared in the same
 * transaction, so nothing is left behind.
 */
export function athleteRouter({ prisma, sessionSecret, appleRevoker = null }) {
  const router = express.Router();
  router.use(requireAuth({ sessionSecret, prisma, allowDashboard: true }));
  // The coach dashboard may read who is signed in (GET /athlete/me), nothing else here (never delete or change the account).
  router.use((req, res, next) => {
    if (req.tokenScope === 'dashboard' && req.method !== 'GET') {
      res.status(403).json({ error: 'dashboard_token' });
      return;
    }
    next();
  });

  // §18: the app pulls its entitlement from here — the server is the
  // authority; the client never reports or writes its own proUntil.
  router.get('/me', async (req, res) => {
    const athlete = await prisma.athlete.findUnique({ where: { id: req.athleteId } });
    if (!athlete) {
      res.status(404).json({ error: 'not_found' });
      return;
    }
    res.json({
      athlete: {
        id: athlete.id,
        proUntil: athlete.proUntil ? athlete.proUntil.toISOString() : null,
        isPro: Boolean(athlete.proUntil && athlete.proUntil > new Date()),
      },
    });
  });

  router.delete('/me', async (req, res) => {
    // Revoke the Sign in with Apple grant first (App Store 5.1.1(v)), while
    // the refresh token still exists; a failure is logged, never blocks deletion.
    if (appleRevoker) {
      const athlete = await prisma.athlete.findUnique({ where: { id: req.athleteId } });
      if (athlete?.appleRefreshToken) {
        try {
          const ok = await appleRevoker.revoke(athlete.appleRefreshToken);
          if (!ok) console.error('[siwa] revoke was refused');
        } catch (err) {
          console.error('[siwa] revoke failed', err?.message ?? '');
        }
      }
    }
    // Rows that point at the athlete without a cascading relation go in the
    // same transaction: return-to-play steps (health data, only tied to the
    // team), their reports, training-together sessions/progress and web
    // dashboard sign-ins. The athlete row last; deleteMany, so a retried
    // request is not an error —
    // the athlete is deleted either way, which is all this endpoint promises.
    const id = req.athleteId;
    await prisma.$transaction([
      prisma.rtpEntry.deleteMany({ where: { athleteId: id } }),
      prisma.report.deleteMany({ where: { reporterId: id } }),
      prisma.partnerProgress.deleteMany({ where: { athleteId: id } }),
      prisma.partnerSession.deleteMany({ where: { createdBy: id } }),
      prisma.webLogin.deleteMany({ where: { athleteId: id } }),
      prisma.athlete.deleteMany({ where: { id } }),
    ]);
    // Every sign-in of this account ends now, on every device and the coach dashboard.
    forgetAccount(id);
    res.status(204).end();
  });

  return router;
}
