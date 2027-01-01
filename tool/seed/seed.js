// Writes the reference data that apps cannot write themselves (AU-05).
//
//   node seed.js                        local emulator
//   node seed.js --project portfoycep   real project, needs a service account
//   node seed.js --only roles           one collection
import { readFileSync } from 'node:fs';
import { parseArgs } from 'node:util';

import { connect, fail } from './connect.js';

const all = ['roles', 'locations', 'property_features'];

const { values } = parseArgs({
  options: { project: { type: 'string' }, only: { type: 'string' } },
});
if (values.only && !all.includes(values.only)) {
  fail(`--only şunlardan biri olmalı: ${all.join(', ')}`);
}
const collections = values.only ? [values.only] : all;

const db = connect(values.project);

for (const name of collections) {
  const file = new URL(`./${name}.json`, import.meta.url);
  const documents = Object.entries(JSON.parse(readFileSync(file, 'utf8')));

  // Same ids every time, so running it again changes nothing. Documents that
  // are not in the file stay.
  const batch = db.batch();
  for (const [id, data] of documents) {
    batch.set(db.collection(name).doc(id), data);
  }
  await batch.commit();

  const { count } = (await db.collection(name).count().get()).data();
  if (count < documents.length) fail(`${name}: eksik yazıldı (${count}).`);
  console.log(`${name}: ${documents.length} belge yazıldı.`);
}
