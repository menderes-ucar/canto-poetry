import 'package:dartz/dartz.dart';

import '../error/failures.dart';

typedef Result<T> = Either<Failure, T>;

/// Tek bir iş kuralını temsil eden use case sözleşmesi.
abstract class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

class NoParams {
  const NoParams();
}

class IdParams {
  const IdParams(this.id);
  final String id;
}
