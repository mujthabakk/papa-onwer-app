import 'dart:convert';

import 'package:jiffy/jiffy.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/address_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/service_cart_model.dart';
import 'package:ultimate_salon_owner_flutter/app/util/booking_source.dart';

class AppointmentDetailsModel {
  int? id;
  int? uid;
  int? freelancerId;
  int? salonId;
  int? specialistId;
  int? appointmentsTo;
  AddressModel? address;
  ServiceCartModel? items;
  int? couponId;
  String? coupon;
  double? discount;
  double? distanceCost;
  double? total;
  double? serviceTax;
  double? grandTotal;
  int? payMethod;
  String? paid;
  String? saveDate;
  String? slot;
  int? walletUsed;
  double? walletPrice;
  String? notes;
  String? createdAt;
  String? extraField;
  int? status;
  SalonInfo? salonInfo;
  IndividualInfo? individualInfo;
  UserModel? userInfo;

  /// `crm` for a booking made at the shop in the CRM, else null.
  String? source;

  /// `phone` or `walkin` for a CRM booking.
  String? crmSource;

  /// 0 Kids, 1 Gents, 2 Ladies, 3 Family. Can be null.
  int? bookingFor;

  bool get isCrm => BookingSource.isCrm(source);
  String get sourceLabel => BookingSource.label(source, crmSource);
  String? get bookingForLabel => BookingSource.bookingForLabel(bookingFor);

  AppointmentDetailsModel(
      {this.id,
      this.uid,
      this.freelancerId,
      this.salonId,
      this.specialistId,
      this.appointmentsTo,
      this.address,
      this.items,
      this.couponId,
      this.coupon,
      this.discount,
      this.distanceCost,
      this.total,
      this.serviceTax,
      this.grandTotal,
      this.payMethod,
      this.paid,
      this.saveDate,
      this.slot,
      this.walletUsed,
      this.walletPrice,
      this.notes,
      this.extraField,
      this.status,
      this.createdAt,
      this.salonInfo,
      this.individualInfo,
      this.userInfo});

  AppointmentDetailsModel.fromJson(Map<String, dynamic> json) {
    id = _i(json['id']);
    uid = _i(json['uid']);
    freelancerId = _i(json['freelancer_id']);
    salonId = _i(json['salon_id']);
    specialistId = _i(json['specialist_id']);
    appointmentsTo = _i(json['appointments_to']);
    final addressMap = _map(json['address']);
    address = appointmentsTo == 1 && addressMap != null
        ? AddressModel.fromJson(addressMap)
        : AddressModel();
    final itemsMap = _map(json['items']);
    items = itemsMap != null
        ? ServiceCartModel.fromJson(itemsMap)
        : ServiceCartModel();
    couponId = _i(json['coupon_id']);
    coupon = json['coupon']?.toString();
    discount = _d(json['discount']);
    distanceCost = _d(json['distance_cost']);
    total = _d(json['total']);
    serviceTax = _d(json['serviceTax']);
    grandTotal = _d(json['grand_total']);
    payMethod = _i(json['pay_method']);
    paid = json['paid']?.toString();
    final date = DateTime.tryParse(json['save_date']?.toString() ?? '');
    saveDate = date != null
        ? Jiffy.parseFromDateTime(date).yMMMMd
        : json['save_date']?.toString();
    slot = json['slot']?.toString();
    walletUsed = _i(json['wallet_used']);
    walletPrice = _d(json['wallet_price']);
    notes = json['notes']?.toString();
    extraField = json['extra_field']?.toString();
    status = _i(json['status']) ?? 0;
    createdAt = json['created_at']?.toString();
    source = json['source']?.toString();
    crmSource = json['crm_source']?.toString();
    bookingFor = _i(json['booking_for']);
    if (json.containsKey('salonInfo')) {
      salonInfo = json['salonInfo'] is Map
          ? SalonInfo.fromJson(json['salonInfo'])
          : null;
    }

    if (json.containsKey('individualInfo')) {
      individualInfo = json['individualInfo'] is Map
          ? IndividualInfo.fromJson(json['individualInfo'])
          : null;
    }

    if (json.containsKey('userInfo')) {
      userInfo = json['userInfo'] is Map
          ? UserModel.fromJson(json['userInfo'])
          : null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['freelancer_id'] = freelancerId;
    data['salon_id'] = salonId;
    data['specialist_id'] = specialistId;
    data['appointments_to'] = appointmentsTo;
    data['address'] = address;
    data['items'] = items;
    data['coupon_id'] = couponId;
    data['coupon'] = coupon;
    data['discount'] = discount;
    data['distance_cost'] = distanceCost;
    data['total'] = total;
    data['serviceTax'] = serviceTax;
    data['grand_total'] = grandTotal;
    data['pay_method'] = payMethod;
    data['paid'] = paid;
    data['save_date'] = saveDate;
    data['slot'] = slot;
    data['wallet_used'] = walletUsed;
    data['wallet_price'] = walletPrice;
    data['notes'] = notes;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    if (salonInfo != null) {
      data['salonInfo'] = salonInfo!.toJson();
    }
    return data;
  }
}

class SalonInfo {
  int? id;
  int? uid;
  String? name;
  String? cover;
  String? categories;
  String? address;
  String? lat;
  String? lng;
  int? cid;
  String? about;
  double? rating;
  int? totalRating;
  String? website;
  String? timing;
  String? images;
  String? zipcode;
  int? serviceAtHome;
  int? verified;
  int? inHome;
  int? popular;
  int? haveShop;
  int? haveStylist;
  String? extraField;
  int? status;

  SalonInfo(
      {this.id,
      this.uid,
      this.name,
      this.cover,
      this.categories,
      this.address,
      this.lat,
      this.lng,
      this.cid,
      this.about,
      this.rating,
      this.totalRating,
      this.website,
      this.timing,
      this.images,
      this.zipcode,
      this.serviceAtHome,
      this.verified,
      this.inHome,
      this.popular,
      this.haveShop,
      this.haveStylist,
      this.extraField,
      this.status});

  SalonInfo.fromJson(Map<String, dynamic> json) {
    id = _i(json['id']);
    uid = _i(json['uid']);
    name = json['name']?.toString();
    cover = json['cover']?.toString();
    categories = json['categories']?.toString();
    address = json['address']?.toString();
    lat = json['lat']?.toString();
    lng = json['lng']?.toString();
    cid = _i(json['cid']);
    about = json['about']?.toString();
    rating = _d(json['rating']);
    totalRating = _i(json['total_rating']);
    website = json['website']?.toString();
    timing = json['timing']?.toString();
    images = json['images']?.toString();
    zipcode = json['zipcode']?.toString();
    serviceAtHome = _i(json['service_at_home']);
    verified = _i(json['verified']);
    inHome = _i(json['in_home']);
    popular = _i(json['popular']);
    haveShop = _i(json['have_shop']);
    haveStylist = _i(json['have_stylist']);
    extraField = json['extra_field']?.toString();
    status = _i(json['status']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['name'] = name;
    data['cover'] = cover;
    data['categories'] = categories;
    data['address'] = address;
    data['lat'] = lat;
    data['lng'] = lng;
    data['cid'] = cid;
    data['about'] = about;
    data['rating'] = rating;
    data['total_rating'] = totalRating;
    data['website'] = website;
    data['timing'] = timing;
    data['images'] = images;
    data['zipcode'] = zipcode;
    data['service_at_home'] = serviceAtHome;
    data['verified'] = verified;
    data['in_home'] = inHome;
    data['popular'] = popular;
    data['have_shop'] = haveShop;
    data['have_stylist'] = haveStylist;
    data['extra_field'] = extraField;
    data['status'] = status;
    return data;
  }
}

class IndividualInfo {
  int? id;
  int? uid;
  String? background;
  String? categories;
  String? address;
  String? lat;
  String? lng;
  String? cid;
  String? about;
  double? rating;
  double? feeStart;
  int? totalRating;
  String? website;
  String? timing;
  String? images;
  String? zipcode;
  int? verified;
  int? inHome;
  int? popular;
  int? haveShop;
  String? extraField;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? firstName;
  String? lastName;

  IndividualInfo(
      {this.id,
      this.uid,
      this.background,
      this.categories,
      this.address,
      this.lat,
      this.lng,
      this.cid,
      this.about,
      this.rating,
      this.feeStart,
      this.totalRating,
      this.website,
      this.timing,
      this.images,
      this.zipcode,
      this.verified,
      this.inHome,
      this.popular,
      this.haveShop,
      this.extraField,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.firstName,
      this.lastName});

  IndividualInfo.fromJson(Map<String, dynamic> json) {
    id = _i(json['id']);
    uid = _i(json['uid']);
    background = json['background']?.toString();
    categories = json['categories']?.toString();
    address = json['address']?.toString();
    lat = json['lat']?.toString();
    lng = json['lng']?.toString();
    cid = json['cid']?.toString();
    about = json['about']?.toString();
    rating = _d(json['rating']);
    feeStart = _d(json['fee_start']);
    totalRating = _i(json['total_rating']);
    website = json['website']?.toString();
    timing = json['timing']?.toString();
    images = json['images']?.toString();
    zipcode = json['zipcode']?.toString();
    verified = _i(json['verified']);
    inHome = _i(json['in_home']);
    popular = _i(json['popular']);
    haveShop = _i(json['have_shop']);
    extraField = json['extra_field']?.toString();
    status = _i(json['status']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    firstName = json['first_name']?.toString();
    lastName = json['last_name']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uid'] = uid;
    data['background'] = background;
    data['categories'] = categories;
    data['address'] = address;
    data['lat'] = lat;
    data['lng'] = lng;
    data['cid'] = cid;
    data['about'] = about;
    data['rating'] = rating;
    data['fee_start'] = feeStart;
    data['total_rating'] = totalRating;
    data['website'] = website;
    data['timing'] = timing;
    data['images'] = images;
    data['zipcode'] = zipcode;
    data['verified'] = verified;
    data['in_home'] = inHome;
    data['popular'] = popular;
    data['have_shop'] = haveShop;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    return data;
  }
}

class UserModel {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? countryCode;
  String? mobile;
  String? cover;
  int? gender;
  String? type;
  String? fcmToken;
  String? stripeKey;
  String? extraField;
  int? status;
  String? createdAt;
  String? updatedAt;

  UserModel(
      {this.id,
      this.firstName,
      this.lastName,
      this.email,
      this.countryCode,
      this.mobile,
      this.cover,
      this.gender,
      this.type,
      this.fcmToken,
      this.stripeKey,
      this.extraField,
      this.status,
      this.createdAt,
      this.updatedAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = _i(json['id']);
    firstName = json['first_name']?.toString();
    lastName = json['last_name']?.toString();
    email = json['email']?.toString();
    countryCode = json['country_code']?.toString();
    mobile = json['mobile']?.toString();
    cover = json['cover']?.toString();
    gender = _i(json['gender']);
    type = json['type']?.toString();
    fcmToken = json['fcm_token']?.toString();
    stripeKey = json['stripe_key']?.toString();
    extraField = json['extra_field']?.toString();
    status = _i(json['status']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['country_code'] = countryCode;
    data['mobile'] = mobile;
    data['cover'] = cover;
    data['gender'] = gender;
    data['type'] = type;
    data['fcm_token'] = fcmToken;
    data['stripe_key'] = stripeKey;
    data['extra_field'] = extraField;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

int? _i(dynamic value) =>
    value == null ? null : int.tryParse(value.toString().split('.').first);

double? _d(dynamic value) =>
    value == null ? null : double.tryParse(value.toString());

Map<String, dynamic>? _map(dynamic value) {
  dynamic data = value;
  if (data is String) {
    if (data.trim().isEmpty) return null;
    try {
      data = jsonDecode(data);
    } catch (_) {
      return null;
    }
  }
  return data is Map ? Map<String, dynamic>.from(data) : null;
}
