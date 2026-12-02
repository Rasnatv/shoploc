
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';
import '../../data/models/paymentmodel.dart';

class PaymentMethodSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const PaymentMethodSelector(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _tile(PaymentMethod.online, 'Online Payment',
            'UPI, Cards, Net Banking, Wallets',
            Icons.account_balance_wallet_outlined),


      ],
    );
  }

  Widget _tile(String v, String title, String sub, IconData icon) {
    final selected = value == v;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onChanged(v),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderLight,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyle.labelLarge),
                  Text(sub, style: AppTextStyle.caption),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
