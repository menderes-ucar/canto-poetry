import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../../core/services/share_service.dart';
import '../../domain/entities/poem.dart';

Future<void> showSharePoemSheet(BuildContext context, Poem poem) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ShareSheet(poem: poem),
  );
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.poem});

  final Poem poem;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _key = GlobalKey();
  bool _busy = false;

  Future<void> _run(Future<void> Function(ShareService s) action) async {
    setState(() => _busy = true);
    try {
      await action(sl<ShareService>());
    } catch (_) {
      if (mounted) showSnack(context, context.tr('err_generic'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final poem = widget.poem;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RepaintBoundary(key: _key, child: _ShareCard(poem: poem)),
              const SizedBox(height: 20),
              GradientButton(
                label: context.tr('share_image'),
                icon: Icons.image_rounded,
                loading: _busy,
                onPressed: () => _run((s) => s.shareImage(_key, fileName: 'poem_${poem.id}')),
              ),
              const SizedBox(height: 12),
              GradientButton(
                label: context.tr('share_pdf'),
                icon: Icons.picture_as_pdf_rounded,
                outlined: true,
                onPressed: _busy
                    ? null
                    : () => _run((s) => s.sharePdf(_key, fileName: 'poem_${poem.id}')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paylaşılan görselin kendisi: her temada aynı görünsün diye sabit süt-beyaz palet.
class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.poem});

  final Poem poem;

  @override
  Widget build(BuildContext context) {
    const p = AppPalette.milk;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.border, width: 2),
          boxShadow: [BoxShadow(color: p.accent, offset: const Offset(6, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              poem.title,
              style: TextStyle(
                color: p.text,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (poem.content.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                poem.content,
                style: TextStyle(color: p.text, fontSize: 16, height: 1.6),
              ),
            ],
            for (final url in poem.images) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(url, fit: BoxFit.fitWidth, width: double.infinity),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '— ${poem.authorNickname}',
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  AppConfig.appName,
                  style: TextStyle(color: p.textMuted, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
