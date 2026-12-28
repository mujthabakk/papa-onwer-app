import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

/// One feature that listens to Pusher (payments, chat).
class PusherSubscription {
  final String apiKey;
  final String cluster;
  final bool useTls;
  final String channel;
  final void Function(PusherEvent event) onEvent;

  const PusherSubscription({
    required this.apiKey,
    required this.cluster,
    required this.channel,
    required this.onEvent,
    this.useTls = true,
  });

  bool sameApp(PusherSubscription other) =>
      apiKey == other.apiKey &&
      cluster == other.cluster &&
      useTls == other.useTls;
}

/// The plugin has a single native connection for the whole app, so every
/// feature must go through here instead of calling `init` / `disconnect`.
///
/// Features that use the same Pusher app share the connection. If they use
/// different apps only one can be live: the newest one wins, and the older one
/// is connected again as soon as the newer one is released.
class PusherManager {
  PusherManager._();
  static final PusherManager instance = PusherManager._();

  final Map<String, PusherSubscription> _subscriptions = {};
  PusherSubscription? _activeApp;
  final Set<String> _joined = {};
  String _state = 'DISCONNECTED';
  Timer? _retry;
  Future<void> _queue = Future.value();

  static bool isConnectedState(String? state) =>
      (state ?? '').trim().toUpperCase() == 'CONNECTED';

  bool get isConnected => isConnectedState(_state);

  /// True when [owner] is attached and its Pusher app has the connection.
  bool isLive(String owner) {
    final sub = _subscriptions[owner];
    return sub != null &&
        isConnected &&
        _activeApp != null &&
        sub.sameApp(_activeApp!);
  }

  Future<void> attach(String owner, PusherSubscription subscription) {
    // Re-insert so the newest owner is last.
    _subscriptions.remove(owner);
    _subscriptions[owner] = subscription;
    return _sync();
  }

  Future<void> release(String owner) {
    if (_subscriptions.remove(owner) == null) return Future.value();
    return _sync();
  }

  /// Runs one sync at a time, in order.
  Future<void> _sync() => _queue = _queue.then((_) => _apply()).catchError((e) {
        debugPrint('Pusher sync failed: $e');
        _scheduleRetry();
      });

  Future<void> _apply() async {
    final pusher = PusherChannelsFlutter.getInstance();
    if (_subscriptions.isEmpty) {
      _retry?.cancel();
      _retry = null;
      if (_activeApp != null) {
        _activeApp = null;
        _joined.clear();
        await pusher.disconnect();
        _state = 'DISCONNECTED';
      }
      return;
    }

    final target = _subscriptions.values.last;
    if (_activeApp == null || !_activeApp!.sameApp(target)) {
      if (_activeApp != null) {
        for (final channel in _joined.toList()) {
          await pusher.unsubscribe(channelName: channel);
        }
        await pusher.disconnect();
      }
      _joined.clear();
      _activeApp = null;
      _state = 'DISCONNECTED';
      await pusher.init(
        apiKey: target.apiKey,
        cluster: target.cluster,
        useTLS: target.useTls,
        onEvent: _dispatch,
        onConnectionStateChange: (current, previous) {
          debugPrint('Pusher: $previous -> $current');
          _state = '$current';
          if (_state.toUpperCase() == 'DISCONNECTED') _scheduleRetry();
        },
        onError: (message, code, exception) {
          debugPrint('Pusher error: $message ($code)');
        },
      );
      _activeApp = target;
    }

    final wanted = _subscriptions.values
        .where((sub) => sub.sameApp(target))
        .map((sub) => sub.channel)
        .toSet();
    for (final channel in _joined.difference(wanted)) {
      await pusher.unsubscribe(channelName: channel);
    }
    _joined.removeWhere((channel) => !wanted.contains(channel));
    for (final channel in wanted.difference(_joined)) {
      await pusher.subscribe(channelName: channel);
      _joined.add(channel);
    }
    if (!isConnected) await pusher.connect();
  }

  void _dispatch(PusherEvent event) {
    for (final sub in _subscriptions.values.toList()) {
      if (sub.channel == event.channelName) sub.onEvent(event);
    }
  }

  void _scheduleRetry() {
    if (_subscriptions.isEmpty || (_retry?.isActive ?? false)) return;
    _retry = Timer(const Duration(seconds: 5), () {
      if (_subscriptions.isNotEmpty && !isConnected) _sync();
    });
  }
}
