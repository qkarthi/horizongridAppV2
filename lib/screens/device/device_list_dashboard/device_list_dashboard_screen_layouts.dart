import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/device/device_list_dashboard/widget_device_list_dashboard_screen.dart';

import '../../../utils/enums.dart';
import '../../../utils/media_query.dart';

Widget buildContentSmall() {
  return SingleChildScrollView(
    physics: AlwaysScrollableScrollPhysics(),
      child: Container(
          margin: EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
          child: WidgetDeviceListDashboardScreen(screenType: ScreenTypeEnum.sm.index)));
}

Widget buildContentMedium() {
  return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),

      child: Container(
        margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
        child: WidgetDeviceListDashboardScreen(screenType: ScreenTypeEnum.md.index),
      ));
}

Widget buildContentLarge() {
  return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Container(
        margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
        child: WidgetDeviceListDashboardScreen(screenType: ScreenTypeEnum.lg.index),
      ));
}