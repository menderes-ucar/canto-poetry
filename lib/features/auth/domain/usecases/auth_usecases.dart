import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repo);
  final AuthRepository _repo;

  Stream<String?> call() => _repo.watchAuthState();
}

class GetMyProfile implements UseCase<UserProfile, NoParams> {
  const GetMyProfile(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<UserProfile>> call(NoParams params) => _repo.getMyProfile();
}

class RegisterParams {
  const RegisterParams({
    required this.email,
    required this.password,
    required this.nickname,
    required this.firstName,
    required this.lastName,
    required this.lang,
  });

  final String email;
  final String password;
  final String nickname;
  final String firstName;
  final String lastName;
  final String lang;
}

class RegisterUser implements UseCase<UserProfile, RegisterParams> {
  const RegisterUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<UserProfile>> call(RegisterParams p) => _repo.register(
        email: p.email,
        password: p.password,
        nickname: p.nickname,
        firstName: p.firstName,
        lastName: p.lastName,
        lang: p.lang,
      );
}

class LoginParams {
  const LoginParams(this.email, this.password);
  final String email;
  final String password;
}

class LoginUser implements UseCase<UserProfile, LoginParams> {
  const LoginUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<UserProfile>> call(LoginParams p) =>
      _repo.login(p.email, p.password);
}

class LogoutUser implements UseCase<Unit, NoParams> {
  const LogoutUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<Unit>> call(NoParams params) => _repo.logout();
}

class SendPasswordReset implements UseCase<Unit, String> {
  const SendPasswordReset(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<Unit>> call(String email) => _repo.sendPasswordReset(email);
}

class DeleteAccount implements UseCase<Unit, String> {
  const DeleteAccount(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<Unit>> call(String password) => _repo.deleteAccount(password);
}

class CheckIsAdmin implements UseCase<bool, NoParams> {
  const CheckIsAdmin(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<bool>> call(NoParams params) => _repo.isAdmin();
}

class TouchActivity implements UseCase<Unit, NoParams> {
  const TouchActivity(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<Unit>> call(NoParams params) => _repo.touchActivity();
}
