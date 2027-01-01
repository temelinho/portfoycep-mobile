import { createServer } from 'node:http';

import { Refusal, readInvitation } from './invitations.js';
import { invitationMessage } from './message.js';

/** Addresses of the demo data. They belong to nobody. */
const reserved = /[@.]example\.(com|net|org)$/;

/**
 * The mail server (K36). [sendMail] and [fetch] are replaced in tests.
 */
export function createApp({ sendMail, fetch, allowedOrigin, log = () => {} }) {
  // Forgotten when the server stops.
  const sent = new Set();

  async function send(request) {
    const { origin, authorization } = request.headers;
    if (origin !== allowedOrigin) throw new Refusal(403, 'Site izinli değil.');
    const id = /^\/invitations\/([\w-]{1,128})\/email$/.exec(request.url)?.[1];
    if (!id) throw new Refusal(404, 'Adres bulunamadı.');
    if (request.method !== 'POST') throw new Refusal(405, 'Yalnızca POST.');
    const token = /^Bearer (\S+)$/.exec(authorization ?? '')?.[1];
    if (!token) throw new Refusal(401, 'Oturum gerekli.');

    const invitation = await readInvitation({ id, token, fetch });
    if (reserved.test(invitation.email)) {
      throw new Refusal(422, 'Demo adresine e-posta gönderilmez.');
    }
    if (sent.has(id)) throw new Refusal(409, 'E-posta zaten gönderildi.');
    sent.add(id);
    try {
      await sendMail(invitationMessage(invitation));
    } catch (error) {
      sent.delete(id);
      // The code only: the text of the error may contain the address.
      throw new Refusal(502, `E-posta gönderilemedi (${error.code ?? '?'}).`);
    }
  }

  return createServer(async (request, response) => {
    response.setHeader('Access-Control-Allow-Origin', allowedOrigin);
    response.setHeader('Vary', 'Origin');
    if (request.method === 'OPTIONS') {
      response.setHeader('Access-Control-Allow-Methods', 'POST');
      response.setHeader('Access-Control-Allow-Headers', 'Authorization');
      response.writeHead(204).end();
      return;
    }
    try {
      await send(request);
      log('E-posta gönderildi.');
      response.writeHead(204).end();
    } catch (error) {
      const isRefusal = error instanceof Refusal;
      const status = isRefusal ? error.status : 500;
      const message = isRefusal ? error.message : 'Beklenmeyen hata.';
      log(`${status} ${message}`);
      response
        .writeHead(status, { 'Content-Type': 'application/json' })
        .end(JSON.stringify({ message }));
    }
  });
}
