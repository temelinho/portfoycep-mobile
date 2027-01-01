import { after, before, beforeEach, describe } from 'node:test';

import {
  collection,
  deleteDoc,
  doc,
  getCountFromServer,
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
    'offices/o1': officeOf('sahip'),
    'offices/o2': officeOf('diger', { name: 'Kaya Emlak' }),
    'owners/w1': ownerOf('sahip'),
    'owners/bagli': ownerOf('sahip', { userId: 'malsahibi' }),
    'owners/w2': ownerOf('diger', { officeId: 'o2' }),
    'invitations/i1': invitationOf(),
    'invitations/i2': invitationOf({ officeId: 'o2', officeName: 'Kaya Emlak' }),
    'invitations/kabul': invitationOf({ status: 'accepted' }),
    'invitations/ret': invitationOf({ status: 'rejected' }),
  });
});

describe('TS-21: davet gönderme', () => {
  const invite = (uid = 'sahip', changes = {}, others = {}) =>
    send(dbOf(env, uid), {
      set: { 'invitations/yeni': invitationOf(changes), ...others },
    });
  const owner = { role: 'property_owner', ownerId: 'w1' };

  allowed('danışman daveti', () => invite());
  allowed('mal sahibi daveti, var olan kayıtla', () => invite('sahip', owner));
  allowed('mal sahibi daveti, kaydıyla aynı işlemde (K26)', () =>
    invite(
      'sahip',
      { ...owner, ownerId: 'yeni' },
      { 'owners/yeni': ownerOf('sahip') },
    ),
  );

  denied('danışmanın göndermesi', () => invite('danisman'));
  denied('müşterinin göndermesi', () => invite('musteri'));
  denied('başka ofis adına', () =>
    invite('sahip', { officeId: 'o2', officeName: 'Kaya Emlak' }),
  );
  denied('sahte ofis adıyla', () =>
    invite('sahip', { officeName: 'Kaya Emlak' }),
  );
  denied('office_owner rolüyle', () => invite('sahip', { role: 'office_owner' }));
  denied('mal sahibi kaydı olmadan', () =>
    invite('sahip', { role: 'property_owner' }),
  );
  denied('olmayan mal sahibi kaydıyla', () =>
    invite('sahip', { ...owner, ownerId: 'yok' }),
  );
  denied('başka ofisin kaydıyla', () =>
    invite('sahip', { ...owner, ownerId: 'w2' }),
  );
  denied('bağlanmış kayıtla', () =>
    invite('sahip', { ...owner, ownerId: 'bagli' }),
  );
  denied('danışman davetinde mal sahibi kaydıyla', () =>
    invite('sahip', { ownerId: 'w1' }),
  );
  denied('kabul edilmiş durumda', () =>
    invite('sahip', { status: 'accepted' }),
  );
  denied('büyük harfli e-posta', () =>
    invite('sahip', { email: 'Musteri@example.com' }),
  );
  denied('hatalı e-posta', () => invite('sahip', { email: 'musteri' }));
  denied('fazla alan', () => invite('sahip', { note: 'x' }));
});

describe('mal sahibi kaydı', () => {
  const create = (uid, changes = {}) =>
    send(dbOf(env, uid), { set: { 'owners/yeni': ownerOf(uid, changes) } });

  allowed('ofis sahibi ekler', () => create('sahip'));
  allowed('danışman ekler', () => create('danisman'));
  denied('müşterinin eklemesi', () => create('musteri'));
  denied('başka ofise ekleme', () => create('sahip', { officeId: 'o2' }));
  denied('başkasının adıyla ekleme', () =>
    create('sahip', { createdBy: 'diger' }),
  );
  denied('hesaba bağlı olarak ekleme', () =>
    create('sahip', { userId: 'musteri' }),
  );
  denied('hatalı telefon', () => create('sahip', { phone: '0532' }));

  allowed('ofis sahibi kendi kaydını okur', () =>
    getDoc(doc(dbOf(env, 'sahip'), 'owners/w1')),
  );
  denied('başka ofisin kaydını okuma', () =>
    getDoc(doc(dbOf(env, 'sahip'), 'owners/w2')),
  );
  denied('müşterinin okuması', () =>
    getDoc(doc(dbOf(env, 'musteri'), 'owners/w1')),
  );
});

describe('TS-25: davet iptali', () => {
  const change = (uid, changes, id = 'i1') =>
    send(dbOf(env, uid), {
      update: { [`invitations/${id}`]: { updatedAt: now(), ...changes } },
    });
  const cancelled = { status: 'cancelled' };

  allowed('ofis sahibi bekleyen daveti iptal eder', () =>
    change('sahip', cancelled),
  );
  denied('başka ofisin daveti', () => change('sahip', cancelled, 'i2'));
  denied('kabul edilmiş davet', () => change('sahip', cancelled, 'kabul'));
  denied('reddedilmiş davet', () => change('sahip', cancelled, 'ret'));
  denied('danışmanın iptali', () => change('danisman', cancelled));
  denied('davet edilenin iptali', () => change('musteri', cancelled));
  denied('ofis sahibinin kabul etmesi', () =>
    change('sahip', { status: 'accepted' }),
  );
  denied('e-postayı değiştirme', () =>
    change('sahip', { ...cancelled, email: 'baska@example.com' }),
  );
  denied('silme', () => deleteDoc(doc(dbOf(env, 'sahip'), 'invitations/i1')));
});

describe('TS-20: ofis adı davetlerle birlikte değişir', () => {
  const rename = (name, invited = name, id = 'i1') =>
    send(dbOf(env, 'sahip'), {
      update: {
        'offices/o1': { name, updatedAt: now() },
        [`invitations/${id}`]: { officeName: invited, updatedAt: now() },
      },
    });

  allowed('aynı ad', () => rename('Yeni Emlak'));
  denied('davete farklı ad yazma', () => rename('Yeni Emlak', 'Başka Emlak'));
  denied('yanıtlanmış davet', () => rename('Yeni Emlak', undefined, 'kabul'));
});

describe('gönderilen davetleri listeleme', () => {
  const sent = (uid, officeId = 'o1') =>
    query(
      collection(dbOf(env, uid), 'invitations'),
      where('officeId', '==', officeId),
      where('status', '==', 'pending'),
    );

  allowed('ofis sahibi kendi davetlerini listeler', () =>
    getDocs(query(sent('sahip'), orderBy('createdAt', 'desc'))),
  );
  allowed('ofis sahibi bekleyenleri sayar', () =>
    getCountFromServer(sent('sahip')),
  );
  denied('başka ofisin davetleri', () => getDocs(sent('sahip', 'o2')));
  denied('danışmanın listelemesi', () => getDocs(sent('danisman')));
  denied('ofis süzgeci olmadan', () =>
    getDocs(collection(dbOf(env, 'sahip'), 'invitations')),
  );
});
