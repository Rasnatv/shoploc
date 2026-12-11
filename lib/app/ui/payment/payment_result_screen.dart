//
// import 'package:flutter/material.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_text_style.dart';
// import '../../widgets/custom_button.dart';
// import '../../widgets/responsive.dart';
//
// enum PaymentResultType { success, failed, cancelled, pending }
//
// /// Shown after the payment flow ends. Styled with the Shoploc theme
// /// (AppColors status colours, Playfair headings, card + bottom-bar layout
// /// used on Confirm Order).
// class PaymentResultScreen extends StatelessWidget {
//   final PaymentResultType type;
//   final int orderId;
//   final String? reason;
//   final String? paymentStatus;
//   final String? orderStatus;
//
//   final VoidCallback onGoHome;
//
//   const PaymentResultScreen({
//     super.key,
//     required this.type,
//     required this.orderId,
//     required this.onGoHome,
//     this.reason,
//     this.paymentStatus,
//     this.orderStatus,
//   });
//
//   // ---------------- per-type look (all from AppColors) ----------------
//   Color get _color {
//     switch (type) {
//       case PaymentResultType.success:
//         return AppColors.success;
//       case PaymentResultType.failed:
//         return AppColors.error;
//       case PaymentResultType.cancelled:
//         return AppColors.warning;
//       case PaymentResultType.pending:
//         return AppColors.info;
//     }
//   }
//
//   Color get _softColor {
//     switch (type) {
//       case PaymentResultType.success:
//         return AppColors.successLight;
//       case PaymentResultType.failed:
//         return AppColors.errorLight;
//       case PaymentResultType.cancelled:
//         return AppColors.warningLight;
//       case PaymentResultType.pending:
//         return AppColors.infoLight;
//     }
//   }
//
//   IconData get _icon {
//     switch (type) {
//       case PaymentResultType.success:
//         return Icons.check_rounded;
//       case PaymentResultType.failed:
//         return Icons.close_rounded;
//       case PaymentResultType.cancelled:
//         return Icons.block_rounded;
//       case PaymentResultType.pending:
//         return Icons.hourglass_top_rounded;
//     }
//   }
//
//   String get _title {
//     switch (type) {
//       case PaymentResultType.success:
//         return 'Payment Successful';
//       case PaymentResultType.failed:
//         return 'Payment Failed';
//       case PaymentResultType.cancelled:
//         return 'Payment Cancelled';
//       case PaymentResultType.pending:
//         return 'Payment Pending';
//     }
//   }
//
//   String get _message {
//     switch (type) {
//       case PaymentResultType.success:
//         return 'Thank you! Your order has been placed successfully.';
//       case PaymentResultType.failed:
//         return 'We could not complete your payment.';
//       case PaymentResultType.cancelled:
//         return 'You cancelled the payment.';
//       case PaymentResultType.pending:
//         return 'We could not confirm your payment yet.';
//     }
//   }
//
//   // ---------------- build ----------------
//   @override
//   Widget build(BuildContext context) {
//     Responsive.init(context);
//     final isSuccess = type == PaymentResultType.success;
//
//     final rows = <Widget>[
//       _row('Order ID', '#$orderId'),
//       if (paymentStatus != null && paymentStatus!.isNotEmpty)
//         _row('Payment status', paymentStatus!, chip: true),
//       if (orderStatus != null && orderStatus!.isNotEmpty)
//         _row('Order status', orderStatus!, chip: true),
//       if (!isSuccess && reason != null && reason!.isNotEmpty)
//         _row('Reason', reason!),
//     ];
//
//     return PopScope(
//       canPop: false, // back button goes Home, not back into the payment page
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) onGoHome();
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.scaffoldBackground,
//         body: SafeArea(
//           child: Column(
//             children: [
//               Expanded(
//                 child: Center(
//                   child: SingleChildScrollView(
//                     padding: EdgeInsets.all(Responsive.w(20)),
//                     child: ConstrainedBox(
//                       constraints: const BoxConstraints(maxWidth: 560),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           _statusIcon(),
//                           SizedBox(height: Responsive.w(24)),
//                           Text(
//                             _title,
//                             textAlign: TextAlign.center,
//                             style: AppTextStyle.screenTitle,
//                           ),
//                           SizedBox(height: Responsive.w(8)),
//                           Text(
//                             _message,
//                             textAlign: TextAlign.center,
//                             style: AppTextStyle.description,
//                           ),
//                           SizedBox(height: Responsive.w(28)),
//
//                           // Details card
//                           Container(
//                             width: double.infinity,
//                             padding: EdgeInsets.symmetric(
//                               horizontal: Responsive.w(16),
//                               vertical: Responsive.w(10),
//                             ),
//                             decoration: _card(),
//                             child: Column(
//                               children: [
//                                 for (int i = 0; i < rows.length; i++) ...[
//                                   rows[i],
//                                   if (i != rows.length - 1)
//                                     const Divider(height: 1),
//                                 ],
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//               // Only action: go home (pinned bottom bar, like Confirm Order)
//               Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.fromLTRB(
//                   Responsive.w(16),
//                   Responsive.w(12),
//                   Responsive.w(16),
//                   Responsive.w(12),
//                 ),
//                 decoration: const BoxDecoration(
//                   color: AppColors.surface,
//                   border: Border(top: BorderSide(color: AppColors.borderLight)),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.shadow,
//                       blurRadius: 8,
//                       offset: Offset(0, -2),
//                     ),
//                   ],
//                 ),
//                 child: Center(
//                   child: ConstrainedBox(
//                     constraints: const BoxConstraints(maxWidth: 560),
//                     child: CustomButton(
//                       text: 'Go to Home',
//                       icon: Icons.home_rounded,
//                       onPressed: onGoHome,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ---------------- pieces ----------------
//   BoxDecoration _card() => BoxDecoration(
//     color: AppColors.surface,
//     borderRadius: BorderRadius.circular(12),
//     border: Border.all(color: AppColors.borderLight),
//     boxShadow: const [
//       BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
//     ],
//   );
//
//   /// Soft outer ring + solid inner circle in the status colour.
//   Widget _statusIcon() {
//     final outer = Responsive.w(112);
//     final inner = Responsive.w(76);
//     return Container(
//       width: outer,
//       height: outer,
//       decoration: BoxDecoration(color: _softColor, shape: BoxShape.circle),
//       alignment: Alignment.center,
//       child: Container(
//         width: inner,
//         height: inner,
//         decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
//         child: Icon(_icon, size: inner * 0.55, color: AppColors.textLight),
//       ),
//     );
//   }
//
//   Widget _row(String label, String value, {bool chip = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(label, style: AppTextStyle.bodySmall),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             flex: 3,
//             child: chip
//                 ? Align(
//               alignment: Alignment.centerRight,
//               child: _statusChip(value),
//             )
//                 : Text(
//               value,
//               textAlign: TextAlign.right,
//               style: AppTextStyle.labelLarge,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _statusChip(String value) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: _softColor,
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Text(
//         value,
//         style: AppTextStyle.labelMedium.copyWith(color: _color),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive.dart';

enum PaymentResultType { success, failed, cancelled, pending }

/// Shown after the payment flow ends.
///
/// Design: a status-tinted wash at the top, an animated status badge
/// (the one memorable moment), and a receipt-style "ticket" card with a
/// perforated tear line. Everything else stays quiet.
class PaymentResultScreen extends StatefulWidget {
  final PaymentResultType type;
  final int orderId;
  final String? reason;
  final String? paymentStatus;
  final String? orderStatus;

  final VoidCallback onGoHome;

  const PaymentResultScreen({
    super.key,
    required this.type,
    required this.orderId,
    required this.onGoHome,
    this.reason,
    this.paymentStatus,
    this.orderStatus,
  });

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entry;
  late final AnimationController _pulse;

  late final Animation<double> _badgeScale;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  bool _started = false;

  bool get _isPending => widget.type == PaymentResultType.pending;
  bool get _isSuccess => widget.type == PaymentResultType.success;

  @override
  void initState() {
    super.initState();

    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _isPending ? 2200 : 1800),
    );

    _badgeScale = CurvedAnimation(
      parent: _entry,
      curve: const Interval(0.0, 0.55, curve: Curves.elasticOut),
    );
    final reveal = CurvedAnimation(
      parent: _entry,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
    );
    _contentFade = reveal;
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(reveal);

    if (_isSuccess) {
      HapticFeedback.mediumImpact();
    } else if (widget.type == PaymentResultType.failed) {
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    // Respect "reduce motion" accessibility setting.
    if (MediaQuery.of(context).disableAnimations) {
      _entry.value = 1;
      _pulse.value = 1;
      return;
    }
    _entry.forward();
    if (_isPending) {
      _pulse.repeat();
    } else {
      _pulse.forward();
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _pulse.dispose();
    super.dispose();
  }

  // ---------------- per-type look (all from AppColors) ----------------
  Color get _color {
    switch (widget.type) {
      case PaymentResultType.success:
        return AppColors.success;
      case PaymentResultType.failed:
        return AppColors.error;
      case PaymentResultType.cancelled:
        return AppColors.warning;
      case PaymentResultType.pending:
        return AppColors.info;
    }
  }

  Color get _softColor {
    switch (widget.type) {
      case PaymentResultType.success:
        return AppColors.successLight;
      case PaymentResultType.failed:
        return AppColors.errorLight;
      case PaymentResultType.cancelled:
        return AppColors.warningLight;
      case PaymentResultType.pending:
        return AppColors.infoLight;
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case PaymentResultType.success:
        return Icons.check_rounded;
      case PaymentResultType.failed:
        return Icons.close_rounded;
      case PaymentResultType.cancelled:
        return Icons.block_rounded;
      case PaymentResultType.pending:
        return Icons.hourglass_top_rounded;
    }
  }

  String get _title {
    switch (widget.type) {
      case PaymentResultType.success:
        return 'Payment successful';
      case PaymentResultType.failed:
        return 'Payment failed';
      case PaymentResultType.cancelled:
        return 'Payment cancelled';
      case PaymentResultType.pending:
        return 'Payment pending';
    }
  }

  String get _message {
    switch (widget.type) {
      case PaymentResultType.success:
        return 'Thank you! Your order has been placed.';
      case PaymentResultType.failed:
        return 'We could not complete your payment.';
      case PaymentResultType.cancelled:
        return 'You cancelled the payment.';
      case PaymentResultType.pending:
        return 'We could not confirm your payment yet.';
    }
  }

  // ---------------- build ----------------
  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    final hasPayment =
        widget.paymentStatus != null && widget.paymentStatus!.isNotEmpty;
    final hasOrder =
        widget.orderStatus != null && widget.orderStatus!.isNotEmpty;
    final hasReason =
        !_isSuccess && widget.reason != null && widget.reason!.isNotEmpty;

    return PopScope(
      canPop: false, // back button goes Home, not back into the payment page
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onGoHome();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // Status-tinted wash that fades into the background
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: Responsive.w(340),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              _softColor,
                              _softColor.withOpacity(0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(24),
                          vertical: Responsive.w(20),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _statusBadge(),
                              SizedBox(height: Responsive.w(28)),
                              FadeTransition(
                                opacity: _contentFade,
                                child: SlideTransition(
                                  position: _contentSlide,
                                  child: Column(
                                    children: [
                                      Text(
                                        _title,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyle.screenTitle,
                                      ),
                                      SizedBox(height: Responsive.w(8)),
                                      Text(
                                        _message,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyle.description,
                                      ),
                                      SizedBox(height: Responsive.w(32)),
                                      _ticket(
                                        context,
                                        hasPayment: hasPayment,
                                        hasOrder: hasOrder,
                                        hasReason: hasReason,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Only action: go home (pinned bottom bar)
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(16),
                  Responsive.w(12),
                  Responsive.w(16),
                  Responsive.w(12),
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.borderLight)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: CustomButton(
                      text: 'Go to Home',
                      icon: Icons.home_rounded,
                      onPressed: widget.onGoHome,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- status badge ----------------

  /// Solid status circle with two soft rings that ripple outward.
  /// Ripples once for final states, loops gently while pending.
  Widget _statusBadge() {
    final inner = Responsive.w(84);
    final box = Responsive.w(180);

    return SizedBox(
      width: box,
      height: box,
      child: AnimatedBuilder(
        animation: Listenable.merge([_entry, _pulse]),
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _ring(inner, 0.0),
              _ring(inner, 0.35),
              // Static soft halo
              Container(
                width: inner * 1.45,
                height: inner * 1.45,
                decoration: BoxDecoration(
                  color: _softColor,
                  shape: BoxShape.circle,
                ),
              ),
              Transform.scale(
                scale: _badgeScale.value.clamp(0.0, 1.4),
                child: Container(
                  width: inner,
                  height: inner,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _color.withOpacity(0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    _icon,
                    size: inner * 0.52,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ring(double inner, double delay) {
    double t;
    if (_isPending) {
      t = (_pulse.value + (1 - delay)) % 1.0; // endless loop, staggered
    } else {
      t = ((_pulse.value - delay) / (1 - delay)).clamp(0.0, 1.0);
    }
    // Hold rings invisible until the badge has popped in.
    if (_entry.value < 0.2) t = 0;

    final size = inner * (1.0 + t * 1.1);
    final opacity = t == 0 ? 0.0 : (1 - t) * 0.45;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _color.withOpacity(opacity), width: 2),
      ),
    );
  }

  // ---------------- ticket card ----------------

  Widget _ticket(
      BuildContext context, {
        required bool hasPayment,
        required bool hasOrder,
        required bool hasReason,
      }) {
    const notch = 10.0;
    final hasDetails = hasPayment || hasOrder || hasReason;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // ---- Top: order id (tap to copy)
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(16),
              bottom: Radius.circular(hasDetails ? 0 : 16),
            ),
            child: InkWell(
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(16),
                bottom: Radius.circular(hasDetails ? 0 : 16),
              ),
              onTap: () => _copyOrderId(context),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(20),
                  vertical: Responsive.w(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order ID', style: AppTextStyle.bodySmall),
                          const SizedBox(height: 4),
                          Text(
                            '#${widget.orderId}',
                            style: AppTextStyle.screenTitle.copyWith(
                              fontSize: Responsive.w(26),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _softColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: _color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (hasDetails) ...[
            // ---- Perforated tear line with side notches
            SizedBox(
              height: notch * 2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: notch + 6,
                    right: notch + 6,
                    top: notch - 0.5,
                    child: const _DashedLine(),
                  ),
                  Positioned(
                    left: -notch,
                    top: 0,
                    child: _notch(notch),
                  ),
                  Positioned(
                    right: -notch,
                    top: 0,
                    child: _notch(notch),
                  ),
                ],
              ),
            ),

            // ---- Bottom: details
            Padding(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(20),
                Responsive.w(4),
                Responsive.w(20),
                Responsive.w(14),
              ),
              child: Column(
                children: [
                  if (hasPayment)
                    _row('Payment', widget.paymentStatus!, chip: true),
                  if (hasOrder) _row('Order', widget.orderStatus!, chip: true),
                  if (hasReason) ...[
                    SizedBox(height: Responsive.w(6)),
                    _reasonBox(widget.reason!),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _notch(double r) => Container(
    width: r * 2,
    height: r * 2,
    decoration: const BoxDecoration(
      color: AppColors.scaffoldBackground,
      shape: BoxShape.circle,
    ),
  );

  Widget _row(String label, String value, {bool chip = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppTextStyle.bodySmall),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: chip
                  ? _statusChip(value)
                  : Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyle.labelLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.labelMedium.copyWith(color: _color),
            ),
          ),
        ],
      ),
    );
  }

  /// Reason is a sentence, not a value, so it gets its own tinted callout
  /// instead of a cramped right-aligned table cell.
  Widget _reasonBox(String reason) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: _color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(reason, style: AppTextStyle.bodySmall),
          ),
        ],
      ),
    );
  }

  Future<void> _copyOrderId(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: '${widget.orderId}'));
    if (!context.mounted) return;
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Order ID copied'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

/// Dashed horizontal line used as the ticket's perforation.
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dash = 6.0;
        const gap = 5.0;
        final count = (constraints.maxWidth / (dash + gap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
                (_) => const SizedBox(
              width: dash,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.borderLight),
              ),
            ),
          ),
        );
      },
    );
  }
}