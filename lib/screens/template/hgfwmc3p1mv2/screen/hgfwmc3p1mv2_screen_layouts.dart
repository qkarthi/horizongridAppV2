import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/screen/widget_hgfwmc3p1mv2_screen.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';

Widget buildContentSmall(bool deviceRunning, DeviceHGWC3P1MV2? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
    child: WidgetDetailsTemplateHGWC3P1MV2(
      screenType: ScreenTypeEnum.sm.index,
      deviceRunning: deviceRunning,
      deviceData: deviceData,
    ),
  );
}

Widget buildContentMedium(bool deviceRunning, DeviceHGWC3P1MV2? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGWC3P1MV2(
      screenType: ScreenTypeEnum.md.index,
      deviceRunning: deviceRunning,
      deviceData: deviceData,
    ),
  );
}

Widget buildContentLarge(bool deviceRunning, DeviceHGWC3P1MV2? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGWC3P1MV2(
      screenType: ScreenTypeEnum.lg.index,
      deviceRunning: deviceRunning,
      deviceData: deviceData,
    ),
  );
}
