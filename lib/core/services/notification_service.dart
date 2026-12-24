import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import '../../firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}
/// FCM, yerel bildirimler, izin ve token yönetimi.
class NotificationService {
  NotificationService(
    this._messaging,
    this._local,
    this._db,
    this._auth,
    this._prefs,
  );

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final SharedPreferences _prefs;

  static const _topicKey = 'push_topic';

  StreamSubscription<String>? _tokenSub;
  Map<String, dynamic>? _pendingTap;

  String? _activeUid;
  bool _notificationsEnabled = false;

  void Function(Map<String, dynamic> data)? onTap;

  bool _isAuthorized(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  Future<bool> hasPermission() async {
    final settings = await _messaging.getNotificationSettings();
    return _isAuthorized(settings.authorizationStatus);
  }

  /// Yalnızca kullanıcı uygulama içi açıklamayı kabul ettikten sonra çağrılır.
  Future<bool> requestPermissionAfterConsent() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return _isAuthorized(settings.authorizationStatus);
    } catch (e) {
      debugPrint('Bildirim izni alınamadı: $e');
      return false;
    }
  }

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          _handleTap(Map<String, dynamic>.from(jsonDecode(payload) as Map));
        } catch (_) {}
      },
    );

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            AppConfig.androidChannelId,
            AppConfig.androidChannelName,
            importance: Importance.high,
          ),
        );

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    FirebaseMessaging.onMessage.listen(_showForeground);
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _handleTap(m.data));

    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      _handleTap(Map<String, dynamic>.from(initial.data));
    }
  }

  Map<String, dynamic>? takePendingTap() {
    final pending = _pendingTap;
    _pendingTap = null;
    return pending;
  }

  void _handleTap(Map<String, dynamic> data) {
    final callback = onTap;
    if (callback != null) {
      callback(data);
    } else {
      _pendingTap = data;
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _local.show(
      message.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: const AndroidNotificationDetails(
          AppConfig.androidChannelId,
          AppConfig.androidChannelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// Oturum açıldığında çağrılır. İzin istemez.
  Future<void> onUserSignedIn({
    required String uid,
    required String lang,
    required bool enabled,
  }) async {
    _activeUid = uid;
    _notificationsEnabled = enabled;

    await _tokenSub?.cancel();
    _tokenSub = _messaging.onTokenRefresh.listen((token) async {
      if (_activeUid != uid || !_notificationsEnabled) return;

      try {
        if (await hasPermission()) {
          await _saveToken(uid, token);
        }
      } catch (e) {
        debugPrint('FCM token yenileme kontrolü başarısız: $e');
      }
    });

    await applyPreferences(lang: lang, enabled: enabled);
  }

  /// Dil veya bildirim tercihi değiştiğinde çağrılır.
  /// Bu metot kesinlikle requestPermission çağırmaz.
  Future<void> applyPreferences({
    required String lang,
    required bool enabled,
  }) async {
    _notificationsEnabled = enabled;

    final uid = _auth.currentUser?.uid ?? _activeUid;
    final oldTopic = _prefs.getString(_topicKey);

    if (!enabled || uid == null) {
      if (oldTopic != null) {
        try {
          await _messaging.unsubscribeFromTopic(oldTopic);
        } catch (e) {
          debugPrint('Topic aboneliği kaldırılamadı: $e');
        }
        await _prefs.remove(_topicKey);
      }

      if (uid != null) {
        await _removeCurrentToken(uid);
      }
      return;
    }

    try {
      final settings = await _messaging.getNotificationSettings();

      if (!_isAuthorized(settings.authorizationStatus)) {
        if (oldTopic != null) {
          await _messaging.unsubscribeFromTopic(oldTopic);
          await _prefs.remove(_topicKey);
        }
        await _removeCurrentToken(uid);
        return;
      }

      // iOS: APNs token'ı gelmeden FCM çağrıları hata verir. Gelmediyse
      // bir sonraki açılışta / onTokenRefresh ile tekrar denenir.
      if (!await _waitForApnsToken()) {
        debugPrint('APNs token henüz alınamadı.');
        return;
      }

      final newTopic = 'daily_$lang';

      if (oldTopic != null && oldTopic != newTopic) {
        await _messaging.unsubscribeFromTopic(oldTopic);
      }

      if (oldTopic != newTopic) {
        await _messaging.subscribeToTopic(newTopic);
      }

      await _prefs.setString(_topicKey, newTopic);

      final token = await _messaging.getToken();
      if (token != null) {
        await _saveToken(uid, token);
      }
    } catch (e, stack) {
      debugPrint('Bildirim tercihleri uygulanamadı: $e');
      debugPrintStack(stackTrace: stack);
    }
  }

  /// Uygulama yeniden öne geldiğinde çağrılır. İzin istemez.
  Future<bool> refreshPermissionState({
    required String lang,
    required bool enabled,
  }) async {
    if (!enabled) {
      await applyPreferences(lang: lang, enabled: false);
      return true;
    }

    final authorized = await hasPermission();

    if (!authorized) {
      await applyPreferences(lang: lang, enabled: false);
      return false;
    }

    await applyPreferences(lang: lang, enabled: true);
    return true;
  }

  Future<bool> _waitForApnsToken() async {
    if (!Platform.isIOS) return true;
    for (var i = 0; i < 20; i++) {
      if (await _messaging.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  Future<void> _removeCurrentToken(String uid) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;

      await _db
          .collection('users')
          .doc(uid)
          .collection('tokens')
          .doc(token)
          .delete();
    } catch (e) {
      debugPrint('FCM token kaydı kaldırılamadı: $e');
    }
  }

  /// Çıkıştan önce çağrılır.
  Future<void> unregister() async {
    await _tokenSub?.cancel();
    _tokenSub = null;

    final uid = _auth.currentUser?.uid ?? _activeUid;

    try {
      if (uid != null) {
        await _removeCurrentToken(uid);
      }

      final topic = _prefs.getString(_topicKey);
      if (topic != null) {
        await _messaging.unsubscribeFromTopic(topic);
        await _prefs.remove(_topicKey);
      }

      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('Bildirim kaydı temizlenemedi: $e');
    } finally {
      _activeUid = null;
      _notificationsEnabled = false;
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('tokens')
          .doc(token)
          .set({
        'platform': Platform.isIOS ? 'ios' : 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('FCM token kaydedildi.');
    } catch (e, stack) {
      debugPrint('FCM token kayıt hatası: $e');
      debugPrintStack(stackTrace: stack);
    }
  }
}
