import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';

import { createApp } from './app.js';

const origin = 'http://localhost:5600';

const people = {
  yonetici: { role: 'office_owner', officeId: 'o1' },
  baskaYonetici: { role: 'office_owner', officeId: 'o2' },
  danisman: { role: 'agent', officeId: 'o1' },
  ofissiz: { role: 'customer' },
};

const invitation = {
  officeId: 'o1',
  officeName: 'Yılmaz Emlak',
  email: 'ali@ornek.com.tr',
  role: 'agent',
  status: 'pending',
};

let documents;
let mails;
let failure;
let server;
let address;

/** Firestore that lets everybody read, so that the server itself is tested. */
async function firestore(url, { headers }) {
  const path = url.split('/documents/')[1];
  if (headers.Authorization.endsWith('.sahte')) {
    return new Response('{}', { status: 401 });
  }
  const document = documents[path];
  if (!document) return new Response('{}', { status: 403 });
  const fields = Object.fromEntries(
    Object.entries(document).map(([key, value]) => [
      key,
      { stringValue: value },
    ]),
  );
  return Response.json({ fields });
}

const tokenOf = (uid, signature = 'imza') => {
  const payload = Buffer.from(JSON.stringify({ sub: uid })).toString(
    'base64url',
  );
  return `baslik.${payload}.${signature}`;
};

const send = (
  id = 'i1',
  { as = 'yonetici', token = tokenOf(as), from = origin, method = 'POST' } = {},
) =>
  fetch(`${address}/invitations/${id}/email`, {
    method,
    headers: {
      ...(from && { Origin: from }),
      ...(token && { Authorization: `Bearer ${token}` }),
    },
  });

before(async () => {
  server = createApp({
    fetch: firestore,
    allowedOrigin: origin,
    sendMail: async (mail) => {
      if (failure) throw failure;
      mails.push(mail);
    },
  });
  await new Promise((done) => server.listen(0, '127.0.0.1', done));
  address = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

let next = 0;
let id;
beforeEach(() => {
  mails = [];
  failure = null;
  // The server remembers ids, so every test has its own invitation.
  id = `i${next++}`;
  documents = { [`invitations/${id}`]: { ...invitation } };
  for (const [uid, user] of Object.entries(people)) {
    documents[`users/${uid}`] = user;
  }
});

test('TS-44: yönetici kendi ofisinin davetini gönderir', async () => {
  const response = await send(id);
  assert.equal(response.status, 204);
  assert.equal(response.headers.get('access-control-allow-origin'), origin);
  assert.equal(mails.length, 1);
  const [mail] = mails;
  assert.equal(mail.to, 'ali@ornek.com.tr');
  assert.equal(mail.subject, "Yılmaz Emlak sizi PortföyCep'e davet etti");
  assert.match(mail.text, /"Emlak danışmanı" seçeneğini/);
});

test('mal sahibine doğru hesap türü yazılır', async () => {
  documents[`invitations/${id}`].role = 'property_owner';
  assert.equal((await send(id)).status, 204);
  assert.match(mails[0].text, /"Müşteri veya mal sahibi" seçeneğini/);
});

for (const as of ['baskaYonetici', 'danisman', 'ofissiz', 'kayitsiz']) {
  test(`TS-45: ${as} gönderemez`, async () => {
    assert.equal((await send(id, { as })).status, 403);
    assert.equal(mails.length, 0);
  });
}

test('TS-45: oturumsuz ve sahte oturumlu istek reddedilir', async () => {
  for (const token of [null, 'bozuk', tokenOf('yonetici', 'sahte')]) {
    assert.equal((await send(id, { token })).status, 401);
  }
  // A user id must not change the address that is read.
  assert.equal((await send(id, { as: '../offices/o1' })).status, 401);
  assert.equal(mails.length, 0);
});

test('TS-45: başka site ve sitesiz istek reddedilir', async () => {
  for (const from of ['http://kotu.site', null]) {
    const response = await send(id, { from });
    assert.equal(response.status, 403);
    assert.equal(response.headers.get('access-control-allow-origin'), origin);
  }
  assert.equal(mails.length, 0);
});

test('TS-45: yanıtlanmış veya olmayan davet gönderilmez', async () => {
  for (const status of ['accepted', 'rejected', 'cancelled']) {
    documents[`invitations/${id}`].status = status;
    assert.equal((await send(id)).status, 409);
  }
  assert.equal((await send('yok')).status, 403);
  assert.equal(mails.length, 0);
});

test('TS-45: aynı davet bir kez gönderilir', async () => {
  const statuses = await Promise.all([send(id), send(id)]);
  assert.deepEqual(statuses.map((r) => r.status).sort(), [204, 409]);
  assert.equal((await send(id)).status, 409);
  assert.equal(mails.length, 1);
});

test('TS-45: demo adreslerine gönderilmez', async () => {
  for (const email of ['a@example.com', 'a@posta.example.org']) {
    documents[`invitations/${id}`].email = email;
    assert.equal((await send(id)).status, 422);
  }
  assert.equal(mails.length, 0);
});

test('gönderilemeyen davet yeniden denenebilir', async () => {
  failure = Object.assign(new Error('ali@ornek.com.tr'), { code: 'EAUTH' });
  const response = await send(id);
  assert.equal(response.status, 502);
  assert.doesNotMatch(await response.text(), /ali@/);
  failure = null;
  assert.equal((await send(id)).status, 204);
});

test('tarayıcının ön isteği yanıtlanır, başka yöntem ve adres reddedilir', async () => {
  const preflight = await send(id, { method: 'OPTIONS', token: null });
  assert.equal(preflight.status, 204);
  assert.equal(
    preflight.headers.get('access-control-allow-headers'),
    'Authorization',
  );
  assert.equal((await send(id, { method: 'GET' })).status, 405);
  assert.equal((await send('a/b')).status, 404);
});
