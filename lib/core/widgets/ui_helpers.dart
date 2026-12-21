import 'package:flutter/material.dart';

import '../error/failures.dart';
import '../l10n/app_localizations.dart';

String failureText(BuildContext context, Failure f) {
  final key = switch (f.code) {
    FailureCode.network => 'err_network',
    FailureCode.credentials => 'err_credentials',
    FailureCode.emailInUse => 'err_email_in_use',
    FailureCode.weakPassword => 'err_password',
    FailureCode.nicknameTaken => 'err_nickname_taken',
    FailureCode.banned => 'err_banned',
    FailureCode.tooManyRequests => 'err_many',
    _ => 'err_generic',
  };
  return context.tr(key);
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Silme gibi geri alınamaz işlemler için onay penceresi.
Future<bool> confirmDialog(
  BuildContext context, {
  required String message,
  String? confirmLabel,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.tr('cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel ?? ctx.tr('confirm'),
            style: const TextStyle(color: Color(0xFFFF4D6D)),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}
