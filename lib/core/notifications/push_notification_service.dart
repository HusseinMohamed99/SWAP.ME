import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:swap_me/core/logs/app_logs.dart';
import 'package:swap_me/core/notifications/push_payload.dart';
import 'package:swap_me/firebase_options.dart';

/// Phase D push notifications: **receiving** side only.
///
/// What this does:
/// - requests the notification permission (Android 13+ / iOS),
/// - obtains the FCM registration token and reports it (and every
///   refresh) through [onToken] so the cubit can store it on
///   `users/{uid}.fcmTokens`,
/// - shows a local notification (own Android channel + icon) when a
///   message arrives in the foreground, respecting the user's
///   per-type settings through [isTypeEnabled],
/// - routes taps (foreground local notification, background FCM
///   notification, and the message that launched the app) through
///   [onTap] with a parsed [PushPayload].
///
/// What this deliberately does **not** do: send pushes. Sending
/// needs the FCM server credential, which must never ship inside an
/// app (anyone could extract it and push to every user), and there
/// is no paid server / Cloud Functions in this project. A future
/// trusted sender reads `fcmTokens` + `notificationPreferences`
/// from the user document and sends with the payload shape in
/// [PushPayload]. Until then, in-app notifications remain the
/// delivered channel and push is receive-ready, not end-to-end.
class PushNotificationService {
  PushNotificationService({
    required this.onTap,
    required this.onToken,
    required this.isTypeEnabled,
  });

  final void Function(PushPayload payload) onTap;
  final void Function(String token) onToken;
  final bool Function(String type) isTypeEnabled;

  static const String channelId = 'baddilha_alerts';
  static const String _channelName = 'بدّلها';
  static const String _channelDescription =
      'طلبات المقايضة والرسائل والمطابقات';
  static const String _androidIcon = '@drawable/ic_stat_baddilha';

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _currentToken;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  String? get currentToken => _currentToken;

  /// Idempotent. Safe on web/desktop: push is mobile-only here and
  /// every failure is logged, never thrown into app startup.
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      FirebaseMessaging.onBackgroundMessage(
        baddilhaBackgroundMessageHandler,
      );
      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings(_androidIcon),
          iOS: DarwinInitializationSettings(
            // Permission is requested through FCM below, once.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = PushPayload.tryDecode(response.payload);
          if (payload != null) onTap(payload);
        },
      );
      await _createAndroidChannel();

      _foregroundSubscription =
          FirebaseMessaging.onMessage.listen(_showForeground);
      _openedSubscription =
          FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onTap(_payloadOf(message));
      });
      _tokenSubscription =
          FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        _currentToken = token;
        onToken(token);
      });

      // The message that launched the app from a terminated state.
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        // Let the first frame/navigator exist before routing.
        Future<void>.delayed(const Duration(milliseconds: 600), () {
          onTap(_payloadOf(initial));
        });
      }
    } catch (error) {
      AppLogs.error('push initialize failed', error);
    }
  }

  /// Asks for permission and, when granted (or provisional on iOS),
  /// fetches and reports the token. Returns the authorization
  /// status name for honest UI (`authorized`, `denied`, ...), or
  /// `unsupported` on web.
  Future<String> requestPermissionAndRegister() async {
    if (kIsWeb) return 'unsupported';
    await initialize();
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      // Android 13+ runtime permission for local notifications too
      // (the FCM prompt covers it on most devices; this is the
      // documented flutter_local_notifications call and is a no-op
      // when already granted).
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      final status = settings.authorizationStatus;
      if (status == AuthorizationStatus.authorized ||
          status == AuthorizationStatus.provisional) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) {
          _currentToken = token;
          onToken(token);
        }
      }
      return status.name;
    } catch (error) {
      AppLogs.error('push permission/token failed', error);
      return 'error';
    }
  }

  Future<void> _createAndroidChannel() async {
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );
  }

  PushPayload _payloadOf(RemoteMessage message) {
    return PushPayload.fromData(
      message.data,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
    );
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final payload = _payloadOf(message);
    if (!isTypeEnabled(payload.type)) return;
    final title = payload.title.isNotEmpty ? payload.title : 'بدّلها';
    await showLocalNotification(
      _local,
      id: message.hashCode & 0x7fffffff,
      title: title,
      body: payload.body,
      payload: payload,
    );
  }

  static Future<void> showLocalNotification(
    FlutterLocalNotificationsPlugin local, {
    required int id,
    required String title,
    required String body,
    required PushPayload payload,
  }) async {
    await local.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: _androidIcon,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload.encode(),
    );
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
  }
}

/// Background/terminated data messages. Notification messages are
/// displayed by the system itself; a data-only message is shown as
/// a local notification here so it is not lost. Per-type settings
/// cannot be read in this isolate without the signed-in user's
/// document, so the future server sender must apply
/// `notificationPreferences` before sending (README).
@pragma('vm:entry-point')
Future<void> baddilhaBackgroundMessageHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    if (message.notification != null) return;
    final payload = PushPayload.fromData(
      message.data,
      title: message.data['title']?.toString() ?? '',
      body: message.data['body']?.toString() ?? '',
    );
    if (payload.title.isEmpty && payload.body.isEmpty) return;
    final local = FlutterLocalNotificationsPlugin();
    await local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings(
          PushNotificationService._androidIcon,
        ),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    await PushNotificationService.showLocalNotification(
      local,
      id: message.hashCode & 0x7fffffff,
      title: payload.title.isNotEmpty ? payload.title : 'بدّلها',
      body: payload.body,
      payload: payload,
    );
  } catch (_) {
    // Background isolate: nothing sensible to surface to the user.
  }
}
