import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/app_pages_parse.dart';

class AppPagesController extends GetxController implements GetxService {
  final AppPagesParser parser;
  String title = '';
  String pageId = '';
  String content = '';
  bool apiCalled = false;

  AppPagesController({required this.parser});

  @override
  void onInit() async {
    super.onInit();
    var name = Get.arguments[0];
    var dbPageId = Get.arguments[1];
    title = name;
    pageId = dbPageId;
    update();
    getContent();
  }

  Future<void> getContent() async {
    try {
      Response response = await parser.getContentById(pageId);
      apiCalled = true;
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        dynamic body = myMap["data"];
        if (body['content'] != '' && body['content'] != null) {
          content = body['content'];
        }
        update();
      } else {
        ApiChecker.checkApi(response);
        update();
      }
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }
}
