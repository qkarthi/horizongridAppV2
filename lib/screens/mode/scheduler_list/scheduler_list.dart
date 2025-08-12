import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/components/responsive/orientation_layout.dart';
import 'package:horizon_grid_app/components/responsive/screen_type_layouts.dart';
import 'package:horizon_grid_app/components/text_scale_factor_clamper.dart';
import 'package:horizon_grid_app/model/device/raw_dynamic_request.dart';
import 'package:horizon_grid_app/screens/mode/component.dart' show getFirstInvalidScheduleKey;
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/screens/template/model/scheduler_response.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_list/scheduler_list_layout.dart';
import 'package:horizon_grid_app/screens/mode/scheduler_shared_utility.dart';

class SchedulerList extends StatefulWidget {
  const SchedulerList({super.key, required this.deviceData});

  final dynamic deviceData;

  @override
  State<SchedulerList> createState() => _SchedulerListState();
}

class _SchedulerListState extends State<SchedulerList>
    with SingleTickerProviderStateMixin {
  bool showLoading = false;
  bool? is2motor;

  String? deviceName1;
  String? deviceName2; String themeChangeModeData = "3";
  String? invalidKey;
  String? deviceId;

  int reloadIndex = 0;

  late AnimationController _controller;
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();
  Scheduler? scheduler;
  Map<String, String>? validSchedules;
  BuildContext? deviceBlocContext;

  DeviceHGWC3P1MV2? templateHGWC3P1MV2;
  DeviceHGWC3P2MV1? templateHGWC3P2MV1;

  @override
  void initState() {
    // TODO: implement initState
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    if (widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P1MV2_0.value) {
      templateHGWC3P1MV2 = widget.deviceData;
      is2motor = false;
      deviceId = templateHGWC3P1MV2!.id;
      deviceName1 = templateHGWC3P1MV2!.appliances![0].a1![0].name;
      deviceName2 = "";
    } else if (widget.deviceData!.template.toString() ==
        TemplateEnum.HGWC3P2MV1_0.value) {
      templateHGWC3P2MV1 = widget.deviceData;
      is2motor = true;
      deviceId = templateHGWC3P2MV1!.id;
      deviceName1 = templateHGWC3P2MV1!.appliances![0].a1![0].name;
      deviceName2 = templateHGWC3P2MV1!.appliances![0].a2![0].name;
    }

    getThemeData();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    return TextScaleFactorClamper(
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DeviceBloc>(create: (context) => DeviceBloc()),
        ],
        child: BlocConsumer<DeviceBloc, DeviceState>(
          listener: (context, state) {
            if (state is ShowDeviceLoaderLoadedState) {
              setState(() {
                showLoading = state.showLoader;
              });
            }

            if (state is GetScheduleLoadedState) {
              setState(() {
                reloadIndex++;
              });

              scheduler = state.resp;

              validSchedules = Map.fromEntries(
                scheduler!.asMap().entries.where(
                  (entry) => isValidSchedule(entry.value),
                ),
              );

              invalidKey = getFirstInvalidScheduleKey(scheduler!.asMap());
            }
          },
          builder: (context, DeviceState state) {
            deviceBlocContext = context;
            return buildScreenTypeLayout();
          },
        ),
      ),
    );
  }



  Widget buildScreenTypeLayout() {
    return ScreenTypeLayout(
      mobile: OrientationLayout(
        portrait: buildContent(ScreenTypeEnum.sm.index),
        landscape: buildContent(ScreenTypeEnum.md.index),
      ),
      tablet: OrientationLayout(
        portrait: buildContent(ScreenTypeEnum.md.index),
        landscape: buildContent(ScreenTypeEnum.lg.index),
      ),
      desktop: OrientationLayout(
        portrait: buildContent(ScreenTypeEnum.lg.index),
        landscape: buildContent(ScreenTypeEnum.lg.index),
      ),
    );
  }

  Widget buildContent(screenType) {
    var brightness = MediaQuery.of(context).platformBrightness;
    bool isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        if (reloadIndex! > 1) {
          Navigator.pop(context, true);
        } else {
          Navigator.pop(context);
        }

        return false;
      },
      child: SafeArea(
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarBrightness: Brightness.light,
            // systemNavigationBarColor: Colors.white,
            statusBarColor:
                isDark
                    ? CustomColors.primaryColor
                    : CustomColors.darkPrimaryColor,
          ),
          child: Scaffold(
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

            floatingActionButton:
                validSchedules != null && validSchedules!.length < 10
                    ? FloatingActionButton(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      onPressed: () {
                        GoRouter.of(context)
                            .push(
                              RoutePath.schedulePageScreen,
                              extra: RawDynamic(
                                data: {
                                  "deviceId": deviceId,
                                  "is2motor": is2motor,
                                  "validSchedules": validSchedules,
                                  "selectedSchedule": "",
                                  "index": invalidKey,
                                  "deviceName1": deviceName1,
                                  "deviceName2": deviceName2,
                                },
                              ),
                            )
                            .then(
                              (value) => value != null ? _pageReload() : null,
                            );
                      },
                      child: Icon(Icons.add),
                    )
                    : null,
            key: _scaffoldState,
            backgroundColor: isDark ? CustomColors.primaryColor : Colors.white,
            endDrawerEnableOpenDragGesture: true,
            drawerEdgeDragWidth: MediaQuery.of(context).size.width * 0.2,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                padding: EdgeInsets.only(left: 16, right: 16),
                height: 60,
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? CustomColors.darkPrimaryColor
                          : CustomColors.primaryColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (reloadIndex > 1) {
                          Navigator.pop(context, true);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          CustomImages.dashLogo,
                          width: 170,
                          height: 30,
                          semanticsLabel: 'Dart Logo',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: Stack(
              children: [
                screenType == ScreenTypeEnum.sm.index
                    ? buildContentSmall(widget.deviceData!)
                    : (screenType == ScreenTypeEnum.md.index
                        ? buildContentMedium(widget.deviceData!)
                        : buildContentLarge(widget.deviceData!)),
                buildCircleProgressLoader(showLoading, _controller, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _pageReload() {
    RawDynamic request = RawDynamic(data: {'id': deviceId});
    BlocProvider.of<DeviceBloc>(
      deviceBlocContext!,
    ).add(GetScheduleEvent(request));
  }
}
