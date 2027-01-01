// Shared by the rule tests of the office module and later ones.
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes,
  doc,
  serverTimestamp,
  setDoc,
  writeBatch,
} from 'firebase/firestore';

const read = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');

// The permissions that are written to the real project as well.
export const roles = JSON.parse(read('../tool/seed/roles.json'));

export const startEnvironment = () =>
  initializeTestEnvironment({
    projectId: 'demo-portfoycep',
    firestore: { rules: read('../firestore.rules') },
  });

// Writes `{path: data}` without the rules.
export const seed = (env, documents) =>
  env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await Promise.all(
      Object.entries(documents).map(([path, data]) =>
        setDoc(doc(db, path), data),
      ),
    );
  });

export const roleDocuments = () =>
  Object.fromEntries(
    Object.entries(roles).map(([id, role]) => [`roles/${id}`, role]),
  );

export const now = serverTimestamp;

// Documents with the fields of docs/04-database-design.md. Tests change one
// field at a time, so a rejection can only come from that field (AU-13).
export const userOf = (uid, changes = {}) => ({
  fullName: 'Ayşe Yılmaz',
  email: `${uid}@example.com`,
  phone: '05321234567',
  role: 'customer',
  accountType: ['office_owner', 'agent'].includes(changes.role)
    ? changes.role
    : 'customer',
  officeId: null,
  invitationId: null,
  ownerIds: [],
  avatar: null,
  consentAt: now(),
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

export const officeOf = (ownerId, changes = {}) => ({
  name: 'Yılmaz Emlak',
  phone: '04221234567',
  address: 'İnönü Caddesi No: 1',
  cityId: '44',
  districtId: '44-battalgazi',
  ownerId,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

// Firestore of a signed-in user whose e-mail is `<uid>@example.com`.
export const dbOf = (env, uid, token = {}) =>
  env
    .authenticatedContext(uid, {
      email: `${uid}@example.com`,
      email_verified: true,
      ...token,
    })
    .firestore();

// Sends `{path: data}` in one request. `set` creates, `update` changes
// and `remove` is a list of paths.
export const send = (db, { set = {}, update = {}, remove = [] }) => {
  const batch = writeBatch(db);
  for (const [path, data] of Object.entries(set)) batch.set(doc(db, path), data);
  for (const [path, data] of Object.entries(update)) {
    batch.update(doc(db, path), data);
  }
  for (const path of remove) batch.delete(doc(db, path));
  return batch.commit();
};

export const allowed = (name, request) =>
  test(`geçer: ${name}`, () => assertSucceeds(request()));
export const denied = (name, request) =>
  test(`reddedilir: ${name}`, () => assertFails(request()));

export const invitationOf = (changes = {}) => ({
  officeId: 'o1',
  officeName: 'Yılmaz Emlak',
  email: 'musteri@example.com',
  role: 'agent',
  ownerId: null,
  status: 'pending',
  respondedBy: null,
  respondedAt: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

export const ownerOf = (createdBy, changes = {}) => ({
  officeId: 'o1',
  createdBy,
  fullName: 'Hasan Kaya',
  phone: '05331234567',
  userId: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

export const agentOf = (changes = {}) => ({
  officeId: 'o1',
  officeName: 'Yılmaz Emlak',
  fullName: 'Ayşe Yılmaz',
  phone: '05321234567',
  avatar: null,
  status: 'active',
  openPropertyCount: 0,
  joinedAt: now(),
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

export const bytesOf = (size) => Bytes.fromUint8Array(new Uint8Array(size));

export const propertyOf = (changes = {}) => ({
  officeId: 'o1',
  agentId: 'danisman',
  ownerId: 'w1',
  status: 'draft',
  transactionType: 'for_sale',
  propertyType: 'apartment',
  title: 'Merkezde 3+1 daire',
  description: 'Çarşıya yakın, geniş ve aydınlık daire.',
  price: 4250000,
  cityId: '44',
  cityName: 'Malatya',
  districtId: '44-battalgazi',
  districtName: 'Battalgazi',
  areaM2: 145,
  roomLayout: '3+1',
  bedroomCount: 3,
  featureIds: ['elevator'],
  coverThumb: null,
  imageCount: 0,
  revision: 0,
  acceptedOfferId: null,
  publishedAt: null,
  closedAt: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

// A property that was published before.
export const publishedOf = (changes = {}) =>
  propertyOf({
    status: 'published',
    coverThumb: bytesOf(100),
    imageCount: 1,
    revision: 1,
    publishedAt: now(),
    ...changes,
  });

export const detailsOf = (changes = {}) => ({
  address: 'Niyazi Mahallesi No: 5',
  ownerName: 'Hasan Kaya',
  ownerPhone: '05331234567',
  internalNote: null,
  updatedAt: now(),
  ...changes,
});

export const logOf = (targetId, changes = {}) => ({
  officeId: 'o1',
  actorId: 'danisman',
  actorName: 'Ayşe Yılmaz',
  action: 'status',
  targetType: 'property',
  targetId,
  oldValue: 'draft',
  newValue: 'published',
  note: null,
  createdAt: now(),
  ...changes,
});
