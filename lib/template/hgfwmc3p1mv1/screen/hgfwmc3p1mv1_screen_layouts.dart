import 'package:flutter/material.dart';
import 'package:horizon_grid_app/template/hgfwmc3p1mv1/model/hgfwmc3p1mv1.dart';
import 'package:horizon_grid_app/template/hgfwmc3p1mv1/screen/widget_hgfwmc3p1mv1_screen.dart';
import 'package:horizon_grid_app/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/utils/enums.dart';

Widget buildContentSmall(bool deviceRunning, DeviceFWMC3P1MV1? deviceData) {
  return Container(
      margin: EdgeInsets.only(left: 0, right: 0, top: 0, bottom: 0),
      child: WidgetDetailsTemplateHGFWMC3P1MV1(screenType: ScreenTypeEnum.sm.index,deviceRunning: deviceRunning,
        deviceData:deviceData,
      ));
}

Widget buildContentMedium(bool deviceRunning,  DeviceFWMC3P1MV1? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGFWMC3P1MV1(screenType: ScreenTypeEnum.md.index,deviceRunning: deviceRunning,
      deviceData:deviceData,


    ),
  );
}

Widget buildContentLarge(bool deviceRunning,  DeviceFWMC3P1MV1? deviceData) {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetDetailsTemplateHGFWMC3P1MV1(screenType: ScreenTypeEnum.lg.index,deviceRunning: deviceRunning,
      deviceData:deviceData,

    ),
  );
}