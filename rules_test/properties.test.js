import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  doc,
  getDoc,
  getDocs,
  increment,
  orderBy,
  query,
  where,
} from 'firebase/firestore';

import {
  agentOf,
  allowed,
  bytesOf,
  dbOf,
  denied,
  detailsOf,
  logOf,
  now,
  officeOf,
  ownerOf,
  propertyOf,
  publishedOf,
  roleDocuments,
  seed,
  send,
  startEnvironment,
  userOf,
} from './support.js';

const draft = '10000001';
const live = '10000002';
const paused = '10000003';
const sold = '10000004';
const ready = '10000005';
const other = '20000001';
const fresh = '10000009';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  const agent = (uid, officeId = 'o1') => ({
    [`users/${uid}`]: userOf(uid, { role: 'agent', officeId }),
    [`agents/${uid}`]: agentOf({ officeId, openPropertyCount: 4 }),
  });
  const details = (id) => ({
    [`properties/${id}/property_private/details`]: detailsOf(),
  });
  await seed(env, {
    ...roleDocuments(),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'users/musteri': userOf('musteri'),
    'users/malsahibi': userOf('malsahibi', {
      role: 'property_owner',
      ownerIds: ['w1'],
    }),
    ...agent('danisman'),
    ...agent('danisman2'),
    ...agent('yabanci', 'o2'),
    // Removed from the office; the closed property still has their id.
    'users/eski': userOf('eski', { accountType: 'agent' }),
    'agents/eski': agentOf({ status: 'left' }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger'),
    'owners/w1': ownerOf('danisman', { userId: 'malsahibi' }),
    'owners/w3': ownerOf('danisman2'),
    'owners/w2': ownerOf('yabanci', { officeId: 'o2' }),
    [`properties/${draft}`]: propertyOf(),
    ...details(draft),
    [`properties/${ready}`]: propertyOf({
      imageCount: 1,
      coverThumb: bytesOf(10),
    }),
    [`properties/${live}`]: publishedOf(),
    ...details(live),
    [`properties/${live}/property_images/0`]: { data: bytesOf(10), order: 0 },
    [`properties/${paused}`]: publishedOf({ status: 'passive' }),
    [`properties/${sold}`]: publishedOf({
      status: 'sold',
      agentId: 'eski',
      closedAt: now(),
    }),
    ...details(sold),
    [`properties/${other}`]: publishedOf({
      officeId: 'o2',
      agentId: 'yabanci',
      ownerId: 'w2',
    }),
    [`activity_logs/${live}_1`]: logOf(live),
  });
});

const db = (uid) => dbOf(env, uid);
const step = (by) => ({ openPropertyCount: increment(by), updatedAt: now() });

describe('TS-46: ilan oluşturma', () => {
  const create = (
    uid = 'danisman',
    changes = {},
    { count = 1, details = {}, id = fresh } = {},
  ) =>
    send(db(uid), {
      set: {
        [`properties/${id}`]: propertyOf({ agentId: uid, ...changes }),
        ...(details && {
          [`properties/${id}/property_private/details`]: detailsOf(details),
        }),
      },
      update: count ? { [`agents/${uid}`]: step(count) } : {},
    });

  allowed('danışman taslak oluşturur', () => create());
  allowed('arsada oda sayısı yoktur', () =>
    create('danisman', {
      propertyType: 'land',
      roomLayout: null,
      bedroomCount: 0,
    }),
  );
  denied('ofis yöneticisinin oluşturması', () => create('sahip'));
  denied('müşterinin oluşturması', () => create('musteri'));
  denied('başka danışman adına', () =>
    create('danisman', { agentId: 'danisman2' }),
  );
  denied('başka ofise', () => create('danisman', { officeId: 'o2' }));
  denied('başka ofisin mal sahibiyle', () =>
    create('danisman', { ownerId: 'w2' }),
  );
  denied('sayaç artmadan', () => create('danisman', {}, { count: 0 }));
  denied('sayaç iki artarak', () => create('danisman', {}, { count: 2 }));
  denied('gizli belge olmadan', () =>
    create('danisman', {}, { details: null }),
  );
  denied('sahte mal sahibi adıyla', () =>
    create('danisman', {}, { details: { ownerName: 'Başka Biri' } }),
  );
  denied('doğrudan yayında', () =>
    create('danisman', { status: 'published', publishedAt: now() }),
  );
  denied('ilan numarası 8 hane değilken', () =>
    create('danisman', {}, { id: 'ilan' }),
  );
  denied('sıfır fiyat', () => create('danisman', { price: 0 }));
  denied('kesirli fiyat', () => create('danisman', { price: 10.5 }));
  denied('kısa başlık', () => create('danisman', { title: 'Daire' }));
  denied('ile ait olmayan ilçe', () =>
    create('danisman', { districtId: '34-kadikoy' }),
  );
  denied('arsada oda sayısı', () =>
    create('danisman', { propertyType: 'land' }),
  );
  denied('fazla alan', () => create('danisman', { ownerPhone: 'x' }));
});

describe('TS-47: ilan düzenleme', () => {
  const edit = (uid, changes, { id = live, log, details } = {}) =>
    send(db(uid), {
      set: log
        ? {
            [`activity_logs/${id}_2`]: logOf(id, {
              actorId: uid,
              action: 'price',
              oldValue: 4250000,
              newValue: changes.price,
              ...log,
            }),
          }
        : {},
      update: {
        [`properties/${id}`]: { ...changes, updatedAt: now() },
        ...(details && {
          [`properties/${id}/property_private/details`]: {
            ...details,
            updatedAt: now(),
          },
        }),
      },
    });
  const title = { title: 'Yeni başlıklı daire' };
  const price = { price: 4000000, revision: 2 };

  allowed('danışman kendi ilanını', () => edit('danisman', title));
  allowed('ofis yöneticisi ofisindeki ilanı', () => edit('sahip', title));
  allowed('fiyat, işlem kaydıyla', () => edit('danisman', price, { log: {} }));
  allowed('adres ve not', () =>
    edit('danisman', title, {
      details: { address: 'Yeni Mahalle No: 7', internalNote: 'Anahtar ofiste' },
    }),
  );
  allowed('taslakta mal sahibi', () =>
    edit(
      'danisman',
      { ownerId: 'w3' },
      { id: draft, details: { ownerName: 'Hasan Kaya' } },
    ),
  );

  denied('AC-05: başka danışmanın ilanını', () => edit('danisman2', title));
  denied('başka ofisin yöneticisi', () => edit('diger', title));
  denied('mal sahibinin düzenlemesi', () => edit('malsahibi', title));
  denied('fiyat, kayıtsız', () => edit('danisman', price));
  denied('fiyat, revision artmadan', () =>
    edit('danisman', { price: 4000000 }, { log: {} }),
  );
  denied('fiyat, yanlış kayıtla', () =>
    edit('danisman', price, { log: { newValue: 1 } }),
  );
  denied('fiyat, başkasının adıyla kayıtla', () =>
    edit('danisman', price, { log: { actorName: 'Başka Biri' } }),
  );
  denied('yayındayken mal sahibi', () => edit('danisman', { ownerId: 'w3' }));
  denied('kapanmış ilanı', () => edit('sahip', title, { id: sold }));
  denied('danışmanı düzenleme yoluyla', () =>
    edit('danisman', { agentId: 'danisman2' }),
  );
});

const change = (uid, id, from, to, revision, extra = {}, others = {}) =>
  send(db(uid), {
    set: {
      [`activity_logs/${id}_${revision}`]: logOf(id, {
        actorId: uid,
        oldValue: from,
        newValue: to,
        note: others.note ?? null,
      }),
    },
    update: {
      [`properties/${id}`]: { status: to, revision, updatedAt: now(), ...extra },
      ...(others.count && {
        [`agents/${others.agent ?? 'danisman'}`]: step(others.count),
      }),
    },
  });

describe('TS-48: ilan durumu', () => {
  const publish = { publishedAt: now() };
  const closed = { closedAt: now() };

  allowed('taslak yayına alınır', () =>
    change('danisman', ready, 'draft', 'published', 1, publish),
  );
  allowed('ofis yöneticisi pasife çeker', () =>
    change('sahip', live, 'published', 'passive', 2),
  );
  allowed('pasif ilan yayına döner', () =>
    change('danisman', paused, 'passive', 'published', 2),
  );
  allowed('satıldı, sayaç düşer', () =>
    change('danisman', live, 'published', 'sold', 2, closed, { count: -1 }),
  );

  denied('AC-04: fotoğrafsız yayın', () =>
    change('danisman', draft, 'draft', 'published', 1, publish),
  );
  denied('satılık ilan kiralandı yapılamaz', () =>
    change('danisman', live, 'published', 'rented', 2, closed, { count: -1 }),
  );
  denied('satıldı, sayaç düşmeden', () =>
    change('danisman', live, 'published', 'sold', 2, closed),
  );
  denied('taslak doğrudan satıldı', () =>
    change('danisman', ready, 'draft', 'sold', 1, closed, { count: -1 }),
  );
  denied('pasif ilan doğrudan satıldı', () =>
    change('danisman', paused, 'passive', 'sold', 2, closed, { count: -1 }),
  );
  denied('yayındaki ilan taslağa dönemez', () =>
    change('danisman', live, 'published', 'draft', 2),
  );
  denied('başka danışman', () =>
    change('danisman2', live, 'published', 'passive', 2),
  );
  denied('işlem kaydı olmadan', () =>
    send(db('danisman'), {
      update: {
        [`properties/${live}`]: {
          status: 'passive',
          revision: 2,
          updatedAt: now(),
        },
      },
    }),
  );

  describe('yeniden açma', () => {
    beforeEach(() =>
      seed(env, {
        [`properties/${sold}`]: publishedOf({
          status: 'sold',
          closedAt: now(),
        }),
      }),
    );
    const reopen = (note, count = 1) =>
      change('danisman', sold, 'sold', 'published', 2, { closedAt: null }, {
        note,
        count,
      });

    allowed('gerekçeyle', () => reopen('Alıcı vazgeçti'));
    denied('gerekçesiz', () => reopen(null));
    denied('sayaç artmadan', () => reopen('Alıcı vazgeçti', 0));
  });

  denied('ayrılmış danışmanın ilanı yeniden açılamaz', () =>
    change('sahip', sold, 'sold', 'published', 2, { closedAt: null }, {
      note: 'Alıcı vazgeçti',
      count: 1,
      agent: 'eski',
    }),
  );
});

describe('TS-48: taslak silme', () => {
  const remove = (uid, id, count = -1) =>
    send(db(uid), {
      remove: [
        `properties/${id}`,
        `properties/${id}/property_private/details`,
      ],
      update: count ? { 'agents/danisman': step(count) } : {},
    });
  allowed('danışman', () => remove('danisman', draft));
  allowed('ofis yöneticisi', () => remove('sahip', draft));
  denied('başka danışman', () => remove('danisman2', draft));
  denied('yayınlanmış ilan', () => remove('danisman', live));
  denied('sayaç düşmeden', () => remove('danisman', draft, 0));
});

describe('TS-49: okuma', () => {
  const read = (uid, path) => getDoc(doc(db(uid), path));
  const list = (uid, ...filters) =>
    getDocs(
      query(
        collection(db(uid), 'properties'),
        ...filters,
        orderBy('updatedAt', 'desc'),
      ),
    );
  const details = (id) => `properties/${id}/property_private/details`;

  allowed('müşteri yayındaki ilanı', () => read('musteri', `properties/${live}`));
  allowed('müşteri fotoğrafları', () =>
    getDocs(collection(db('musteri'), `properties/${live}/property_images`)),
  );
  allowed('olmayan ilan numarası', () =>
    read('musteri', 'properties/99999999'),
  );
  allowed('mal sahibi kendi taslağını', () =>
    read('malsahibi', `properties/${draft}`),
  );
  allowed('yönetenler gizli belgeyi', async () => {
    await read('danisman', details(live));
    await read('sahip', details(live));
  });
  allowed('danışmanın listesi', () =>
    list(
      'danisman',
      where('agentId', '==', 'danisman'),
      where('officeId', '==', 'o1'),
    ),
  );
  allowed('ofisin listesi', () => list('sahip', where('officeId', '==', 'o1')));
  allowed('mal sahibinin listesi', () =>
    list('malsahibi', where('ownerId', '==', 'w1')),
  );
  allowed('yayındaki ilanlar', () =>
    list('musteri', where('status', '==', 'published')),
  );

  denied('müşteri taslağı', () => read('musteri', `properties/${draft}`));
  denied('müşteri gizli belgeyi', () => read('musteri', details(live)));
  denied('mal sahibi gizli belgeyi', () => read('malsahibi', details(live)));
  denied('başka ofisin yöneticisi gizli belgeyi', () =>
    read('diger', details(live)),
  );
  denied('ayrılan danışman eski ilanının adresini', () =>
    read('eski', details(sold)),
  );
  denied('müşteri bütün ilanları', () => list('musteri'));
  denied('danışman ofisin bütün ilanlarını', () =>
    list('danisman', where('officeId', '==', 'o1')),
  );
  denied('mal sahibi başkasının mülklerini', () =>
    list('malsahibi', where('ownerId', '==', 'w3')),
  );
});

describe('TS-50: fotoğraflar', () => {
  const add = (
    uid,
    { id = draft, image = '0', size = 200 * 1024, order = 0, count = 1 } = {},
  ) =>
    send(db(uid), {
      set: {
        [`properties/${id}/property_images/${image}`]: {
          data: bytesOf(size),
          order,
        },
      },
      update: {
        [`properties/${id}`]: {
          imageCount: count,
          coverThumb: bytesOf(20 * 1024),
          updatedAt: now(),
        },
      },
    });
  const clear = (id) =>
    send(db('danisman'), {
      remove: [`properties/${id}/property_images/0`],
      update: {
        [`properties/${id}`]: {
          imageCount: 0,
          coverThumb: null,
          updatedAt: now(),
        },
      },
    });

  allowed('danışman ekler', () => add('danisman'));
  allowed('ofis yöneticisi ekler', () => add('sahip'));
  allowed('taslaktan son fotoğraf silinir', () => clear(ready));
  denied('başka danışman', () => add('danisman2'));
  denied('200 KB üstü', () => add('danisman', { size: 200 * 1024 + 1 }));
  denied('on birinci kimlik', () => add('danisman', { image: '10' }));
  denied('on birinci fotoğraf sayısı', () => add('danisman', { count: 11 }));
  denied('sıra dışı değer', () => add('danisman', { order: 10 }));
  denied('kapanmış ilana', () => add('sahip', { id: sold }));
  denied('yayındaki ilanın son fotoğrafını silme', () => clear(live));
});

describe('TS-51: devir ve işlem kaydı', () => {
  const transfer = (uid, to, { revision = 2, counts = true } = {}) =>
    send(db(uid), {
      set: {
        [`activity_logs/${live}_${revision}`]: logOf(live, {
          actorId: uid,
          action: 'agentId',
          oldValue: 'danisman',
          newValue: to,
        }),
      },
      update: {
        [`properties/${live}`]: { agentId: to, revision, updatedAt: now() },
        ...(counts && {
          'agents/danisman': step(-1),
          [`agents/${to}`]: step(1),
        }),
      },
    });

  allowed('ofis yöneticisi devreder', () => transfer('sahip', 'danisman2'));
  denied('danışmanın devretmesi', () => transfer('danisman', 'danisman2'));
  denied('başka ofisin danışmanına', () => transfer('sahip', 'yabanci'));
  denied('ayrılmış danışmana', () => transfer('sahip', 'eski'));
  denied('sayaçlar değişmeden', () =>
    transfer('sahip', 'danisman2', { counts: false }),
  );

  const log = `activity_logs/${live}_1`;
  const logs = (uid, officeId) =>
    getDocs(
      query(
        collection(db(uid), 'activity_logs'),
        where('officeId', '==', officeId),
        where('targetId', '==', live),
        orderBy('createdAt', 'desc'),
      ),
    );
  allowed('ofis yöneticisi kaydı okur', () => logs('sahip', 'o1'));
  denied('danışmanın okuması', () => logs('danisman', 'o1'));
  denied('başka ofisin yöneticisi', () => logs('diger', 'o1'));
  denied('BR-17: değiştirme', () =>
    send(db('sahip'), { update: { [log]: { note: 'değişti' } } }),
  );
  denied('BR-17: silme', () => send(db('sahip'), { remove: [log] }));
  denied('değişiklik olmadan kayıt', () =>
    send(db('danisman'), {
      set: { [`activity_logs/${live}_2`]: logOf(live) },
    }),
  );
});

describe('TS-52: mal sahibi kaydı', () => {
  const edit = (uid, id = 'w1', changes = {}) =>
    send(db(uid), {
      update: {
        [`owners/${id}`]: {
          fullName: 'Hasan Kayaoğlu',
          phone: '05339999999',
          updatedAt: now(),
          ...changes,
        },
      },
    });
  const list = (uid, ...filters) =>
    getDocs(
      query(collection(db(uid), 'owners'), ...filters, orderBy('fullName')),
    );

  allowed('danışman kendi eklediğini düzenler', () => edit('danisman'));
  allowed('ofis yöneticisi düzenler', () => edit('sahip'));
  denied('başkasının eklediği kayıt', () => edit('danisman2'));
  denied('bağlı hesabın değiştirilmesi', () =>
    edit('danisman', 'w1', { userId: null }),
  );
  denied('hatalı telefon', () => edit('danisman', 'w1', { phone: '0533' }));
  allowed('danışman kendi kayıtlarını listeler', () =>
    list(
      'danisman',
      where('officeId', '==', 'o1'),
      where('createdBy', '==', 'danisman'),
    ),
  );
  denied('danışman ofisin bütün kayıtlarını listeler', () =>
    list('danisman', where('officeId', '==', 'o1')),
  );

  // The name on the open properties changes in the same request.
  allowed('ad, ilanların gizli belgesiyle birlikte değişir', () =>
    send(db('danisman'), {
      update: {
        'owners/w1': {
          fullName: 'Hasan Kayaoğlu',
          phone: '05339999999',
          updatedAt: now(),
        },
        [`properties/${live}/property_private/details`]: {
          ownerName: 'Hasan Kayaoğlu',
          ownerPhone: '05339999999',
          updatedAt: now(),
        },
      },
    }),
  );
});
