import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/pages/admin_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/presentation/pages/conversations_page.dart';
import '../../features/chat/presentation/pages/search_users_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/poems/presentation/pages/feed_page.dart';
import '../../features/poems/presentation/pages/poem_detail_page.dart';
import '../../features/poems/presentation/pages/write_poem_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import 'main_shell.dart';

/// Oturum durumuna göre yönlendiren router. AuthCubit akışı değiştiğinde yeniden değerlendirilir.
GoRouter buildRouter(AuthCubit auth) {
  const publicPaths = {'/welcome', '/login', '/register'};

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) {
      final status = auth.state.status;
      final loc = state.matchedLocation;

      if (status == AuthStatus.unknown)
        return loc == '/splash' ? null : '/splash';

      if (status == AuthStatus.unauthenticated) {
        return publicPaths.contains(loc) ? null : '/welcome';
      }

      // authenticated
      if (loc == '/splash' || publicPaths.contains(loc)) return '/home';
      if (loc.startsWith('/admin') && !auth.state.isAdmin) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomePage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const FeedPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/messages',
                builder: (_, __) => const ConversationsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const MyProfileTab()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/settings', builder: (_, __) => const SettingsPage()),
          ]),
        ],
      ),
      GoRoute(path: '/write', builder: (_, __) => const WritePoemPage()),
      GoRoute(
        path: '/poem/:id',
        builder: (_, s) => PoemDetailPage(poemId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/user/:uid',
        builder: (_, s) => UserProfilePage(uid: s.pathParameters['uid']!),
      ),
      GoRoute(
          path: '/edit-profile', builder: (_, __) => const EditProfilePage()),
      GoRoute(
          path: '/search-users', builder: (_, __) => const SearchUsersPage()),
      GoRoute(
        path: '/chat/:id',
        builder: (_, s) => ChatPage(
          conversationId: s.pathParameters['id']!,
          otherUid: s.uri.queryParameters['uid'] ?? '',
          otherNickname: s.uri.queryParameters['nick'] ?? '',
        ),
      ),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsPage()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminPage()),
    ],
  );
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
