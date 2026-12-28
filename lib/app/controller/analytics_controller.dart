import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jiffy/jiffy.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/analytics_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/months_analytics_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/yearly_analytics_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/analytics_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/inbox_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/notification_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/premium_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/helper/router.dart';
import 'package:ultimate_salon_owner_flutter/app/util/constants.dart';

class AnalyticsController extends GetxController implements GetxService {
  final AnalyticsParser parser;

  int segmentedControlGroupValue = 0;
  int segmentedControlGroupValueProducts = 0;
  String currencySymbol = AppConstants.defaultCurrencySymbol;
  String currencySide = AppConstants.defaultCurrencySide;

  int pickerYear = DateTime.now().year;

  int pickerYearProducts = DateTime.now().year; // products

  List<String> _months = <String>[];
  List<String> get months => _months;

  List<String> _monthsProducts = <String>[]; // products
  List<String> get monthsProducts => _monthsProducts; // products

  bool dailyApiCalled = false;
  bool monthlyApiCalled = false;
  bool yearlyApiCalled = false;

  bool dailyApiCalledProducts = false; // products
  bool monthlyApiCalledProducts = false; // products
  bool yearlyApiCalledProducts = false; // products

  int monthName = Jiffy.now().month;
  int monthNameProducts = Jiffy.now().month; // products
  List<AnalyticsModel> _list = <AnalyticsModel>[];
  List<AnalyticsModel> get list => _list;

  List<AnalyticsModel> _listProducts = <AnalyticsModel>[]; // products
  List<AnalyticsModel> get listProducts => _listProducts; // products

  List<MonthAnalyticsModel> _monthList = <MonthAnalyticsModel>[];
  List<MonthAnalyticsModel> get monthList => _monthList;

  List<MonthAnalyticsModel> _monthListProducts =
      <MonthAnalyticsModel>[]; // products
  List<MonthAnalyticsModel> get monthListProducts =>
      _monthListProducts; // products

  List<YearlyAnalyticsModel> _yearlyList = <YearlyAnalyticsModel>[];
  List<YearlyAnalyticsModel> get yearlyList => _yearlyList;

  List<YearlyAnalyticsModel> _yearlyListProducts =
      <YearlyAnalyticsModel>[]; // products
  List<YearlyAnalyticsModel> get yearlyListProducts =>
      _yearlyListProducts; // products

  List<double> _chartTotal = <double>[];
  List<double> get chartTotal => _chartTotal;

  List<double> _chartTotalProducts = <double>[]; // products
  List<double> get chartTotalProducts => _chartTotalProducts; // products

  List<double> _chartMonthTotal = <double>[];
  List<double> get chartMonthTotal => _chartMonthTotal;

  List<double> _chartMonthTotalProducts = <double>[]; // products
  List<double> get chartMonthTotalProducts =>
      _chartMonthTotalProducts; // products

  List<double> _chartYearlyTotal = <double>[];
  List<double> get chartYearlyTotal => _chartYearlyTotal;

  List<double> _chartYearlyTotalProducts = <double>[]; // products
  List<double> get chartYearlyTotalProducts =>
      _chartYearlyTotalProducts; // products

  String totalPrice = '';
  String averagePrice = '';

  String totalPriceProducts = ''; // products
  String averagePriceProducts = ''; // products

  String totalPriceMonth = '';
  String averagePriceMonth = '';

  String totalPriceMonthProducts = ''; // products
  String averagePriceMonthProducts = ''; // products

  String totalPriceYearly = '';
  String averagePriceYearly = '';

  String totalPriceYearlyProducts = ''; // products
  String averagePriceYearlyProducts = ''; // products

  int currenyYear = Jiffy.now().year;

  @override
  void update([List<Object>? ids, bool condition = true]) {
    if (isClosed) return;
    super.update(ids, condition);
  }

  int currenyYearProducts = Jiffy.now().year; // products

  List<String> monthsListNames = [
    'January'.tr,
    'February'.tr,
    'March'.tr,
    'April'.tr,
    'May'.tr,
    'June'.tr,
    'July'.tr,
    'August'.tr,
    'September'.tr,
    'October'.tr,
    'November'.tr,
    'December'.tr
  ];
  AnalyticsController({required this.parser});

  List<String> generateRowOfMonths(from, to) {
    List<String> months = [];
    for (int i = from; i <= to; i++) {
      DateTime dateTime = DateTime(pickerYear, i, 1);
      months.add('${Jiffy.parseFromDateTime(dateTime).MMM} $pickerYear');
    }
    return months;
  }

  @override
  void onInit() {
    super.onInit();
    currencySymbol = parser.getCurrenySymbol();
    currencySide = parser.getCurrenySide();
    _months = generateRowOfMonths(1, 12);
    _monthsProducts = generateRowOfMonths(1, 12);
    debugPrint(currenyYear.toString());
    dailyApiCalled = false;
    monthlyApiCalled = false;
    yearlyApiCalled = false;

    dailyApiCalledProducts = false;
    monthlyApiCalledProducts = false;
    yearlyApiCalledProducts = false;
    if (!parser.sharedPreferencesManager.hasOwnerSession()) return;
    getStats();
    getStatsProducts(); // products
    getMonthsStats();
    getMonthsStatsProducts(); // products
    getAllStats();
    getAllStatsProducts(); // products
  }

  final Map<String, int> _requestIds = {};

  /// Loads one tab. Rows are built first and shown in one go, and an answer is
  /// dropped when the user already moved to another month or year.
  Future<void> _loadStats<T>({
    required String key,
    required Future<Response> Function() request,
    required T Function(Map<String, dynamic>) fromJson,
    required void Function(
            List<T> rows, List<double> chart, String total, String average)
        onLoaded,
    required VoidCallback onDone,
  }) async {
    final requestId = (_requestIds[key] ?? 0) + 1;
    _requestIds[key] = requestId;
    bool isStale() => isClosed || _requestIds[key] != requestId;

    try {
      final response = await request();
      if (isStale()) return;
      if (!response.isSuccess) {
        onLoaded([], [], '', '');
        ApiChecker.checkApi(response);
        return;
      }
      final body = response.jsonMap;
      final chart = ApiService.parseMap(body['chart']);
      final totals = _toDoubles(chart['total']);
      final sum = totals.fold<double>(0, (p, c) => p + c);
      final count = _toDoubles(chart['data']).fold<double>(0, (p, c) => p + c);
      onLoaded(
        ApiService.asMapList(body['data']).map(fromJson).toList(),
        totals,
        sum.toStringAsFixed(2),
        (count == 0 ? 0.0 : sum / count).toStringAsFixed(2),
      );
    } catch (e, stack) {
      if (!isStale()) ApiChecker.onError(e, stack);
    } finally {
      if (!isStale()) {
        onDone();
        update();
      }
    }
  }

  List<double> _toDoubles(dynamic value) => ApiService.asList(value)
      .map((item) => double.tryParse(item.toString()) ?? 0)
      .toList();

  Future<void> getStats() => _loadStats<AnalyticsModel>(
        key: 'getStats',
        request: () => parser.getStats(monthName, pickerYear),
        fromJson: AnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _list = rows;
          _chartTotal = chart;
          totalPrice = total;
          averagePrice = average;
        },
        onDone: () => dailyApiCalled = true,
      );

  Future<void> getStatsProducts() => _loadStats<AnalyticsModel>(
        key: 'getStatsProducts',
        request: () => parser.getStatsProducts(monthNameProducts, pickerYearProducts),
        fromJson: AnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _listProducts = rows;
          _chartTotalProducts = chart;
          totalPriceProducts = total;
          averagePriceProducts = average;
        },
        onDone: () => dailyApiCalledProducts = true,
      );

  Future<void> getMonthsStats() => _loadStats<MonthAnalyticsModel>(
        key: 'getMonthsStats',
        request: () => parser.getMonthsStatus(currenyYear),
        fromJson: MonthAnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _monthList = rows;
          _chartMonthTotal = chart;
          totalPriceMonth = total;
          averagePriceMonth = average;
        },
        onDone: () => monthlyApiCalled = true,
      );

  Future<void> getMonthsStatsProducts() => _loadStats<MonthAnalyticsModel>(
        key: 'getMonthsStatsProducts',
        request: () => parser.getMonthsStatusProducts(currenyYearProducts),
        fromJson: MonthAnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _monthListProducts = rows;
          _chartMonthTotalProducts = chart;
          totalPriceMonthProducts = total;
          averagePriceMonthProducts = average;
        },
        onDone: () => monthlyApiCalledProducts = true,
      );

  Future<void> getAllStats() => _loadStats<YearlyAnalyticsModel>(
        key: 'getAllStats',
        request: () => parser.getAllStats(),
        fromJson: YearlyAnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _yearlyList = rows;
          _chartYearlyTotal = chart;
          totalPriceYearly = total;
          averagePriceYearly = average;
        },
        onDone: () => yearlyApiCalled = true,
      );

  Future<void> getAllStatsProducts() => _loadStats<YearlyAnalyticsModel>(
        key: 'getAllStatsProducts',
        request: () => parser.getAllStatsProducts(),
        fromJson: YearlyAnalyticsModel.fromJson,
        onLoaded: (rows, chart, total, average) {
          _yearlyListProducts = rows;
          _chartYearlyTotalProducts = chart;
          totalPriceYearlyProducts = total;
          averagePriceYearlyProducts = average;
        },
        onDone: () => yearlyApiCalledProducts = true,
      );

  void updateSegments(int id) {
    segmentedControlGroupValue = id;
    update();
  }

  void updateSegmentsProducts(int id) {
    segmentedControlGroupValueProducts = id;
    update();
  }

  void backMonth() {
    debugPrint(monthName.toString());
    if (monthName > 1) {
      monthName = monthName - 1;
    } else {
      debugPrint('prev month');
      pickerYear = pickerYear - 1;
      monthName = monthName = 12;
      _months = generateRowOfMonths(1, 12);
    }
    _list = [];
    _chartTotal = [];
    dailyApiCalled = false;
    update();
    getStats();
  }

  void nextMonth() {
    debugPrint(monthName.toString());
    if (monthName == 12) {
      debugPrint('next year');
      pickerYear = pickerYear + 1;
      monthName = monthName = 1;
      _months = generateRowOfMonths(1, 12);
    } else {
      monthName = monthName + 1;
    }
    _list = [];
    _chartTotal = [];
    dailyApiCalled = false;
    update();
    getStats();
  }

  void backMonthProducts() {
    debugPrint(monthNameProducts.toString());
    if (monthNameProducts > 1) {
      monthNameProducts = monthNameProducts - 1;
    } else {
      debugPrint('prev month');
      pickerYearProducts = pickerYearProducts - 1;
      monthNameProducts = monthNameProducts = 12;
      _monthsProducts = generateRowOfMonths(1, 12);
    }
    _listProducts = [];
    _chartTotalProducts = [];
    dailyApiCalledProducts = false;
    update();
    getStatsProducts();
  }

  void nextMonthProducts() {
    debugPrint(monthNameProducts.toString());
    if (monthNameProducts == 12) {
      debugPrint('next year');
      pickerYearProducts = pickerYearProducts + 1;
      monthNameProducts = monthNameProducts = 1;
      _monthsProducts = generateRowOfMonths(1, 12);
    } else {
      monthNameProducts = monthNameProducts + 1;
    }
    _listProducts = [];
    _chartTotalProducts = [];
    dailyApiCalledProducts = false;
    update();
    getStatsProducts();
  }

  void backYear() {
    currenyYear = currenyYear - 1;
    monthlyApiCalled = false;
    _monthList = [];
    _chartMonthTotal = [];
    update();
    getMonthsStats();
  }

  void nextYear() {
    currenyYear = currenyYear + 1;
    monthlyApiCalled = false;
    _monthList = [];
    _chartMonthTotal = [];
    update();
    getMonthsStats();
  }

  void backYearProducts() {
    currenyYearProducts = currenyYearProducts - 1;
    monthlyApiCalledProducts = false;
    _monthListProducts = [];
    _chartMonthTotalProducts = [];
    update();
    getMonthsStatsProducts();
  }

  void nextYearProducts() {
    currenyYearProducts = currenyYearProducts + 1;
    monthlyApiCalledProducts = false;
    _monthListProducts = [];
    _chartMonthTotalProducts = [];
    update();
    getMonthsStatsProducts();
  }

  String getName() {
    return months[monthName - 1];
  }

  String getNameProducts() {
    return monthsProducts[monthNameProducts - 1];
  }

  void showDialogScreen(BuildContext context, String title, String message,
      IconData icon, Color iconColor) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          // title: Column(
          //   children: [
          //     Icon(icon, color: iconColor),
          //     const SizedBox(width: 10),
          //     Text(title),
          //   ],
          // ),
          content: SizedBox(
            height: 200,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 60,
                  ),
                ),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        fontFamily: 'bold',
                        fontSize: 16.5,
                        color: Colors.black,
                        fontWeight: FontWeight.bold)),
                const SizedBox(
                  height: 18,
                ),
                Text(
                  message,
                  style: const TextStyle(fontFamily: 'regular', fontSize: 16, color: Colors.black),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'OK',
                style: TextStyle(
                  fontFamily: 'bold',
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void onOpenNotifications() {
    Get.delete<NotificationController>(force: true);
    Get.toNamed(AppRouter.getNotifications());
  }

  void onInbox() {
    Get.delete<InboxController>(force: true);
    Get.toNamed(AppRouter.getInboxRoute());
  }

  void onUpgradeScreen() {
    Get.delete<PremiumController>(force: true);
    Get.toNamed(AppRouter.getPremiumRoute());
  }
}
