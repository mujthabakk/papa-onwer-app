import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/partner_plan_model.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';
import 'package:ultimate_salon_owner_flutter/app/product/util/product_user.dart';

class ProfileParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  ProfileParser(
      {required this.sharedPreferencesManager, required this.apiService});

  bool getType() {
    return sharedPreferencesManager.getString('type') == 'salon' ? true : false;
  }

  bool isProductUser() => ProductUser.isProduct(sharedPreferencesManager);

  Future<Response> logout() async {
    return await apiService.logout(
        AppConstants.logout, sharedPreferencesManager.getString('token') ?? '');
  }

  String get token => sharedPreferencesManager.getString('token') ?? '';

  bool getPremium() {
    return PartnerPlanModel.load(sharedPreferencesManager).canAccessProMenus;
  }

  bool getProMenusUnlocked() {
    return PartnerPlanModel.load(sharedPreferencesManager).proMenusUnlocked;
  }

  bool getShowProBadge() {
    return PartnerPlanModel.load(sharedPreferencesManager).showProBadge;
  }

  Future<Response> getProfileById() async {
    return apiService.postPrivate(
      AppConstants.profileGetById,
      {'id': int.tryParse(getUID()) ?? getUID()},
      token,
    );
  }

  Future<Response> getOwnerInfo() async {
    return apiService.postPrivate(
      AppConstants.profileGetOwnerInfo,
      {'id': int.tryParse(getUID()) ?? getUID()},
      token,
    );
  }

  /// PDF: POST partner/upgrade/getMyStatus — unlock flags for PRO menus.
  Future<Response> getMyUpgradeStatus() async {
    final uid = int.tryParse(getUID()) ?? getUID();
    return apiService.postPrivate(
      AppConstants.partnerUpgradeGetMyStatus,
      {'uid': uid, 'id': uid},
      token,
    );
  }

  Future<Response> getMyReviews() async {
    var response = await apiService.postPublic(AppConstants.getMyReviews,
        {"id": sharedPreferencesManager.getString('uid')});
    return response;
  }

  Future<Response> onDelete() async {
    var response = await apiService.postPublic(AppConstants.getDelete,
        {"uid": sharedPreferencesManager.getString('uid')});
    return response;
  }

  void clearAccount() {
    sharedPreferencesManager.clearKey('first_name');
    sharedPreferencesManager.clearKey('last_name');
    sharedPreferencesManager.clearKey('token');
    sharedPreferencesManager.clearKey('uid');
    sharedPreferencesManager.clearKey('email');
    sharedPreferencesManager.clearKey('cover');
    sharedPreferencesManager.clearKey('name');
    sharedPreferencesManager.clearKey('cancellation_history');
    sharedPreferencesManager.clearKey('background');
    sharedPreferencesManager.clearKey('rating');
    sharedPreferencesManager.clearKey('totalRating');
    sharedPreferencesManager.clearKey('phone');
    sharedPreferencesManager.clearKey('type');
    sharedPreferencesManager.clearKey('is_product_user');
    PartnerPlanModel.clear(sharedPreferencesManager);
  }

  String getName() {
    return sharedPreferencesManager.getString('name') ?? '';
  }

  String getCover() {
    return sharedPreferencesManager.getString('cover') ?? '';
  }

  String getBackground() {
    return sharedPreferencesManager.getString('background') ?? '';
  }

  double getRating() {
    return sharedPreferencesManager.getDouble('rating') ?? 0;
  }

  String getTotalRating() {
    return sharedPreferencesManager.getString('totalRating') ?? '';
  }

  String getUID() {
    return sharedPreferencesManager.getString('uid') ?? '';
  }
}
