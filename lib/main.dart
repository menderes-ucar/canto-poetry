import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/notification_service.dart';
import 'firebase_options.dart';
import 'injection_container.dart';

Future<void> main() async {
// Binding ve runApp aynı Zone içerisinde çalışmalı.
BindingBase.debugZoneErrorsAreFatal = true;

await runZonedGuarded(() async {
WidgetsFlutterBinding.ensureInitialized();

FlutterError.onError = (details) {
FlutterError.presentError(details);
};

await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);

FirebaseMessaging.onBackgroundMessage(
firebaseMessagingBackgroundHandler,
);

await initDependencies();
await sl<NotificationService>().init();

runApp(const PoetryApp());
}, (error, stack) {
if (kDebugMode) {
debugPrint('Unhandled: $error\n$stack');
}
});
}
