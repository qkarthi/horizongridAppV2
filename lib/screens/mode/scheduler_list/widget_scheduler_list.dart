import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/utils/route_path.dart';

import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_event.dart';
import '../../../bloc/device/device_state.dart';
import '../../../model/device/raw_dynamic_request.dart';
import '../../../service/app_constants.dart';
import '../../../template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import '../../../template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import '../../../template/model/scheduler_response.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/enums.dart';
import '../../../utils/shared_preference.dart';
import '../scheduler_shared_utility.dart';

class WidgetSchedulerList extends StatefulWidget {
  const WidgetSchedulerList({
    super.key,
    required this.screenType,
    this.deviceData,
  });

  final int screenType;
  final dynamic deviceData;

  @override
  State<WidgetSchedulerList> createState() => _WidgetSchedulerListState();
}

class _WidgetSchedulerListState extends State<WidgetSchedulerList> {
  bool isDark = false;
  String themeChangeModeData = "3";
  Scheduler? scheduler;
  Map<String, String>? validSchedules;
  String? deviceId;
  bool? is2motor;

  DeviceHGWC3P1MV2? templateHGWC3P1MV2;
  DeviceHGWC3P2MV1? templateHGWC3P2MV1;
  BuildContext? deviceBlocContext;
  String? deviceName1;
  String? deviceName2;

  @override
  void initState() {
    getThemeData();
    super.initState();

    if (widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P1MV2_0.value) {
      templateHGWC3P1MV2 = widget.deviceData;
      is2motor = false;
      // scheduler = templateHGWC3P1MV2!.scheduler;
      deviceId = templateHGWC3P1MV2!.id;
      deviceName1 = templateHGWC3P1MV2!.appliances![0].a1![0].name;
      deviceName2 = "";
    } else if (widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P2MV1_0.value) {
      templateHGWC3P2MV1 = widget.deviceData;
      is2motor = true;
      //scheduler = templateHGWC3P2MV1!.scheduler;
      deviceId = templateHGWC3P2MV1!.id;
      deviceName1 = templateHGWC3P2MV1!.appliances![0].a1![0].name;
      deviceName2 = templateHGWC3P2MV1!.appliances![0].a2![0].name;
    }

    RawDynamic request = RawDynamic(data: {'id': deviceId});
    BlocProvider.of<DeviceBloc>(context).add(GetScheduleEvent(request));
    //schedulerList = widget.deviceData!.scheduler;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        listenerDevice(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return buildContent(context);
      },
    );
  }

  listenerDevice(context, state) {
    if (state is UpdateSharedScopeLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is UpdateSharedScopeErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is UpdateSharedScopeLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      Fluttertoast.showToast(msg: "Schedule Updated Successfully");

      RawDynamic request = RawDynamic(data: {'id': deviceId});
      BlocProvider.of<DeviceBloc>(context).add(GetScheduleEvent(request));
    }

    if (state is GetScheduleLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is GetScheduleErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is GetScheduleLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));

      scheduler = state.resp;

      validSchedules = Map.fromEntries(
        scheduler!
            .asMap()
            .entries
            .where((entry) => isValidSchedule(entry.value)),
      );

    }
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );

    setState(() {
      themeChangeModeData = themeMode ?? "3";
    });
  }

  String formatRailwayTime(BuildContext context, int hour, int minute) {
    final time = TimeOfDay(hour: hour, minute: minute);
    return time.format(context);
  }

  String decodeDayBits(String dayBits) {
    const List<String> dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    if (dayBits == '1111111') return 'Everyday';
    if (dayBits == '0000000') return 'None';

    List<String> selectedDays = [];

    for (int i = 0; i < dayBits.length && i < 7; i++) {
      if (dayBits[i] == '1') {
        selectedDays.add(dayNames[i]);
      }
    }

    return selectedDays.join(', ');
  }

  Widget buildContent(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return Column(
      children: [
        SizedBox(height: 20),

        Container(
          alignment: Alignment.center,
          child: Text(
            validSchedules != null && validSchedules!.isNotEmpty ? 'Schedule' : 'No schedules found',
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : CustomColors.primaryColor,
              overflow: TextOverflow.ellipsis,
              fontSize: 20,
            ),
          ),
        ),

        SizedBox(height: 10),

        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(bottom: 100),
            itemCount: validSchedules != null ? validSchedules!.length : 0,
            physics: BouncingScrollPhysics(),
            itemBuilder: (BuildContext conTxt, int index) {
              final schedMap =
                  validSchedules; // Convert to Map<String, String>
              final key = schedMap!.keys.elementAt(index);
              final value = schedMap[key] ?? "";

              final isEnabled = value[1] == "1";
              final motor =
                  value[2] == "1"
                      ? deviceName1
                      : value[2] == "2"
                      ? deviceName2
                      : "";

              final onHour = int.parse(value.substring(3, 5));
              final onMin = int.parse(value.substring(5, 7));
              final offHour = int.parse(value.substring(7, 9));
              final offMin = int.parse(value.substring(9, 11));

              final onTime = TimeOfDay(hour: onHour, minute: onMin);
              final offTime = TimeOfDay(hour: offHour, minute: offMin);

              // final timeRange = "${onTime.format(context)} - ${offTime.format(context)}";
              final timeText =
                  "${formatRailwayTime(context, onHour, onMin)} - ${formatRailwayTime(context, offHour, offMin)}";

              final dayBits = value.substring(11, 18);
              final daysText = decodeDayBits(dayBits);

              return SleepWakeExpansionTile(
                is2motor: is2motor!,
                validSchedules: validSchedules,
                value: value,
                index: key,
                blocContext: deviceBlocContext!,
                deviceId: deviceId!,
                title: timeText,
                icon: Icons.schedule,
                initiallyExpanded: true,
                isDark: isDark,
                time: daysText,
                // Optionally parse days
                isEnabled: isEnabled,
                motor: motor!,
                deviceName1: deviceName1!,
                deviceName2: deviceName2!,
              );
            },
          ),
        ),

        // Expanded(
        //   child: ListView(
        //     children:  [
        //       SleepWakeExpansionTile(title: '01:15 PM - 04:30 PM', icon: Icons.schedule , initiallyExpanded: true,  isDark : isDark, time: "Mon, Wed, Fri"),
        //     ],
        //   ),
        // ),
      ],
    );
  }
}

class SleepWakeExpansionTile extends StatefulWidget {
  final bool is2motor;
  final Map<String, String>? validSchedules;
  final String value;
  final String index;
  final BuildContext blocContext;
  final String deviceId;
  final String title;
  final IconData icon;
  final bool initiallyExpanded;
  final bool isDark;
  final String time;
  final bool isEnabled;
  final String motor;
  final String deviceName1;
  final String deviceName2;

  const SleepWakeExpansionTile({
    super.key,
    required this.is2motor,
    required this.validSchedules,
    required this.value,
    required this.index,
    required this.blocContext,
    required this.deviceId,
    required this.title,
    required this.icon,
    this.initiallyExpanded = false,
    this.isDark = false,
    required this.time,
    required this.isEnabled,
    required this.motor,
    required this.deviceName1,
    required this.deviceName2,
  });

  @override
  State<SleepWakeExpansionTile> createState() => _SleepWakeExpansionTileState();
}

class _SleepWakeExpansionTileState extends State<SleepWakeExpansionTile> {
  bool initiallyExpanded = true;

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color:
          widget.isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade50,
      elevation: 0.2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          GoRouter.of(context)
              .push(
                RoutePath.schedulePageScreen,
                extra: RawDynamic(
                  data: {
                    "deviceId": widget.deviceId,
                    "is2motor": widget.is2motor,
                    "validSchedules": widget.validSchedules,
                    "selectedSchedule": widget.value,
                    "index": widget.index,
                    "deviceName1": widget.deviceName1,
                    "deviceName2": widget.deviceName2,
                  },
                ),
              )
              .then((value) => value != null ? _pageReload() : null);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(widget.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color:
                            widget.isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                        fontFamily: AppConstants.poppinsFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_right,
                    color:
                        widget.isDark
                            ? Colors.white
                            : CustomColors.primaryColor,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Divider(
                color: widget.isDark ? Colors.white24 : Colors.grey.shade300,
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.time,
                        style: TextStyle(
                          color:
                              widget.isDark
                                  ? Colors.white70
                                  : CustomColors.darkPrimaryColor,
                          fontSize: 16,
                          fontFamily: AppConstants.poppinsFamily,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.motor,
                        style: TextStyle(
                          color:
                              widget.isDark
                                  ? Colors.white54
                                  : Colors.grey.shade400,
                          fontFamily: AppConstants.poppinsFamily,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: widget.isEnabled,
                    onChanged: (value) {
                      _showEnableDisableDialog(
                        context,
                        widget.index,
                        updateSecondChar(widget.value, value),
                        value == true ? "Enable" : "Disable",
                      );
                      // Optional: update logic
                    },
                    activeColor: CustomColors.powerON,
                    inactiveThumbColor: CustomColors.powerOff,
                    inactiveTrackColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _pageReload() {
    RawDynamic request = RawDynamic(data: {'id': widget.deviceId});
    BlocProvider.of<DeviceBloc>(widget.blocContext).add(GetScheduleEvent(request));
  }

  String updateSecondChar(String input, bool switchValue) {
    if (input.length < 2) return input; // safety check

    String newChar = switchValue ? '1' : '0';

    // Replace second character (index 1)
    String updated = input[0] + newChar + input.substring(2);
    return updated;
  }

  void _showEnableDisableDialog(
    BuildContext context,
    type,
    val,
    enableOrDisableText,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Container(
            child: buildDialog(
              context,
              icon: Icons.power_settings_new,
              iconColor: Colors.green,
              title: '$enableOrDisableText Schedule?',
              message:
                  'Are you sure you want to $enableOrDisableText the schedule?',
              confirmText: 'Confirm',
              cancelText: 'Cancel',
              onConfirm: () async {
                Navigator.of(context).pop();
                RawDynamic request = RawDynamic(data: {type: val});

                RawDynamic returnRequest = RawDynamic(data: {'type': type});

                BlocProvider.of<DeviceBloc>(widget.blocContext).add(
                  UpdateSharedScopeEvent(
                    request,
                    widget.deviceId,
                    returnRequest,
                  ),
                );
              },
              onCancel: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Mode remains same'),
                    duration: Duration(milliseconds: 750),
                  ),
                );
              },
            ),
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
      backgroundColor: Colors.white,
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
            // Icon(icon, color: iconColor, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
        decoration: BoxDecoration(color: Colors.white),
        child: Text(message, textAlign: TextAlign.center),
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
}
