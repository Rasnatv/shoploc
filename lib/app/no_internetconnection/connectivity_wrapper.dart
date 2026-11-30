import 'package:flutter/material.dart';
import '../core/services/connectivityservice.dart';
import 'noineternetconnectionpage.dart';

/// Wrap the whole app with this. While the device is offline it draws
/// [NoInternetScreen] on top of the current screen; the screen underneath
/// stays alive, so the user returns exactly where they were.
class ConnectivityWrapper extends StatelessWidget {
  final Widget child;
  const ConnectivityWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ConnectivityService.instance.isOnline,
      builder: (_, online, __) {
        return Stack(
          children: [
            child,
            if (!online)
              const Positioned.fill(child: NoInternetScreen()),
          ],
        );
      },
    );
  }
}