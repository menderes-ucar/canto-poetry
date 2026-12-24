import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/ui_helpers.dart';
import '../../../injection_container.dart';
import '../../reports/presentation/user_report_dialog.dart';
import '../domain/repositories/block_repository.dart';
import '../domain/usecases/block_usecases.dart';
import 'blocked_store.dart';

/// Üç nokta menüsü: şikayet et, engelle / engeli kaldır ve isteğe bağlı
/// sohbeti sil.
class UserActionsMenu extends StatelessWidget {
  const UserActionsMenu({
    super.key,
    required this.myUid,
    required this.otherUid,
    required this.block,
    required this.onBlockChanged,
    this.reportSnippet = _empty,
    this.conversationId,
    this.onDeleteChat,
  });

  final String myUid;
  final String otherUid;
  final BlockStatus block;
  final ValueChanged<BlockStatus> onBlockChanged;

  /// Şikayete eklenecek kanıt metni (ör. karşı tarafın son mesajları).
  final String Function() reportSnippet;
  final String? conversationId;
  final VoidCallback? onDeleteChat;

  static String _empty() => '';

  Future<void> _toggleBlock(BuildContext context) async {
    final params = BlockPairParams(myUid, otherUid);
    final wasBlocked = block.blockedByMe;
    if (!wasBlocked) {
      final ok = await confirmDialog(
        context,
        message: context.tr('block_confirm'),
        confirmLabel: context.tr('block_user'),
      );
      if (!ok || !context.mounted) return;
    }
    final r = wasBlocked
        ? await sl<UnblockUser>()(params)
        : await sl<BlockUser>()(params);
    if (!context.mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        final store = sl<BlockedStore>();
        wasBlocked ? store.remove(otherUid) : store.add(otherUid);
        onBlockChanged(BlockStatus(
          blockedByMe: !wasBlocked,
          blockedMe: block.blockedMe,
        ));
        showSnack(context,
            context.tr(wasBlocked ? 'user_unblocked' : 'user_blocked'));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'report':
            showUserReportDialog(
              context,
              reportedUserId: otherUid,
              reporterId: myUid,
              snippet: reportSnippet(),
              conversationId: conversationId,
            );
          case 'block':
            _toggleBlock(context);
          case 'delete':
            onDeleteChat?.call();
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem(value: 'report', child: Text(ctx.tr('report_user'))),
        PopupMenuItem(
          value: 'block',
          child:
              Text(ctx.tr(block.blockedByMe ? 'unblock_user' : 'block_user')),
        ),
        if (onDeleteChat != null)
          PopupMenuItem(value: 'delete', child: Text(ctx.tr('delete_chat'))),
      ],
    );
  }
}
