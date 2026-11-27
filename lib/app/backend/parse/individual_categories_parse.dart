import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/profile_individual_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class IndividualProfileCategoriesParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  IndividualProfileCategoriesParser(
      {required this.sharedPreferencesManager, required this.apiService});

  String get token => sharedPreferencesManager.getString('token') ?? '';
  String get uid => sharedPreferencesManager.getString('uid') ?? '';

  Future<Response> selectCategories() async {
    return apiService.getPrivate(AppConstants.categories, token);
  }

  bool getType() {
    return sharedPreferencesManager.getString('type') == 'salon' ? true : false;
  }

  /// Resolve the real individual row id for this logged-in partner.
  /// Never fall back to a stale prefs id from another account.
  Future<String?> resolveProfileId() async {
    if (Get.isRegistered<IndividualProfileController>()) {
      final liveId =
          Get.find<IndividualProfileController>().individualInfo.id?.toString();
      if (liveId != null && liveId.isNotEmpty && liveId != '0') {
        return liveId;
      }
    }

    final saved = sharedPreferencesManager.getString('id')?.trim() ?? '';
    // Probe getById so we don't update the wrong individual row.
    final probe = await apiService.postPrivate(
      AppConstants.getIndividualProfileById,
      {'id': uid, 'uid': uid},
      token,
    );
    if (probe.statusCode == 200 &&
        probe.body is Map &&
        probe.body['data'] is Map) {
      final data = Map<String, dynamic>.from(probe.body['data']);
      final id = data['id']?.toString();
      final rowUid = data['uid']?.toString();
      if (id != null &&
          id.isNotEmpty &&
          (rowUid == null || rowUid == uid || rowUid.isEmpty)) {
        sharedPreferencesManager.putString('id', id);
        return id;
      }
    }

    if (saved.isNotEmpty && saved != 'null' && saved != '0') {
      // Only reuse saved id if getById failed (offline) — still send uid.
      return saved;
    }
    return null;
  }

  Future<Response> updateCate(List<int> cateIds) async {
    final profileId = await resolveProfileId();
    final body = <String, dynamic>{
      'uid': uid,
      'categories': cateIds,
      if (profileId != null) 'id': profileId,
    };
    return apiService.postPrivate(AppConstants.updateIndividual, body, token);
  }
}
