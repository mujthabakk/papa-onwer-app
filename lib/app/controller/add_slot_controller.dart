import 'dart:convert';
import 'package:ultimate_salon_owner_flutter/app/backend/api/api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/api/handler.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/individual_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/profile_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/slots_list_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/slots_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/models/timing_model.dart';
import 'package:ultimate_salon_owner_flutter/app/backend/parse/add_slot_parse.dart';
import 'package:ultimate_salon_owner_flutter/app/controller/slot_controller.dart';
import 'package:ultimate_salon_owner_flutter/app/util/slot_time.dart';
import 'package:ultimate_salon_owner_flutter/app/util/theme.dart';
import 'package:ultimate_salon_owner_flutter/app/util/toast.dart';

class AddSlotController extends GetxController implements GetxService {
  final AddSlotParser parser;

  String dayName = 'Sunday';
  List<TimingModel> _timesList = <TimingModel>[];
  IndividualInfoModel _individualInfo = IndividualInfoModel();
  IndividualInfoModel get individualInfo => _individualInfo;
  ProfileModel _profileInfo = ProfileModel();
  ProfileModel get profileInfo => _profileInfo;
  /// Stable English keys — never store translated labels as values.
  final List<String> dayList = const [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];
  String openTime = '';
  String closeTime = '';
  String available = '';
  TextEditingController availableController = TextEditingController();

  List<SlotsModel> _slotList = <SlotsModel>[];
  List<SlotsModel> get slotList => _slotList;

  SlotListModel _slotData = SlotListModel();
  SlotListModel get slotData => _slotData;

  String action = '';

  int slotId = 0;
  bool apiCalled = false;
  bool disabled = false;

  AddSlotController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    action = Get.arguments[0];
    if (action == 'update') {
      slotId = Get.arguments[1];
      getSlotData();
    } else {
      apiCalled = true;
    }
    bool type = parser.getType();

    if (type == true) {
      getCateByIdShop();
    } else {
      getCateByIdFreelancer();
    }
    if (action != 'update') {
      _slotList = [];
    }
  }

  // Helper method to convert time string to minutes for easier comparison
  int _timeToMinutes(String timeString, {bool is24HourFormat = false}) {
    try {
      if (is24HourFormat) {
        final parts = timeString.split(':');
        if (parts.length < 2) return 0;
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1].split(' ').first);
        return hour * 60 + minute;
      }
      return SlotTime.toMinutes(timeString) ?? 0;
    } catch (e) {
      debugPrint('Error parsing time: $timeString - $e');
      return 0;
    }
  }

  String _convertTo12Hour(String time24Hour) {
    return SlotTime.to12Hour(time24Hour);
  }

  // Helper method to check if two time slots overlap
  bool _doSlotsOverlap(String start1, String end1, String start2, String end2,
      {bool slot1Is24Hour = false, bool slot2Is24Hour = false}) {
    try {
      int start1Minutes = _timeToMinutes(start1, is24HourFormat: slot1Is24Hour);
      int end1Minutes = _timeToMinutes(end1, is24HourFormat: slot1Is24Hour);
      int start2Minutes = _timeToMinutes(start2, is24HourFormat: slot2Is24Hour);
      int end2Minutes = _timeToMinutes(end2, is24HourFormat: slot2Is24Hour);

      // Handle overnight slots (e.g., 22:00 to 02:00)
      if (end1Minutes <= start1Minutes) {
        end1Minutes += 24 * 60; // Add 24 hours
      }
      if (end2Minutes <= start2Minutes) {
        end2Minutes += 24 * 60; // Add 24 hours
      }

      // Check for overlap: slot1 starts before slot2 ends AND slot2 starts before slot1 ends
      return start1Minutes < end2Minutes && start2Minutes < end1Minutes;
    } catch (e) {
      debugPrint('Error checking overlap: $e');
      return true; // Assume overlap if parsing fails to prevent conflicts
    }
  }

  // Helper method to validate slot timing
  bool _isValidSlotTiming(String startTime, String endTime) {
    try {
      int startMinutes = _timeToMinutes(startTime, is24HourFormat: false);
      int endMinutes = _timeToMinutes(endTime, is24HourFormat: false);

      // Allow overnight slots, but ensure there's at least 15 minutes difference
      if (endMinutes <= startMinutes) {
        endMinutes += 24 * 60; // Handle overnight slot
      }

      return (endMinutes - startMinutes) >= 1; // At least 15 minutes duration
    } catch (e) {
      debugPrint('Error validating slot timing: $e');
      return false;
    }
  }

  // Helper method to check if slot is within working hours
  bool _isSlotWithinWorkingHours(
      String slotStart, String slotEnd, String workStart, String workEnd) {
    try {
      final slotStartMinutes = SlotTime.toMinutes(slotStart) ?? 0;
      var slotEndMinutes = SlotTime.toMinutes(slotEnd) ?? 0;
      final workStartMinutes = SlotTime.toMinutes(workStart) ?? 0;
      var workEndMinutes = SlotTime.toMinutes(workEnd) ?? 0;

      // Handle overnight working hours
      if (workEndMinutes <= workStartMinutes) {
        workEndMinutes += 24 * 60;
      }

      // Handle overnight slot
      if (slotEndMinutes <= slotStartMinutes) {
        slotEndMinutes += 24 * 60;
      }

      // Check if slot is completely within working hours
      return slotStartMinutes >= workStartMinutes &&
          slotEndMinutes <= workEndMinutes;
    } catch (e) {
      debugPrint('Error checking working hours: $e');
      return false;
    }
  }

  Future<void> getSlotData() async {
    try {
      Response response = await parser.getSlotbyId(slotId);
      apiCalled = true;
      update();
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        var data = myMap['data'];
        _slotList = [];
        SlotListModel slotInfo = SlotListModel.fromJson(data);
        _slotData = slotInfo;
        dayName = dayList[_slotData.weekId as int];
        _slotList = (_slotData.slots as List<SlotsModel>)
            .map((slot) => SlotsModel(
                  startTime: SlotTime.to12Hour(slot.startTime),
                  endTime: SlotTime.to12Hour(slot.endTime),
                  available: slot.available,
                ))
            .toList();
        update();
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }

  Future<void> openTimePicker() async {
    try {
      var context = Get.context as BuildContext;
      TimeOfDay initialTime = TimeOfDay.now();
      final openMins = SlotTime.toMinutes(openTime);
      if (openMins != null) {
        initialTime = TimeOfDay(hour: openMins ~/ 60, minute: openMins % 60);
      }
      TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: initialTime,
          initialEntryMode: TimePickerEntryMode.dial,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(alwaysUse24HourFormat: false),
              child: child ?? const SizedBox.shrink(),
            );
          },
          helpText: 'Select Opening Time',
          cancelText: 'Cancel',
          confirmText: 'Select');

      if (pickedTime != null) {
        openTime = SlotTime.fromTimeOfDay(
            hour24: pickedTime.hour, minute: pickedTime.minute);
        update();
      }
    } catch (e) {
      debugPrint('Error in openTimePicker: $e');
      _showDialog(
          title: 'Error',
          message: 'Failed to select opening time. Please try again.');
    }
  }

  Future<void> setCount(String values) async {
    try {
      if (values.isNotEmpty) {
        int count = int.parse(values);
        if (count > 0 && count <= 100) {
          available = values;
          update();
        } else {
          _showDialog(
              title: 'Invalid Count',
              message: 'Slot count must be between 1 and 100.');
        }
      }
    } catch (e) {
      _showDialog(
          title: 'Invalid Input', message: 'Please enter a valid number.');
    }
  }

  Future<void> closeTimePicker() async {
    try {
      var context = Get.context as BuildContext;
      TimeOfDay initialTime = TimeOfDay.now();
      final closeMins = SlotTime.toMinutes(closeTime);
      if (closeMins != null) {
        initialTime = TimeOfDay(hour: closeMins ~/ 60, minute: closeMins % 60);
      }
      TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: initialTime,
          initialEntryMode: TimePickerEntryMode.dial,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(alwaysUse24HourFormat: false),
              child: child ?? const SizedBox.shrink(),
            );
          },
          helpText: 'Select Closing Time',
          cancelText: 'Cancel',
          confirmText: 'Select');

      if (pickedTime != null) {
        closeTime = SlotTime.fromTimeOfDay(
            hour24: pickedTime.hour, minute: pickedTime.minute);
        update();
      }
    } catch (e) {
      debugPrint('Error in closeTimePicker: $e');
      _showDialog(
          title: 'Error',
          message: 'Failed to select closing time. Please try again.');
    }
  }

  void _showDialog({required String title, required String message}) {
    Get.defaultDialog(
      title: title,
      titleStyle: TextStyle(
        fontFamily: 'bold',
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      middleText: message,
      middleTextStyle: TextStyle(
        fontFamily: 'regular',
        fontSize: 16,
        color: Colors.grey[700],
      ),
      backgroundColor: Colors.white,
      radius: 8,
      contentPadding: EdgeInsets.all(20),
      actions: [
        ElevatedButton(
          onPressed: () {
            Get.back(); // Close the dialog
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue, // Button color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), // Rounded corners
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: const Text(
            'OK',
            style: TextStyle(fontFamily: 'regular', fontSize: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  void addSlots() {
    // Basic validation
    if (openTime.isEmpty || closeTime.isEmpty) {
      _showDialog(
          title: 'Error', message: 'Please select both open and close times.');
      return;
    }

    if (available.isEmpty) {
      _showDialog(title: 'Error', message: 'Please select slot count.');
      return;
    }

    // Validate slot timing
    if (!_isValidSlotTiming(openTime, closeTime)) {
      _showDialog(
          title: 'Invalid Slot',
          message:
              'Closing time should be after opening time.');
      return;
    }

    // Validate available count
    int availableCount;
    try {
      availableCount = int.parse(available);
      if (availableCount <= 0) {
        _showDialog(
            title: 'Invalid Count',
            message: 'Available slot count must be greater than 0.');
        return;
      }
      if (availableCount > 100) {
        _showDialog(
            title: 'Invalid Count',
            message: 'Available slot count cannot exceed 100.');
        return;
      }
    } catch (e) {
      _showDialog(
          title: 'Invalid Count',
          message: 'Please enter a valid number for available slots.');
      return;
    }

    try {
      // Check for overlapping slots with existing slots
      for (int i = 0; i < _slotList.length; i++) {
        SlotsModel existingSlot = _slotList[i];
        if (existingSlot.startTime != null && existingSlot.endTime != null) {
          // Both new slot and existing slots are in 12-hour format
          if (_doSlotsOverlap(openTime, closeTime, existingSlot.startTime!,
              existingSlot.endTime!,
              slot1Is24Hour: false, slot2Is24Hour: false)) {
            _showDialog(
                title: 'Overlapping Slots',
                message:
                    'The new slot ($openTime - $closeTime) overlaps with an existing slot (${existingSlot.startTime} - ${existingSlot.endTime}). Please choose a different time.');
            return;
          }
        }
      }

      // Check for exact duplicate slots
      var exactDuplicate = _slotList.where((element) =>
          element.startTime == openTime && element.endTime == closeTime);
      if (exactDuplicate.isNotEmpty) {
        _showDialog(
            title: 'Duplicate Slot',
            message: 'This exact time slot already exists.');
        return;
      }

      // Add the new slot (always store 12-hour clock)
      final start12 = SlotTime.to12Hour(openTime);
      final end12 = SlotTime.to12Hour(closeTime);
      var param = {
        "start_time": start12,
        "end_time": end12,
        "available": available
      };

      SlotsModel newSlot = SlotsModel.fromJson(param);
      _slotList.add(newSlot);

      // Clear the input fields
      openTime = '';
      closeTime = '';
      available = '';
      availableController.clear();

      update();

      _showDialog(
          title: 'Success',
          message: 'The time slot has been added successfully.');
    } catch (e) {
      debugPrint('Error adding slot: $e');
      _showDialog(
          title: 'Error',
          message:
              'An unexpected error occurred while adding the slot. Please try again.');
    }
  }

  void onUpdateDayName(String name) {
    dayName = name;
    update();
  }

  Future<void> saveSlots() async {
    if (_slotList.isEmpty) {
      _showDialog(
          title: 'No Slots',
          message: 'Please add at least one time slot before saving.');
      return;
    }

    // Validate all slots before saving
    for (int i = 0; i < _slotList.length; i++) {
      SlotsModel slot = _slotList[i];
      if (slot.startTime == null ||
          slot.endTime == null ||
          slot.available == null) {
        _showDialog(
            title: 'Invalid Slot Data',
            message:
                'Slot ${i + 1} has missing information. Please remove and re-add this slot.');
        return;
      }
    }

    Get.dialog(
      SimpleDialog(
        children: [
          Row(
            children: [
              const SizedBox(width: 30),
              const CircularProgressIndicator(color: ThemeProvider.appColor),
              const SizedBox(width: 30),
              SizedBox(
                  child: Text(
                "Saving slots...".tr,
                style: const TextStyle(fontFamily: 'bold'),
              )),
            ],
          )
        ],
      ),
      barrierDismissible: false,
    );

    try {
      var param = {
        "uid": parser.getUID(),
        "week_id": dayList.indexOf(dayName),
        "slots": jsonEncode(_slotList.map((e) => e.toJson()).toList())
      };

      Response response = await parser.onCreateTimeSlot(param);
      Get.back();

      if (response.isSuccess) {
        Get.find<SlotController>().getList();
        _showDialog(
            title: 'Success', message: 'Slots have been saved successfully.');
        // Delay navigation to allow user to see success message
        Future.delayed(const Duration(seconds: 1), () {
          onBack();
        });
      } else if (response.statusCode == 500) {
        debugPrint(response.bodyString);
        Map<String, dynamic> myMap = response.jsonMap;
        _showDialog(
            title: 'Server Error',
            message:
                myMap['message'] ?? 'An error occurred while saving slots.');
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      Get.back();
      debugPrint('Error saving slots: $e');
      _showDialog(
          title: 'Error',
          message:
              'Failed to save slots. Please check your internet connection and try again.');
    }
    update();
  }

  Future<void> updateSlots() async {
    if (_slotList.isEmpty) {
      _showDialog(
          title: 'No Slots',
          message: 'Please add at least one time slot before updating.');
      return;
    }

    Get.dialog(
      SimpleDialog(
        children: [
          Row(
            children: [
              const SizedBox(width: 30),
              const CircularProgressIndicator(color: ThemeProvider.appColor),
              const SizedBox(width: 30),
              SizedBox(
                  child: Text(
                "Updating slots...".tr,
                style: const TextStyle(fontFamily: 'bold'),
              )),
            ],
          )
        ],
      ),
      barrierDismissible: false,
    );

    try {
      var param = {
        "id": slotId,
        "week_id": dayList.indexOf(dayName),
        "slots": jsonEncode(_slotList.map((e) => e.toJson()).toList())
      };

      Response response = await parser.onUpdateSlots(param);
      Get.back();

      if (response.isSuccess) {
        Get.find<SlotController>().getList();
        _showDialog(
            title: 'Success', message: 'Slots have been updated successfully.');
        Future.delayed(const Duration(seconds: 1), () {
          onBack();
        });
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      Get.back();
      debugPrint('Error updating slots: $e');
      _showDialog(
          title: 'Error', message: 'Failed to update slots. Please try again.');
    }
    update();
  }

  void onBack() {
    var context = Get.context as BuildContext;
    Navigator.of(context).pop(true);
  }

  void onDestroy(int index) {
    debugPrint(index.toString());
    _slotList.removeAt(index);
    update();
  }

  Future<void> getCateByIdShop() async {
    try {
      var response = await parser.getCateById();
      apiCalled = true;
      debugPrint(response.bodyString);
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        debugPrint(myMap.toString());
        _timesList = [];
        var data = myMap['data'];
        ProfileModel profileData = ProfileModel.fromJson(data);
        _profileInfo = profileData;

        if (profileInfo.timing != 'NA') {
          var times = ApiService.asList(profileInfo.timing.toString());
          times.forEach((element) {
            TimingModel datas = TimingModel.fromJson(element);
            _timesList.add(datas);
          });
        }
        update();
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }

  Future<void> getCateByIdFreelancer() async {
    try {
      var response = await parser.getIndividualById();
      apiCalled = true;
      debugPrint(response.bodyString);
      if (response.isSuccess) {
        Map<String, dynamic> myMap = response.jsonMap;
        debugPrint(myMap.toString());
        _timesList = [];
        var data = myMap['data'];
        IndividualInfoModel invidualData = IndividualInfoModel.fromJson(data);
        _individualInfo = invidualData;

        if (individualInfo.timing != 'NA') {
          var times = ApiService.asList(individualInfo.timing.toString());
          times.forEach((element) {
            TimingModel datas = TimingModel.fromJson(element);
            _timesList.add(datas);
          });
        }
      } else {
        ApiChecker.checkApi(response);
      }
      update();
    } catch (e, stack) {
      ApiChecker.onError(e, stack);
    } finally {
      apiCalled = true;
      update();
    }
  }
}
