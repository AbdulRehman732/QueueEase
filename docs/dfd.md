# QueueEase — DFD (High-level)

1. User Layer

- User app (Flutter): signup/login, take token, view position, cancel token.

2. Staff Layer

- Staff app (Flutter): login, view waiting list, serve token.

3. Firebase

- Firebase Auth: manages users and sessions.
- Firestore: collections `users` and `queue`.
  - `users/{uid}` stores email and role.
  - `queue/{tokenId}` stores uid, name, timestamp, status.

Data Flows:

- User -> Auth (signup/login) -> Auth token
- User -> Firestore `queue` create (token)
- Firestore real-time listeners -> User + Staff get updates
- Staff -> Firestore `queue` update status to served
