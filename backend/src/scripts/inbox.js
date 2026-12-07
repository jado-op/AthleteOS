// Reports and support-page messages from the last N days (default 14), newest first:
//   docker exec student-athlete-api-1 node src/scripts/inbox.js [days]
// App Store guideline 1.2 expects reported content to be looked at within 24 hours.
import { disconnectPrisma, prisma } from '../lib/prisma.js';

const since = new Date(Date.now() - Number(process.argv[2] ?? 14) * 86_400_000);
const reports = await prisma.report.findMany({ where: { createdAt: { gte: since } }, orderBy: { createdAt: 'desc' } });
const messages = await prisma.supportMessage.findMany({ where: { createdAt: { gte: since } }, orderBy: { createdAt: 'desc' } });
// Text from strangers never reaches the terminal raw: control characters (escape sequences) are dropped.
const clean = (text) => String(text ?? '').replace(/[\x00-\x08\x0b-\x1f\x7f]/g, '');
console.log(`Reports (${reports.length})`);
for (const r of reports) console.log(`  ${r.createdAt.toISOString()}  ${clean(r.kind)} ${clean(r.target)}${r.reason ? ` — ${clean(r.reason)}` : ''}`);
console.log(`\nSupport messages (${messages.length})`);
for (const m of messages) console.log(`  ${m.createdAt.toISOString()}  ${m.email ? clean(m.email) : '(no email)'}\n    ${clean(m.message).replace(/\n/g, '\n    ')}`);
await disconnectPrisma();
