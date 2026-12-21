import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme_mode.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

class SettingsState extends Equatable {
  const SettingsState(this.settings);

  final AppSettings settings;

  String get languageCode => settings.languageCode;
  AppThemeMode get theme => settings.theme;
  bool get notificationsEnabled => settings.notificationsEnabled;

  @override
  List<Object?> get props => [settings];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(LoadSettings load, this._save, this._sync)
      : super(SettingsState(load()));

  final SaveSettings _save;
  final SyncRemoteSettings _sync;

  Future<void> setLanguage(String code) =>
      _update(state.settings.copyWith(languageCode: code));

  Future<void> setTheme(AppThemeMode mode) =>
      _update(state.settings.copyWith(theme: mode));

  Future<void> setNotifications(bool enabled) =>
      _update(state.settings.copyWith(notificationsEnabled: enabled));

  /// Giriş yapıldığında yerel tercihleri sunucuya yansıtır.
  Future<void> syncRemote() => _sync(state.settings);

  Future<void> _update(AppSettings next) async {
    if (next == state.settings) return;
    emit(SettingsState(next));
    await _save(next);
    await _sync(next);
  }
}
