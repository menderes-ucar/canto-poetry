import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _convs =>
      _db.collection('conversations');

  @override
  Stream<List<Conversation>> watchConversations(String myUid) {
    return _convs
        .where('participants', arrayContains: myUid)
        .orderBy('lastMessageAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) {
      final list = <Conversation>[];
      for (final d in snap.docs) {
        final m = d.data();
        final last = (m['lastMessage'] as String?) ?? '';
        if (last.isEmpty) continue; // henüz mesaj atılmamış sohbetleri gizle
        // "Sildiğim" sohbet, ancak yeni mesaj gelirse tekrar görünür.
        final cleared = _clearedAt(m, myUid);
        if (cleared != null && !tsToDate(m['lastMessageAt']).isAfter(cleared)) {
          continue;
        }
        final participants = List<String>.from(m['participants'] as List);
        final otherUid = participants.firstWhere((u) => u != myUid, orElse: () => myUid);
        final nicks = Map<String, dynamic>.from(
            (m['participantNicknames'] as Map?) ?? const {});
        final unread = Map<String, dynamic>.from((m['unread'] as Map?) ?? const {});
        list.add(Conversation(
          id: d.id,
          otherUid: otherUid,
          otherNickname: (nicks[otherUid] as String?) ?? '?',
          lastMessage: last,
          lastMessageAt: tsToDate(m['lastMessageAt']),
          unread: (unread[myUid] as num?)?.toInt() ?? 0,
        ));
      }
      return list;
    });
  }

  /// Kullanıcının bu sohbeti en son sildiği an (hiç silmediyse null).
  DateTime? _clearedAt(Map<String, dynamic>? conv, String uid) {
    final map = conv?['clearedAt'];
    if (map is! Map || !map.containsKey(uid)) return null;
    // Bekleyen sunucu zamanı yerelde null görünür; tsToDate "şimdi" döndürür.
    return tsToDate(map[uid]);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(
      String conversationId, String myUid) async* {
    final conv = await _convs.doc(conversationId).get();
    final cleared = _clearedAt(conv.data(), myUid);
    yield* _convs
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) {
              final m = d.data();
              return ChatMessage(
                id: d.id,
                senderId: (m['senderId'] as String?) ?? '',
                text: (m['text'] as String?) ?? '',
                createdAt: tsToDate(m['createdAt']),
              );
            })
            .where((m) => cleared == null || m.createdAt.isAfter(cleared))
            .toList());
  }

  @override
  Future<Result<Unit>> deleteConversation(
          String conversationId, String myUid) =>
      guard(() async {
        await _convs.doc(conversationId).update({
          'clearedAt.$myUid': FieldValue.serverTimestamp(),
          'unread.$myUid': 0,
        });
        return unit;
      });

  @override
  Future<Result<String>> ensureConversation({
    required String myUid,
    required String myNickname,
    required String otherUid,
    required String otherNickname,
  }) =>
      guard(() async {
        final id = conversationIdFor(myUid, otherUid);
        final ref = _convs.doc(id);
        final snap = await ref.get();
        if (!snap.exists) {
          await ref.set({
            'participants': [myUid, otherUid],
            'participantNicknames': {myUid: myNickname, otherUid: otherNickname},
            'lastMessage': '',
            'lastMessageAt': FieldValue.serverTimestamp(),
            'unread': {myUid: 0, otherUid: 0},
          });
        }
        return id;
      });

  @override
  Future<Result<Unit>> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) =>
      guard(() async {
        await _convs.doc(conversationId).collection('messages').add({
          'senderId': senderId,
          'text': text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return unit;
      });

  @override
  Future<Result<Unit>> markRead(String conversationId, String myUid) =>
      guard(() async {
        await _convs.doc(conversationId).update({'unread.$myUid': 0});
        return unit;
      });
}
