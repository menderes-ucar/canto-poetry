import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/chat_entities.dart';
import '../repositories/chat_repository.dart';

class WatchConversations {
  const WatchConversations(this._repo);
  final ChatRepository _repo;

  Stream<List<Conversation>> call(String myUid) => _repo.watchConversations(myUid);
}

class WatchMessages {
  const WatchMessages(this._repo);
  final ChatRepository _repo;

  Stream<List<ChatMessage>> call(String conversationId, String myUid) =>
      _repo.watchMessages(conversationId, myUid);
}

class DeleteConversation {
  const DeleteConversation(this._repo);
  final ChatRepository _repo;

  Future<Result<Unit>> call(String conversationId, String myUid) =>
      _repo.deleteConversation(conversationId, myUid);
}

class EnsureConversationParams {
  const EnsureConversationParams({
    required this.myUid,
    required this.myNickname,
    required this.otherUid,
    required this.otherNickname,
  });

  final String myUid;
  final String myNickname;
  final String otherUid;
  final String otherNickname;
}

class EnsureConversation implements UseCase<String, EnsureConversationParams> {
  const EnsureConversation(this._repo);
  final ChatRepository _repo;

  @override
  Future<Result<String>> call(EnsureConversationParams p) =>
      _repo.ensureConversation(
        myUid: p.myUid,
        myNickname: p.myNickname,
        otherUid: p.otherUid,
        otherNickname: p.otherNickname,
      );
}

class SendMessageParams {
  const SendMessageParams(this.conversationId, this.senderId, this.text);
  final String conversationId;
  final String senderId;
  final String text;
}

class SendMessage implements UseCase<Unit, SendMessageParams> {
  const SendMessage(this._repo);
  final ChatRepository _repo;

  @override
  Future<Result<Unit>> call(SendMessageParams p) => _repo.sendMessage(
        conversationId: p.conversationId,
        senderId: p.senderId,
        text: p.text,
      );
}

class MarkReadParams {
  const MarkReadParams(this.conversationId, this.myUid);
  final String conversationId;
  final String myUid;
}

class MarkConversationRead implements UseCase<Unit, MarkReadParams> {
  const MarkConversationRead(this._repo);
  final ChatRepository _repo;

  @override
  Future<Result<Unit>> call(MarkReadParams p) =>
      _repo.markRead(p.conversationId, p.myUid);
}
