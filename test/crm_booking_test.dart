import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/appointment_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/appointments_details_model.dart';

void main() {
  final crm = <String, dynamic>{
    'id': 900000123,
    'uid': 0,
    'freelancer_id': 0,
    'salon_id': 5,
    'specialist_id': null,
    'appointments_to': 0,
    'address': null,
    'items': '{"services":[],"packages":[]}',
    'coupon_id': null,
    'discount': null,
    'distance_cost': null,
    'total': '500',
    'serviceTax': null,
    'grand_total': 500,
    'pay_method': null,
    'save_date': '2027-01-02',
    'slot': '10:00 AM',
    'wallet_used': null,
    'wallet_price': null,
    'status': '0',
    'source': 'crm',
    'crm_source': 'walkin',
    'booking_for': 2,
    'userInfo': {'id': 0, 'first_name': 'Anu', 'mobile': ''},
  };

  test('list model reads a CRM walk-in booking', () {
    final m = AppointmentModel.fromJson(crm);
    expect(m.id, 900000123);
    expect(m.isCrm, isTrue);
    expect(m.sourceLabel, 'Walk-in');
    expect(m.bookingForLabel, 'Ladies');
  });

  test('details model reads a CRM booking with empty fields', () {
    final m = AppointmentDetailsModel.fromJson(crm);
    expect(m.id, 900000123);
    expect(m.isCrm, isTrue);
    expect(m.userInfo?.mobile, '');
    expect(m.grandTotal, 500);
  });

  test('app booking is labelled Papa Bear app', () {
    final m = AppointmentModel.fromJson({'id': 7, 'crm_source': 'phone'});
    expect(m.isCrm, isFalse);
    expect(m.sourceLabel, 'Papa Bear app');
    expect(m.bookingForLabel, isNull);
  });
}
