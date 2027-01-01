import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

import {
  agentOf,
  allowed,
  dbOf,
  denied,
  now,
  officeOf,
  propertyOf,
  publishedOf,
  roleDocuments,
  seed,
  send,
  startEnvironment,
  userOf,
} from './support.js';

const live = '10000002';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

const customerOf = (changes = {}) => ({
  officeId: 'o1',
  agentId: 'danisman',
  userId: null,
  fullName: 'Can Er',
  phone: '05351234567',
  email: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});
const noteOf = (changes = {}) => ({
  text: 'Merkezde 3+1 arıyor',
  createdBy: 'danisman',
  createdAt: now(),
  ...changes,
});
const requestOf = (customerId, changes = {}) => ({
  customerId,
  status: 'active',
  transactionType: 'for_sale',
  propertyType: 'apartment',
  cityId: '44',
  cityName: 'Malatya',
  districtId: null,
  districtName: null,
  minPrice: 3000000,
  maxPrice: 5000000,
  minBedrooms: 3,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...roleDocuments(),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'users/musteri': userOf('musteri'),
    'users/musteri2': userOf('musteri2'),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    'users/danisman2': userOf('danisman2', { role: 'agent', officeId: 'o1' }),
    'agents/danisman': agentOf({ openPropertyCount: 2 }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger'),
    [`properties/${live}`]: publishedOf(),
    'properties/10000001': propertyOf(),
    'customers/c1': customerOf(),
    'customers/c1/customer_notes/n1': noteOf(),
    'customer_requests/musteri_1': requestOf('musteri'),
    'customer_requests/musteri_2': requestOf('musteri', { status: 'paused' }),
    'customer_requests/musteri_3': requestOf('musteri', { status: 'closed' }),
    'customer_requests/musteri_4': requestOf('musteri', { maxPrice: 3500000 }),
  });
});

const db = (uid) => dbOf(env, uid);

describe('TS-80: müşteri kaydı ve notlar', () => {
  const add = (uid, changes = {}, id = 'yeni') =>
    send(db(uid), {
      set: { [`customers/${id}`]: customerOf({ agentId: uid, ...changes }) },
    });
  allowed('danışman müşteri ekler', () => add('danisman'));
  allowed('e-postayla', () => add('danisman', { email: 'can@example.com' }));
  allowed('uygulama kullanıcısını kendi kimliğiyle', () =>
    add('danisman', { userId: 'musteri' }, 'danisman_musteri'),
  );
  denied('uygulama kullanıcısını başka kimlikle', () =>
    add('danisman', { userId: 'musteri' }, 'yeni'),
  );
  denied('kullanıcı bilgisi olmadan onun kimliğiyle', () =>
    add('danisman', {}, 'danisman_musteri'),
  );
  denied('geçersiz telefon', () => add('danisman', { phone: '123' }));
  denied('geçersiz e-posta', () => add('danisman', { email: 'can' }));
  denied('başka danışman adına', () =>
    add('danisman', { agentId: 'danisman2' }),
  );
  denied('başka ofise', () => add('danisman', { officeId: 'o2' }));
  denied('ofis yöneticisinin eklemesi', () => add('sahip'));
  denied('müşterinin eklemesi', () => add('musteri'));

  const update = (uid, changes) =>
    send(db(uid), {
      update: { 'customers/c1': { updatedAt: now(), ...changes } },
    });
  allowed('danışman günceller', () =>
    update('danisman', { fullName: 'Can Eren' }),
  );
  denied('danışmanını değiştirme', () =>
    update('danisman', { agentId: 'danisman2' }),
  );
  denied('başka danışmanın güncellemesi', () =>
    update('danisman2', { fullName: 'Can Eren' }),
  );
  denied('ofis yöneticisinin güncellemesi', () =>
    update('sahip', { fullName: 'Can Eren' }),
  );
  denied('silme', () => send(db('danisman'), { remove: ['customers/c1'] }));

  const read = (uid, path = 'customers/c1') => getDoc(doc(db(uid), path));
  const note = 'customers/c1/customer_notes/n1';
  for (const uid of ['danisman', 'sahip']) {
    allowed(`${uid} kaydı okur`, () => read(uid));
    allowed(`${uid} notu okur`, () => read(uid, note));
  }
  for (const uid of ['danisman2', 'diger', 'musteri']) {
    denied(`${uid} kaydı okuyamaz`, () => read(uid));
    denied(`${uid} notu okuyamaz`, () => read(uid, note));
  }
  allowed('danışman kaydın olmadığını öğrenir', () =>
    read('danisman', 'customers/danisman_musteri'),
  );
  denied('başka danışmanın defterini yoklama', () =>
    read('danisman', 'customers/danisman2_musteri'),
  );

  const list = (uid, conditions) =>
    getDocs(
      query(
        collection(db(uid), 'customers'),
        ...Object.entries(conditions).map(([key, value]) =>
          where(key, '==', value),
        ),
        orderBy('fullName'),
      ),
    );
  allowed('danışman kendi defterini listeler', () =>
    list('danisman', { officeId: 'o1', agentId: 'danisman' }),
  );
  allowed('ofis yöneticisi ofisi listeler', () =>
    list('sahip', { officeId: 'o1' }),
  );
  denied('danışmanın bütün ofisi listelemesi', () =>
    list('danisman', { officeId: 'o1' }),
  );

  const addNote = (uid, changes = {}) =>
    send(db(uid), {
      set: {
        'customers/c1/customer_notes/yeni': noteOf({
          createdBy: uid,
          ...changes,
        }),
      },
    });
  allowed('danışman not ekler', () => addNote('danisman'));
  denied('boş not', () => addNote('danisman', { text: '' }));
  denied('ofis yöneticisinin notu', () => addNote('sahip'));
  denied('başka danışmanın notu', () => addNote('danisman2'));
  allowed('danışman notunu siler', () =>
    send(db('danisman'), { remove: [note] }),
  );
  denied('notu değiştirme', () =>
    send(db('danisman'), { update: { [note]: { text: 'Başka' } } }),
  );
});

describe('TS-81: müşteri talepleri', () => {
  const write = (uid, number, changes = {}, customerId = uid) =>
    send(db(uid), {
      set: {
        [`customer_requests/${customerId}_${number}`]: requestOf(
          customerId,
          changes,
        ),
      },
    });
  allowed('müşteri talep açar', () => write('musteri', 5));
  allowed('ilçeyle', () =>
    write('musteri', 5, {
      districtId: '44-battalgazi',
      districtName: 'Battalgazi',
    }),
  );
  allowed('kapatılmış talebin yerine', () => write('musteri', 3));
  denied('açık talebin üstüne yeni talep', () => write('musteri', 1));
  denied('BR-16: altıncı talep', () => write('musteri', 6));
  denied('başkası adına', () => write('musteri', 1, {}, 'musteri2'));
  denied('ters fiyat aralığı', () => write('musteri', 5, { minPrice: 9000000 }));
  denied('başka ilin ilçesi', () =>
    write('musteri', 5, { districtId: '34-kadikoy', districtName: 'Kadıköy' }),
  );
  denied('ad eklenmiş talep', () =>
    write('musteri', 5, { customerName: 'Can Er' }),
  );
  denied('danışmanın talebi', () => write('danisman', 1));

  const change = (uid, number, changes) =>
    send(db(uid), {
      update: {
        [`customer_requests/musteri_${number}`]: {
          updatedAt: now(),
          ...changes,
        },
      },
    });
  allowed('düzenleme', () => change('musteri', 1, { maxPrice: 6000000 }));
  allowed('duraklatma', () => change('musteri', 1, { status: 'paused' }));
  allowed('etkinleştirme', () => change('musteri', 2, { status: 'active' }));
  allowed('kapatma', () => change('musteri', 2, { status: 'closed' }));
  denied('kapatılmış talebi etkinleştirme', () =>
    change('musteri', 3, { status: 'active' }),
  );
  denied('başkasının talebini kapatma', () =>
    change('musteri2', 1, { status: 'closed' }),
  );

  const read = (uid, number) =>
    getDoc(doc(db(uid), `customer_requests/musteri_${number}`));
  allowed('müşteri duraklatılmış talebini okur', () => read('musteri', 2));
  allowed('müşteri boş yerini okur', () => read('musteri', 5));
  allowed('danışman etkin talebi okur', () => read('danisman', 1));
  allowed('ofis yöneticisi etkin talebi okur', () => read('sahip', 1));
  denied('danışman duraklatılmış talebi okuyamaz', () => read('danisman', 2));
  denied('başka müşteri okuyamaz', () => read('musteri2', 1));

  const matching = (uid, status = 'active') =>
    getDocs(
      query(
        collection(db(uid), 'customer_requests'),
        where('status', '==', status),
        where('transactionType', '==', 'for_sale'),
        where('propertyType', '==', 'apartment'),
        where('cityId', '==', '44'),
        where('minPrice', '<=', 4250000),
        orderBy('minPrice', 'desc'),
        limit(50),
      ),
    );
  allowed('danışman uyan talepleri arar', () => matching('danisman'));
  denied('danışman kapatılmış talepleri arayamaz', () =>
    matching('danisman', 'closed'),
  );
  denied('müşteri başkalarının taleplerini arayamaz', () =>
    matching('musteri'),
  );
  allowed('müşteri kendi taleplerini listeler', () =>
    getDocs(
      query(
        collection(db('musteri'), 'customer_requests'),
        where('customerId', '==', 'musteri'),
      ),
    ),
  );
});

describe('TS-82: uyan ilan bildirimi', () => {
  const notify = (
    uid,
    { number = 1, recipientId = 'musteri', sourceId = live } = {},
  ) =>
    send(db(uid), {
      set: {
        [`notifications/${sourceId}_request_matched${number}_${recipientId}`]: {
          recipientId,
          type: 'request_matched',
          sourceType: 'property',
          sourceId,
          params: {
            subject: publishedOf().title,
            startAt: null,
            amount: null,
          },
          actorId: uid,
          isRead: false,
          createdAt: now(),
        },
      },
    });
  allowed('AC-10: danışman uyan talebin sahibine bildirir', () =>
    notify('danisman'),
  );
  allowed('ofis yöneticisi bildirir', () => notify('sahip'));
  denied('başka danışmanın bildirmesi', () => notify('danisman2'));
  denied('uymayan fiyat', () => notify('danisman', { number: 4 }));
  denied('duraklatılmış talep', () => notify('danisman', { number: 2 }));
  denied('olmayan talep', () => notify('danisman', { number: 5 }));
  denied('talebi olmayan müşteri', () =>
    notify('danisman', { recipientId: 'musteri2' }),
  );
  denied('taslak ilan', () => notify('danisman', { sourceId: '10000001' }));
});
