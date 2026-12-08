// Tell ATHLE's server words (owner, 2026-12-08: "update Tell ATHLE through the backend without an app update").
// Checks content/src/tell/lexicon.json against the keys the app understands (TellLexicon.swift) and writes
// dist/tell-lexicon.json, served at /packs/tell-lexicon.json. A key the app doesn't know fails the build.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

export const KEYS = {
  words: ['exam', 'sick', 'wellAgain', 'travel', 'holiday', 'busy', 'cancel', 'pain', 'head', 'fatigue', 'strong', 'mild', 'noGym',
    'practiceOff', 'practiceOn', 'game', 'tournament', 'meet', 'smallTalk'],
  areas: ['neck', 'shoulder', 'chest', 'arm', 'back', 'core', 'hip', 'leg', 'knee', 'ankle'],
  regions: ['legs', 'calves', 'hamstrings', 'quads', 'hips', 'upperBody', 'shoulders', 'arms', 'chest', 'back', 'core', 'wholeBody'],
  goals: ['acceleration', 'maxSpeed', 'agility', 'strength', 'power', 'verticalJump', 'conditioning', 'aerobicFitness', 'mobility',
    'sportSkill', 'recovery', 'confidence', 'focus'],
  equipment: ['dumbbell', 'barbell', 'rack', 'weight-plate', 'bench', 'cable-machine', 'lat-pulldown', 'leg-curl-machine', 'band',
    'mini-band', 'kettlebell', 'pull-up-bar', 'box', 'med-ball'],
  workout: ['push/upperStrength', 'pull/upperStrength', '-/upperStrength', 'squat/lowerStrength', 'hinge/lowerStrength', '-/core', '-/conditioning'],
};

export function checkLexicon(lexicon) {
  const problems = [];
  for (const [group, allowed] of Object.entries(KEYS)) {
    for (const [key, list] of Object.entries(lexicon[group] ?? {})) {
      if (!allowed.includes(key)) problems.push(`${group}.${key}: the app doesn't know this key`);
      if (!Array.isArray(list) || list.some((w) => typeof w !== 'string' || !w.trim())) problems.push(`${group}.${key}: must be a list of words`);
    }
  }
  for (const [from, to] of Object.entries(lexicon.aliases ?? {})) {
    if (/\s/.test(from) || typeof to !== 'string') problems.push(`aliases.${from}: one word → a string`);
  }
  if (!Array.isArray(lexicon.keep ?? [])) problems.push('keep: must be a list');
  return problems;
}

export function writeTellLexicon(srcDir, outDir) {
  const lexicon = JSON.parse(fs.readFileSync(path.join(srcDir, 'tell', 'lexicon.json'), 'utf8'));
  const problems = checkLexicon(lexicon);
  if (problems.length) throw new Error(`tell/lexicon.json:\n  ${problems.join('\n  ')}`);
  delete lexicon._readme;
  const body = JSON.stringify(lexicon);
  fs.writeFileSync(path.join(outDir, 'tell-lexicon.json'), body, 'utf8');
  return { file: 'tell-lexicon.json', version: lexicon.version, sizeBytes: Buffer.byteLength(body), checksum: crypto.createHash('sha256').update(body).digest('hex') };
}
