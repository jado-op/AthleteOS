// Parent emails, run by the host's cron (backend/deploy/parent-emails.sh):
//   docker exec student-athlete-api-1 node src/scripts/parentEmails.js due
//     → one JSON message per line (to, subject, text, html)
//   docker exec student-athlete-api-1 node src/scripts/parentEmails.js sent <kind> <athleteId>
//     (kind consent: the consent request's id)
// The host sends with its own sendmail (DKIM-signed), then marks it sent.
import { dueParentEmails, markParentEmailSent, sweepConsentRequests } from '../lib/parentMail.js';
import { disconnectPrisma, prisma } from '../lib/prisma.js';

const [command, kind, athleteId] = process.argv.slice(2);
if (command === 'due') {
  await sweepConsentRequests(prisma);
  for (const message of await dueParentEmails(prisma)) console.log(JSON.stringify(message));
} else if (command === 'sent' && ['confirm', 'weekly', 'consent'].includes(kind) && athleteId) {
  await markParentEmailSent(prisma, kind, athleteId);
} else {
  console.error('usage: parentEmails.js due | sent <confirm|weekly|consent> <athleteId|requestId>');
  process.exitCode = 2;
}
await disconnectPrisma();
