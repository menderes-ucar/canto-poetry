import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';

abstract class AuthRepository {
  /// Oturum açık kullanıcının uid'i (yoksa null) akışı.
  Stream<String?> watchAuthState();

  Future<Result<UserProfile>> getMyProfile();

  Future<Result<UserProfile>> register({
    required String email,
    required String password,
    required String nickname,
    required String firstName,
    required String lastName,
    required String lang,
  });

  Future<Result<UserProfile>> login(String email, String password);
  Future<Result<Unit>> logout();
  Future<Result<Unit>> sendPasswordReset(String email);
  Future<Result<Unit>> deleteAccount(String password);

  /// Kimlik token'ındaki `admin` claim'ini okur.
  Future<Result<bool>> isAdmin();

  Future<Result<Unit>> touchActivity();
}
