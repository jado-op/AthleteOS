import assert from 'node:assert/strict';
import test from 'node:test';

import { createApp } from '../src/app.js';
import { PRIVACY_BODY } from '../src/routes/legal.js';

test('privacy, terms and support redirect to the website, keeping a query', async () => {
  const app = createApp({});
  const server = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const { port } = server.address();
  try {
    for (const page of ['privacy', 'terms', 'support']) {
      const res = await fetch(`http://127.0.0.1:${port}/${page}`, { redirect: 'manual' });
      assert.equal(res.status, 301, page);
      assert.equal(res.headers.get('location'), `https://athle.lejacob.dev/${page}/`);
    }
    const q = await fetch(`http://127.0.0.1:${port}/support?topic=delete`, { redirect: 'manual' });
    assert.equal(q.headers.get('location'), 'https://athle.lejacob.dev/support/?topic=delete');
  } finally {
    await new Promise((r) => server.close(r));
  }
});

test('the privacy policy states account deletion and no third parties', () => {
  assert.ok(PRIVACY_BODY.includes('Delete account'));
  assert.ok(PRIVACY_BODY.includes('never shared with third parties'));
});

test('the bare API address sends a browser to the website and answers JSON otherwise', async () => {
  const app = createApp({});
  const server = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const { port } = server.address();
  try {
    const page = await fetch(`http://127.0.0.1:${port}/`, { redirect: 'manual', headers: { accept: 'text/html,application/xhtml+xml,*/*;q=0.8' } });
    assert.equal(page.status, 302);
    assert.equal(page.headers.get('location'), 'https://athle.lejacob.dev/');
    const api = await fetch(`http://127.0.0.1:${port}/`, { headers: { accept: 'application/json' } });
    assert.equal(api.status, 200);
    assert.equal((await api.json()).service, 'ATHLE API');
  } finally {
    await new Promise((r) => server.close(r));
  }
});
