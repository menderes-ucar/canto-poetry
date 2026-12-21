import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/poem.dart';
import '../../domain/usecases/poem_usecases.dart';

class ReactionState extends Equatable {
  const ReactionState({
    required this.likes,
    required this.dislikes,
    this.mine = 0,
  });

  final int likes;
  final int dislikes;
  final int mine; // 1, -1 veya 0

  @override
  List<Object?> get props => [likes, dislikes, mine];
}

/// Tek bir şiirin beğeni/beğenmeme durumu. İyimser (optimistic) güncelleme yapar,
/// sunucu hata verirse eski duruma döner. Sayaçları sunucu (Cloud Function) günceller.
class ReactionCubit extends Cubit<ReactionState> {
  ReactionCubit(Poem poem, this._getMine, this._set)
      : super(ReactionState(likes: poem.likesCount, dislikes: poem.dislikesCount)) {
    _poemId = poem.id;
    _loadMine();
  }

  final GetMyReaction _getMine;
  final SetReaction _set;
  late final String _poemId;
  bool _busy = false;

  Future<void> _loadMine() async {
    final r = await _getMine(IdParams(_poemId));
    if (isClosed) return;
    r.fold((_) {}, (v) => emit(ReactionState(likes: state.likes, dislikes: state.dislikes, mine: v)));
  }

  Future<void> toggle(int value) async {
    if (_busy) return;
    _busy = true;
    final prev = state;
    final next = prev.mine == value ? 0 : value;

    var likes = prev.likes;
    var dislikes = prev.dislikes;
    if (prev.mine == 1) likes--;
    if (prev.mine == -1) dislikes--;
    if (next == 1) likes++;
    if (next == -1) dislikes++;
    emit(ReactionState(likes: likes, dislikes: dislikes, mine: next));

    final r = await _set(SetReactionParams(_poemId, next));
    _busy = false;
    if (isClosed) return;
    r.fold((_) => emit(prev), (_) {});
  }
}
