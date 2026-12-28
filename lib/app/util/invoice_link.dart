import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';
import 'package:url_launcher/url_launcher.dart';

enum InvoiceType {
  appointment('appointment'),
  appointmentCommission('appointment_commission'),
  productOrder('product_order'),
  productOrderCommission('product_order_commission');

  const InvoiceType(this.apiValue);
  final String apiValue;
}

/// Bills open in the browser with a signed link from the server, so the login
/// token never reaches browser history or server logs.
class InvoiceLink {
  InvoiceLink._();

  /// Returns null on success, or a message to show.
  static Future<String?> open(InvoiceType type, int id) async {
    final api = Get.find<ApiService>();
    final response = await api.postPrivate(
      AppConstants.invoiceGetLink,
      {'type': type.apiValue, 'id': id},
      api.sharedPreferencesManager.getString('token') ?? '',
    );
    if (!response.isSuccess) return ApiService.errorMessage(response);
    final link = ApiService.parseMap(response.jsonMap['data'])['url'];
    final url = Uri.tryParse(link?.toString() ?? '');
    if (url == null || !url.hasScheme) return 'Bill is not available';
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    return opened ? null : 'Could not open the bill';
  }
}
