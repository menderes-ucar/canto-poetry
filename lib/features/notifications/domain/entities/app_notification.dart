import 'package:equatable/equatable.dart';

/// Bildirim kutusundaki bir kayıt. Metin sunucuda kullanıcı diline göre üretilir.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
    this.poemId,
    this.conversationId,
  });

  final String id;
  final String type; // like | comment | message | daily | engage
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final String? poemId;
  final String? conversationId;

  @override
  List<Object?> get props =>
      [id, type, title, body, createdAt, read, poemId, conversationId];
}
