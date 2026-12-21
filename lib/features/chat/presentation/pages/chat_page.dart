import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/content_filter.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../blocks/domain/repositories/block_repository.dart';
import '../../../blocks/domain/usecases/block_usecases.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../cubit/chat_cubit.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({
    super.key,
    required this.conversationId,
    required this.otherUid,
    required this.otherNickname,
  });

  final String conversationId;
  final String otherUid;
  final String otherNickname;

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthCubit>().state.user!;
    return BlocProvider(
      create: (_) => ChatCubit(
        conversationId: conversationId,
        myUid: me.uid,
        watch: sl<WatchMessages>(),
        send: sl<SendMessage>(),
        markRead: sl<MarkConversationRead>(),
      ),
      child: _ChatView(myUid: me.uid, otherUid: otherUid, otherNickname: otherNickname),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({
    required this.myUid,
    required this.otherUid,
    required this.otherNickname,
  });

  final String myUid;
  final String otherUid;
  final String otherNickname;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _controller = TextEditingController();
  BlockStatus _block = const BlockStatus();

  @override
  void initState() {
    super.initState();
    _loadBlock();
  }

  Future<void> _loadBlock() async {
    final r = await sl<GetBlockStatus>()(BlockPairParams(widget.myUid, widget.otherUid));
    if (!mounted) return;
    r.fold((_) {}, (s) => setState(() => _block = s));
  }

  Future<void> _toggleBlock() async {
    final params = BlockPairParams(widget.myUid, widget.otherUid);
    if (!_block.blockedByMe) {
      final ok = await confirmDialog(
        context,
        message: context.tr('block_confirm'),
        confirmLabel: context.tr('block_user'),
      );
      if (!ok || !mounted) return;
    }
    final r = _block.blockedByMe
        ? await sl<UnblockUser>()(params)
        : await sl<BlockUser>()(params);
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        final nowBlocked = !_block.blockedByMe;
        setState(() => _block = BlockStatus(blockedByMe: nowBlocked, blockedMe: _block.blockedMe));
        showSnack(context, context.tr(nowBlocked ? 'user_blocked' : 'user_unblocked'));
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    if (ContentFilter.isInappropriate(text)) {
      showSnack(context, context.tr('err_inappropriate'));
      return;
    }
    _controller.clear();
    final ok = await context.read<ChatCubit>().send(text);
    if (!ok && mounted) _controller.text = text; // gönderilemediyse metni geri koy
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => context.push('/user/${widget.otherUid}'),
                  child: Row(
                    children: [
                      Avatar(name: widget.otherNickname, size: 38),
                      const SizedBox(width: 10),
                      Text(
                        widget.otherNickname,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (_) => _toggleBlock(),
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(ctx.tr(_block.blockedByMe ? 'unblock_user' : 'block_user')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                if (state.loading) return const LoadingView();
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: state.messages.length,
                  itemBuilder: (context, i) {
                    final m = state.messages[i];
                    final mine = m.senderId == widget.myUid;
                    return Align(
                      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: mine ? p.gradient : null,
                          color: mine ? null : p.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.border, width: 1.4),
                        ),
                        child: Text(
                          m.text,
                          style: TextStyle(
                            color: mine ? p.onAccent : p.text,
                            height: 1.35,
                            fontWeight: mine ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_block.any)
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                16 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: p.navBg,
                border: Border(top: BorderSide(color: p.border, width: 1.5)),
              ),
              child: Text(
                context.tr(_block.blockedByMe ? 'chat_blocked_by_me' : 'chat_blocked_me'),
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontWeight: FontWeight.w600),
              ),
            )
          else
          Container(
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              8,
              10 + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: p.navBg,
              border: Border(top: BorderSide(color: p.border, width: 1.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLength: AppConfig.messageMax,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: context.tr('type_message'),
                      counterText: '',
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _send,
                  icon: Icon(Icons.send_rounded, color: p.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
