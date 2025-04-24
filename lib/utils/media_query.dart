import 'package:flutter/material.dart';

class MediaScreenSize {
  MediaScreenSize();

  Size get screenSize => MediaQueryData.fromWindow(WidgetsBinding.instance.window).size;

  double get width => screenSize.width;

  double get halfWidth => screenSize.width / 2;

  double get height => screenSize.height;
}

class MediaContextSize {
  BuildContext context;

  MediaContextSize(this.context);

  double get width => MediaQuery.of(context).size.width;

  double get height => MediaQuery.of(context).size.height;
}

class CalculateWidgetHeight {
  double rHeightMultiplier;
  double rMaxHeight;
  double rMinHeight;

  CalculateWidgetHeight(this.rHeightMultiplier, [this.rMaxHeight = 0, this.rMinHeight = 0]);

  double get contextMultiplierHeight => (MediaScreenSize().height) * rHeightMultiplier;

  double get widgetHeight => (rMaxHeight > 0 && contextMultiplierHeight > rMaxHeight)
      ? rMaxHeight
      : ((rMinHeight > 0 && contextMultiplierHeight < rMinHeight) ? rMinHeight : contextMultiplierHeight);
}
