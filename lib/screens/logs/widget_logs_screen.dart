import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/log_response.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';

class WidgetLogsScreen extends StatefulWidget {
  const WidgetLogsScreen({
    super.key,
    required this.screenType,
    required this.deviceId,
  });

  final int screenType;
  final String deviceId;

  @override
  State<WidgetLogsScreen> createState() => _WidgetLogsScreenState();
}

class _WidgetLogsScreenState extends State<WidgetLogsScreen> {
  bool isDark = false;
  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  List<Dlog>? dlog = [];

  @override
  void initState() {
    final now = DateTime.now();
    final pastDate = now.subtract(Duration(days: 8));
    final epochEndMillis = now.millisecondsSinceEpoch;
    final epochStartMillis = pastDate.millisecondsSinceEpoch;

    BlocProvider.of<DeviceBloc>(context).add(
      GetLogsEvent(
        widget.deviceId,
        "n",
        epochStartMillis.toString(),
        epochEndMillis.toString(),
        "20",
      ),
    );

    getThemeData();
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenerDeviceBloc(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return buildContent(context);
      },
    );
  }

  _listenerDeviceBloc(context, state) async {
    if (state is GetLogsLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetLogsErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      showAppToast(
       msg:  "${state.error}",
       textColor:  CustomColors.darkPrimaryColor,
       bgColor:  CustomColors.containerBG,
      );
    } else if (state is GetLogsLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));

      if (state.resp.dlog != null && state.resp.dlog!.isNotEmpty) {
        setState(() {
          dlog = state.resp.dlog;
        });
      }
    }
  }

  Widget buildContent(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    Map<String, List<Dlog>> groupedLogs = groupLogsByDate(dlog!);
    return groupedLogs.isEmpty
        ? Center(child: Text('No Logs Found',style: TextStyle(fontWeight: FontWeight.w500,fontSize: 16,color: Colors.black),))
        : ListView.builder(
          itemCount: groupedLogs.length,
          itemBuilder: (context, index) {
            String dateKey = groupedLogs.keys.elementAt(index);
            List<Dlog> logsForDate = groupedLogs[dateKey]!;

            return buildLogsCard(dateKey, logsForDate);
          },
        );
  }

  Widget buildLogsCard(String date, List<Dlog> logs) {
    return Card(
      color: isDark ? CustomColors.darkPrimaryColor : Colors.white,
      margin: EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  date, // Directly using the date string
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                return buildTimelineItem(logs[index], index != logs.length - 1);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTimelineItem(Dlog log, bool showConnector) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              getLogIcon(getApplianceEventLabel(log.value!)),
              color: getLogColor(getApplianceEventLabel(log.value!)),
            ),
            if (showConnector)
              Container(width: 2, height: 30, color: Colors.grey.shade400),
          ],
        ),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getApplianceEventLabel(log.value!),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: getLogColor(getApplianceEventLabel(log.value!)),
              ),
            ),

            Text(formatTime(log.ts!), style: TextStyle(color: Colors.grey)),
          ],
        ),
      ],
    );
  }

  // Helper functions
  String formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return "${date.day}-${date.month}-${date.year}";
  }

  String formatTime(int timestamp) {
    final time = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('h:mm a').format(time);
  }

  IconData getLogIcon(String value) {
    if (value.contains("ON")) return Icons.power;
    if (value.contains("OFF")) return Icons.flash_on;
    if (value.contains("Set")) return Icons.explore;
    return Icons.info;
  }

  Color getLogColor(String value) {
    if (value.contains("ON")) return Colors.green;
    if (value.contains("OFF")) return Colors.red;
    if (value.contains("Set")) return Colors.blue;
    return Colors.orange  ;
  }

  Map<String, List<Dlog>> groupLogsByDate(List<Dlog> logs) {
    Map<String, List<Dlog>> groupedLogs = {};

    for (var log in logs) {
      String dateKey = formatDate(log.ts!); // Example: 14-05-2025
      if (groupedLogs.containsKey(dateKey)) {
        groupedLogs[dateKey]!.add(log);
      } else {
        groupedLogs[dateKey] = [log];
      }
    }
    return groupedLogs;
  }
}
