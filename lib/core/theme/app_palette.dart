import 'package:flutter/material.dart';

import '../utils/color_x.dart';
import 'app_theme_mode.dart';

/// Üç tema için tüm renkleri ve "2D kart" stilini tek yerde toplayan eklenti.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.mode,
    required this.bg,
    required this.card,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accent2,
    required this.accent3,
    required this.onAccent,
    required this.border,
    required this.navBg,
    required this.blobOpacity,
  });

  final AppThemeMode mode;
  final Color bg;
  final Color card;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color accent2;
  final Color accent3;
  final Color onAccent;
  final Color border;
  final Color navBg;
  final double blobOpacity;

  bool get isNeon => mode == AppThemeMode.neon;
  bool get isDark => mode != AppThemeMode.milk;

  LinearGradient get gradient => LinearGradient(
        colors: [accent, accent2],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  Color topicColor(int index) => [accent, accent2, accent3][index % 3];

  /// 2D görünüm: neon temada parlama, diğerlerinde sert (blur'suz) ofset gölge.
  List<BoxShadow> shadow(Color c) => isNeon
      ? [BoxShadow(color: c.o(0.45), blurRadius: 18)]
      : [BoxShadow(color: c.o(0.9), offset: const Offset(4, 4))];

  static const milk = AppPalette(
    mode: AppThemeMode.milk,
    bg: Color(0xFFFBF7F0),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF2A2340),
    textMuted: Color(0xFF7A7390),
    accent: Color(0xFF7B5CFA),
    accent2: Color(0xFFFF6FA5),
    accent3: Color(0xFF1FC8B0),
    onAccent: Color(0xFFFFFFFF),
    border: Color(0xFF2A2340),
    navBg: Color(0xFFFFFFFF),
    blobOpacity: 0.22,
  );

  static const neon = AppPalette(
    mode: AppThemeMode.neon,
    bg: Color(0xFF0A0A18),
    card: Color(0xFF14142B),
    text: Color(0xFFF3F3FF),
    textMuted: Color(0xFF9A9AC0),
    accent: Color(0xFF00F0D0),
    accent2: Color(0xFFFF3DDC),
    accent3: Color(0xFFC8FF00),
    onAccent: Color(0xFF0A0A18),
    border: Color(0x9900F0D0),
    navBg: Color(0xFF10102A),
    blobOpacity: 0.28,
  );

  static const dark = AppPalette(
    mode: AppThemeMode.dark,
    bg: Color(0xFF000000),
    card: Color(0xFF121212),
    text: Color(0xFFF2F2F2),
    textMuted: Color(0xFF8C8C8C),
    accent: Color(0xFFFF6B4A),
    accent2: Color(0xFFFFC145),
    accent3: Color(0xFF8F7CFF),
    onAccent: Color(0xFF111111),
    border: Color(0xFF2C2C2C),
    navBg: Color(0xFF0E0E0E),
    blobOpacity: 0.16,
  );

  static AppPalette of(AppThemeMode mode) => switch (mode) {
        AppThemeMode.milk => milk,
        AppThemeMode.neon => neon,
        AppThemeMode.dark => dark,
      };

  @override
  AppPalette copyWith({Color? accent}) => AppPalette(
        mode: mode,
        bg: bg,
        card: card,
        text: text,
        textMuted: textMuted,
        accent: accent ?? this.accent,
        accent2: accent2,
        accent3: accent3,
        onAccent: onAccent,
        border: border,
        navBg: navBg,
        blobOpacity: blobOpacity,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      other is AppPalette ? (t < 0.5 ? this : other) : this;
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
