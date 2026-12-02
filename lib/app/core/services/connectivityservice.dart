import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Watches the device's internet status.
///
/// `isOnline` is a [ValueNotifier] so any widget can listen to it.
/// It checks two things:
///   1. connectivity_plus says there is a network (Wi-Fi / mobile data), and
///   2. a real DNS lookup works (Wi-Fi can be connected with no internet).
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final ValueNotifier<bool> isOnline = ValueNotifier<bool>(true);
  final ValueNotifier<bool> isChecking = ValueNotifier<bool>(false);

  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _retryTimer;

  Future<void> init() async {
    await checkNow();
    _sub ??= Connectivity().onConnectivityChanged.listen((_) => checkNow());
  }

  /// Re-checks the connection. Used by the "Try again" button too.
  Future<bool> checkNow() async {
    if (isChecking.value) return isOnline.value;
    isChecking.value = true;
    try {
      final results = await Connectivity().checkConnectivity();
      final hasNetwork = results.any((r) => r != ConnectivityResult.none);
      final online = hasNetwork && await _canReachInternet();
      isOnline.value = online;
      _scheduleAutoRetry(online);
      return online;
    } catch (_) {
      return isOnline.value;
    } finally {
      isChecking.value = false;
    }
  }

  Future<bool> _canReachInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  /// While offline, quietly re-check every 5 seconds so the page
  /// disappears by itself when the connection comes back.
  void _scheduleAutoRetry(bool online) {
    _retryTimer?.cancel();
    if (online) return;
    _retryTimer = Timer.periodic(const Duration(seconds: 5), (_) => checkNow());
  }

  void dispose() {
    _sub?.cancel();
    _retryTimer?.cancel();
  }
}