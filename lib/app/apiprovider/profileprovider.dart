import 'package:dio/dio.dart';
import '../core/error/api_error handler.dart';
import '../core/utils/object_factory.dart';
import '../data/models/profilemodel.dart';
import '../data/models/statemodel.dart';

class ProfileProvider {
  bool _ok(Response r) => r.statusCode == 200 || r.statusCode == 201;

  Future<StateModel<UpdateProfileResponse>?> updateProfileProvider(
      UpdateProfileRequest request) async {
    try {
      final r = await ObjectFactory().apiClient.updateProfile(request.toJson());
      if (_ok(r)) {
        return StateModel.success(UpdateProfileResponse.fromJson(r.data));
      }
      return StateModel.error("Unexpected response: ${r.statusCode}");
    } on DioException catch (e) {
      return DioErrorHandler.handle<UpdateProfileResponse>(e);
    } catch (_) {
      return StateModel.error("Something went wrong. Please try again.");
    }
  }
}