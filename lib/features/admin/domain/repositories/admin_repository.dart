import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../reports/domain/entities/report.dart';

abstract class AdminRepository {
  Future<Result<List<Report>>> getOpenReports();

  /// Şikayeti kapatır; [deleteContent] true ise ilgili şiir/yorum da silinir.
  Future<Result<Unit>> resolveReport(Report report, {required bool deleteContent});

  Future<Result<List<UserProfile>>> searchUsers(String query);
  Future<Result<Unit>> setBanned(String uid, bool banned);
}
