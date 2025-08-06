import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/components/responsive/orientation_layout.dart';
import 'package:horizon_grid_app/components/responsive/screen_type_layouts.dart';
import 'package:horizon_grid_app/components/text_scale_factor_clamper.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/model/device/raw_dynamic_request.dart';
import 'package:horizon_grid_app/screens/mode/scheduler/scheduler_layout.dart';

class SchedulerPage extends StatefulWidget {
  const SchedulerPage({super.key, this.scheduleData});
  final RawDynamic? scheduleData;
  @override
  State<SchedulerPage> createState() => _SchedulerPageState();
}

class _SchedulerPageState extends State<SchedulerPage>
    with SingleTickerProviderStateMixin {
  bool showLoading = false;
  String themeChangeModeData = "3";
  late AnimationController _controller;
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();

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
                    ? buildContentSmall(widget.scheduleData)
                    : (screenType == ScreenTypeEnum.md.index
                    ? buildContentMedium(widget.scheduleData)
                    : buildContentLarge(widget.scheduleData)),
                buildCircleProgressLoader(showLoading, _controller, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
