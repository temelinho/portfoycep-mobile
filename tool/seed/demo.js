// Fills an office with invented people, listings, appointments and offers, so
// that its pages are not empty.
//
//   node demo.js --office <id> [--project portfoycep] [--remove | --photos]
//
// Ids start with "demo-", numbers of listings with 900000. Documents that exist
// are left as they are, so running it again only adds what is missing. With
// --photos only the photos of the demo listings are written again. The people
// have no Authentication account, so nobody can sign in as them.
import { readFileSync } from 'node:fs';
import { parseArgs } from 'node:util';

import { connect, fail } from './connect.js';
import { isDemoNumber, portfolioDocuments } from './demo_portfolio.js';

const agents = [
  ['Ali Demir', 'ali.demir', 46],
  ['Burak Aydın', 'burak.aydin', 41],
  ['Deniz Arslan', 'deniz.arslan', 33],
  ['Elif Korkmaz', 'elif.korkmaz', 27],
  ['Mert Yıldız', 'mert.yildiz', 19],
  ['Selin Aksoy', 'selin.aksoy', 12],
  ['Zeynep Kaya', 'zeynep.kaya', 6],
];

// The status of the invitation that was sent for each property owner.
const owners = [
  ['Hasan Çelik', 'hasan.celik', 30, 'accepted'],
  ['Fatma Şahin', 'fatma.sahin', 22, 'accepted'],
  ['Kemal Öztürk', 'kemal.ozturk', 9, 'rejected'],
  ['Nuray Polat', 'nuray.polat', 3, 'pending'],
  ['Orhan Tekin', 'orhan.tekin', 1, 'pending'],
];

// Agents who did not join.
const otherInvitations = [
  ['can.erdem', 15, 'cancelled'],
  ['gizem.uslu', 8, 'rejected'],
  ['emre.koc', 4, 'pending'],
  ['pelin.gunes', 2, 'pending'],
  ['tolga.sari', 0, 'pending'],
];

const { values } = parseArgs({
  options: {
    project: { type: 'string' },
    office: { type: 'string' },
    remove: { type: 'boolean' },
    photos: { type: 'boolean' },
  },
});
if (!values.office) fail('--office ile ofisin kimliğini verin.');
if (values.remove && values.photos) fail('--remove ve --photos birlikte verilemez.');

const db = connect(values.project);
const officeId = values.office;
const office = (await db.doc(`offices/${officeId}`).get()).data();
if (!office) fail('Bu kimlikle bir ofis yok.');

const daysAgo = (days) => new Date(Date.now() - days * 24 * 60 * 60 * 1000);
const emailOf = (name) => `${name}@example.com`;

let lastPhone = 0;
// 0500 000 00 01 and so on, numbers that belong to nobody.
const nextPhone = () => `0500${String(++lastPhone).padStart(7, '0')}`;

const documents = {};

function addInvitation(id, { email, role, ownerId = null, status, days, uid = null }) {
  const isPending = status === 'pending';
  const answeredAt = isPending ? null : daysAgo(days - 1);
  documents[`invitations/${id}`] = {
    officeId,
    officeName: office.name,
    email,
    role,
    ownerId,
    status,
    // An office owner cancels, the invited person answers.
    respondedBy: status === 'cancelled' || isPending ? null : (uid ?? `${id}-user`),
    respondedAt: status === 'cancelled' ? null : answeredAt,
    createdAt: daysAgo(days),
    updatedAt: answeredAt ?? daysAgo(days),
  };
}

function addUser(uid, { fullName, email, phone, days, ...role }) {
  documents[`users/${uid}`] = {
    fullName,
    email,
    phone,
    avatar: null,
    officeId: null,
    ownerIds: [],
    ...role,
    accountType: role.role === 'agent' ? 'agent' : 'customer',
    consentAt: daysAgo(days),
    createdAt: daysAgo(days),
    updatedAt: daysAgo(days - 1),
  };
}

agents.forEach(([fullName, mail, days], index) => {
  const uid = `demo-agent-${index + 1}`;
  const invitationId = `demo-agent-invitation-${index + 1}`;
  const email = emailOf(mail);
  const phone = nextPhone();
  const joinedAt = daysAgo(days - 1);
  addInvitation(invitationId, { email, role: 'agent', status: 'accepted', days, uid });
  addUser(uid, { fullName, email, phone, days, role: 'agent', officeId, invitationId });
  documents[`agents/${uid}`] = {
    officeId,
    officeName: office.name,
    fullName,
    phone,
    avatar: null,
    status: 'active',
    openPropertyCount: 0,
    joinedAt,
    createdAt: joinedAt,
    updatedAt: joinedAt,
  };
});

owners.forEach(([fullName, mail, days, status], index) => {
  const ownerId = `demo-owner-${index + 1}`;
  const uid = `demo-owner-user-${index + 1}`;
  const invitationId = `demo-owner-invitation-${index + 1}`;
  const email = emailOf(mail);
  const phone = nextPhone();
  const isLinked = status === 'accepted';
  addInvitation(invitationId, { email, role: 'property_owner', ownerId, status, days, uid });
  if (isLinked) {
    addUser(uid, {
      fullName, email, phone, days, role: 'property_owner', ownerIds: [ownerId], invitationId,
    });
  }
  documents[`owners/${ownerId}`] = {
    officeId,
    createdBy: office.ownerId,
    fullName,
    phone,
    userId: isLinked ? uid : null,
    createdAt: daysAgo(days),
    updatedAt: daysAgo(isLinked ? days - 1 : days),
  };
});

otherInvitations.forEach(([mail, days, status], index) =>
  addInvitation(`demo-invitation-${index + 1}`, {
    email: emailOf(mail), role: 'agent', status, days,
  }),
);

const agentsOf = agents.map(([fullName], index) => ({
  uid: `demo-agent-${index + 1}`, fullName,
}));
const ownersOf = owners.map(([fullName], index) => {
  const ownerId = `demo-owner-${index + 1}`;
  return { ownerId, fullName, phone: documents[`owners/${ownerId}`].phone };
});
const cities = JSON.parse(
  readFileSync(new URL('./locations.json', import.meta.url), 'utf8'),
);
// The listings are written for the districts of Malatya.
const cityId = '44';
Object.assign(
  documents,
  portfolioDocuments({
    officeId,
    cityId,
    city: cities[cityId],
    agents: agentsOf,
    owners: ownersOf,
    nextPhone,
    addUser,
    now: Date.now(),
  }),
);

const saved = await db.getAll(...Object.keys(documents).map((path) => db.doc(path)));

// A listing of the app may have got one of these numbers.
for (const document of saved) {
  if (document.ref.parent.id !== 'properties' || !document.exists) continue;
  if (!document.data().ownerId.startsWith('demo-')) {
    fail(`${document.id} numaralı ilan demo kaydı değil. Hiçbir şey yazılmadı.`);
  }
}

if (values.remove) {
  // With everything below them, such as photos that were added in the app.
  const records = saved.filter(({ ref }) => ref.path.split('/').length === 2);
  for (const { ref } of records) await db.recursiveDelete(ref);
  console.log(`${office.name}: ${records.length} demo kaydı silindi.`);
} else if (values.photos) {
  const imagesOf = ({ ref }) =>
    saved.filter((other) => other.ref.parent.path === `${ref.path}/property_images`);
  const listings = saved.filter(({ ref, exists }) => exists && ref.parent.id === 'properties');
  // Photos that somebody added or deleted in the app are left alone.
  const untouched = listings.filter((listing) => {
    const images = imagesOf(listing);
    return images.every(({ exists }) => exists)
      && listing.data().imageCount === images.length;
  });
  for (const listing of untouched) {
    const batch = db.batch();
    const { coverThumb } = documents[listing.ref.path];
    batch.update(listing.ref, { coverThumb });
    for (const { ref } of imagesOf(listing)) {
      batch.update(ref, { data: documents[ref.path].data });
    }
    await batch.commit();
  }
  console.log(
    `${office.name}: ${untouched.length} demo ilanının fotoğrafları yenilendi, `
      + `${listings.length - untouched.length} ilan atlandı.`,
  );
} else {
  for (const { uid } of agentsOf) {
    const card = saved.find(({ ref }) => ref.path === `agents/${uid}`).data();
    if (card && (card.status !== 'active' || card.officeId !== officeId)) {
      fail(`${uid} bu ofiste etkin değil. Önce --remove ile demo verisini silin.`);
    }
  }
  const missing = saved.filter(({ exists }) => !exists);
  for (let start = 0; start < missing.length; start += 100) {
    const batch = db.batch();
    for (const { ref } of missing.slice(start, start + 100)) {
      batch.set(ref, documents[ref.path]);
    }
    await batch.commit();
  }
  // BR-04 reads this number, so it is counted from the listings themselves.
  for (const { uid } of agentsOf) {
    const open = await db.collection('properties')
      .where('agentId', '==', uid)
      .where('status', 'in', ['draft', 'published', 'passive'])
      .count().get();
    await db.doc(`agents/${uid}`).update({ openPropertyCount: open.data().count });
  }
  const listings = Object.keys(documents).filter((path) =>
    /^properties\/[^/]+$/.test(path) && isDemoNumber(path.split('/')[1]));
  console.log(
    `${office.name}: ${missing.length} demo belgesi yazıldı, `
      + `${saved.length - missing.length} belge zaten vardı. ${listings.length} demo ilanı var.`,
  );
}
