import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const rulesFile = new URL('../firestore.rules', import.meta.url);

// A module removes its collections from this list when it writes their rules
// and tests. The last path belongs to no collection in the design.
const closedPaths = [
  'users/u1',
  'roles/customer',
  'offices/o1',
  'invitations/i1',
  'agents/u1',
  'owners/w1',
  'customers/c1',
  'customers/c1/customer_notes/n1',
  'properties/p1',
  'properties/p1/property_images/g1',
  'properties/p1/property_private/details',
  'property_features/f1',
  'locations/l1',
  'appointments/a1',
  'appointments/a1/appointment_private/contact',
  'appointment_slots/s1',
  'offers/t1',
  'offers/t1/offer_events/1',
  'offers/t1/offer_private/contact',
  'customer_requests/r1',
  'favorites/v1',
  'notifications/b1',
  'activity_logs/k1',
  'unknown_collection/x1',
];

const requests = {
  get: (db, path) => getDoc(doc(db, path)),
  list: (db, path) => getDocs(collection(db, parentOf(path))),
  create: (db, path) => setDoc(doc(db, `${path}_new`), { value: 1 }),
  update: (db, path) => updateDoc(doc(db, path), { value: 2 }),
  delete: (db, path) => deleteDoc(doc(db, path)),
};

const parentOf = (path) => path.slice(0, path.lastIndexOf('/'));

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-portfoycep',
    firestore: { rules: readFileSync(rulesFile, 'utf8') },
  });
});

after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await Promise.all(
      closedPaths.map((path) => setDoc(doc(db, path), { value: 1 })),
    );
  });
});

describe('AU-06: kuralı yazılmamış koleksiyon kapalıdır', () => {
  const users = {
    'oturumsuz kullanıcı': () => env.unauthenticatedContext(),
    'e-postası doğrulanmış kullanıcı': () =>
      env.authenticatedContext('u1', {
        email: 'u1@example.com',
        email_verified: true,
      }),
  };

  for (const [user, contextOf] of Object.entries(users)) {
    for (const [name, send] of Object.entries(requests)) {
      test(`${user}: ${name} reddedilir`, async () => {
        const db = contextOf().firestore();
        for (const path of closedPaths) {
          await assertFails(send(db, path));
        }
      });
    }
  }
});

// AU-13: the same requests pass without rules, so the rejections above come
// from the rules and not from a broken request.
describe('AU-13: aynı istekler kurallar kapalıyken geçer', () => {
  for (const [name, send] of Object.entries(requests)) {
    test(name, async () => {
      await env.withSecurityRulesDisabled(async (context) => {
        const db = context.firestore();
        for (const path of closedPaths) {
          await assertSucceeds(send(db, path));
        }
      });
    });
  }
});
