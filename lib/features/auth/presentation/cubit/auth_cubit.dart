import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isAdmin = false,
    this.submitting = false,
    this.failure,
    this.resetSent = false,
  });

  final AuthStatus status;
  final UserProfile? user;
  final bool isAdmin;
  final bool submitting;
  final Failure? failure;
  final bool resetSent;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool clearUser = false,
    bool? isAdmin,
    bool? submitting,
    Failure? failure,
    bool clearFailure = false,
    bool? resetSent,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        isAdmin: isAdmin ?? this.isAdmin,
        submitting: submitting ?? this.submitting,
        failure: clearFailure ? null : (failure ?? this.failure),
        resetSent: resetSent ?? this.resetSent,
      );

  @override
  List<Object?> get props =>
      [status, user, isAdmin, submitting, failure, resetSent];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required WatchAuthState watchAuthState,
    required GetMyProfile getMyProfile,
    required RegisterUser registerUser,
    required LoginUser loginUser,
    required LogoutUser logoutUser,
    required SendPasswordReset sendPasswordReset,
    required DeleteAccount deleteAccount,
    required CheckIsAdmin checkIsAdmin,
  })  : _getMyProfile = getMyProfile,
        _register = registerUser,
        _login = loginUser,
        _logout = logoutUser,
        _reset = sendPasswordReset,
        _delete = deleteAccount,
        _checkAdmin = checkIsAdmin,
        super(const AuthState()) {
    _sub = watchAuthState().listen(_onAuthChanged);
  }

  final GetMyProfile _getMyProfile;
  final RegisterUser _register;
  final LoginUser _login;
  final LogoutUser _logout;
  final SendPasswordReset _reset;
  final DeleteAccount _delete;
  final CheckIsAdmin _checkAdmin;

  StreamSubscription<String?>? _sub;

  /// Kayıt/giriş sürerken Auth akışının oluşturduğu ara olayları yoksay:
  /// profil belgesi henüz yazılmamış olabilir.
  bool _suppress = false;

  Future<void> _onAuthChanged(String? uid) async {
    if (_suppress) return;
    if (uid == null) {
      // Mevcut hata/yükleniyor bilgisini koru: kayıt başarısız olunca yetim hesabı silmek
      // bu olayı geç tetikleyebilir ve snackbar'ı yutmamalı.
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isAdmin: false,
      ));
      return;
    }
    await _loadSession();
  }

  Future<void> _loadSession() async {
    final profile = await _getMyProfile(const NoParams());
    await profile.fold(
      (f) async {
        // Profil yok / okunamıyor: oturumu kapat.
        await _logout(const NoParams());
        emit(AuthState(status: AuthStatus.unauthenticated, failure: f));
      },
      (user) async {
        if (user.isBanned) {
          await _logout(const NoParams());
          emit(const AuthState(
            status: AuthStatus.unauthenticated,
            failure: Failure(FailureCode.banned),
          ));
          return;
        }
        final admin = await _checkAdmin(const NoParams());
        emit(AuthState(
          status: AuthStatus.authenticated,
          user: user,
          isAdmin: admin.getOrElse(() => false),
        ));
      },
    );
  }

  Future<void> login(String email, String password) async {
    _suppress = true;
    emit(state.copyWith(submitting: true, clearFailure: true));
    final r = await _login(LoginParams(email, password));
    _suppress = false;
    await r.fold(
      (f) async => emit(state.copyWith(submitting: false, failure: f)),
      (_) async {
        await _loadSession();
        emit(state.copyWith(submitting: false));
      },
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String nickname,
    required String firstName,
    required String lastName,
    required String lang,
  }) async {
    _suppress = true;
    emit(state.copyWith(submitting: true, clearFailure: true));
    final r = await _register(RegisterParams(
      email: email,
      password: password,
      nickname: nickname,
      firstName: firstName,
      lastName: lastName,
      lang: lang,
    ));
    _suppress = false;
    await r.fold(
      (f) async => emit(state.copyWith(submitting: false, failure: f)),
      (_) async {
        await _loadSession();
        emit(state.copyWith(submitting: false));
      },
    );
  }

  Future<void> sendPasswordReset(String email) async {
    emit(
        state.copyWith(submitting: true, clearFailure: true, resetSent: false));
    final r = await _reset(email);
    r.fold(
      (f) => emit(state.copyWith(submitting: false, failure: f)),
      (_) => emit(state.copyWith(submitting: false, resetSent: true)),
    );
  }

  Future<void> logout() async {
    await _logout(const NoParams());
    // Auth akışı unauthenticated durumunu yayar.
  }

  Future<Failure?> deleteAccount(String password) async {
    final r = await _delete(password);
    return r.fold((f) => f, (_) => null);
  }

  /// Profil düzenlendikten sonra yerel kullanıcıyı tazeler.
  void updateUser(UserProfile user) => emit(state.copyWith(user: user));

  void clearMessages() =>
      emit(state.copyWith(clearFailure: true, resetSent: false));

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
