import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/screen/widget_hgfwmc3p2mv1_screen.dart';
import 'package:horizon_grid_app/utils/enums.dart';

Widget buildContentSmall(
  bool device1Running,
  bool device2Running,
  DeviceHGWC3P2MV1? deviceData,
  String applianceId,
) {
  return Container(
    margin: EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
    child: WidgetDetailsTemplateHGFWMC3P2MV1(
      screenType: ScreenTypeEnum.sm.index,
      device1Running: device1Running,
      device2Running: device2Running,
      deviceData: deviceData,
      applianceId: applianceId,
    ),
  );
}

Widget buildContentMedium(
  bool device1Running,
  bool device2Running,
  DeviceHGWC3P2MV1? deviceData,
  String applianceId,
) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGFWMC3P2MV1(
      screenType: ScreenTypeEnum.md.index,
      device1Running: device1Running,
      device2Running: device2Running,
      deviceData: deviceData,
      applianceId: applianceId,
    ),
  );
}

Widget buildContentLarge(
  bool device1Running,
  bool device2Running,
  DeviceHGWC3P2MV1? deviceData,
  String applianceId,
) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGFWMC3P2MV1(
      screenType: ScreenTypeEnum.lg.index,
      device1Running: device1Running,
      device2Running: device2Running,
      deviceData: deviceData,
      applianceId: applianceId,
    ),
  );
}
