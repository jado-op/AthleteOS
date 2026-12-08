import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { checkLexicon } from '../scripts/tellLexicon.mjs';

test('tell/lexicon.json only uses keys the app knows', () => {
  const lexicon = JSON.parse(fs.readFileSync(new URL('../src/tell/lexicon.json', import.meta.url), 'utf8'));
  assert.deepEqual(checkLexicon(lexicon), []);
  assert.ok(Number.isInteger(lexicon.version));
});

test('an unknown key is refused', () => {
  assert.equal(checkLexicon({ words: { weightLoss: ['lose weight'] } }).length, 1);
  assert.equal(checkLexicon({ aliases: { 'two words': 'x' } }).length, 1);
});
