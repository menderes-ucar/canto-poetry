import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';

/// İki kullanıcı arasındaki engel durumu (benim açımdan).
class BlockStatus {
  const BlockStatus({this.blockedByMe = false, this.blockedMe = false});

  final bool blockedByMe;
  final bool blockedMe;

  bool get any => blockedByMe || blockedMe;
}

abstract class BlockRepository {
  Future<Result<Unit>> block(String myUid, String otherUid);
  Future<Result<Unit>> unblock(String myUid, String otherUid);
  Future<Result<BlockStatus>> status(String myUid, String otherUid);
  Future<Result<Set<String>>> myBlockedIds(String myUid);
}
