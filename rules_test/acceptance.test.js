import { after, before, beforeEach, describe } from 'node:test';

import {
  arrayUnion,
  collection,
  doc,
  getDoc,
  getDocs,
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
  ownerOf,
  roleDocuments,
  seed,
  send,
  startEnvironment,
  userOf,
} from './support.js';

const mailOf = (uid) => ({ email: `${uid}@example.com` });
const ownerRole = { role: 'property_owner' };

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await seed(env, {
    ...roleDocuments(),
    'users/musteri': userOf('musteri'),
    'users/aday': userOf('aday', { accountType: 'agent' }),
    'users/yonetici': userOf('yonetici', { accountType: 'office_owner' }),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/malsahibi': userOf('malsahibi', { ...ownerRole, ownerIds: ['w2'] }),
    // Removed from the office before; the card is still there.
    'users/ayrilan': userOf('ayrilan', {
      accountType: 'agent',
      invitationId: 'eski',
    }),
    'agents/ayrilan': agentOf({ status: 'left' }),
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger', { name: 'Kaya Emlak' }),
    'owners/w1': ownerOf('sahip'),
    'owners/w2': ownerOf('diger', { officeId: 'o2', userId: 'malsahibi' }),
    'owners/bosta': ownerOf('sahip'),
    'invitations/danisman': invitationOf(mailOf('aday')),
    'invitations/iptal': invitationOf({
      ...mailOf('aday'),
      status: 'cancelled',
    }),
    'invitations/kullanilmis': invitationOf({
      ...mailOf('aday'),
      status: 'accepted',
    }),
    // Invitations that do not fit the type of the account.
    'invitations/musteriye': invitationOf(),
    'invitations/yoneticiye': invitationOf(mailOf('yonetici')),
    'invitations/adayasahiplik': invitationOf({
      ...ownerRole,
      ...mailOf('aday'),
      ownerId: 'w1',
    }),
    'invitations/yoneticiyesahiplik': invitationOf({
      ...ownerRole,
      ...mailOf('yonetici'),
      ownerId: 'w1',
    }),
    'invitations/baskasi': invitationOf(mailOf('baskasi')),
    'invitations/sahibe': invitationOf({ ...ownerRole, ownerId: 'w1' }),
    'invitations/ikinci': invitationOf({
      ...ownerRole,
      ...mailOf('malsahibi'),
      ownerId: 'w1',
    }),
    'invitations/mscidan': invitationOf(mailOf('malsahibi')),
    'invitations/donus': invitationOf(mailOf('ayrilan')),
    'invitations/eski': invitationOf({
      ...mailOf('ayrilan'),
      status: 'accepted',
    }),
  });
});

const accepted = (uid) => ({
  status: 'accepted',
  respondedBy: uid,
  respondedAt: now(),
  updatedAt: now(),
});

describe('TS-22: davetleri okuma', () => {
  const waiting = (db, email) =>
    getDocs(
      query(
        collection(db, 'invitations'),
        where('email', '==', email),
        where('status', '==', 'pending'),
      ),
    );

  allowed('davet edilen kendi davetini okur', () =>
    getDoc(doc(dbOf(env, 'musteri'), 'invitations/sahibe')),
  );
  allowed('davet edilen kendi davetlerini listeler', () =>
    waiting(dbOf(env, 'musteri'), 'musteri@example.com'),
  );
  allowed('oturumdaki adres büyük harfli olabilir', () =>
    waiting(
      dbOf(env, 'musteri', { email: 'Musteri@Example.com' }),
      'musteri@example.com',
    ),
  );
  denied('doğrulanmamış e-posta', () =>
    waiting(
      dbOf(env, 'musteri', { email_verified: false }),
      'musteri@example.com',
    ),
  );
  denied('başkasının davetini okuma', () =>
    getDoc(doc(dbOf(env, 'musteri'), 'invitations/baskasi')),
  );
  denied('başkasının davetlerini listeleme', () =>
    waiting(dbOf(env, 'musteri'), 'baskasi@example.com'),
  );
  denied('süzgeçsiz liste', () =>
    getDocs(collection(dbOf(env, 'musteri'), 'invitations')),
  );
});

describe('TS-23: danışman davetinin kabulü', () => {
  // The three writes of the app. Each part can be changed or left out (null).
  const accept = ({
    uid = 'aday',
    id = 'danisman',
    user = {},
    card = {},
    answer = {},
    token = {},
  } = {}) =>
    send(dbOf(env, uid, token), {
      set: card === null ? {} : { [`agents/${uid}`]: agentOf(card) },
      update: {
        [`users/${uid}`]: {
          role: 'agent',
          officeId: 'o1',
          invitationId: id,
          updatedAt: now(),
          ...user,
        },
        ...(answer === null
          ? {}
          : { [`invitations/${id}`]: { ...accepted(uid), ...answer } }),
      },
    });

  allowed('danışman hesabı kabul eder (AC-03, TS-40)', () => accept());
  denied('müşteri hesabının kabulü (TS-40)', () =>
    accept({ uid: 'musteri', id: 'musteriye' }),
  );
  denied('ofis yöneticisi hesabının kabulü (TS-40)', () =>
    accept({ uid: 'yonetici', id: 'yoneticiye' }),
  );

  denied('doğrulanmamış e-posta', () =>
    accept({ token: { email_verified: false } }),
  );
  denied('farklı e-posta', () => accept({ id: 'baskasi' }));
  denied('iptal edilmiş davet', () => accept({ id: 'iptal' }));
  denied('kullanılmış davet', () => accept({ id: 'kullanilmis' }));
  denied('başka rol', () => accept({ user: { role: 'office_owner' } }));
  denied('başka ofis', () =>
    accept({
      user: { officeId: 'o2' },
      card: { officeId: 'o2', officeName: 'Kaya Emlak' },
    }),
  );
  denied('kart yazmadan', () => accept({ card: null }));
  denied('daveti kapatmadan', () => accept({ answer: null }));
  denied('daveti reddederek', () => accept({ answer: { status: 'rejected' } }));
  denied('karta başka ad yazarak', () =>
    accept({ card: { fullName: 'Ayşe Demir' } }),
  );
  denied('karta başka ofis adı yazarak', () =>
    accept({ card: { officeName: 'Kaya Emlak' } }),
  );
  denied('karta sıfırdan farklı sayaç yazarak', () =>
    accept({ card: { openPropertyCount: 1 } }),
  );
  denied('mal sahibi kaydı da ekleyerek', () =>
    accept({ user: { ownerIds: ['w1'] } }),
  );
  denied('mal sahibinin kabulü', () =>
    accept({ uid: 'malsahibi', id: 'mscidan' }),
  );
  denied('davetsiz kart oluşturma', () =>
    send(dbOf(env, 'aday'), { set: { 'agents/aday': agentOf() } }),
  );
});

describe('TS-27: çıkarılan danışmanın dönmesi (K27)', () => {
  const comeBack = (id) =>
    send(dbOf(env, 'ayrilan'), {
      update: {
        'users/ayrilan': {
          role: 'agent',
          officeId: 'o1',
          invitationId: id,
          updatedAt: now(),
        },
        'agents/ayrilan': {
          status: 'active',
          joinedAt: now(),
          updatedAt: now(),
        },
        [`invitations/${id}`]: accepted('ayrilan'),
      },
    });

  allowed('yeni davetle kartı yeniden etkinleşir', () => comeBack('donus'));
  denied('eski davetle dönme', () => comeBack('eski'));
  denied('davetsiz yeniden etkinleştirme', () =>
    send(dbOf(env, 'ayrilan'), {
      update: { 'agents/ayrilan': { status: 'active', updatedAt: now() } },
    }),
  );
  denied('eski ofisi okuma (AU-02)', () =>
    getDoc(doc(dbOf(env, 'ayrilan'), 'offices/o1')),
  );
});

describe('TS-24: mal sahibi davetinin kabulü', () => {
  const accept = ({
    uid = 'musteri',
    id = 'sahibe',
    ownerId = 'w1',
    ownerIds = [ownerId],
    link = true,
  } = {}) =>
    send(dbOf(env, uid), {
      update: {
        [`users/${uid}`]: {
          ...ownerRole,
          ownerIds,
          invitationId: id,
          updatedAt: now(),
        },
        [`invitations/${id}`]: accepted(uid),
        ...(link
          ? { [`owners/${ownerId}`]: { userId: uid, updatedAt: now() } }
          : {}),
      },
    });
  const second = { uid: 'malsahibi', id: 'ikinci' };

  allowed('müşteri hesabı mal sahibi olur (TS-41)', () => accept());
  denied('danışman hesabının kabulü (TS-41)', () =>
    accept({ uid: 'aday', id: 'adayasahiplik' }),
  );
  denied('ofis yöneticisi hesabının kabulü (TS-41)', () =>
    accept({ uid: 'yonetici', id: 'yoneticiyesahiplik' }),
  );
  allowed('mal sahibine ikinci ofisin kaydı eklenir (BR-02)', () =>
    accept({ ...second, ownerIds: ['w2', 'w1'] }),
  );
  denied('eski kaydı silme', () => accept({ ...second, ownerIds: ['w1'] }));
  denied('davette olmayan kayıt ekleme', () =>
    accept({ ownerId: 'bosta' }),
  );
  denied('davettekinin yanında başka kayıt ekleme', () =>
    accept({ ownerIds: ['w1', 'bosta'] }),
  );
  denied('bağlanmış kaydı alma', () => accept({ ownerId: 'w2' }));
  denied('kaydı bağlamadan', () => accept({ link: false }));
  denied('davetsiz kayıt bağlama', () =>
    send(dbOf(env, 'musteri'), {
      update: {
        'users/musteri': { ownerIds: arrayUnion('w1'), updatedAt: now() },
        'owners/w1': { userId: 'musteri', updatedAt: now() },
      },
    }),
  );
  denied('yalnızca kaydı bağlama', () =>
    send(dbOf(env, 'musteri'), {
      update: { 'owners/w1': { userId: 'musteri', updatedAt: now() } },
    }),
  );
  denied('danışman davetiyle mal sahibi olma', () =>
    accept({ id: 'musteriye' }),
  );
});

describe('TS-25: davetin reddi', () => {
  const reject = (uid, id, changes = {}, token = {}) =>
    send(dbOf(env, uid, token), {
      update: {
        [`invitations/${id}`]: {
          ...accepted(uid),
          status: 'rejected',
          ...changes,
        },
      },
    });

  allowed('davet edilen reddeder', () => reject('aday', 'danisman'));
  allowed('hesap türüne uymayan davet de reddedilir', () =>
    reject('musteri', 'musteriye'),
  );
  allowed('mal sahibi danışman davetini reddeder', () =>
    reject('malsahibi', 'mscidan'),
  );
  denied('başkasının davetini reddetme', () => reject('musteri', 'baskasi'));
  denied('doğrulanmamış e-posta', () =>
    reject('aday', 'danisman', {}, { email_verified: false }),
  );
  denied('başkası adına yanıtlama', () =>
    reject('aday', 'danisman', { respondedBy: 'sahip' }),
  );
  denied('yanıtlanmış daveti değiştirme', () =>
    reject('aday', 'kullanilmis'),
  );
  denied('davet edilenin iptal etmesi', () =>
    reject('aday', 'danisman', { status: 'cancelled' }),
  );
  denied('rolü değiştirmeden kabul etme', () =>
    reject('aday', 'danisman', { status: 'accepted' }),
  );
});

describe('TS-42: hesap türü olmayan eski hesap (K35)', () => {
  const asOld = async () => {
    const old = userOf('musteri');
    delete old.accountType;
    await seed(env, { 'users/musteri': old });
  };

  allowed('eski müşteri mal sahibi olur', async () => {
    await asOld();
    return send(dbOf(env, 'musteri'), {
      update: {
        'users/musteri': {
          ...ownerRole,
          ownerIds: ['w1'],
          invitationId: 'sahibe',
          updatedAt: now(),
        },
        'invitations/sahibe': accepted('musteri'),
        'owners/w1': { userId: 'musteri', updatedAt: now() },
      },
    });
  });
  denied('eski müşteri danışman olamaz', async () => {
    await asOld();
    return send(dbOf(env, 'musteri'), {
      set: { 'agents/musteri': agentOf() },
      update: {
        'users/musteri': {
          role: 'agent',
          officeId: 'o1',
          invitationId: 'musteriye',
          updatedAt: now(),
        },
        'invitations/musteriye': accepted('musteri'),
      },
    });
  });
});
