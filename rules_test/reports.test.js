import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  getCountFromServer,
  getDocs,
  limit,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

import {
  allowed,
  dbOf,
  denied,
  now,
  officeOf,
  publishedOf,
  roleDocuments,
  seed,
  startEnvironment,
  userOf,
} from './support.js';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...roleDocuments(),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'users/musteri': userOf('musteri'),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger'),
    'properties/10000002': publishedOf({ status: 'sold', closedAt: now() }),
  });
});

const office = { officeId: 'o1' };
const own = { officeId: 'o1', agentId: 'danisman' };
const count = (uid, name, scope, ...rest) =>
  getCountFromServer(
    query(
      collection(dbOf(env, uid), name),
      ...Object.entries(scope).map(([key, value]) => where(key, '==', value)),
      ...rest,
    ),
  );
const reports = {
  appointments: () => [
    where('status', '==', 'completed'),
    where('startAt', '>=', new Date(0)),
  ],
  offers: () => [where('createdAt', '>=', new Date(0))],
  properties: () => [where('closedAt', '>=', new Date(0))],
};

describe('TS-88: rapor sorguları', () => {
  for (const [name, conditions] of Object.entries(reports)) {
    allowed(`${name}: ofis yöneticisi ofisini sayar`, () =>
      count('sahip', name, office, ...conditions()),
    );
    allowed(`${name}: ofis yöneticisi danışmanını sayar`, () =>
      count('sahip', name, own, ...conditions()),
    );
    allowed(`${name}: danışman kendini sayar`, () =>
      count('danisman', name, own, ...conditions()),
    );
    denied(`${name}: danışman bütün ofisi sayamaz`, () =>
      count('danisman', name, office, ...conditions()),
    );
    denied(`AC-11: ${name}: başka ofisin yöneticisi sayamaz`, () =>
      count('diger', name, office, ...conditions()),
    );
    denied(`${name}: müşteri sayamaz`, () =>
      count('musteri', name, office, ...conditions()),
    );
  }

  const logs = (uid) =>
    getDocs(
      query(
        collection(dbOf(env, uid), 'activity_logs'),
        where('officeId', '==', 'o1'),
        orderBy('createdAt', 'desc'),
        limit(20),
      ),
    );
  allowed('ofis yöneticisi son işlemleri okur', () => logs('sahip'));
  denied('danışman son işlemleri okuyamaz', () => logs('danisman'));
  denied('başka ofisin yöneticisi okuyamaz', () => logs('diger'));
});
