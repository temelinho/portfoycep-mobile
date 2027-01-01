import { after, before, beforeEach, describe, test } from 'node:test';

import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

import { seed, startEnvironment } from './support.js';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    'roles/customer': { name: 'Müşteri', permissions: ['office.create'] },
    'locations/44': { name: 'Malatya', districts: [] },
    'property_features/balcony': { name: 'Balkon' },
  });
});

describe('TS-18: hazır veriyi herkes okur, kimse yazamaz', () => {
  for (const path of [
    'roles/customer',
    'locations/44',
    'property_features/balcony',
  ]) {
    const parent = path.split('/')[0];

    test(`${parent}: oturum açan okur ve listeler`, async () => {
      const db = env.authenticatedContext('u1').firestore();
      await assertSucceeds(getDoc(doc(db, path)));
      await assertSucceeds(getDocs(collection(db, parent)));
    });

    test(`${parent}: oturumsuz okuyamaz`, async () => {
      const db = env.unauthenticatedContext().firestore();
      await assertFails(getDoc(doc(db, path)));
      await assertFails(getDocs(collection(db, parent)));
    });

    test(`${parent}: istemciden yazılamaz (AU-05)`, async () => {
      const db = env.authenticatedContext('u1').firestore();
      await assertFails(setDoc(doc(db, `${parent}/yeni`), { name: 'x' }));
      await assertFails(updateDoc(doc(db, path), { name: 'x' }));
      await assertFails(deleteDoc(doc(db, path)));
    });
  }
});
