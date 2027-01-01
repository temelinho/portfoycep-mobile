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
  agentOf,
  allowed,
  dbOf,
  denied,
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

const live = '10000002';
const passive = '10000003';
const sold = '10000004';
const moved = '10000005';
const title = publishedOf().title;
const price = publishedOf().price;

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

const offerOf = (propertyId, changes = {}) => ({
  propertyId,
  propertyTitle: title,
  listPrice: price,
  officeId: 'o1',
  agentId: 'danisman',
  ownerId: 'w1',
  customerId: 'musteri',
  status: 'pending',
  amount: 3900000,
  eventCount: 1,
  closeReason: null,
  closedAt: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});
const eventOf = (changes = {}) => ({
  type: 'offer',
  amount: 3900000,
  actorId: 'musteri',
  actorRole: 'customer',
  note: null,
  createdAt: now(),
  ...changes,
});
const contactOf = (uid) => ({
  customerName: userOf(uid).fullName,
  customerPhone: userOf(uid).phone,
});

const pending = `${live}_musteri`;
const countered = `${live}_musteri2`;
const rejected = `${live}_musteri3`;
const inPassive = `${passive}_musteri`;
const inSold = `${sold}_musteri`;
const inMoved = `${moved}_musteri`;

beforeEach(async () => {
  await env.clearFirestore();
  const offer = (id, changes, event = {}) => {
    const [propertyId, customerId] = id.split('_');
    const data = offerOf(propertyId, { customerId, ...changes });
    return {
      [`offers/${id}`]: data,
      [`offers/${id}/offer_private/contact`]: contactOf(customerId),
      [`offers/${id}/offer_events/${data.eventCount}`]: eventOf({
        amount: data.amount,
        ...event,
      }),
    };
  };
  await seed(env, {
    ...roleDocuments(),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'users/musteri': userOf('musteri'),
    'users/musteri2': userOf('musteri2'),
    'users/musteri3': userOf('musteri3'),
    'users/yeni': userOf('yeni'),
    'users/malsahibi': userOf('malsahibi', {
      role: 'property_owner',
      ownerIds: ['w1'],
    }),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    'users/danisman2': userOf('danisman2', { role: 'agent', officeId: 'o1' }),
    'agents/danisman': agentOf({ openPropertyCount: 4 }),
    'agents/danisman2': agentOf({ openPropertyCount: 4 }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger'),
    'owners/w1': ownerOf('danisman', { userId: 'malsahibi' }),
    [`properties/${live}`]: publishedOf(),
    [`properties/${passive}`]: publishedOf({ status: 'passive' }),
    [`properties/${sold}`]: publishedOf({ status: 'sold', closedAt: now() }),
    [`properties/${moved}`]: publishedOf({ agentId: 'danisman2' }),
    'properties/10000001': propertyOf(),
    ...offer(pending),
    ...offer(
      countered,
      { status: 'countered', amount: 4050000, eventCount: 2 },
      { type: 'counter', actorId: 'danisman', actorRole: 'agent' },
    ),
    ...offer(rejected, {
      status: 'rejected',
      closeReason: 'agent',
      closedAt: now(),
      agentId: 'danisman2',
      eventCount: 2,
    }),
    ...offer(inPassive),
    ...offer(inSold),
    ...offer(inMoved),
  });
});

const db = (uid) => dbOf(env, uid);

describe('TS-71: teklif verme', () => {
  const make = (changes = {}, { uid = 'yeni', contact, event } = {}) => {
    const data = offerOf(live, { customerId: uid, ...changes });
    const id = `${data.propertyId}_${uid}`;
    return send(db(uid), {
      set: {
        [`offers/${id}`]: data,
        ...(contact !== null && {
          [`offers/${id}/offer_private/contact`]: contact ?? contactOf(uid),
        }),
        ...(event !== null && {
          [`offers/${id}/offer_events/1`]: eventOf({
            amount: data.amount,
            actorId: uid,
            ...event,
          }),
        }),
      },
    });
  };
  allowed('müşteri yayındaki ilana', () => make());
  allowed('notla', () => make({}, { event: { note: 'Peşin ödeyeceğim' } }));
  denied('hareket kaydı olmadan', () => make({}, { event: null }));
  denied('hareketteki tutar farklı', () =>
    make({}, { event: { amount: 1000 } }),
  );
  denied('iletişim bilgisi olmadan', () => make({}, { contact: null }));
  denied('sıfır tutar', () => make({ amount: 0 }));
  denied('kesirli tutar', () => make({ amount: 10.5 }));
  denied('pasif ilana', () => make({ propertyId: passive }));
  denied('satılmış ilana', () => make({ propertyId: sold }));
  denied('başkası adına', () => make({ customerId: 'musteri' }));
  denied('farklı ilan fiyatıyla', () => make({ listPrice: 1 }));
  denied('kabul edilmiş olarak', () => make({ status: 'accepted' }));
  denied('danışmanın teklif vermesi', () => make({}, { uid: 'danisman2' }));

  const again = (uid, id, count, changes = {}) =>
    send(db(uid), {
      update: {
        [`offers/${id}`]: {
          propertyTitle: title,
          listPrice: price,
          agentId: 'danisman',
          status: 'pending',
          amount: 4000000,
          eventCount: count,
          closeReason: null,
          closedAt: null,
          updatedAt: now(),
          ...changes,
        },
      },
      set: {
        [`offers/${id}/offer_events/${count}`]: eventOf({
          amount: 4000000,
          actorId: uid,
        }),
      },
    });
  allowed('BR-10: reddedilen tekliften sonra aynı belgede', () =>
    again('musteri3', rejected, 3),
  );
  denied('eski danışmanla yeniden', () =>
    again('musteri3', rejected, 3, { agentId: 'danisman2' }),
  );
  denied('hareket numarasını atlayarak', () =>
    again('musteri3', rejected, 4),
  );
  denied('BR-10: açık teklif varken', () => again('musteri', pending, 2));
});

const move = (uid, id, count, type, changes, event = {}) => {
  const amount = changes.amount ?? 3900000;
  return send(db(uid), {
    update: {
      [`offers/${id}`]: {
        eventCount: count,
        closeReason: null,
        closedAt: null,
        updatedAt: now(),
        ...changes,
      },
    },
    set: {
      [`offers/${id}/offer_events/${count}`]: eventOf({
        type,
        amount,
        actorId: uid,
        actorRole: userRole(uid),
        ...event,
      }),
    },
  });
};
const userRole = (uid) =>
  uid.startsWith('danisman')
    ? 'agent'
    : uid === 'sahip'
      ? 'office_owner'
      : uid === 'malsahibi'
        ? 'property_owner'
        : 'customer';
const closed = { closedAt: now() };

describe('TS-72: pazarlık', () => {
  const counter = (uid, id = pending, count = 2) =>
    move(uid, id, count, 'counter', { status: 'countered', amount: 4100000 });
  allowed('danışman karşı teklif verir', () => counter('danisman'));
  denied('BR-11: sırası gelmeden karşı teklif', () =>
    counter('danisman', countered, 3),
  );
  denied('müşterinin karşı teklifi', () => counter('musteri'));
  denied('başka danışmanın karşı teklifi', () => counter('danisman2'));
  denied('ofis yöneticisinin karşı teklifi', () => counter('sahip'));
  denied('AC-09: mal sahibinin karşı teklifi', () => counter('malsahibi'));

  const approve = (uid, amount = 4050000) =>
    move(uid, countered, 3, 'approve_counter', { status: 'pending', amount });
  allowed('müşteri karşı teklifi onaylar', () => approve('musteri2'));
  denied('onaylarken tutarı değiştirme', () => approve('musteri2', 100));
  denied('danışmanın kendi teklifini onaylaması', () => approve('danisman'));

  allowed('müşteri yeni tutar önerir', () =>
    move('musteri2', countered, 3, 'offer', {
      status: 'pending',
      amount: 4000000,
    }),
  );
  denied('BR-11: sırası gelmeden yeni tutar', () =>
    move('musteri', pending, 2, 'offer', { status: 'pending', amount: 1000 }),
  );

  const withdraw = (uid, id, count, amount) =>
    move(uid, id, count, 'withdraw', {
      status: 'withdrawn',
      ...closed,
      ...(amount && { amount }),
    });
  allowed('müşteri geri çeker', () => withdraw('musteri', pending, 2));
  allowed('müşteri karşı teklifte geri çeker', () =>
    withdraw('musteri2', countered, 3, 4050000),
  );
  denied('başkasının geri çekmesi', () => withdraw('yeni', pending, 2));

  const reject = (uid, note = 'Tutar çok düşük') =>
    move(
      uid,
      pending,
      2,
      'reject',
      { status: 'rejected', closeReason: 'agent', ...closed },
      { note },
    );
  allowed('danışman gerekçeyle reddeder', () => reject('danisman'));
  denied('gerekçesiz ret', () => reject('danisman', null));
  denied('AC-09: mal sahibinin reddi', () => reject('malsahibi'));
  denied('müşterinin reddi', () => reject('musteri'));

  denied('teklifsiz hareket kaydı', () =>
    send(db('musteri'), {
      set: { [`offers/${pending}/offer_events/2`]: eventOf() },
    }),
  );
  denied('geçmişi değiştirme', () =>
    send(db('musteri'), {
      update: { [`offers/${pending}/offer_events/1`]: { amount: 1 } },
    }),
  );
  denied('teklifi silme', () =>
    send(db('musteri'), { remove: [`offers/${pending}`] }),
  );
});

describe('TS-73: teklif okuma', () => {
  const read = (uid, path = pending) => getDoc(doc(db(uid), `offers/${path}`));
  const contact = `${pending}/offer_private/contact`;
  const event = `${pending}/offer_events/1`;
  for (const uid of ['musteri', 'danisman', 'sahip', 'malsahibi']) {
    allowed(`${uid} teklifi okur`, () => read(uid));
    allowed(`${uid} geçmişi okur`, () => read(uid, event));
  }
  for (const uid of ['musteri2', 'danisman2', 'diger']) {
    denied(`AC-08, AC-11: ${uid} teklifi okuyamaz`, () => read(uid));
    denied(`${uid} geçmişi okuyamaz`, () => read(uid, event));
  }
  for (const uid of ['musteri', 'danisman', 'sahip']) {
    allowed(`${uid} iletişimi okur`, () => read(uid, contact));
  }
  for (const uid of ['malsahibi', 'musteri2']) {
    denied(`${uid} iletişimi okuyamaz`, () => read(uid, contact));
  }
  allowed('müşteri kendi teklifinin olmadığını öğrenir', () =>
    read('yeni', `${live}_yeni`),
  );
  denied('başkasının teklifinin olmadığını öğrenemez', () =>
    read('musteri', `${live}_yeni`),
  );

  const list = (uid, conditions) =>
    getDocs(
      query(
        collection(db(uid), 'offers'),
        ...Object.entries(conditions).map(([key, value]) =>
          where(key, '==', value),
        ),
        where('status', 'in', ['pending', 'countered']),
        orderBy('updatedAt', 'desc'),
      ),
    );
  allowed('müşteri kendi tekliflerini listeler', () =>
    list('musteri', { customerId: 'musteri' }),
  );
  allowed('danışman kendi tekliflerini listeler', () =>
    list('danisman', { officeId: 'o1', agentId: 'danisman' }),
  );
  allowed('ofis yöneticisi ofisi listeler', () =>
    list('sahip', { officeId: 'o1' }),
  );
  allowed('mal sahibi mülkünün tekliflerini listeler', () =>
    list('malsahibi', { ownerId: 'w1' }),
  );
  denied('müşterinin ilandaki bütün teklifleri listelemesi', () =>
    list('musteri', { propertyId: live }),
  );
  denied('başka ofis', () => list('diger', { officeId: 'o1' }));
});

describe('TS-74: kabul, kapanış ve devir', () => {
  const accept = (
    uid,
    id = pending,
    {
      count = 2,
      amount = 3900000,
      property = id.split('_')[0],
      withOffer = true,
      withProperty = true,
      acceptedOfferId = id,
      revision = 2,
    } = {},
  ) =>
    send(db(uid), {
      update: {
        ...(withOffer && {
          [`offers/${id}`]: {
            status: 'accepted',
            amount,
            eventCount: count,
            closeReason: null,
            closedAt: now(),
            updatedAt: now(),
          },
        }),
        ...(withProperty && {
          [`properties/${property}`]: {
            status: 'sold',
            revision,
            closedAt: now(),
            acceptedOfferId,
            updatedAt: now(),
          },
          'agents/danisman': { openPropertyCount: 3, updatedAt: now() },
        }),
      },
      set: {
        ...(withOffer && {
          [`offers/${id}/offer_events/${count}`]: eventOf({
            type: 'accept',
            amount,
            actorId: uid,
            actorRole: userRole(uid),
          }),
        }),
        ...(withProperty && {
          [`activity_logs/${property}_${revision}`]: logOf(property, {
            oldValue: 'published',
            newValue: 'sold',
          }),
        }),
      },
    });
  allowed('AC-07: kabul ilanı kapatır', () => accept('danisman'));
  denied('ilanı kapatmadan kabul', () =>
    accept('danisman', pending, { withProperty: false }),
  );
  denied('teklifi kabul etmeden ilanı ona satma', () =>
    accept('danisman', pending, { withOffer: false }),
  );
  denied('ilanda başka teklif yazarken', () =>
    accept('danisman', pending, { acceptedOfferId: countered }),
  );
  denied('karşı teklif yanıtlanmadan', () =>
    accept('danisman', countered, { count: 3, amount: 4050000 }),
  );
  denied('BR-14: pasif ilanda', () => accept('danisman', inPassive));
  denied('AC-09: mal sahibinin kabulü', () => accept('malsahibi'));
  denied('müşterinin kabulü', () => accept('musteri'));

  const closeWith = (uid, id) =>
    send(db(uid), {
      update: {
        [`offers/${id}`]: {
          status: 'rejected',
          closeReason: 'property_closed',
          closedAt: now(),
          updatedAt: now(),
        },
      },
    });
  allowed('danışman satılan ilanın teklifini kapatır', () =>
    closeWith('danisman', inSold),
  );
  allowed('ofis yöneticisi satılan ilanın teklifini kapatır', () =>
    closeWith('sahip', inSold),
  );
  denied('yayındaki ilanın teklifini bu nedenle kapatma', () =>
    closeWith('danisman', pending),
  );

  const moveTo = (uid, id, agentId) =>
    send(db(uid), {
      update: { [`offers/${id}`]: { agentId, updatedAt: now() } },
    });
  allowed('BR-15: teklif yeni danışmana geçer', () =>
    moveTo('sahip', inMoved, 'danisman2'),
  );
  denied('ilanın danışmanı olmayan birine', () =>
    moveTo('sahip', pending, 'danisman2'),
  );
  denied('danışmanın devretmesi', () =>
    moveTo('danisman', inMoved, 'danisman2'),
  );
});

describe('TS-75: teklif bildirimleri', () => {
  const notify = (uid, id, type, recipientId, count, changes = {}) =>
    send(db(uid), {
      set: {
        [`notifications/${id}_${type}${count}_${recipientId}`]: {
          recipientId,
          type,
          sourceType: 'offer',
          sourceId: id,
          params: { subject: title, startAt: null, amount: 3900000 },
          actorId: uid,
          isRead: false,
          createdAt: now(),
          ...changes,
        },
      },
    });
  const params = { subject: title, startAt: null, amount: 4050000 };
  for (const recipient of ['danisman', 'w1']) {
    allowed(`müşteri teklifini bildirir: ${recipient}`, () =>
      notify('musteri', pending, 'offer_received', recipient, 1),
    );
  }
  for (const recipient of ['musteri2', 'w1']) {
    allowed(`danışman karşı teklifini bildirir: ${recipient}`, () =>
      notify('danisman', countered, 'offer_countered', recipient, 2, {
        params,
      }),
    );
  }
  denied('ilgisiz kişiye', () =>
    notify('danisman', countered, 'offer_countered', 'yeni', 2, { params }),
  );
  denied('olmamış kabul', () =>
    notify('danisman', pending, 'offer_accepted', 'musteri', 1),
  );
  denied('onaylanmamış karşı teklif', () =>
    notify('musteri', pending, 'offer_approved', 'danisman', 1),
  );
  denied('farklı tutarla', () =>
    notify('musteri', pending, 'offer_received', 'danisman', 1, { params }),
  );
});
