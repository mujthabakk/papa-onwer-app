import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/add_profile_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/individual_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/individual_categories_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/profile_individual_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/util/theme.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class IndividualprofileCategoriesController extends GetxController
    implements GetxService {
  final IndividualProfileCategoriesParser parser;

  bool apiCalled = false;

  List<AddProfileModel> _categories = <AddProfileModel>[];
  List<AddProfileModel> get categories => _categories;

  List<int> selectedCategories = [];

  bool type = true;

  IndividualprofileCategoriesController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    selectCategories();
    final args = Get.arguments;
    if (args is List && args.isNotEmpty && args[0] != null) {
      selectedCategories = _parseIds(args[0]);
      debugPrint(selectedCategories.toString());
    }
  }

  List<int> _parseIds(dynamic raw) {
    if (raw is List) {
      return raw
          .map((e) => int.tryParse(e.toString().trim()) ?? 0)
          .where((e) => e > 0)
          .toList();
    }
    final text = raw
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '')
        .replaceAll('"', '')
        .trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return [];
    return text
        .split(',')
        .map((e) => int.tryParse(e.trim()) ?? 0)
        .where((e) => e > 0)
        .toList();
  }

  Future<void> selectCategories() async {
    try {
      var response = await parser.selectCategories();
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var cates = myMap['data'];
        _categories = [];
        ApiService.asMapList(cates).forEach((data) {
          AddProfileModel datas = AddProfileModel.fromJson(data);
          var index = selectedCategories.indexOf(datas.id as int);
          if (index >= 0) {
            datas.isChecked = true;
          } else {
            datas.isChecked = false;
          }
          _categories.add(datas);
        });
        debugPrint(categories.length.toString());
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
    var itemIndex = _categories.indexWhere((element) => element.id == id);
    _categories[itemIndex].isChecked = status;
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
          ),
        ],
      ),
      barrierDismissible: false,
    );
    var response = await parser.updateCate(selectedCategories);
    debugPrint(selectedCategories.toString());
    Get.back();
    debugPrint(response.bodyString);
    if (response.isSuccess) {
      final profile = Get.find<IndividualProfileController>();
      final named = _categories
          .where((c) =>
              c.isChecked == true &&
              c.id != null &&
              selectedCategories.contains(c.id))
          .map((c) => WebCatesData(id: c.id, name: c.name))
          .toList();
      // Show selected category names on the edit form immediately.
      profile.applySelectedCategories(selectedCategories, named: named);
      if (response.body is Map && response.jsonMap['data'] is Map) {
        final data = Map<String, dynamic>.from(response.jsonMap['data']);
        final rowUid = data['uid']?.toString();
        final myUid = parser.uid;
        // Only apply server row when it belongs to this partner.
        if (rowUid == null || rowUid.isEmpty || rowUid == myUid) {
          if (data['id'] != null) {
            parser.sharedPreferencesManager
                .putString('id', data['id'].toString());
          }
        }
      }
      await profile.getCateById();
      // Keep names if API returns empty web_cates_data.
      if (named.isNotEmpty) {
        profile.applySelectedCategories(selectedCategories, named: named);
      } else if (profile.selectedCategoryCount == 0 &&
          selectedCategories.isNotEmpty) {
        profile.applySelectedCategories(selectedCategories);
        await profile.resolveCategoryNames();
      }
      successToast('Categories Updated');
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
