import crypto from 'node:crypto';

import express from 'express';

import { page } from './parent.js';

const TOKEN = /^[A-Za-z0-9_-]{32,64}$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const EMAIL = /^[^\s@<>"']+@[^\s@<>"']+\.[a-z]{2,}$/i;
const DAY_MS = 86_400_000;
export const CONSENT_DAYS = 14;

function escape(value) {
  return String(value ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
}

export const hashSecret = (secret) => crypto.createHash('sha256').update(String(secret)).digest('hex');

/** pending | approved | declined | expired — what the app and the page see. */
export function consentStatus(row, now = new Date()) {
  if (row.status === 'pending' && row.expiresAt <= now) return 'expired';
  return row.status;
}

/** A first name only, short, no markup: it goes into an email. */
function cleanName(value) {
  if (typeof value !== 'string') return null;
  const name = value.trim().split(/\s+/)[0] ?? '';
  return /^[\p{L}\p{M}][\p{L}\p{M}'’-]{0,39}$/u.test(name) ? name : null;
}

/**
 * Parental consent for athletes under 16 in the EU/EEA (GDPR Art. 8). Until
 * a parent agrees, the app works on the phone only and sends nothing
 * personal here; asking needs no account.
 *
 *   POST /consent/requests          { parentEmail, athleteFirstName? } → { id, pollSecret }
 *   GET  /consent/requests/:id?secret=…   → { status }  (the app polls on foreground)
 *   GET  /consent/:token            the parent's page: what is stored, Approve / Decline
 *   POST /consent/:token/approve    (form) idempotent
 *   POST /consent/:token/decline    (form) idempotent; also withdraws an earlier yes
 *
 * The email goes out with the parent emails (src/lib/parentMail.js, host cron).
 * At sign-in the app sends { consent: { id, secret } } and the request is
 * linked to the account (src/routes/auth.js, linkConsent).
 */
export function consentRouter({ prisma, now = () => new Date() }) {
  const router = express.Router();
  const form = express.urlencoded({ extended: false, limit: '2kb' });

  router.post('/consent/requests', async (req, res) => {
    const parentEmail = typeof req.body?.parentEmail === 'string' ? req.body.parentEmail.trim().toLowerCase() : '';
    if (!EMAIL.test(parentEmail) || parentEmail.length > 200) {
      res.status(400).json({ error: 'invalid_email' });
      return;
    }
    const pollSecret = crypto.randomBytes(24).toString('base64url');
    const at = now();
    const row = await prisma.consentRequest.create({
      data: {
        parentEmail,
        athleteFirstName: cleanName(req.body?.athleteFirstName),
        token: crypto.randomBytes(24).toString('base64url'),
        pollSecretHash: hashSecret(pollSecret),
        status: 'pending',
        expiresAt: new Date(at.getTime() + CONSENT_DAYS * DAY_MS),
      },
    });
    res.status(201).json({ id: row.id, pollSecret, expiresAt: row.expiresAt });
  });

  router.get('/consent/requests/:id', async (req, res) => {
    res.set('Cache-Control', 'no-store');
    const { id } = req.params;
    const secret = typeof req.query.secret === 'string' ? req.query.secret : '';
    const row = UUID.test(id) && secret ? await prisma.consentRequest.findUnique({ where: { id } }) : null;
    if (!row || !timingSafeEqualHex(row.pollSecretHash, hashSecret(secret))) {
      res.status(404).json({ error: 'not_found' });
      return;
    }
    res.json({ status: consentStatus(row, now()), decidedAt: row.decidedAt ?? null });
  });

  const notFound = (res) => res.status(404).type('html').send(page('Link not found',
    '<section><p>This link is not valid any more. If your athlete still wants to back up their training, they can ask again in the app.</p></section>'));

  async function find(token) {
    return TOKEN.test(token) ? prisma.consentRequest.findUnique({ where: { token } }) : null;
  }

  router.get('/consent/:token', async (req, res) => {
    res.set('Cache-Control', 'no-store');
    res.set('X-Robots-Tag', 'noindex, nofollow');
    res.set('Referrer-Policy', 'no-referrer');
    const row = await find(req.params.token);
    if (!row) {
      notFound(res);
      return;
    }
    res.type('html').send(renderConsentPage(row, consentStatus(row, now())));
  });

  for (const decision of ['approve', 'decline']) {
    router.post(`/consent/:token/${decision}`, form, async (req, res) => {
      res.set('Cache-Control', 'no-store');
      const row = await find(req.params.token);
      if (!row) {
        notFound(res);
        return;
      }
      const status = consentStatus(row, now());
      const target = decision === 'approve' ? 'approved' : 'declined';
      // A yes only while the request is open; a no any time (it withdraws a yes).
      const allowed = decision === 'decline' ? status !== 'declined' : status === 'pending';
      let current = row;
      if (allowed) {
        current = await prisma.consentRequest.update({
          where: { token: row.token },
          data: { status: target, decidedAt: now() },
        });
      }
      res.type('html').send(renderConsentPage(current, consentStatus(current, now())));
    });
  }

  return router;
}

function timingSafeEqualHex(a, b) {
  const left = Buffer.from(String(a), 'utf8');
  const right = Buffer.from(String(b), 'utf8');
  return left.length === right.length && crypto.timingSafeEqual(left, right);
}

/** What AthleteOS keeps on the server, and what stays on the phone. Shared by the email and the page. */
export const CONSENT_FACTS = {
  server: [
    'An account from Sign in with Apple: an anonymous ID and the date of birth. No name, email or phone number.',
    'An encrypted backup of their training, check-ins and settings, so it survives a new phone. Private notes and reflections are encrypted on the phone with a key we never have.',
    'Team sharing only if they join a coach\'s team: their nickname, whether they checked in, a readiness word and how much they trained. Never anything they wrote.',
  ],
  phone: 'Apple Health data, location and anything they write stay on the phone. No ads, no tracking, nothing sold.',
};

export function consentEmail(row, link) {
  const who = row.athleteFirstName ? row.athleteFirstName : 'Your child';
  return {
    subject: `${who} asks to back up their training in AthleteOS`,
    text: [
      'Hi,',
      '',
      `${who} uses AthleteOS, a training app for young athletes, and gave this address to ask for your permission.`,
      'Because they are under 16 and live in the EU, the app keeps everything on their phone until a parent agrees (GDPR Art. 8).',
      '',
      'With your permission, AthleteOS stores on its server:',
      ...CONSENT_FACTS.server.map((line) => `- ${line}`),
      '',
      CONSENT_FACTS.phone,
      '',
      `Read more and decide: ${link}`,
      '',
      `The link works for ${CONSENT_DAYS} days. If you say no, or do nothing, the app keeps working on the phone only.`,
      'You can withdraw your permission later on the same page. If you don\'t know what this is, ignore this email.',
    ].join('\n'),
  };
}

function renderConsentPage(row, status) {
  const who = row.athleteFirstName ? escape(row.athleteFirstName) : 'Your child';
  const facts = `<section><h2>What is stored on our server</h2><ul>${CONSENT_FACTS.server.map((l) => `<li>${escape(l)}</li>`).join('')}</ul>
<p>${escape(CONSENT_FACTS.phone)}</p>
<p>They can delete the account and everything on the server at any time in the app (Me → Delete account). <a href="../privacy">Privacy policy</a></p></section>`;
  const button = (action, label, dark) => `<form method="post" action="${escape(row.token)}/${action}" style="margin:12px 0 0">
<button type="submit" style="width:100%;font:inherit;font-weight:700;padding:14px;border-radius:999px;border:${dark ? '0' : '1px solid #999'};background:${dark ? '#111' : 'transparent'};color:${dark ? '#fff' : 'inherit'}">${label}</button></form>`;
  let decide;
  if (status === 'pending') {
    decide = `<section><p>${who} is under 16 and lives in the EU, so AthleteOS works on their phone only until a parent agrees. Do you agree to the backup and the features above?</p>
${button('approve', 'Yes, I agree', true)}${button('decline', 'No', false)}</section>`;
  } else if (status === 'approved') {
    decide = `<section><p>Thank you — you agreed. ${who}'s app can now back up and join a team. Changed your mind? You can withdraw here; the app goes back to the phone only.</p>
${button('decline', 'Withdraw my permission', false)}</section>`;
  } else if (status === 'declined') {
    decide = `<section><p>You said no. AthleteOS keeps working on ${who === 'Your child' ? 'your child\'s' : `${who}'s`} phone only, and nothing is sent to our server.</p></section>`;
  } else {
    decide = '<section><p>This request has expired. Your athlete can ask again in the app.</p></section>';
  }
  return page('Parent permission', `${decide}${facts}`);
}
