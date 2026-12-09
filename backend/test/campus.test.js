import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';

import { createApp } from '../src/app.js';

function setup({ withKey }) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'campus-test-'));
  const pack = JSON.stringify({ schemaVersion: 1, contentVersion: '1.0.0', lessons: [] });
  fs.writeFileSync(path.join(dir, 'pack.json'), pack);
  fs.writeFileSync(path.join(dir, 'manifest.json'), JSON.stringify({ release: 3, schemaVersion: 1, contentVersion: '1.0.0', lessons: 0 }));
  const { privateKey, publicKey } = crypto.generateKeyPairSync('ed25519');
  const keyPath = path.join(dir, 'key.pem');
  if (withKey) fs.writeFileSync(keyPath, privateKey.export({ type: 'pkcs8', format: 'pem' }));
  return { dir, keyPath, publicKey, pack };
}

async function serve(app) {
  const server = await new Promise((resolve) => { const s = app.listen(0, '127.0.0.1', () => resolve(s)); });
  return { url: `http://127.0.0.1:${server.address().port}`, close: () => new Promise((r) => server.close(r)) };
}

test('the Campus manifest is signed and names the pack it serves', async () => {
  const { dir, keyPath, publicKey, pack } = setup({ withKey: true });
  const { url, close } = await serve(createApp({ campusDir: dir, campusKeyPath: keyPath }));
  try {
    const body = await (await fetch(`${url}/packs/campus/manifest.json`)).json();
    assert.equal(crypto.verify(null, Buffer.from(body.manifest, 'utf8'), publicKey, Buffer.from(body.signature, 'base64')), true);
    const manifest = JSON.parse(body.manifest);
    assert.equal(manifest.release, 3);
    assert.equal(manifest.alg, 'Ed25519');
    const served = await (await fetch(`${url}/packs/campus/pack.json`)).text();
    assert.equal(served, pack);
    assert.equal(manifest.sha256, crypto.createHash('sha256').update(served).digest('hex'));
    assert.equal(manifest.bytes, Buffer.byteLength(served));
    // A changed manifest no longer verifies.
    assert.equal(crypto.verify(null, Buffer.from(body.manifest.replace('"release":3', '"release":4'), 'utf8'), publicKey,
      Buffer.from(body.signature, 'base64')), false);
  } finally {
    await close();
  }
});

test('without its key the manifest is not served (the app keeps its bundled pack)', async () => {
  const { dir, keyPath } = setup({ withKey: false });
  const { url, close } = await serve(createApp({ campusDir: dir, campusKeyPath: keyPath }));
  try {
    assert.equal((await fetch(`${url}/packs/campus/manifest.json`)).status, 404);
  } finally {
    await close();
  }
});
