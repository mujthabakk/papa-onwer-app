import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/services_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/services_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/add_services_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class ServicesController extends GetxController implements GetxService {
  final ServicesParser parser;

  String title = 'Services';
  List<ServicesModel> _servicesList = <ServicesModel>[];
  List<ServicesModel> get servicesList => _servicesList;

  String currencySide = AppConstants.defaultCurrencySide;
  String currencySymbol = AppConstants.defaultCurrencySymbol;

  bool apiCalled = false;

  ServicesController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getServices();
    currencySide = parser.getCurrencySide();
    currencySymbol = parser.getCurrencySymbol();
  }

  Future<void> getServices() async {
    try {
      //  print(parser.sharedPreferencesManager.getString('uid'));
      var response = await parser
          .getServices({"id": parser.sharedPreferencesManager.getString('uid')});
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var body = myMap['data'];
        _servicesList = [];
        ApiService.asMapList(body).forEach((element) {
          ServicesModel service = ServicesModel.fromJson(element);
          _servicesList.add(service);
        });

        _servicesList = _servicesList.reversed.toList();
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }

  Future<void> updateStatus(int id, int status) async {
    var body = {"status": status == 1 ? 0 : 1, "id": id};
    var response = await parser.onUpdateServices(body);
    if (response.isSuccess) {
      debugPrint(response.bodyString);
      successToast('Updated');
      getServices();
    } else {
      ApiChecker.checkApi(response);
    }
  }

  // void onAddNew(int id) {
  //   print(id);
  //   Get.delete<AddServicesController>(force: true);
  //   Get.toNamed(AppRouter.getAddServicesRoute(), arguments: ['new', id]);
  // }

  void onAddNew() {
    Get.delete<AddServicesController>(force: true);
    Get.toNamed(AppRouter.getAddServicesRoute(), arguments: ['new']);
  }

  void onEdit(int id, int catId) {
    debugPrint(id.toString());
    Get.delete<AddServicesController>(force: true);
    Get.toNamed(AppRouter.getAddServicesRoute(),
        arguments: ['edit', id, catId]);
  }

  void onDestroy(int id) async {
    var param = {"id": id};
    debugPrint('id ---> $id');
    var response = await parser.servicesDestroy(param);
    if (response.isSuccess) {
      getServices();
      showToast('item remove successfully');
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }
}
