import assert from 'node:assert/strict';
import test from 'node:test';

import { clientIp, createLimiter } from '../src/lib/rateLimit.js';

test('limiter allows max requests per window, then blocks, per key', () => {
  const limited = createLimiter({ max: 3, windowMs: 60_000 });
  assert.deepEqual([1, 2, 3, 4].map(() => limited('a')), [false, false, false, true]);
  assert.equal(limited('b'), false);
});

test('clientIp prefers Cloudflare\'s client address over the proxy address', () => {
  const req = (headers, ip) => ({ ip, get: (h) => headers[h.toLowerCase()] });
  assert.equal(clientIp(req({ 'cf-connecting-ip': '203.0.113.9' }, '172.70.1.1')), '203.0.113.9');
  assert.equal(clientIp(req({}, '198.51.100.2')), '198.51.100.2');
});
