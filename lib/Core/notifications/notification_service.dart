import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'models/notification_payload.dart';

/// -----------------------------------------------------------------------
/// TOP-LEVEL BACKGROUND HANDLER
/// -----------------------------------------------------------------------
/// Must be a top-level (or static) function, NOT a class method, because
/// Firebase spins it up in a separate isolate when the app is in the
/// background / terminated. It must be annotated with @pragma so it
/// survives release-mode tree-shaking.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // NOTE: Do NOT touch any UI / BLoC / Provider state here — this runs in
  // an isolate with no widget tree. Use it only for:
  //  - logging / analytics
  //  - writing to local storage (e.g. Hive/SharedPreferences) for later sync
  //  - updating a local unread-count badge via a lightweight local db
  //
  // Firebase.initializeApp() must be called here too, since this is a
  // fresh isolate that hasn't run your normal main() setup.
  // await Firebase.initializeApp();

  if (kDebugMode) {
    debugPrint('📩 [Background] Message received: ${message.messageId}');
    debugPrint('📩 [Background] Data: ${message.data}');
  }
}

/// -----------------------------------------------------------------------
/// NOTIFICATION SERVICE
/// -----------------------------------------------------------------------
/// Singleton wrapper around FirebaseMessaging + flutter_local_notifications.
///
/// Responsibilities:
///  1. Request notification permissions (Android 13+, iOS)
///  2. Fetch & refresh the FCM token
///  3. Show a local (heads-up) notification when a push arrives in
///     foreground (FCM does NOT auto-show a system notification on
///     Android while the app is foregrounded — you must do it yourself)
///  4. Expose a single stream of `NotificationPayload` for taps, so the
///     BLoC layer (or a router) can react to "user tapped a notification"
///     regardless of whether the app was foreground/background/terminated.
class NotificationService {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Broadcast so multiple listeners (BLoC, analytics, router) can all react.
  final StreamController<NotificationPayload> _onNotificationTap =
      StreamController<NotificationPayload>.broadcast();
  final StreamController<NotificationPayload> _onForegroundMessage =
      StreamController<NotificationPayload>.broadcast();
  final StreamController<String> _onTokenRefresh =
      StreamController<String>.broadcast();

  Stream<NotificationPayload> get onNotificationTap =>
      _onNotificationTap.stream;

  Stream<NotificationPayload> get onForegroundMessage =>
      _onForegroundMessage.stream;

  Stream<String> get onTokenRefresh => _onTokenRefresh.stream;

  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  static const String _defaultChannelId = 'high_importance_channel';
  static const String _defaultChannelName = 'High Importance Notifications';
  static const String _defaultChannelDesc =
      'Used for important notifications that should show as a heads-up alert.';

  final AndroidNotificationChannel _androidChannel =
      const AndroidNotificationChannel(
        _defaultChannelId,
        _defaultChannelName,
        description: _defaultChannelDesc,
        importance: Importance.max,
        playSound: true,
      );

  bool _initialized = false;

  /// Call this once, early in `main()`, AFTER `Firebase.initializeApp()`.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // 1. Register the background handler BEFORE runApp().
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 2. Ask for permission (iOS always prompts; Android 13+/API 33+ needs
    //    runtime permission too).
    await _requestPermissions();

    // 3. Set up local notifications (used to display a system notification
    //    while the app is in the foreground).
    await _initLocalNotifications();

    // 4. iOS: show system alert/banner even while app is foregrounded.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 5. Get the initial token + listen for refreshes (token can rotate).
    _fcmToken = await _messaging.getToken();
    if (kDebugMode) debugPrint('🔑 FCM Token: $_fcmToken');
    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      _onTokenRefresh.add(newToken);
      // TODO: send newToken to your backend to keep it up to date.
    });

    // 6. Foreground messages: FCM delivers the message to the app but does
    //    NOT show a system notification automatically -> we show one via
    //    flutter_local_notifications.
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 7. App opened from background (tapped a notification while app was
    //    backgrounded, not terminated).
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // 8. App launched from terminated state by tapping a notification.
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      // Delay slightly so navigation stack / router is ready.
      Future.delayed(const Duration(milliseconds: 300), () {
        _handleNotificationTap(initialMessage);
      });
    }
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (kDebugMode) {
      debugPrint('🔔 Permission status: ${settings.authorizationStatus}');
    }

    if (Platform.isAndroid) {
      // Android 13+ runtime notification permission.
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Local notification tapped while app is foreground/background.
        final payloadJson = response.payload;
        if (payloadJson != null) {
          _onNotificationTap.add(
            NotificationPayload.fromRemoteMessageMap(
              data: {'raw': payloadJson},
            ),
          );
        }
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final payload = _toPayload(message);
    if (kDebugMode) debugPrint('📲 [Foreground] $payload');

    _onForegroundMessage.add(payload);
    _showLocalNotification(message, payload);
  }

  void _handleNotificationTap(RemoteMessage message) {
    final payload = _toPayload(message);
    if (kDebugMode) debugPrint('👉 [Tapped] $payload');
    _onNotificationTap.add(payload);
  }

  Future<void> _showLocalNotification(
    RemoteMessage message,
    NotificationPayload payload,
  ) async {
    final notification = message.notification;
    final android = message.notification?.android;

    // If backend sends a pure "data-only" message, notification block may
    // be null — fall back to values inside `data`.
    final title = notification?.title ?? payload.title ?? '';
    final body = notification?.body ?? payload.body ?? '';

    await _localNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: android?.smallIcon ?? '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload.type,
    );
  }

  NotificationPayload _toPayload(RemoteMessage message) {
    return NotificationPayload.fromRemoteMessageMap(
      data: message.data,
      title: message.notification?.title,
      body: message.notification?.body,
      imageUrl: Platform.isAndroid
          ? message.notification?.android?.imageUrl
          : message.notification?.apple?.imageUrl,
    );
  }

  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  Future<void> deleteToken() => _messaging.deleteToken();

  void dispose() {
    _onNotificationTap.close();
    _onForegroundMessage.close();
    _onTokenRefresh.close();
  }
}
