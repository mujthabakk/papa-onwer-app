import 'dart:convert';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/payment_options_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/payment_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/services/pusher_manager.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';

typedef PaymentCompletedCallback = void Function(PaymentOptionsModel payment);

class PaymentSocketService extends GetxService {
  final PaymentParser parser;
  final SharedPreferencesManager prefs;

  PaymentSocketService({required this.parser, required this.prefs});

  static const _owner = 'payments';
  bool _connecting = false;
  String _attachedUid = '';
  String _event = 'payment-completed';
  final List<PaymentCompletedCallback> _listeners = [];

  bool get isConnected => PusherManager.instance.isLive(_owner);

  void addListener(PaymentCompletedCallback listener) {
    if (!_listeners.contains(listener)) {
      _listeners.add(listener);
    }
  }

  void removeListener(PaymentCompletedCallback listener) {
    _listeners.remove(listener);
  }

  Future<void> ensureConnected() async {
    if (!prefs.hasOwnerSession()) return;
    final uid = prefs.getString('uid') ?? '';
    // Once attached, the manager keeps the connection up by itself.
    if (_connecting || _attachedUid == uid) return;
    _connecting = true;
    try {
      String apiKey = 'papabear_pay_key';
      String cluster = 'mt1';
      bool forceTls = true;
      String channel = '';

      final response = await parser.getSocketConfig();
      if (response.isSuccess && response.body is Map) {
        final body = response.jsonMap;
        final data = body['data'];
        if (data is Map) {
          final cfg = Map<String, dynamic>.from(data);
          apiKey = cfg['key']?.toString() ?? apiKey;
          cluster = cfg['cluster']?.toString() ?? cluster;
          forceTls = cfg['force_tls'] != false;
          channel = cfg['channel']?.toString() ?? '';
          _event = cfg['event']?.toString() ?? _event;
          debugPrint(
              '💳 Socket config host=${cfg['ws_host']} channel=$channel');
        }
      }

      if (channel.isEmpty ||
          channel == 'payment-status' ||
          channel == 'payment-status-') {
        channel = 'payment-status-$uid';
      }
      // Logged out, or another account, while the config was loading.
      if (prefs.getString('uid') != uid) return;

      _attachedUid = uid;
      await PusherManager.instance.attach(
        _owner,
        PusherSubscription(
          apiKey: apiKey,
          cluster: cluster,
          useTls: forceTls,
          channel: channel,
          onEvent: _onEvent,
        ),
      );
    } catch (e) {
      debugPrint('💳 Payment socket connect failed: $e');
      _attachedUid = '';
    } finally {
      _connecting = false;
    }
  }

  void _onEvent(PusherEvent event) {
    debugPrint('💳 Socket event: ${event.eventName}');
    final name = event.eventName;
    if (name != _event &&
        name != 'payment-completed' &&
        name != 'payment_completed' &&
        name != 'payment-cancelled' &&
        name != 'payment_cancelled') {
      return;
    }
    if (event.data == null) return;

    try {
      final raw = event.data;
      final dynamic decoded = raw is String ? jsonDecode(raw) : raw;
      Map<String, dynamic>? payload;
      if (decoded is Map) {
        payload = Map<String, dynamic>.from(decoded);
        if (decoded['data'] is Map) {
          payload = Map<String, dynamic>.from(decoded['data']);
        }
      }
      if (payload == null) return;

      final payment = PaymentOptionsModel.fromJson(payload);
      if (name.contains('cancel') &&
          !payment.isPaid &&
          !payment.isPaymentCompleted) {
        debugPrint('💳 Payment cancelled for book #${payment.bookId}');
      }
      for (final listener in List<PaymentCompletedCallback>.from(_listeners)) {
        listener(payment);
      }
    } catch (e) {
      debugPrint('💳 Failed to parse payment-completed: $e');
    }
  }

  Future<void> disconnect() async {
    _attachedUid = '';
    await PusherManager.instance.release(_owner);
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
