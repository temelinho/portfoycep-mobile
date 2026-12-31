import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

export const fail = (message) => {
  console.error(message);
  process.exit(1);
};

// The real project when it is named, otherwise the local emulator.
export function connect(projectId) {
  if (projectId) {
    if (process.env.FIRESTORE_EMULATOR_HOST) {
      fail('FIRESTORE_EMULATOR_HOST tanımlıyken gerçek projeye yazılamaz.');
    }
    if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
      fail('GOOGLE_APPLICATION_CREDENTIALS tanımlı değil. README dosyasına bakın.');
    }
    initializeApp({ projectId, credential: applicationDefault() });
  } else {
    process.env.FIRESTORE_EMULATOR_HOST ??= 'localhost:8080';
    initializeApp({ projectId: 'demo-portfoycep' });
  }
  return getFirestore();
}
