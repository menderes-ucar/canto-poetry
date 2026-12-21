import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/comment.dart';
import '../../domain/usecases/comment_usecases.dart';

class CommentsState extends Equatable {
  const CommentsState({
    this.comments = const [],
    this.loading = true,
    this.sending = false,
    this.failure,
  });

  final List<Comment> comments;
  final bool loading;
  final bool sending;
  final Failure? failure;

  @override
  List<Object?> get props => [comments, loading, sending, failure];
}

class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit(
    this._poemId,
    WatchComments watch,
    this._add,
    this._delete,
  ) : super(const CommentsState()) {
    _sub = watch(_poemId).listen(
      (list) => emit(CommentsState(comments: list, loading: false)),
      onError: (_) => emit(const CommentsState(loading: false)),
    );
  }

  final String _poemId;
  final AddComment _add;
  final DeleteComment _delete;
  StreamSubscription<List<Comment>>? _sub;

  /// Başarılıysa true döner (giriş alanını temizlemek için).
  Future<bool> send({
    required String authorId,
    required String authorNickname,
    required String text,
  }) async {
    emit(CommentsState(comments: state.comments, loading: false, sending: true));
    final r = await _add(AddCommentParams(
      poemId: _poemId,
      authorId: authorId,
      authorNickname: authorNickname,
      text: text,
    ));
    return r.fold(
      (f) {
        emit(CommentsState(comments: state.comments, loading: false, failure: f));
        return false;
      },
      (_) {
        emit(CommentsState(comments: state.comments, loading: false));
        return true;
      },
    );
  }

  Future<void> delete(String commentId) async {
    await _delete(DeleteCommentParams(_poemId, commentId));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
