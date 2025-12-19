# Firestore Rules — Test Plan

Purpose: verify the production-hardened Firestore rules in `firestore.rules` behave correctly and prevent privilege escalation or unauthorized writes.

Environments:

- Prefer testing with the Firebase Emulator Suite locally.
- You can also test using the Rules Simulator in the Firebase Console, but the emulator provides end-to-end checks.

Test matrix (manual and emulator):

1. Create user doc via signup (expected: allowed)

- Action: sign up in-app with email/password for a new account.
- Verify: Authentication shows new user; Firestore `users/{uid}` doc is created with `role` and `email`.
- Notes: `create` rule requires `request.resource.data.email == request.auth.token.email`.

2. Create user doc for another UID (expected: denied)

- Action: attempt to write `users/{otherUid}` via client (Firestore web console or code using user credentials).
- Verify: request is denied with permission error.

3. Read another user's doc as non-staff (expected: denied)

- Action: login as non-staff user and attempt to read `users/{otherUid}`.
- Verify: request denied.

4. Read another user's doc as staff (expected: allowed)

- Action: ensure a user with `role: 'staff'` exists; login as that user and read `users/{otherUid}`.
- Verify: read succeeds.

5. Update own user doc (expected: allowed, but role changes denied)

- Action: logged-in user updates their `name` or other non-role fields.
- Verify: update succeeds.
- Action: attempt to change `role` field to `staff`.
- Verify: update denied.

6. Create token for self (expected: allowed)

- Action: logged-in user calls the app flow to create a token.
- Verify: `queue/{tokenId}` created, `uid` equals auth.uid, `status` is `waiting`.

7. Create token for someone else (expected: denied)

- Action: client attempts to create `queue` doc with `uid` != auth.uid.
- Verify: denied.

8. Non-staff updating token status (expected: denied)

- Action: a normal user attempts to update `queue/{tokenId}.status` to `served`.
- Verify: denied.

9. Staff updating token status (expected: allowed only to change status)

- Action: staff user updates `queue/{tokenId}.status` to `served`.
- Verify: succeeds and `uid` and `name` are unchanged.

10. Ensure no client-side delete (expected: denied)

- Action: attempt to delete `queue/{tokenId}` or `users/{uid}` from client.
- Verify: denied.

How to run tests with Firebase Emulator (recommended):

1. Install and start the emulator:
   ```bash
   npm install -g firebase-tools
   firebase emulators:start --only firestore,auth
   ```
2. Deploy rules to the emulator by placing `firestore.rules` in your Firebase project and running the emulator.
3. Use a small test script (Node or Dart) to perform the above operations against the emulator endpoints. The emulator UI also shows accepted/rejected requests.

Use the Rules Simulator for quick checks:

- In Firebase Console → Firestore → Rules → open the simulator and craft queries corresponding to the tests above. The simulator shows allow/deny and why.

If any test fails:

- Inspect the executed rule path in the Rules Simulator or Emulator logs.
- Adjust `firestore.rules` to tighten/loosen specific checks and re-run tests.

After validation, publish the rules in Firebase Console → Firestore → Rules.
