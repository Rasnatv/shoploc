import 'package:dio/dio.dart';
import '../core/error/api_error handler.dart';
import '../core/utils/object_factory.dart';
import '../core/utils/productsort.dart';
import '../data/models/allproductmodel.dart';
import '../data/models/productlistmodel.dart';
import '../data/models/statemodel.dart';

class AllProductsProvider {
  bool _ok(Response r) => r.statusCode == 200 || r.statusCode == 201;

  /// Filter chosen -> POST /products/filter
  /// Sort chosen    -> POST /products/sort
  /// Neither        -> GET  /products
  Future<StateModel<ProductListResponse>?> productsProvider({
    required ProductSort sort,
    PriceRange? range,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final api = ObjectFactory().apiClient;
      final bool defaultSort = sort == ProductSort.newest;

      final Response r;
      if (range != null) {
        // price filter (sort is sent along, if not the default)
        r = await api.getFilteredProducts(
          minPrice: range.min,
          maxPrice: range.max,
          sort: defaultSort ? null : sort.apiValue,
          page: page,
          perPage: perPage,
        );
      } else if (!defaultSort) {
        // sort only
        r = await api.getSortedProducts(
            sort: sort.apiValue, page: page, perPage: perPage);
      } else {
        // no sort, no filter -> plain list (already newest first)
        r = await api.getAllProducts(page: page, perPage: perPage);
      }

      if (_ok(r)) {
        return StateModel.success(AllProductsResponse.fromJson(r.data));
      }
      return StateModel.error("Unexpected response: ${r.statusCode}");
    } on DioException catch (e) {
      return DioErrorHandler.handle<ProductListResponse>(e);
    } catch (_) {
      return StateModel.error("Something went wrong. Please try again.");
    }
  }
}
