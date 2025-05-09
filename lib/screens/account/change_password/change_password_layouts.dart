import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/account/change_password/widget_change_password.dart';

import '../../../utils/enums.dart';
import '../../../utils/media_query.dart';

Widget buildContentSmall() {
  return SingleChildScrollView(
    child: Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 0,
        bottom: 0,
      ),
      child: WidgetChangePassword(screenType: ScreenTypeEnum.sm.index),
    ),
  );
}

Widget buildContentMedium() {
  return SingleChildScrollView(
    child: Container(
      margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
      child: WidgetChangePassword(screenType: ScreenTypeEnum.md.index),
    ),
  );
}

Widget buildContentLarge() {
  return SingleChildScrollView(
    child: Container(
      margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
      child: WidgetChangePassword(screenType: ScreenTypeEnum.lg.index),
    ),
  );
}
