import 'package:app_settings/app_settings.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:intl/intl.dart';
import 'package:horizon_grid_app/components/app_minimize.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:toastification/toastification.dart';

DateTime? currentBackPressTime;

Future<bool> checkNetworkConnect() async {
  final List<ConnectivityResult> connectivityResult =
      await (Connectivity().checkConnectivity());
  if (connectivityResult.contains(ConnectivityResult.mobile)) {
    return true;
  } else if (connectivityResult.contains(ConnectivityResult.wifi)) {
    return true;
  }
  return false;
}

String getOperationModeDisplay(String? modeStr) {
  final modeIndex = int.tryParse(modeStr ?? '');

  if (modeIndex != null &&
      modeIndex >= 0 &&
      modeIndex < Operation.values.length) {
    return Operation.values[modeIndex].name.capitalize();
  }

  return "-"; // default if null, invalid, or out of bounds
}

String eventDisplay(String? modeStr) {
  final modeIndex = int.tryParse(modeStr ?? '');

  if (modeIndex != null &&
      modeIndex >= 0 &&
      modeIndex < ApplianceEventA1.values.length) {
    return ApplianceEventA1.values[modeIndex].name.capitalize();
  }

  return "-"; // default if null, invalid, or out of bounds
}

String getElectricStatusDisplay(String? modeStr) {
  final modeIndex = int.tryParse(modeStr ?? '');

  if (modeIndex != null &&
      modeIndex >= 0 &&
      modeIndex < Elst.values.length) {
    return Elst.values[modeIndex].name.capitalize();
  }

  return "-"; // default if null, invalid, or out of bounds
}



willPopScope() {
  DateTime now = DateTime.now();
  if (currentBackPressTime == null ||
      now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
    currentBackPressTime = now;
    showAppToast(
     msg:  "press again to exit",
    textColor:   CustomColors.darkPrimaryColor,
    bgColor:   CustomColors.containerBG,
    );
    return;
  }
  AppMinimizer.minimizeApp();
}

// toastMessage(message, textColor, bgColor) {
//   Fluttertoast.showToast(
//     msg: message,
//     backgroundColor: bgColor!,
//     fontSize: 15,
//     textColor: textColor,
//   );
// }


void showAppToast({
  required String msg,
  Color textColor = Colors.black,
  Color bgColor = Colors.black87,
  ToastificationType type = ToastificationType.info, // success, error, warning, info
}) {
  toastification.show(
    showIcon: true,
    style: ToastificationStyle.flat,
    autoCloseDuration: Duration(seconds: 2),
    backgroundColor: bgColor,
    alignment: Alignment.bottomCenter,
    icon:
        SvgPicture.asset(
      "assets/images/logo2.svg",
      width: 16,
      height: 16,
      color: Colors.white, // tint svg if needed
    ),
    description: Text(
      msg,
      style: TextStyle(
        fontSize: 15,
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}



Widget internetConnectError(context) {
  return Container(
    alignment: Alignment.center,
    height: MediaQuery.of(context).size.height * 0.85,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Internet Disconnected",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 18,
            fontFamily: AppConstants.poppinsFamily,
          ),
        ),
        ElevatedButton(
          onPressed: () {
            AppSettings.openAppSettings(
              type: AppSettingsType.wifi,
            ).then((value) {});
          },
          child: Text("Go To Setting"),
        ),
      ],
    ),
  );
}

@override
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}

String formatTimestamp(int? timestamp) {
  if (timestamp != null) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('dd MMM yyyy hh:mm a').format(date);
  }
  return '-';
}



String formatTimeDifference(int timestamp) {
  DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
  DateTime now = DateTime.now();

  Duration diff = now.difference(date);

  String dayMonth = DateFormat('dd MMM').format(date);

  String timeAgo;
  if (diff.inDays > 0) {
    timeAgo = "${diff.inDays}d ago";
  } else if (diff.inHours > 0) {
    timeAgo = "${diff.inHours}h ${diff.inMinutes.remainder(60)}m ago";
  } else if (diff.inMinutes > 0) {
    timeAgo = "${diff.inMinutes}m ago";
  } else {
    timeAgo = "just now";
  }

  return "$dayMonth • $timeAgo";
}



Widget buildCircleProgressLoader(showLoading, controller, isDark) {
  return Visibility(
    visible: showLoading,
    child: Container(
      color: Colors.white54,
      child: Center(
        child: RotationTransition(
          turns: controller,
          child: SvgPicture.asset(
            isDark ? 'assets/images/logo2.svg' : 'assets/images/logo3.svg',
            // or use Image.asset() for PNG
            width: 80,
            height: 80,
          ),
        ),
      ),
    ),
  );
}

Widget elevatedButton(onPress, String text, double padding, color, textColor) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      //backgroundColor: CustomColors.primaryColor,
      backgroundColor: color,
      padding: EdgeInsets.symmetric(vertical: padding / 3, horizontal: padding),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: color),
      ),
    ),
    onPressed: onPress,
    child: Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: AppConstants.poppinsFamily,
        color: textColor,
      ),
    ),
  );
}
