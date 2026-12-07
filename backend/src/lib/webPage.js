/**
 * The V9 look for every page the API serves under /athle (owner, 2026-12-08: "the new design in every single
 * page"): the app's light mist, dark ink, glass cards, a charcoal pill button, the ATHLE wordmark. Plain CSS in
 * the page — no fonts, scripts or images from anywhere else.
 */

export const WORDMARK = '<svg class="wordmark" aria-hidden="true" focusable="false" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 649.76 100"><path fill="currentColor" d="M0.00 100.00 L62.00 0.00 L124.00 100.00 L113.41 100.00 L62.00 17.08 L10.59 100.00 Z M24.71 100.00 L62.00 39.85 L99.29 100.00 L88.70 100.00 L62.00 56.93 L35.30 100.00 Z M186.11979166666669 100.0V10.416666666666657H136.11979166666666V0.0H248.61979166666669V10.416666666666657H198.61979166666669V100.0Z M278.1666666666667 100.0V0.0H290.6666666666667V43.74999999999999H382.33333333333337V0.0H394.83333333333337V100.0H382.33333333333337V54.166666666666664H290.6666666666667V100.0Z M430.76041666666663 100.0V0.0H443.26041666666663V89.58333333333333H522.4270833333333V100.0Z M549.7604166666666 100.0V0.0H647.9375V10.416666666666657H562.2604166666666V43.74999999999999H644.3567708333333V54.166666666666664H562.2604166666666V89.58333333333333H649.7604166666666V100.0Z"/></svg>';

export const STYLE = `
  :root { color-scheme: light; --bg: #ecebf1; --ink: #1a1820; --muted: rgba(26, 24, 32, 0.68); --faint: rgba(26, 24, 32, 0.55);
    --card: rgba(255, 255, 255, 0.62); --edge: rgba(255, 255, 255, 0.85); --hair: rgba(26, 24, 32, 0.08); --accent: #1c1b22;
    --danger: #c02626; --spark: #f2ec6b;
    --shadow: 0 1px 2px rgba(40, 32, 70, 0.06), 0 18px 40px -22px rgba(40, 32, 70, 0.28); }
  * { box-sizing: border-box; }
  body { margin: 0; min-height: 100vh; background: var(--bg); color: var(--ink);
    font: 400 17px/1.55 -apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", Arial, sans-serif; -webkit-font-smoothing: antialiased; }
  body::before { content: ""; position: fixed; inset: 0; z-index: -1; pointer-events: none;
    background: radial-gradient(90vmax 70vmax at 50% 4%, rgba(255, 255, 255, 0.85), rgba(255, 255, 255, 0) 70%),
      radial-gradient(80vmax 60vmax at 8% 96%, rgba(216, 208, 240, 0.6), transparent 70%),
      radial-gradient(55vmax 45vmax at 96% 55%, rgba(243, 239, 210, 0.55), transparent 70%); }
  main { max-width: 680px; margin: 0 auto; padding: 28px 20px 64px; }
  .top { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin: 0 0 36px; }
  .wordmark { height: 16px; width: auto; display: block; color: var(--ink); }
  .top nav { display: flex; gap: 6px; flex-wrap: wrap; }
  .top nav a { text-decoration: none; color: var(--muted); font-size: 15px; font-weight: 500; padding: 7px 12px; border-radius: 999px; }
  .top nav a:hover { color: var(--ink); background: rgba(255, 255, 255, 0.6); }
  h1 { font-size: clamp(32px, 7vw, 44px); font-weight: 500; letter-spacing: -0.03em; line-height: 1.08; margin: 0 0 18px; }
  h1 span { color: var(--muted); }
  h2 { font-size: 20px; font-weight: 600; letter-spacing: -0.015em; margin: 0 0 8px; }
  p { margin: 10px 0 0; }
  section { background: var(--card); border: 1px solid var(--edge); border-radius: 28px; padding: 20px 22px; margin: 0 0 14px;
    box-shadow: var(--shadow); backdrop-filter: blur(20px) saturate(140%); -webkit-backdrop-filter: blur(20px) saturate(140%); }
  section > p:first-child, section > h2 + p { margin-top: 0; }
  section p, section li { color: var(--ink); }
  section.warn { border: 1.5px solid var(--danger); }
  section.code { text-align: center; }
  .big { font: 600 48px/1.1 ui-monospace, SFMono-Regular, Menlo, monospace; letter-spacing: 0.12em; margin: 6px 0 16px; }
  .button, button.button { display: block; width: 100%; border: 0; text-align: center; background: var(--accent); color: #fff; text-decoration: none;
    font: 600 17px/1.2 inherit; font-family: inherit; padding: 17px; border-radius: 999px; cursor: pointer; box-shadow: 0 10px 24px -12px rgba(28, 27, 34, 0.6); }
  .button.secondary { background: rgba(255, 255, 255, 0.7); color: var(--ink); box-shadow: none; border: 1px solid var(--hair); }
  .button:active { transform: scale(0.98); }
  ol, ul { margin: 0; padding-left: 22px; } li { margin: 4px 0; }
  .updated { color: var(--muted); margin: -8px 0 24px; }
  .stats { display: flex; gap: 12px; flex-wrap: wrap; }
  .stat { flex: 1 1 120px; }
  .stat b { display: block; font-size: 36px; font-weight: 300; letter-spacing: -0.02em; line-height: 1.1; font-variant-numeric: tabular-nums; }
  .stat span { color: var(--muted); font-size: 15px; }
  .foot, .muted { color: var(--muted); font-size: 14px; margin-top: 24px; }
  a { color: inherit; }
  input, textarea, select { font: inherit; color: inherit; width: 100%; padding: 12px 14px; border-radius: 14px; border: 1px solid rgba(26, 24, 32, 0.16); background: rgba(255, 255, 255, 0.75); }
  input:focus, textarea:focus { outline: none; border-color: rgba(106, 88, 214, 0.6); box-shadow: 0 0 0 4px rgba(106, 88, 214, 0.14); }
  :focus-visible { outline: 2px solid #6a58d6; outline-offset: 2px; }
`;

const strip = (s) => String(s).replace(/<[^>]+>/g, '');

/** A whole page: the wordmark (linking to the website) with optional nav links, the title, the body. */
export function shell({ title, body, head = '', nav = '', heading = true }) {
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#ecebf1">
${head}
<title>${strip(title)} — ATHLE</title>
<style>${STYLE}</style>
</head>
<body><main>
<div class="top"><a href="https://athle.lejacob.dev/" aria-label="ATHLE">${WORDMARK}</a>${nav ? `<nav>${nav}</nav>` : ''}</div>
${heading ? `<h1>${title}</h1>` : ''}
${body}
</main></body>
</html>`;
}
