import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';

import '../../../service/app_constants.dart' show AppConstants;

class WidgetScheduler extends StatefulWidget {
  final int screenType;

  const WidgetScheduler({super.key, required this.screenType});

  @override
  State<WidgetScheduler> createState() => _WidgetSchedulerState();
}

class _WidgetSchedulerState extends State<WidgetScheduler> {
  int selectedONAMPM = 2;
  int selectedONMin = 45;
  int selectedONHours = 6;
  List daysName = ["S", "M", "T", "W", "T", "F", "S"];
  List selectedDays = [];
  bool isDark = false;
  String themeChangeModeData = "3";

  int selectedOFFHours = 5;
  int selectedOFFMin = 45;
  int selectedOFFAMPM = 0;

  late FixedExtentScrollController _offHoursController;
  late FixedExtentScrollController _offMinutesController;
  late FixedExtentScrollController _offAMPMController;
  late FixedExtentScrollController _onAMPMController;
  late FixedExtentScrollController _onHoursController;
  late FixedExtentScrollController _onMinutesController;

  @override
  void initState() {
    getThemeData();
    super.initState();
    _offHoursController = FixedExtentScrollController(
      initialItem: selectedOFFHours,
    );
    _onHoursController = FixedExtentScrollController(
      initialItem: selectedONHours,
    );
    _offMinutesController = FixedExtentScrollController(
      initialItem: selectedOFFMin,
    );
    _onMinutesController = FixedExtentScrollController(
      initialItem: selectedONMin,
    );
    _offAMPMController = FixedExtentScrollController(
      initialItem: selectedOFFAMPM,
    );
    _onAMPMController = FixedExtentScrollController(
      initialItem: selectedONAMPM,
    );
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
              groupValue: 0,
              onChanged: (value) {},
              value: 0,
              child: Text(
                "Motor 1",
                style: TextStyle(
                  fontFamily: AppConstants.poppinsFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            RadioMenuButton(
              groupValue: 0,
              onChanged: (value) {},
              value: 1,
              child: Text(
                "Motor 2",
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
        SizedBox(height: 5),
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
          child:  Icon(Icons.keyboard_arrow_up, color: color),
        ),
        SizedBox(height: 60, width: 80, child: picker),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            controller.jumpToItem(controller.selectedItem - 1);
          },
          child:  Icon(Icons.keyboard_arrow_down, color: color),
        ),
      ],
    );
  }

  Widget submitButton() {
    return InkWell(
      onTap: () {},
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

  //OFF Widgets
  Widget pickOFFTime() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.only(top: 8,bottom: 8),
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
                    buildArrowPicker(offHours(),Colors.red, _offHoursController),
                    const SizedBox(width: 4),
                    Text(
                      ":",
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    buildArrowPicker(offMinutes(),Colors.red, _offMinutesController),
                    const SizedBox(width: 16),
                    buildArrowPicker(offAmPm(), Colors.red,_offAMPMController),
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
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _offHoursController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedOFFHours = value;
        });
      },
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 12,
        builder:
            (context, index) => Center(
              child: Text(
                "${index + 1}",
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

  Widget offMinutes() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _offMinutesController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedOFFMin = value;
        });
      },
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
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

  Widget pickONTime() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.only(top: 8,bottom: 8),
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
                    buildArrowPicker(onHours(),Colors.green, _onHoursController),
                    const SizedBox(width: 4),
                    Text(
                      ":",
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    buildArrowPicker(onMinutes(),Colors.green, _onMinutesController),
                    const SizedBox(width: 16),
                    buildArrowPicker(onAmPm(),Colors.green, _onAMPMController),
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
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      controller: _onHoursController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedONHours = value;
        });
      },
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 12,
        builder:
            (context, index) => Center(
              child: Text(
                "${index + 1}",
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

  Widget onMinutes() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 0.5,
      useMagnifier: true,
      magnification: 1.5,
      controller: _onMinutesController,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedONMin = value;
        });
      },
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Center(
              child: Text(
                index < 10 ? "0$index" : "$index",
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
        border: Border.all(width: 1,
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
