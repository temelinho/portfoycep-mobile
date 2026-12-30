import { after, before, beforeEach, describe } from 'node:test';

import { doc, getDoc } from 'firebase/firestore';

import {
  agentOf,
  allowed,
  dbOf,
  denied,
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
    'users/musteri': userOf('musteri'),
    'agents/danisman': agentOf(),
    'agents/ayrilan': agentOf({ status: 'left' }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger', { name: 'Kaya Emlak' }),
  });
});

describe('danışman kartını okuma', () => {
  allowed('oturum açan herkes okur', () =>
    getDoc(doc(dbOf(env, 'musteri'), 'agents/danisman')),
  );
  denied('oturumsuz okuma', () =>
    getDoc(
      doc(env.unauthenticatedContext().firestore(), 'agents/danisman'),
    ),
  );
});

describe('TS-28: danışmanın profili ve kartı birlikte değişir', () => {
  const change = (uid, user, card) =>
    send(dbOf(env, uid), {
      update: {
        ...(user && { 'users/danisman': { updatedAt: now(), ...user } }),
        ...(card && { 'agents/danisman': { updatedAt: now(), ...card } }),
      },
    });
  const changes = { fullName: 'Ayşe Demir', phone: '05551112233' };

  allowed('ikisi birlikte', () => change('danisman', changes, changes));
  denied('yalnızca kart', () => change('danisman', null, changes));
  denied('yalnızca profil', () => change('danisman', changes, null));
  denied('karta farklı ad yazma', () =>
    change('danisman', changes, { ...changes, fullName: 'Ayşe Kaya' }),
  );
  denied('kendi sayacını değiştirme', () =>
    change('danisman', changes, { ...changes, openPropertyCount: 5 }),
  );
  denied('kendi durumunu değiştirme', () =>
    change('danisman', changes, { ...changes, status: 'left' }),
  );
  denied('başkasının kartını değiştirme', () =>
    change('musteri', null, changes),
  );
});

describe('TS-20: ofis adı kartlarla birlikte değişir', () => {
  const rename = ({
    uid = 'sahip',
    id = 'danisman',
    card = 'Yeni Emlak',
    others = {},
  } = {}) =>
    send(dbOf(env, uid), {
      update: {
        [uid === 'sahip' ? 'offices/o1' : 'offices/o2']: {
          name: 'Yeni Emlak',
          updatedAt: now(),
        },
        [`agents/${id}`]: { officeName: card, updatedAt: now(), ...others },
      },
    });

  allowed('aynı ad', () => rename());
  denied('karta farklı ad yazma', () => rename({ card: 'Başka Emlak' }));
  denied('ayrılmış danışmanın kartı', () => rename({ id: 'ayrilan' }));
  denied('başka ofisin danışmanı', () => rename({ uid: 'diger' }));
  denied('sayacı da değiştirme', () =>
    rename({ others: { openPropertyCount: 0, phone: '05551112233' } }),
  );
});
