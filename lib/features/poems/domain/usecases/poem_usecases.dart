import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/poem.dart';
import '../repositories/poem_repository.dart';

class GetPoemsParams {
  const GetPoemsParams(this.filter, {this.cursor});
  final PoemFilter filter;
  final Object? cursor;
}

class GetPoems implements UseCase<PoemPage, GetPoemsParams> {
  const GetPoems(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<PoemPage>> call(GetPoemsParams p) =>
      _repo.getPoems(p.filter, cursor: p.cursor);
}

class GetUserPoemsParams {
  const GetUserPoemsParams(this.uid, {this.cursor});
  final String uid;
  final Object? cursor;
}

class GetUserPoems implements UseCase<PoemPage, GetUserPoemsParams> {
  const GetUserPoems(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<PoemPage>> call(GetUserPoemsParams p) =>
      _repo.getUserPoems(p.uid, cursor: p.cursor);
}

class GetPoem implements UseCase<Poem, IdParams> {
  const GetPoem(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<Poem>> call(IdParams p) => _repo.getPoem(p.id);
}

class CreatePoem implements UseCase<Poem, NewPoem> {
  const CreatePoem(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<Poem>> call(NewPoem draft) => _repo.createPoem(draft);
}

class DeletePoem implements UseCase<Unit, IdParams> {
  const DeletePoem(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<Unit>> call(IdParams p) => _repo.deletePoem(p.id);
}

class GetMyReaction implements UseCase<int, IdParams> {
  const GetMyReaction(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<int>> call(IdParams p) => _repo.getMyReaction(p.id);
}

class SetReactionParams {
  const SetReactionParams(this.poemId, this.value);
  final String poemId;
  final int value;
}

class SetReaction implements UseCase<Unit, SetReactionParams> {
  const SetReaction(this._repo);
  final PoemRepository _repo;

  @override
  Future<Result<Unit>> call(SetReactionParams p) =>
      _repo.setReaction(p.poemId, p.value);
}
