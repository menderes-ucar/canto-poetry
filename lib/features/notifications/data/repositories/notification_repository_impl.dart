import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  @override
  Stream<List<AppNotification>> watch(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final m = d.data();
              return AppNotification(
                id: d.id,
                type: (m['type'] as String?) ?? 'engage',
                title: (m['title'] as String?) ?? '',
                body: (m['body'] as String?) ?? '',
                createdAt: tsToDate(m['createdAt']),
                read: (m['read'] as bool?) ?? false,
                poemId: m['poemId'] as String?,
                conversationId: m['conversationId'] as String?,
              );
            }).toList());
  }

  @override
  Future<Result<Unit>> markAllRead(String uid) => guard(() async {
        final unread = await _col(uid).where('read', isEqualTo: false).limit(100).get();
        if (unread.docs.isEmpty) return unit;
        final batch = _db.batch();
        for (final d in unread.docs) {
          batch.update(d.reference, {'read': true});
        }
        await batch.commit();
        return unit;
      });
}
