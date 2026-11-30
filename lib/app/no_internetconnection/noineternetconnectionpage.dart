
import 'package:flutter/material.dart';
import '../core/services/connectivityservice.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../widgets/custom_button.dart';

/// Full-screen "No internet connection" page.
/// Shown automatically by [ConnectivityWrapper]; it can also be used alone.
class NoInternetScreen extends StatefulWidget {
  /// Optional: called after a retry finds the connection is back.
  final VoidCallback? onBackOnline;

  const NoInternetScreen({super.key, this.onBackOnline});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool _stillOffline = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    final online = await ConnectivityService.instance.checkNow();
    if (!mounted) return;
    if (online) {
      widget.onBackOnline?.call();
    } else {
      setState(() => _stillOffline = true);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _stillOffline = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // back button must not dismiss this page
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _PulsingIcon(animation: _pulse),
                  const SizedBox(height: 32),
                  Text(
                    'No internet connection',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.sectionHeading,
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      'Please check your Wi-Fi or mobile data and try again. '
                          'We\'ll reconnect automatically as soon as you\'re back online.',
                      textAlign: TextAlign.center,
                      style: AppTextStyle.description,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _stillOffline
                        ? Container(
                      key: const ValueKey('still-offline'),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Still no connection',
                        style: AppTextStyle.labelMedium
                            .copyWith(color: AppColors.warning),
                      ),
                    )
                        : const SizedBox(
                        key: ValueKey('empty'), height: 34),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<bool>(
                    valueListenable: ConnectivityService.instance.isChecking,
                    builder: (_, checking, __) => CustomButton(
                      text: 'Try again',
                      icon: Icons.refresh_rounded,
                      width: 200,
                      isLoading: checking,
                      onPressed: _retry,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsingIcon extends StatelessWidget {
  final Animation<double> animation;
  const _PulsingIcon({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(animation.value);
        return SizedBox(
          height: 160,
          width: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 120 + 40 * t,
                width: 120 + 40 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryMuted.withOpacity(0.6 * (1 - t)),
                ),
              ),
              Container(
                height: 108,
                width: 108,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryMuted,
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 52,
                  color: AppColors.primary,
                ),
              ),
              Positioned(
                right: 28,
                bottom: 30,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.scaffoldBackground, width: 3),
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}