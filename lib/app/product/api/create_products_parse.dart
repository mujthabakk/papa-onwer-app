import 'package:image_picker/image_picker.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class CreateProductsParser {
  final SharedPreferencesManager sharedPreferencesManager;
  final ApiService apiService;

  CreateProductsParser(
      {required this.sharedPreferencesManager, required this.apiService});

  String get token => sharedPreferencesManager.getString('token') ?? '';

  Future<Response> onCreateProducts(dynamic body) async {
    return apiService.postPrivate(AppConstants.createProducts, body, token);
  }

  Future<Response> createMultiple(dynamic body) async {
    return apiService.postPrivate(
        AppConstants.createProductsMany, body, token);
  }

  Future<Response> uploadImage(XFile data) async {
    return apiService
        .uploadFiles(AppConstants.uploadImage, [MultipartBody('image', data)]);
  }

  String getFreelancerId() {
    return sharedPreferencesManager.getString('uid') ?? '';
  }

  Future<Response> getProductById(String id, {int quantity = 1}) async {
    return apiService.postPrivate(
      AppConstants.getProductById,
      {
        "id": id,
        "product_id": id,
        "quantity": quantity < 1 ? 1 : quantity,
      },
      token,
    );
  }

  Future<Response> updateProducts(var body) async {
    return apiService.postPrivate(AppConstants.updateProduct, body, token);
  }

  Future<Response> partnerAffiliates() async {
    final uid = int.tryParse(getFreelancerId()) ?? getFreelancerId();
    return apiService.postPrivate(
      AppConstants.partnerAffiliates,
      {'uid': uid, 'id': uid},
      token,
    );
  }

  Future<Response> getForm() async {
    return apiService.postPrivate(AppConstants.productsGetForm, {}, token);
  }

  Future<Response> getPaymentMethods() async {
    return apiService.postPrivate(
        AppConstants.productsGetPaymentMethods, {}, token);
  }

  Future<Response> getMeasurements() async {
    return apiService.postPrivate(AppConstants.unitsGetAll, {}, token);
  }
}
