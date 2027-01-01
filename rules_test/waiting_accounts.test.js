import { after, before, beforeEach, describe } from 'node:test';

import { Timestamp } from 'firebase/firestore';

import {
  allowed,
  dbOf,
  denied,
  now,
  publishedOf,
  roleDocuments,
  seed,
  send,
  startEnvironment,
  userOf,
} from './support.js';

const live = '10000002';
const { title, price } = publishedOf();

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

// 11.00 UTC is 14.00 in Turkey.
const inThreeDays = () => {
  const time = new Date();
  time.setUTCDate(time.getUTCDate() + 3);
  time.setUTCHours(11, 0, 0, 0);
  return Timestamp.fromDate(time);
};

const parties = (uid) => ({
  propertyId: live,
  propertyTitle: title,
  officeId: 'o1',
  agentId: 'danisman',
  ownerId: 'w1',
  customerId: uid,
});
const contactOf = (uid) => ({
  customerName: userOf(uid).fullName,
  customerPhone: userOf(uid).phone,
});
const offerOf = (uid, changes = {}) => ({
  ...parties(uid),
  listPrice: price,
  status: 'pending',
  amount: 3900000,
  eventCount: 1,
  closeReason: null,
  closedAt: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});
const eventOf = (uid, changes = {}) => ({
  type: 'offer',
  amount: 3900000,
  actorId: uid,
  actorRole: 'customer',
  note: null,
  createdAt: now(),
  ...changes,
});
const requestOf = (uid, changes = {}) => ({
  customerId: uid,
  status: 'active',
  transactionType: 'for_sale',
  propertyType: 'apartment',
  cityId: '44',
  cityName: 'Malatya',
  districtId: null,
  districtName: null,
  minPrice: 0,
  maxPrice: 5000000,
  minBedrooms: 2,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});

const { accountType: _, ...withoutType } = userOf('eski');

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...roleDocuments(),
    'users/musteri': userOf('musteri'),
    'users/eski': withoutType,
    'users/aday': userOf('aday', { accountType: 'agent' }),
    'users/yonetici': userOf('yonetici', { accountType: 'office_owner' }),
    'users/danisman': userOf('danisman', { role: 'agent', officeId: 'o1' }),
    [`properties/${live}`]: publishedOf(),
  });
});

const db = (uid) => dbOf(env, uid);

const addFavorite = (uid) =>
  send(db(uid), {
    set: {
      [`favorites/${uid}_${live}`]: {
        userId: uid,
        propertyId: live,
        propertyTitle: title,
        createdAt: now(),
      },
    },
  });

const askAppointment = (uid) =>
  send(db(uid), {
    set: {
      'appointments/yeni': {
        ...parties(uid),
        customerRecordId: null,
        startAt: inThreeDays(),
        status: 'pending',
        closeReason: null,
        closedBy: null,
        createdAt: now(),
        updatedAt: now(),
      },
      'appointments/yeni/appointment_private/contact': contactOf(uid),
    },
  });

const makeOffer = (uid) =>
  send(db(uid), {
    set: {
      [`offers/${live}_${uid}`]: offerOf(uid),
      [`offers/${live}_${uid}/offer_private/contact`]: contactOf(uid),
      [`offers/${live}_${uid}/offer_events/1`]: eventOf(uid),
    },
  });

const openRequest = (uid) =>
  send(db(uid), { set: { [`customer_requests/${uid}_1`]: requestOf(uid) } });

describe('TS-91: müşteri işlemleri müşteri hesabı ister (BR-20)', () => {
  for (const [name, act] of [
    ['favori', addFavorite],
    ['randevu', askAppointment],
    ['teklif', makeOffer],
    ['talep', openRequest],
  ]) {
    allowed(`${name}: müşteri hesabı`, () => act('musteri'));
    allowed(`${name}: türü yazılmamış eski hesap (K35)`, () => act('eski'));
    denied(`${name}: davet bekleyen emlakçı`, () => act('aday'));
    denied(`${name}: ofisini kurmamış yönetici`, () => act('yonetici'));
    denied(`${name}: ofisteki emlakçı`, () => act('danisman'));
  }

  // K59: The same offer document is used again.
  const offerAgain = async (uid) => {
    const id = `${live}_${uid}`;
    await seed(env, {
      [`offers/${id}`]: offerOf(uid, { status: 'withdrawn', closedAt: now() }),
      [`offers/${id}/offer_private/contact`]: contactOf(uid),
    });
    return send(db(uid), {
      set: { [`offers/${id}/offer_events/2`]: eventOf(uid) },
      update: {
        [`offers/${id}`]: {
          status: 'pending',
          eventCount: 2,
          closedAt: null,
          updatedAt: now(),
        },
      },
    });
  };
  allowed('yeniden teklif: müşteri hesabı', () => offerAgain('musteri'));
  denied('yeniden teklif: davet bekleyen emlakçı', () => offerAgain('aday'));

  // K64: The place of a closed request is used again.
  const requestAgain = async (uid) => {
    await seed(env, {
      [`customer_requests/${uid}_1`]: requestOf(uid, { status: 'closed' }),
    });
    return openRequest(uid);
  };
  allowed('kapalı talebin yerine: müşteri hesabı', () =>
    requestAgain('musteri'),
  );
  denied('kapalı talebin yerine: davet bekleyen emlakçı', () =>
    requestAgain('aday'),
  );

  // Otherwise BR-18 would keep the agent out of every office.
  allowed('emlakçı eski teklifini geri çeker', async () => {
    const id = `${live}_aday`;
    await seed(env, { [`offers/${id}`]: offerOf('aday') });
    return send(db('aday'), {
      set: {
        [`offers/${id}/offer_events/2`]: eventOf('aday', { type: 'withdraw' }),
      },
      update: {
        [`offers/${id}`]: {
          status: 'withdrawn',
          eventCount: 2,
          closedAt: now(),
          updatedAt: now(),
        },
      },
    });
  });
});
