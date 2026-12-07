import { SessionTokenError, verifySessionToken } from './sessionToken.js';

/**
 * Every route under §3's "sync" responsibility needs this. Reads
 * `Authorization: Bearer <token>`, verifies it against SESSION_SECRET, and
 * sets `req.athleteId` — never trusts an athlete id supplied in the request
 * body, since that would let one athlete read or write another's data by
 * simply changing an id in the payload.
 *
 * With `prisma` the token must also belong to an account that still exists
 * and was made before the token: deleting the account ends every sign-in at
 * once, and an account later made with the same id (a guest keeps their id at
 * sign-up) never inherits an old token. A live account is remembered briefly
 * so this costs one lookup a minute per athlete, not one per request.
 */
const LIVE_FOR_MS = 60 * 1000;
const MAX_REMEMBERED = 10000;
const live = new Map(); // athleteId -> { createdAtS, until }

/** Called right after an account is deleted, so not even the minute's memory lets a request through. */
export function forgetAccount(athleteId) {
  live.delete(athleteId);
}

async function accountCreatedAt(prisma, athleteId, nowMs) {
  const hit = live.get(athleteId);
  if (hit && hit.until > nowMs) return hit.createdAtS;
  const athlete = await prisma.athlete.findUnique({ where: { id: athleteId }, select: { createdAt: true } });
  if (!athlete) {
    live.delete(athleteId);
    return null;
  }
  const createdAtS = Math.floor(new Date(athlete.createdAt).getTime() / 1000);
  if (live.size >= MAX_REMEMBERED) live.clear();
  live.set(athleteId, { createdAtS, until: nowMs + LIVE_FOR_MS });
  return createdAtS;
}

/** Whether a verified token still belongs to a live account made before it was issued. */
export async function accountIsLive(prisma, athleteId, issuedAt, nowMs = Date.now()) {
  const createdAtS = await accountCreatedAt(prisma, athleteId, nowMs);
  return createdAtS !== null && !(typeof issuedAt === 'number' && issuedAt < createdAtS - 5);
}

export function requireAuth({ sessionSecret, prisma, allowDashboard = false, now = () => Date.now() }) {
  return async (req, res, next) => {
    const header = req.get('authorization') ?? '';
    const match = /^Bearer (.+)$/.exec(header);
    if (!match) {
      res.status(401).json({ error: 'missing_authorization' });
      return;
    }
    try {
      const { athleteId, scope, issuedAt } = verifySessionToken(match[1], { secret: sessionSecret });
      // A coach-dashboard sign-in (approved by QR on the phone) opens the team routes, never sync, state or the account.
      if (scope === 'dashboard' && !allowDashboard) {
        res.status(403).json({ error: 'dashboard_token' });
        return;
      }
      if (prisma) {
        if (!(await accountIsLive(prisma, athleteId, issuedAt, now()))) {
          res.status(401).json({ error: 'account_gone' });
          return;
        }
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
