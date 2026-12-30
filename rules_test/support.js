// Shared by the rule tests of the office module and later ones.
import { readFileSync } from 'node:fs';

import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc } from 'firebase/firestore';

const read = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');

// The permissions that are written to the real project as well.
export const roles = JSON.parse(read('../tool/seed/roles.json'));

export const startEnvironment = () =>
  initializeTestEnvironment({
    projectId: 'demo-portfoycep',
    firestore: { rules: read('../firestore.rules') },
  });

// Writes `{path: data}` without the rules.
export const seed = (env, documents) =>
  env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await Promise.all(
      Object.entries(documents).map(([path, data]) =>
        setDoc(doc(db, path), data),
      ),
    );
  });

export const roleDocuments = () =>
  Object.fromEntries(
    Object.entries(roles).map(([id, role]) => [`roles/${id}`, role]),
  );
