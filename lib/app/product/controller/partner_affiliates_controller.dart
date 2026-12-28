import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/product/api/create_products_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/util/currency_helper.dart';

class PartnerAffiliateRow {
  final String name;
  final String mobile;
  final String product;
  final String couponCode;
  final int ordersCount;
  final num commission;

  PartnerAffiliateRow({
    required this.name,
    required this.mobile,
    required this.product,
    required this.couponCode,
    required this.ordersCount,
    required this.commission,
  });

  factory PartnerAffiliateRow.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : json['userInfo'] is Map
            ? Map<String, dynamic>.from(json['userInfo'])
            : <String, dynamic>{};
    final product = json['product'] is Map
        ? Map<String, dynamic>.from(json['product'])
        : <String, dynamic>{};
    final first = (json['name'] ??
            user['name'] ??
            '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}')
        .toString()
        .trim();
    return PartnerAffiliateRow(
      name: first.isEmpty ? 'Affiliate' : first,
      mobile: (json['mobile'] ?? user['mobile'] ?? user['phone'] ?? '')
          .toString(),
      product: (json['product_name'] ?? product['name'] ?? json['product'] ?? '')
          .toString(),
      couponCode: (json['coupon_code'] ?? json['code'] ?? '').toString(),
      ordersCount: int.tryParse(
              '${json['orders_count'] ?? json['orders'] ?? 0}') ??
          0,
      commission: num.tryParse(
              '${json['total_commission'] ?? json['commission'] ?? 0}') ??
          0,
    );
  }
}

class PartnerAffiliatesController extends GetxController {
  final CreateProductsParser parser;

  PartnerAffiliatesController({required this.parser});

  bool apiCalled = false;
  String? errorMessage;
  num totalCommission = 0;
  List<Map<String, dynamic>> enabledProducts = [];
  List<PartnerAffiliateRow> affiliates = [];

  @override
  void onInit() {
    super.onInit();
    load();
  }

  String money(num amount) => CurrencyHelper.format(amount);

  Future<void> load() async {
    apiCalled = false;
    errorMessage = null;
    update();
    try {
      final response = await parser.partnerAffiliates();
      if (response.isSuccess && response.body is Map) {
        final body = response.jsonMap;
        final data = body['data'] is Map
            ? Map<String, dynamic>.from(body['data'])
            : body;
        totalCommission = num.tryParse(
                '${data['total_commission'] ?? body['total_commission'] ?? 0}') ??
            0;
        enabledProducts = (data['enabled_products'] is List)
            ? (data['enabled_products'] as List)
                .whereType<Map>()
                .map((row) => Map<String, dynamic>.from(row))
                .toList()
            : [];
        final raw = data['affiliates'] ?? data['joiners'] ?? data['list'];
        affiliates = raw is List
            ? raw
                .whereType<Map>()
                .map((row) =>
                    PartnerAffiliateRow.fromJson(Map<String, dynamic>.from(row)))
                .toList()
            : [];
      } else {
        errorMessage = 'Could not load affiliate details.';
        ApiChecker.checkApi(response);
      }
    } catch (_) {
      errorMessage = 'Could not load affiliate details.';
    } finally {
      apiCalled = true;
      update();
    }
  }
}
