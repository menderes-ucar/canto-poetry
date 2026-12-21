import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_palette.dart';

/// `code == null` "tüm diller" seçimini temsil eder (iptal ile karışmasın diye sarmalayıcı).
class LanguagePick {
  const LanguagePick(this.code);
  final String? code;
}

Future<LanguagePick?> showLanguagePicker(
  BuildContext context, {
  String? selected,
  bool allowAll = false,
}) {
  return showModalBottomSheet<LanguagePick>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final p = ctx.palette;
      final maxH = MediaQuery.of(ctx).size.height * 0.75;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  ctx.tr('language'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (allowAll)
                      _tile(ctx, '🌍', ctx.tr('all_languages'), null, selected == null),
                    for (final l in supportedLanguages)
                      _tile(ctx, l.flag, l.nativeName, l.code, selected == l.code),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _tile(BuildContext ctx, String flag, String name, String? code, bool selected) {
  final p = ctx.palette;
  return ListTile(
    leading: Text(flag, style: const TextStyle(fontSize: 26)),
    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
    trailing: selected ? Icon(Icons.check_circle_rounded, color: p.accent) : null,
    onTap: () => Navigator.pop(ctx, LanguagePick(code)),
  );
}
