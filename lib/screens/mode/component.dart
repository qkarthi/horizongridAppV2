import 'package:flutter/material.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';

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
  return isDark ? Colors.black : Colors.white;
}

//region Cyclic Timer Pick---------------------------------------

buildCyclicPopup(context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => TimePickerForCyclic(),
  );
}

class TimePickerForCyclic extends StatefulWidget {
  const TimePickerForCyclic({super.key});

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
    _offHoursController = FixedExtentScrollController(initialItem: 00);
    _onHoursController = FixedExtentScrollController(initialItem: 00);
    _offMinutesController = FixedExtentScrollController(initialItem: 00);
    _onMinutesController = FixedExtentScrollController(initialItem: 00);
    setState(() {
      themeChangeModeData = getThemeMode();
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
      backgroundColor: isDark ? Colors.black : Colors.white,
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

  Widget offHours() {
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
                "${index + 1}",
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
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _offMinutesController,
      onSelectedItemChanged: (value) {},
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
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

  Widget onHours() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _onHoursController,
      onSelectedItemChanged: (value) {},
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 23,
        builder:
            (context, index) => Center(
              child: Text(
                "${index + 1}",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.green.shade800,
                ),
              ),
            ),
      ),
    );
  }

  Widget onMinutes() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _onMinutesController,
      onSelectedItemChanged: (value) {},
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.green.shade800,
                ),
              ),
            ),
      ),
    );
  }
}

//endregion

//region Auto Mode---------------------------------------------

buildAutoModePopup(context, Function? updateAutoMode, min, sec) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder:
        (context) =>
            AutoMode(updateAutoMode: updateAutoMode, min: min, sec: sec),
  );
}

class AutoMode extends StatefulWidget {
  const AutoMode({super.key, this.updateAutoMode, this.min, this.sec});

  final Function? updateAutoMode;
  final int? min;
  final int? sec;

  @override
  State<AutoMode> createState() => _AutoModeState();
}

class _AutoModeState extends State<AutoMode> {
  late FixedExtentScrollController _autoModeMinController;
  late FixedExtentScrollController _autoModeSecController;

  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    _autoModeMinController = FixedExtentScrollController(
      initialItem: widget.min ?? 00,
    );
    _autoModeSecController = FixedExtentScrollController(
      initialItem: widget.sec ?? 00,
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
          "Auto mode",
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
                  int selectedMin = _autoModeMinController.selectedItem;
                  int selectedSec = _autoModeSecController.selectedItem;

                  int totalSeconds = (selectedMin * 60) + selectedSec;

                  if (selectedMin == 0 && selectedSec == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Please select a delay time greater than 0.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return; // Don't proceed
                  }

                  if (totalSeconds <= 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Delay time should be greater than 10 seconds.",
                        ),
                        backgroundColor: Colors.red,
                      ),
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
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _autoModeMinController,
      onSelectedItemChanged: (value) {},
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.black,
                ),
              ),
            ),
      ),
    );
  }

  Widget autoSeconds() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _autoModeSecController,
      onSelectedItemChanged: (value) {},
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.black,
                ),
              ),
            ),
      ),
    );
  }
}

//endregion

//region Count Down Timer---------------------------

buildCountDownPopup(context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => CountDownTimer(),
  );
}

class CountDownTimer extends StatefulWidget {
  const CountDownTimer({super.key});

  @override
  State<CountDownTimer> createState() => _CountDownTimerState();
}

class _CountDownTimerState extends State<CountDownTimer> {
  late FixedExtentScrollController _countDownMinController;
  late FixedExtentScrollController _countDownSecController;
  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  bool isDark = false;

  @override
  void initState() {
    super.initState();
    _countDownMinController = FixedExtentScrollController(initialItem: 00);
    _countDownSecController = FixedExtentScrollController(initialItem: 00);
    setState(() {
      themeChangeModeData = getThemeMode();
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
      backgroundColor: isDark ? Colors.black : Colors.white,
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
                    "Min",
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
                onPressed: () {},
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
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _countDownMinController,
      onSelectedItemChanged: (value) {},
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.black,
                ),
              ),
            ),
      ),
    );
  }

  Widget countDownSeconds() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _countDownSecController,
      onSelectedItemChanged: (value) {},
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.black,
                ),
              ),
            ),
      ),
    );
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
