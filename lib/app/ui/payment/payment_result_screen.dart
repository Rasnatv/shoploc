import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';

enum PaymentResultType { success, failed, cancelled, pending }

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

  Color get _color {
    switch (type) {
      case PaymentResultType.success:
        return Colors.green;
      case PaymentResultType.failed:
        return Colors.red;
      case PaymentResultType.cancelled:
        return Colors.orange;
      case PaymentResultType.pending:
        return Colors.blueGrey;
    }
  }

  IconData get _icon {
    switch (type) {
      case PaymentResultType.success:
        return Icons.check_circle_rounded;
      case PaymentResultType.failed:
        return Icons.error_rounded;
      case PaymentResultType.cancelled:
        return Icons.cancel_rounded;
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

  @override
  Widget build(BuildContext context) {
    final isSuccess = type == PaymentResultType.success;

    return PopScope(
      canPop: false, // back button goes Home, not back into the payment page
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onGoHome();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icon, size: 80, color: _color),
                ),
                const SizedBox(height: 24),
                Text(_title,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.appBarTitle),
                const SizedBox(height: 8),
                Text(_message,
                    textAlign: TextAlign.center, style: AppTextStyle.caption),
                const SizedBox(height: 24),

                // Details card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _row('Order ID', '#$orderId'),
                      if (paymentStatus != null && paymentStatus!.isNotEmpty)
                        _row('Payment status', paymentStatus!),
                      if (orderStatus != null && orderStatus!.isNotEmpty)
                        _row('Order status', orderStatus!),
                      if (!isSuccess && reason != null && reason!.isNotEmpty)
                        _row('Reason', reason!),
                    ],
                  ),
                ),
                const Spacer(),

                // Only button: go home
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: onGoHome,
                    child: const Text('Go to Home'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: AppTextStyle.caption)),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.right, style: AppTextStyle.labelLarge),
          ),
        ],
      ),
    );
  }
}