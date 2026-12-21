import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String poemId) =>
      _db.collection('poems').doc(poemId).collection('comments');

  @override
  Stream<List<Comment>> watchComments(String poemId) {
    return _col(poemId)
        .orderBy('createdAt')
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final m = d.data();
              return Comment(
                id: d.id,
                poemId: poemId,
                authorId: (m['authorId'] as String?) ?? '',
                authorNickname: (m['authorNickname'] as String?) ?? '?',
                text: (m['text'] as String?) ?? '',
                createdAt: tsToDate(m['createdAt']),
              );
            }).toList());
  }

  @override
  Future<Result<Unit>> addComment({
    required String poemId,
    required String authorId,
    required String authorNickname,
    required String text,
  }) =>
      guard(() async {
        await _col(poemId).add({
          'authorId': authorId,
          'authorNickname': authorNickname,
          'text': text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return unit;
      });

  @override
  Future<Result<Unit>> deleteComment(String poemId, String commentId) =>
      guard(() async {
        await _col(poemId).doc(commentId).delete();
        return unit;
      });
}
