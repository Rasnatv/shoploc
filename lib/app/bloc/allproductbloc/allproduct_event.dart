import '../../core/utils/productsort.dart';

abstract class AllProductsEvent {
  const AllProductsEvent();
}

/// First page with the full-screen loader.
class LoadAllProductsEvent extends AllProductsEvent {
  const LoadAllProductsEvent();
}

/// Next page (scroll near the bottom).
class LoadMoreAllProductsEvent extends AllProductsEvent {
  const LoadMoreAllProductsEvent();
}

/// Pull-to-refresh (keeps content on screen).
class RefreshAllProductsEvent extends AllProductsEvent {
  const RefreshAllProductsEvent();
}

/// User picked a sort option.
class ChangeProductSortEvent extends AllProductsEvent {
  final ProductSort sort;
  const ChangeProductSortEvent(this.sort);
}

/// User applied a price range.
class ApplyPriceFilterEvent extends AllProductsEvent {
  final PriceRange range;
  const ApplyPriceFilterEvent(this.range);
}

/// Remove the price filter.
class ClearPriceFilterEvent extends AllProductsEvent {
  const ClearPriceFilterEvent();
}
