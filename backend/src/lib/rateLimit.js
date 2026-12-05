// Flood control per client, in memory (one API process).
//
// The API sits behind Cloudflare and Apache, and Apache doesn't restore the
// client address, so req.ip is a Cloudflare edge shared by many people.
// Cloudflare puts the real address in CF-Connecting-IP; the API is only
// reachable through Apache on loopback, so that header is used when present.
export function clientIp(req) {
  const cf = req.get?.('cf-connecting-ip');
  if (typeof cf === 'string' && cf.length > 0 && cf.length < 64) return cf.trim();
  return req.ip ?? 'unknown';
}

// A fixed-window counter: at most `max` requests per `windowMs` per key.
export function createLimiter({ max, windowMs }) {
  const hits = new Map();
  let sweptAt = Date.now();
  return function limited(key) {
    const now = Date.now();
    if (now - sweptAt > windowMs) {
      for (const [k, v] of hits) if (now - v.start >= windowMs) hits.delete(k);
      sweptAt = now;
    }
    const entry = hits.get(key);
    if (!entry || now - entry.start >= windowMs) {
      hits.set(key, { start: now, count: 1 });
      return false;
    }
    entry.count += 1;
    return entry.count > max;
  };
}

// Express middleware: 429 once a client passes `max` requests in the window.
export function rateLimit({ max, windowMs = 60_000, name = 'all' }) {
  const limited = createLimiter({ max, windowMs });
  return (req, res, next) => {
    if (limited(`${name}:${clientIp(req)}`)) {
      res.set('Retry-After', String(Math.ceil(windowMs / 1000)));
      res.status(429).json({ error: 'too_many' });
      return;
    }
    next();
  };
}
