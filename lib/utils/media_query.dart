import 'package:flutter/material.dart';

class MediaScreenMethod {
  MediaScreenMethod();

  Size get screenSize => MediaQueryData.fromWindow(WidgetsBinding.instance.window).size;

  Brightness get platformBrightness => MediaQueryData.fromWindow(WidgetsBinding.instance.window).platformBrightness;

  double get width => screenSize.width;

  double get halfWidth => screenSize.width / 2;

  double get height => screenSize.height;
}

class MediaContextMethod {
  BuildContext context;

  MediaContextMethod(this.context);

  double get width => MediaQuery.of(context).size.width;

  double get height => MediaQuery.of(context).size.height;

}

class CalculateWidgetHeight {
  double rHeightMultiplier;
  double rMaxHeight;
  double rMinHeight;

  CalculateWidgetHeight(this.rHeightMultiplier, [this.rMaxHeight = 0, this.rMinHeight = 0]);

  double get contextMultiplierHeight => (MediaScreenMethod().height) * rHeightMultiplier;

  double get widgetHeight => (rMaxHeight > 0 && contextMultiplierHeight > rMaxHeight)
      ? rMaxHeight
      : ((rMinHeight > 0 && contextMultiplierHeight < rMinHeight) ? rMinHeight : contextMultiplierHeight);
}
