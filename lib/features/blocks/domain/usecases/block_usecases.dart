import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../repositories/block_repository.dart';

class BlockPairParams {
  const BlockPairParams(this.myUid, this.otherUid);
  final String myUid;
  final String otherUid;
}

class BlockUser implements UseCase<Unit, BlockPairParams> {
  const BlockUser(this._repo);
  final BlockRepository _repo;

  @override
  Future<Result<Unit>> call(BlockPairParams p) => _repo.block(p.myUid, p.otherUid);
}

class UnblockUser implements UseCase<Unit, BlockPairParams> {
  const UnblockUser(this._repo);
  final BlockRepository _repo;

  @override
  Future<Result<Unit>> call(BlockPairParams p) => _repo.unblock(p.myUid, p.otherUid);
}

class GetBlockStatus implements UseCase<BlockStatus, BlockPairParams> {
  const GetBlockStatus(this._repo);
  final BlockRepository _repo;

  @override
  Future<Result<BlockStatus>> call(BlockPairParams p) =>
      _repo.status(p.myUid, p.otherUid);
}

class GetMyBlockedIds implements UseCase<Set<String>, String> {
  const GetMyBlockedIds(this._repo);
  final BlockRepository _repo;

  @override
  Future<Result<Set<String>>> call(String myUid) => _repo.myBlockedIds(myUid);
}
