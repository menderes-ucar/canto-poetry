import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/ui_helpers.dart';
import '../../../injection_container.dart';
import '../domain/usecases/chat_usecases.dart';

/// Onay alıp sohbeti siler. Silindiyse true döner.
Future<bool> confirmAndDeleteChat(
  BuildContext context,
  String conversationId,
  String myUid,
) async {
  final ok = await confirmDialog(
    context,
    message: context.tr('delete_chat_confirm'),
    confirmLabel: context.tr('delete_chat'),
  );
  if (!ok || !context.mounted) return false;
  final r = await sl<DeleteConversation>()(conversationId, myUid);
  if (!context.mounted) return false;
  return r.fold(
    (f) {
      showSnack(context, failureText(context, f));
      return false;
    },
    (_) {
      showSnack(context, context.tr('chat_deleted'));
      return true;
    },
  );
}
