
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class PushNotificationService {
  final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static const String vapidKey =
      'BFliVbK1wowaBfBoT32pCI8D66-o5giPROHzwYLmu539YUGK48aY8WByEPgQkNr4tdSdkcJVSNvkkjWaWsqfgn8';

  Future<String?> initialize() async {
    try {
      // Check browser support.
      final supported = await _messaging.isSupported();

      debugPrint('Firebase Messaging supported: $supported');

      if (!supported) {
        debugPrint(
          'Firebase Messaging is not supported in this browser.',
        );
        return null;
      }

      // Request notification permission.
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        'Permission status: ${settings.authorizationStatus}',
      );

      if (settings.authorizationStatus !=
          AuthorizationStatus.authorized) {
        debugPrint('Notification permission not granted.');
        return null;
      }

      debugPrint('Notification permission granted!');

      // Retrieve the FCM token.
      final token = await _messaging.getToken(
        vapidKey: vapidKey,
      );

      debugPrint(
        token != null
            ? 'FCM token retrieved successfully!'
            : 'Unable to retrieve FCM token.',
      );

      debugPrint('FCM TOKEN: $token');
      return token;
      
    } catch (error, stackTrace) {
      debugPrint('Push notification error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }
}