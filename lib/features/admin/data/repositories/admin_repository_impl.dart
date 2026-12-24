import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/data/models/user_profile_model.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../reports/domain/entities/report.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._db, this._functions);

  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;

  @override
  Future<Result<List<Report>>> getOpenReports() => guard(() async {
        final snap = await _db
            .collection('reports')
            .where('status', isEqualTo: 'open')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .get();
        return snap.docs.map((d) {
          final m = d.data();
          return Report(
            id: d.id,
            target: ReportTarget.values.firstWhere(
              (t) => t.name == m['target'],
              orElse: () => ReportTarget.poem,
            ),
            details: (m['details'] as String?) ?? '',
            poemId: (m['poemId'] as String?) ?? '',
            commentId: m['commentId'] as String?,
            reportedUserId: (m['reportedUserId'] as String?) ?? '',
            reporterId: (m['reporterId'] as String?) ?? '',
            reason: ReportReason.fromName(m['reason'] as String?),
            snippet: (m['snippet'] as String?) ?? '',
            createdAt: tsToDate(m['createdAt']),
          );
        }).toList();
      });

  @override
  Future<Result<Unit>> resolveReport(Report report, {required bool deleteContent}) =>
      guard(() async {
        if (deleteContent && report.target != ReportTarget.user) {
          final poemRef = _db.collection('poems').doc(report.poemId);
          if (report.target == ReportTarget.comment && report.commentId != null) {
            await poemRef.collection('comments').doc(report.commentId).delete();
          } else {
            await poemRef.delete();
          }
        }
        await _db.collection('reports').doc(report.id).update({
          'status': deleteContent ? 'actioned' : 'dismissed',
          'resolvedAt': FieldValue.serverTimestamp(),
        });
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
            .limit(30)
            .get();
        return snap.docs
            .map((d) => UserProfileModel.fromMap(d.id, d.data()))
            .toList();
      });

  /// Engelleme Cloud Function ile yapılır: Auth hesabını da devre dışı bırakır.
  @override
  Future<Result<Unit>> setBanned(String uid, bool banned) => guard(() async {
        await _functions
            .httpsCallable('setUserBanned')
            .call<void>({'uid': uid, 'banned': banned});
        return unit;
      });
}
