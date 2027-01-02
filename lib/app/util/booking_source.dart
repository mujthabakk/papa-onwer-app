import 'package:get/get.dart';

/// Where a booking came from: the Papa Bear app, or the shop's CRM
/// (a phone or walk-in booking).
class BookingSource {
  static bool isCrm(String? source) => source?.toLowerCase() == 'crm';

  static String label(String? source, String? crmSource) {
    if (!isCrm(source)) return 'Papa Bear app'.tr;
    switch (crmSource?.toLowerCase()) {
      case 'phone':
        return 'Phone booking'.tr;
      case 'walkin':
        return 'Walk-in'.tr;
      default:
        return 'Shop booking'.tr;
    }
  }

  static String? bookingForLabel(int? bookingFor) {
    switch (bookingFor) {
      case 0:
        return 'Kids'.tr;
      case 1:
        return 'Gents'.tr;
      case 2:
        return 'Ladies'.tr;
      case 3:
        return 'Family'.tr;
      default:
        return null;
    }
  }
}
