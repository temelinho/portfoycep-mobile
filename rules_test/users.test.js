import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Bytes,
  Timestamp,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  limit,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

const rulesFile = new URL('../firestore.rules', import.meta.url);

// Same fields as docs/04-database-design.md. Tests change one field at a time,
// so a rejection can only come from that field (AU-13).
const newUser = (changes = {}) => ({
  fullName: 'Ayşe Yılmaz',
  email: 'u1@example.com',
  phone: '05321234567',
  role: 'customer',
  accountType: 'customer',
  officeId: null,
  invitationId: null,
  ownerIds: [],
  avatar: null,
  consentAt: serverTimestamp(),
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...changes,
});

const without = (field) => {
  const data = newUser();
  delete data[field];
  return data;
};

const picture = (size) => Bytes.fromUint8Array(new Uint8Array(size));
const deviceTime = () => Timestamp.fromDate(new Date(2020, 0, 1));

let env;

// Firestore of a signed-in user whose e-mail is `<uid>@example.com`.
const dbOf = (uid, token = {}) =>
  env
    .authenticatedContext(uid, { email: `${uid}@example.com`, ...token })
    .firestore();

const create = (data, db = dbOf('u1'), id = 'u1') =>
  setDoc(doc(db, `users/${id}`), data);

const update = (changes, db = dbOf('u1'), id = 'u1') =>
  updateDoc(doc(db, `users/${id}`), {
    updatedAt: serverTimestamp(),
    ...changes,
  });

const allowed = (name, send) =>
  test(`geçer: ${name}`, () => assertSucceeds(send()));
const denied = (name, send) =>
  test(`reddedilir: ${name}`, () => assertFails(send()));

const seed = (id, changes) =>
  env.withSecurityRulesDisabled((context) =>
    create(newUser(changes), context.firestore(), id),
  );

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-portfoycep',
    firestore: { rules: readFileSync(rulesFile, 'utf8') },
  });
});

after(() => env?.cleanup());

beforeEach(() => env.clearFirestore());

describe('TS-01: yeni hesap her zaman müşteridir', () => {
  allowed('müşteri belgesi', () => create(newUser()));

  for (const role of ['office_owner', 'agent', 'property_owner', 'admin']) {
    denied(`${role} rolü`, () => create(newUser({ role })));
  }
  denied('dolu ofis', () => create(newUser({ officeId: 'o1' })));
  denied('dolu davet', () => create(newUser({ invitationId: 'i1' })));
  denied('dolu mal sahibi listesi', () =>
    create(newUser({ ownerIds: ['w1'] })),
  );
  denied('hazır fotoğraf', () => create(newUser({ avatar: picture(10) })));
  denied('tasarımda olmayan alan', () => create(newUser({ isAdmin: true })));
  for (const field of Object.keys(newUser())) {
    denied(`${field} alanı eksik`, () => create(without(field)));
  }
});

describe('TS-38: hesap türü kayıtta seçilir', () => {
  for (const accountType of ['office_owner', 'agent', 'customer']) {
    allowed(`${accountType} türü, müşteri rolüyle`, () =>
      create(newUser({ accountType })),
    );
    if (accountType === 'customer') continue;
    denied(`${accountType} türüne uyan rolle başlama`, () =>
      create(newUser({ accountType, role: accountType })),
    );
  }
  for (const accountType of ['property_owner', 'admin', '', null, 1]) {
    denied(`bilinmeyen tür: ${accountType}`, () =>
      create(newUser({ accountType })),
    );
  }
});

describe('TS-42: hesap türü sonradan değişmez (K34)', () => {
  beforeEach(() => seed('u1'));

  allowed('ad değiştirme', () => update({ fullName: 'Ayşe Demir' }));
  denied('türü değiştirme', () => update({ accountType: 'office_owner' }));
  denied('türü silme', () => update({ accountType: deleteField() }));
});

describe('TS-02: belge oturumdaki kişiye aittir', () => {
  allowed('oturumdaki e-posta', () => create(newUser()));
  allowed('büyük harfli adresin küçük harfle yazılması', () =>
    create(newUser(), dbOf('u1', { email: 'U1@Example.com' })),
  );

  denied('başka e-posta', () =>
    create(newUser({ email: 'u2@example.com' })),
  );
  denied('büyük harfle yazılmış e-posta', () =>
    create(newUser({ email: 'U1@example.com' })),
  );
  denied('başkasının kimliği', () => create(newUser(), dbOf('u1'), 'u2'));
  denied('oturumsuz', () =>
    create(newUser(), env.unauthenticatedContext().firestore()),
  );
});

describe('TS-03: kişi yalnızca kendi belgesini okur', () => {
  beforeEach(() =>
    Promise.all([seed('u1'), seed('u2', { email: 'u2@example.com' })]),
  );

  const read = (db, id) => getDoc(doc(db, `users/${id}`));

  allowed('kendi belgesi', () => read(dbOf('u1'), 'u1'));
  // The app must be able to learn that the registration is unfinished.
  allowed('kendi belgesi henüz yokken', () => read(dbOf('u3'), 'u3'));

  denied('başkasının belgesi', () => read(dbOf('u1'), 'u2'));
  denied('ofis sahibi başkasının belgesini', async () => {
    await seed('boss', { role: 'office_owner', officeId: 'o1' });
    return read(dbOf('boss'), 'u1');
  });
  denied('oturumsuz', () =>
    read(env.unauthenticatedContext().firestore(), 'u1'),
  );
  denied('liste', () => getDocs(query(collection(dbOf('u1'), 'users'), limit(1))));
  denied('kendi e-postasıyla sorgu', () =>
    getDocs(
      query(
        collection(dbOf('u1'), 'users'),
        where('email', '==', 'u1@example.com'),
      ),
    ),
  );
});

describe('TS-04: profil dışındaki alanlar değişmez (AU-01, AC-02)', () => {
  beforeEach(() => seed('u1'));

  allowed('ad', () => update({ fullName: 'Ayşe Demir' }));
  allowed('telefon', () => update({ phone: '05551112233' }));
  allowed('fotoğraf ekleme', () => update({ avatar: picture(1000) }));
  allowed('fotoğraf kaldırma', async () => {
    await update({ avatar: picture(1000) });
    return update({ avatar: null });
  });

  denied('rol', () => update({ role: 'office_owner' }));
  denied('ad ile birlikte rol', () =>
    update({ fullName: 'Ayşe Demir', role: 'agent' }),
  );
  denied('ofis', () => update({ officeId: 'o1' }));
  denied('davet', () => update({ invitationId: 'i1' }));
  denied('mal sahibi listesi', () => update({ ownerIds: ['w1'] }));
  denied('e-posta', () => update({ email: 'u2@example.com' }));
  denied('onay zamanı', () => update({ consentAt: serverTimestamp() }));
  denied('kayıt zamanı', () => update({ createdAt: serverTimestamp() }));
  denied('yeni alan ekleme', () => update({ isAdmin: true }));
  denied('rolü silme', () => update({ role: deleteField() }));
  denied('fotoğraf alanını silme', () => update({ avatar: deleteField() }));
  denied('belgeyi yeniden oluşturma', () => create(newUser()));
  denied('başkasının adı', () =>
    update({ fullName: 'Ayşe Demir' }, dbOf('u2')),
  );
  denied('oturumsuz', () =>
    update(
      { fullName: 'Ayşe Demir' },
      env.unauthenticatedContext().firestore(),
    ),
  );
});

describe('TS-05: alan sınırları kuralda da denetlenir (AU-09, AU-10)', () => {
  const valid = {
    '3 karakterlik ad': { fullName: 'Efe' },
    '60 karakterlik ad': { fullName: 'ş'.repeat(60) },
    '05 ile başlayan telefon': { phone: '05000000000' },
  };
  const invalid = {
    '2 karakterlik ad': { fullName: 'Al' },
    '61 karakterlik ad': { fullName: 'ş'.repeat(61) },
    'boşluklardan oluşan ad': { fullName: '     ' },
    'sonunda boşluk olan ad': { fullName: 'Ayşe ' },
    'metin olmayan ad': { fullName: 12345 },
    '10 haneli telefon': { phone: '0532123456' },
    '12 haneli telefon': { phone: '053212345678' },
    '05 ile başlamayan telefon': { phone: '04221234567' },
    'boşluklu telefon': { phone: '0532 123 45 67' },
    'satır sonlu telefon': { phone: '05321234567\n' },
    'sayı olarak telefon': { phone: 5321234567 },
    'cihaz saatiyle güncelleme zamanı': { updatedAt: deviceTime() },
  };

  describe('oluşturma', () => {
    for (const [name, changes] of Object.entries(valid)) {
      allowed(name, () => create(newUser(changes)));
    }
    for (const [name, changes] of Object.entries(invalid)) {
      denied(name, () => create(newUser(changes)));
    }
    denied('cihaz saatiyle kayıt zamanı', () =>
      create(newUser({ createdAt: deviceTime() })),
    );
    denied('cihaz saatiyle onay zamanı', () =>
      create(newUser({ consentAt: deviceTime() })),
    );
    denied('onaysız kayıt', () => create(newUser({ consentAt: null })));
  });

  describe('güncelleme', () => {
    beforeEach(() => seed('u1'));

    for (const [name, changes] of Object.entries(valid)) {
      allowed(name, () => update(changes));
    }
    for (const [name, changes] of Object.entries(invalid)) {
      denied(name, () => update(changes));
    }
    allowed('20 KB fotoğraf', () => update({ avatar: picture(20 * 1024) }));
    denied('20 KB üstü fotoğraf', () =>
      update({ avatar: picture(20 * 1024 + 1) }),
    );
    denied('metin olarak fotoğraf', () => update({ avatar: 'resim' }));
    denied('güncelleme zamanı yazılmadan', () =>
      updateDoc(doc(dbOf('u1'), 'users/u1'), { fullName: 'Ayşe Demir' }),
    );
  });
});

describe('TS-06: belge silinemez', () => {
  beforeEach(() => seed('u1'));

  denied('kendi belgesi', () => deleteDoc(doc(dbOf('u1'), 'users/u1')));
  denied('oturumsuz', () =>
    deleteDoc(doc(env.unauthenticatedContext().firestore(), 'users/u1')),
  );
  test('aynı istek kurallar kapalıyken geçer', () =>
    env.withSecurityRulesDisabled((context) =>
      assertSucceeds(deleteDoc(doc(context.firestore(), 'users/u1'))),
    ));
});
