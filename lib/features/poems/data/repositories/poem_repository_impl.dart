import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/poem.dart';
import '../../domain/repositories/poem_repository.dart';
import '../datasources/poem_remote_data_source.dart';

class PoemRepositoryImpl implements PoemRepository {
  PoemRepositoryImpl(this._remote);

  final PoemRemoteDataSource _remote;

  @override
  Future<Result<PoemPage>> getPoems(PoemFilter filter, {Object? cursor}) =>
      guard(() => _remote.getPoems(filter, cursor: cursor));

  @override
  Future<Result<PoemPage>> getUserPoems(String uid, {Object? cursor}) =>
      guard(() => _remote.getUserPoems(uid, cursor: cursor));

  @override
  Future<Result<Poem>> getPoem(String id) => guard(() => _remote.getPoem(id));

  @override
  Future<Result<Poem>> createPoem(NewPoem draft) =>
      guard(() => _remote.createPoem(draft));

  @override
  Future<Result<Unit>> deletePoem(String id) => guard(() async {
        await _remote.deletePoem(id);
        return unit;
      });

  @override
  Future<Result<int>> getMyReaction(String poemId) =>
      guard(() => _remote.getMyReaction(poemId));

  @override
  Future<Result<Unit>> setReaction(String poemId, int value) => guard(() async {
        await _remote.setReaction(poemId, value);
        return unit;
      });
}
