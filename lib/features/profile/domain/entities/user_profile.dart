import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.nickname,
    this.bio = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.lang = 'en',
    this.isBanned = false,
    this.poemCount = 0,
    this.totalLikes = 0,
    this.notificationsEnabled = true,
  });

  final String uid;
  final String nickname;
  final String bio;

  /// Yalnızca kullanıcının kendi profilinde / admin için dolu gelir (gizli alan).
  final String firstName;
  final String lastName;
  final String email;

  final String lang;
  final bool isBanned;
  final int poemCount;
  final int totalLikes;
  final bool notificationsEnabled;

  UserProfile copyWith({String? bio, String? firstName, String? lastName}) =>
      UserProfile(
        uid: uid,
        nickname: nickname,
        bio: bio ?? this.bio,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email,
        lang: lang,
        isBanned: isBanned,
        poemCount: poemCount,
        totalLikes: totalLikes,
        notificationsEnabled: notificationsEnabled,
      );

  @override
  List<Object?> get props => [
        uid,
        nickname,
        bio,
        firstName,
        lastName,
        email,
        lang,
        isBanned,
        poemCount,
        totalLikes,
        notificationsEnabled,
      ];
}
