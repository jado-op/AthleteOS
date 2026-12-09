/**
 * Every Campus record in one place: the first worked batch (sources.js, claims.js,
 * visuals.js, lessons-*.js) plus the expansion batches, one file per subcategory
 * (batches/*.js), so batches can be written side by side without touching each other.
 */
import { CLAIMS as BASE_CLAIMS } from './claims.js';
import { L008, L009, L010, L011, L012, L013, L014, L015, L016, L017, L018 } from './lessons-body.js';
import { L001, L002, L003, L004, L005, L006, L007 } from './lessons-mind.js';
import { SOURCES as BASE_SOURCES } from './sources.js';
import { VISUALS as BASE_VISUALS } from './visuals.js';
import bodySignals from './batches/body-signals.js';
import digital from './batches/digital.js';
import injuryAnatomy from './batches/injury-anatomy.js';
import longTerm from './batches/long-term.js';
import nutrition from './batches/nutrition.js';
import psychology from './batches/psychology.js';
import sleep from './batches/sleep.js';
import substances from './batches/substances.js';
import supplements from './batches/supplements.js';
import tactics from './batches/tactics.js';
import trainingScience from './batches/training-science.js';

export const BATCHES = {
  nutrition, supplements, substances, sleep, 'body-signals': bodySignals, digital,
  psychology, 'long-term': longTerm, 'training-science': trainingScience, 'injury-anatomy': injuryAnatomy, tactics,
};

/** The first, worked batch from the specification. */
export const WORKED_LESSONS = [L001, L002, L003, L004, L005, L006, L007, L008, L009, L010, L011, L012, L013, L014, L015, L016, L017, L018];

const batches = Object.values(BATCHES);
export const SOURCES = [...BASE_SOURCES, ...batches.flatMap((b) => b.sources)];
export const CLAIMS = [...BASE_CLAIMS, ...batches.flatMap((b) => b.claims)];
export const VISUALS = [...BASE_VISUALS, ...batches.flatMap((b) => b.visuals)];
export const LESSONS = [...WORKED_LESSONS, ...batches.flatMap((b) => b.lessons)];
