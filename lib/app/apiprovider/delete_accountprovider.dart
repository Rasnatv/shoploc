import 'package:dio/dio.dart';
import '../core/error/api_error handler.dart';
import '../core/utils/object_factory.dart';
import '../data/models/deleteaccountmodel.dart';
import '../data/models/statemodel.dart';

class DeleteAccountProvider {
  bool _ok(Response r) => r.statusCode == 200 || r.statusCode == 201;

  /// DELETE /account/delete   body: {"reason": "..."}
  Future<StateModel<DeleteAccountResponse>?> deleteAccountProvider(
      DeleteAccountRequest request) async {
    try {
      final r =
      await ObjectFactory().apiClient.deleteAccount(request.toJson());
      if (_ok(r)) {
        final res =
        DeleteAccountResponse.fromJson(Map<String, dynamic>.from(r.data));
        if (res.success) return StateModel.success(res);
        return StateModel.error(
            res.message.isEmpty ? 'Could not delete the account.' : res.message);
      }
      return StateModel.error("Unexpected response: ${r.statusCode}");
    } on DioException catch (e) {
      return DioErrorHandler.handle<DeleteAccountResponse>(e);
    } catch (_) {
      return StateModel.error("Something went wrong. Please try again.");
    }
  }
}