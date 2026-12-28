import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/packages_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/packages_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/add_packages_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class PackagesController extends GetxController implements GetxService {
  final PackagesParser parser;

  String title = 'Packages'.tr;
  List<PackagesModel> _packagesList = <PackagesModel>[];
  List<PackagesModel> get packagesList => _packagesList;

  bool apiCalled = false;

  bool onEye = false;

  bool userType = true;

  PackagesController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    userType = parser.getType();
    getByPackagesId();
  }

  Future<void> getByPackagesId() async {
    try {
      var response = await parser.getPackagesById(
          {"id": parser.sharedPreferencesManager.getString('uid')});
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var body = myMap['data'];
        _packagesList = [];
        ApiService.asMapList(body).forEach((element) {
          PackagesModel packages = PackagesModel.fromJson(element);
          _packagesList.add(packages);
          debugPrint(response.bodyString.toString());
        });

        // Reverse the list to show newest/latest items first
        _packagesList = _packagesList.reversed.toList();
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

  void onDestroy(int id) async {
    var param = {"id": id};
    debugPrint('id ---> $id');
    var response = await parser.packagesDestroy(param);
    if (response.isSuccess) {
      getByPackagesId();
      showToast('item remove successfully');
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> updateStatus(int id, int status) async {
    var body = {"status": status == 1 ? 0 : 1, "id": id};
    var response = await parser.onUpdatePackages(body);
    if (response.isSuccess) {
      debugPrint(response.bodyString);
      successToast('Updated');
      getByPackagesId();
    } else {
      ApiChecker.checkApi(response);
    }
  }

  void onAddPackages() {
    Get.delete<AddPackagesController>(force: true);
    Get.toNamed(AppRouter.getAddPackagesRoute(), arguments: ['new']);
  }

  void onEdit(int id) {
    Get.delete<AddPackagesController>(force: true);
    Get.toNamed(AppRouter.getAddPackagesRoute(), arguments: ['edit', id]);
  }
}
