import 'package:image_picker/image_picker.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class IndividualProfileParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  IndividualProfileParser(
      {required this.sharedPreferencesManager, required this.apiService});

  String get uid => sharedPreferencesManager.getString('uid') ?? '';

  String get token => sharedPreferencesManager.getString('token') ?? '';

  /// Prefer getById (uid → individual row). getIndividualInfo 404s for some partners.
  Future<Response> getIndividualById() async {
    final body = {"id": uid, "uid": uid};
    var response = await apiService.postPrivate(
      AppConstants.getIndividualProfileById,
      body,
      token,
    );
    if (response.statusCode == 200 &&
        response.body is Map &&
        response.body['data'] is Map) {
      return response;
    }
    return apiService.postPrivate(
      AppConstants.getIndividualById,
      body,
      token,
    );
  }

  String getCover() {
    return sharedPreferencesManager.getString('cover') ?? '';
  }

  Future<Response> uploadImage(XFile data) async {
    return await apiService
        .uploadFiles(AppConstants.uploadImage, [MultipartBody('image', data)]);
  }

  void saveId(var id) {
    final value = id?.toString().trim() ?? '';
    if (value.isEmpty || value == 'null' || value == '0') return;
    sharedPreferencesManager.putString('id', value);
  }

  String? getSavedProfileId() {
    final value = sharedPreferencesManager.getString('id')?.trim() ?? '';
    if (value.isEmpty || value == 'null' || value == '0') return null;
    return value;
  }

  void clearSavedProfileId() {
    sharedPreferencesManager.clearKey('id');
  }

  void saveLocation({dynamic cid, dynamic lat, dynamic lng}) {
    if (cid != null) {
      sharedPreferencesManager.putString('cid', cid.toString());
    }
    if (lat != null) {
      sharedPreferencesManager.putString('lat', lat.toString());
    }
    if (lng != null) {
      sharedPreferencesManager.putString('lng', lng.toString());
    }
  }

  Future<Response> fetchCategories() async {
    return apiService.getPrivate(AppConstants.categories, token);
  }

  Future<Response> updateIndividual(var body) async {
    final payload = Map<String, dynamic>.from(body as Map);
    payload.putIfAbsent('uid', () => uid);
    payload.putIfAbsent('id', () => getSavedProfileId() ?? uid);
    return apiService.postPrivate(
        AppConstants.updateIndividual, payload, token);
  }
}
