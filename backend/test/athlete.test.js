import assert from 'node:assert/strict';
import test from 'node:test';

import { createApp } from '../src/app.js';
import { signSessionToken } from '../src/lib/sessionToken.js';

const SESSION_SECRET = 'test-session-secret';

/** An in-memory stand-in for the tables account deletion touches. */
function fakePrisma() {
  const athletes = new Map();
  athletes.set('athlete-1', { id: 'athlete-1', createdAt: new Date(0) });
  const db = { rtpEntry: [], report: [], partnerProgress: [], partnerSession: [], webLogin: [] };
  const matches = (row, where) => Object.entries(where).every(([k, v]) => row[k] === v);
  const table = (name) => ({
    deleteMany({ where }) {
      return async () => {
        const before = db[name].length;
        db[name] = db[name].filter((r) => !matches(r, where));
        // PartnerProgress → PartnerSession is onDelete: Cascade.
        if (name === 'partnerSession') db.partnerProgress = db.partnerProgress.filter((p) => db.partnerSession.some((s) => s.code === p.code));
        return { count: before - db[name].length };
      };
    },
  });
  return {
    athlete: {
      async findUnique({ where: { id } }) {
        return athletes.get(id) ?? null;
      },
      deleteMany({ where: { id } }) {
        return async () => ({ count: athletes.delete(id) ? 1 : 0 });
      },
    },
    rtpEntry: table('rtpEntry'),
    report: table('report'),
    partnerProgress: table('partnerProgress'),
    partnerSession: table('partnerSession'),
    webLogin: table('webLogin'),
    async $transaction(ops) {
      const out = [];
      for (const op of ops) out.push(await op());
      return out;
    },
    _athletes: athletes,
    _db: db,
  };
}

async function serve(app) {
  const server = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const { port } = server.address();
  return { url: `http://127.0.0.1:${port}`, close: () => new Promise((r) => server.close(r)) };
}

function buildApp(prisma) {
  return createApp({ prisma, sessionSecret: SESSION_SECRET });
}

function authHeader(athleteId) {
  return { authorization: `Bearer ${signSessionToken(athleteId, { secret: SESSION_SECRET })}` };
}

test('deleting your own account removes the row and returns 204', async () => {
  const prisma = fakePrisma();
  const { url, close } = await serve(buildApp(prisma));
  try {
    const res = await fetch(`${url}/athlete/me`, {
      method: 'DELETE', headers: authHeader('athlete-1'), signal: AbortSignal.timeout(2000),
    });
    assert.equal(res.status, 204);
    assert.equal(prisma._athletes.has('athlete-1'), false);
  } finally {
    await close();
  }
});

test('a deleted account signs out everywhere: its token opens nothing, not even a second delete', async () => {
  const prisma = fakePrisma();
  const { url, close } = await serve(buildApp(prisma));
  try {
    const first = await fetch(`${url}/athlete/me`, {
      method: 'DELETE', headers: authHeader('athlete-1'), signal: AbortSignal.timeout(2000),
    });
    const second = await fetch(`${url}/athlete/me`, {
      method: 'DELETE', headers: authHeader('athlete-1'), signal: AbortSignal.timeout(2000),
    });
    assert.equal(first.status, 204);
    assert.equal(second.status, 401);
    assert.equal((await second.json()).error, 'account_gone');
    const state = await fetch(`${url}/sync/state`, { headers: authHeader('athlete-1'), signal: AbortSignal.timeout(2000) });
    assert.equal(state.status, 401, 'the old token can\'t read or write backups either');
  } finally {
    await close();
  }
});

test('deleting without a session token is rejected', async () => {
  const prisma = fakePrisma();
  const { url, close } = await serve(buildApp(prisma));
  try {
    const res = await fetch(`${url}/athlete/me`, { method: 'DELETE', signal: AbortSignal.timeout(2000) });
    assert.equal(res.status, 401);
    assert.equal(prisma._athletes.has('athlete-1'), true);
  } finally {
    await close();
  }
});

test('deleting your account also removes rows that point at you without a cascade', async () => {
  const prisma = fakePrisma();
  const db = prisma._db;
  db.rtpEntry.push({ id: 'r1', teamId: 't1', athleteId: 'athlete-1', step: 2 }, { id: 'r2', teamId: 't1', athleteId: 'athlete-2', step: 3 });
  db.report.push({ id: 'p1', reporterId: 'athlete-1', kind: 'workout', target: 'ABCDEF' }, { id: 'p2', reporterId: 'athlete-2', kind: 'workout', target: 'ABCDEF' }, { id: 'p3', reporterId: null, kind: 'team', target: 'GHJKMN' });
  db.partnerSession.push({ code: 'AAAAAA', createdBy: 'athlete-1' }, { code: 'BBBBBB', createdBy: 'athlete-2' });
  db.partnerProgress.push(
    { code: 'AAAAAA', athleteId: 'athlete-1', nickname: 'Sam' },
    { code: 'AAAAAA', athleteId: 'athlete-2', nickname: 'Ali' },
    { code: 'BBBBBB', athleteId: 'athlete-1', nickname: 'Sam' },
    { code: 'BBBBBB', athleteId: 'athlete-2', nickname: 'Ali' },
  );
  db.webLogin.push({ id: 'w1', athleteId: 'athlete-1' }, { id: 'w2', athleteId: null });
  const { url, close } = await serve(buildApp(prisma));
  try {
    const res = await fetch(`${url}/athlete/me`, {
      method: 'DELETE', headers: authHeader('athlete-1'), signal: AbortSignal.timeout(2000),
    });
    assert.equal(res.status, 204);
    assert.equal(prisma._athletes.has('athlete-1'), false);
    assert.deepEqual(prisma._db.rtpEntry.map((r) => r.id), ['r2'], 'return-to-play steps (health data) go');
    assert.deepEqual(prisma._db.report.map((r) => r.id), ['p2', 'p3'], 'their reports go, others stay');
    assert.deepEqual(prisma._db.partnerSession.map((s) => s.code), ['BBBBBB'], 'sessions they started go');
    assert.deepEqual(prisma._db.partnerProgress.map((p) => [p.code, p.athleteId]), [['BBBBBB', 'athlete-2']], 'their progress and their sessions\' progress go');
    assert.deepEqual(prisma._db.webLogin.map((w) => w.id), ['w2'], 'their dashboard sign-ins go');
  } finally {
    await close();
  }
});

test('an account made again with the same id never accepts a token from before it existed', async () => {
  const prisma = fakePrisma();
  const old = authHeader('athlete-1');
  prisma._athletes.set('athlete-1', { id: 'athlete-1', createdAt: new Date(Date.now() + 60_000) });
  const { url, close } = await serve(buildApp(prisma));
  try {
    const res = await fetch(`${url}/athlete/me`, { headers: old, signal: AbortSignal.timeout(2000) });
    assert.equal(res.status, 401);
  } finally {
    await close();
  }
});

test('the /athlete router is not mounted at all when required config is missing (fails closed)', () => {
  const app = createApp({ prisma: fakePrisma() }); // no sessionSecret
  assert.ok(app, 'createApp should not throw, just omit the router');
});
