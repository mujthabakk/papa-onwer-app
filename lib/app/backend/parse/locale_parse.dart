import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class LocaleParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  LocaleParser({
    required this.sharedPreferencesManager,
    required this.apiService,
  });

  String? getUid() => sharedPreferencesManager.getString('uid');

  Future<Response> getLanguages() async {
    return apiService.postPublic(AppConstants.localeGetLanguages, {});
  }

  Future<Response> getConfig({required String lang, String? country}) async {
    // POST keeps the uid out of server and proxy logs.
    final uid = getUid() ?? '';
    return apiService.postPublic(AppConstants.localeGetConfig, {
      if (country != null && country.isNotEmpty) 'country': country,
      if (uid.isNotEmpty) 'uid': uid,
    });
  }

  Future<Response> getUiStrings({required String lang}) async {
    return apiService.postPublic(AppConstants.localeGetUiStrings, {
      'lang': lang,
    });
  }

  Future<Response> getActiveCountries({
    required String lang,
    String? country,
  }) async {
    return apiService.getPublic(ApiService.withQuery(
      AppConstants.getActiveCountries,
      {'country': country, 'lang': lang},
    ));
  }

  Future<Response> getActiveStates({
    required String lang,
    required String country,
  }) async {
    return apiService.getPublic(ApiService.withQuery(
      AppConstants.getActiveStates,
      {'country': country},
    ));
  }

  Future<Response> getAppSettingsByLanguageId({required String lang}) async {
    final uid = getUid();
    return apiService.postPublic(AppConstants.getAppSettingsByLanguageId, {
      'lang': lang,
      if (uid != null && uid.isNotEmpty) 'uid': uid,
    });
  }

  Future<Response> saveUserPreference({
    required int userId,
    required String language,
    required String country,
  }) async {
    final body = {
      'uid': userId,
      'user_id': userId,
      'language': language,
      'country': country,
    };
    final token = sharedPreferencesManager.getString('token') ?? '';
    if (token.isEmpty) {
      return apiService.postPublic(AppConstants.localeSaveUserPreference, body);
    }
    return apiService.postPrivate(
      AppConstants.localeSaveUserPreference,
      body,
      token,
    );
  }

  Future<Response> saveProfilePreference({
    required int userId,
    required String language,
    required String country,
  }) async {
    final token = sharedPreferencesManager.getString('token') ?? '';
    if (token.isEmpty) {
      return const Response(statusCode: 0);
    }
    return apiService.postPrivate(
      AppConstants.profileUpdate,
      {
        'id': userId,
        'language': language,
        'country': country,
      },
      token,
    );
  }

  bool isLoggedIn() =>
      (sharedPreferencesManager.getString('token') ?? '').isNotEmpty;
}
