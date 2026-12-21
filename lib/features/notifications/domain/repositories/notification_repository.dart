import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/app_notification.dart';

abstract class NotificationRepository {
  Stream<List<AppNotification>> watch(String uid);
  Future<Result<Unit>> markAllRead(String uid);
}
