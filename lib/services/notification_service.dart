import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Top-level background handler required by Firebase Cloud Messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class NotificationService {
  NotificationService({
    required this._onOpenRandomRecipe,
    this._onForegroundMessage,
    FirebaseMessaging? messaging,
  }) : _messaging = messaging ?? FirebaseMessaging.instance;

  final VoidCallback _onOpenRandomRecipe;
  final void Function(String title, String body)? _onForegroundMessage;
  final FirebaseMessaging _messaging;

  Future<void> init() async {
    await _messaging.requestPermission();

    _messaging.onRegistered.listen(
      (fid) => debugPrint('FCM Installation ID: $fid'),
    );
    await _messaging.register();

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      _onForegroundMessage?.call(
        notification?.title ?? 'Recipe of the Day',
        notification?.body ?? "Tap to view today's random recipe!",
      );
    });
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _onOpenRandomRecipe());
  }

  Future<void> handleInitialMessage() async {
    if (await _messaging.getInitialMessage() != null) {
      _onOpenRandomRecipe();
    }
  }
}
