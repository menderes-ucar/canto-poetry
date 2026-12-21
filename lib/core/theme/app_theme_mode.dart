enum AppThemeMode {
  milk,
  neon,
  dark;

  String get l10nKey => switch (this) {
        AppThemeMode.milk => 'theme_milk',
        AppThemeMode.neon => 'theme_neon',
        AppThemeMode.dark => 'theme_dark',
      };

  static AppThemeMode fromName(String? name) => AppThemeMode.values.firstWhere(
        (m) => m.name == name,
        orElse: () => AppThemeMode.milk,
      );
}
