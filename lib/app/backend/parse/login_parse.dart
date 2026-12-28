import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';
import 'package:get/get.dart';

class LoginParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  LoginParser(
      {required this.sharedPreferencesManager, required this.apiService});

  Future<Response> onLogin(dynamic body) async {
    var response = await apiService.postPublic(AppConstants.onLogin, body);
    return response;
  }

  int userLogin() {
    return sharedPreferencesManager.getInt('userLogin') ??
        AppConstants.userLogin;
  }

  void saveToken(String token) {
    sharedPreferencesManager.putString('token', token);
  }

  void saveInfo(String id, String firstName, String lastName, String cover,
      String email, String mobile, String type) {
    sharedPreferencesManager.putString('uid', id);
    sharedPreferencesManager.putString('first_name', firstName);
    sharedPreferencesManager.putString('last_name', lastName);
    sharedPreferencesManager.putString('email', email);
    sharedPreferencesManager.putString('cover', cover);
    sharedPreferencesManager.putString('phone', mobile);
    sharedPreferencesManager.putString('type', type);
    sharedPreferencesManager.putBool(
        'is_product_user', type.toLowerCase() == 'product');
  }

  void saveProductUser(bool value) {
    sharedPreferencesManager.putBool('is_product_user', value);
  }

  void saveOtherInfo(String name, String cover, String background,
      double rating, String totalRating) {
    sharedPreferencesManager.putString('name', name);
    sharedPreferencesManager.putString('cover', cover);
    sharedPreferencesManager.putString('background', background);
    sharedPreferencesManager.putDouble('rating', rating);
    sharedPreferencesManager.putString('totalRating', totalRating);
  }

  void saveCityId(dynamic cid) {
    final raw = cid?.toString().trim() ?? '';
    if (raw.isEmpty || raw == 'null') return;
    sharedPreferencesManager.putString('cid', raw);
    sharedPreferencesManager.putString('city_id', raw);
  }

  String smsName() {
    return sharedPreferencesManager.getString('smsName') ??
        AppConstants.defaultSMSGateway;
  }

  Future<Response> verifyPhoneWithFirebase(dynamic param) async {
    return await apiService.postPublic(AppConstants.verifyPhoneFirebase, param);
  }

  Future<Response> verifyPhone(dynamic param) async {
    return await apiService.postPublic(AppConstants.verifyPhone, param);
  }

  Future<Response> verifyOTP(dynamic param) async {
    return await apiService.postPublic(AppConstants.verifyOTP, param);
  }

  Future<Response> loginWithPhoneToken(dynamic param) async {
    return await apiService.postPublic(
        AppConstants.loginWithMobileToken, param);
  }

  Future<Response> updateProfile(var body, var token) async {
    var response =
        await apiService.postPrivate(AppConstants.profileUpdate, body, token);
    unawaited(_registerDevice(token.toString()));
    return response;
  }

  /// Tells the server which phone this account is on now.
  Future<void> _registerDevice(String login) async {
    final token = getFcmToken();
    if (token.isEmpty || token == 'NA') return;
    await apiService.postPrivate(
        AppConstants.registerDevice,
        {
          'fcm_token': token,
          'device_id': sharedPreferencesManager.deviceId(),
          'platform': kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase()
        },
        login);
  }

  String getFcmToken() {
    return sharedPreferencesManager.getString('fcm_token') ?? 'NA';
  }

  Future<Response> loginWithPhonePasswordPost(dynamic param) async {
    return await apiService.postPublic(
        AppConstants.loginWithPhonePassword, param);
  }

  void saveLanguage(String code) {
    sharedPreferencesManager.putString('language', code);
  }

  /// Only the email / phone is remembered, never the password.
  void saveLoginName(String value) {
    sharedPreferencesManager.putString('saved_email', value);
    sharedPreferencesManager.putBool('remember_login', true);
  }

  String getSavedEmail() {
    return sharedPreferencesManager.getString('saved_email') ?? '';
  }

  bool rememberLogin() {
    return sharedPreferencesManager.getBool('remember_login');
  }

  bool haveLoggedIn() {
    final token = sharedPreferencesManager.getString('token') ?? '';
    final uid = sharedPreferencesManager.getString('uid') ?? '';
    return token.isNotEmpty && uid.isNotEmpty;
  }
}
