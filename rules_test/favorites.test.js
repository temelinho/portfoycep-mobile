import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

import {
  allowed,
  dbOf,
  denied,
  now,
  propertyOf,
  publishedOf,
  roleDocuments,
  seed,
  send,
  startEnvironment,
  userOf,
} from './support.js';

const live = '10000002';
const draft = '10000001';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

const favoriteOf = (userId, propertyId = live, changes = {}) => ({
  userId,
  propertyId,
  propertyTitle: publishedOf().title,
  createdAt: now(),
  ...changes,
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...roleDocuments(),
    'users/musteri': userOf('musteri'),
    'users/musteri2': userOf('musteri2'),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o9' }),
    [`properties/${draft}`]: propertyOf(),
    [`properties/${live}`]: publishedOf(),
    [`favorites/musteri2_${live}`]: favoriteOf('musteri2'),
  });
});

const db = (uid) => dbOf(env, uid);
const properties = (uid, ...conditions) =>
  getDocs(query(collection(db(uid), 'properties'), ...conditions));

describe('TS-57: ilan arama', () => {
  const published = where('status', '==', 'published');

  for (const uid of ['musteri', 'danisman']) {
    allowed(`${uid} yayındaki ilanları listeler`, () =>
      properties(uid, published, orderBy('publishedAt', 'desc')),
    );
  }
  allowed('filtre ve fiyat sıralaması', () =>
    properties(
      'musteri',
      published,
      where('transactionType', '==', 'for_sale'),
      where('price', '>=', 1),
      orderBy('price'),
    ),
  );
  denied('durum filtresi olmadan', () => properties('musteri'));
  denied('taslakları listeleme', () =>
    properties('musteri', where('status', '==', 'draft')),
  );
  denied('giriş yapmadan', () =>
    getDocs(query(collection(env.unauthenticatedContext().firestore(),
      'properties'), published)),
  );
});

describe('TS-58: favoriler', () => {
  const add = (uid, data = favoriteOf(uid), id = `${uid}_${live}`) =>
    send(db(uid), { set: { [`favorites/${id}`]: data } });

  allowed('müşteri yayındaki ilanı ekler', () => add('musteri'));
  denied('emlakçının eklemesi', () => add('danisman'));
  denied('başkası adına', () =>
    add('musteri', favoriteOf('musteri2', live), `musteri2_${live}`),
  );
  denied('kimliği ilanla uyuşmayan kayıt', () =>
    add('musteri', favoriteOf('musteri'), 'musteri_10000009'),
  );
  denied('yayında olmayan ilan', () =>
    add(
      'musteri',
      favoriteOf('musteri', draft, { propertyTitle: propertyOf().title }),
      `musteri_${draft}`,
    ),
  );
  denied('ilandan farklı başlık', () =>
    add('musteri', favoriteOf('musteri', live, { propertyTitle: 'Başka ad' })),
  );
  denied('fazladan alan', () =>
    add('musteri', favoriteOf('musteri', live, { note: 'x' })),
  );

  const get = (uid, id) => getDoc(doc(db(uid), `favorites/${id}`));
  allowed('kendi favorisini okur', () => get('musteri2', `musteri2_${live}`));
  allowed('favoride olmadığını öğrenir', () => get('musteri', `musteri_${live}`));
  denied('başkasının favorisini okuma', () => get('musteri', `musteri2_${live}`));

  const list = (uid, owner) =>
    getDocs(
      query(
        collection(db(uid), 'favorites'),
        where('userId', '==', owner),
        orderBy('createdAt', 'desc'),
      ),
    );
  allowed('kendi favorilerini listeler', () => list('musteri2', 'musteri2'));
  denied('başkasının favorilerini listeleme', () => list('musteri', 'musteri2'));

  const remove = (uid) =>
    send(db(uid), { remove: [`favorites/musteri2_${live}`] });
  allowed('sahibi siler', () => remove('musteri2'));
  denied('başkasının silmesi', () => remove('musteri'));
  denied('değiştirme', () =>
    send(db('musteri2'), {
      update: { [`favorites/musteri2_${live}`]: { propertyTitle: 'Yeni' } },
    }),
  );
});
