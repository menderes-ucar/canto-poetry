import 'package:flutter/foundation.dart';

import '../../../injection_container.dart';
import '../domain/usecases/block_usecases.dart';

/// Engellediğim kullanıcıların kimlikleri. Akış ve yorumlar bunu dinleyip
/// engellenen kişinin içeriğini anında gizler.
class BlockedStore extends ValueNotifier<Set<String>> {
  BlockedStore() : super(const {});

  Future<void> load(String myUid) async {
    final r = await sl<GetMyBlockedIds>()(myUid);
    r.fold((_) {}, (ids) => value = ids);
  }

  void add(String uid) => value = {...value, uid};

  void remove(String uid) => value = {...value}..remove(uid);
}
