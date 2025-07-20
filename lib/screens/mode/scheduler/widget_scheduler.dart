import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_shared_utility.dart';
import 'package:horizon_grid_app/template/model/scheduler_response.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';

import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_event.dart';
import '../../../bloc/device/device_state.dart';
import '../../../model/device/raw_dynamic_request.dart';
import '../../../service/app_constants.dart' show AppConstants;
import '../../../utils/shared_utility.dart';

class WidgetScheduler extends StatefulWidget {
  final int screenType;

  const WidgetScheduler({
    super.key,
    required this.screenType,
    this.scheduleData,
  });

  final RawDynamic? scheduleData;

  @override
  State<WidgetScheduler> createState() => _WidgetSchedulerState();
}

class _WidgetSchedulerState extends State<WidgetScheduler> {
  Map<String, String>? allSchedules = {};
  Map<String, String>? validSchedules = {};
  String? selectedSchedule;
  String? index;
  String? deviceId;
  bool? is2motor;
  String selectedMotor = 'motor1';

  int selectedONAMPM = 0;
  int selectedONMin = 00;
  int selectedONHours = 11;
  List daysName = ["S", "M", "T", "W", "T", "F", "S"];
  List<int> selectedDays = [];
  bool isDark = false;
  String themeChangeModeData = "3";
  bool? isEnabled = true;

  int selectedOFFHours = 11;
  int selectedOFFMin = 00;
  int selectedOFFAMPM = 0;

  String? deviceName1;
  String? deviceName2;

  late FixedExtentScrollController _offHoursController;
  late FixedExtentScrollController _offMinutesController;
  late FixedExtentScrollController _offAMPMController;
  late FixedExtentScrollController _onAMPMController;
  late FixedExtentScrollController _onHoursController;
  late FixedExtentScrollController _onMinutesController;

  BuildContext? deviceBlocContext;

  @override
  void initState() {
    getThemeData();
    super.initState();
    _offHoursController = FixedExtentScrollController(
      initialItem: 12 * 1000 + selectedOFFHours,
    );
    _onHoursController = FixedExtentScrollController(
      initialItem: 12 * 1000 + selectedONHours,
    );
    _offMinutesController = FixedExtentScrollController(
      initialItem: 60 * 1000 + selectedOFFMin,
    );
    _onMinutesController = FixedExtentScrollController(
      initialItem: 60 * 1000 + selectedONMin,
    );
    _offAMPMController = FixedExtentScrollController(
      initialItem: selectedOFFAMPM,
    );
    _onAMPMController = FixedExtentScrollController(
      initialItem: selectedONAMPM,
    );

    deviceId = widget.scheduleData!.data['deviceId'];
    //is2motor = widget.scheduleData!.data['is2motor'];
    deviceName1 = widget.scheduleData!.data['deviceName1'];
    deviceName2 = widget.scheduleData!.data['deviceName2'];

    if (widget.scheduleData != null) {
      allSchedules = widget.scheduleData!.data['validSchedules'];

      selectedSchedule = widget.scheduleData!.data['selectedSchedule'];
      index = widget.scheduleData!.data['index'];

      // for (var i = 0; i < allSchedules!.length; i++) {
      //   if (i != index) {
      //     validSchedules!.add(allSchedules![i]);
      //   }
      // }

      allSchedules?.forEach((key, value) {
        if (key != index.toString()) {
          // Make sure index is a String key
          validSchedules![key] = value;
        }
      });

      if (selectedSchedule != null &&
          selectedSchedule!.isNotEmpty &&
          selectedSchedule!.length == 18) {
        final parsed = decodeSchedule(selectedSchedule!);

        if (parsed["motor"] == 1) {
          selectedMotor = "motor1";
        } else {
          selectedMotor = "motor2";
        }

        isEnabled = parsed["enabled"];

        selectedONHours = parsed["onHour"] - 1;
        selectedONMin = parsed["onMin"];
        selectedONAMPM = parsed["onAMPM"];
        selectedOFFHours = parsed["offHour"] - 1;
        selectedOFFMin = parsed["offMin"];
        selectedOFFAMPM = parsed["offAMPM"];
        selectedDays = List<int>.from(parsed["days"]);

        _onHoursController = FixedExtentScrollController(
          initialItem: 12 * 1000 + selectedONHours,
        );
        _onMinutesController = FixedExtentScrollController(
          initialItem: 60 * 1000 + selectedONMin,
        );
        _onAMPMController = FixedExtentScrollController(
          initialItem: selectedONAMPM,
        );
        _offHoursController = FixedExtentScrollController(
          initialItem: 12 * 1000 + selectedOFFHours,
        );
        _offMinutesController = FixedExtentScrollController(
          initialItem: 60 * 1000 + selectedOFFMin,
        );
        _offAMPMController = FixedExtentScrollController(
          initialItem: selectedOFFAMPM,
        );
      }
    }
  }

  Map<String, dynamic> decodeSchedule(String data) {
    int onHour24 = int.parse(data.substring(3, 5));
    int offHour24 = int.parse(data.substring(7, 9));

    return {
      "enabled": data[1] == "1",
      "motor": data[2] == "1" ? 1 : 2,
      "onHour": onHour24 % 12 == 0 ? 12 : onHour24 % 12,
      "onMin": int.parse(data.substring(5, 7)),
      "onAMPM": onHour24 >= 12 ? 1 : 0, // 1 = PM, 0 = AM
      "offHour": offHour24 % 12 == 0 ? 12 : offHour24 % 12,
      "offMin": int.parse(data.substring(9, 11)),
      "offAMPM": offHour24 >= 12 ? 1 : 0,
      "days":
          data
              .substring(11, 18)
              .split('')
              .asMap()
              .entries
              .where((e) => e.value == '1')
              .map((e) => e.key)
              .toList(),
    };
  }

  Map<String, dynamic> decodeScheduleWithout24HR(String data) {
    int onHour24 = int.parse(data.substring(3, 5));
    int offHour24 = int.parse(data.substring(7, 9));

    return {
      "enabled": data[1] == "1",
      "motor": data[2] == "1" ? 1 : 2,
      "onHour": int.parse(data.substring(3, 5)),
      "onMin": int.parse(data.substring(5, 7)),
      "onAMPM": onHour24 >= 12 ? 1 : 0, // 1 = PM, 0 = AM
      "offHour": int.parse(data.substring(7, 9)),
      "offMin": int.parse(data.substring(9, 11)),
      "offAMPM": offHour24 >= 12 ? 1 : 0,
      "days":
          data
              .substring(11, 18)
              .split('')
              .asMap()
              .entries
              .where((e) => e.value == '1')
              .map((e) => e.key)
              .toList(),
    };
  }

  @override
  void dispose() {
    _offHoursController.dispose();
    _offMinutesController.dispose();
    _offAMPMController.dispose();
    _onAMPMController.dispose();
    _onHoursController.dispose();
    _onMinutesController.dispose();
    super.dispose();
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );

    setState(() {
      themeChangeModeData = themeMode ?? "3";
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        listenerDevice(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return buildContent(context);
      },
    );
  }

  listenerDevice(context, state) async {
    if (state is UpdateSharedScopeLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is UpdateSharedScopeErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is UpdateSharedScopeLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));

      if (state.returnResp.data['process'] == "Sub") {
        Fluttertoast.showToast(msg: "Schedule Updated Successfully");

        await Future.delayed(Duration(seconds: 1), () {
          Navigator.pop(context, true);
        });
      } else if (state.returnResp.data['process'] == "Del") {
        Fluttertoast.showToast(msg: "Schedule Deleted Successfully");

        await Future.delayed(Duration(seconds: 1), () {
          Navigator.pop(context, true);
        });
      }
    }
  }

  Widget buildContent(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return Container(child: scheduler());
  }

  Widget scheduler() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 25,
      children: [
        SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RadioMenuButton(
              groupValue: selectedMotor,
              onChanged: (value) {
                setState(() {
                  selectedMotor = value!;
                });
              },
              value: 'motor1',
              child: Text(
                deviceName1 ?? "",
                style: TextStyle(
                  fontFamily: AppConstants.poppinsFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            if (is2motor == true)
              RadioMenuButton(
                groupValue: selectedMotor,
                onChanged: (value) {
                  setState(() {
                    selectedMotor = value!;
                  });
                },
                value: 'motor2',
                child: Text(
                  deviceName2 ?? "",
                  style: TextStyle(
                    fontFamily: AppConstants.poppinsFamily,
                    fontWeight: FontWeight.w500,
                    fontSize: 24,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),

            // Container(
            //   padding: EdgeInsets.only(
            //     top: 3,
            //     bottom: 3,
            //     left: 8,
            //     right: 8,
            //   ),
            //   margin: EdgeInsets.only(left: 8),
            //   decoration: BoxDecoration(
            //     borderRadius: BorderRadius.circular(5),
            //     color: Colors.green.shade50,
            //   ),
            //   child: Text(
            //     "Running",
            //     style: TextStyle(
            //       fontFamily: AppConstants.poppinsFamily,
            //       fontWeight: FontWeight.w600,
            //       fontSize: 10,
            //       color: isDark ? Colors.white : Colors.green.shade800,
            //     ),
            //   ),
            // ),
          ],
        ),
        pickONTime(),
        pickOFFTime(),
        selectedWeekDays(),
        if (selectedSchedule != null && selectedSchedule!.isNotEmpty)
          deleteButton(),
        submitButton(),
        SizedBox(height: 25),
      ],
    );
  }

  Widget buildArrowPicker(
    Widget picker,
    Color color,
    FixedExtentScrollController controller,
  ) {
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            log(controller.selectedItem.toString());
            controller.jumpToItem(controller.selectedItem + 1);
          },
          child: Icon(Icons.keyboard_arrow_up, color: color),
        ),
        SizedBox(height: 60, width: 80, child: picker),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            controller.jumpToItem(controller.selectedItem - 1);
          },
          child: Icon(Icons.keyboard_arrow_down, color: color),
        ),
      ],
    );
  }

  String encodeSchedule({
    required bool enabled,
    required int motor, // 1 or 2
    required int onHour, // 1-12
    required int onMin,
    required int onAMPM, // 0=AM, 1=PM
    required int offHour,
    required int offMin,
    required int offAMPM,
    required List<int> selectedDays, // 0=Sun ... 6=Sat
  }) {
    // Convert to 24-hour format
    int onHr24 = onAMPM == 1 ? (onHour % 12) + 12 : (onHour == 12 ? 0 : onHour);
    int offHr24 =
        offAMPM == 1 ? (offHour % 12) + 12 : (offHour == 12 ? 0 : offHour);

    String onHrStr = onHr24.toString().padLeft(2, '0');
    String onMinStr = onMin.toString().padLeft(2, '0');
    String offHrStr = offHr24.toString().padLeft(2, '0');
    String offMinStr = offMin.toString().padLeft(2, '0');
    String dayBits =
        List.generate(7, (i) => selectedDays.contains(i) ? '1' : '0').join();

    return 'z${enabled ? '1' : '0'}${motor == 1 ? '1' : '2'}$onHrStr$onMinStr$offHrStr$offMinStr$dayBits';
  }

  // bool validateNewSchedule({
  //   required String newSchedule,
  //   required List<String> existingSchedules,
  // }) {
  //   final newData = decodeScheduleWithout24HR(newSchedule);
  //   final newDays = List<int>.from(newData["days"]);
  //
  //   // final newOnTime = getMinutes(
  //   //   to24Hour(newData["onHour"], newData["onAMPM"]),
  //   //   newData["onMin"],
  //   // );
  //   //
  //   // final newOffTime = getMinutes(
  //   //   to24Hour(newData["offHour"], newData["offAMPM"]),
  //   //   newData["offMin"],
  //   // );
  //
  //   final newOnTime = getMinutes(newData["onHour"], newData["onMin"]);
  //   final newOffTime = getMinutes(newData["offHour"], newData["offMin"]);
  //
  //   log(newOnTime.toString());
  //
  //   log(newOffTime.toString());
  //
  //   // ✅ C1: onTime should be less than offTime
  //   if (newOnTime >= newOffTime) return false;
  //
  //   for (var scheduleStr in existingSchedules) {
  //     if (scheduleStr == newSchedule) continue; // skip same or disabled
  //     // if (scheduleStr == newSchedule || scheduleStr[1] != '1') continue; // skip same or disabled
  //
  //     final existing = decodeScheduleWithout24HR(scheduleStr);
  //     final existingDays = List<int>.from(existing["days"]);
  //
  //     // ✅ C2: Check day overlap
  //     final clashDays = newDays.where((d) => existingDays.contains(d)).toList();
  //     if (clashDays.isEmpty) continue;
  //
  //     // final existingOnTime = getMinutes(
  //     //   to24Hour(existing["onHour"], existing["onAMPM"]),
  //     //   existing["onMin"],
  //     // );
  //     // final existingOffTime = getMinutes(
  //     //   to24Hour(existing["offHour"], existing["offAMPM"]),
  //     //   existing["offMin"],
  //     // );
  //
  //     final existingOnTime = getMinutes(existing["onHour"], existing["onMin"]);
  //     final existingOffTime = getMinutes(
  //       existing["offHour"],
  //       existing["offMin"],
  //     );
  //
  //     log(existingOnTime.toString());
  //     log(existingOffTime.toString());
  //
  //     // // ✅ C3: Check containment
  //     // if ((newOnTime >= existingOnTime && newOffTime <= existingOffTime)) {
  //     //   log("dfdddfffff");
  //     //   return false;
  //     // }
  //
  //     // ✅ C3: Only fail if newOnTime is within or after existingOnTime
  //     //       and newOffTime is not fully within existingOffTime
  //     // if (newOnTime >= existingOnTime && newOffTime <= existingOffTime) {
  //     //   return false;
  //     // }
  //
  //     final isOverlapping =
  //         newOnTime < existingOffTime && newOffTime > existingOnTime;
  //     if (isOverlapping) return false;
  //   }
  //
  //   return true;
  // }

  bool validateNewSchedule({
    required String newSchedule,
    required Map<String, String> existingSchedules,
  }) {
    final newData = decodeScheduleWithout24HR(newSchedule);
    final newDays = List<int>.from(newData["days"]);

    final newOnTime = getMinutes(newData["onHour"], newData["onMin"]);
    final newOffTime = getMinutes(newData["offHour"], newData["offMin"]);

    log(newOnTime.toString());
    log(newOffTime.toString());

    // ✅ C1: onTime should be less than offTime
    if (newOnTime >= newOffTime) return false;

    for (var entry in existingSchedules.entries) {
      final scheduleStr = entry.value;

      if (scheduleStr == newSchedule) continue; // skip same or disabled

      final existing = decodeScheduleWithout24HR(scheduleStr);
      final existingDays = List<int>.from(existing["days"]);

      // ✅ C2: Check day overlap
      final clashDays = newDays.where((d) => existingDays.contains(d)).toList();
      if (clashDays.isEmpty) continue;

      final existingOnTime = getMinutes(existing["onHour"], existing["onMin"]);
      final existingOffTime = getMinutes(
        existing["offHour"],
        existing["offMin"],
      );

      log(existingOnTime.toString());
      log(existingOffTime.toString());

      // ✅ C3: Check overlapping
      final isOverlapping =
          newOnTime < existingOffTime && newOffTime > existingOnTime;
      if (isOverlapping) return false;
    }

    return true;
  }

  int to24Hour(int hour, int ampm) {
    return ampm == 1 ? (hour % 12) + 12 : (hour == 12 ? 0 : hour);
  }

  int getMinutes(int hour, int minute) => hour * 60 + minute;

  Widget deleteButton() {
    return InkWell(
      onTap: () {
        _showEnableDisableDialog(context);
      },
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: CustomColors.redColor,
        ),
        child: Center(
          child: const Text(
            "Delete",
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget submitButton() {
    return InkWell(
      onTap: () {
        log(_onHoursController.selectedItem.toString());
        log(selectedONHours.toString());

        if (selectedDays!.isEmpty) {
          toastMessage(
            "select the days to continue",
            CustomColors.darkPrimaryColor,
            CustomColors.containerBG,
          );
          return;
        }

        String encodedString = encodeSchedule(
          enabled: isEnabled!,
          motor: selectedMotor == "motor1" ? 1 : 2,
          onHour: selectedONHours + 1,
          onMin: selectedONMin,
          onAMPM: selectedONAMPM,
          offHour: selectedOFFHours + 1,
          offMin: selectedOFFMin,
          offAMPM: selectedOFFAMPM,
          selectedDays: selectedDays,
        );

        log(encodedString.toString());

        bool isValid = validateNewSchedule(
          newSchedule: encodedString,
          existingSchedules: validSchedules!, // Map<String, String>
        );

        if (!isValid) {
          toastMessage(
            "Invalid schedule! Check time or overlapping days.",
            CustomColors.darkPrimaryColor,
            CustomColors.containerBG,
          );
          return;
        }

        RawDynamic request = RawDynamic(data: {index!: encodedString});

        RawDynamic returnRequest = RawDynamic(
          data: {'type': index, 'process': "Sub"},
        );

        BlocProvider.of<DeviceBloc>(
          deviceBlocContext!,
        ).add(UpdateSharedScopeEvent(request, deviceId!, returnRequest));
      },
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: CustomColors.darkPrimaryColor,
        ),
        child: Center(
          child: const Text(
            "Submit",
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _showEnableDisableDialog(
    BuildContext context,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Container(
            child: buildDialog(
              context,
              icon: Icons.power_settings_new,
              iconColor: Colors.green,
              title: 'Delete Schedule?',
              message: 'Are you sure you want to delete the schedule?',
              confirmText: 'Confirm',
              cancelText: 'Cancel',
              onConfirm: () async {
                Navigator.of(context).pop();
                RawDynamic request = RawDynamic(
                  data: {index!: "z00000000000000000"},
                );

                RawDynamic returnRequest = RawDynamic(
                  data: {'type': index, 'process': "Del"},
                );

                BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
                  UpdateSharedScopeEvent(request, deviceId!, returnRequest),
                );
              },
              onCancel: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Schedule remains same'),
                    duration: Duration(milliseconds: 750),
                  ),
                );
              },
            ),
          ),
    );
  }

  AlertDialog buildDialog(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String confirmText,
    required String cancelText,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: Colors.white,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Colors.white,
        ),
        child: Column(
          children: [
            // Icon(icon, color: iconColor, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
        decoration: BoxDecoration(color: Colors.white),
        child: Text(message, textAlign: TextAlign.center),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        Container(
          padding: EdgeInsets.only(top: 10, bottom: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: iconColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onConfirm,
                child: Text(confirmText),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onCancel,
                child: Text(cancelText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  //OFF Widgets
  Widget pickOFFTime() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.only(top: 8, bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              children: [
                const Text(
                  "Select Motor OFF Time",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppConstants.poppinsFamily,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildArrowPicker(
                      offHours(),
                      Colors.red,
                      _offHoursController,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      ":",
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    buildArrowPicker(
                      offMinutes(),
                      Colors.red,
                      _offMinutesController,
                    ),
                    const SizedBox(width: 16),
                    buildArrowPicker(offAmPm(), Colors.red, _offAMPMController),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget offHours() {
    return LoopTimePicker(
      controller: _offHoursController,
      isMinOrSec: false,
      textColor: Colors.red,
      items: List.generate(12, (i) => i.toString().padLeft(2, '0')), // ["00", ..., "59"]
      initialIndex: 0, // Start at "00"
      onChanged: (index) {
        setState(() {
          selectedOFFHours = index ;
        });
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   controller: _offHoursController,
    //   onSelectedItemChanged: (value) {
    //     setState(() {
    //       selectedOFFHours = value;
    //     });
    //   },
    //   magnification: 1.5,
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 12,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             "${index + 1}",
    //             style: TextStyle(
    //               fontSize: 21,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //
    //               color: Colors.red,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }

  Widget offMinutes() {
    return LoopTimePicker(
      controller: _offMinutesController,
      isMinOrSec: true,
      textColor: Colors.red,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')), // ["00", ..., "59"]
      initialIndex: 0, // Start at "00"
      onChanged: (index) {
        setState(() {
          selectedOFFMin = index ;
        });
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   magnification: 1.5,
    //   controller: _offMinutesController,
    //   onSelectedItemChanged: (value) {
    //     setState(() {
    //       selectedOFFMin = value;
    //     });
    //   },
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder: (context, index) {
    //       final displayIndex = index;
    //       return Center(
    //         child: Text(
    //           displayIndex.toString().padLeft(2, '0'),
    //           style: const TextStyle(
    //             fontSize: 20,
    //             fontWeight: FontWeight.w500,
    //             fontFamily: AppConstants.poppinsFamily,
    //             color: Colors.black,
    //           ),
    //         ),
    //       );
    //     },
    //   ),
    // );
  }

  Widget offAmPm() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _offAMPMController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedOFFAMPM = value;
        });
      },
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 2,
        builder:
            (context, index) => Center(
              child: Text(
                index == 0 ? "AM" : "PM",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.red,
                ),
              ),
            ),
      ),
    );
  }

  //ON Widgets

  Widget  pickONTime() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.only(top: 8, bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              children: [
                const Text(
                  "Select Motor ON Time",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppConstants.poppinsFamily,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildArrowPicker(
                      onHours(),
                      Colors.green,
                      _onHoursController,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      ":",
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    buildArrowPicker(
                      onMinutes(),
                      Colors.green,
                      _onMinutesController,
                    ),
                    const SizedBox(width: 16),
                    buildArrowPicker(onAmPm(), Colors.green, _onAMPMController),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget onHours() {
    return LoopTimePicker(
      controller: _onHoursController,
      isMinOrSec: false,
      textColor: Colors.green,
      items: List.generate(12, (i) => i.toString().padLeft(2, '0')), // ["00", ..., "59"]
      initialIndex: 0, // Start at "00"
      onChanged: (index) {
        setState(() {
          selectedONHours = index ;
        });
      },
    );

    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   controller: _onHoursController,
    //   onSelectedItemChanged: (value) {
    //     setState(() {
    //       selectedONHours = value;
    //     });
    //   },
    //   magnification: 1.5,
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 12,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             "${index + 1}",
    //             style: TextStyle(
    //               fontSize: 21,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.green,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }

  Widget onMinutes() {
    return LoopTimePicker(
      controller: _onMinutesController,
      isMinOrSec: true,
      textColor: Colors.green,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')), // ["00", ..., "59"]
      initialIndex: 0, // Start at "00"
      onChanged: (index) {
        setState(() {
          selectedONMin = index ;
        });
      },
    );
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _onMinutesController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedOFFMin = value ;
        });
      },
      physics: AlwaysScrollableScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder: (context, index) {
          final displayIndex = index;
          return Center(
            child: Text(
              displayIndex.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.poppinsFamily,
                color: Colors.black,
              ),
            ),
          );
        },
      ),
    );

  }

  Widget onAmPm() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _onAMPMController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedONAMPM = value;
        });
      },
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 2,
        builder:
            (context, index) => Center(
              child: Text(
                index == 0 ? "AM" : "PM",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,

                  color: Colors.green,
                ),
              ),
            ),
      ),
    );
  }

  Widget selectedWeekDays() {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? CustomColors.darkPrimaryColor : Colors.white,

        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 1,
          color: isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade100,
        ),
      ),
      child: Column(
        children: [
          Text(
            "Select days",
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: isDark ? Colors.white : Colors.grey.shade500,
            ),
          ),
          SizedBox(height: 15),
          selectDays(),
          SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget selectDays() {
    return Wrap(
      runSpacing: 10,
      spacing: 15,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: weekDays(),
    );
  }

  List<Widget> weekDays() {
    List<Widget> days = [
      for (int i = 0; i < 7; i++)
        GestureDetector(
          onTap: () {
            if (selectedDays.contains(i)) {
              selectedDays.removeWhere((element) => element == i);
            } else {
              selectedDays.add(i);
            }
            setState(() {
              selectedDays;
            });
          },
          child: Container(
            height: 33,
            width: 33,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  selectedDays.contains(i) ? Colors.blue : Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade200, width: 0.5),
            ),
            child: Text(
              daysName[i],
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.poppinsFamily,
                fontSize: 18,
                color: selectedDays.contains(i) ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
    ];
    return days;
  }
}
