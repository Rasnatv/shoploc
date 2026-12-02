// import 'package:flutter/material.dart';
//
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_text_style.dart';
//
// enum PaymentResultType { success, failed, cancelled, pending }
//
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
//   Color get _color {
//     switch (type) {
//       case PaymentResultType.success:
//         return Colors.green;
//       case PaymentResultType.failed:
//         return Colors.red;
//       case PaymentResultType.cancelled:
//         return Colors.orange;
//       case PaymentResultType.pending:
//         return Colors.blueGrey;
//     }
//   }
//
//   IconData get _icon {
//     switch (type) {
//       case PaymentResultType.success:
//         return Icons.check_circle_rounded;
//       case PaymentResultType.failed:
//         return Icons.error_rounded;
//       case PaymentResultType.cancelled:
//         return Icons.cancel_rounded;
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
//   @override
//   Widget build(BuildContext context) {
//     final isSuccess = type == PaymentResultType.success;
//
//     return PopScope(
//       canPop: false, // back button goes Home, not back into the payment page
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) onGoHome();
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.scaffoldBackground,
//         body: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               children: [
//                 const Spacer(),
//                 Container(
//                   padding: const EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     color: _color.withOpacity(0.12),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(_icon, size: 80, color: _color),
//                 ),
//                 const SizedBox(height: 24),
//                 Text(_title,
//                     textAlign: TextAlign.center,
//                     style: AppTextStyle.appBarTitle),
//                 const SizedBox(height: 8),
//                 Text(_message,
//                     textAlign: TextAlign.center, style: AppTextStyle.caption),
//                 const SizedBox(height: 24),
//
//                 // Details card
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.surface,
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Column(
//                     children: [
//                       _row('Order ID', '#$orderId'),
//                       if (paymentStatus != null && paymentStatus!.isNotEmpty)
//                         _row('Payment status', paymentStatus!),
//                       if (orderStatus != null && orderStatus!.isNotEmpty)
//                         _row('Order status', orderStatus!),
//                       if (!isSuccess && reason != null && reason!.isNotEmpty)
//                         _row('Reason', reason!),
//                     ],
//                   ),
//                 ),
//                 const Spacer(),
//
//                 // Only button: go home
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: onGoHome,
//                     child: const Text('Go to Home'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _row(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(flex: 2, child: Text(label, style: AppTextStyle.caption)),
//           const SizedBox(width: 12),
//           Expanded(
//             flex: 3,
//             child: Text(value,
//                 textAlign: TextAlign.right, style: AppTextStyle.labelLarge),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive.dart';

enum PaymentResultType { success, failed, cancelled, pending }

/// Shown after the payment flow ends. Styled with the Shoploc theme
/// (AppColors status colours, Playfair headings, card + bottom-bar layout
/// used on Confirm Order).
class PaymentResultScreen extends StatelessWidget {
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

  // ---------------- per-type look (all from AppColors) ----------------
  Color get _color {
    switch (type) {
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
    switch (type) {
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
    switch (type) {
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
    switch (type) {
      case PaymentResultType.success:
        return 'Payment Successful';
      case PaymentResultType.failed:
        return 'Payment Failed';
      case PaymentResultType.cancelled:
        return 'Payment Cancelled';
      case PaymentResultType.pending:
        return 'Payment Pending';
    }
  }

  String get _message {
    switch (type) {
      case PaymentResultType.success:
        return 'Thank you! Your order has been placed successfully.';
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
    final isSuccess = type == PaymentResultType.success;

    final rows = <Widget>[
      _row('Order ID', '#$orderId'),
      if (paymentStatus != null && paymentStatus!.isNotEmpty)
        _row('Payment status', paymentStatus!, chip: true),
      if (orderStatus != null && orderStatus!.isNotEmpty)
        _row('Order status', orderStatus!, chip: true),
      if (!isSuccess && reason != null && reason!.isNotEmpty)
        _row('Reason', reason!),
    ];

    return PopScope(
      canPop: false, // back button goes Home, not back into the payment page
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onGoHome();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(Responsive.w(20)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _statusIcon(),
                          SizedBox(height: Responsive.w(24)),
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
                          SizedBox(height: Responsive.w(28)),

                          // Details card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.w(16),
                              vertical: Responsive.w(10),
                            ),
                            decoration: _card(),
                            child: Column(
                              children: [
                                for (int i = 0; i < rows.length; i++) ...[
                                  rows[i],
                                  if (i != rows.length - 1)
                                    const Divider(height: 1),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Only action: go home (pinned bottom bar, like Confirm Order)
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
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: CustomButton(
                      text: 'Go to Home',
                      icon: Icons.home_rounded,
                      onPressed: onGoHome,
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

  // ---------------- pieces ----------------
  BoxDecoration _card() => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.borderLight),
    boxShadow: const [
      BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
    ],
  );

  /// Soft outer ring + solid inner circle in the status colour.
  Widget _statusIcon() {
    final outer = Responsive.w(112);
    final inner = Responsive.w(76);
    return Container(
      width: outer,
      height: outer,
      decoration: BoxDecoration(color: _softColor, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Container(
        width: inner,
        height: inner,
        decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
        child: Icon(_icon, size: inner * 0.55, color: AppColors.textLight),
      ),
    );
  }

  Widget _row(String label, String value, {bool chip = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppTextStyle.bodySmall),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: chip
                ? Align(
              alignment: Alignment.centerRight,
              child: _statusChip(value),
            )
                : Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyle.labelLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        value,
        style: AppTextStyle.labelMedium.copyWith(color: _color),
      ),
    );
  }
}