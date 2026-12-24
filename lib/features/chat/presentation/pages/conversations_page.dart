import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/conversations_cubit.dart';
import '../delete_chat.dart';

/// Mesajlar sekmesi. ConversationsCubit MainShell'den sağlanır (rozet için de gerekli).
class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  Future<void> _delete(BuildContext context, String conversationId) async {
    final myUid = context.read<AuthCubit>().state.user?.uid;
    if (myUid == null) return;
    await confirmAndDeleteChat(context, conversationId, myUid);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('nav_messages'),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: p.onAccent,
                  ),
                  onPressed: () => context.push('/search-users'),
                  icon: const Icon(Icons.person_search_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ConversationsCubit, ConversationsState>(
              builder: (context, state) {
                if (state.loading) return const LoadingView();
                if (state.items.isEmpty) {
                  return EmptyView(
                    text: context.tr('no_conversations'),
                    icon: Icons.forum_rounded,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 110),
                  itemCount: state.items.length,
                  itemBuilder: (context, i) {
                    final c = state.items[i];
                    final accent = p.topicColor(i);
                    return Dismissible(
                      key: ValueKey(c.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        await _delete(context, c.id);
                        // Satır, canlı liste güncellenince kendiliğinden kalkar.
                        return false;
                      },
                      background: const Padding(
                        padding: EdgeInsetsDirectional.only(end: 32),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Icon(Icons.delete_rounded,
                              color: Color(0xFFFF4D6D), size: 30),
                        ),
                      ),
                      child: FlatCard(
                      accent: accent,
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      padding: const EdgeInsets.all(12),
                      onTap: () => context.push(
                        '/chat/${c.id}?uid=${c.otherUid}&nick=${Uri.encodeComponent(c.otherNickname)}',
                      ),
                      child: Row(
                        children: [
                          Avatar(name: c.otherNickname, size: 46),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.otherNickname,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.unread > 0 ? p.text : p.textMuted,
                                    fontWeight: c.unread > 0 ? FontWeight.w700 : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatDate(context, c.lastMessageAt),
                                style: TextStyle(color: p.textMuted, fontSize: 11),
                              ),
                              const SizedBox(height: 6),
                              if (c.unread > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: p.accent2,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${c.unread}',
                                    style: TextStyle(
                                      color: p.onAccent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          IconButton(
                            tooltip: context.tr('delete_chat'),
                            icon: Icon(Icons.delete_outline_rounded,
                                color: p.textMuted),
                            onPressed: () => _delete(context, c.id),
                          ),
                        ],
                      ),
                    ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
