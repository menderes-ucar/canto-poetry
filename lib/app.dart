import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/l10n/app_language.dart';
import 'core/l10n/app_localizations.dart';
import 'core/navigation/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'injection_container.dart';
import 'core/usecase/usecase.dart';

class PoetryApp extends StatefulWidget {
  const PoetryApp({super.key});

  @override
  State<PoetryApp> createState() => _PoetryAppState();
}

class _PoetryAppState extends State<PoetryApp> with WidgetsBindingObserver {
  late final SettingsCubit _settings = sl<SettingsCubit>();
  late final AuthCubit _auth = sl<AuthCubit>();
  late final _router = buildRouter(_auth);
  late final NotificationService _push = sl<NotificationService>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Bildirime dokunma → ilgili ekrana git.
    _push.onTap = _route;
    final pending = _push.takePendingTap();
    if (pending != null) {
      // Oturum/yönlendirme hazır olduktan sonra uygula.
      WidgetsBinding.instance.addPostFrameCallback((_) => _route(pending));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _auth.state.status == AuthStatus.authenticated) {
      sl<TouchActivity>()(const NoParams());

      final settings = _settings.state;

      _push
          .refreshPermissionState(
        lang: settings.languageCode,
        enabled: settings.notificationsEnabled,
      )
          .then((authorized) {
        if (!authorized &&
            mounted &&
            _settings.state.notificationsEnabled) {
          _settings.setNotifications(false);
        }
      });
    }
  }

  void _route(Map<String, dynamic> data) {
    if (_auth.state.status != AuthStatus.authenticated) return;
    final poemId = data['poemId'] as String?;
    final convId = data['conversationId'] as String?;
    if (poemId != null && poemId.isNotEmpty) {
      _router.push('/poem/$poemId');
    } else if (convId != null && convId.isNotEmpty) {
      final uid = data['otherUid'] as String? ?? '';
      final nick = Uri.encodeComponent(data['otherNickname'] as String? ?? '');
      _router.push('/chat/$convId?uid=$uid&nick=$nick');
    } else {
      _router.go('/home');
    }
  }

  /// Giriş yapılınca: bildirim token'ı + tercih eşitleme + aktivite zamanı.
  Future<void> _onAuthenticated(String uid) async {
    final s = _settings.state;
    await _push.onUserSignedIn(
      uid: uid,
      lang: s.languageCode,
      enabled: s.notificationsEnabled,
    );
    await _settings.syncRemote();
    await sl<TouchActivity>()(const NoParams());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settings),
        BlocProvider.value(value: _auth),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (a, b) =>
            a.status != b.status && b.status == AuthStatus.authenticated,
        listener: (_, state) => _onAuthenticated(state.user!.uid),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, s) {
            return MaterialApp.router(
              title: AppConfig.appName,
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
              theme: AppTheme.of(s.theme),
              locale: Locale(s.languageCode),
              supportedLocales: [
                for (final l in supportedLanguages) Locale(l.code),
              ],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // Arapça için otomatik sağdan-sola yerleşim Directionality tarafından yönetilir.
              builder: (context, child) => child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }
}
