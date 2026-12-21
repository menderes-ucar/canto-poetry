import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  Future<Result<UserProfile>> getProfile(String uid) => guard(() async {
        final snap = await _db.collection('users').doc(uid).get();
        if (!snap.exists) throw const Failure(FailureCode.notFound);

        // Gizli alanlar yalnızca kendi profilimizde okunur (kurallar da bunu zorlar).
        Map<String, dynamic>? priv;
        if (_auth.currentUser?.uid == uid) {
          final p = await _db
              .collection('users')
              .doc(uid)
              .collection('private')
              .doc('info')
              .get();
          priv = p.data();
        }
        return UserProfileModel.fromMap(uid, snap.data()!, private: priv);
      });

  @override
  Future<Result<Unit>> updateProfile({
    required String uid,
    required String bio,
    required String firstName,
    required String lastName,
  }) =>
      guard(() async {
        final userRef = _db.collection('users').doc(uid);
        final batch = _db.batch();
        batch.update(userRef, {'bio': bio.trim()});
        batch.set(
          userRef.collection('private').doc('info'),
          {'firstName': firstName.trim(), 'lastName': lastName.trim()},
          SetOptions(merge: true),
        );
        await batch.commit();
        return unit;
      });

  @override
  Future<Result<List<UserProfile>>> searchUsers(String query) => guard(() async {
        final q = query.trim().toLowerCase();
        if (q.isEmpty) return <UserProfile>[];
        final snap = await _db
            .collection('users')
            .where('nicknameLower', isGreaterThanOrEqualTo: q)
            .where('nicknameLower', isLessThan: '$q')
            .limit(20)
            .get();
        return snap.docs
            .map((d) => UserProfileModel.fromMap(d.id, d.data()))
            .toList();
      });
}
