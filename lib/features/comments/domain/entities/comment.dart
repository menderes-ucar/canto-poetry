import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.poemId,
    required this.authorId,
    required this.authorNickname,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String poemId;
  final String authorId;
  final String authorNickname;
  final String text;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, poemId, authorId, authorNickname, text, createdAt];
}
