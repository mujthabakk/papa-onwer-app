import 'dart:async';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/locale_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/language_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/settings_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/support_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/splash_parse.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class SplashController extends GetxController implements GetxService {
  final SplashParser parser;

  late LanguageModel _defaultLanguage;
  LanguageModel get defaultLanguage => _defaultLanguage;
  late SettingsModel _settingsModel;
  SettingsModel get settinsModel => _settingsModel;

  late SupportModel _supportModel;
  SupportModel get supportModel => _supportModel;
  SplashController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    _initFirebaseMessaging();
  }

  Future<void> _initFirebaseMessaging() async {
    try {
      for (var i = 0; i < 25 && Firebase.apps.isEmpty; i++) {
        await Future.delayed(const Duration(milliseconds: 80));
      }
      if (Firebase.apps.isEmpty) {
        debugPrint('FCM skipped — Firebase not ready yet');
        return;
      }

      final messaging = FirebaseMessaging.instance;
      messaging.onTokenRefresh.listen(
        parser.saveDeviceToken,
        onError: (Object e) => debugPrint('FCM token refresh failed: $e'),
      );

      // iOS requires notification permission before APNS token is issued.
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM permission: ${settings.authorizationStatus}');

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        String? apnsToken;
        for (var attempt = 0; attempt < 8; attempt++) {
          apnsToken = await messaging.getAPNSToken();
          if (apnsToken != null && apnsToken.isNotEmpty) {
            break;
          }
          await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
        }

        if (apnsToken == null || apnsToken.isEmpty) {
          debugPrint(
              'APNS token not ready yet — skipping FCM getToken for now');
          // Retry later without blocking splash/login.
          Future.delayed(const Duration(seconds: 5), () async {
            try {
              final laterApns = await messaging.getAPNSToken();
              if (laterApns == null || laterApns.isEmpty) return;
              final token = await messaging.getToken();
              if (token != null && token.isNotEmpty) {
                parser.saveDeviceToken(token);
                debugPrint('FCM token saved after delayed APNS');
              }
            } catch (e) {
              debugPrint('Delayed FCM token fetch failed: $e');
            }
          });
          return;
        }
        debugPrint('APNS token ready');
      }

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        debugPrint('FCM token ready');
        parser.saveDeviceToken(token);
      }
    } catch (e) {
      // Never crash app startup because of push token.
      debugPrint('Firebase messaging init failed: $e');
    }
  }

  Future<bool> initSharedData() {
    return parser.initAppSettings();
  }

  /// Never throws: the splash screen must always be able to route on.
  Future<bool> getConfigData() async {
    try {
      return await _loadConfig();
    } catch (e, stack) {
      if (kDebugMode) debugPrint('App settings could not be read: $e\n$stack');
      return false;
    }
  }

  Future<bool> _loadConfig() async {
    final lang = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>().languageCode
        : parser.getLanguagesCode();
    Response response = await parser.getAppSettings(lang: lang);
    bool isSuccess = false;
    if (response.isSuccess) {
      Map<String, dynamic> myMap = response.jsonMap;
      if (myMap['data'] is Map) {
        dynamic body = myMap["data"];
        // Settings alone are enough — support may be missing from API.
        if (body['settings'] is Map) {
          SettingsModel appSettingsInfo =
              SettingsModel.fromJson(body['settings']);

          _settingsModel = appSettingsInfo;

          SupportModel supportModelInfo = body['support'] is Map
              ? SupportModel.fromJson(body['support'])
              : SupportModel(id: 0, firstName: 'Support', lastName: '');
          _supportModel = supportModelInfo;
          parser.saveBasicInfo(
              appSettingsInfo.currencyCode,
              appSettingsInfo.currencySide,
              appSettingsInfo.currencySymbol,
              appSettingsInfo.smsName,
              appSettingsInfo.userVerifyWith,
              appSettingsInfo.freelancerLogin,
              appSettingsInfo.email,
              appSettingsInfo.name,
              // appSettingsInfo.deliveryType,
              1,
              appSettingsInfo.deliveryCharge,
              appSettingsInfo.tax,
              appSettingsInfo.logo,
              '${supportModelInfo.firstName ?? ''} ${supportModelInfo.lastName ?? ''}'
                  .trim(),
              supportModelInfo.id,
              appSettingsInfo.mobile.toString(),
              appSettingsInfo.allowDistance,
              appSettingsInfo.commissionPercentage);
          if (Get.isRegistered<LocaleController>()) {
            Get.find<LocaleController>().applyCurrencyFromApi(myMap);
          }
          isSuccess = true;
        } else {
          isSuccess = false;
        }
      }
    } else {
        ApiChecker.checkApi(response);
      isSuccess = false;
    }
    update();
    return isSuccess;
  }

  String getLanguageCode() {
    return parser.getLanguagesCode();
  }
}
