import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/chat_entities.dart';

abstract class ChatRepository {
  Stream<List<Conversation>> watchConversations(String myUid);
  Stream<List<ChatMessage>> watchMessages(String conversationId, String myUid);

  /// Sohbeti yalnızca [myUid] için siler; karşı tarafın mesajları kalır.
  Future<Result<Unit>> deleteConversation(String conversationId, String myUid);

  /// Sohbet yoksa oluşturur, kimliğini döndürür.
  Future<Result<String>> ensureConversation({
    required String myUid,
    required String myNickname,
    required String otherUid,
    required String otherNickname,
  });

  Future<Result<Unit>> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  });

  Future<Result<Unit>> markRead(String conversationId, String myUid);
}
