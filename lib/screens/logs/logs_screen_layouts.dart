import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/logs/widget_logs_screen.dart';
import 'package:horizon_grid_app/utils/enums.dart';

Widget buildContentSmall(deviceId) {
  return Container(
      margin: EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 0),
      child: WidgetLogsScreen(screenType: ScreenTypeEnum.sm.index, deviceId: deviceId
      ));
}

Widget buildContentMedium(deviceId) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetLogsScreen(screenType: ScreenTypeEnum.md.index, deviceId: deviceId
    ),
  );
}

Widget buildContentLarge(deviceId) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetLogsScreen(screenType: ScreenTypeEnum.lg.index, deviceId: deviceId
    ),
  );
}