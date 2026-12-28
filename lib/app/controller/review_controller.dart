import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/owner_reviews_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/review_parse.dart';

class ReviewController extends GetxController implements GetxService {
  final ReviewParser parser;

  bool apiCalled = false;
  List<OwnerReviewsModel> _ownerReviewsList = <OwnerReviewsModel>[];
  List<OwnerReviewsModel> get ownerReviewsList => _ownerReviewsList;
  ReviewController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getMyReviews();
  }

  Future<void> getMyReviews() async {
    try {
      var response = await parser.getMyReviews();
      apiCalled = true;
      _ownerReviewsList = [];
      update();
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var body = myMap['data'];

        ApiService.asMapList(body).forEach((data) {
          OwnerReviewsModel reviews = OwnerReviewsModel.fromJson(data);
          _ownerReviewsList.add(reviews);
        });
        // Sort by createdAtRaw in descending order (most recent first)
        _ownerReviewsList.sort((a, b) {
          if (a.createdAtRaw == null && b.createdAtRaw == null) return 0;
          if (a.createdAtRaw == null) return 1;
          if (b.createdAtRaw == null) return -1;
          return b.createdAtRaw!.compareTo(a.createdAtRaw!);
        });
        update();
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
}
