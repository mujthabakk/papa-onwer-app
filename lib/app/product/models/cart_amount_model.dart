/// Response from POST products/cartAmount (order-value delivery slabs).
class CartAmountModel {
  double quantityAmount;
  double deliveryCharge;
  double totalAmount;
  double amountToFreeDelivery;
  double freeDeliveryFrom;
  String deliveryLabel;
  int deliveryFree;
  List<Map<String, dynamic>> deliverySlabs;

  CartAmountModel({
    this.quantityAmount = 0,
    this.deliveryCharge = 0,
    this.totalAmount = 0,
    this.amountToFreeDelivery = 0,
    this.freeDeliveryFrom = 699,
    this.deliveryLabel = '',
    this.deliveryFree = 0,
    List<Map<String, dynamic>>? deliverySlabs,
  }) : deliverySlabs = deliverySlabs ?? [];

  factory CartAmountModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'])
        : json;
    final slabs = data['delivery_slabs'];
    return CartAmountModel(
      quantityAmount:
          double.tryParse('${data['quantity_amount'] ?? 0}') ?? 0,
      deliveryCharge:
          double.tryParse('${data['delivery_charge'] ?? 0}') ?? 0,
      totalAmount: double.tryParse(
              '${data['total_amount'] ?? data['grand_total'] ?? 0}') ??
          0,
      amountToFreeDelivery:
          double.tryParse('${data['amount_to_free_delivery'] ?? 0}') ?? 0,
      freeDeliveryFrom:
          double.tryParse('${data['free_delivery_from'] ?? 699}') ?? 699,
      deliveryLabel: data['delivery_label']?.toString() ?? '',
      deliveryFree: (data['delivery_free'] == true ||
              data['delivery_free'] == 1 ||
              data['delivery_free'] == '1' ||
              (double.tryParse('${data['delivery_charge'] ?? 1}') ?? 1) <= 0)
          ? 1
          : 0,
      deliverySlabs: slabs is List
          ? slabs
              .whereType<Map>()
              .map((row) => Map<String, dynamic>.from(row))
              .toList()
          : [],
    );
  }

  bool get isFree => deliveryFree == 1 || deliveryCharge <= 0;
}
