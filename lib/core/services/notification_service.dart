import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:nador_mobile/core/auth/token_manager.dart';


/// Top-level handler for background/terminated messages.
/// Must be a top-level function (not a class method).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Save to local storage so NotificationsScreen can display it
  await NotificationService._saveNotificationLocally(message);
  if (kDebugMode) {
    debugPrint('🔔 Background notification: ${message.notification?.title}');
  }
}

/// Centralized service for Firebase Cloud Messaging.
/// Handles permissions, token management, backend sync, local storage,
/// and foreground/background message routing.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static const _notificationsKey = 'stored_notifications';

  /// Clé globale à passer à MaterialApp.router(scaffoldMessengerKey: ...)
  /// pour afficher les notifications FCM quand l'app est au premier plan.
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Optional dependencies for backend token sync.
  /// Set these after DI is ready (before calling initialize).
  TokenManager? _tokenManager;
  Dio? _dio;

  /// Reactive unread count for UI badges
  static final ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0);

  /// Configure backend sync dependencies.
  /// Call this before [initialize] to enable FCM token sync.
  void configureDependencies({
    required TokenManager tokenManager,
    required Dio dio,
  }) {
    _tokenManager = tokenManager;
    _dio = dio;
  }

  /// Initialize FCM: request permissions, get token, set up listeners.
  Future<void> initialize({
    required void Function(RemoteMessage) onForegroundMessage,
    void Function(RemoteMessage)? onMessageOpenedApp,
  }) async {
    // 1. Request permission (iOS requires explicit, Android 13+ requires POST_NOTIFICATIONS)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (kDebugMode) {
      debugPrint('🔔 FCM permission: ${settings.authorizationStatus}');
    }

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return; // User denied — don't proceed
    }

    // 2. Get the FCM token and sync to backend
    try {
      final token = await _messaging.getToken();
      if (kDebugMode) {
        debugPrint('🔔 FCM Token: $token');
      }
      if (token != null) {
        await _syncTokenToBackend(token);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('🔔 FCM initial token error: $e');
      }
    }

    // 3. Listen for token refresh and sync to backend
    _messaging.onTokenRefresh.listen((newToken) {
      if (kDebugMode) {
        debugPrint('🔔 FCM Token refreshed: $newToken');
      }
      _syncTokenToBackend(newToken);
    });

    // 4. Foreground messages — sauvegarde + callback UI
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      await _saveNotificationLocally(message);
      onForegroundMessage(message);
      // Affiche un overlay in-app via le navigatorKey global
      _showForegroundBanner(message);
    });

    // 5. When user taps a notification that opened the app from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      onMessageOpenedApp?.call(message);
    });

    // 6. Check if app was opened from a terminated state via notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      onMessageOpenedApp?.call(initialMessage);
    }
  }

  // ── Foreground overlay ──────────────────────────────────────────

  /// Affiche un SnackBar stylé en haut de l'écran quand l'app est au premier plan.
  void _showForegroundBanner(RemoteMessage message) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;

    final title = message.notification?.title ?? 'Notification';
    final body  = message.notification?.body  ?? '';

    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFF2D1A0E),
        content: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFB8814A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.notifications_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                  if (body.isNotEmpty)
                    Text(body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Backend token sync ──────────────────────────────────────────

  /// Sync the FCM token to the Laravel backend for targeted push.
  Future<void> _syncTokenToBackend(String fcmToken) async {
    if (_tokenManager == null || _dio == null) return;

    final authToken = await _tokenManager!.getAccessToken();
    if (authToken == null) return; // Only sync if user is logged in

    try {
      await _dio!.post(
        '/notifications/devices/register',
        data: {
          'token': fcmToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
      );
      if (kDebugMode) debugPrint('🔔 FCM: Token synced to backend');
    } catch (e) {
      if (kDebugMode) debugPrint('🔔 FCM: Failed to sync token: $e');
    }
  }

  /// Unregister device from backend (call on logout).
  Future<void> unregisterDevice() async {
    if (_dio == null) return;
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _dio!.post(
          '/notifications/devices/unregister',
          data: {'token': token},
        );
        await _messaging.deleteToken();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('🔔 FCM: Failed to unregister device: $e');
    }
  }

  // ── Public API ──────────────────────────────────────────────────

  /// Get the current FCM token.
  Future<String?> getToken() => _messaging.getToken();

  /// Subscribe to a topic (e.g. 'promotions', 'new_products').
  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  /// Unsubscribe from a topic.
  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  // ── Local notification storage ───────────────────────────────────

  /// Save a notification locally so it can be displayed in the NotificationsScreen.
  static Future<void> _saveNotificationLocally(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_notificationsKey) ?? [];

    final notificationData = jsonEncode({
      'title': message.notification?.title ?? 'Notification',
      'body': message.notification?.body ?? '',
      'data': message.data,
      'timestamp': DateTime.now().toIso8601String(),
      'read': false,
    });

    existing.insert(0, notificationData);

    // Keep only last 50 notifications
    if (existing.length > 50) {
      existing.removeRange(50, existing.length);
    }

    await prefs.setStringList(_notificationsKey, existing);
    await refreshUnreadCount();
  }

  /// Create and save a local notification programmatically for app events
  static Future<void> addLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic> data = const {},
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_notificationsKey) ?? [];

    final notificationData = jsonEncode({
      'title': title,
      'body': body,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
      'read': false,
    });

    existing.insert(0, notificationData);

    if (existing.length > 50) {
      existing.removeRange(50, existing.length);
    }

    await prefs.setStringList(_notificationsKey, existing);
    await refreshUnreadCount();
  }

  /// Get all stored notifications.
  static Future<List<Map<String, dynamic>>> getStoredNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> stored = prefs.getStringList(_notificationsKey) ?? [];
    
    // Inject a welcome notification automatically if completely empty
    if (stored.isEmpty) {
      final welcomeNote = jsonEncode({
        'title': 'Bienvenue chez Nador Westwood ! 🎉',
        'body': 'Votre application a été mise à jour avec des fonctionnalités de sécurité et esthétiques (Sprint 3 complet).',
        'data': {'type': 'promo'},
        'timestamp': DateTime.now().toIso8601String(),
        'read': false,
      });
      stored = [welcomeNote];
      await prefs.setStringList(_notificationsKey, stored);
      await refreshUnreadCount();
    }
    
    return stored
        .map((s) => jsonDecode(s) as Map<String, dynamic>)
        .toList();
  }

  /// Mark a notification as read by index.
  static Future<void> markAsRead(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_notificationsKey) ?? [];
    if (index < stored.length) {
      final notification = jsonDecode(stored[index]) as Map<String, dynamic>;
      notification['read'] = true;
      stored[index] = jsonEncode(notification);
      await prefs.setStringList(_notificationsKey, stored);
      await refreshUnreadCount();
    }
  }

  /// Clear all stored notifications.
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationsKey);
    await refreshUnreadCount();
  }

  /// Get unread count.
  static Future<int> getUnreadCount() async {
    final notifications = await getStoredNotifications();
    return notifications.where((n) => n['read'] != true).length;
  }

  /// Refreshes the ValueNotifier
  static Future<void> refreshUnreadCount() async {
    unreadCountNotifier.value = await getUnreadCount();
  }
}
