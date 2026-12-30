// Writes the reference data that apps cannot write themselves (AU-05).
//
//   node seed.js                        local emulator
//   node seed.js --project portfoycep   real project, needs a service account
import { readFileSync } from 'node:fs';
import { parseArgs } from 'node:util';

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const collections = ['roles', 'locations'];

const fail = (message) => {
  console.error(message);
  process.exit(1);
};

const { values } = parseArgs({ options: { project: { type: 'string' } } });

if (values.project) {
  if (process.env.FIRESTORE_EMULATOR_HOST) {
    fail('FIRESTORE_EMULATOR_HOST tanımlıyken gerçek projeye yazılamaz.');
  }
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    fail('GOOGLE_APPLICATION_CREDENTIALS tanımlı değil. README dosyasına bakın.');
  }
  initializeApp({ projectId: values.project, credential: applicationDefault() });
} else {
  process.env.FIRESTORE_EMULATOR_HOST ??= 'localhost:8080';
  initializeApp({ projectId: 'demo-portfoycep' });
}

const db = getFirestore();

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
