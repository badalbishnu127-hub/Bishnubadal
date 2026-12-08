#!/usr/bin/env node
/**
 * Grants or revokes AMBULINK administrator access.
 *
 * Run from a trusted machine only (never ship this or a service account in an app):
 *
 *   cd functions && npm ci            # provides firebase-admin
 *   export GOOGLE_APPLICATION_CREDENTIALS=/secure/path/service-account.json   # or `gcloud auth application-default login`
 *   node ../scripts/set-admin.mjs --project <firebase-project-id> --email admin@example.org [--create] [--revoke]
 *
 *   --email / --uid   the account to change (it must exist unless --create is given)
 *   --create          create an email/password account if missing; a random password is printed once
 *   --revoke          remove admin access instead of granting it
 *
 * Works against the emulators when FIREBASE_AUTH_EMULATOR_HOST and FIRESTORE_EMULATOR_HOST are set.
 * The user must sign out and in again (or wait up to 1 hour) for the claim to reach their token.
 */
import { createRequire } from 'node:module';
import { randomBytes } from 'node:crypto';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(join(dirname(fileURLToPath(import.meta.url)), '../functions/package.json'));
const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const args = process.argv.slice(2);
const opt = (name) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : undefined;
};
const flag = (name) => args.includes(`--${name}`);

const projectId = opt('project') ?? process.env.GCLOUD_PROJECT;
const email = opt('email');
const uidArg = opt('uid');
const revoke = flag('revoke');
if (!projectId || (!email && !uidArg)) {
  console.error('Usage: node scripts/set-admin.mjs --project <id> (--email <email> | --uid <uid>) [--create] [--revoke]');
  process.exit(1);
}

initializeApp({ projectId });
const auth = getAuth();
const db = getFirestore();

let user;
try {
  user = uidArg ? await auth.getUser(uidArg) : await auth.getUserByEmail(email);
} catch (e) {
  if (e?.code !== 'auth/user-not-found' || !flag('create') || !email) {
    console.error(`Could not find the user: ${e?.message ?? e}`);
    process.exit(1);
  }
  const password = randomBytes(12).toString('base64url');
  user = await auth.createUser({ email, password, emailVerified: true });
  console.log(`Created ${email}. Temporary password (shown once, change it after first sign-in): ${password}`);
}

const claims = { ...(user.customClaims ?? {}) };
if (revoke) delete claims.admin;
else claims.admin = true;
await auth.setCustomUserClaims(user.uid, claims);

const ref = db.collection('admins').doc(user.uid);
if (revoke) await ref.delete();
else await ref.set({ email: user.email ?? null, grantedAt: FieldValue.serverTimestamp() }, { merge: true });

console.log(`${revoke ? 'Revoked' : 'Granted'} admin for ${user.email ?? user.uid} (uid ${user.uid}) on ${projectId}.`);
process.exit(0);
