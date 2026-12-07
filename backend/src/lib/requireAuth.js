import { SessionTokenError, verifySessionToken } from './sessionToken.js';

/**
 * Every route under §3's "sync" responsibility needs this. Reads
 * `Authorization: Bearer <token>`, verifies it against SESSION_SECRET, and
 * sets `req.athleteId` — never trusts an athlete id supplied in the request
 * body, since that would let one athlete read or write another's data by
 * simply changing an id in the payload.
 */
export function requireAuth({ sessionSecret, allowDashboard = false }) {
  return (req, res, next) => {
    const header = req.get('authorization') ?? '';
    const match = /^Bearer (.+)$/.exec(header);
    if (!match) {
      res.status(401).json({ error: 'missing_authorization' });
      return;
    }
    try {
      const { athleteId, scope } = verifySessionToken(match[1], { secret: sessionSecret });
      // A coach-dashboard sign-in (approved by QR on the phone) opens the team routes, never sync, state or the account.
      if (scope === 'dashboard' && !allowDashboard) {
        res.status(403).json({ error: 'dashboard_token' });
        return;
      }
      req.athleteId = athleteId;
      req.tokenScope = scope;
      next();
    } catch (err) {
      if (err instanceof SessionTokenError) {
        res.status(401).json({ error: err.code });
        return;
      }
      next(err);
    }
  };
}
