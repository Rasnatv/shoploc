
import 'package:dio/dio.dart';
import '../core/error/api_error handler.dart';
import '../core/utils/object_factory.dart';
import '../data/models/paymentmodel.dart';
import '../data/models/statemodel.dart';

class PaymentProvider {
  bool _ok(Response r) => r.statusCode == 200 || r.statusCode == 201;

  String? _apiError(dynamic data) {
    if (data is Map && data['status']?.toString() == '0') {
      return data['message']?.toString() ?? 'Request failed.';
    }
    return null;
  }

  /// POST /order/place
  Future<StateModel<PlaceOrderResponse>?> placeOrderProvider(
      PlaceOrderRequest req) async {
    try {
      final r = await ObjectFactory().apiClient.placeOrder(req.toJson());
      final err = _apiError(r.data);
      if (err != null) return StateModel.error(err);
      if (_ok(r)) return StateModel.success(PlaceOrderResponse.fromJson(r.data));
      return StateModel.error('Unexpected response: ${r.statusCode}');
    } on DioException catch (e) {
      return DioErrorHandler.handle<PlaceOrderResponse>(e);
    } catch (_) {
      return StateModel.error('Something went wrong. Please try again.');
    }
  }

  /// POST /order/payment-status
  Future<StateModel<PaymentStatusResponse>?> paymentStatusProvider(
      int orderId) async {
    try {
      final r = await ObjectFactory().apiClient.getPaymentStatus(orderId);

      // The server may send status "0" + "Payment status fetched." together
      // with valid data. That is NOT an error, so read the data first.
      final raw = r.data;
      if (_ok(r) &&
          raw is Map &&
          raw['data'] is Map &&
          (raw['data'] as Map).isNotEmpty) {
        return StateModel.success(
            PaymentStatusResponse.fromJson(Map<String, dynamic>.from(raw)));
      }

      final err = _apiError(r.data);
      if (err != null) return StateModel.error(err);
      if (_ok(r)) {
        return StateModel.success(PaymentStatusResponse.fromJson(
            Map<String, dynamic>.from(r.data as Map)));
      }
      return StateModel.error('Unexpected response: ${r.statusCode}');
    } on DioException catch (e) {
      return DioErrorHandler.handle<PaymentStatusResponse>(e);
    } catch (_) {
      return StateModel.error('Something went wrong. Please try again.');
    }
  }

  /// POST /order/pay-link
  Future<StateModel<String>?> payLinkProvider(int orderId) async {
    try {
      final r = await ObjectFactory().apiClient.getPayLink(orderId);
      final err = _apiError(r.data);
      if (err != null) return StateModel.error(err);
      if (_ok(r)) {
        final d = r.data is Map ? r.data['data'] : null;
        final url = d is Map
            ? (d['payment_url'] ?? d['pay_url'] ?? d['url'])?.toString()
            : null;
        if (url == null || url.isEmpty) {
          return StateModel.error('Payment link not received. Please try again.');
        }
        return StateModel.success(url);
      }
      return StateModel.error('Unexpected response: ${r.statusCode}');
    } on DioException catch (e) {
      return DioErrorHandler.handle<String>(e);
    } catch (_) {
      return StateModel.error('Something went wrong. Please try again.');
    }
  }
}
