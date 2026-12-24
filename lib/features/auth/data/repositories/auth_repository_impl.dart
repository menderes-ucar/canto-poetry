import 'package:dartz/dartz.dart';

import '../../../../core/data/guard.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._push);

  final AuthRemoteDataSource _remote;
  final NotificationService _push;

  @override
  Stream<String?> watchAuthState() => _remote.authChanges();

  @override
  Future<Result<UserProfile>> getMyProfile() => guard(_remote.getMyProfile);

  @override
  Future<Result<UserProfile>> register({
    required String email,
    required String password,
    required String nickname,
    required String firstName,
    required String lastName,
    required String lang,
  }) =>
      guard(() => _remote.register(
            email: email,
            password: password,
            nickname: nickname,
            firstName: firstName,
            lastName: lastName,
            lang: lang,
          ));

  @override
  Future<Result<UserProfile>> login(String email, String password) =>
      guard(() => _remote.login(email, password));

  @override
  Future<Result<Unit>> logout() => guard(() async {
        await _push.unregister(); // önce token'ı sil, sonra çıkış yap
        await _remote.signOut();
        return unit;
      });

  @override
  Future<Result<Unit>> sendPasswordReset(String email) => guard(() async {
        await _remote.sendPasswordReset(email);
        return unit;
      });

  @override
  Future<Result<Unit>> deleteAccount(String password) => guard(() async {
        await _remote.deleteAccount(password);
        await _push.unregister();
        return unit;
      });

  @override
  Future<Result<bool>> isAdmin() => guard(_remote.isAdmin);

  @override
  Future<Result<Unit>> touchActivity() => guard(() async {
        await _remote.touchActivity();
        return unit;
      });
}
