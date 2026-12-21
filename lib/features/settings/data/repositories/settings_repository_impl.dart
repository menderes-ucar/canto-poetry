import 'dart:ui' show PlatformDispatcher;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme_mode.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs, this._auth, this._db, this._push);

  final SharedPreferences _prefs;
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final NotificationService _push;
  static const _kNotifConsent = 'settings_notifications_consent_v1';
  static const _kLang = 'settings_lang';
  static const _kTheme = 'settings_theme';
  static const _kNotif = 'settings_notifications';

  @override
  AppSettings load() {
    final device = PlatformDispatcher.instance.locale.languageCode;
    final saved = _prefs.getString(_kLang);
    final lang = (saved != null && isSupportedLanguage(saved))
        ? saved
        : (isSupportedLanguage(device) ? device : 'en');
    return AppSettings(
      languageCode: lang,
      theme: AppThemeMode.fromName(_prefs.getString(_kTheme)),
      notificationsEnabled: _prefs.getBool(_kNotifConsent) == true &&
          (_prefs.getBool(_kNotif) ?? false),
    );
  }

  @override
  Future<void> save(AppSettings s) async {
    await _prefs.setString(_kLang, s.languageCode);
    await _prefs.setString(_kTheme, s.theme.name);
    await _prefs.setBool(_kNotif, s.notificationsEnabled);
    if (s.notificationsEnabled) {
      await _prefs.setBool(_kNotifConsent, true);
    }
  }

  @override
  Future<Result<Unit>> syncRemote(AppSettings s) {
    return guard(() async {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return unit;
      await _db.collection('users').doc(uid).update({
        'lang': s.languageCode,
        'notificationsEnabled': s.notificationsEnabled,
      });
      await _push.applyPreferences(
        lang: s.languageCode,
        enabled: s.notificationsEnabled,
      );
      return unit;
    });
  }
}
