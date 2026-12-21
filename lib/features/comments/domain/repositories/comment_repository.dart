import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/comment.dart';

abstract class CommentRepository {
  Stream<List<Comment>> watchComments(String poemId);

  Future<Result<Unit>> addComment({
    required String poemId,
    required String authorId,
    required String authorNickname,
    required String text,
  });

  Future<Result<Unit>> deleteComment(String poemId, String commentId);
}
