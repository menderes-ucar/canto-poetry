import 'package:equatable/equatable.dart';

import '../../../../core/theme/app_theme_mode.dart';

class AppSettings extends Equatable {
  const AppSettings({
    required this.languageCode,
    required this.theme,
    required this.notificationsEnabled,
  });

  final String languageCode;
  final AppThemeMode theme;
  final bool notificationsEnabled;

  AppSettings copyWith({
    String? languageCode,
    AppThemeMode? theme,
    bool? notificationsEnabled,
  }) =>
      AppSettings(
        languageCode: languageCode ?? this.languageCode,
        theme: theme ?? this.theme,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  @override
  List<Object?> get props => [languageCode, theme, notificationsEnabled];
}
