import 'dart:convert';

class ProductsListModel {
  int? id;
  int? freelacerId;
  String? cover;
  String? name;
  String? images;
  double? originalPrice;
  double? sellPrice;
  double? discount;
  int? cateId;
  int? subCateId;
  int? inHome;
  int? isSingle;
  int? haveGram;
  String? gram;
  int? haveKg;
  String? kg;
  int? havePcs;
  String? pcs;
  int? haveLiter;
  String? liter;
  int? haveMl;
  String? ml;
  String? descriptions;
  String? keyFeatures;
  String? disclaimer;
  String? expDate;
  int? inOffer;
  int? inStock;
  double? rating;
  int? totalRating;
  int? status;
  String? extraField;
  late int quantity;

  ProductsListModel({
    this.id,
    this.freelacerId,
    this.cover,
    this.name,
    this.images,
    this.originalPrice,
    this.sellPrice,
    this.discount,
    this.cateId,
    this.subCateId,
    this.inHome,
    this.isSingle,
    this.haveGram,
    this.gram,
    this.haveKg,
    this.kg,
    this.havePcs,
    this.pcs,
    this.haveLiter,
    this.liter,
    this.haveMl,
    this.ml,
    this.descriptions,
    this.keyFeatures,
    this.disclaimer,
    this.expDate,
    this.inOffer,
    this.inStock,
    this.rating,
    this.totalRating,
    this.status,
    this.extraField,
    this.quantity = 0,
  });

  /// Order line from items[] / combo_items[]. Missing catalog fields stay empty.
  factory ProductsListModel.fromOrderLine(Map<String, dynamic> json) {
    int asInt(dynamic value) => int.tryParse('${value ?? 0}') ?? 0;
    double asDouble(dynamic value) => double.tryParse('${value ?? 0}') ?? 0;
    final sell = asDouble(json['sell_price'] ?? json['price'] ?? json['amount']);
    return ProductsListModel(
      id: asInt(json['id'] ?? json['product_id']),
      freelacerId: asInt(json['freelacer_id'] ?? json['freelancer_id']),
      cover: json['cover']?.toString(),
      name: (json['name'] ?? json['product_name'] ?? 'Product').toString(),
      originalPrice: asDouble(
          json['original_price'] ?? json['original'] ?? json['mrp'] ?? sell),
      sellPrice: sell,
      discount: asDouble(json['discount']),
      quantity: asInt(json['quantity'] ?? json['qty'] ?? 1),
      inStock: asInt(json['in_stock'] ?? json['stock'] ?? json['stock_qty']),
    );
  }

  ProductsListModel.fromJson(Map<String, dynamic> json) {
    id = int.parse(json['id'].toString());
    freelacerId = int.parse(json['freelacer_id'].toString());
    cover = json['cover'];
    name = json['name'];
    images = json['images'];
    originalPrice = double.parse(json['original_price'].toString());
    sellPrice = double.parse(json['sell_price'].toString());
    discount = double.parse(json['discount'].toString());
    cateId = int.parse(json['cate_id'].toString());
    subCateId = int.parse(json['sub_cate_id'].toString());
    inHome = int.parse(json['in_home'].toString());
    isSingle = int.parse(json['is_single'].toString());
    haveGram = int.parse(json['have_gram'].toString());
    gram = json['gram'];
    haveKg = int.parse(json['have_kg'].toString());
    kg = json['kg'];
    havePcs = int.parse(json['have_pcs'].toString());
    pcs = json['pcs'];
    haveLiter = int.parse(json['have_liter'].toString());
    liter = json['liter'];
    haveMl = int.parse(json['have_ml'].toString());
    ml = json['ml'];
    descriptions = json['descriptions'];
    keyFeatures = json['key_features'];
    disclaimer = json['disclaimer'];
    expDate = json['exp_date'];
    inOffer = int.parse(json['in_offer'].toString());
    inStock = int.parse(json['in_stock'].toString());
    rating = double.parse(json['rating'].toString());
    totalRating = int.parse(json['total_rating'].toString());
    status = int.parse(json['status'].toString());
    extraField = json['extra_field'];
    if (json['quantity'] != null &&
        json['quantity'] != 0 &&
        json['quantity'] != '') {
      quantity = int.parse(json['quantity'].toString());
    } else {
      quantity = 0;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['freelacer_id'] = freelacerId;
    data['cover'] = cover;
    data['name'] = name;
    data['images'] = images;
    data['original_price'] = originalPrice;
    data['sell_price'] = sellPrice;
    data['discount'] = discount;
    data['cate_id'] = cateId;
    data['sub_cate_id'] = subCateId;
    data['in_home'] = inHome;
    data['is_single'] = isSingle;
    data['have_gram'] = haveGram;
    data['gram'] = gram;
    data['have_kg'] = haveKg;
    data['kg'] = kg;
    data['have_pcs'] = havePcs;
    data['pcs'] = pcs;
    data['have_liter'] = haveLiter;
    data['liter'] = liter;
    data['have_ml'] = haveMl;
    data['ml'] = ml;
    data['descriptions'] = descriptions;
    data['key_features'] = keyFeatures;
    data['disclaimer'] = disclaimer;
    data['exp_date'] = expDate;
    data['in_offer'] = inOffer;
    data['in_stock'] = inStock;
    data['rating'] = rating;
    data['total_rating'] = totalRating;
    data['status'] = status;
    data['extra_field'] = extraField;
    data['quantity'] = quantity;
    return data;
  }
}

/// Prefer items / combo_items. Decode the orders string only as a fallback.
List<ProductsListModel> parseProductOrderLines(Map<String, dynamic> json) {
  dynamic raw = json['items'];
  if (raw is! List || raw.isEmpty) raw = json['combo_items'];
  if (raw is! List || raw.isEmpty) raw = json['orders'];
  if (raw is String) {
    if (raw.isEmpty || raw == 'NA') return [];
    try {
      raw = jsonDecode(raw);
    } catch (_) {
      return [];
    }
  }
  if (raw is! List) return [];
  final rows = <ProductsListModel>[];
  for (final element in raw) {
    if (element is Map) {
      rows.add(
          ProductsListModel.fromOrderLine(Map<String, dynamic>.from(element)));
    }
  }
  return rows;
}
