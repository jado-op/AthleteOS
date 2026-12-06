// Shared pieces of the AthleteOS website: layout, icons and the frames for
// real screenshots of the app (no stock art, no drawn mockups).

import { MAP, PLACES } from './world.mjs';

export const SITE = 'https://athleteos.lejacob.dev';
export const APP_STORE = 'https://apps.apple.com/app/id6814844837';
export const DASHBOARD = '/coach/';
export const TESTFLIGHT = 'https://testflight.apple.com/join/ye1XKGSr';

// The app icon: a doubled ascending chevron on the ember training card (tools/generate-app-icon.py).
export const LOGO = '<svg viewBox="0 0 100 100" aria-hidden="true"><defs><linearGradient id="aos-g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6E1404"/><stop offset=".55" stop-color="#D9480F"/><stop offset="1" stop-color="#F97316"/></linearGradient><radialGradient id="aos-a" cx=".5" cy=".66" r=".5"><stop offset="0" stop-color="#FFB45C" stop-opacity=".85"/><stop offset=".5" stop-color="#FF7A1A" stop-opacity=".35"/><stop offset="1" stop-color="#FF7A1A" stop-opacity="0"/></radialGradient></defs><rect width="100" height="100" rx="22" fill="url(#aos-g)"/><rect width="100" height="100" rx="22" fill="url(#aos-a)"/><g fill="none" stroke="#fff" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"><path d="M28.5 47.3 50 32.3l21.5 15"/><path d="M28.5 67.8 50 52.8l21.5 15" stroke-opacity=".55"/></g></svg>';

const APPLE = '<svg viewBox="0 0 24 24" aria-hidden="true" fill="currentColor"><path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.72-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.87-.76-1.47.02-2.83.86-3.59 2.18-1.53 2.66-.39 6.59 1.1 8.75.73 1.05 1.6 2.24 2.73 2.2 1.1-.05 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.32-3.5zM14.2 6.16c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.65-1.05 1.69-.92 2.68.97.08 1.96-.49 2.56-1.23z"/></svg>';

export function appStoreButton(extra = '') {
  return `<a class="btn primary appstore ${extra}" href="${APP_STORE}" rel="noopener">${APPLE}<span><small>Download on the</small><b>App Store</b></span></a>`;
}

const NAV = [
  ['/features/', 'How it works'],
  ['/coaches/', 'Coaches'],
  ['/parents/', 'Parents'],
  ['/safety/', 'Safety'],
  ['/pricing/', 'Pricing'],
];

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;');

// ---------- The world: the page's place, its doors, the map ----------
const placeName = (p) => PLACES[p]?.name ?? '';

export function worldStage(path) {
  const place = PLACES[path];
  if (!place?.scene) return '';
  const spots = place.spots.map((s, i) => `<a class="spot" href="${s.to}" style="--x:${s.r[0]}%;--y:${s.r[1]}%;--w:${s.r[2]}%;--h:${s.r[3]}%;--i:${i}"><span class="spot-label">${esc(s.label)}<i aria-hidden="true">→</i></span></a>`).join('');
  const edges = (place.edges ?? []).map((e) => `<a class="edge ${e.side}" href="${e.to}" style="--ey:${e.y}%">${e.side === 'left' ? '<i aria-hidden="true">←</i>' : ''}${esc(e.label)}${e.side === 'right' ? '<i aria-hidden="true">→</i>' : ''}</a>`).join('');
  return `<div class="world" data-scene="${place.scene}" style="--fx:${place.fx}">
  <div class="world-frame">
    <img class="world-still" src="/assets/world/${place.scene}.png" alt="" width="252" height="168" fetchpriority="high">
    <nav class="world-spots" aria-label="Doors from here">${spots}</nav>
  </div>
</div>
<nav class="world-edges" aria-label="Further away">${edges}</nav>`;
}

function mapDialog() {
  const card = (p) => {
    const place = PLACES[p];
    return `<a class="map-place" href="${p}"><img src="/assets/world/${place.scene}.png" alt="" width="252" height="168" loading="lazy"><span>${esc(place.name)}</span></a>`;
  };
  return `<dialog class="map" id="map" aria-label="Map">
  <div class="map-head"><p class="say m"><span></span>Where to?</p><button class="map-close" type="button" aria-label="Close map">×</button></div>
  ${MAP.map(([title, paths]) => `<h2 class="map-group">${title}</h2><div class="map-grid">${paths.map(card).join('')}</div>`).join('')}
</dialog>`;
}


export function layout({ path, title, description, body, ogTitle, noindex = false, head = '' }) {
  const stage = worldStage(path);
  const fullTitle = path === '/' ? title : `${title} — AthleteOS`;
  const canonical = `${SITE}${path === '/404.html' ? '/' : path}`;
  const nav = NAV.map(([href, label]) => `<a href="${href}"${path === href ? ' aria-current="page"' : ''}>${label}</a>`).join('');
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>${esc(fullTitle)}</title>
<meta name="description" content="${esc(description)}">
${noindex ? '<meta name="robots" content="noindex">' : `<link rel="canonical" href="${canonical}">`}
<meta name="theme-color" content="#030304">
<meta name="color-scheme" content="dark">
<meta name="apple-itunes-app" content="app-id=6814844837">
<meta property="og:type" content="website">
<meta property="og:site_name" content="AthleteOS">
<meta property="og:title" content="${esc(ogTitle ?? fullTitle)}">
<meta property="og:description" content="${esc(description)}">
<meta property="og:url" content="${canonical}">
<meta property="og:image" content="${SITE}/assets/og.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="/favicon.ico" sizes="any">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="/assets/apple-touch-icon.png">
<link rel="manifest" href="/site.webmanifest">
<link rel="preload" href="/assets/fonts/inter-var.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/assets/site.css?v=__V__">
<script>document.documentElement.classList.add('js', matchMedia('(prefers-reduced-motion: reduce)').matches ? 'still' : 'motion')</script>
<script type="application/ld+json">${JSON.stringify({ '@context': 'https://schema.org', '@type': 'MobileApplication', name: 'AthleteOS', operatingSystem: 'iOS', applicationCategory: 'HealthApplication', url: SITE, offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' } })}</script>
${head}</head>
<body${stage ? ' class="has-world"' : ''}>
<a class="skip" href="#main">Skip to content</a>
<header class="site-head">
  <div class="bar">
    <a class="logo" href="/" aria-label="AthleteOS home">${LOGO}<span>AthleteOS</span></a>
    <span class="place" aria-live="polite">${esc(placeName(path))}</span>
    <nav class="menu" aria-label="Main">${nav}</nav>
    <button class="btn small map-open" type="button" aria-haspopup="dialog" aria-controls="map">Map</button>
    <a class="btn small primary" href="${APP_STORE}" rel="noopener">Get the app</a>
    <button class="burger" type="button" aria-label="Menu" aria-expanded="false" aria-controls="mobile-nav"><span></span></button>
  </div>
</header>
<nav class="mobile-nav" id="mobile-nav" aria-label="Mobile">${nav}<a href="${DASHBOARD}">Coach dashboard</a><a class="btn primary" href="${APP_STORE}" rel="noopener">Get AthleteOS</a></nav>
${stage}
${mapDialog()}
<main id="main">
${body}
</main>
<footer class="site-foot">
  <div class="wrap">
    <div class="foot-grid">
      <div>
        <a class="logo" href="/">${LOGO}<span>AthleteOS</span></a>
        <p class="muted" style="margin-top:18px;max-width:340px">Training built around a student athlete's real life: practice, games, school and sleep.</p>
        <div style="margin-top:22px">${appStoreButton()}</div>
      </div>
      <div><h4>Product</h4><ul><li><a href="/features/">How it works</a></li><li><a href="/pricing/">Pricing</a></li><li><a href="/safety/">Safety &amp; privacy</a></li><li><a href="/sports/">All 60 sports</a></li></ul></div>
      <div><h4>For</h4><ul><li><a href="/coaches/">Coaches</a></li><li><a href="/coaches/#trainers">Athletic trainers</a></li><li><a href="/parents/">Parents</a></li><li><a href="${DASHBOARD}">Coach dashboard</a></li></ul></div>
      <div><h4>Help</h4><ul><li><a href="/support/">Support</a></li><li><a href="/privacy/">Privacy</a></li><li><a href="/terms/">Terms</a></li></ul></div>
    </div>
    <div class="fine">
      <p>AthleteOS gives general training information for athletes 13 and up. It is not medical advice, never predicts injury, never clears anyone to return to play, and never replaces a coach, athletic trainer or doctor.</p>
      <p>© ${new Date().getFullYear()} AthleteOS</p>
    </div>
  </div>
</footer>
<script src="/assets/vendor/lenis.min.js" defer></script>
<script src="/assets/vendor/gsap.min.js" defer></script>
<script src="/assets/vendor/ScrollTrigger.min.js" defer></script>
<script src="/assets/site.js?v=__V__" defer></script>
<script src="/assets/world.js?v=__V__" defer></script>
<script src="/assets/world-engine.js?v=__V__" defer></script>
</body>
</html>
`;
}

// ---------- Real screenshots ----------
// Taken from the app itself (the screenshots workflow, demo data); regenerate
// with website/screens.py after UI changes.

export function phoneShot(name, alt, eager = false) {
  return `<div class="phone"><img src="/assets/screens/${name}.webp" alt="${alt}" width="660" height="1434" ${eager ? 'fetchpriority="high"' : 'loading="lazy"'} decoding="async"></div>`;
}
