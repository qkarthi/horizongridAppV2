import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_state.dart';
import '../../../components/responsive/orientation_layout.dart';
import '../../../components/responsive/screen_type_layouts.dart';
import '../../../components/text_scale_factor_clamper.dart';
import '../../../template/model/scheduler_response.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/custom_images.dart';
import '../../../utils/enums.dart';
import '../../../utils/shared_preference.dart';
import '../../../utils/shared_utility.dart';
import '../../mode/scheduler_list/scheduler_list_layout.dart';
import '../scheduler_shared_utility.dart';

class SchedulerList extends StatefulWidget {
  const SchedulerList({super.key,required this.deviceData});
  final dynamic deviceData;

  @override
  State<SchedulerList> createState() => _SchedulerListState();
}

class _SchedulerListState extends State<SchedulerList> with SingleTickerProviderStateMixin{
  bool showLoading = false;
  String themeChangeModeData = "3";
  late AnimationController _controller;
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();
  Scheduler? scheduler;
  List<String> validSchedules = [];

  @override
  void initState() {
    // TODO: implement initState
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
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
        providers: [BlocProvider<DeviceBloc>(create: (context) => DeviceBloc())],
        child: BlocConsumer<DeviceBloc, DeviceState>(

          listener: (context, state) {
            if (state is ShowDeviceLoaderLoadedState) {
              setState(() {
                showLoading = state.showLoader;
              });
            }

            if (state is GetScheduleLoadedState) {
              scheduler = state.resp;

              validSchedules =
                  scheduler!
                      .asMap()
                      .values
                      .where((entry) => isValidSchedule(entry))
                      .toList();
            }
          },
          builder: (context, DeviceState state) {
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
        Navigator.pop(context);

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

            floatingActionButton: validSchedules.isNotEmpty && validSchedules.length < 10 ? FloatingActionButton(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              onPressed: () {
                setState(() {
                });
              },
              child: Icon(Icons.add),
            ) : null,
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
                        Navigator.pop(context);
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
}
