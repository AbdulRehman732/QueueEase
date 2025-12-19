import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserCredential> signUp(
    String email,
    String password,
    String role,
  ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      final user = cred.user;
      if (user != null) {
        // On web there can be a short delay before auth token is usable for
        // Firestore security rules. Reload the user to ensure tokens are
        // refreshed before attempting a write that depends on request.auth.
        await user.reload();
        final uid = user.uid;
        await _db.collection('users').doc(uid).set({
          'email': email,
          'role': role,
        });
      }
    } catch (e) {
      // If Firestore write fails, delete the created auth user to avoid
      // leaving a half-baked account, then rethrow so UI can show the error.
      try {
        final uid = cred.user?.uid;
        if (uid != null) {
          await cred.user?.delete();
        }
      } catch (_) {}
      rethrow;
    }
    return cred;
  }

  Future<UserCredential> signIn(String email, String password) async {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<DocumentReference> takeToken({
    required String name,
    required String uid,
  }) {
    return _db.collection('queue').add({
      'name': name,
      'uid': uid,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'waiting',
    });
  }

  Stream<QuerySnapshot> queueStream() {
    return _db
        .collection('queue')
        .where('status', isEqualTo: 'waiting')
        .orderBy('timestamp')
        .snapshots();
  }

  Future<void> serveToken(String tokenId) async {
    await _db.collection('queue').doc(tokenId).update({
      'status': 'served',
      'servedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> serveTokenByStaff(String tokenId, String staffId) async {
    await _db.collection('queue').doc(tokenId).update({
      'status': 'served',
      'servedBy': staffId,
      'servedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> serveNext(String staffId) async {
    final q = await _db
        .collection('queue')
        .where('status', isEqualTo: 'waiting')
        .orderBy('timestamp')
        .limit(1)
        .get();
    if (q.docs.isNotEmpty) {
      final id = q.docs.first.id;
      await serveTokenByStaff(id, staffId);
    } else {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: 'No waiting tokens',
      );
    }
  }

  Future<void> resetQueue() async {
    final q = await _db
        .collection('queue')
        .where('status', isEqualTo: 'waiting')
        .get();
    final batch = _db.batch();
    for (final d in q.docs) {
      batch.update(d.reference, {
        'status': 'served',
        'servedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<void> cancelToken(String tokenId, String uid) async {
    // Users are allowed to cancel their own tokens by setting status to 'cancelled'.
    final doc = _db.collection('queue').doc(tokenId);
    final snapshot = await doc.get();
    if (snapshot.exists && snapshot.get('uid') == uid) {
      await doc.update({'status': 'cancelled'});
    } else {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: 'Not allowed to cancel this token',
      );
    }
  }

  Future<DocumentSnapshot> getUserDoc(String uid) =>
      _db.collection('users').doc(uid).get();

  User? get currentUser => _auth.currentUser;
}
