import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/order_details_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

/// FCM push notifications: permission, registering this phone with the
/// server (push/registerDevice), showing pushes while the app is open,
/// and opening the right screen when one is tapped.
class PushNotificationService extends GetxService {
  final SharedPreferencesManager prefs;
  final ApiService apiService;

  PushNotificationService({required this.prefs, required this.apiService});

  /// Same channel id the server uses for its Android notifications.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'fcm_default_channel',
    'PapaBear Notifications',
    description: 'Appointments, orders and payment updates',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  StreamSubscription<String>? _refreshSub;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    if (Firebase.apps.isEmpty) {
      debugPrint('FCM: Firebase not initialized, skipping');
      return;
    }
    _initialized = true;
    try {
      final messaging = FirebaseMessaging.instance;
      _refreshSub = messaging.onTokenRefresh.listen(
        _onToken,
        onError: (Object e) => debugPrint('FCM token refresh failed: $e'),
      );

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM permission: ${settings.authorizationStatus}');

      // iOS: let the system show pushes while the app is open.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      await _initLocalNotifications();

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _route(m.data));
      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        // Give the splash screen time to route to the home tabs first.
        Future.delayed(const Duration(seconds: 3), () => _route(initial.data));
      }

      unawaited(_fetchToken(messaging));
    } catch (e) {
      debugPrint('FCM init failed: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Permission is requested through FirebaseMessaging above.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          _route(Map<String, dynamic>.from(jsonDecode(payload)));
        } catch (_) {}
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _fetchToken(FirebaseMessaging messaging) async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // getToken fails on iOS until Apple has issued the APNs token.
        String? apns;
        for (var i = 0; i < 10 && (apns == null || apns.isEmpty); i++) {
          apns = await messaging.getAPNSToken();
          if (apns == null) await Future.delayed(const Duration(seconds: 1));
        }
        if (apns == null || apns.isEmpty) {
          debugPrint('FCM: no APNs token yet (simulator, or push not set up); '
              'waiting for onTokenRefresh');
          return;
        }
      }
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) await _onToken(token);
    } catch (e) {
      debugPrint('FCM getToken failed: $e');
    }
  }

  Future<void> _onToken(String token) async {
    prefs.putString(SharedPreferencesManager.keyFcmToken, token);
    debugPrint('FCM token ready');
    await registerDevice();
  }

  /// Tells the server this phone belongs to the logged-in account.
  /// Does nothing when logged out or before Firebase has given a token.
  Future<void> registerDevice() async {
    final fcm = prefs.getString(SharedPreferencesManager.keyFcmToken) ?? '';
    final login = prefs.getString('token') ?? '';
    if (fcm.isEmpty || fcm == 'NA' || login.isEmpty) return;
    try {
      final res = await apiService.postPrivate(
        AppConstants.registerDevice,
        {
          'fcm_token': fcm,
          'device_id': prefs.deviceId(),
          'platform': defaultTargetPlatform.name.toLowerCase(),
        },
        login,
      );
      debugPrint('Push registerDevice: ${res.isSuccess ? 'ok' : res.statusCode}');
    } catch (e) {
      debugPrint('Push registerDevice failed: $e');
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return; // data-only: nothing to show
    // iOS shows it itself (presentation options above); Android does not.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    _local.show(
      id: message.messageId?.hashCode ?? message.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// type = payment_options / payment_paid: open that appointment.
  /// type = admin_push: no screen to open.
  /// Anything else (order placed, appointment status...): notifications list.
  void _route(Map<String, dynamic> data) {
    if (!prefs.hasOwnerSession()) return;
    final type = data['type']?.toString() ?? '';
    if (type == 'admin_push') return;
    if (type == 'payment_options' || type == 'payment_paid') {
      final id = int.tryParse(data['appointment_id']?.toString() ?? '');
      if (id != null && id > 0) {
        Get.delete<OrderDetailsController>(force: true);
        Get.toNamed(AppRouter.getOrderDetailsRoute(), arguments: [id]);
        return;
      }
    }
    Get.toNamed(AppRouter.getNotifications());
  }

  @override
  void onClose() {
    _refreshSub?.cancel();
    super.onClose();
  }
}
