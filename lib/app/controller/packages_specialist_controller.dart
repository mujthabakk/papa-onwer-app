import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/salon_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/packages_specialist_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/add_packages_controller.dart';

class PackagesSpecialistController extends GetxController
    implements GetxService {
  final PackagesSpecialistParser parser;

  String title = 'Specialist'.tr;
  List<SalonModel> _salonList = <SalonModel>[];
  List<SalonModel> get salonList => _salonList;

  bool apiCalled = false;

  List<int> selectedSpecialist = [];
  List<String> selectedSpecialistName = [];

  PackagesSpecialistController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getBySalonId();
    if (Get.arguments[0] != null && Get.arguments[0] != '') {
      var ids = Get.arguments[0].toString(); // 1,2,3,4;
      ids.split(',').forEach((element) {
        final specialistId = int.tryParse(element.trim());
        if (specialistId != null) selectedSpecialist.add(specialistId);
      });
    }
    if (Get.arguments[1] != null && Get.arguments[1] != '') {
      selectedSpecialistName = Get.arguments[1];
    }
  }

  Future<void> getBySalonId() async {
    try {
      var response = await parser.getBySalonId({
        "id": parser.sharedPreferencesManager.getString('uid'),
      });
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var body = myMap['data'];
        _salonList = [];
        ApiService.asMapList(body).forEach((element) {
          SalonModel salon = SalonModel.fromJson(element);
          // Only add salons with status != 0
          if (salon.status != 0) {
            var index = selectedSpecialist.indexOf(salon.id as int);
            salon.isChecked = index >= 0;
            _salonList.add(salon);
          }
        });
        debugPrint(response.bodyString.toString());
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

  void updateStatus(bool status, int id) {
    debugPrint(status.toString());
    debugPrint(id.toString());
    var itemIndex = _salonList.indexWhere((element) => element.id == id);
    _salonList[itemIndex].isChecked = status;
    if (status == false) {
      // remove
      selectedSpecialist.remove(id);
      selectedSpecialistName.remove(
          '${_salonList[itemIndex].firstName} ${_salonList[itemIndex].lastName}');
    } else {
      selectedSpecialist.add(id);
      selectedSpecialistName.add(
          '${_salonList[itemIndex].firstName} ${_salonList[itemIndex].lastName}');
      // add
    }
    debugPrint(selectedSpecialist.toString());
    update();
  }

  Future<void> onAdd() async {
    Get.find<AddPackagesController>().onSaveSpecialistCate(
        selectedSpecialist.join(','), selectedSpecialistName);
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }

  void onBack() {
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }
}
