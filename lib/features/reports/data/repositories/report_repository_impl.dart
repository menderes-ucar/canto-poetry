import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  @override
  Future<Result<Unit>> submit(NewReport r) => guard(() async {
        // Aynı kullanıcı aynı içeriği tekrar şikayet edemesin diye belirgin kimlik.
        // İkinci deneme kurallarca reddedilir; kullanıcı açısından "zaten bildirildi" = başarı.
        // Kullanıcı şikayeti ise her olay ayrı kayıt olabilir.
        final isUser = r.target == ReportTarget.user;
        final id = isUser
            ? '${r.reporterId}_user_${r.reportedUserId}_${DateTime.now().millisecondsSinceEpoch}'
            : '${r.reporterId}_${r.commentId ?? r.poemId}';
        final ref = _db.collection('reports').doc(id);
        try {
          await _submitDoc(ref, r);
        } on FirebaseException catch (e) {
          if (isUser || e.code != 'permission-denied') rethrow;
        }
        return unit;
      });

  Future<void> _submitDoc(DocumentReference<Map<String, dynamic>> ref, NewReport r) =>
      ref.set({
          'target': r.target.name,
          'poemId': r.poemId,
          'commentId': r.commentId,
          'reportedUserId': r.reportedUserId,
          'reporterId': r.reporterId,
          'reason': r.reason.name,
          'snippet': r.snippet.length > 200 ? r.snippet.substring(0, 200) : r.snippet,
          'status': 'open',
          'createdAt': FieldValue.serverTimestamp(),
          if (r.target == ReportTarget.user) 'details': r.details,
          if (r.conversationId != null) 'conversationId': r.conversationId,
        });
}
