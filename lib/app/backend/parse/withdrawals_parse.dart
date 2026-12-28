import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class WithdrawalsParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  WithdrawalsParser(
      {required this.sharedPreferencesManager, required this.apiService});

  Future<Response> getWithdrawalHistoryDate(var body) async {
    var response = await apiService.postPrivate(
        AppConstants.withdrawalsHistoryDate,
        body,
        sharedPreferencesManager.getString('token') ?? '');
    return response;
  }

  Future<Response> getWithdrawalHistory(var body) async {
    var response = await apiService.postPrivate(AppConstants.withdrawalsHistory,
        body, sharedPreferencesManager.getString('token') ?? '');
    return response;
  }

  Future<Response> postCreateWithdrawals(var body) async {
    var response = await apiService.postPrivate(AppConstants.withdrawalsCreate,
        body, sharedPreferencesManager.getString('token') ?? '');
    return response;
  }

  String getUID() {
    return sharedPreferencesManager.getString('uid') ?? '0';
  }
}
