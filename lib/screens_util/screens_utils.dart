import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:horizon_grid_app/service/app_constants.dart';


//Device Text
Widget motorStatusText({bool ? deviceRunning}) {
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

Widget deviceRunningText({bool ? deviceRunning}) {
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
    height: 140,
    width: 140,
    "assets/images/green_button.svg",
    fit: BoxFit.contain,
  )
      : SvgPicture.asset(
    height: 105,
    width: 105,
    "assets/images/white_button.svg",
    fit: BoxFit.contain,
  );
}

Widget offSwitch({bool? deviceRunning}) {
  return Container(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(100)),
    ),
    child:
    deviceRunning == false
        ? SvgPicture.asset(
      height: 140,
      width: 140,
      "assets/images/red_button.svg",
      fit: BoxFit.fill,
    )
        : SvgPicture.asset(
      height: 105,
      width: 105,
      "assets/images/white_button.svg",
      fit: BoxFit.contain,
    ),

    // const Icon(
    //   Icons.power_settings_new_rounded,
    //   size: 85,
    //   color: Colors.white,
    // ),
  );
}

//On and Off Popups

void showTurnOffOnDialog({BuildContext? buildContext,bool? turnOn,required VoidCallback onPress}) {
  log(turnOn.toString());
  showDialog(
    context: buildContext!,
    barrierDismissible: false,
    builder:
        (context) => buildDialog(
          context,
      icon: turnOn!? Icons.power_settings_new:Icons.power_settings_new,
      iconColor: turnOn!?Colors.green:Colors.redAccent,
      title: turnOn! ?'Are you sure?':'Start Motor?',
      message: 'Do you want to turn ${turnOn!?"ON":"OFF"} the motor?',
      confirmText: turnOn! ?'Start':"Yes",
      cancelText: 'Keep ${turnOn!?"Off":"On"}',

      onConfirm: onPress,
      onCancel: () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Motor remains ${!turnOn?"ON":"OFF"}'),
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20,color: Colors.black),
          ),
        ],
      ),
    ),
    content: Container(
      padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
      decoration: BoxDecoration(color: Colors.white),
      child: Text(message, textAlign: TextAlign.center,style: TextStyle(color: Colors.black),),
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