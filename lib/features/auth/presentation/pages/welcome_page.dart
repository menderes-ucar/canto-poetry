import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../settings/presentation/widgets/theme_picker.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          children: [
            const PreferencesBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    const _Hero(),
                    const SizedBox(height: 36),
                    ShaderMask(
                      shaderCallback: (r) => p.gradient.createShader(r),
                      child: const Text(
                        AppConfig.appName,
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('welcome_title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('welcome_subtitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textMuted, fontSize: 15, height: 1.45),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: context.tr('register'),
              icon: Icons.edit_rounded,
              onPressed: () => context.push('/register'),
            ),
            const SizedBox(height: 14),
            GradientButton(
              label: context.tr('login'),
              outlined: true,
              onPressed: () => context.push('/login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Üç renkli, eğik 2D kart — metinsiz, dilden bağımsız dekoratif görsel.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget card(Color c, IconData icon, double angle, Offset offset) {
      return Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: angle * math.pi / 180,
          child: Container(
            width: 110,
            height: 130,
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border, width: 2),
              boxShadow: p.shadow(c),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: c),
                const SizedBox(height: 10),
                for (final w in [60.0, 44.0, 52.0])
                  Container(
                    width: w,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: c.withAlpha(90),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          card(p.accent3, Icons.nightlight_round, -12, const Offset(-86, 14)),
          card(p.accent2, Icons.favorite_rounded, 12, const Offset(86, 14)),
          card(p.accent, Icons.auto_stories_rounded, 0, const Offset(0, -6)),
        ],
      ),
    );
  }
}
