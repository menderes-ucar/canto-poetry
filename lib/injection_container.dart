import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/services/notification_service.dart';
import 'core/services/share_service.dart';
import 'features/admin/data/repositories/admin_repository_impl.dart';
import 'features/admin/domain/repositories/admin_repository.dart';
import 'features/admin/domain/usecases/admin_usecases.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/blocks/data/repositories/block_repository_impl.dart';
import 'features/blocks/domain/repositories/block_repository.dart';
import 'features/blocks/domain/usecases/block_usecases.dart';
import 'features/blocks/presentation/blocked_store.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/domain/usecases/chat_usecases.dart';
import 'features/comments/data/repositories/comment_repository_impl.dart';
import 'features/comments/domain/repositories/comment_repository.dart';
import 'features/comments/domain/usecases/comment_usecases.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/notifications/domain/repositories/notification_repository.dart';
import 'features/notifications/domain/usecases/notification_usecases.dart';
import 'features/poems/data/datasources/poem_remote_data_source.dart';
import 'features/poems/data/repositories/poem_repository_impl.dart';
import 'features/poems/domain/repositories/poem_repository.dart';
import 'features/poems/domain/usecases/poem_usecases.dart';
import 'features/poems/presentation/cubit/feed_cubit.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/profile_usecases.dart';
import 'features/reports/data/repositories/report_repository_impl.dart';
import 'features/reports/domain/repositories/report_repository.dart';
import 'features/reports/domain/usecases/submit_report.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/domain/usecases/settings_usecases.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

final sl = GetIt.instance;

/// Tüm bağımlılıkları kaydeder. Katmanlar: dış servisler → repository → use case → cubit.
Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Dış servisler
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton(() => FirebaseAuth.instance)
    ..registerLazySingleton(() => FirebaseFirestore.instance)
    ..registerLazySingleton(() => FirebaseStorage.instance)
    ..registerLazySingleton(() => FirebaseMessaging.instance)
    ..registerLazySingleton(
      () => FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion),
    )
    ..registerLazySingleton(() => FlutterLocalNotificationsPlugin())
    ..registerLazySingleton(BlockedStore.new)
    ..registerLazySingleton(
      () => NotificationService(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton(ShareService.new);

  // Repository'ler (domain arayüzü → data uygulaması)
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(AuthRemoteDataSource(sl(), sl(), sl()), sl()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<PoemRepository>(
      () => PoemRepositoryImpl(PoemRemoteDataSource(sl(), sl(), sl())),
    )
    ..registerLazySingleton<CommentRepository>(() => CommentRepositoryImpl(sl()))
    ..registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()))
    ..registerLazySingleton<BlockRepository>(() => BlockRepositoryImpl(sl()))
    ..registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(sl()))
    ..registerLazySingleton<AdminRepository>(() => AdminRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(sl()),
    );

  // Use case'ler
  sl
    // auth
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => GetMyProfile(sl()))
    ..registerLazySingleton(() => RegisterUser(sl()))
    ..registerLazySingleton(() => LoginUser(sl()))
    ..registerLazySingleton(() => LogoutUser(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => DeleteAccount(sl()))
    ..registerLazySingleton(() => CheckIsAdmin(sl()))
    ..registerLazySingleton(() => TouchActivity(sl()))
    // settings
    ..registerLazySingleton(() => LoadSettings(sl()))
    ..registerLazySingleton(() => SaveSettings(sl()))
    ..registerLazySingleton(() => SyncRemoteSettings(sl()))
    // poems
    ..registerLazySingleton(() => GetPoems(sl()))
    ..registerLazySingleton(() => GetUserPoems(sl()))
    ..registerLazySingleton(() => GetPoem(sl()))
    ..registerLazySingleton(() => CreatePoem(sl()))
    ..registerLazySingleton(() => DeletePoem(sl()))
    ..registerLazySingleton(() => GetMyReaction(sl()))
    ..registerLazySingleton(() => SetReaction(sl()))
    // comments
    ..registerLazySingleton(() => WatchComments(sl()))
    ..registerLazySingleton(() => AddComment(sl()))
    ..registerLazySingleton(() => DeleteComment(sl()))
    // profile
    ..registerLazySingleton(() => GetProfile(sl()))
    ..registerLazySingleton(() => UpdateProfile(sl()))
    ..registerLazySingleton(() => SearchUsers(sl()))
    // chat
    ..registerLazySingleton(() => WatchConversations(sl()))
    ..registerLazySingleton(() => WatchMessages(sl()))
    ..registerLazySingleton(() => EnsureConversation(sl()))
    ..registerLazySingleton(() => SendMessage(sl()))
    ..registerLazySingleton(() => MarkConversationRead(sl()))
    ..registerLazySingleton(() => DeleteConversation(sl()))
    // blocks
    ..registerLazySingleton(() => BlockUser(sl()))
    ..registerLazySingleton(() => UnblockUser(sl()))
    ..registerLazySingleton(() => GetBlockStatus(sl()))
    ..registerLazySingleton(() => GetMyBlockedIds(sl()))
    // reports & admin
    ..registerLazySingleton(() => SubmitReport(sl()))
    ..registerLazySingleton(() => GetOpenReports(sl()))
    ..registerLazySingleton(() => ResolveReport(sl()))
    ..registerLazySingleton(() => AdminSearchUsers(sl()))
    ..registerLazySingleton(() => SetUserBanned(sl()))
    // notifications inbox
    ..registerLazySingleton(() => WatchNotifications(sl()))
    ..registerLazySingleton(() => MarkAllNotificationsRead(sl()));

  // Cubit'ler
  sl
    ..registerLazySingleton(() => SettingsCubit(sl(), sl(), sl()))
    ..registerLazySingleton(
      () => AuthCubit(
        watchAuthState: sl(),
        getMyProfile: sl(),
        registerUser: sl(),
        loginUser: sl(),
        logoutUser: sl(),
        sendPasswordReset: sl(),
        deleteAccount: sl(),
        checkIsAdmin: sl(),
      ),
    )
    ..registerFactory(() => FeedCubit(sl()));
}
