import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.uid,
    required super.nickname,
    super.bio,
    super.firstName,
    super.lastName,
    super.email,
    super.lang,
    super.isBanned,
    super.poemCount,
    super.totalLikes,
    super.notificationsEnabled,
  });

  factory UserProfileModel.fromMap(
    String uid,
    Map<String, dynamic> m, {
    Map<String, dynamic>? private,
  }) {
    return UserProfileModel(
      uid: uid,
      nickname: (m['nickname'] as String?) ?? '?',
      bio: (m['bio'] as String?) ?? '',
      firstName: (private?['firstName'] as String?) ?? '',
      lastName: (private?['lastName'] as String?) ?? '',
      email: (private?['email'] as String?) ?? '',
      lang: (m['lang'] as String?) ?? 'en',
      isBanned: (m['isBanned'] as bool?) ?? false,
      poemCount: (m['poemCount'] as num?)?.toInt() ?? 0,
      totalLikes: (m['totalLikes'] as num?)?.toInt() ?? 0,
      notificationsEnabled: (m['notificationsEnabled'] as bool?) ?? true,
    );
  }
}
