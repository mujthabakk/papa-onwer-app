import 'package:ultimate_salon_owner_flutter/app/helper/shared_pref.dart';

class PartnerPlanModel {
  final int? id;
  final String? code;
  final String? name;
  final String? title;
  final String? country;
  final String? planAccess;
  final bool isPremium;
  final int upgrade;
  final String? upgradeDate;
  final String? upgradeExpiresAt;
  final bool isExpired;
  final int daysRemaining;
  final String releasedAccess;
  final bool proMenusUnlocked;
  final bool proRequired;
  final Map<String, dynamic> features;

  const PartnerPlanModel({
    this.id,
    this.code,
    this.name,
    this.title,
    this.country,
    this.planAccess,
    this.isPremium = false,
    this.upgrade = 0,
    this.upgradeDate,
    this.upgradeExpiresAt,
    this.isExpired = false,
    this.daysRemaining = 0,
    this.releasedAccess = '',
    this.proMenusUnlocked = false,
    this.proRequired = true,
    this.features = const {},
  });

  bool get isActivePremium => isPremium && !isExpired;

  /// PDF: hide PRO when unlocked OR not required OR premium/upgrade.
  bool get canAccessProMenus =>
      proMenusUnlocked ||
      !proRequired ||
      isActivePremium ||
      upgrade == 1;

  /// PDF: show PRO badge only when required and not premium.
  bool get showProBadge => proRequired && !isActivePremium && !proMenusUnlocked;

  String get displayName {
    final titled = (title ?? '').trim();
    if (titled.isNotEmpty) return titled;
    final named = (name ?? '').trim();
    if (named.isNotEmpty) return named;
    final coded = (code ?? '').trim();
    if (coded.isNotEmpty) {
      return '${coded[0].toUpperCase()}${coded.substring(1)}';
    }
    return isActivePremium || proMenusUnlocked ? 'All Access' : '';
  }

  factory PartnerPlanModel.fromJson(Map<String, dynamic> json) {
    final released = _toNullableString(json['released_access']) ?? '';
    final unlockedFlag = json.containsKey('pro_menus_unlocked')
        ? _toBool(json['pro_menus_unlocked'])
        : released.toLowerCase() == 'all';
    final requiredFlag = json.containsKey('pro_required')
        ? _toBool(json['pro_required'])
        : !unlockedFlag;
    final premium = _toBool(json['is_premium']) ||
        _toInt(json['upgrade']) == 1 ||
        unlockedFlag;
    final rawFeatures = json['features'];
    return PartnerPlanModel(
      id: _toInt(json['id']),
      code: _toNullableString(json['code'] ?? json['plan_code']),
      name: _toNullableString(json['name']),
      title: _toNullableString(json['title']),
      country: _toNullableString(json['country']),
      planAccess: _toNullableString(json['plan_access']),
      isPremium: premium,
      upgrade: _toInt(json['upgrade']) ?? (premium ? 1 : 0),
      upgradeDate: _toNullableString(json['upgrade_date']),
      upgradeExpiresAt: _toNullableString(json['upgrade_expires_at']),
      isExpired: _toBool(json['is_expired']),
      daysRemaining: _toInt(json['days_remaining']) ?? 0,
      releasedAccess: released,
      proMenusUnlocked: unlockedFlag,
      proRequired: requiredFlag,
      features: rawFeatures is Map
          ? Map<String, dynamic>.from(rawFeatures)
          : const {},
    );
  }

  static PartnerPlanModel? extract(dynamic body) {
    if (body is! Map) return null;
    final map = Map<String, dynamic>.from(body);
    final candidates = <dynamic>[
      map['plan'],
      map['data'] is Map ? (map['data'] as Map)['plan'] : null,
      map['user'] is Map ? (map['user'] as Map)['plan'] : null,
      // getMyStatus returns premium flags on data itself.
      map['data'],
      map,
    ];
    for (final raw in candidates) {
      if (raw is! Map) continue;
      final row = Map<String, dynamic>.from(raw);
      if (_looksLikePlan(row)) {
        return PartnerPlanModel.fromJson(row);
      }
    }
    return null;
  }

  static bool _looksLikePlan(Map<String, dynamic> row) {
    return row.containsKey('is_premium') ||
        row.containsKey('pro_menus_unlocked') ||
        row.containsKey('pro_required') ||
        row.containsKey('released_access') ||
        row.containsKey('plan_access') ||
        row.containsKey('upgrade') ||
        row.containsKey('code') ||
        row.containsKey('plan_code');
  }

  void save(SharedPreferencesManager prefs) {
    prefs.putBool('premium', canAccessProMenus);
    prefs.putBool('is_premium', isPremium);
    prefs.putBool('pro_menus_unlocked', proMenusUnlocked);
    prefs.putBool('pro_required', proRequired);
    prefs.putString('plan_code', code ?? '');
    prefs.putString('plan_name', displayName);
    prefs.putString('plan_title', title ?? '');
    prefs.putString('plan_country', country ?? '');
    prefs.putString('plan_access', planAccess ?? '');
    prefs.putString('plan_upgrade_date', upgradeDate ?? '');
    prefs.putString('plan_expires_at', upgradeExpiresAt ?? '');
    prefs.putBool('plan_is_expired', isExpired);
    prefs.putInt('plan_days_remaining', daysRemaining);
    prefs.putString('released_access', releasedAccess);
    prefs.putInt('plan_id', id ?? 0);
  }

  static PartnerPlanModel load(SharedPreferencesManager prefs) {
    final released = prefs.getString('released_access') ?? '';
    final unlocked = prefs.isKeyExists('pro_menus_unlocked') == true
        ? prefs.getBool('pro_menus_unlocked')
        : released.toLowerCase() == 'all';
    final required = prefs.isKeyExists('pro_required') == true
        ? prefs.getBool('pro_required')
        : !unlocked;
    final premium = prefs.isKeyExists('is_premium') == true
        ? prefs.getBool('is_premium')
        : prefs.getBool('premium');
    return PartnerPlanModel(
      id: prefs.getInt('plan_id'),
      code: _emptyToNull(prefs.getString('plan_code')),
      name: _emptyToNull(prefs.getString('plan_name')),
      title: _emptyToNull(prefs.getString('plan_title')),
      country: _emptyToNull(prefs.getString('plan_country')),
      planAccess: _emptyToNull(prefs.getString('plan_access')),
      isPremium: premium,
      upgrade: premium || unlocked ? 1 : 0,
      upgradeDate: _emptyToNull(prefs.getString('plan_upgrade_date')),
      upgradeExpiresAt: _emptyToNull(prefs.getString('plan_expires_at')),
      isExpired: prefs.getBool('plan_is_expired'),
      daysRemaining: prefs.getInt('plan_days_remaining') ?? 0,
      releasedAccess: released,
      proMenusUnlocked: unlocked,
      proRequired: required,
    );
  }

  static void clear(SharedPreferencesManager prefs) {
    for (final key in [
      'premium',
      'is_premium',
      'pro_menus_unlocked',
      'pro_required',
      'plan_code',
      'plan_name',
      'plan_title',
      'plan_country',
      'plan_access',
      'plan_upgrade_date',
      'plan_expires_at',
      'plan_is_expired',
      'plan_days_remaining',
      'released_access',
      'plan_id',
    ]) {
      prefs.clearKey(key);
    }
  }

  static String? _emptyToNull(String? value) {
    final t = (value ?? '').trim();
    return t.isEmpty ? null : t;
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) return null;
    final t = value.toString().trim();
    if (t.isEmpty || t.toLowerCase() == 'null') return null;
    return t;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value == true || value == 1) return true;
    if (value == false || value == 0 || value == null) return false;
    final t = value.toString().toLowerCase();
    return t == 'true' || t == '1';
  }
}
