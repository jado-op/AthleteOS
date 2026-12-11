// Builds the app's offline food database from USDA FoodData Central SR Legacy (public domain, CC0; USDA asks to be
// named as the source). Food logging (owner, 2026-12-11): the database ships inside the app, so logging works offline
// and nothing the athlete eats ever leaves the phone.
//
//   curl -sSLO https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip && unzip it
//   node scripts/usdaFoods.mjs <unzipped folder>
//
// Writes app/ATHLE/Resources/Foods/usda-foods.json: per food its id, name, group, per-100 g energy (kcal), protein,
// carbohydrate, fat, fibre and sugars (g), and up to four household portions (label, grams).
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const dir = process.argv[2];
if (!dir) { console.error('usage: node scripts/usdaFoods.mjs <SR Legacy csv folder>'); process.exit(1); }

function parseCSV(text) {
  const rows = [];
  let row = [], field = '', quoted = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"') { if (text[i + 1] === '"') { field += '"'; i++; } else quoted = false; } else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ',') { row.push(field); field = ''; }
    else if (c === '\n') { row.push(field); rows.push(row); row = []; field = ''; }
    else if (c !== '\r') field += c;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  const [head, ...body] = rows;
  return body.filter(r => r.length === head.length).map(r => Object.fromEntries(head.map((h, i) => [h, r[i]])));
}
const read = name => parseCSV(readFileSync(join(dir, name), 'utf8'));

// Groups an athlete logs; left out: baby foods, American Indian/Alaska Native (regional, raw), quality-control
// materials and alcoholic drinks (the app is 13+).
const GROUPS = {
  1: 'dairy', 2: 'spices', 4: 'fats', 5: 'poultry', 6: 'soups', 7: 'meat', 8: 'cereal', 9: 'fruit', 10: 'meat',
  11: 'vegetables', 12: 'nuts', 13: 'meat', 14: 'drinks', 15: 'fish', 16: 'legumes', 17: 'meat', 18: 'baked',
  19: 'sweets', 20: 'grains', 21: 'fastFood', 22: 'meals', 23: 'snacks', 25: 'restaurant',
};
const NUTRIENTS = { 1008: 'k', 1003: 'p', 1005: 'c', 1004: 'f', 1079: 'fi', 2000: 's' };

const foods = new Map();
for (const f of read('food.csv')) {
  const group = GROUPS[Number(f.food_category_id)];
  if (!group) continue;
  foods.set(f.fdc_id, { id: Number(f.fdc_id), n: f.description, g: group, portions: [] });
}
for (const r of read('food_nutrient.csv')) {
  const key = NUTRIENTS[Number(r.nutrient_id)];
  const food = foods.get(r.fdc_id);
  if (!key || !food) continue;
  const v = Number(r.amount);
  if (Number.isFinite(v)) food[key] = Math.round(v * 10) / 10;
}
const units = Object.fromEntries(read('measure_unit.csv').map(u => [u.id, u.name]));
for (const p of read('food_portion.csv')) {
  const food = foods.get(p.fdc_id);
  const grams = Number(p.gram_weight);
  if (!food || !(grams > 0) || food.portions.length >= 4) continue;
  const unit = units[p.measure_unit_id];
  const amount = Number(p.amount) || 1;
  const words = [unit && unit !== 'undetermined' ? unit : '', p.modifier, p.portion_description].filter(Boolean).join(' ').trim();
  if (!words) continue;
  food.portions.push([`${amount} ${words}`.replace(/\s+/g, ' '), Math.round(grams * 10) / 10]);
}
const out = [...foods.values()]
  .filter(f => f.k !== undefined && f.p !== undefined && f.c !== undefined && f.f !== undefined)
  .map(({ portions, ...f }) => (portions.length ? { ...f, u: portions } : f))
  .sort((a, b) => a.n.localeCompare(b.n));

const here = dirname(fileURLToPath(import.meta.url));
const target = join(here, '../../app/ATHLE/Resources/Foods/usda-foods.json');
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, JSON.stringify({ source: 'USDA FoodData Central, SR Legacy (2018-04), public domain', foods: out }));
console.log(`${out.length} foods → ${target}`);
