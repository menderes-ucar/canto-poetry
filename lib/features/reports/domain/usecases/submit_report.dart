import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/report.dart';
import '../repositories/report_repository.dart';

class SubmitReport implements UseCase<Unit, NewReport> {
  const SubmitReport(this._repo);
  final ReportRepository _repo;

  @override
  Future<Result<Unit>> call(NewReport r) => _repo.submit(r);
}
