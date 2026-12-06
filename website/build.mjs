// Builds the AthleteOS website into website/dist (plain static files).
//
//   node website/build.mjs            build
//   sudo website/deploy.sh            build and publish to /var/www/athleteos
//
// The legal pages come from the backend's own text (one source of truth).

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { PRIVACY_BODY, SUPPORT_BODY, TERMS_BODY, UPDATED } from '../backend/src/routes/legal.js';
import { SITE, layout } from './src/parts.mjs';
import * as pages from './src/pages.mjs';
import { SPORT_VENUE, worldScript, unreachable } from './src/world.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const src = path.join(here, 'src');
const dist = path.join(here, 'dist');

fs.rmSync(dist, { recursive: true, force: true });
fs.mkdirSync(path.join(dist, 'assets'), { recursive: true });
fs.cpSync(path.join(src, 'assets'), path.join(dist, 'assets'), { recursive: true });
fs.copyFileSync(path.join(src, 'site.css'), path.join(dist, 'assets/site.css'));
fs.copyFileSync(path.join(src, 'site.js'), path.join(dist, 'assets/site.js'));
fs.copyFileSync(path.join(src, 'world-engine.js'), path.join(dist, 'assets/world-engine.js'));
fs.writeFileSync(path.join(dist, 'assets/world.js'), worldScript());

// Every sport trains somewhere on the campus, exactly once.
{
  const placed = Object.values(SPORT_VENUE).flat();
  const missing = pages.SPORTS.filter((s) => !placed.includes(s));
  const twice = placed.filter((s, i) => placed.indexOf(s) !== i);
  const unknown = placed.filter((s) => !pages.SPORTS.includes(s));
  if (missing.length || twice.length || unknown.length) throw new Error(`sport venues: missing ${missing} twice ${twice} unknown ${unknown}`);
}
// Every place can be walked to from the campus.
{
  const lost = unreachable();
  if (lost.length) throw new Error(`places nobody can walk to: ${lost}`);
}
fs.copyFileSync(path.join(src, 'favicon.svg'), path.join(dist, 'favicon.svg'));
fs.copyFileSync(path.join(src, 'favicon.ico'), path.join(dist, 'favicon.ico'));

const version = crypto.createHash('sha256')
  .update(fs.readFileSync(path.join(src, 'site.css'))).update(fs.readFileSync(path.join(src, 'site.js'))).update(fs.readFileSync(path.join(src, 'world-engine.js'))).update(worldScript())
  .digest('hex').slice(0, 10);

// The backend's legal text links relatively ("support", "support/messages");
// on the site those live at /support/ and /athleteos/support/messages.
const legalPage = (pathName, title, description, body) => ({
  path: pathName,
  title,
  description,
  body: `
<section class="page-hero"><div class="narrow">
  <p class="kicker">${title === 'Support' ? 'Help' : 'Legal'}</p>
  <h1 class="say l">${title}</h1>
  <p class="faint" style="margin-top:16px">Last updated ${UPDATED}</p>
</div></section>
<div class="narrow prose">${body
    .replace('action="support/messages"', 'action="/athleteos/support/messages"')
    .replace('href="support"', 'href="/support/"')}</div>`,
});

const all = [
  pages.home, pages.features, pages.coaches, pages.parents, pages.safety, pages.pricing, pages.sports, ...pages.venuePages, pages.notFound, pages.open,
  legalPage('/privacy/', 'Privacy Policy', 'How AthleteOS handles data: the minimum needed, no ads, no tracking, nothing sold, and deletion at any time.', PRIVACY_BODY),
  legalPage('/terms/', 'Terms of Use', 'The terms for using AthleteOS, its subscriptions and its community rules.', TERMS_BODY),
  legalPage('/support/', 'Support', 'Get help with AthleteOS: common questions and a form to contact us.', SUPPORT_BODY),
];

// Every phone screenshot a page shows must exist (made by screens.py from the
// screenshots workflow's artifact).
for (const page of all) {
  for (const [, name] of page.body.matchAll(/\/assets\/screens\/([\w-]+)\.webp/g)) {
    if (!fs.existsSync(path.join(src, 'assets/screens', `${name}.webp`))) {
      throw new Error(`missing screenshot ${name}.webp — run: python3 website/screens.py <screenshots artifact dir>`);
    }
  }
}

// A strict Content-Security-Policy per page: scripts only from this site plus
// the page's own inline scripts by hash, no third parties at all.
function withCSP(html) {
  const hashes = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g)]
    .map(([, code]) => `'sha256-${crypto.createHash('sha256').update(code).digest('base64')}'`);
  const csp = [
    "default-src 'self'",
    `script-src 'self' ${hashes.join(' ')}`,
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data:",
    "font-src 'self'",
    "connect-src 'self'",
    "form-action 'self'",
    "base-uri 'self'",
    "object-src 'none'",
  ].join('; ');
  return html.replace('<meta charset="utf-8">', `<meta charset="utf-8">\n<meta http-equiv="Content-Security-Policy" content="${csp}">`);
}

for (const page of all) {
  const html = withCSP(layout(page).replaceAll('__V__', version));
  const file = page.path.endsWith('.html') ? page.path : `${page.path}index.html`;
  const target = path.join(dist, file);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, html);
}

const today = new Date().toISOString().slice(0, 10);
fs.writeFileSync(path.join(dist, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${all.filter((p) => !p.path.endsWith('.html') && !p.noindex).map((p) => `  <url><loc>${SITE}${p.path}</loc><lastmod>${today}</lastmod></url>`).join('\n')}
</urlset>
`);
fs.writeFileSync(path.join(dist, 'robots.txt'), `User-agent: *\nAllow: /\nDisallow: /athleteos/\nDisallow: /fitness/\nDisallow: /coach/\nDisallow: /open/\nSitemap: ${SITE}/sitemap.xml\n`);
fs.writeFileSync(path.join(dist, 'site.webmanifest'), JSON.stringify({
  name: 'AthleteOS',
  short_name: 'AthleteOS',
  start_url: '/',
  display: 'standalone',
  background_color: '#030304',
  theme_color: '#030304',
  icons: [
    { src: '/assets/icon-192.png', sizes: '192x192', type: 'image/png' },
    { src: '/assets/icon-512.png', sizes: '512x512', type: 'image/png' },
  ],
}, null, 2));

// Universal Links: the NFC card's https://athleteos.lejacob.dev/open opens the
// app when it is installed. The Team ID is not kept in this public repo; the
// server passes it in (deploy.sh). Without it no AASA file is written.
const teamId = (process.env.APPLE_TEAM_ID || '').trim();
if (/^[A-Z0-9]{10}$/.test(teamId)) {
  fs.mkdirSync(path.join(dist, '.well-known'), { recursive: true });
  fs.writeFileSync(path.join(dist, '.well-known/apple-app-site-association'), JSON.stringify({
    applinks: {
      details: [{
        appIDs: [`${teamId}.com.studentathlete.app`],
        components: [{ '/': '/open', comment: 'NFC card' }, { '/': '/open/*' }],
      }],
    },
  }, null, 2));
  console.log('wrote .well-known/apple-app-site-association');
} else {
  console.warn('APPLE_TEAM_ID not set (10 characters): no apple-app-site-association written');
}

console.log(`built ${all.length} pages into ${path.relative(process.cwd(), dist)} (assets v${version})`);
