/**
 * Seed script for QueueEase sample data.
 * Usage:
 * 1. Create a service account JSON from Firebase Console -> Project Settings -> Service accounts
 * 2. Save it as scripts/service-account.json
 * 3. Run: node scripts/seed_sample.js
 */
const admin = require("firebase-admin");
let serviceAccount = null;
try {
  serviceAccount = require("./service-account.json");
} catch (e) {
  // service-account.json not present — will try to initialize for emulator
}

if (serviceAccount) {
  admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
} else {
  // When running against the Firebase Emulator Suite the Admin SDK can
  // initialize without explicit credentials. Ensure a projectId is set.
  admin.initializeApp({
    projectId: process.env.GCLOUD_PROJECT || "ass4-6d99c",
  });
}
const db = admin.firestore();

async function main() {
  // Create a sample staff user document (must match existing auth uid if you create user in Auth)
  const staffUid = "staff-sample-uid";
  try {
    await admin
      .auth()
      .createUser({
        uid: staffUid,
        email: "staff@example.com",
        password: "password",
      });
  } catch (e) {
    // ignore if exists
  }
  await db
    .collection("users")
    .doc(staffUid)
    .set({ email: "staff@example.com", role: "staff", name: "Staff" });

  // Create some sample tokens
  // Create sample users in Auth + users collection and queue tokens
  for (let i = 1; i <= 5; i++) {
    const uid = `user-${i}`;
    const email = `user${i}@example.com`;
    try {
      await admin.auth().createUser({ uid, email, password: "password" });
    } catch (e) {
      // ignore if exists
    }
    await db
      .collection("users")
      .doc(uid)
      .set({ email, role: "user", name: `User ${i}` });
    await db.collection("queue").add({
      name: `Sample ${i}`,
      uid: uid,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      status: "waiting",
    });
  }

  console.log("Seed completed");
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
