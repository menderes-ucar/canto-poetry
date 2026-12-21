import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/poem.dart';

abstract class PoemRepository {
  Future<Result<PoemPage>> getPoems(PoemFilter filter, {Object? cursor});
  Future<Result<PoemPage>> getUserPoems(String uid, {Object? cursor});
  Future<Result<Poem>> getPoem(String id);
  Future<Result<Poem>> createPoem(NewPoem draft);
  Future<Result<Unit>> deletePoem(String id);

  /// 1 = beğeni, -1 = beğenmeme, 0 = tepki yok.
  Future<Result<int>> getMyReaction(String poemId);

  /// [value] 0 ise tepki kaldırılır.
  Future<Result<Unit>> setReaction(String poemId, int value);
}
