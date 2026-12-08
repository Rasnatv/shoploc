import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/formatters.dart';
import '../core/utils/productsort.dart';

/// Bottom sheet: pick a sort option. Returns the chosen [ProductSort].
Future<ProductSort?> showSortSheet(
    BuildContext context, ProductSort current) {
  return showModalBottomSheet<ProductSort>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: AppTextStyle.sectionHeading),
            const SizedBox(height: 8),
            for (final s in ProductSort.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Navigator.pop(ctx, s),
                title: Text(
                  s.label,
                  style: AppTextStyle.bodyMedium.copyWith(
                    fontWeight: s == current ? FontWeight.w700 : null,
                    color: s == current
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
                trailing: s == current
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
              ),
          ],
        ),
      ),
    ),
  );
}

/// Bottom sheet: pick a price range.
/// Returns a [PriceRange] (Apply) or null (dismissed).
/// "Reset" returns the full range, which the bloc treats as "no filter".
Future<PriceRange?> showPriceFilterSheet(
    BuildContext context, PriceRange? current) {
  return showModalBottomSheet<PriceRange>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _PriceFilterSheet(current: current),
  );
}

class _PriceFilterSheet extends StatefulWidget {
  final PriceRange? current;
  const _PriceFilterSheet({required this.current});

  @override
  State<_PriceFilterSheet> createState() => _PriceFilterSheetState();
}

class _PriceFilterSheetState extends State<_PriceFilterSheet> {
  static const _quick = <PriceRange>[
    PriceRange(min: 0, max: 500),
    PriceRange(min: 500, max: 1000),
    PriceRange(min: 1000, max: 2000),
    PriceRange(min: 2000, max: 5000),
    PriceRange(min: 5000, max: PriceLimits.max),
  ];

  late RangeValues _values;

  @override
  void initState() {
    super.initState();
    final c = widget.current;
    _values = RangeValues(
      c?.min ?? PriceLimits.min,
      c?.max ?? PriceLimits.max,
    );
  }

  String _label(PriceRange r) => r.max >= PriceLimits.max
      ? '${Formatters.formatPrice(r.min)}+'
      : '${Formatters.formatPrice(r.min)} - ${Formatters.formatPrice(r.max)}';

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final selected = PriceRange(min: _values.start, max: _values.end);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter by price', style: AppTextStyle.sectionHeading),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${Formatters.formatPrice(_values.start)}  -  '
                    '${Formatters.formatPrice(_values.end)}'
                    '${_values.end >= PriceLimits.max ? '+' : ''}',
                style: AppTextStyle.productPriceLarge,
              ),
            ),
            RangeSlider(
              values: _values,
              min: PriceLimits.min,
              max: PriceLimits.max,
              divisions: 200, // step = 500
              activeColor: AppColors.primary,
              inactiveColor: AppColors.border,
              onChanged: (v) => setState(() => _values = v),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _quick)
                  ChoiceChip(
                    label: Text(_label(r)),
                    selected: selected == r,
                    selectedColor: AppColors.primaryMuted,
                    labelStyle: AppTextStyle.categoryChip.copyWith(
                      color: selected == r
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                    onSelected: (_) => setState(
                            () => _values = RangeValues(r.min, r.max)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const PriceRange(
                          min: PriceLimits.min, max: PriceLimits.max),
                    ),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, selected),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
