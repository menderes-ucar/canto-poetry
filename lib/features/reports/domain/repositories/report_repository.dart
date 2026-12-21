import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/report.dart';

abstract class ReportRepository {
  Future<Result<Unit>> submit(NewReport report);
}
