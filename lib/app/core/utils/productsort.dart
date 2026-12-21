/// Sort options of POST /products/sort. [apiValue] is sent as {"sort": ...}.
enum ProductSort { newest, oldest, priceLow, priceHigh }

extension ProductSortX on ProductSort {
  String get apiValue {
    switch (this) {
      case ProductSort.newest:
        return 'newest';
      case ProductSort.oldest:
        return 'oldest';
      case ProductSort.priceLow:
        return 'price-low';
      case ProductSort.priceHigh:
        return 'price-high';
    }
  }

  String get label {
    switch (this) {
      case ProductSort.newest:
        return 'Newest First';
      case ProductSort.oldest:
        return 'Oldest First';
      case ProductSort.priceLow:
        return 'Price: Low to High';
      case ProductSort.priceHigh:
        return 'Price: High to Low';
    }
  }
}

/// Price filter limits (slider range).
class PriceLimits {
  PriceLimits._();
  static const double min = 0;
  static const double max = 100000;
}

/// Selected price range for POST /products/filter.
class PriceRange {
  final double min;
  final double max;
  const PriceRange({required this.min, required this.max});

  /// True when the range covers everything (= no filter).
  bool get isFull => min <= PriceLimits.min && max >= PriceLimits.max;

  @override
  bool operator ==(Object other) =>
      other is PriceRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);
}