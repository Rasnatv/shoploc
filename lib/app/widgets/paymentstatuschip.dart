import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../data/models/ordersmodel.dart';

class PaymentStatusChip extends StatelessWidget {
  final OrderModel order;
  const PaymentStatusChip({super.key, required this.order});

  Color get _color {
    switch (order.paymentStatusLower) {
      case 'paid':
        return AppColors.success;
      case 'failed':
        return AppColors.error;
      case 'pending':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _icon {
    switch (order.paymentStatusLower) {
      case 'paid':
        return Icons.check_circle_rounded;
      case 'failed':
        return Icons.cancel_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (order.paymentStatusLabel.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: _color),
          const SizedBox(width: 4),
          Text(
            'Payment ${order.paymentStatusLabel}'.toUpperCase(),
            style: AppTextStyle.badgeText
                .copyWith(color: _color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}