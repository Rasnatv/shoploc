import '../../core/utils/productsort.dart';
import '../../data/models/homemodel.dart';

/// Every state carries the current [sort] / [priceRange] so the toolbar
/// keeps showing them while loading or after an error.
abstract class AllProductsState {
  final ProductSort sort;
  final PriceRange? priceRange; // null = no filter

  const AllProductsState({required this.sort, this.priceRange});

  bool get hasFilter => priceRange != null;
}

class AllProductsInitialState extends AllProductsState {
  const AllProductsInitialState()
      : super(sort: ProductSort.newest, priceRange: null);
}

class AllProductsLoadingState extends AllProductsState {
  const AllProductsLoadingState({required super.sort, super.priceRange});
}

class AllProductsLoadedState extends AllProductsState {
  final List<HomeProductModel> products;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const AllProductsLoadedState({
    required this.products,
    required this.page,
    required this.hasMore,
    required super.sort,
    super.priceRange,
    this.isLoadingMore = false,
  });

  AllProductsLoadedState copyWith({
    List<HomeProductModel>? products,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) =>
      AllProductsLoadedState(
        products: products ?? this.products,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        sort: sort,
        priceRange: priceRange,
      );
}

class AllProductsErrorState extends AllProductsState {
  final String errorMessage;
  const AllProductsErrorState({
    required this.errorMessage,
    required super.sort,
    super.priceRange,
  });
}
