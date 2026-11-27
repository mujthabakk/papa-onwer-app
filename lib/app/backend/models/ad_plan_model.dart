/// One ad duration plan, priced by the backend in the user's local currency.
///
/// Expected item from `api/v1/ads/getPlans`:
/// { "key": "1", "title": "Home Page Ad 1 Week", "days": 7,
///   "amount": 1299, "currency": "INR", "currency_symbol": "₹" }
class AdPlanModel {
  final String key;
  final String title;
  final int days;
  final num amount;
  final String currency;
  final String currencySymbol;

  const AdPlanModel({
    required this.key,
    required this.title,
    required this.days,
    required this.amount,
    this.currency = '',
    this.currencySymbol = '',
  });

  factory AdPlanModel.fromJson(Map<String, dynamic> json) {
    final days = int.tryParse('${json['days'] ?? json['duration_days'] ?? ''}') ?? 0;
    return AdPlanModel(
      key: (json['key'] ?? (days > 0 ? days ~/ 7 : '')).toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      days: days,
      amount: num.tryParse('${json['amount'] ?? json['price'] ?? ''}') ?? 0,
      currency: (json['currency'] ?? '').toString(),
      currencySymbol:
          (json['currency_symbol'] ?? json['currencySymbol'] ?? '').toString(),
    );
  }

  /// e.g. "₹ 1299", "QAR 55", "$ 14.99"
  String get priceLabel {
    final formatted = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
    final symbol = currencySymbol.trim();
    if (symbol.isNotEmpty) return '$symbol $formatted';
    if (currency.isNotEmpty) return '$currency $formatted';
    return formatted;
  }
}
