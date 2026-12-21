
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/notification_service.dart';
import 'firebase_options.dart';
import 'injection_container.dart';

void main() {
  BindingBase.debugZoneErrorsAreFatal = true;

  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const CantoBootstrap());
  }, (error, stack) {
    debugPrint('CANTO UNHANDLED ERROR: $error');
    debugPrintStack(stackTrace: stack);
  });
}

class CantoBootstrap extends StatefulWidget {
  const CantoBootstrap({super.key});

  @override
  State<CantoBootstrap> createState() => _CantoBootstrapState();
}

class _CantoBootstrapState extends State<CantoBootstrap> {
  late Future<void> _startup;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _startup = _initialize();
  }

  Future<void> _initialize() async {
    debugPrint('CANTO: Firebase initialization started.');

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('CANTO: Firebase initialized.');

    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    await initDependencies();

    debugPrint('CANTO: Dependencies initialized.');

    // Bildirim servisi uygulamanın açılmasını engellemez.
    unawaited(
      sl<NotificationService>().init().catchError(
            (Object error, StackTrace stack) {
          debugPrint('CANTO NOTIFICATION INIT ERROR: $error');
          debugPrintStack(stackTrace: stack);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _StartupScreen();
        }

        if (snapshot.hasError) {
          debugPrint('CANTO STARTUP ERROR: ${snapshot.error}');

          return _StartupError(
            onRetry: () {
              setState(_start);
            },
          );
        }

        return const PoetryApp();
      },
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Color(0xFF101014),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 64,
                color: Color(0xFFD8B4FE),
              ),
              SizedBox(height: 24),
              Text(
                'Canto',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(
                color: Color(0xFFD8B4FE),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF101014),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.redAccent,
                  size: 52,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Canto başlatılamadı.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bağlantınızı kontrol edip tekrar deneyin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Tekrar dene'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
