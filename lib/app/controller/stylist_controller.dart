/*Papabear*/
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/salon_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/stylist_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/add_stylist_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class StylistController extends GetxController implements GetxService {
  final StylistParser parser;

  String title = 'Services'.tr;
  List<SalonModel> _salonList = <SalonModel>[];
  List<SalonModel> get salonList => _salonList;

  bool apiCalled = false;

  bool onEye = false;

  StylistController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getBySalonId();
  }

  void clickOnEye(bool status) {
    onEye = status;
    update();
  }

  Future<void> getBySalonId() async {
    try {
      var response = await parser
          .getBySalonId({"id": parser.sharedPreferencesManager.getString('uid')});
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var body = myMap['data'];
        _salonList = [];
        ApiService.asMapList(body).forEach((element) {
          SalonModel salon = SalonModel.fromJson(element);
          _salonList.add(salon);
          debugPrint(response.bodyString.toString());
        });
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

  void onAddStylist() {
    Get.delete<AddStylistController>(force: true);
    Get.toNamed(AppRouter.getAddStylistRoute(), arguments: ['new']);
  }

  void onEdit(int id) {
    Get.delete<AddStylistController>(force: true);
    Get.toNamed(AppRouter.getAddStylistRoute(), arguments: ['edit', id]);
  }

  void onDestroy(int id) async {
    var param = {"id": id};
    debugPrint('id ---> $id');
    var response = await parser.salonDestroy(param);
    if (response.isSuccess) {
      getBySalonId();
      showToast('item remove successfully');
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> updateStatus(int id, int status) async {
    var body = {"status": status == 1 ? 0 : 1, "id": id};
    var response = await parser.onUpdateService(body);
    if (response.isSuccess) {
      debugPrint(response.bodyString);
      successToast('Updated');
      getBySalonId();
    } else {
      ApiChecker.checkApi(response);
    }
  }
}
