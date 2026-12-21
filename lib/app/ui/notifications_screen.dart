import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notification/notification_bloc.dart';
import '../bloc/notification/notification_event.dart';
import '../bloc/notification/notification_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/formatters.dart';
import '../data/models/notificationmodel.dart';
import '../widgets/appsnackbar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/responsive.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  /// Width at which the app bar shows a refresh button (mouse users on
  /// web / desktop can't pull down to refresh).
  static const double _wideBreakpoint = 700;

  /// Max time a refresh may keep the spinner on screen.
  static const Duration _refreshTimeout = Duration(seconds: 12);

  late final NotificationBloc _bloc;

  /// Last successfully loaded list. While a refresh is running (or if a
  /// refresh fails) it stays on screen instead of a full-page spinner /
  /// error view, so the RefreshIndicator is never torn down mid-refresh.
  NotificationLoadedState? _lastLoaded;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<NotificationBloc>();
    _bloc.add(const RefreshNotificationsEvent());
  }

  @override
  void dispose() {
    _bloc.add(const MarkNotificationsSeenEvent());
    super.dispose();
  }

  // ---------------- responsive helpers ----------------

  /// Scale factor for phone widths only (320-480), so tablets / desktop
  /// don't get oversized paddings.
  double get _scale =>
      (Responsive.screenWidth.clamp(320.0, 480.0)).toDouble() / 390.0;

  double _w(double v) => v * _scale;

  /// Max width of the content column on big screens.
  double get _maxContentWidth => Responsive.value(
    mobile: double.infinity,
    tablet: 640.0,
    desktop: 720.0,
  );

  double get _pagePadding =>
      Responsive.value(mobile: _w(16), tablet: 24.0, desktop: 24.0);

  /// Centers [child] and caps its width on tablet/desktop.
  Widget _centered(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _maxContentWidth),
      child: child,
    ),
  );

  // ---------------- helpers ----------------
  IconData _iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'order':
        return Icons.local_shipping_outlined;
      case 'promo':
        return Icons.local_offer_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  /// Reloads the notifications. Used by pull-to-refresh and the app bar
  /// refresh button.
  Future<void> _onRefresh() async {
    // Start listening BEFORE adding the event so the result isn't missed.
    // Wait for a FINISHED state (loaded / error). Waiting for just the
    // "first" state would end the spinner on an intermediate loading state.
    final done = _bloc.stream
        .firstWhere((s) =>
    s is NotificationLoadedState || s is NotificationErrorState)
        .timeout(_refreshTimeout, onTimeout: () => _bloc.state);

    _bloc.add(const RefreshNotificationsEvent());
    await done;
  }

  /// Makes a short, non-scrolling view (empty / error) pull-to-refresh
  /// capable. Without this the user can't refresh from those screens.
  Widget _refreshable(Widget child) {
    return _centered(
      RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- build ----------------
  @override
  Widget build(BuildContext context) {
    // Refresh screen metrics (re-runs on rotation / window resize).
    Responsive.init(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        title: Text('Notifications', style: AppTextStyle.appBarTitle),
        actions: [
          // Pull-to-refresh doesn't work with a mouse on web / desktop.
          if (Responsive.screenWidth >= _wideBreakpoint)
            IconButton(
              tooltip: 'Refresh',
              icon:
              const Icon(Icons.refresh, color: AppColors.textPrimary),
              onPressed: _onRefresh,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<NotificationBloc, NotificationState>(
        // A failed refresh keeps the old list on screen, so tell the user.
        listenWhen: (prev, cur) =>
        cur is NotificationErrorState && _lastLoaded != null,
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          AppSnackbar.error((state as NotificationErrorState).errorMessage);
        },
        builder: (context, state) {
          if (state is NotificationLoadedState) {
            _lastLoaded = state;
            return _loadedBody(state);
          }

          // Refreshing (loading) or refresh failed: keep the old list.
          if (state is NotificationLoadingState ||
              state is NotificationErrorState) {
            final last = _lastLoaded;
            if (last != null) return _loadedBody(last);
          }

          if (state is NotificationLoadingState) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }

          if (state is NotificationErrorState) {
            return _refreshable(EmptyStateView(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              message: state.errorMessage,
              buttonText: 'Try Again',
              onButtonPressed: () =>
                  _bloc.add(const LoadNotificationsEvent()),
            ));
          }

          // Initial state = guest (not logged in). Forget any old list.
          _lastLoaded = null;
          return _centered(EmptyStateView(
            icon: Icons.lock_outline_rounded,
            title: 'Login Required',
            message: 'Please login to see your notifications.',
            buttonText: 'Go Back',
            onButtonPressed: () => Navigator.of(context).pop(),
          ));
        },
      ),
    );
  }

  Widget _loadedBody(NotificationLoadedState state) {
    if (state.isEmpty) {
      return _refreshable(EmptyStateView(
        icon: Icons.notifications_off_outlined,
        title: 'No Notifications',
        message:
        "You're all caught up! Order updates and offers will appear here.",
        buttonText: 'Go Back',
        onButtonPressed: () => Navigator.of(context).pop(),
      ));
    }

    return _centered(
      RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _onRefresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(_pagePadding),
          itemCount: state.notifications.length,
          separatorBuilder: (_, __) => SizedBox(height: _w(10)),
          itemBuilder: (context, i) => _NotificationTile(
            item: state.notifications[i],
            icon: _iconFor(state.notifications[i].type),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel item;
  final IconData icon;
  const _NotificationTile({required this.item, required this.icon});

  @override
  Widget build(BuildContext context) {
    // Same phone-only scale as the screen (tablets keep design sizes).
    final s = (Responsive.screenWidth.clamp(320.0, 480.0)).toDouble() / 390.0;

    return Container(
      padding: EdgeInsets.all(14 * s),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10 * s),
            decoration: const BoxDecoration(
              color: AppColors.primaryMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20 * s),
          ),
          SizedBox(width: 12 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTextStyle.labelLarge),
                SizedBox(height: 4 * s),
                Text(item.body, style: AppTextStyle.bodySmall),
                SizedBox(height: 6 * s),
                Text(
                  item.date != null
                      ? Formatters.formatDateTime(item.date!)
                      : item.dateRaw,
                  style: AppTextStyle.caption
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}