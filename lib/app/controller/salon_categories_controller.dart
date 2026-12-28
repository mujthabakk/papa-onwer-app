import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/add_profile_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/salon_categories_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/profile_business_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/util/theme.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class SalonCategoriesController extends GetxController implements GetxService {
  final SalonCategoriesParser parser;

  SalonCategoriesController({required this.parser});

  bool apiCalled = false;

  List<AddProfileModel> _selectEditProfileList = <AddProfileModel>[];
  List<AddProfileModel> get selectEditProfileList => _selectEditProfileList;

  List<int> selectedCategories = [];
  @override
  void onInit() {
    super.onInit();
    selectCategories();
    if (Get.arguments[0] != null) {
      selectedCategories = [];
      var ids = Get.arguments[0].toString().split(',');
      selectedCategories = ids
          .map((data) => int.tryParse(data.toString().trim()))
          .whereType<int>()
          .toList();
      debugPrint(selectedCategories.toString());
    }
  }

  Future<void> selectCategories() async {
    try {
      var response = await parser.selectCategories();
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var cates = myMap['data'];
        _selectEditProfileList = [];
        ApiService.asMapList(cates).forEach((data) {
          AddProfileModel datas = AddProfileModel.fromJson(data);
          var index = selectedCategories.indexOf(datas.id as int);
          if (index >= 0) {
            datas.isChecked = true;
          } else {
            datas.isChecked = false;
          }
          _selectEditProfileList.add(datas);
        });
        debugPrint(selectEditProfileList.length.toString());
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

  // void updateStatus(bool status, int id) {
  //   debugPrint(status.toString());
  //   debugPrint(id.toString());
  //   var itemIndex =
  //       _selectEditProfileList.indexWhere((element) => element.id == id);
  //   _selectEditProfileList[itemIndex].isChecked = status;
  //   if (status == false) {
  //     // remove
  //     selectedCategories.remove(id);
  //   } else {
  //     selectedCategories.add(id);
  //     // add
  //   }
  //   debugPrint(selectedCategories.toString());
  //   update();
  // }

  // void updateStatus(bool status, int id) {
  //   debugPrint(status.toString());
  //   debugPrint(id.toString());

  //   // If a checkbox is checked, uncheck all others
  //   if (status) {
  //     for (var item in _selectEditProfileList) {
  //       item.isChecked = false;
  //     }
  //   }

  //   var itemIndex =
  //       _selectEditProfileList.indexWhere((element) => element.id == id);
  //   _selectEditProfileList[itemIndex].isChecked = status;

  //   // Update the selectedCategories list
  //   selectedCategories.clear();
  //   if (status) {
  //     selectedCategories.add(id);
  //   }

  //   debugPrint(selectedCategories.toString());
  //   update();
  // }

  void updateStatus(bool status, int id) {
    debugPrint(status.toString());
    debugPrint(id.toString());
    var itemIndex =
        _selectEditProfileList.indexWhere((element) => element.id == id);
    _selectEditProfileList[itemIndex].isChecked = status;
    if (status == false) {
      // remove
      selectedCategories.remove(id);
    } else {
      selectedCategories.add(id);
      // add
    }
    debugPrint(selectedCategories.toString());
    update();
  }

  Future<void> updateCate() async {
    if (selectedCategories.isEmpty) {
      showToast('Please select one of the categories');
      return;
    }
    Get.dialog(
      SimpleDialog(
        children: [
          Row(
            children: [
              const SizedBox(
                width: 30,
              ),
              const CircularProgressIndicator(
                color: ThemeProvider.appColor,
              ),
              const SizedBox(
                width: 30,
              ),
              SizedBox(
                  child: Text(
                "Please wait".tr,
                style: const TextStyle(fontFamily: 'bold'),
              )),
            ],
          )
        ],
      ),
      barrierDismissible: false,
    );
    var response = await parser.updateCate(selectedCategories);
    debugPrint(selectedCategories.toString());
    Get.back();
    debugPrint(response.bodyString);
    if (response.isSuccess) {
      successToast('Categories Updated');
      Get.find<ProfileCategoriesController>().getCateById();
      onBack();
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  void onBack() {
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }
}
