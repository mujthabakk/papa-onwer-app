import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/add_profile_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/service_categories_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/add_services_controller.dart';

class ServicesCategoriesController extends GetxController
    implements GetxService {
  final ServicesCategorisParser parser;

  String title = 'Select Service'.tr;

  bool userType = true;

  List<AddProfileModel> _serviceList = <AddProfileModel>[];
  List<AddProfileModel> get serviceList => _serviceList;

  String selectedService = '';
  String selectedServiceName = '';

  bool apiCalled = false;

  ServicesCategoriesController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    userType = parser.getType();
    getSelectedCategories();
    // selectedService = Get.arguments[0].toString();
  }

  Future<void> getSelectedCategories() async {
    try {
      if (userType == true) {
        debugPrint('For Salon');
        var response = await parser.selectCategories(
            {"id": parser.sharedPreferencesManager.getString('uid')});
        apiCalled = true;
        if (response.isSuccess) {
          Map<String, dynamic> myMap = response.jsonMap;
          var body = myMap['data'];
          _serviceList = [];
          ApiService.asMapList(body).forEach((data) {
            AddProfileModel services = AddProfileModel.fromJson(data);
            _serviceList.add(services);
          });
          debugPrint(serviceList.length.toString());
        } else {
          ApiChecker.checkApi(response);
        }
        update();
      } else {
        debugPrint('For Individual');
        var response = await parser.individualCategories(
            {"id": parser.sharedPreferencesManager.getString('uid')});
        apiCalled = true;
        if (response.isSuccess) {
          Map<String, dynamic> myMap = response.jsonMap;
          var body = myMap['data'];
          _serviceList = [];
          ApiService.asMapList(body).forEach((data) {
            AddProfileModel services = AddProfileModel.fromJson(data);
            _serviceList.add(services);
          });
          debugPrint(serviceList.length.toString());
        } else {
          ApiChecker.checkApi(response);
        }
        update();
      }
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }

  void saveServices(String id) {
    debugPrint('Selected Service Id $id');
    selectedService = id;
    var name =
        _serviceList.firstWhere((element) => element.id.toString() == id).name;
    selectedServiceName = name as String;
    debugPrint('Services Selected');
    update();
  }

  Future<void> onSave() async {
    debugPrint('Selected Service Id $selectedService');
    debugPrint('Selected Service Name $selectedServiceName');
    Get.find<AddServicesController>()
        .onSaveCategory(selectedService, selectedServiceName);
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }

  void onBack() {
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }
}
