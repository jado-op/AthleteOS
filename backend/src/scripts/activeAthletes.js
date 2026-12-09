/**
 * Launch roadmap (owner, 2026-12-09): "an athlete who completes at least one meaningful training
 * or learning action in the previous seven days", measured within the existing privacy rules —
 * no new tracking. Counts only what the app already syncs for its own features:
 *   - a workout session (Session.startedAt),
 *   - a morning check-in (CheckIn.date),
 *   - Campus progress backed up (SyncedState "settings.campus" updatedAt; a finished lesson writes it).
 * Prints numbers only (never ids, names or any row contents). Operator-only, inside the API container:
 *
 *   docker compose exec api node src/scripts/activeAthletes.js [weeks]
 *
 * Limits, said plainly: under-16 athletes in the EU/EEA/CH without a parent's yes send nothing up,
 * so they are never counted; Health workouts and told workouts stay on the phone; Campus progress
 * keeps only its latest write, so learning counts only for the current week (older weeks are
 * training and check-ins only).
 */
import { disconnectPrisma, prisma } from '../lib/prisma.js';

const weeks = Math.max(1, Math.min(52, Number(process.argv[2] ?? 8) || 8));
const DAY = 86_400_000;

async function activeIn(from, to, withLearning) {
  const ids = new Set();
  const sessions = await prisma.session.findMany({
    where: { startedAt: { gte: from, lt: to } }, select: { athleteId: true }, distinct: ['athleteId'],
  });
  sessions.forEach((r) => ids.add(r.athleteId));
  const checkIns = await prisma.checkIn.findMany({
    where: { date: { gte: from, lt: to } }, select: { athleteId: true }, distinct: ['athleteId'],
  });
  checkIns.forEach((r) => ids.add(r.athleteId));
  let learning = 0;
  if (withLearning) {
    const states = await prisma.syncedState.findMany({
      where: { key: 'settings.campus', updatedAt: { gte: from, lt: to } }, select: { athleteId: true },
    });
    learning = states.length;
    states.forEach((r) => ids.add(r.athleteId));
  }
  return { total: ids.size, training: sessions.length, checkIns: checkIns.length, learning };
}

try {
  const now = new Date();
  console.log('Active athletes (a session, a check-in or Campus progress in the 7 days):');
  for (let w = 0; w < weeks; w += 1) {
    const to = new Date(now.getTime() - w * 7 * DAY);
    const from = new Date(to.getTime() - 7 * DAY);
    const r = await activeIn(from, to, w === 0);
    const label = `${from.toISOString().slice(0, 10)} → ${to.toISOString().slice(0, 10)}`;
    const learning = w === 0 ? ` · Campus ${r.learning}` : '';
    console.log(`${label}  ${String(r.total).padStart(5)}   (training ${r.training} · check-ins ${r.checkIns}${learning})`);
  }
} catch (err) {
  console.error(err.message);
  process.exitCode = 1;
} finally {
  await disconnectPrisma();
}
