import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_shared_utility.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import '../../utils/shared_utility.dart';

getThemeMode() async {
  final preferenceHelper = PreferenceHelper();
  final themeMode = await preferenceHelper.getString(
    PreferenceHelper.CHANGE_THEME_MODE,
  );
  return themeMode ?? "3";
}

bool checkDark(themeChangeModeData, context) {
  var brightness = MediaQuery.of(context).platformBrightness;
  return themeChangeModeData == "1"
      ? false
      : themeChangeModeData == "2"
      ? true
      : brightness == Brightness.dark;
}

getColorForDarkTheme(isDark) {
  return isDark ? Colors.black : Colors.black;
}

//region Cyclic Timer Pick---------------------------------------

buildCyclicPopup(
  context,
  Function? updateCyclicMode,
  onHrs,
  onMin,
  offHrs,
  offMin,
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => TimePickerForCyclic(
          updateCyclicMode: updateCyclicMode,
          onHrs: onHrs,
          onMin: onMin,
          offHrs: offHrs,
          offMin: offMin,
        ),
  );
}

class TimePickerForCyclic extends StatefulWidget {
  const TimePickerForCyclic({
    super.key,
    this.updateCyclicMode,
    this.onHrs,
    this.onMin,
    this.offHrs,
    this.offMin,
  });

  final Function? updateCyclicMode;
  final int? onHrs;
  final int? onMin;
  final int? offHrs;
  final int? offMin;

  @override
  State<TimePickerForCyclic> createState() => _TimePickerForCyclicState();
}

class _TimePickerForCyclicState extends State<TimePickerForCyclic> {
  late FixedExtentScrollController _offHoursController;
  late FixedExtentScrollController _offMinutesController;
  late FixedExtentScrollController _onHoursController;
  late FixedExtentScrollController _onMinutesController;
  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    _offHoursController = FixedExtentScrollController(
      initialItem: 12 * 1000 + widget.offHrs! ?? 00,
    );
    _onHoursController = FixedExtentScrollController(
      initialItem: 12 * 1000 + widget.onHrs! ?? 00,
    );
    _offMinutesController = FixedExtentScrollController(
      initialItem: 60 * 1000 + widget.offMin! ?? 00,
    );
    _onMinutesController = FixedExtentScrollController(
      initialItem: 60 * 1000 + widget.onMin! ?? 00,
    );
    getThemeData();
  }

  void getThemeData() async {
    final result = await getThemeMode();
    setState(() {
      themeChangeModeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    isDark = checkDark(themeChangeModeData, context);
    return _buildTimePick(context);
  }

  _buildTimePick(context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: isDark ? Colors.white : Colors.white,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Text(
          "Set Cyclic",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: getColorForDarkTheme(isDark),
          ),
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 20, bottom: 10, left: 8, right: 8),
        decoration: BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            buildTitle("On Duration", getColorForDarkTheme(isDark)),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Hrs",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                  SizedBox(height: 60, width: 80, child: onHours()),
                  const SizedBox(width: 6),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, color: Colors.black),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(height: 60, width: 80, child: onMinutes()),
                  const SizedBox(width: 6),
                  Text(
                    "Min",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 25),
            buildTitle("Off Duration", getColorForDarkTheme(isDark)),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Hrs",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.red,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                  SizedBox(height: 60, width: 80, child: offHours()),
                  const SizedBox(width: 4),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, color: Colors.black),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(height: 60, width: 80, child: offMinutes()),
                  const SizedBox(width: 4),
                  Text(
                    "Min",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.red,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                  backgroundColor: Colors.grey.shade100,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Cancel",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.black,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  int selectedOnHr = _onHoursController.selectedItem % 24;
                  int selectedOffHr = _offHoursController.selectedItem % 24;
                  int selectedOnMin = _onMinutesController.selectedItem % 60;
                  int selectedOffMin = _offMinutesController.selectedItem % 60;

                  if (selectedOnHr == 0 && selectedOnMin == 0) {
                    showAppToast(
                     msg:  "Please select On Duration time greater than 0.",
                    textColor:   CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG,
                    );
                    return; // Don't proceed
                  }

                  if (selectedOffHr == 0 && selectedOffMin == 0) {
                    showAppToast(
                      msg: "Please select Off Duration time greater than 0.",
                      textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG,
                    );
                    return; // Don't proceed
                  }

                  String onHrStr = selectedOnHr.toString().padLeft(
                    2,
                    '0',
                  ); // "03"
                  String onMinStr = selectedOnMin.toString().padLeft(2, '0'); //
                  String offHrStr = selectedOffHr.toString().padLeft(
                    2,
                    '0',
                  ); // "03"
                  String offMinStr = selectedOffMin.toString().padLeft(
                    2,
                    '0',
                  ); // "07"

                  if (!(isValidDuration(
                    int.parse(onHrStr),
                    int.parse(onMinStr),
                    int.parse(offHrStr),
                    int.parse(offMinStr),
                  ))) {
                    showAppToast(
                     msg:  "Duration cannot exceed 24 hours. Please select a valid on and off duration",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG,
                    );
                    return;
                  }

                  widget.updateCyclicMode!(
                    onHrStr,
                    onMinStr,
                    offHrStr,
                    offMinStr,
                  );
                  Navigator.pop(context);
                },
                child: Text(
                  "Apply",

                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool isValidDuration(int onHrs, int onMins, int offHrs, int offMins) {
    // Convert everything to minutes
    int totalOnMinutes = (onHrs * 60) + onMins;
    int totalOffMinutes = (offHrs * 60) + offMins;

    int totalDurationMinutes = totalOnMinutes + totalOffMinutes;

    // 24 hours in minutes = 1440
    return totalDurationMinutes <= 1440;
  }

  Widget offHours() {
    return LoopTimePicker(
      controller: _offHoursController,
      isMinOrSec: false,
      textColor: Colors.red,
      items: List.generate(24, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );

    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _offHoursController,
      onSelectedItemChanged: (value) {},
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 23,
        builder:
            (context, index) => Center(
              child: Text(
                "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.red.shade800,
                ),
              ),
            ),
      ),
    );
  }

  Widget offMinutes() {
    return LoopTimePicker(
      controller: _offMinutesController,
      isMinOrSec: true,
      textColor: Colors.red,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   magnification: 1.5,
    //   controller: _offMinutesController,
    //   onSelectedItemChanged: (value) {},
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             index < 10 ? "0$index" : "$index",
    //             style: TextStyle(
    //               fontSize: 20,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.red.shade800,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }

  Widget onHours() {
    return LoopTimePicker(
      controller: _onHoursController,
      isMinOrSec: false,
      textColor: Colors.green.shade800,
      items: List.generate(24, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   controller: _onHoursController,
    //   onSelectedItemChanged: (value) {},
    //   magnification: 1.5,
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 23,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             "$index",
    //             style: TextStyle(
    //               fontSize: 20,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.green.shade800,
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
      textColor: Colors.green.shade800,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   magnification: 1.5,
    //   controller: _onMinutesController,
    //   onSelectedItemChanged: (value) {},
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             index < 10 ? "0$index" : "$index",
    //             style: TextStyle(
    //               fontSize: 20,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.green.shade800,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }
}

//endregion

//region Auto Mode---------------------------------------------

buildAutoModePopup(context, isAuto,Function? updateAutoMode, min, sec) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder:
        (context) =>
            AutoAndLastStateMode(updateAutoMode: updateAutoMode, min: min, sec: sec,isAuto: isAuto,),
  );
}

class AutoAndLastStateMode extends StatefulWidget {
  const AutoAndLastStateMode({super.key, this.updateAutoMode, this.min, this.sec, required this.isAuto});

  final Function? updateAutoMode;
  final bool? isAuto;
  final int? min;
  final int? sec;

  @override
  State<AutoAndLastStateMode> createState() => _AutoAndLastStateModeState();
}

class _AutoAndLastStateModeState extends State<AutoAndLastStateMode> {
  late FixedExtentScrollController _autoModeMinController;
  late FixedExtentScrollController _autoModeSecController;
  int selectedAutoSec=0;

  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  bool isDark = false;

  List<Widget> autoSec10SecSkipped=List.generate(60, (i) => i.toString().padLeft(2, '0')).where((s) => int.parse(s) > 9).map((e) => Text(e,
    style: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w500,
      fontFamily: AppConstants.poppinsFamily,
      color: Colors.black,
    ),
  ),)
      .toList();

  List<Widget> autoSec=List.generate(60, (i) =>  Text((i).toString().padLeft(2,'0'),
    style: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w500,
      fontFamily: AppConstants.poppinsFamily,
      color: Colors.black,
    ),
  ),)
      .toList();
  @override
  void initState() {
    super.initState();
    log(widget.min.toString());
    log(widget.sec.toString());
    _autoModeMinController = FixedExtentScrollController(
      initialItem:  widget.min! ?? 00,
    );
    _autoModeSecController = FixedExtentScrollController(
      initialItem: widget.min != null ? widget.min! <= 0? widget.sec!-10:widget.sec ?? 10: 10,
    );
    selectedAutoSec=widget.sec!;
    getThemeData();
  }

  void getThemeData() async {
    final result = await getThemeMode();
    setState(() {
      themeChangeModeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    isDark = checkDark(themeChangeModeData, context);
    return _buildTimePick(context);
  }

  _buildTimePick(context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: isDark ? Colors.white : Colors.white,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Text(
          widget.isAuto! ?"Auto mode":"Last State Mode",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22),
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 20, bottom: 10, left: 8, right: 8),
        decoration: BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            buildTitle("On Delay", getColorForDarkTheme(isDark)),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Min",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                  SizedBox(height: 60, width: 80, child: autoMin()),
                  const SizedBox(width: 4),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, color: Colors.black),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(height: 60, width: 80, child: autoSeconds()),
                  const SizedBox(width: 4),
                  Text(
                    "Sec",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                  backgroundColor: Colors.grey.shade100,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Cancel",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.black,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  // int selectedMin = _autoModeMinController.selectedItem;
                  // int selectedSec = _autoModeSecController.selectedItem;


                  int selectedMin = _autoModeMinController.selectedItem % 60;
                  int selectedSec = selectedAutoSec;
                  _autoModeSecController = FixedExtentScrollController(
                    initialItem:  selectedSec,
                  );
                  log(selectedSec.toString());
                   //selectedSec -=6;

                  int totalSeconds = (selectedMin * 60) + selectedSec;

                  if (selectedMin == 0 && selectedSec == 0) {
                    showAppToast(
                    msg:   "Please select a delay time greater than 0.",
                    textColor:   CustomColors.darkPrimaryColor,
                    bgColor:   CustomColors.containerBG,
                    );
                    return; // Don't proceed
                  }

                  if (totalSeconds < 10) {
                    showAppToast(
                     msg:  "Delay time should be greater than 10 seconds.",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG,
                    );
                    return; // Prevent apply
                  }

                  String minStr = selectedMin.toString().padLeft(
                    2,
                    '0',
                  ); // "03"
                  String secStr = selectedSec.toString().padLeft(
                    2,
                    '0',
                  ); // "07"

                  widget.updateAutoMode!(minStr, secStr);
                  Navigator.pop(context);
                },
                child: Text(
                  "Apply",

                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget autoMin() {
    return LoopTimePicker(
      controller: _autoModeMinController,
      isMinOrSec: true,
      textColor: Colors.black,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: widget.min ?? 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {
            _autoModeSecController.jumpTo(0);
        });
      },
    );

    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   controller: _autoModeMinController,
    //   onSelectedItemChanged: (value) {},
    //   magnification: 1.5,
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             index < 10 ? "0$index" : "$index",
    //             style: TextStyle(
    //               fontSize: 20,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.black,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }

  Widget autoSeconds() {

   return ListWheelScrollView.useDelegate(
      itemExtent: 50, // Height of each item
      physics: FixedExtentScrollPhysics(),
      controller: _autoModeSecController,
      onSelectedItemChanged: (index) {
        selectedAutoSec= _autoModeMinController.selectedItem >=1 ?index:index+10;
      },
      childDelegate: ListWheelChildLoopingListDelegate(
        children: setSec()
      ),
    );
    return LoopTimePicker(
      controller: _autoModeSecController,
      isMinOrSec: true,
      textColor: Colors.black,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')).where((s) => int.parse(s) > 5) // remove 1–5
          .toList(),
      // ["00", ..., "59"]
      initialIndex: widget.sec ?? 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   magnification: 1.5,
    //   controller: _autoModeSecController,
    //   onSelectedItemChanged: (value) {},
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder:
    //         (context, index) => Center(
    //           child: Text(
    //             index < 10 ? "0$index" : "$index",
    //             style: TextStyle(
    //               fontSize: 20,
    //               fontWeight: FontWeight.w500,
    //               fontFamily: AppConstants.poppinsFamily,
    //               color: Colors.black,
    //             ),
    //           ),
    //         ),
    //   ),
    // );
  }

  List<Widget>setSec(){
    try{
     return _autoModeMinController.selectedItem >= 1? autoSec : autoSec10SecSkipped;
    }catch(ex){
      return autoSec10SecSkipped;
    }
  }
}

//endregion

//region Count Down Timer---------------------------

buildCountDownPopup(context, Function? updateCountDownMode, hrs, min, type) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => CountDownTimer(
          updateCountDownMode: updateCountDownMode,
          hrs: hrs,
          min: min,
          type: type,
        ),
  );
}

class CountDownTimer extends StatefulWidget {
  const CountDownTimer({
    super.key,
    this.updateCountDownMode,
    this.min,
    this.hrs,
    this.type,
  });

  final Function? updateCountDownMode;
  final int? hrs;
  final int? min;
  final String? type;

  @override
  State<CountDownTimer> createState() => _CountDownTimerState();
}

class _CountDownTimerState extends State<CountDownTimer> {
  late FixedExtentScrollController _countDownHrController;
  late FixedExtentScrollController _countDownMinController;
  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    _countDownHrController = FixedExtentScrollController(
      initialItem: 60 * 1000 + widget.hrs! ?? 00,
    );
    _countDownMinController = FixedExtentScrollController(
      initialItem: 60 * 1000 + widget.min! ?? 00,
    );
    getThemeData();
  }

  void getThemeData() async {
    final result = await getThemeMode();
    setState(() {
      themeChangeModeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    isDark = checkDark(themeChangeModeData, context);
    return _buildTimePick(context);
  }

  _buildTimePick(context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: isDark ? Colors.white : Colors.white,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Text(
          "Count down Timer",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22),
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 20, bottom: 10, left: 8, right: 8),
        decoration: BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            buildTitle("On Duration", getColorForDarkTheme(isDark)),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Hrs",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                  SizedBox(height: 60, width: 80, child: countDownMin()),
                  const SizedBox(width: 4),
                  Text(
                    ":",
                    style: TextStyle(fontSize: 30, color: Colors.black),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(height: 60, width: 80, child: countDownSeconds()),
                  const SizedBox(width: 4),
                  Text(
                    "Min",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.green,
                      fontFamily: AppConstants.poppinsFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                  backgroundColor: Colors.grey.shade100,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Cancel",
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.black,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  int selectedHrs = _countDownHrController.selectedItem % 60;
                  int selectedMin = _countDownMinController.selectedItem % 60;

                  if (selectedHrs == 0 && selectedMin == 0) {
                    showAppToast(
                    msg:   "Please select a count down time greater than 0.",
                     textColor:  CustomColors.darkPrimaryColor,
                    bgColor:   CustomColors.containerBG,
                    );
                    return; // Don't proceed
                  }

                  String hrsStr = selectedHrs.toString().padLeft(
                    2,
                    '0',
                  ); // "03"
                  String minStr = selectedMin.toString().padLeft(
                    2,
                    '0',
                  ); // "07"

                  log(hrsStr);
                  log(minStr);

                  widget.updateCountDownMode!(hrsStr, minStr, widget.type);
                  Navigator.pop(context);
                },
                child: Text(
                  "Apply",

                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: AppConstants.poppinsFamily,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget countDownMin() {
    return LoopTimePicker(
      controller: _countDownHrController,
      isMinOrSec: true,
      textColor: Colors.black,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   controller: _countDownHrController,
    //   onSelectedItemChanged: (value) {},
    //   magnification: 1.5,
    //   physics: AlwaysScrollableScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder: (context, index) {
    //       final displayIndex = index;
    //       return Center(
    //         child: Text(
    //           displayIndex.toString(),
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

  Widget countDownSeconds() {
    return LoopTimePicker(
      controller: _countDownMinController,
      isMinOrSec: true,
      textColor: Colors.black,
      items: List.generate(60, (i) => i.toString().padLeft(2, '0')),
      // ["00", ..., "59"]
      initialIndex: 0,
      // Start at "00"
      onChanged: (index) {
        setState(() {});
      },
    );
    // return ListWheelScrollView.useDelegate(
    //   itemExtent: 45,
    //   perspective: 0.005,
    //   diameterRatio: 0.5,
    //   useMagnifier: true,
    //   magnification: 1.5,
    //   controller: _countDownMinController,
    //   onSelectedItemChanged: (value) {},
    //   physics: FixedExtentScrollPhysics(),
    //   childDelegate: ListWheelChildBuilderDelegate(
    //     childCount: 60,
    //     builder: (context, index) {
    //       final displayIndex = index;
    //       return Center(
    //         child: Text(
    //           displayIndex.toString(),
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
}

//endregion

Widget buildTitle(title, color) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    spacing: 4,
    children: [
      Icon(Icons.timer, color: color),
      Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: color,
          fontFamily: AppConstants.poppinsFamily,
        ),
      ),
    ],
  );
}

int to24Hour(int hour, int ampm) {
  return ampm == 1 ? (hour % 12) + 12 : (hour == 12 ? 0 : hour);
}

int getMinutes(int hour, int minute) => hour * 60 + minute;

String? getFirstInvalidScheduleKey(Map<String, String> allSchedules) {
  for (var entry in allSchedules.entries) {
    if (!isValidSchedule(entry.value)) {
      return entry.key; // return the key of the first invalid schedule
    }
  }
  return "0"; // all schedules are valid
}

String formatRailwayTime(BuildContext context, int hour, int minute) {
  final time = TimeOfDay(hour: hour, minute: minute);
  return time.format(context);
}

String decodeDayBits(String dayBits) {
  const List<String> dayNames = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  if (dayBits == '1111111') return 'Everyday';
  if (dayBits == '0000000') return 'None';

  List<String> selectedDays = [];

  for (int i = 0; i < dayBits.length && i < 7; i++) {
    if (dayBits[i] == '1') {
      selectedDays.add(dayNames[i]);
    }
  }

  return selectedDays.join(', ');
}
