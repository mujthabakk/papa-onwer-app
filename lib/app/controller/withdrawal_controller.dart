import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/withdrawal_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/withdrawals_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/services_categories_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/services_names_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/util/currency_helper.dart';
import 'package:ultimate_salon_owner_flutter/app/util/app_loader.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class WithdrawalsController extends GetxController implements GetxService {
  final WithdrawalsParser parser;

  final TextEditingController nameTextEditor = TextEditingController();

  bool isLoading = true;

  TextEditingController textControllerTitle = TextEditingController();
  TextEditingController textControllerLink = TextEditingController();

  bool apiCalled = false;

  // int serviceId = 0;
  String action = 'new';

  num totalAmount = 0.0;
  num codCommission = 0.0;
  num codCommissionPercentage = 0.0;

  List<Withdrawal> _withdrawalRequests = <Withdrawal>[];
  List<Withdrawal> get withdrawalRequests => _withdrawalRequests;

  bool _submitting = false;

  void withdraw(num amount) {
    if (amount > totalAmount) {
      showToast(
          'Insufficient balance. Available: ${CurrencyHelper.format(totalAmount)}');
      return;
    }
    createWithdrawal(amount);
  }

  WithdrawalsController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getWithdrawalHistoryById();

    // if (Get.arguments[0] == 'edit') {
    //   action = 'edit';
    //   // serviceId = Get.arguments[1] as int;
    // } else {
    //   apiCalled = true;
    // }
  }

  /// The balance and the list change only after the server has accepted.
  Future<void> createWithdrawal(num amount) async {
    final uid = int.tryParse(parser.getUID()) ?? 0;
    if (uid <= 0 || amount <= 0) {
      showToast('Please enter withdrawal amount');
      return;
    }
    if (_submitting) return;
    _submitting = true;

    var submitted = false;
    try {
      final response = await AppLoader.run(
        () => parser.postCreateWithdrawals({"uid": uid, "amount": amount}),
      );
      submitted = response.isSuccess;
      if (!submitted) ApiChecker.checkApi(response);
    } catch (e, stack) {
      ApiChecker.onError(e, stack, true);
    } finally {
      _submitting = false;
    }

    if (submitted) {
      successToast('Withdrawal request succesfully submitted !');
      await getWithdrawalHistoryById();
    }
    update();
  }

  Future<void> getWithdrawalHistoryById() async {
    try {
      var response = await parser.getWithdrawalHistory({"uid": parser.getUID()});
      apiCalled = true;
      debugPrint(response.bodyString);

      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        WithdrawalResponse withdrawalResponse =
            WithdrawalResponse.fromJson(myMap);

        _withdrawalRequests.clear();
        _withdrawalRequests.addAll(withdrawalResponse.withdrawals);

        totalAmount = withdrawalResponse.totalAmount;
        codCommission = withdrawalResponse.codCommission;
        codCommissionPercentage = withdrawalResponse.codCommissionPercentage;

        // Debug the values
        debugPrint('API totalAmount: $totalAmount');
        debugPrint('API CODCommission: $codCommission');
        debugPrint('API CODCommissionPercentage: $codCommissionPercentage');
        debugPrint('Total Wallet Balance: ${totalAmount + codCommission}');
        debugPrint('Available for Withdrawal: $totalAmount');

        isLoading = false;
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      isLoading = false;
      update();
    }
  }

  Future<void> getWithdrawalHistoryByIdDate(
      String startDate, String endDate) async {
    try {
      var response = await parser.getWithdrawalHistoryDate(
          {"uid": parser.getUID(), "start_date": startDate, "end_date": endDate});
      apiCalled = true;

      debugPrint(response.bodyString);

      if (response.isSuccess) {
        // Directly use the response body as it is already a Map<String, dynamic>
        Map<String, dynamic> myMap = response.jsonMap;

        WithdrawalResponse withdrawalResponse =
            WithdrawalResponse.fromJson(myMap);

        _withdrawalRequests.clear();

        _withdrawalRequests.addAll(withdrawalResponse.withdrawals);

        //totalAmount = withdrawalResponse.totalAmount;
        // codCommission = withdrawalResponse.codCommission;

        // Map each item in the list to a Withdrawal object and add to the list
        // body.forEach((data) {
        //   _withdrawalRequests.add(Withdrawal.fromJson(data));
        // });

        // Update the loading status
        isLoading = false;
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      isLoading = false;
      update();
    }
  }

  void onBack() {
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }

  void onServiceCategories() {
    Get.delete<ServicesCategoriesController>(force: true);
    Get.toNamed(AppRouter.getServicesCategoriesRoute());
    update();
  }

  void onServiceNames(String catId) {
    Get.delete<ServicesNamesController>(force: true);
    Get.toNamed(AppRouter.getServicesNamesRoute(), arguments: catId);
    update();
  }
}
