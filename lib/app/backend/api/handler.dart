import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/session.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class ApiChecker {
  static void checkApi(Response response) {
    // The session handler already told the user and opened the login page.
    if (response.statusCode == 401 && SessionManager.isExpiring) return;
    showToast(ApiService.errorMessage(response).tr);
  }

  /// For unexpected data that a screen could not read.
  static void onError(Object error, [StackTrace? stack]) {
    if (kDebugMode) debugPrint('API data error: $error\n$stack');
    showToast('Something went wrong'.tr);
  }
}
