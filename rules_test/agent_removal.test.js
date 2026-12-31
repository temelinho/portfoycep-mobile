import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  limit,
  getCountFromServer,
  getDocs,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

import {
  agentOf,
  allowed,
  dbOf,
  denied,
  invitationOf,
  now,
  officeOf,
  roleDocuments,
  seed,
  send,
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
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    'users/ilanli': userOf('ilanli', { role: 'agent', officeId: 'o1' }),
    'agents/danisman': agentOf(),
    'agents/ilanli': agentOf({ openPropertyCount: 3 }),
    'invitations/kabul': invitationOf({
      status: 'accepted',
      respondedBy: 'danisman',
    }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger', { name: 'Kaya Emlak' }),
  });
});

describe('TS-26: danışmanı ofisten çıkarma', () => {
  // The two writes of the app. Each can be changed or left out (null).
  const remove = ({
    by = 'sahip',
    uid = 'danisman',
    user = {},
    card = {},
  } = {}) =>
    send(dbOf(env, by), {
      update: {
        ...(user && {
          [`users/${uid}`]: {
            role: 'customer',
            officeId: null,
            updatedAt: now(),
            ...user,
          },
        }),
        ...(card && {
          [`agents/${uid}`]: { status: 'left', updatedAt: now(), ...card },
        }),
      },
    });

  allowed('ofis sahibi çıkarır', () => remove());

  denied('başka ofisin sahibi', () => remove({ by: 'diger' }));
  denied('açık ilanı olan danışman (AC-12)', () => remove({ uid: 'ilanli' }));
  denied('açık ilanı olanın sayacını sıfırlayarak', () =>
    remove({ uid: 'ilanli', card: { openPropertyCount: 0 } }),
  );
  denied('kartı değiştirmeden', () => remove({ card: null }));
  denied('kullanıcıyı değiştirmeden', () => remove({ user: null }));
  denied('danışmanın kendini çıkarması', () => remove({ by: 'danisman' }));
  denied('danışmanın başkasını çıkarması', () => remove({ by: 'ilanli' }));
  denied('başka role geçirme', () =>
    remove({ user: { role: 'property_owner' } }),
  );
  denied('adını da değiştirme', () =>
    remove({ user: { fullName: 'Ayşe Demir' } }),
  );
  denied('başka ofise geçirme', () => remove({ user: { officeId: 'o2' } }));
});

describe('danışmanları listeleme', () => {
  const active = () =>
    query(
      collection(dbOf(env, 'sahip'), 'agents'),
      where('officeId', '==', 'o1'),
      where('status', '==', 'active'),
    );

  allowed('ada göre sıralı liste', () =>
    getDocs(query(active(), orderBy('fullName'))),
  );
  allowed('sayı', () => getCountFromServer(active()));
});

describe('danışmanın e-postasını kabul ettiği davetten bulma', () => {
  const emailOf = (reader) =>
    getDocs(
      query(
        collection(dbOf(env, reader), 'invitations'),
        where('officeId', '==', 'o1'),
        where('respondedBy', '==', 'danisman'),
        where('status', '==', 'accepted'),
        limit(1),
      ),
    );

  allowed('ofis sahibi bulur', () => emailOf('sahip'));
  denied('başka ofisin sahibi', () => emailOf('diger'));
  denied('ofisin başka danışmanı', () => emailOf('ilanli'));
});
