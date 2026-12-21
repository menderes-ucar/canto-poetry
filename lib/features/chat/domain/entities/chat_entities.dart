import 'package:equatable/equatable.dart';

class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.otherUid,
    required this.otherNickname,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unread,
  });

  final String id;
  final String otherUid;
  final String otherNickname;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unread;

  @override
  List<Object?> get props =>
      [id, otherUid, otherNickname, lastMessage, lastMessageAt, unread];
}

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, senderId, text, createdAt];
}

/// İki kullanıcı için tutarlı sohbet kimliği.
String conversationIdFor(String a, String b) {
  final ids = [a, b]..sort();
  return ids.join('_');
}
