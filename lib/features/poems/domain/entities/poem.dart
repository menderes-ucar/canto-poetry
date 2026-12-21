import 'package:equatable/equatable.dart';

class Poem extends Equatable {
  const Poem({
    required this.id,
    required this.authorId,
    required this.authorNickname,
    required this.title,
    required this.content,
    required this.topic,
    required this.language,
    required this.likesCount,
    required this.dislikesCount,
    required this.commentsCount,
    required this.createdAt,
    this.images = const [],
  });

  final String id;
  final String authorId;
  final String authorNickname;
  final String title;
  final String content;
  final String topic;
  final String language;
  final int likesCount;
  final int dislikesCount;
  final int commentsCount;
  final DateTime createdAt;

  /// Şiire eklenen görsellerin indirme adresleri.
  final List<String> images;

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorNickname,
        title,
        content,
        topic,
        language,
        likesCount,
        dislikesCount,
        commentsCount,
        createdAt,
        images,
      ];
}

/// Henüz yayınlanmamış şiir taslağı.
class NewPoem {
  const NewPoem({
    required this.authorId,
    required this.authorNickname,
    required this.title,
    required this.content,
    required this.topic,
    required this.language,
    this.imagePaths = const [],
  });

  final String authorId;
  final String authorNickname;
  final String title;
  final String content;
  final String topic;
  final String language;

  /// Cihazdan seçilen görsellerin dosya yolları.
  final List<String> imagePaths;
}

enum PoemSort { newest, top }

class PoemFilter extends Equatable {
  const PoemFilter({this.language, this.topic, this.sort = PoemSort.newest});

  final String? language;
  final String? topic;
  final PoemSort sort;

  PoemFilter copyWith({
    String? language,
    bool clearLanguage = false,
    String? topic,
    bool clearTopic = false,
    PoemSort? sort,
  }) =>
      PoemFilter(
        language: clearLanguage ? null : (language ?? this.language),
        topic: clearTopic ? null : (topic ?? this.topic),
        sort: sort ?? this.sort,
      );

  @override
  List<Object?> get props => [language, topic, sort];
}

/// Sayfalama için opak imleç taşıyan sonuç.
class PoemPage {
  const PoemPage({required this.items, this.cursor, this.hasMore = false});

  final List<Poem> items;
  final Object? cursor;
  final bool hasMore;
}
