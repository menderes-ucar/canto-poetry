import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

class ConversationsState extends Equatable {
  const ConversationsState({this.items = const [], this.loading = true, this.error = false});

  final List<Conversation> items;
  final bool loading;
  final bool error;

  int get totalUnread => items.fold(0, (a, c) => a + c.unread);

  @override
  List<Object?> get props => [items, loading, error];
}

class ConversationsCubit extends Cubit<ConversationsState> {
  ConversationsCubit(WatchConversations watch, String myUid)
      : super(const ConversationsState()) {
    _sub = watch(myUid).listen(
      (list) => emit(ConversationsState(items: list, loading: false)),
      onError: (_) => emit(const ConversationsState(loading: false, error: true)),
    );
  }

  StreamSubscription<List<Conversation>>? _sub;

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
