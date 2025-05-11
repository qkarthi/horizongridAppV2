import 'package:flutter/material.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_list/widget_scheduler_list.dart';

import '../../../utils/enums.dart';

Widget buildContentSmall() {
  return Container(
      margin: EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 0),
      child: WidgetSchedulerList(screenType: ScreenTypeEnum.sm.index,
      ));
}

Widget buildContentMedium() {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetSchedulerList(screenType: ScreenTypeEnum.md.index,
    ),
  );
}

Widget buildContentLarge() {
  return Container(
    margin: EdgeInsets.only(left: 32, right: 32, top: 25, bottom: 25),
    child: WidgetSchedulerList(screenType: ScreenTypeEnum.lg.index,
    ),
  );
}