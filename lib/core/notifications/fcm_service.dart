import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nador_mobile/core/auth/token_manager.dart';
import 'package:nador_mobile/core/notifications/notification_banner.dart';
import 'package:nador_mobile/core/notifications/notification_router.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Setup minimal dependencies for background tasks if needed
  debugPrint('Handling a background message: ${message.messageId}');
}

class FcmService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final TokenManager _tokenManager;
  final Dio _dio;

  FcmService(this._tokenManager, this._dio);

  Future<void> init(BuildContext context) async {
    // 1. Request permissions for iOS / Android 13+
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) debugPrint('FCM: User granted permission');
    }

    // 2. Terminated state -> handle getInitialMessage
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null && context.mounted) {
      _handleMessage(context, initialMessage);
    }

    // 3. Background state -> handle onMessageOpenedApp
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (context.mounted) {
        _handleMessage(context, message);
      }
    });

    // 4. Foreground state -> show banner
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        NotificationBannerProvider.showBanner(
          title: message.notification?.title ?? '',
          body: message.notification?.body ?? '',
          onTap: () {
            if (context.mounted) {
              _handleMessage(context, message);
            }
          },
        );
      }
    });

    // 5. Handle Background isolate
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 6. Token refresh listener
    _fcm.onTokenRefresh.listen((newToken) {
      _saveTokenToBackend(newToken);
    });

    // 7. Get initial token
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await _saveTokenToBackend(token);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('FCM initial token error: $e');
    }
  }

  void _handleMessage(BuildContext context, RemoteMessage message) {
    NotificationRouter.handleNotificationNavigation(context, message.data);
  }

  Future<void> _saveTokenToBackend(String fcmToken) async {
    final token = await _tokenManager.getAccessToken();
    if (token == null) return; // Only sync if logged in

    try {
      await _dio.post(
        '/notifications/devices/register',
        data: {
          'token': fcmToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
      );
      if (kDebugMode) debugPrint('FCM: Token synced to backend');
    } catch (e) {
      if (kDebugMode) debugPrint('FCM: Failed to sync token: $e');
    }
  }

  Future<void> unregisterDevice() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await _dio.post('/notifications/devices/unregister', data: {'token': token});
        await _fcm.deleteToken();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('FCM: Failed to unregister device: $e');
    }
  }
}
