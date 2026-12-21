import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/repositories/block_repository.dart';

/// Engel kaydı: users/{engelleyen}/blocks/{engellenen}.
/// Engellenen kişi kendi uid'siyle bu belgeyi okuyabilir (neden yazamadığını bilsin diye).
class BlockRepositoryImpl implements BlockRepository {
  BlockRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _ref(String owner, String target) =>
      _db.collection('users').doc(owner).collection('blocks').doc(target);

  @override
  Future<Result<Unit>> block(String myUid, String otherUid) => guard(() async {
        await _ref(myUid, otherUid).set({'createdAt': FieldValue.serverTimestamp()});
        return unit;
      });

  @override
  Future<Result<Unit>> unblock(String myUid, String otherUid) => guard(() async {
        await _ref(myUid, otherUid).delete();
        return unit;
      });

  @override
  Future<Result<BlockStatus>> status(String myUid, String otherUid) => guard(() async {
        final results = await Future.wait([
          _ref(myUid, otherUid).get(),
          _ref(otherUid, myUid).get(),
        ]);
        return BlockStatus(
          blockedByMe: results[0].exists,
          blockedMe: results[1].exists,
        );
      });

  @override
  Future<Result<Set<String>>> myBlockedIds(String myUid) => guard(() async {
        final snap = await _db
            .collection('users')
            .doc(myUid)
            .collection('blocks')
            .limit(500)
            .get();
        return snap.docs.map((d) => d.id).toSet();
      });
}
