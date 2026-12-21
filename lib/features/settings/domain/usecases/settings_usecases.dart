import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class LoadSettings {
  const LoadSettings(this._repo);
  final SettingsRepository _repo;

  AppSettings call() => _repo.load();
}

class SaveSettings {
  const SaveSettings(this._repo);
  final SettingsRepository _repo;

  Future<void> call(AppSettings s) => _repo.save(s);
}

class SyncRemoteSettings {
  const SyncRemoteSettings(this._repo);
  final SettingsRepository _repo;

  Future<Result<Unit>> call(AppSettings s) => _repo.syncRemote(s);
}
