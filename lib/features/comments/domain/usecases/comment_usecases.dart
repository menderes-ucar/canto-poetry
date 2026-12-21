import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/comment.dart';
import '../repositories/comment_repository.dart';

class WatchComments {
  const WatchComments(this._repo);
  final CommentRepository _repo;

  Stream<List<Comment>> call(String poemId) => _repo.watchComments(poemId);
}

class AddCommentParams {
  const AddCommentParams({
    required this.poemId,
    required this.authorId,
    required this.authorNickname,
    required this.text,
  });

  final String poemId;
  final String authorId;
  final String authorNickname;
  final String text;
}

class AddComment implements UseCase<Unit, AddCommentParams> {
  const AddComment(this._repo);
  final CommentRepository _repo;

  @override
  Future<Result<Unit>> call(AddCommentParams p) => _repo.addComment(
        poemId: p.poemId,
        authorId: p.authorId,
        authorNickname: p.authorNickname,
        text: p.text,
      );
}

class DeleteCommentParams {
  const DeleteCommentParams(this.poemId, this.commentId);
  final String poemId;
  final String commentId;
}

class DeleteComment implements UseCase<Unit, DeleteCommentParams> {
  const DeleteComment(this._repo);
  final CommentRepository _repo;

  @override
  Future<Result<Unit>> call(DeleteCommentParams p) =>
      _repo.deleteComment(p.poemId, p.commentId);
}
