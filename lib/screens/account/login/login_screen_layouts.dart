import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/account/login/widget_login_screen.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/media_query.dart';

Widget buildContentSmall() {
  return SingleChildScrollView(
      child: Container(
          margin: EdgeInsets.only(left: MediaScreenMethod().width * 0.02, right: MediaScreenMethod().width * 0.02, top: 0, bottom: 0),
          child: WidgetLoginScreen(screenType: ScreenTypeEnum.sm.index)));
}

Widget buildContentMedium() {
  return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
        child: WidgetLoginScreen(screenType: ScreenTypeEnum.md.index),
      ));
}

Widget buildContentLarge() {
  return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
        child: WidgetLoginScreen(screenType: ScreenTypeEnum.lg.index),
      ));
}