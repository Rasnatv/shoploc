
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/formatters.dart';
import '../core/utils/productsort.dart';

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

  /// Slider stops. Every gap is at least 500, so the range can never be 0 - 0.
  static const _steps = <double>[
    0, 500, 1000, 1500, 2000, 2500, 3000, 4000, 5000, 7500,
    10000, 15000, 20000, 30000, 50000, 75000, PriceLimits.max,
  ];

  late RangeValues _values;

  int get _last => _steps.length - 1;

  int _nearestIndex(double price) {
    var best = 0;
    for (var i = 1; i < _steps.length; i++) {
      if ((_steps[i] - price).abs() < (_steps[best] - price).abs()) best = i;
    }
    return best;
  }

  /// Price range -> thumb positions, keeping at least one step between them.
  RangeValues _toSlider(double min, double max) {
    final start = _nearestIndex(min).clamp(0, _last - 1);
    final end = _nearestIndex(max).clamp(start + 1, _last);
    return RangeValues(start.toDouble(), end.toDouble());
  }

  /// Stops the thumbs from meeting while swiping.
  void _onSlide(RangeValues v) {
    var start = v.start.roundToDouble();
    var end = v.end.roundToDouble();
    if (end - start < 1) {
      if (start != _values.start) {
        start = end - 1; // left thumb is moving
      } else {
        end = start + 1; // right thumb is moving
      }
    }
    if (start < 0) {
      start = 0;
      end = 1;
    }
    if (end > _last) {
      end = _last.toDouble();
      start = end - 1;
    }
    setState(() => _values = RangeValues(start, end));
  }

  @override
  void initState() {
    super.initState();
    final c = widget.current;
    _values = _toSlider(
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
    final selected = PriceRange(
      min: _steps[_values.start.round()],
      max: _steps[_values.end.round()],
    );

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
                '${Formatters.formatPrice(selected.min)}  -  '
                    '${Formatters.formatPrice(selected.max)}'
                    '${selected.max >= PriceLimits.max ? '+' : ''}',
                style: AppTextStyle.productPriceLarge,
              ),
            ),
            RangeSlider(
              values: _values,
              min: 0,
              max: _last.toDouble(),
              divisions: _last,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.border,
              onChanged: _onSlide,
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
                            () => _values = _toSlider(r.min, r.max)),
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