import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/utils/route_path.dart';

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
             itemCount:  scheduler!.asMap().length,
            physics: BouncingScrollPhysics(),
            itemBuilder: (BuildContext conTxt, int index) {

              return SleepWakeExpansionTile(
                title: '08:15 AM - 12:30 PM',
                icon: Icons.schedule,
                initiallyExpanded: true,
                isDark: isDark,
                time: "Everyday",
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

  const SleepWakeExpansionTile({
    super.key,
    required this.title,
    required this.icon,
    this.initiallyExpanded = false,
    this.isDark = false,
    required this.time,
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
                        'Motor1',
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
                    value: true,
                    onChanged: (value) {},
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
