import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gif/gif.dart' show Autostart, Gif, GifController;
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/media_query.dart';
import 'package:toastification/toastification.dart';

//Success POPUP
motorOnToast(String success) {
  return toastification.show(
    type: ToastificationType.success,
    showIcon: true,
    style: ToastificationStyle.fillColored,
    autoCloseDuration: const Duration(seconds: 7),
    description: Text(
      success,
      style: TextStyle(
        fontSize: 15,
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

motorOffToast(String error) {
  return toastification.show(
    type: ToastificationType.error,
    showIcon: true,
    style: ToastificationStyle.fillColored,
    autoCloseDuration: const Duration(seconds: 7),
    description: Text(
      error,
      style: TextStyle(
        fontSize: 15,
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

//Device Text
Widget motorStatusText({bool? deviceRunning}) {
  return Container(
    decoration: BoxDecoration(),
    child: Text(
      deviceRunning! ? "ON" : "OFF",
      style: TextStyle(
        fontWeight: FontWeight.w800,
        color: deviceRunning! ? Colors.green : Colors.red,
        fontSize: 16,
      ),
    ),
  );
}

Widget deviceRunningText({bool? deviceRunning}) {
  return Container(
    margin: EdgeInsets.only(top: 8),
    padding: EdgeInsets.all(5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      color: deviceRunning! ? Colors.green.shade50 : Colors.red.shade50,
    ),
    child: Text(
      deviceRunning ? "Device Running" : "Device Stopped",
      style: TextStyle(
        fontFamily: AppConstants.poppinsFamily,
        fontWeight: FontWeight.w500,
        fontSize: 15,
        color: deviceRunning ? Colors.green : Colors.red,
      ),
    ),
  );
}

Widget greyColorText(String status) {
  return Text(
    status.toUpperCase(),
    style: TextStyle(
      fontWeight: FontWeight.w800,
      color: Colors.grey,
      fontSize: 16,
    ),
  );
}

//Motor on and Off Switch

Widget onSwitch({bool? deviceRunning}) {
  return deviceRunning == true
      ? SvgPicture.asset(
        height: MediaScreenSize().height * 0.15,
        width: MediaScreenSize().width * 0.1,
        "assets/images/power.svg",
        color: Colors.green,
        fit: BoxFit.contain,
      )
      : SvgPicture.asset(
        height: MediaScreenSize().height * 0.15,

        width: MediaScreenSize().width * 0.1,

        "assets/images/power.svg",
        color: Colors.grey,
        fit: BoxFit.contain,
      );
}

Widget offSwitch({bool? deviceRunning}) {
  return deviceRunning == true
      ? SvgPicture.asset(
        height: MediaScreenSize().height * 0.15,
        width: MediaScreenSize().width * 0.1,
        "assets/images/power.svg",
        color: Colors.grey,
        fit: BoxFit.contain,
      )
      : SvgPicture.asset(
        height: MediaScreenSize().height * 0.15,

        width: MediaScreenSize().width * 0.1,

        "assets/images/power.svg",
        color: Colors.red,
        fit: BoxFit.contain,
      );
}

// Widget offSwitch({bool? deviceRunning}) {
//   return Container(
//     decoration: const BoxDecoration(
//       borderRadius: BorderRadius.all(Radius.circular(100)),
//     ),
//     child:
//         deviceRunning == false
//             ? SvgPicture.asset(
//               height: 140,
//               width: 140,
//               "assets/images/red_button.svg",
//               fit: BoxFit.fill,
//             )
//             : SvgPicture.asset(
//               height: 105,
//               width: 105,
//               "assets/images/white_button.svg",
//               fit: BoxFit.contain,
//             ),
//
//     // const Icon(
//     //   Icons.power_settings_new_rounded,
//     //   size: 85,
//     //   color: Colors.white,
//     // ),
//   );
// }

//On and Off Popups

void showTurnOffOnDialog({
  BuildContext? buildContext,
  bool? turnOn,
  required VoidCallback onPress,
}) {
  showDialog(
    context: buildContext!,
    barrierDismissible: false,
    builder:
        (context) => buildDialog(
          context,
          icon: turnOn! ? Icons.power_settings_new : Icons.power_settings_new,
          iconColor: turnOn! ? Colors.green : Colors.redAccent,
          title: turnOn! ? 'Start Motor' : 'Stop Motor?',
          message:
              'Are you sure do you want to turn ${turnOn! ? "ON" : "OFF"} the motor?',
          confirmText: turnOn! ? 'Start' : "Yes",
          cancelText: 'Keep ${turnOn! ? "Off" : "On"}',

          onConfirm: onPress,
          onCancel: () {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Motor remains ${!turnOn ? "ON" : "OFF"}'),
                duration: Duration(milliseconds: 750),
              ),
            );
          },
        ),
  );
}

AlertDialog buildDialog(
  BuildContext context, {
  required IconData icon,
  required Color iconColor,
  required String title,
  required String message,
  required String confirmText,
  required String cancelText,
  required VoidCallback onConfirm,
  required VoidCallback onCancel,
}) {
  return AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
    contentPadding: EdgeInsets.only(left: 12, right: 12),
    actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
    backgroundColor: iconColor,
    title: Container(
      padding: EdgeInsets.only(top: 15, bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 40),
          SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.black,
            ),
          ),
        ],
      ),
    ),
    content: Container(
      padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
      decoration: BoxDecoration(color: Colors.white),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.black),
      ),
    ),
    actionsAlignment: MainAxisAlignment.spaceEvenly,
    actions: [
      Container(
        padding: EdgeInsets.only(top: 10, bottom: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: iconColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: onConfirm,
              child: Text(confirmText),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: onCancel,
              child: Text(cancelText),
            ),
          ],
        ),
      ),
    ],
  );
}

// Motor Issue Builder
Widget issueBuilder(isWarning, icon, issueType, bool _visible) {
  return Column(
    children: [
      isWarning
          ? AnimatedOpacity(
            opacity: _visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 500),
            child: Container(
              width: MediaScreenSize().width * 0.06,
              height: MediaScreenSize().height * 0.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Center(
                child: SvgPicture.asset(
                  icon,
                  colorFilter: ColorFilter.mode(
                    isWarning ? Colors.red : Colors.grey,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          )
          : Container(
        width: MediaScreenSize().width * 0.06,
        height: MediaScreenSize().height * 0.04,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.all(Radius.circular(100)),
            ),
            child: Center(
              child: SvgPicture.asset(
                icon,
                fit: BoxFit.fill,
                colorFilter: ColorFilter.mode(
                  isWarning ? Colors.red : Colors.grey,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
      const SizedBox(height: 5),
      Text(
        issueType.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isWarning ? Colors.red : Colors.grey,
          fontSize: 9,
        ),
      ),
    ],
  );
}

// Current Builder
Widget deviceCurrentBuilder({Color? bgColor, String? current, String? title}) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
    decoration: BoxDecoration(
      color: Colors.grey.shade200,
      border: Border.all(color: Colors.grey.shade200, width: 1),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 5),
          child: Text(
            "${title!}:",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color: bgColor,
              fontSize: 16,
            ),
          ),
        ),

        Text(
          "$current ",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.poppinsFamily,
            color: Colors.black,
            fontSize: 18,
          ),
        ),
        Text(
          "A",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.poppinsFamily,
            color: Colors.black,
            fontSize: 14,
          ),
        ),
      ],
    ),
  );
}

//Voltage Builder
Widget deviceVoltageBuilder({
  Color? bgColor,
  String? voltage,
  String? title,
  String? current,
}) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 6),
    decoration: BoxDecoration(
      gradient: RadialGradient(
        colors: [bgColor!.withOpacity(0.9), bgColor!, bgColor.withOpacity(0.8)],
      ),
      borderRadius: const BorderRadius.all(Radius.circular(10)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toString(),
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.poppinsFamily,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${double.parse(voltage!).ceilToDouble().toInt()}',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontFamily: AppConstants.poppinsFamily,
                  color: Colors.black,
                  fontSize: 22,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  ' V',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.poppinsFamily,
                    color: Colors.black,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 5),
        if (current != null)
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            padding: EdgeInsets.symmetric(vertical: 1, horizontal: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${double.tryParse(current ?? '0.00') ?? 0.0}',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.poppinsFamily,
                    color: Colors.black,
                    fontSize: 22,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    ' A',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.poppinsFamily,
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

//Tab Title for All Template
Widget buildTabTitle({
  String? title,
  int? index,
  int? selectedIndex,
  bool? isDark,
  required VoidCallback onPress,
}) {
  return Expanded(
    child: InkWell(
      onTap: onPress,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color:
              selectedIndex == index
                  ? isDark!
                      ? CustomColors.darkPrimaryBG
                      : CustomColors.primaryColor
                  : isDark!
                  ? CustomColors.darkPrimaryColor
                  : CustomColors.containerBG,
          borderRadius: BorderRadius.all(Radius.circular(50)),
        ),
        child: Center(
          child: Text(
            title!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color:
                  selectedIndex == index
                      ? isDark!
                          ? CustomColors.primaryColor
                          : CustomColors.containerBG
                      : isDark!
                      ? Colors.white
                      : Colors.black,
              fontSize: 15,
            ),
          ),
        ),
      ),
    ),
  );
}

//Device Offline Msg and Navigation Button
Widget deviceOfflineMsg(context) {
  return SizedBox(
    width: MediaQuery.of(context).size.width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Device offline detected, Waiting for acknowledgement 15 mins",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppConstants.poppinsFamily,
            fontWeight: FontWeight.w500,
            fontSize: 20,
            color: Colors.red,
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, 1);
          },
          child: Text("Go Back"),
        ),
      ],
    ),
  );
}

//ON and OFF success UI

class TurnOnOrOFFSuccess extends StatefulWidget {
  final bool motorTurn;
  final String motorName;

  const TurnOnOrOFFSuccess({
    super.key,
    required this.motorTurn,
    required this.motorName,
  });

  @override
  State<TurnOnOrOFFSuccess> createState() => _TurnOnOrOFFSuccessState();
}

class _TurnOnOrOFFSuccessState extends State<TurnOnOrOFFSuccess>
    with TickerProviderStateMixin {
  late final GifController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GifController(vsync: this);
    popTimer();
  }

  void popTimer() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // ✅ clean up controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isRunning = widget.motorTurn;
    final bgColor = isRunning ? Colors.green.shade300 : Colors.red.shade600;

    return Scaffold(
      body: SizedBox(
        height: size.height,
        width: size.width,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Container(
              height: size.height * 0.3,
              width: size.width * 0.75,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Gif(
                    image: const AssetImage("assets/gif/tick.gif"),
                    controller: _controller,
                    duration: const Duration(seconds: 2),
                    autostart: Autostart.no,
                    placeholder: (_) => const SizedBox(),
                    onFetchCompleted: () {
                      _controller
                        ..reset()
                        ..forward();
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.motorName,
                    style: TextStyle(
                      fontSize: 23,
                      color: bgColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isRunning ? "Running" : "Stopped",
                    style: TextStyle(
                      fontSize: 22,
                      color: bgColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//Commented Code
// void _showTurnOffDialog(BuildContext context, request) {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder:
//         (context) => buildDialog(
//       context,
//       icon: Icons.power_settings_new,
//       iconColor: Colors.redAccent,
//       title: 'Are you sure?',
//       message: 'Do you want to turn OFF the motor?',
//       confirmText: 'Yes',
//       cancelText: 'Keep On',
//
//       onConfirm: () async {
//         BlocProvider.of<DeviceBloc>(
//           widget.blocContext,
//         ).add(ShowDeviceAuthLoaderEvent(true));
//         Navigator.of(context).pop();
//         await Future.delayed(Duration(seconds: 1), () {});
//         offTimer = Timer(Duration(seconds: 20), () {
//           if (!offTimer!.isActive) {
//             BlocProvider.of<DeviceBloc>(
//               widget.blocContext,
//             ).add(ShowDeviceAuthLoaderEvent(false));
//             Fluttertoast.showToast(
//               msg:
//               "Something went wrong with device , please try again after 15 mins",
//             );
//           }
//         });
//         BlocProvider.of<DeviceBloc>(
//           widget.blocContext,
//         ).add(DeviceONOFFEvent(request, widget.deviceData!.id!));
//       },
//       onCancel: () {
//         Navigator.of(context).pop();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Motor remains ON'),
//             duration: Duration(milliseconds: 750),
//           ),
//         );
//       },
//     ),
//   );
// }
//
// void _showTurnOnDialog(BuildContext context, request) {
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder:
//         (context) => Container(
//       child: buildDialog(
//         context,
//         icon: Icons.power_settings_new,
//         iconColor: Colors.green,
//         title: 'Start Motor?',
//         message: 'Are you sure you want to turn ON the motor?',
//         confirmText: 'Start',
//         cancelText: 'Cancel',
//         onConfirm: () async {
//           BlocProvider.of<DeviceBloc>(
//             widget.blocContext,
//           ).add(ShowDeviceAuthLoaderEvent(true));
//           Navigator.of(context).pop();
//
//           await Future.delayed(Duration(seconds: 1), () {});
//
//           onTimer = Timer(Duration(seconds: 20), () {
//             if (!onTimer!.isActive) {
//               BlocProvider.of<DeviceBloc>(
//                 widget.blocContext,
//               ).add(ShowDeviceAuthLoaderEvent(false));
//               Fluttertoast.showToast(
//                 msg:
//                 "Something went wrong with device , please try again after 15 mins",
//               );
//             }
//           });
//           BlocProvider.of<DeviceBloc>(
//             widget.blocContext,
//           ).add(DeviceONOFFEvent(request, widget.deviceData!.id!));
//         },
//         onCancel: () {
//           Navigator.of(context).pop();
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Motor remains OFF'),
//               duration: Duration(milliseconds: 750),
//             ),
//           );
//         },
//       ),
//     ),
//   );
// }
