/**
 * End-to-end smoke test of the admin dashboard against the Firebase emulators.
 * Run with `npm run e2e` from admin/ (starts emulators, builds with emulator config, drives Chromium).
 */
const { spawn, execFileSync } = require('node:child_process');
const path = require('node:path');
const assert = require('node:assert/strict');
const fnRequire = require('node:module').createRequire(path.join(__dirname, '../../functions/package.json'));
const { initializeApp } = fnRequire('firebase-admin/app');
const { getAuth } = fnRequire('firebase-admin/auth');
const { getFirestore, Timestamp } = fnRequire('firebase-admin/firestore');
const { chromium } = require('playwright');

const PROJECT = 'demo-ambulink';
const PORT = 4173;
const ADMIN = { email: 'admin@ambulink.test', password: 'Adm1n-pass-e2e' };

async function seed() {
  initializeApp({ projectId: PROJECT });
  const auth = getAuth();
  const db = getFirestore();
  await auth.createUser({ email: ADMIN.email, password: ADMIN.password });
  // Not an admin yet: grant through the real script.
  execFileSync('node', [path.join(__dirname, '../../scripts/set-admin.mjs'), '--project', PROJECT, '--email', ADMIN.email], {
    stdio: 'inherit',
    env: process.env,
  });

  const now = Timestamp.now();
  const driver = await auth.createUser({ phoneNumber: '+9779841000001' });
  await db.doc(`users/${driver.uid}`).set({ phone: '+9779841000001', displayName: 'Ram Driver', role: 'driver', suspended: false, createdAt: now });
  await db.doc(`drivers/${driver.uid}`).set({
    fullName: 'Ram Driver', phone: '+9779841000001', verificationStatus: 'pending', submittedAt: now,
    licenseNumber: '01-06-12345678', serviceAreaName: 'Kathmandu Valley', completedTrips: 0,
  });
  await db.doc(`ambulances/${driver.uid}`).set({ driverId: driver.uid, registrationNumber: 'BA 1 JA 1234', type: 'basic' });

  const patient = await auth.createUser({ phoneNumber: '+9779841000002' });
  await db.doc(`users/${patient.uid}`).set({ phone: '+9779841000002', displayName: 'Sita Patient', role: 'patient', suspended: false, createdAt: now });
  await db.doc('bookings/e2eCritical1').set({
    patientId: patient.uid, patientName: 'Sita Patient', patientPhone: '+9779841000002',
    condition: 'critical', ambulanceType: 'basic', status: 'searching', dispatchRound: 1,
    pickup: { lat: 27.7172, lng: 85.324, address: 'Thamel, Kathmandu' }, offeredDriverIds: [],
    createdAt: now, updatedAt: now, statusHistory: [{ status: 'searching', at: now }],
  });
  await db.doc('complaints/c1').set({
    userId: patient.uid, userRole: 'patient', category: 'service', message: 'Driver was late by 20 minutes.', status: 'open', createdAt: now,
  });
  return { db, auth, driverUid: driver.uid, patientUid: patient.uid };
}

async function waitFor(fn, ms = 10000) {
  const end = Date.now() + ms;
  for (;;) {
    const v = await fn();
    if (v) return v;
    if (Date.now() > end) throw new Error('timed out waiting for condition');
    await new Promise((r) => setTimeout(r, 250));
  }
}

(async () => {
  const { db, auth, driverUid, patientUid } = await seed();
  const env = {
    ...process.env,
    VITE_FIREBASE_API_KEY: 'demo-api-key',
    VITE_FIREBASE_PROJECT_ID: PROJECT,
    VITE_FIREBASE_AUTH_DOMAIN: `${PROJECT}.firebaseapp.com`,
    VITE_FIREBASE_STORAGE_BUCKET: `${PROJECT}.appspot.com`,
    VITE_USE_EMULATORS: 'true',
  };
  const root = path.join(__dirname, '..');
  execFileSync('npx', ['vite', 'build', '--outDir', 'dist-e2e', '--logLevel', 'warn'], { cwd: root, env, stdio: 'inherit' });
  const server = spawn('npx', ['vite', 'preview', '--outDir', 'dist-e2e', '--port', String(PORT), '--strictPort'], { cwd: root, env, stdio: 'ignore' });
  const browser = await chromium.launch();
  const errors = [];
  try {
    const page = await browser.newPage();
    page.on('pageerror', (e) => errors.push(e.message));
    page.on('dialog', (d) => d.accept(d.type() === 'prompt' ? 'Checked by e2e' : undefined));
    await waitFor(async () => {
      try { return (await fetch(`http://127.0.0.1:${PORT}/`)).ok; } catch { return false; }
    }, 20000);

    // Login
    await page.goto(`http://127.0.0.1:${PORT}/`);
    await page.fill('input[type=email]', ADMIN.email);
    await page.fill('input[type=password]', ADMIN.password);
    await page.click('button:has-text("Sign in")');
    await page.waitForSelector('text=Overview', { timeout: 20000 });
    console.log('✓ admin login (claim granted by scripts/set-admin.mjs)');

    // Stats via callable adminGetStats
    await page.waitForSelector('.tile-label:has-text("Critical active")', { timeout: 30000 });
    const critical = await page.locator('.tile', { hasText: 'Critical active' }).locator('.tile-value').innerText();
    assert.equal(critical.trim(), '1');
    console.log('✓ overview stats (critical active = 1)');

    // Critical list (live Firestore query)
    await page.click('nav >> text=Critical');
    await page.waitForSelector('td:has-text("Thamel, Kathmandu")');
    console.log('✓ critical bookings list');

    // Driver review → approve (callable adminReviewDriver)
    await page.click('nav >> text=Drivers');
    await page.click('a:has-text("Review")');
    await page.waitForSelector('text=BA 1 JA 1234');
    await page.click('button:has-text("Approve")');
    await waitFor(async () => (await db.doc(`drivers/${driverUid}`).get()).get('verificationStatus') === 'approved');
    console.log('✓ driver approved');

    // Complaint resolve (direct Firestore update under rules)
    await page.click('nav >> text=Complaints');
    await page.click('button:has-text("Resolve")');
    await waitFor(async () => (await db.doc('complaints/c1').get()).get('status') === 'resolved');
    console.log('✓ complaint resolved');

    // Booking cancel (callable adminCancelBooking)
    await page.goto(`http://127.0.0.1:${PORT}/booking/e2eCritical1`);
    await page.waitForSelector('text=CRITICAL');
    await page.click('button:has-text("Cancel booking")');
    await waitFor(async () => (await db.doc('bookings/e2eCritical1').get()).get('status') === 'cancelled');
    console.log('✓ booking cancelled by admin');

    // Suspend patient (callable adminSetUserSuspended)
    await page.click('nav >> text=Users');
    await page.locator('tr', { hasText: '+9779841000002' }).locator('button:has-text("Suspend")').click();
    await waitFor(async () => (await auth.getUser(patientUid)).disabled === true);
    console.log('✓ user suspended');

    // Tariffs save (config/tariffs)
    await page.click('nav >> text=Tariffs');
    const first = page.locator('tbody tr').first().locator('input').first();
    await first.fill('600');
    await page.click('button:has-text("Save")');
    await waitFor(async () => (await db.doc('config/tariffs').get()).get('basic.baseFare') === 600);
    console.log('✓ tariffs saved');

    // Service area add
    await page.click('nav >> text=Service areas');
    await page.fill('input[placeholder="Kathmandu Valley"]', 'Pokhara');
    await page.fill('input[placeholder="27.7172"]', '28.2096');
    await page.fill('input[placeholder="85.3240"]', '83.9856');
    await page.click('button:has-text("Add")');
    await page.waitForSelector('td:has-text("Pokhara")');
    console.log('✓ service area added');

    await page.click('nav >> text=Audit log');
    await page.waitForSelector('td:has-text("driver.reviewed")');
    console.log('✓ audit log shows admin actions');

    assert.deepEqual(errors, [], `page errors: ${errors.join('; ')}`);
    console.log('\nAdmin dashboard e2e: all checks passed');
  } finally {
    await browser.close();
    server.kill();
  }
  process.exit(0);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
