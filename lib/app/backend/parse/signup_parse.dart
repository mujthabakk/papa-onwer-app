/*Papabear*/
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class SignUpParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  SignUpParser(
      {required this.sharedPreferencesManager, required this.apiService});

  Future<Response> uploadImage(XFile data) async {
    return await apiService
        .uploadFiles(AppConstants.uploadImage, [MultipartBody('image', data)]);
  }

  Future<Response> verifyEmail(dynamic body) async {
    var response = await apiService.postPublic(AppConstants.verifyEmail, body);
    return response;
  }

  Future<Response> verifyPhone(dynamic body) async {
    var response =
        await apiService.postPublic(AppConstants.verifyPhoneRegister, body);
    return response;
  }

  Future<Response> verifyOTP(dynamic param) async {
    return await apiService.postPublic(AppConstants.verifyOTP, param);
  }

  String getSMSName() {
    return sharedPreferencesManager.getString('smsName') ??
        AppConstants.defaultSMSGateway;
  }

  Future<Response> getActiveCountries({String? country, String? lang}) async {
    return await apiService.getPublic(ApiService.withQuery(
      AppConstants.getActiveCountries,
      {'country': country, 'lang': lang},
    ));
  }

  Future<Response> getActiveCities(String country) async {
    return await apiService.getPublic(ApiService.withQuery(
      AppConstants.getHomeCities,
      {'country': country},
    ));
  }

  Future<Response> getHomeCities() async {
    return getActiveCities('IN');
  }

  Future<Response> checkPhoneExist(dynamic body) async {
    var response =
        await apiService.postPublic(AppConstants.checkPhoneExist, body);
    return response;
  }

  Future<Response> saveMyRequest(dynamic body) async {
    var response =
        await apiService.postPublic(AppConstants.saveMyRequest, body);
    return response;
  }

  Future<Response> getRegisterTypes({String? country}) async {
    final body = <String, dynamic>{
      if (country != null && country.isNotEmpty) 'country': country,
    };
    return apiService.postPublic(AppConstants.registerGetTypes, body);
  }
}
