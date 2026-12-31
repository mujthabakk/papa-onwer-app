import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/session.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class ApiChecker {
  static void checkApi(Response response) {
    // The session handler already told the user and opened the login page.
    if (response.statusCode == 401 && SessionManager.isExpiring) return;
    final message = ApiService.errorMessage(response);
    // A bare "Something went wrong" tells the user nothing, so only log it.
    if (message == 'Something went wrong') {
      if (kDebugMode) {
        debugPrint('API error ${response.statusCode}: ${response.body}');
      }
      return;
    }
    showToast(message.tr);
  }

  /// For unexpected data that a screen could not read.
  ///
  /// Background loads only log it: the screen shows whatever it could read,
  /// and a toast on every page tells the user nothing they can act on.
  /// Pass [notify] for something the user just tapped (save, send, delete),
  /// so they know it did not work.
  static void onError(Object error, [StackTrace? stack, bool notify = false]) {
    if (kDebugMode) debugPrint('API data error: $error\n$stack');
    if (notify) showToast('Something went wrong'.tr);
  }
}
