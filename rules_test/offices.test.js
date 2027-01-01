import { after, before, beforeEach, describe } from 'node:test';

import {
  Timestamp,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
} from 'firebase/firestore';

import {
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
    'users/yonetici': userOf('yonetici', { accountType: 'office_owner' }),
    'users/musteri': userOf('musteri'),
    'users/aday': userOf('aday', { accountType: 'agent' }),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    'users/malsahibi': userOf('malsahibi', { role: 'property_owner' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger'),
  });
});

describe('TS-19: ofis kurma', () => {
  // The two writes of the app; `office` and `user` change some fields.
  const found = ({
    uid = 'yonetici',
    id = 'yeni',
    office = {},
    user = {},
    db = dbOf(env, uid),
  } = {}) =>
    send(db, {
      set: { [`offices/${id}`]: officeOf(uid, office) },
      update: {
        [`users/${uid}`]: {
          role: 'office_owner',
          officeId: id,
          updatedAt: now(),
          ...user,
        },
      },
    });

  allowed('ofis yöneticisi hesabı ofis kurar (TS-39)', () => found());
  allowed('e-posta doğrulanmadan da kurulur', () =>
    found({ db: dbOf(env, 'yonetici', { email_verified: false }) }),
  );

  denied('yalnızca rolünü değiştirme', () =>
    send(dbOf(env, 'yonetici'), {
      update: {
        'users/yonetici': {
          role: 'office_owner',
          officeId: 'yeni',
          updatedAt: now(),
        },
      },
    }),
  );
  denied('yalnızca ofis yazma', () =>
    send(dbOf(env, 'yonetici'), { set: { 'offices/yeni': officeOf('yonetici') } }),
  );
  denied('var olan ofise sahip olma', () =>
    send(dbOf(env, 'yonetici'), {
      update: {
        'users/yonetici': {
          role: 'office_owner',
          officeId: 'o1',
          updatedAt: now(),
        },
      },
    }),
  );
  denied('var olan ofisin üstüne yazma', () => found({ id: 'o1' }));
  denied('başkası adına kurma', () => found({ office: { ownerId: 'sahip' } }));
  denied('danışman rolüyle kurma', () => found({ user: { role: 'agent' } }));
  denied('başka alanı da değiştirme', () =>
    found({ user: { ownerIds: ['w1'] } }),
  );
  denied('profil değişikliğiyle birleştirme', () =>
    found({ user: { fullName: 'Ayşe Demir' } }),
  );

  for (const uid of ['danisman', 'sahip', 'malsahibi', 'musteri', 'aday']) {
    denied(`${uid} hesabının kurması`, () => found({ uid }));
  }

  for (const [name, office] of Object.entries({
    'kısa ad': { name: 'Ab' },
    'uzun ad': { name: 'a'.repeat(61) },
    'boşlukla başlayan ad': { name: ' Yılmaz Emlak' },
    'hatalı telefon': { phone: '4221234567' },
    'kısa adres': { address: 'Malatya' },
    'uzun adres': { address: 'a'.repeat(201) },
    'hatalı il': { cityId: '4' },
    'başka ilin ilçesi': { districtId: '34-kadikoy' },
    'fazla alan': { note: 'x' },
    'cihaz saati': { createdAt: Timestamp.fromDate(new Date(2020, 0, 1)) },
  })) {
    denied(name, () => found({ office }));
  }
  allowed('sınırdaki değerler', () =>
    found({ office: { name: 'a'.repeat(60), address: 'a'.repeat(200) } }),
  );
});

describe('TS-20: ofis bilgileri', () => {
  const update = (uid, changes, id = 'o1') =>
    send(dbOf(env, uid), {
      update: { [`offices/${id}`]: { updatedAt: now(), ...changes } },
    });

  allowed('ofis sahibi kendi ofisini günceller', () =>
    update('sahip', {
      name: 'Yeni Emlak',
      phone: '08501234567',
      address: 'Atatürk Caddesi No: 2',
      cityId: '34',
      districtId: '34-kadikoy',
    }),
  );
  denied('başka ofisi güncelleme', () =>
    update('sahip', { name: 'Yeni Emlak' }, 'o2'),
  );
  denied('danışmanın güncellemesi', () =>
    update('danisman', { name: 'Yeni Emlak' }),
  );
  denied('sahibi değiştirme', () => update('sahip', { ownerId: 'diger' }));
  denied('oluşturma zamanını değiştirme', () =>
    update('sahip', { createdAt: now() }),
  );
  denied('sınır dışı ad', () => update('sahip', { name: 'Ab' }));
  denied('silme', () => deleteDoc(doc(dbOf(env, 'sahip'), 'offices/o1')));

  allowed('ofis sahibi ve danışman kendi ofisini okur', async () => {
    await getDoc(doc(dbOf(env, 'sahip'), 'offices/o1'));
    await getDoc(doc(dbOf(env, 'danisman'), 'offices/o1'));
  });
  denied('başka ofisi okuma', () =>
    getDoc(doc(dbOf(env, 'sahip'), 'offices/o2')),
  );
  denied('müşterinin okuması', () =>
    getDoc(doc(dbOf(env, 'yonetici'), 'offices/o1')),
  );
  denied('ofisleri listeleme', () =>
    getDocs(collection(dbOf(env, 'sahip'), 'offices')),
  );
});
