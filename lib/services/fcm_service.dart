import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';

/// Background message handler - MUST be top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background message: ${message.messageId}');
  // Handle background message - show notification via local notifications
}

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Initialize FCM and request permissions
  Future<void> initialize() async {
    try {
      // Request permissions (iOS)
      await _requestPermissions();

      // Set foreground notification presentation options (iOS)
      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Check if app was opened from terminated state via notification
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      // Get FCM token
      await refreshToken();

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen(_onTokenRefresh);

      print('✅ FCM Service initialized');
    } catch (e) {
      print('❌ FCM initialization error: $e');
    }
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    if (Platform.isIOS) {
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      print('Permission status: ${settings.authorizationStatus}');
    } else {
      // Android 13+ requires runtime permission
      await Permission.notification.request();
    }
  }

  /// Initialize local notifications for foreground display
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    // Create Android notification channels
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    final channels = [
      const AndroidNotificationChannel(
        'payment_notifications',
        'Payment Notifications',
        description: 'Notifications about payments and reminders',
        importance: Importance.high,
        sound: RawResourceAndroidNotificationSound('notification'),
      ),
      const AndroidNotificationChannel(
        'warning_notifications',
        'Warnings',
        description: 'Important warnings and alerts',
        importance: Importance.max,
        sound: RawResourceAndroidNotificationSound('warning'),
        enableVibration: true,
      ),
      const AndroidNotificationChannel(
        'announcement_notifications',
        'Announcements',
        description: 'General announcements from management',
        importance: Importance.defaultImportance,
      ),
      const AndroidNotificationChannel(
        'maintenance_notifications',
        'Maintenance',
        description: 'Maintenance schedules and updates',
        importance: Importance.high,
      ),
      const AndroidNotificationChannel(
        'complaint_notifications',
        'Complaints',
        description: 'Complaint status updates',
        importance: Importance.high,
      ),
      const AndroidNotificationChannel(
        'general_notifications',
        'General',
        description: 'General notifications',
        importance: Importance.defaultImportance,
      ),
    ];

    for (var channel in channels) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
  }

  /// Handle foreground messages (show local notification)
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Foreground message: ${message.notification?.title}');

    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null) {
      final channelId = _getChannelId(message.data['type'] ?? 'general');

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            _getChannelName(channelId),
            channelDescription: 'Room Flex notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }

  /// Handle notification tap (navigate to appropriate screen)
  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.data}');

    final screen = message.data['screen'];
    final id = message.data['payment_id'] ?? message.data['id'];

    // Navigate based on notification type
    // This requires navigation key or context
    // TODO: Implement navigation logic based on your routing
    switch (screen) {
      case 'payment_details':
        print('Navigate to payment details: $id');
        break;
      case 'complaint_details':
        print('Navigate to complaint details: $id');
        break;
      default:
        print('Navigate to home');
    }
  }

  /// Handle local notification tap
  void _onLocalNotificationTap(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');
    // Parse payload and navigate
  }

  /// Get or refresh FCM token
  Future<String?> refreshToken() async {
    try {
      _fcmToken = await _firebaseMessaging.getToken();
      print('FCM Token: $_fcmToken');

      if (_fcmToken != null) {
        await _sendTokenToServer(_fcmToken!);
      }

      return _fcmToken;
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  /// Handle token refresh
  Future<void> _onTokenRefresh(String token) async {
    print('Token refreshed: $token');
    _fcmToken = token;
    await _sendTokenToServer(token);
  }

  /// Send FCM token to backend
  Future<void> _sendTokenToServer(String token) async {
    try {
      final networkService = NetworkService(baseUrl: ApiConfig.baseUrl);
      await networkService.post('/admin/fcm-token', data: {'token': token});
      print('✅ Token sent to server');
    } catch (e) {
      print('❌ Failed to send token: $e');
    }
  }

  /// Get channel ID based on notification type
  String _getChannelId(String type) {
    switch (type) {
      case 'payment_reminder':
      case 'payment_received':
        return 'payment_notifications';
      case 'warning':
        return 'warning_notifications';
      case 'announcement':
        return 'announcement_notifications';
      case 'maintenance':
        return 'maintenance_notifications';
      case 'complaint':
        return 'complaint_notifications';
      default:
        return 'general_notifications';
    }
  }

  /// Get channel name for display
  String _getChannelName(String channelId) {
    return channelId
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('✅ Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('✅ Unsubscribed from topic: $topic');
  }

  /// Delete FCM token
  Future<void> deleteToken() async {
    await _firebaseMessaging.deleteToken();
    _fcmToken = null;
    print('✅ FCM token deleted');
  }
}
