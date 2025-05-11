import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/mode/scheduler/widget_scheduler.dart';
import 'package:horizon_grid_app/utils/enums.dart';

Widget buildContentSmall() {
  return SingleChildScrollView(
    child: Container(
        margin: EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 0),
        child: WidgetScheduler(screenType: ScreenTypeEnum.sm.index,
        )),
  );
}

Widget buildContentMedium() {
  return SingleChildScrollView(
    child: Container(
      margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
      child: WidgetScheduler(screenType: ScreenTypeEnum.md.index,
      ),
    ),
  );
}

Widget buildContentLarge() {
  return SingleChildScrollView(
    child: Container(
      margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
      child: WidgetScheduler(screenType: ScreenTypeEnum.lg.index,
      ),
    ),
  );
}