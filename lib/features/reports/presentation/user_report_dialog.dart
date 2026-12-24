import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/ui_helpers.dart';
import '../../../injection_container.dart';
import '../domain/entities/report.dart';
import '../domain/usecases/submit_report.dart';

/// Kullanıcı şikayeti: açılır listeden neden + isteğe bağlı açıklama.
Future<void> showUserReportDialog(
  BuildContext context, {
  required String reportedUserId,
  required String reporterId,
  required String snippet,
  String? conversationId,
}) async {
  final input = await showDialog<(ReportReason, String)>(
    context: context,
    builder: (_) => const _UserReportDialog(),
  );
  if (input == null || !context.mounted) return;

  final result = await sl<SubmitReport>()(NewReport(
    target: ReportTarget.user,
    poemId: '',
    reportedUserId: reportedUserId,
    reporterId: reporterId,
    reason: input.$1,
    details: input.$2,
    snippet: snippet,
    conversationId: conversationId,
  ));
  if (!context.mounted) return;
  result.fold(
    (f) => showSnack(context, failureText(context, f)),
    (_) => showSnack(context, context.tr('report_sent')),
  );
}

class _UserReportDialog extends StatefulWidget {
  const _UserReportDialog();

  @override
  State<_UserReportDialog> createState() => _UserReportDialogState();
}

class _UserReportDialogState extends State<_UserReportDialog> {
  final _details = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(context.tr('report_user')),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<ReportReason>(
              initialValue: _reason,
              isExpanded: true,
              menuMaxHeight: 360,
              decoration:
                  InputDecoration(labelText: context.tr('report_reason_label')),
              items: [
                for (final r in ReportReason.user)
                  DropdownMenuItem(
                    value: r,
                    child: Text(context.tr(r.l10nKey),
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _reason = v),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _details,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              decoration:
                  InputDecoration(labelText: context.tr('report_details')),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cancel')),
        ),
        TextButton(
          onPressed: _reason == null
              ? null
              : () =>
                  Navigator.pop(context, (_reason!, _details.text.trim())),
          child: Text(context.tr('report')),
        ),
      ],
    );
  }
}
