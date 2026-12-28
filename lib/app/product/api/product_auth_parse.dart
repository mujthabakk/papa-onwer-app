import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/product/util/product_auth_constants.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class ProductAuthParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  ProductAuthParser({
    required this.sharedPreferencesManager,
    required this.apiService,
  });

  String get token => sharedPreferencesManager.getString('token') ?? '';

  // Every product/* route has a product_user/* twin that runs the same server
  // method, so each action calls exactly one endpoint.
  Future<Response> getSignupForm() {
    return apiService.getPublic(ProductAuthConstants.getSignupForm);
  }

  Future<Response> signup(dynamic body) {
    return apiService.postPublic(ProductAuthConstants.signup, body);
  }

  Future<Response> verifyEmail(dynamic body) {
    return apiService.postPublic(ProductAuthConstants.verifyEmail, body);
  }

  Future<Response> confirmEmailOtp(dynamic body) {
    return apiService.postPublic(ProductAuthConstants.confirmOtp, body);
  }

  Future<Response> checkPhoneExist(dynamic body) {
    return apiService.postPublic(ProductAuthConstants.checkPhoneExist, body);
  }

  Future<Response> uploadImage(XFile data) {
    return apiService
        .uploadFiles(AppConstants.uploadImage, [MultipartBody('image', data)]);
  }

  Future<Response> getActiveCountries({String? country, String? lang}) {
    return apiService.getPublic(ApiService.withQuery(
      AppConstants.getActiveCountries,
      {'country': country, 'lang': lang},
    ));
  }

  Future<Response> getActiveStates(String country) {
    return apiService.getPublic(ApiService.withQuery(
      AppConstants.getActiveStates,
      {'country': country},
    ));
  }

  Future<Response> getActiveCities(String country, {int? stateId}) {
    return apiService.getPublic(ApiService.withQuery(
      AppConstants.getHomeCities,
      {'country': country, 'state_id': stateId},
    ));
  }
}
