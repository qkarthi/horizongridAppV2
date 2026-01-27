import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gif/gif.dart' show Autostart, Gif, GifController;
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/media_query.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';
import 'package:slide_action/slide_action.dart';
import 'package:toastification/toastification.dart';

import '../bloc/device/device_bloc.dart';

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
        height: MediaScreenMethod().height * 0.16,
        width: MediaScreenMethod().width * 0.125,
        "assets/images/green_button.svg",
        fit: BoxFit.contain,
      )
      : SvgPicture.asset(
        height: MediaScreenMethod().height * 0.16,

        width: MediaScreenMethod().width * 0.125,

        "assets/images/white_button.svg",
        fit: BoxFit.contain,
      );
}

Widget offSwitch({bool? deviceRunning}) {
  return deviceRunning == true
      ? SvgPicture.asset(
        height: MediaScreenMethod().height * 0.16,
        width: MediaScreenMethod().width * 0.125,
        "assets/images/white_button.svg",
        fit: BoxFit.contain,
      )
      : SvgPicture.asset(
        height: MediaScreenMethod().height * 0.16,

        width: MediaScreenMethod().width * 0.125,

        "assets/images/red_button.svg",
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

// Motor Issue Builder UI - Used in HGFWMC3P1MV2
class IssueBuilder extends StatefulWidget {
  final bool isWarning;
  final dynamic icon;
  final dynamic issueType;

  const IssueBuilder({
    super.key,
    required this.isWarning,
    this.icon,
    this.issueType,
  });

  @override
  State<IssueBuilder> createState() => _IssueBuilderState();
}

class _IssueBuilderState extends State<IssueBuilder> {
  Timer? blinking;
  ValueNotifier<bool> _visible = ValueNotifier<bool>(false);

  blinkingTimerInitialize() async {
    if (widget.isWarning) {
      blinking = Timer.periodic(Duration(milliseconds: 500), (timer) {
          _visible.value = !_visible.value;
      });

    } else {
      if (blinking != null) {
        blinking!.cancel();
      }
    }
  }


  @override
  void initState() {
    // TODO: implement initState
    blinkingTimerInitialize();
    super.initState();
  }

  @override void didUpdateWidget(covariant IssueBuilder oldWidget) {
    // TODO: implement didUpdateWidget
    if (!oldWidget.isWarning && widget.isWarning) {
      blinkingTimerInitialize();
    } else if (oldWidget.isWarning && !widget.isWarning) {
      blinkingTimerInitialize();
      setState(() {}); // refresh UI
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    if (blinking != null) {
      blinking!.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return issueBuilder();
  }

  Widget issueBuilder() {
    return Column(
      children: [
        widget.isWarning
            ? ValueListenableBuilder(
            valueListenable: _visible,
              builder: (context, value, child) {
                return AnimatedOpacity(
                  opacity: value ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    width: MediaScreenMethod().width * 0.053,
                    height: MediaScreenMethod().height * 0.026,
                    padding: EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        widget.icon,
                        colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      ),
                    ),
                  ),
                );

              },
            )
            : Container(
              width: MediaScreenMethod().width * 0.052,
              height: MediaScreenMethod().height * 0.025,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              child: Center(
                child: SvgPicture.asset(
                  widget.icon,
                  fit: BoxFit.fill,
                  colorFilter: ColorFilter.mode(
                    Colors.grey.shade800,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
        const SizedBox(height: 3),
        Text(
          widget.issueType.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: widget.isWarning ? Colors.red : Colors.grey.shade800,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

//using in old template
Widget issueBuilder(isWarning, icon, issueType, bool _visible) {
  return Column(
    children: [
      isWarning
          ? AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: Container(
          width: MediaScreenMethod().width * 0.052,
          height: MediaScreenMethod().height * 0.025,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red, width: 2),
          ),
          child: Center(
            child: SvgPicture.asset(
              icon,
              colorFilter: ColorFilter.mode(Colors.red, BlendMode.srcIn),
            ),
          ),
        ),
      )
          : Container(
        width: MediaScreenMethod().width * 0.052,
        height: MediaScreenMethod().height * 0.025,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.all(Radius.circular(100)),
        ),
        child: Center(
          child: SvgPicture.asset(
            icon,
            fit: BoxFit.fill,
            colorFilter: ColorFilter.mode(
              Colors.grey.shade800,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
      const SizedBox(height: 3),
      Text(
        issueType.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isWarning ? Colors.red : Colors.grey.shade800,
          fontSize: 9,
        ),
      ),
    ],
  );
}
// Current Value Builder UI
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

//Voltage Value Builder UI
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
            fontSize: 16,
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
                  fontSize: 20,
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
        SizedBox(height: 4),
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
                    fontSize: 20,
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
        Navigator.of(context,rootNavigator: true).pop();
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

// Light ON/OFF slider UI

bool isLightOn = false;

Widget turnONOFFSliderBuilder() {
  return SlideAction(
    rightToLeft: true,

    trackBuilder: (context, state) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors:
                isLightOn
                    ? [Colors.yellow.shade400, Colors.orange.shade400]
                    : [Colors.grey.shade700, Colors.grey.shade900],
          ),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Center(
          child: Text(
            isLightOn ? "Slide left to turn OFF" : "Slide left to turn ON",
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              color: isLightOn ? Colors.black : Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    },

    thumbBuilder: (context, state) {
      return Align(
        alignment: isLightOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Center(
            child: Icon(
              isLightOn
                  ? Icons.lightbulb_circle_rounded
                  : Icons.lightbulb_outline,
              color: isLightOn ? Colors.amber : Colors.grey,
              size: 28,
            ),
          ),
        ),
      );
    },

    action: () async {
      isLightOn = !isLightOn;

      if (isLightOn) {
        debugPrint("💡 Light ON");
        // websocket / api → ON
      } else {
        debugPrint("🌑 Light OFF");
        // websocket / api → OFF
      }
    },
  );
}

class DraggableLightSlider extends StatefulWidget {
  final DeviceHGWC3P1MV2? deviceData;
  final Function updateLightStatus;

  const DraggableLightSlider({
    super.key,
    required this.deviceData,
    required this.updateLightStatus,
  });

  @override
  State<DraggableLightSlider> createState() => _DraggableLightSliderState();
}

class _DraggableLightSliderState extends State<DraggableLightSlider>
    with SingleTickerProviderStateMixin {
  bool isLightOn = false;
  bool websocketUpdated = false;
  bool showLoader = false;
  double dragX = 0.0;
  String themeChangeModeData = "3";

  bool isDark = false;

  Timer? _timer;

  static const double thumbSize = 52;
  static const double padding = 6;

  double _sliderWidth(BuildContext context) =>
      MediaQuery.of(context).size.width * 0.925;

  double _maxDrag(BuildContext context) =>
      _sliderWidth(context) - thumbSize - (padding * 2);

  listenerDevice(context, state) {
    if (state is GetDeviceONOFFLoadingState) {
      setState(() {
        showLoader = true;
      });
    }
    if (state is GetDeviceONOFFErrorState) {
      setState(() {
        showLoader = false;
        isLightOn = !isLightOn;
      });
    }
  }

  void listenWebSocket() async {
    var socket = WebsocketPool.getInstance(widget.deviceData!.id!, null);

    socket.websocketSubject.listen((event) {
      if (mounted) {
        if (socket.isConnected()) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          if (response.update != null && response.update!.isNotEmpty) {
            if (response.update![0].entityId!.id == widget.deviceData!.id) {
              handleWebSocketResponse(response);
            }
          }
        }
      }
    });
  }

  handleWebSocketResponse(WebSocketResponse res) async {
    if (res.update != null && res.update!.isNotEmpty) {
      for (var socketElement in res.update!) {
        if (socketElement.entityId!.id == widget.deviceData!.id) {
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES != null &&
              socketElement.latest!.tIMESERIES!.l != null &&
              socketElement.latest!.tIMESERIES!.l!.value != null &&
              socketElement.latest!.tIMESERIES!.l!.value!.isNotEmpty &&
              widget.deviceData?.appliances?.first.a2 != null) {
            setState(() {
              //isLightOn = socketElement.latest!.tIMESERIES!.l!.value! == "1";

              if (_timer != null) _timer?.cancel();
            });
          } else {
            showLoader = false;
            //dragX = dragX==0?_maxDrag(context):0;
          }
        }
      }
    } else {
      showLoader = false;
      //dragX = dragX==0?_maxDrag(context):0;
    }
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );
    themeChangeModeData = themeMode ?? "3";
  }

  late AnimationController _controller;

  @override
  void initState() {
    // TODO: implement initState
    getThemeData();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    updateStatus();
    listenWebSocket();
    super.initState();
  }

  updateStatus() async {
    String? lastLightStatus = await PreferenceHelper().getLightStatus(
      widget.deviceData!.id!,
    );
    if (lastLightStatus != null) {
      if (lastLightStatus ==
          widget.deviceData!.appliances!.first.a2!.first.status) {
        isLightOn =
            widget.deviceData!.appliances!.first.a2 != null &&
                    widget.deviceData!.appliances!.first.a2!.isNotEmpty
                ? widget.deviceData!.appliances!.first.a2!.first.status == "1"
                : false;
      } else {
        isLightOn = lastLightStatus == "1";
      }
    } else {
      isLightOn =
          widget.deviceData!.appliances!.first.a2 != null &&
                  widget.deviceData!.appliances!.first.a2!.isNotEmpty
              ? widget.deviceData!.appliances!.first.a2!.first.status == "1"
              : false;
    }
  }

  void _onDragEnd(BuildContext context) {
    //
    DeviceONOFF request = DeviceONOFF(
      method: "a2On",
      params: isLightOn,
      persistent: false,
      timeout: 5000,
    );
    BlocProvider.of<DeviceBloc>(context).add(
      DeviceONOFFEvent(request, widget.deviceData!.id!),
    ); // websocket / api call here
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    dragX = isLightOn ? _maxDrag(context) : 0.0;
  }

  @override
  void dispose() {
    // TODO: implement dispose_controller
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sliderWidth = _sliderWidth(context) * 0.65;
    final thumbLeft = isLightOn ? sliderWidth - thumbSize - padding : padding;

    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) => listenerDevice(context, state),
      builder: (context, state) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap:
                showLoader
                    ? null
                    : () {
                      setState(() {
                        isLightOn = !isLightOn;
                        PreferenceHelper().saveLightStatus(
                          widget.deviceData!.id!,
                          isLightOn ? "1" : "0",
                        );

                        widget.updateLightStatus(isLightOn ? "1" : "0");

                        showLoader = true;
                        _onDragEnd(context); // API trigger
                        dragX = isLightOn ? _maxDrag(context) : 0;

                        Timer(const Duration(seconds: 2), () {
                          if (mounted) {
                            setState(() {
                              showLoader = false;
                            });
                          }
                        });
                      });
                    },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: sliderWidth,
              height: 64,
              padding: const EdgeInsets.all(padding),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  colors:
                      isLightOn
                          ? [CustomColors.darkPrimaryBG, Colors.green.shade700]
                          : [Colors.grey.shade400, Colors.grey.shade500],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  /// 🔹 CENTER TEXT (PERFECTLY CENTERED)
                  Positioned.fill(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder:
                            (child, anim) =>
                                FadeTransition(opacity: anim, child: child),
                        child: Text(
                          isLightOn ? "Light ON" : "Light OFF",
                          key: ValueKey(isLightOn),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppConstants.poppinsFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// 🔹 THUMB
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: thumbLeft,
                    child: Container(
                      width: MediaScreenMethod().width * 0.08,
                      height: MediaScreenMethod().height * 0.08,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                isLightOn
                                    ? Colors.green.withOpacity(0.5)
                                    : Colors.black26,
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child:
                            showLoader
                                ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.green,
                                  ),
                                )
                                : Icon(
                                  Icons.lightbulb_circle,
                                  color: isLightOn ? Colors.green : Colors.grey,
                                  size: 28,
                                ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
