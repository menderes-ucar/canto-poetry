import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/app_settings.dart';

abstract class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);

  /// Giriş yapılmışsa dil/bildirim tercihini sunucuya yazar ve push konularını günceller.
  Future<Result<Unit>> syncRemote(AppSettings settings);
}
