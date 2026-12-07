// AthleteOS developer portal (owner, 2026-12-03): the ecosystem, the sports,
// what the engine trains when, and a lab that runs the app's real engine on a
// scenario. Plain Node, no dependencies. Password: DEVPORTAL_PASSWORD (set in
// Render, never in the repo); any user name.
import { createServer } from 'node:http';
import { spawn } from 'node:child_process';
import { readFile, readdir } from 'node:fs/promises';
import { timingSafeEqual } from 'node:crypto';
import { join, extname, normalize } from 'node:path';

const ROOT = new URL('.', import.meta.url).pathname;
const PORT = Number(process.env.PORT || 10000);
const PASSWORD = process.env.DEVPORTAL_PASSWORD || '';
const ENGINE = process.env.AOS_ENGINE_BIN || join(ROOT, 'bin/aos-engine');
const DOCS = process.env.AOS_DOCS_DIR || join(ROOT, 'docs');
const PUBLIC = join(ROOT, 'public');
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.svg': 'image/svg+xml', '.json': 'application/json', '.png': 'image/png', '.ico': 'image/x-icon' };

function authorized(req) {
  if (!PASSWORD) return false;
  const header = req.headers.authorization || '';
  if (!header.startsWith('Basic ')) return false;
  const given = Buffer.from(header.slice(6), 'base64').toString('utf8');
  const password = given.slice(given.indexOf(':') + 1);
  const a = Buffer.from(password), b = Buffer.from(PASSWORD);
  return a.length === b.length && timingSafeEqual(a, b);
}

function runEngine(args, input, timeoutMs = 20000) {
  return new Promise((resolve, reject) => {
    // The engine gets no secrets (the portal password stays in this process).
    const child = spawn(ENGINE, args, { env: { PATH: process.env.PATH } });
    const out = [], err = [];
    const timer = setTimeout(() => { child.kill('SIGKILL'); reject(new Error('engine timed out')); }, timeoutMs);
    child.stdout.on('data', (d) => out.push(d));
    child.stderr.on('data', (d) => err.push(d));
    child.on('error', (e) => { clearTimeout(timer); reject(e); });
    child.on('close', (code) => {
      clearTimeout(timer);
      if (code === 0) resolve(Buffer.concat(out).toString('utf8'));
      else reject(new Error(Buffer.concat(err).toString('utf8').trim() || `engine exited ${code}`));
    });
    if (input) child.stdin.end(input); else child.stdin.end();
  });
}

let metaCache = null;
function meta() {
  if (!metaCache) metaCache = runEngine(['meta'], null, 120000).catch((e) => { metaCache = null; throw e; });
  return metaCache;
}

/** Scripts only from this server (the markdown library is vendored, not loaded from a CDN). */
const CSP = "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'";

function send(res, status, body, type = 'application/json') {
  res.writeHead(status, { 'content-type': type, 'cache-control': 'no-store', 'x-content-type-options': 'nosniff', 'content-security-policy': CSP });
  res.end(body);
}

function readBody(req, limit = 64 * 1024) {
  return new Promise((resolve, reject) => {
    let size = 0; const chunks = [];
    req.on('data', (c) => { size += c.length; if (size > limit) { reject(new Error('too large')); req.destroy(); } else chunks.push(c); });
    req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
    req.on('error', reject);
  });
}

const server = createServer(async (req, res) => {
  const url = new URL(req.url, 'http://x');
  if (url.pathname === '/healthz') return send(res, 200, 'ok', 'text/plain');
  if (!PASSWORD) return send(res, 503, 'DEVPORTAL_PASSWORD is not set on the server.', 'text/plain; charset=utf-8');
  if (!authorized(req)) {
    res.writeHead(401, { 'www-authenticate': 'Basic realm="AthleteOS developer portal", charset="UTF-8"', 'content-type': 'text/plain' });
    return res.end('Password required');
  }
  try {
    if (url.pathname === '/api/meta') return send(res, 200, await meta());
    if (url.pathname === '/api/info') {
      return send(res, 200, JSON.stringify({ commit: process.env.RENDER_GIT_COMMIT || 'local', builtFrom: process.env.RENDER_GIT_BRANCH || 'master' }));
    }
    if (url.pathname === '/api/plan' && req.method === 'POST') {
      const body = await readBody(req);
      JSON.parse(body); // reject anything that isn't JSON before it reaches the engine
      return send(res, 200, await runEngine(['plan'], body));
    }
    if (url.pathname === '/api/docs') {
      const files = (await readdir(DOCS)).filter((f) => f.endsWith('.md')).sort();
      return send(res, 200, JSON.stringify(files));
    }
    if (url.pathname.startsWith('/api/docs/')) {
      const name = decodeURIComponent(url.pathname.slice('/api/docs/'.length));
      if (!/^[A-Za-z0-9._-]+\.md$/.test(name)) return send(res, 404, 'not found', 'text/plain');
      return send(res, 200, await readFile(join(DOCS, name), 'utf8'), 'text/markdown; charset=utf-8');
    }
    // Static files.
    let path = normalize(url.pathname).replace(/^(\.\.[/\\])+/, '');
    if (path === '/' || path === '') path = '/index.html';
    const file = join(PUBLIC, path);
    if (!file.startsWith(PUBLIC)) return send(res, 404, 'not found', 'text/plain');
    const data = await readFile(file).catch(() => null);
    if (!data) return send(res, 404, 'not found', 'text/plain');
    res.writeHead(200, { 'content-type': TYPES[extname(file)] || 'application/octet-stream', 'cache-control': 'no-cache', 'x-content-type-options': 'nosniff', 'content-security-policy': CSP });
    res.end(data);
  } catch (error) {
    send(res, 500, JSON.stringify({ error: String(error.message || error) }));
  }
});

server.listen(PORT, () => {
  console.log(`AthleteOS developer portal on :${PORT}`);
  meta().then(() => console.log('engine ready'), (e) => console.error('engine meta failed:', e.message));
});
