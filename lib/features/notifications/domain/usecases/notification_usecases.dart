import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

class WatchNotifications {
  const WatchNotifications(this._repo);
  final NotificationRepository _repo;

  Stream<List<AppNotification>> call(String uid) => _repo.watch(uid);
}

class MarkAllNotificationsRead implements UseCase<Unit, String> {
  const MarkAllNotificationsRead(this._repo);
  final NotificationRepository _repo;

  @override
  Future<Result<Unit>> call(String uid) => _repo.markAllRead(uid);
}
