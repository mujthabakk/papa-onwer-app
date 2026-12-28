import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/partner_plan_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/services/payment_socket_service.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

/// One place that ends a login: logout, account deletion and expired tokens.
class SessionManager {
  SessionManager._();

  static bool _expiring = false;
  static bool get isExpiring => _expiring;

  /// Everything that belongs to the account. Language, country and app
  /// settings stay on the device.
  static const userKeys = [
    'token',
    'uid',
    'id',
    'type',
    'is_product_user',
    'first_name',
    'last_name',
    'name',
    'email',
    'phone',
    'cover',
    'background',
    'rating',
    'totalRating',
    'cancellation_history',
    'cid',
    'city_id',
    'catID',
    'lat',
    'lng',
    'premium',
    'is_premium',
    'tax_available',
    'tax_type',
    'saved_password',
  ];

  static Future<void> clear(SharedPreferencesManager prefs) async {
    if (Get.isRegistered<PaymentSocketService>()) {
      unawaited(Get.find<PaymentSocketService>().disconnect());
    }
    for (final key in userKeys) {
      await prefs.clearKey(key);
    }
    PartnerPlanModel.clear(prefs);
    await GetStorage().remove('premium');
  }

  /// Clears the account and opens login with no way back.
  static Future<void> signOut(SharedPreferencesManager prefs) async {
    await clear(prefs);
    Get.offAllNamed(AppRouter.getInitialRoute());
  }

  /// Called when the server answers 401. Ignored unless [sentToken] is the
  /// token of the current login, so late answers cannot end a new session.
  static void expire(SharedPreferencesManager prefs, String sentToken) {
    if (_expiring || sentToken.isEmpty) return;
    if (prefs.getString('token') != sentToken) return;
    _expiring = true;
    // Next event: lets the caller close its own loader first.
    Future(() async {
      try {
        await signOut(prefs);
        showToast('Session expired!'.tr);
      } finally {
        _expiring = false;
      }
    });
  }
}
