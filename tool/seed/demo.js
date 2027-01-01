// Fills an office with invented people, so that its pages are not empty.
//
//   node demo.js --office <id> [--project portfoycep] [--remove]
//
// Every id starts with "demo-". The people have no Authentication account, so
// nobody can sign in as them.
import { parseArgs } from 'node:util';

import { connect, fail } from './connect.js';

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
  },
});
if (!values.office) fail('--office ile ofisin kimliğini verin.');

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

const batch = db.batch();
for (const [path, data] of Object.entries(documents)) {
  if (values.remove) batch.delete(db.doc(path));
  else batch.set(db.doc(path), data);
}
await batch.commit();
console.log(
  `${office.name}: ${Object.keys(documents).length} demo belgesi `
    + `${values.remove ? 'silindi' : 'yazıldı'}.`,
);
