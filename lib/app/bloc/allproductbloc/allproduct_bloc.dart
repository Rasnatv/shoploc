import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/allproductprovider.dart';
import '../../core/utils/productsort.dart';
import '../../data/models/productlistmodel.dart';
import '../../data/models/statemodel.dart';
import 'allproduct_event.dart';
import 'allproduct_state.dart';


class AllProductsBloc extends Bloc<AllProductsEvent, AllProductsState> {
  static const int perPage = 10;

  final AllProductsProvider _provider;

  ProductSort _sort = ProductSort.newest;
  PriceRange? _range;

  /// Bumped on every new first-page request, so a slow old response
  /// (e.g. before the user changed the sort) is ignored.
  int _requestId = 0;

  AllProductsBloc({AllProductsProvider? provider})
      : _provider = provider ?? AllProductsProvider(),
        super(const AllProductsInitialState()) {
    on<LoadAllProductsEvent>(
            (e, emit) async => await _reload(emit, showLoader: true));
    on<RefreshAllProductsEvent>(
            (e, emit) async => await _reload(emit, showLoader: false));
    on<LoadMoreAllProductsEvent>(_onLoadMore);

    on<ChangeProductSortEvent>((e, emit) async {
      if (e.sort == _sort) return;
      _sort = e.sort;
      await _reload(emit, showLoader: true);
    });

    on<ApplyPriceFilterEvent>((e, emit) async {
      final next = e.range.isFull ? null : e.range;
      if (next == _range) return;
      _range = next;
      await _reload(emit, showLoader: true);
    });

    on<ClearPriceFilterEvent>((e, emit) async {
      if (_range == null) return;
      _range = null;
      await _reload(emit, showLoader: true);
    });
  }

  Future<StateModel<ProductListResponse>?> _fetch(int page) =>
      _provider.productsProvider(
        sort: _sort,
        range: _range,
        page: page,
        perPage: perPage,
      );

  Future<void> _reload(Emitter<AllProductsState> emit,
      {required bool showLoader}) async {
    final id = ++_requestId;
    final previous = state;

    if (showLoader) {
      emit(AllProductsLoadingState(sort: _sort, priceRange: _range));
    }

    try {
      final res = await _fetch(1);
      if (id != _requestId) return; // newer request started

      final data = res.payload<ProductListResponse>();
      if (data == null) {
        // pull-to-refresh failed: keep the list on screen
        if (!showLoader && previous is AllProductsLoadedState) {
          emit(previous);
          return;
        }
        emit(AllProductsErrorState(
          errorMessage: res.errorText() ?? 'Failed to load products.',
          sort: _sort,
          priceRange: _range,
        ));
        return;
      }

      emit(AllProductsLoadedState(
        products: data.products,
        page: 1,
        hasMore: data.products.length >= perPage,
        sort: _sort,
        priceRange: _range,
      ));
    } catch (_) {
      if (id != _requestId) return;
      emit(AllProductsErrorState(
        errorMessage: 'Something went wrong. Please try again.',
        sort: _sort,
        priceRange: _range,
      ));
    }
  }

  Future<void> _onLoadMore(LoadMoreAllProductsEvent event,
      Emitter<AllProductsState> emit) async {
    final current = state;
    if (current is! AllProductsLoadedState ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    final id = _requestId;
    emit(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.page + 1;
      final res = await _fetch(nextPage);
      if (id != _requestId) return; // sort/filter changed meanwhile

      final data = res.payload<ProductListResponse>();
      if (data == null) {
        emit(current.copyWith(isLoadingMore: false)); // scroll again to retry
        return;
      }

      final existing = current.products.map((p) => p.id).toSet();
      final fresh = data.products.where((p) => !existing.contains(p.id));

      emit(current.copyWith(
        products: [...current.products, ...fresh],
        page: nextPage,
        hasMore: data.products.length >= perPage,
        isLoadingMore: false,
      ));
    } catch (_) {
      if (id != _requestId) return;
      emit(current.copyWith(isLoadingMore: false));
    }
  }
}
