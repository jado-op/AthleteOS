/**
 * How much one account may keep on the server. Far above what any athlete
 * needs (a real account holds ~20 backup documents, one check-in a day, a few
 * workouts a day), low enough that a script with a stolen or own token can't
 * fill the disk. Reaching one answers 409 with the limit's name; nothing that
 * is already stored is touched.
 */
export const LIMITS = {
  stateKeys: 200, // backup documents (sports, campus, twin…)
  stateBytes: 20 * 1024 * 1024, // all backup documents together
  sessions: 20000, // ~10 a day for five years
  checkIns: 5000, // one a day for thirteen years
  teamsJoined: 30,
  healthNotesPerDay: 20,
  teamPostsPerDay: 50, // announcements, workouts sent, return-to-play steps — per team and day
  partnerSessionsOpen: 20, // training-together sessions started and not yet expired
};

export function overLimit(res, name) {
  res.status(409).json({ error: 'limit_reached', limit: name });
}
