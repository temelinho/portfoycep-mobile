const documents =
  'https://firestore.googleapis.com/v1/projects/portfoycep/databases/(default)/documents';

/** An answer other than success. */
export class Refusal extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

/** The user id in a Firebase ID token. Firestore checks the signature. */
function uidOf(token) {
  try {
    const payload = JSON.parse(Buffer.from(token.split('.')[1], 'base64url'));
    if (/^[\w-]{1,128}$/.test(payload.sub)) return payload.sub;
  } catch {
    // Not a token.
  }
  throw new Refusal(401, 'Oturum geçersiz.');
}

/**
 * Reads the invitation with the token of the caller, so that Security Rules
 * decide what they may see. Only the manager of its office may send it.
 */
export async function readInvitation({ id, token, fetch }) {
  async function read(path) {
    let response;
    try {
      response = await fetch(`${documents}/${path}`, {
        headers: { Authorization: `Bearer ${token}` },
        signal: AbortSignal.timeout(5000),
      });
    } catch {
      throw new Refusal(502, "Firestore'a ulaşılamadı.");
    }
    if (response.status === 401) throw new Refusal(401, 'Oturum geçersiz.');
    if (response.status === 403 || response.status === 404) {
      throw new Refusal(403, 'Bu davete erişiminiz yok.');
    }
    if (!response.ok) throw new Refusal(502, 'Firestore yanıt vermedi.');
    const { fields } = await response.json();
    return (name) => fields[name]?.stringValue;
  }

  const [user, invitation] = await Promise.all([
    read(`users/${uidOf(token)}`),
    read(`invitations/${id}`),
  ]);
  if (
    user('role') !== 'office_owner' ||
    !user('officeId') ||
    user('officeId') !== invitation('officeId')
  ) {
    throw new Refusal(403, 'Bu davete erişiminiz yok.');
  }
  if (invitation('status') !== 'pending') {
    throw new Refusal(409, 'Davet beklemede değil.');
  }
  return {
    email: invitation('email'),
    officeName: invitation('officeName'),
    role: invitation('role'),
  };
}
