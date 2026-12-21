import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_theme_mode.dart';
import '../../../../core/widgets/language_picker.dart';
import '../cubit/settings_cubit.dart';

/// 3 temanın önizlemeli seçici (Ayarlar sayfası).
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Row(
          children: [
            for (final m in AppThemeMode.values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _ThemeTile(
                    mode: m,
                    selected: state.theme == m,
                    onTap: () => context.read<SettingsCubit>().setTheme(m),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.mode, required this.selected, required this.onTap});

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = AppPalette.of(mode);
    final current = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: preview.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? current.accent : current.border,
            width: selected ? 3 : 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _dot(preview.accent),
                _dot(preview.accent2),
                _dot(preview.accent3),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              context.tr(mode.l10nKey),
              style: TextStyle(
                color: preview.text,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 14,
        height: 14,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}

/// Giriş / kayıt ekranlarının üstündeki kompakt dil + tema seçici.
class PreferencesBar extends StatelessWidget {
  const PreferencesBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final lang = languageByCode(state.languageCode);
        return Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final pick = await showLanguagePicker(
                  context,
                  selected: state.languageCode,
                );
                if (pick?.code != null && context.mounted) {
                  context.read<SettingsCubit>().setLanguage(pick!.code!);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(lang.flag, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      lang.nativeName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Icon(Icons.expand_more_rounded, size: 20),
                  ],
                ),
              ),
            ),
            const Spacer(),
            for (final m in AppThemeMode.values)
              GestureDetector(
                onTap: () => context.read<SettingsCubit>().setTheme(m),
                child: Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsetsDirectional.only(start: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppPalette.of(m).bg, AppPalette.of(m).accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0.45, 0.45],
                    ),
                    border: Border.all(
                      color: state.theme == m ? p.accent : p.border,
                      width: state.theme == m ? 3 : 1.5,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
