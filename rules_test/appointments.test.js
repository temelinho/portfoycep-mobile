import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  Timestamp,
  where,
} from 'firebase/firestore';

import {
  agentOf,
  allowed,
  dbOf,
  denied,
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
const draft = '10000001';
const sold = '10000004';
const moved = '10000005';

let env;

before(async () => (env = await startEnvironment()));
after(() => env?.cleanup());

// 11.00 UTC is 14.00 in Turkey.
const at = (days, hour = 11, minute = 0) => {
  const time = new Date();
  time.setUTCDate(time.getUTCDate() + days);
  time.setUTCHours(hour, minute, 0, 0);
  return Timestamp.fromDate(time);
};
const slotId = (agentId, startAt) =>
  `${agentId}_${Math.floor(startAt.toMillis() / 3600000)}`;
const slotOf = (appointmentId, startAt, agentId = 'danisman') => ({
  agentId,
  appointmentId,
  startAt,
});

const appointmentOf = (changes = {}) => ({
  propertyId: live,
  propertyTitle: publishedOf().title,
  officeId: 'o1',
  agentId: 'danisman',
  ownerId: 'w1',
  customerId: 'musteri',
  customerRecordId: null,
  startAt: at(3),
  status: 'pending',
  closeReason: null,
  closedBy: null,
  createdAt: now(),
  updatedAt: now(),
  ...changes,
});
const contactOf = (uid = 'musteri') => ({
  customerName: userOf(uid).fullName,
  customerPhone: userOf(uid).phone,
});

const busy = at(4);
const past = at(-2);

beforeEach(async () => {
  await env.clearFirestore();
  const appointment = (id, changes) => ({
    [`appointments/${id}`]: appointmentOf(changes),
    [`appointments/${id}/appointment_private/contact`]: contactOf(),
  });
  await seed(env, {
    ...roleDocuments(),
    'users/sahip': userOf('sahip', { role: 'office_owner', officeId: 'o1' }),
    'users/diger': userOf('diger', { role: 'office_owner', officeId: 'o2' }),
    'users/musteri': userOf('musteri'),
    'users/musteri2': userOf('musteri2'),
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
    [`properties/${draft}`]: propertyOf(),
    [`properties/${live}`]: publishedOf(),
    [`properties/${sold}`]: publishedOf({ status: 'sold', closedAt: now() }),
    [`properties/${moved}`]: publishedOf({ agentId: 'danisman2' }),
    ...appointment('bekleyen'),
    ...appointment('cakisan', { startAt: busy, customerId: 'musteri2' }),
    ...appointment('onayli', { startAt: busy, status: 'approved' }),
    [`appointment_slots/${slotId('danisman', busy)}`]: slotOf('onayli', busy),
    ...appointment('gecmis', { startAt: past, status: 'approved' }),
    [`appointment_slots/${slotId('danisman', past)}`]: slotOf('gecmis', past),
    ...appointment('gecmisBekleyen', { startAt: past }),
    ...appointment('kapanan', { propertyId: sold }),
    ...appointment('tasinan', { propertyId: moved }),
    ...appointment('tasinanOnayli', {
      propertyId: moved,
      startAt: at(6),
      status: 'approved',
    }),
    [`appointment_slots/${slotId('danisman', at(6))}`]: slotOf(
      'tasinanOnayli',
      at(6),
    ),
  });
});

const db = (uid) => dbOf(env, uid);

describe('TS-62: randevu isteme', () => {
  const request = (changes = {}, { uid = 'musteri', contact } = {}) =>
    send(db(uid), {
      set: {
        'appointments/yeni': appointmentOf({ customerId: uid, ...changes }),
        ...(contact !== null && {
          'appointments/yeni/appointment_private/contact':
            contact ?? contactOf(uid),
        }),
      },
    });

  allowed('müşteri geçerli saate ister', () => request());
  allowed('dolu saate de talep gelebilir (BR-09)', () =>
    request({ startAt: busy }),
  );
  allowed('ilk saat, 09.00', () => request({ startAt: at(3, 6) }));
  allowed('son saat, 17.00', () => request({ startAt: at(3, 14) }));
  denied('08.00', () => request({ startAt: at(3, 5) }));
  denied('18.00', () => request({ startAt: at(3, 15) }));
  denied('tam saat olmayan', () => request({ startAt: at(3, 11, 30) }));
  denied('geçmiş saat', () => request({ startAt: past }));
  denied('30 günden uzak', () => request({ startAt: at(32) }));
  denied('taslak ilan', () => request({ propertyId: draft }));
  denied('satılmış ilan', () => request({ propertyId: sold }));
  denied('başkası adına', () => request({ customerId: 'musteri2' }));
  denied('ilandan farklı danışman', () => request({ agentId: 'danisman2' }));
  denied('onaylı olarak', () => request({ status: 'approved' }));
  denied('iletişim bilgisi olmadan', () => request({}, { contact: null }));
  denied('başkasının iletişim bilgisiyle', () =>
    request(
      {},
      { contact: { customerName: 'Başka Kişi', customerPhone: '05000000000' } },
    ),
  );
  denied('mal sahibinin istemesi', () => request({}, { uid: 'malsahibi' }));
});

describe('TS-63: randevu kararı', () => {
  const change = (uid, id, data, { set = {}, remove = [] } = {}) =>
    send(db(uid), {
      set,
      update: { [`appointments/${id}`]: { updatedAt: now(), ...data } },
      remove,
    });
  const approve = (uid, id, startAt, { slot = true } = {}) =>
    change(
      uid,
      id,
      { status: 'approved' },
      {
        set: slot
          ? {
              [`appointment_slots/${slotId('danisman', startAt)}`]: slotOf(
                id,
                startAt,
              ),
            }
          : {},
      },
    );

  allowed('danışman onaylar', () => approve('danisman', 'bekleyen', at(3)));
  denied('AC-06: dolu saate ikinci onay', () =>
    approve('danisman', 'cakisan', busy),
  );
  denied('kilitsiz onay', () =>
    approve('danisman', 'bekleyen', at(3), { slot: false }),
  );
  denied('müşterinin onaylaması', () => approve('musteri', 'bekleyen', at(3)));
  denied('ofis yöneticisinin onaylaması', () =>
    approve('sahip', 'bekleyen', at(3)),
  );
  denied('başka danışmanın onaylaması', () =>
    approve('danisman2', 'bekleyen', at(3)),
  );
  denied('saati geçmiş talebin onayı', () =>
    approve('danisman', 'gecmisBekleyen', past),
  );
  denied('randevusuz saat kilidi', () =>
    send(db('danisman'), {
      set: {
        [`appointment_slots/${slotId('danisman', at(3))}`]: slotOf(
          'bekleyen',
          at(3),
        ),
      },
    }),
  );

  const close = (uid, id, status, reason = 'Uygun değilim', remove = []) =>
    change(
      uid,
      id,
      { status, closeReason: reason, closedBy: uid },
      { remove },
    );
  const lock = `appointment_slots/${slotId('danisman', busy)}`;

  allowed('danışman gerekçeyle reddeder', () =>
    close('danisman', 'bekleyen', 'rejected'),
  );
  denied('gerekçesiz ret', () =>
    close('danisman', 'bekleyen', 'rejected', null),
  );
  denied('müşterinin reddetmesi', () =>
    close('musteri', 'bekleyen', 'rejected'),
  );
  allowed('müşteri talebini iptal eder', () =>
    close('musteri', 'bekleyen', 'cancelled'),
  );
  allowed('müşteri onaylı randevuyu iptal eder, saat açılır', () =>
    close('musteri', 'onayli', 'cancelled', 'Gelemiyorum', [lock]),
  );
  allowed('danışman onaylı randevuyu iptal eder', () =>
    close('danisman', 'onayli', 'cancelled', 'Gelemiyorum', [lock]),
  );
  denied('saat kilidini bırakan iptal', () =>
    close('danisman', 'onayli', 'cancelled'),
  );
  denied('başka müşterinin iptali', () =>
    close('musteri2', 'bekleyen', 'cancelled'),
  );
  denied('saati geçmiş randevunun iptali', () =>
    close('musteri', 'gecmis', 'cancelled', 'Gelemedim', [
      `appointment_slots/${slotId('danisman', past)}`,
    ]),
  );
  denied('onaylı randevunun kilidini tek başına silme', () =>
    send(db('danisman'), { remove: [lock] }),
  );

  const complete = (uid, id, note) =>
    change(
      uid,
      id,
      { status: 'completed' },
      {
        set: note
          ? {
              [`appointments/${id}/appointment_private/result`]: {
                note,
                updatedAt: now(),
              },
            }
          : {},
      },
    );
  allowed('saati geçen randevu tamamlanır', () =>
    complete('danisman', 'gecmis', 'Müşteri beğendi'),
  );
  denied('saati gelmeden tamamlama', () => complete('danisman', 'onayli'));
  denied('müşterinin tamamlaması', () => complete('musteri', 'gecmis'));
  denied('saati değiştirme', () =>
    change('danisman', 'bekleyen', { startAt: at(5) }),
  );
});

describe('TS-64: randevu okuma', () => {
  const read = (uid, path = 'bekleyen') =>
    getDoc(doc(db(uid), `appointments/${path}`));
  const contact = 'bekleyen/appointment_private/contact';

  for (const uid of ['musteri', 'danisman', 'sahip', 'malsahibi']) {
    allowed(`${uid} randevuyu okur`, () => read(uid));
  }
  for (const uid of ['musteri2', 'danisman2', 'diger']) {
    denied(`AC-11: ${uid} randevuyu okuyamaz`, () => read(uid));
  }
  for (const uid of ['musteri', 'danisman', 'sahip']) {
    allowed(`${uid} iletişimi okur`, () => read(uid, contact));
  }
  for (const uid of ['malsahibi', 'musteri2', 'diger']) {
    denied(`${uid} iletişimi okuyamaz`, () => read(uid, contact));
  }
  denied('müşteri danışman notunu okuyamaz', () =>
    read('musteri', 'gecmis/appointment_private/result'),
  );

  const upcoming = (uid, conditions) =>
    getDocs(
      query(
        collection(db(uid), 'appointments'),
        ...Object.entries(conditions).map(([key, value]) =>
          where(key, '==', value),
        ),
        where('status', 'in', ['pending', 'approved']),
        where('startAt', '>', Timestamp.now()),
        orderBy('startAt'),
      ),
    );
  allowed('müşteri kendi randevularını listeler', () =>
    upcoming('musteri', { customerId: 'musteri' }),
  );
  allowed('danışman kendi randevularını listeler', () =>
    upcoming('danisman', { officeId: 'o1', agentId: 'danisman' }),
  );
  allowed('ofis yöneticisi ofisi listeler', () =>
    upcoming('sahip', { officeId: 'o1' }),
  );
  allowed('mal sahibi mülkünün randevularını listeler', () =>
    upcoming('malsahibi', { ownerId: 'w1' }),
  );
  denied('danışmanın bütün ofisi listelemesi', () =>
    upcoming('danisman', { officeId: 'o1' }),
  );
  denied('başka ofisi listeleme', () => upcoming('diger', { officeId: 'o1' }));
  allowed('müşteri danışmanın dolu saatlerini görür', () =>
    getDocs(
      query(
        collection(db('musteri'), 'appointment_slots'),
        where('agentId', '==', 'danisman'),
        where('startAt', '>', Timestamp.now()),
      ),
    ),
  );
});

describe('TS-65: ilan kapanışı ve devri', () => {
  const closeWith = (uid, id) =>
    send(db(uid), {
      update: {
        [`appointments/${id}`]: {
          status: 'cancelled',
          closeReason: 'property_closed',
          closedBy: uid,
          updatedAt: now(),
        },
      },
    });
  allowed('danışman satılan ilanın randevusunu kapatır', () =>
    closeWith('danisman', 'kapanan'),
  );
  allowed('ofis yöneticisi satılan ilanın randevusunu kapatır', () =>
    closeWith('sahip', 'kapanan'),
  );
  denied('yayındaki ilanın randevusunu bu nedenle kapatma', () =>
    closeWith('danisman', 'bekleyen'),
  );
  denied('müşterinin bu nedenle kapatması', () =>
    closeWith('musteri', 'kapanan'),
  );

  const move = (uid, id, agentId, writes = {}) =>
    send(db(uid), {
      ...writes,
      update: { [`appointments/${id}`]: { agentId, updatedAt: now() } },
    });
  const time = at(6);
  const locks = {
    set: {
      [`appointment_slots/${slotId('danisman2', time)}`]: slotOf(
        'tasinanOnayli',
        time,
        'danisman2',
      ),
    },
    remove: [`appointment_slots/${slotId('danisman', time)}`],
  };
  allowed('bekleyen randevu yeni danışmana geçer', () =>
    move('sahip', 'tasinan', 'danisman2'),
  );
  allowed('onaylı randevu kilidiyle geçer', () =>
    move('sahip', 'tasinanOnayli', 'danisman2', locks),
  );
  denied('kilitsiz geçiş', () => move('sahip', 'tasinanOnayli', 'danisman2'));
  denied('ilanın danışmanı olmayan birine', () =>
    move('sahip', 'bekleyen', 'danisman2'),
  );
  denied('danışmanın taşıması', () =>
    move('danisman', 'tasinan', 'danisman2'),
  );
});

describe('TS-66: bildirimler', () => {
  const title = publishedOf().title;
  const notificationOf = (changes = {}) => ({
    recipientId: 'danisman',
    type: 'appointment_requested',
    sourceType: 'appointment',
    sourceId: 'bekleyen',
    params: { subject: title, startAt: at(3), amount: null },
    actorId: 'musteri',
    isRead: false,
    createdAt: now(),
    ...changes,
  });
  const notify = (changes = {}, event = '', id) => {
    const data = notificationOf(changes);
    const name =
      id ?? `${data.sourceId}_${data.type}${event}_${data.recipientId}`;
    return send(db(data.actorId), { set: { [`notifications/${name}`]: data } });
  };
  const approved = {
    type: 'appointment_approved',
    sourceId: 'onayli',
    params: { subject: title, startAt: busy, amount: null },
    actorId: 'danisman',
    recipientId: 'musteri',
  };

  allowed('müşteri talebini danışmana bildirir', () => notify());
  allowed('danışman onayı müşteriye bildirir', () => notify(approved));
  denied('olmamış olay', () => notify({ ...approved, sourceId: 'bekleyen' }));
  denied('ilgisiz kişiye', () => notify({ recipientId: 'musteri2' }));
  denied('ilgisiz kişiden', () => notify({ actorId: 'musteri2' }));
  denied('başkası adına', () =>
    send(db('musteri2'), {
      set: {
        'notifications/bekleyen_appointment_requested_danisman':
          notificationOf(),
      },
    }),
  );
  denied('farklı başlıkla', () =>
    notify({ params: { subject: 'Kazandınız!', startAt: at(3), amount: null } }),
  );
  denied('olaydan üretilmemiş kimlikle', () => notify({}, '', 'rastgele'));

  const invitation = {
    type: 'invitation_accepted',
    sourceType: 'invitation',
    sourceId: 'd1',
    params: { subject: userOf('danisman').fullName, startAt: null, amount: null },
    actorId: 'danisman',
    recipientId: 'o1',
  };
  const withInvitation = async (run) => {
    await seed(env, {
      'invitations/d1': {
        officeId: 'o1',
        status: 'accepted',
        respondedBy: 'danisman',
      },
    });
    return run();
  };
  allowed('K56: davet yanıtı ofise bildirilir', () =>
    withInvitation(() => notify(invitation)),
  );
  denied('verilmemiş yanıt', () =>
    withInvitation(() => notify({ ...invitation, type: 'invitation_rejected' })),
  );

  const transfer = {
    type: 'property_transferred',
    sourceType: 'property',
    sourceId: moved,
    params: { subject: title, startAt: null, amount: null },
    actorId: 'sahip',
    recipientId: 'danisman2',
  };
  allowed('devir yeni danışmana bildirilir', () => notify(transfer, '1'));
  denied('devri danışmanın bildirmesi', () =>
    notify({ ...transfer, actorId: 'danisman' }, '1'),
  );

  const own = async (run) => {
    await seed(env, {
      'notifications/n1': notificationOf(),
      'notifications/n2': notificationOf({ recipientId: 'o1' }),
      'notifications/n3': notificationOf({ recipientId: 'w1' }),
    });
    return run();
  };
  const list = (uid, recipientId) =>
    getDocs(
      query(
        collection(db(uid), 'notifications'),
        where('recipientId', '==', recipientId),
        orderBy('createdAt', 'desc'),
      ),
    );
  allowed('kendi bildirimleri', () => own(() => list('danisman', 'danisman')));
  allowed('ofisin bildirimleri', () => own(() => list('sahip', 'o1')));
  allowed('mal sahibi kaydının bildirimleri', () =>
    own(() => list('malsahibi', 'w1')),
  );
  denied('başkasının bildirimleri', () =>
    own(() => list('musteri', 'danisman')),
  );
  denied('danışmanın ofis bildirimleri', () =>
    own(() => list('danisman', 'o1')),
  );

  const update = (uid, data) =>
    own(() => send(db(uid), { update: { 'notifications/n1': data } }));
  allowed('okundu yapma', () => update('danisman', { isRead: true }));
  denied('metni değiştirme', () =>
    update('danisman', { isRead: true, type: 'appointment_approved' }),
  );
  denied('başkasının okundu yapması', () => update('musteri', { isRead: true }));
  allowed('silme', () =>
    own(() => send(db('danisman'), { remove: ['notifications/n1'] })),
  );
  denied('başkasının silmesi', () =>
    own(() => send(db('musteri'), { remove: ['notifications/n1'] })),
  );
});
