import 'package:flutter/material.dart';
import 'package:horizon_grid_app/service/app_constants.dart';

bool isValidSchedule(String raw) {
  if (!raw.startsWith("z") || raw.length < 18) return false;

  final onHour = int.tryParse(raw.substring(3, 5)) ?? 0;
  final onMin = int.tryParse(raw.substring(5, 7)) ?? 0;
  final offHour = int.tryParse(raw.substring(7, 9)) ?? 0;
  final offMin = int.tryParse(raw.substring(9, 11)) ?? 0;

  final dayBits = raw.substring(11, 18); // SMTWTFS

  final isTimeValid =
  !(onHour == 0 && onMin == 0 && offHour == 0 && offMin == 0);
  final isDayValid = dayBits.contains('1'); // at least one day selected

  return isTimeValid && isDayValid;
}


class LoopTimePicker extends StatelessWidget {
  final FixedExtentScrollController controller;
  final List<String> items;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  final double itemExtent;
  final double? height;
  final Color textColor;
  final bool isMinOrSec;

  const LoopTimePicker({
    super.key,
    required this.controller,
    required this.items,
    required this.initialIndex,
    required this.onChanged,
    this.itemExtent = 45,
    this.height, required this.textColor, required this.isMinOrSec,
  });

  @override
  Widget build(BuildContext context) {
    // final controller = FixedExtentScrollController(
    //   initialItem: items.length * 1000 + initialIndex,
    // );

    return SizedBox(
      height: height ?? 150,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: itemExtent,
        diameterRatio: 1.2,
        perspective: 0.005,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          final realIndex = index % items.length;
          onChanged(realIndex);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: 100000, // large number to simulate infinite
          builder: (context, index) {
            final displayIndex = items[index % items.length];
            return Center(
              child:  Text(
               isMinOrSec?displayIndex: displayIndex,
                style:  TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: textColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LoopTimePickerScheduler extends StatelessWidget {
  final FixedExtentScrollController controller;
  final List<String> items;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  final double itemExtent;
  final double? height;
  final Color textColor;
  final bool isMinOrSec;

  const LoopTimePickerScheduler({
    super.key,
    required this.controller,
    required this.items,
    required this.initialIndex,
    required this.onChanged,
    this.itemExtent = 45,
    this.height, required this.textColor, required this.isMinOrSec,
  });

  @override
  Widget build(BuildContext context) {
    // final controller = FixedExtentScrollController(
    //   initialItem: items.length * 1000 + initialIndex,
    // );

    return SizedBox(
      height: height ?? 150,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: itemExtent,
        diameterRatio: 1.2,
        perspective: 0.005,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          final realIndex = index % items.length;
          onChanged(realIndex);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: 100000, // large number to simulate infinite
          builder: (context, index) {
            final displayIndex = items[index % items.length];
            return Center(
              child:  Text(
                isMinOrSec?displayIndex.toString().padLeft(2, '0'): (int.parse(displayIndex)+1).toString().padLeft(2, '0'),
                style:  TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: textColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
