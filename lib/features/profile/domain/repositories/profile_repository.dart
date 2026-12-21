import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<Result<UserProfile>> getProfile(String uid);

  Future<Result<Unit>> updateProfile({
    required String uid,
    required String bio,
    required String firstName,
    required String lastName,
  });

  /// Kullanıcı adının BAŞINA göre arama (küçük/büyük harf duyarsız).
  Future<Result<List<UserProfile>>> searchUsers(String query);
}
