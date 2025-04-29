

import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/device/device_details/widget_device_details.dart';
import 'package:horizon_grid_app/utils/enums.dart';

import '../../../model/device/device_list_response.dart';

Widget buildContentSmall(bool deviceRunning,websocketSingleton, DeviceDetailsListModel? deviceData,connectivity) {
  return Container(
      margin: EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
      child: WidgetDeviceDetails(screenType: ScreenTypeEnum.sm.index,deviceRunning: deviceRunning,
      websocketSingleton: websocketSingleton, deviceData:deviceData,
        connectivity: connectivity,

      ));
}

Widget buildContentMedium(bool deviceRunning,websocketSingleton,  DeviceDetailsListModel? deviceData,connectivity) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDeviceDetails(screenType: ScreenTypeEnum.md.index,deviceRunning: deviceRunning,
      websocketSingleton: websocketSingleton, deviceData:deviceData,
      connectivity: connectivity,


    ),
  );
}

Widget buildContentLarge(bool deviceRunning,websocketSingleton,  DeviceDetailsListModel? deviceData,connectivity) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDeviceDetails(screenType: ScreenTypeEnum.lg.index,deviceRunning: deviceRunning,
      websocketSingleton: websocketSingleton, deviceData:deviceData,
      connectivity: connectivity,

    ),
  );
}