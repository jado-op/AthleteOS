import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import express from 'express';

/**
 * The Campus lesson pack, served signed (owner, 2026-12-09; Campus spec §7.10).
 *
 *   GET /packs/campus/manifest.json → { manifest: "<JSON text>", signature: "<base64 Ed25519>", keyID }
 *   GET /packs/campus/pack.json     → the pack itself (ETag)
 *
 * The manifest is signed as the exact UTF-8 bytes of the `manifest` string, so nothing has to be
 * re-serialised to check it. It names the pack's sha256 and size: the signature authenticates the
 * publisher, the hash catches a corrupt download. The private key is a file on the server only
 * (backend/secrets/, read-only in the container); without it the manifest isn't served at all and the
 * app keeps the pack it bundles. The pack is data, never code.
 */
export const CAMPUS_KEY_ID = 'campus-2026-12';

export function campusRouter({ campusDir, keyPath }) {
  const router = express.Router();
  const packFile = campusDir ? path.join(campusDir, 'pack.json') : null;
  const infoFile = campusDir ? path.join(campusDir, 'manifest.json') : null;
  if (!packFile || !fs.existsSync(packFile) || !fs.existsSync(infoFile)) return router;

  let signed = null;
  if (keyPath && fs.existsSync(keyPath)) {
    const key = crypto.createPrivateKey(fs.readFileSync(keyPath));
    const info = JSON.parse(fs.readFileSync(infoFile, 'utf8'));
    const bytes = fs.readFileSync(packFile);
    const manifest = JSON.stringify({
      release: info.release,
      schemaVersion: info.schemaVersion,
      contentVersion: info.contentVersion,
      sha256: crypto.createHash('sha256').update(bytes).digest('hex'),
      bytes: bytes.length,
      minimumAppBuild: 0,
      lessons: info.lessons,
      alg: 'Ed25519',
      keyID: CAMPUS_KEY_ID,
      issuedAt: fs.statSync(packFile).mtime.toISOString(),
    });
    const signature = crypto.sign(null, Buffer.from(manifest, 'utf8'), key).toString('base64');
    signed = { manifest, signature, keyID: CAMPUS_KEY_ID };
  }

  router.get('/packs/campus/manifest.json', (req, res) => {
    if (!signed) return res.status(404).json({ error: 'not_signed' });
    res.set('Cache-Control', 'no-cache');
    res.json(signed);
  });
  router.get('/packs/campus/pack.json', (req, res) => {
    res.sendFile(packFile, { etag: true, headers: { 'Content-Type': 'application/json' } });
  });
  return router;
}
