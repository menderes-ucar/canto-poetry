import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/guard.dart';
import '../../domain/entities/poem.dart';

class PoemModel extends Poem {
  const PoemModel({
    required super.id,
    required super.authorId,
    required super.authorNickname,
    required super.title,
    required super.content,
    required super.topic,
    required super.language,
    required super.likesCount,
    required super.dislikesCount,
    required super.commentsCount,
    required super.createdAt,
    super.images,
  });

  factory PoemModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return PoemModel(
      id: doc.id,
      authorId: (m['authorId'] as String?) ?? '',
      authorNickname: (m['authorNickname'] as String?) ?? '?',
      title: (m['title'] as String?) ?? '',
      content: (m['content'] as String?) ?? '',
      topic: (m['topic'] as String?) ?? 'other',
      language: (m['language'] as String?) ?? 'en',
      likesCount: (m['likesCount'] as num?)?.toInt() ?? 0,
      dislikesCount: (m['dislikesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (m['commentsCount'] as num?)?.toInt() ?? 0,
      createdAt: tsToDate(m['createdAt']),
      images: (m['images'] as List?)?.whereType<String>().toList() ?? const [],
    );
  }

  static Map<String, dynamic> toCreateMap(
    NewPoem d, {
    List<String> images = const [],
  }) =>
      {
        'authorId': d.authorId,
        'authorNickname': d.authorNickname,
        'title': d.title.trim(),
        'content': d.content.trim(),
        'topic': d.topic,
        'language': d.language,
        'images': images,
        'likesCount': 0,
        'dislikesCount': 0,
        'commentsCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
