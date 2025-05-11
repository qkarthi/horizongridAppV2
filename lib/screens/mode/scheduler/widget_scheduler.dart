import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';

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
    _offHoursController = FixedExtentScrollController(initialItem: selectedOFFHours);
    _onHoursController = FixedExtentScrollController(initialItem: selectedONHours);
    _offMinutesController = FixedExtentScrollController(initialItem: selectedOFFMin);
    _onMinutesController = FixedExtentScrollController(initialItem: selectedONMin);
    _offAMPMController = FixedExtentScrollController(initialItem: selectedOFFAMPM);
    _onAMPMController = FixedExtentScrollController(initialItem: selectedONAMPM);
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             RadioMenuButton(
              groupValue: 0,
              onChanged: (value){
              },
              value: 0,
              child: Text(
                "Motor 1",
                style: TextStyle(
                  fontFamily: AppConstants.poppinsFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 25,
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
        selectedWeekDays(),
        pickONTime(),
        pickOFFTime(),
        elevatedButton(
                () {
            },
            "Submit",
          20,
            isDark?Colors.white:CustomColors.primaryColor,
            isDark?Colors.black:Colors.white
        ),

      ],
    );
  }

  Widget buildArrowPicker(Widget picker,FixedExtentScrollController controller) {
    return Column(
      children: [
        GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: (){
              log(controller.selectedItem.toString());
              controller.jumpToItem(controller.selectedItem+1);
            },
            child: const Icon(Icons.keyboard_arrow_up, color: Colors.white70)),
        SizedBox(height: 60, width: 80, child: picker),
        GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: (){
              controller.jumpToItem(controller.selectedItem-1);
            },
            child: const Icon(Icons.keyboard_arrow_down, color: Colors.white70)),
      ],
    );
  }


  //OFF Widgets
  Widget pickOFFTime() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red[500],
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 3),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                "Select Motor OFF Time",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  buildArrowPicker(offHours(),_offHoursController),
                  const SizedBox(width: 4),
                  Text(":", style: TextStyle(fontSize: 30, color: Colors.white)),
                  const SizedBox(width: 4),
                  buildArrowPicker(offMinutes(),_offMinutesController),
                  const SizedBox(width: 16),
                  buildArrowPicker(offAmPm(),_offAMPMController),
                ],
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
      onSelectedItemChanged: (value) {
        setState(() {
          selectedOFFHours=value;
        });
      },
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 12,
        builder: (context, index) => Center(
          child: Text(
            "${index + 1}",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,

              color: Colors.white,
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
        builder: (context, index) => Center(
          child: Text(
            index < 10 ? "0$index" : "$index",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color:  Colors.white,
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
        builder: (context, index) => Center(
          child: Text(
            index == 0 ? "AM" : "PM",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color:  Colors.white,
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
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green[500],
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 3),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                "Select Motor ON Time",
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  buildArrowPicker(onHours(),_onHoursController),
                  const SizedBox(width: 4),
                  Text(":", style: TextStyle(fontSize: 30, color: Colors.white)),
                  const SizedBox(width: 4),
                  buildArrowPicker(onMinutes(),_onMinutesController),
                  const SizedBox(width: 16),
                  buildArrowPicker(onAmPm(),_onAMPMController),
                ],
              ),
            ],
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
          selectedONHours=value;
        });
      },
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 12,
        builder: (context, index) => Center(
          child: Text(
            "${index + 1}",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color:  Colors.white ,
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
        builder: (context, index) => Center(
          child: Text(
            index < 10 ? "0$index" : "$index",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,

              color:  Colors.white,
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
        builder: (context, index) => Center(
          child: Text(
            index == 0 ? "AM" : "PM",
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,

              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget selectedWeekDays() {
    return Container(
      padding: EdgeInsets.all(10),
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 1, color: Colors.grey.shade300),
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
          onTap: (){
            if(selectedDays.contains(i)){
                selectedDays.removeWhere((element) => element ==i);
            }else{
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
              color: selectedDays.contains(i)?Colors.blue:Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade200, width: 0.5),
            ),
            child: Text(
              daysName[i],
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.poppinsFamily,
                fontSize: 18,
                color: selectedDays.contains(i)?Colors.white:Colors.black,
              ),
            ),
          ),
        ),
    ];
    return days;
  }
}
