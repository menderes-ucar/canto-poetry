import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/ui_helpers.dart';
import '../../../injection_container.dart';
import '../domain/entities/report.dart';
import '../domain/usecases/submit_report.dart';

/// Şiir veya yorum şikayeti: neden seçtirir, gönderir, teşekkür eder.
Future<void> showReportSheet(
  BuildContext context, {
  required ReportTarget target,
  required String poemId,
  String? commentId,
  required String reportedUserId,
  required String reporterId,
  required String snippet,
}) async {
  final reason = await showModalBottomSheet<ReportReason>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              ctx.tr('report_reason'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
          for (final r in ReportReason.content)
            ListTile(
              title: Text(ctx.tr(r.l10nKey), style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(ctx, r),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (reason == null || !context.mounted) return;

  final result = await sl<SubmitReport>()(NewReport(
    target: target,
    poemId: poemId,
    commentId: commentId,
    reportedUserId: reportedUserId,
    reporterId: reporterId,
    reason: reason,
    snippet: snippet,
  ));
  if (!context.mounted) return;
  result.fold(
    (f) => showSnack(context, failureText(context, f)),
    (_) => showSnack(context, context.tr('report_sent')),
  );
}
