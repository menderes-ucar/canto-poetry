import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

class ChatState extends Equatable {
  const ChatState({this.messages = const [], this.loading = true, this.sending = false});

  /// En yeni mesaj başta (ListView reverse: true ile kullanılır).
  final List<ChatMessage> messages;
  final bool loading;
  final bool sending;

  @override
  List<Object?> get props => [messages, loading, sending];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required this.conversationId,
    required this.myUid,
    required WatchMessages watch,
    required SendMessage send,
    required MarkConversationRead markRead,
  })  : _send = send,
        _markRead = markRead,
        super(const ChatState()) {
    _sub = watch(conversationId, myUid).listen((list) {
      emit(ChatState(messages: list, loading: false));
      // Ekran açıkken gelen mesajlar da okunmuş sayılır.
      _markRead(MarkReadParams(conversationId, myUid));
    }, onError: (_) => emit(const ChatState(loading: false)));
  }

  final String conversationId;
  final String myUid;
  final SendMessage _send;
  final MarkConversationRead _markRead;
  StreamSubscription<List<ChatMessage>>? _sub;

  Future<bool> send(String text) async {
    final t = text.trim();
    if (t.isEmpty || state.sending) return false;
    emit(ChatState(messages: state.messages, loading: false, sending: true));
    final r = await _send(SendMessageParams(conversationId, myUid, t));
    if (isClosed) return false;
    emit(ChatState(messages: state.messages, loading: false));
    return r.isRight();
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
