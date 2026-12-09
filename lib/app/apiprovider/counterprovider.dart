import 'package:dio/dio.dart';
import '../core/error/api_error handler.dart';
import '../core/utils/object_factory.dart';
import '../data/models/countermodel.dart';
import '../data/models/statemodel.dart';

class CountProvider {
  bool _ok(Response r) => r.statusCode == 200 || r.statusCode == 201;

  /// GET /cart/count
  Future<StateModel<CountResponse>?> cartCountProvider() async {
    try {
      final r = await ObjectFactory().apiClient.getCartCount();
      if (_ok(r)) return StateModel.success(CountResponse.fromJson(r.data));
      return StateModel.error("Unexpected response: ${r.statusCode}");
    } on DioException catch (e) {
      return DioErrorHandler.handle<CountResponse>(e);
    } catch (_) {
      return StateModel.error("Something went wrong. Please try again.");
    }
  }
}