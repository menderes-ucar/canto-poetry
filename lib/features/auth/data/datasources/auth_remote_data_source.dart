import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failures.dart';
import '../../../profile/data/models/user_profile_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth, this._db, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;

  Stream<String?> authChanges() => _auth.authStateChanges().map((u) => u?.uid);

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure(FailureCode.permission);
    return uid;
  }

  Future<UserProfileModel> getMyProfile() => _getProfile(_uid);

  Future<UserProfileModel> _getProfile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    if (!snap.exists) throw const Failure(FailureCode.notFound);
    final priv = await _db
        .collection('users')
        .doc(uid)
        .collection('private')
        .doc('info')
        .get();
    return UserProfileModel.fromMap(uid, snap.data()!, private: priv.data());
  }

  Future<UserProfileModel> register({
    required String email,
    required String password,
    required String nickname,
    required String firstName,
    required String lastName,
    required String lang,
  }) async {
    final lower = nickname.trim().toLowerCase();
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;

    try {
      await _db.runTransaction((tx) async {
        final nickRef = _db.collection('nicknames').doc(lower);
        final taken = await tx.get(nickRef);
        if (taken.exists) throw const Failure(FailureCode.nicknameTaken);

        final userRef = _db.collection('users').doc(uid);
        tx.set(nickRef, {'uid': uid});
        tx.set(userRef, {
          'nickname': nickname.trim(),
          'nicknameLower': lower,
          'bio': '',
          'lang': lang,
          'isBanned': false,
          'poemCount': 0,
          'totalLikes': 0,
          'notificationsEnabled': true,
          'createdAt': FieldValue.serverTimestamp(),
          'lastActiveAt': FieldValue.serverTimestamp(),
        });
        tx.set(userRef.collection('private').doc('info'), {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim(),
        });
      });
    } catch (e) {
      // Profil yazılamadıysa yetim bir Auth hesabı bırakma.
      try {
        await cred.user!.delete();
      } catch (_) {}
      rethrow;
    }

    return _getProfile(uid);
  }

  Future<UserProfileModel> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final profile = await _getProfile(cred.user!.uid);
    if (profile.isBanned) {
      await _auth.signOut();
      throw const Failure(FailureCode.banned);
    }
    return profile;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Önce şifre ile kimlik doğrulanır, sonra Cloud Function tüm veriyi ve
  /// Auth hesabını siler.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const Failure(FailureCode.permission);
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
    await user.getIdToken(true);
    await _functions.httpsCallable('deleteMyAccount').call<void>();
    await _auth.signOut();
  }

  Future<bool> isAdmin() async {
    final result = await _auth.currentUser?.getIdTokenResult(true);
    return result?.claims?['admin'] == true;
  }

  Future<void> touchActivity() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .update({'lastActiveAt': FieldValue.serverTimestamp()});
  }
}
