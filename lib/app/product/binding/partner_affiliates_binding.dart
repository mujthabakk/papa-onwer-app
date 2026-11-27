import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/product/controller/partner_affiliates_controller.dart';

class PartnerAffiliatesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PartnerAffiliatesController(parser: Get.find()));
  }
}
