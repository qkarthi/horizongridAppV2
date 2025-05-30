import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_list/widget_scheduler_list.dart';

import '../../../model/device/device_list_response.dart';
import '../../../utils/enums.dart';

Widget buildContentSmall(DeviceDetailsListModel? deviceData) {
  return Container(
      margin: EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 0),
      child: WidgetSchedulerList(screenType: ScreenTypeEnum.sm.index, deviceData : deviceData
      ));
}

Widget buildContentMedium(DeviceDetailsListModel? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetSchedulerList(screenType: ScreenTypeEnum.md.index, deviceData : deviceData
    ),
  );
}

Widget buildContentLarge(DeviceDetailsListModel? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetSchedulerList(screenType: ScreenTypeEnum.lg.index, deviceData : deviceData
    ),
  );
}