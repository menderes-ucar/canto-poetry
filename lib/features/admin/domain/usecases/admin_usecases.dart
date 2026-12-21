import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../reports/domain/entities/report.dart';
import '../repositories/admin_repository.dart';

class GetOpenReports implements UseCase<List<Report>, NoParams> {
  const GetOpenReports(this._repo);
  final AdminRepository _repo;

  @override
  Future<Result<List<Report>>> call(NoParams p) => _repo.getOpenReports();
}

class ResolveReportParams {
  const ResolveReportParams(this.report, {required this.deleteContent});
  final Report report;
  final bool deleteContent;
}

class ResolveReport implements UseCase<Unit, ResolveReportParams> {
  const ResolveReport(this._repo);
  final AdminRepository _repo;

  @override
  Future<Result<Unit>> call(ResolveReportParams p) =>
      _repo.resolveReport(p.report, deleteContent: p.deleteContent);
}

class AdminSearchUsers implements UseCase<List<UserProfile>, String> {
  const AdminSearchUsers(this._repo);
  final AdminRepository _repo;

  @override
  Future<Result<List<UserProfile>>> call(String q) => _repo.searchUsers(q);
}

class SetBannedParams {
  const SetBannedParams(this.uid, this.banned);
  final String uid;
  final bool banned;
}

class SetUserBanned implements UseCase<Unit, SetBannedParams> {
  const SetUserBanned(this._repo);
  final AdminRepository _repo;

  @override
  Future<Result<Unit>> call(SetBannedParams p) => _repo.setBanned(p.uid, p.banned);
}
