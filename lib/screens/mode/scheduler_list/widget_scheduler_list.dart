import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/utils/route_path.dart';

import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_event.dart';
import '../../../bloc/device/device_state.dart';
import '../../../service/app_constants.dart';
import '../../../template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import '../../../template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import '../../../template/model/scheduler_response.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/enums.dart';
import '../../../utils/shared_preference.dart';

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

  DeviceHGWC3P1MV2? templateHGWC3P1MV2;
  DeviceHGWC3P2MV1? templateHGWC3P2MV1;
  BuildContext? deviceBlocContext;

  @override
  void initState() {
    getThemeData();
    super.initState();


    if(widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P1MV2_0.value)
      {
        templateHGWC3P1MV2 = widget.deviceData;
        scheduler = templateHGWC3P1MV2!.scheduler;
      }
    else if(widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P2MV1_0.value)
      {
        templateHGWC3P2MV1 = widget.deviceData;
        scheduler = templateHGWC3P2MV1!.scheduler;
      }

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
    if (state is GetDeviceOfflineCheckLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is GetDeviceOfflineCheckErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is GetDeviceOfflineCheckLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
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

  bool isValidSchedule(String raw) {
    if (!raw.startsWith("z") || raw.length < 18) return false;

    final onHour = int.tryParse(raw.substring(3, 5)) ?? 0;
    final onMin = int.tryParse(raw.substring(5, 7)) ?? 0;
    final offHour = int.tryParse(raw.substring(7, 9)) ?? 0;
    final offMin = int.tryParse(raw.substring(9, 11)) ?? 0;

    final dayBits = raw.substring(11, 18); // SMTWTFS

    final isTimeValid = !(onHour == 0 && onMin == 0 && offHour == 0 && offMin == 0);
    final isDayValid = dayBits.contains('1'); // at least one day selected

    return isTimeValid && isDayValid;
  }

  String decodeDayBits(String dayBits) {
    const List<String> dayNames = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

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

    final List<String> validSchedules = scheduler!.asMap().values
        .where((entry) => isValidSchedule(entry))
        .toList();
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
            'Schedule',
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
             itemCount:  validSchedules.length,
            physics: BouncingScrollPhysics(),
            itemBuilder: (BuildContext conTxt, int index) {
              final schedMap = validSchedules.asMap(); // Convert to Map<String, String>
              final key = schedMap.keys.elementAt(index);
              final value = schedMap[key] ?? "";

              final isEnabled = value[1] == "1";
              final motor = value[2] == "1" ? "Motor 1" : value[2] == "2" ? "Motor 2" : "";

              final onHour = int.parse(value.substring(3, 5));
              final onMin = int.parse(value.substring(5, 7));
              final offHour = int.parse(value.substring(7, 9));
              final offMin = int.parse(value.substring(9, 11));

              final onTime = TimeOfDay(hour: onHour, minute: onMin);
              final offTime = TimeOfDay(hour: offHour, minute: offMin);

              // final timeRange = "${onTime.format(context)} - ${offTime.format(context)}";
              final timeText = "${formatRailwayTime(context, onHour, onMin)} - ${formatRailwayTime(context, offHour, offMin)}";

              final dayBits = value.substring(11, 18);
              final daysText = decodeDayBits(dayBits);

              return SleepWakeExpansionTile(
                title: timeText,
                icon: Icons.schedule,
                initiallyExpanded: true,
                isDark: isDark,
                time: daysText, // Optionally parse days
                isEnabled: isEnabled,
                motor: motor,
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
  final String title;
  final IconData icon;
  final bool initiallyExpanded;
  final bool isDark;
  final String time;
  final bool isEnabled;
  final String motor;

  const SleepWakeExpansionTile({
    super.key,
    required this.title,
    required this.icon,
    this.initiallyExpanded = false,
    this.isDark = false,
    required this.time,
    required this.isEnabled,
    required this.motor,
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
          GoRouter.of(context).push(RoutePath.schedulePageScreen);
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
}
