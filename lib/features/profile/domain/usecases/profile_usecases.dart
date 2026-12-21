import 'package:dartz/dartz.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfile implements UseCase<UserProfile, IdParams> {
  const GetProfile(this._repo);
  final ProfileRepository _repo;

  @override
  Future<Result<UserProfile>> call(IdParams p) => _repo.getProfile(p.id);
}

class UpdateProfileParams {
  const UpdateProfileParams({
    required this.uid,
    required this.bio,
    required this.firstName,
    required this.lastName,
  });

  final String uid;
  final String bio;
  final String firstName;
  final String lastName;
}

class UpdateProfile implements UseCase<Unit, UpdateProfileParams> {
  const UpdateProfile(this._repo);
  final ProfileRepository _repo;

  @override
  Future<Result<Unit>> call(UpdateProfileParams p) => _repo.updateProfile(
        uid: p.uid,
        bio: p.bio,
        firstName: p.firstName,
        lastName: p.lastName,
      );
}

class SearchUsers implements UseCase<List<UserProfile>, String> {
  const SearchUsers(this._repo);
  final ProfileRepository _repo;

  @override
  Future<Result<List<UserProfile>>> call(String query) =>
      _repo.searchUsers(query);
}
