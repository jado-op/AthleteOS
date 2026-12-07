import { test } from 'node:test';
import assert from 'node:assert/strict';

import { requireAuth } from '../src/lib/requireAuth.js';
import { signSessionToken } from '../src/lib/sessionToken.js';

const SECRET = 'test-secret-for-require-auth-0123456789';

function run(middleware, token, method = 'GET') {
  return new Promise((resolve) => {
    const req = { method, get: (h) => (h.toLowerCase() === 'authorization' ? `Bearer ${token}` : undefined) };
    const res = {
      statusCode: 200,
      status(code) { this.statusCode = code; return this; },
      json(body) { resolve({ status: this.statusCode, body, req }); },
    };
    middleware(req, res, () => resolve({ status: 'next', req }));
  });
}

test('a coach-dashboard token opens only the routes that allow it', async () => {
  const dashboard = signSessionToken('coach-1', { secret: SECRET, scope: 'dashboard' });
  const refused = await run(requireAuth({ sessionSecret: SECRET }), dashboard);
  assert.equal(refused.status, 403);
  assert.equal(refused.body.error, 'dashboard_token');

  const allowed = await run(requireAuth({ sessionSecret: SECRET, allowDashboard: true }), dashboard);
  assert.equal(allowed.status, 'next');
  assert.equal(allowed.req.athleteId, 'coach-1');
  assert.equal(allowed.req.tokenScope, 'dashboard');
});

test('an app token is not limited', async () => {
  const app = signSessionToken('athlete-1', { secret: SECRET });
  const result = await run(requireAuth({ sessionSecret: SECRET }), app);
  assert.equal(result.status, 'next');
  assert.equal(result.req.tokenScope, null);
});
