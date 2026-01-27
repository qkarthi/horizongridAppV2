import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/bloc/device_list_page/device_list_bloc.dart';
import 'package:horizon_grid_app/components/responsive/orientation_layout.dart';
import 'package:horizon_grid_app/components/responsive/screen_type_layouts.dart';
import 'package:horizon_grid_app/components/text_scale_factor_clamper.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_drawer.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';

import 'device_list_dashboard_screen_layouts.dart';

class DeviceListDashboardScreen extends StatefulWidget {
  const DeviceListDashboardScreen({super.key});

  @override
  State<DeviceListDashboardScreen> createState() =>
      _DeviceListDashboardScreenState();
}

class _DeviceListDashboardScreenState extends State<DeviceListDashboardScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();
  bool showLoading = false;
  String themeChangeModeData = "3";
  late AnimationController _controller;

  String? email;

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
    themeChangeModeData = themeMode ?? "3";
  }

  @override
  Widget build(BuildContext context) {
    return TextScaleFactorClamper(
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DeviceBloc>(create: (context) => DeviceBloc()),
          BlocProvider<DeviceListBloc>(create: (context) => DeviceListBloc(context.read<DeviceBloc>())),
          BlocProvider<AuthBloc>(create: (context) => AuthBloc()),
        ],
        child: BlocConsumer<DeviceBloc, DeviceState>(
          buildWhen: (context, state) {
            return (state is GetDeviceListInitialState);
          },
          listener: (context, state) {

            if (state is ShowDeviceLoaderLoadedState) {
              setState(() {
                showLoading = state.showLoader;
              });
            }

            if (state is GetDeviceListLoadedState) {
              email =
                  state.resp.userDetails != null &&
                          state.resp.userDetails!.email != null &&
                          state.resp.userDetails!.email!.isNotEmpty
                      ? state.resp.userDetails!.email
                      : "Test@gmail.com";
            }

            if (state is DeviceThemeModeLoadedState) {
              setState(() {
                themeChangeModeData = state.isDark;
              });
            }


          },
          builder: (context, DeviceState state) {
            return BlocConsumer<DeviceListBloc, DeviceListState>(
              buildWhen: (context, state) {
                return (state is GetDeviceListInitialState);
              },
              listener: (context, state) {


              },
              builder: (context, DeviceListState state) {
                return buildScreenTypeLayout();
              },
            );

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
        willPopScope();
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
            backgroundColor:
                showLoading
                    ? Colors.white
                    : isDark
                    ? CustomColors.primaryColor
                    : Colors.white,
            endDrawer: CustomDrawer(
              email: email ?? "N/A",
              isDark: themeChangeModeData,
            ),
            endDrawerEnableOpenDragGesture: true,
            drawerEdgeDragWidth: MediaQuery.of(context).size.width * 0.2,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(),
                    Row(
                      children: [
                        SizedBox(width: 10),
                        BlocBuilder<DeviceBloc, DeviceState>(
                          buildWhen: (previous, current) =>
                          current is SocketConnectionLoadedState,
                          builder: (context, state) {
                            final socketConnected =
                                state is SocketConnectionLoadedState && state.isConnected;
                            return Container(
                              height: 15,
                              width: 20,
                              decoration: BoxDecoration(
                                color: socketConnected ? Colors.green : Colors.red,
                                shape: BoxShape.circle,
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 10),
                        Align(
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            CustomImages.dashLogo,
                            width: 170,
                            height: 30,
                            semanticsLabel: 'Dart Logo',
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: InkWell(
                        onTap: () {
                          _scaffoldState.currentState?.openEndDrawer();
                        },
                        child: const Icon(
                          Icons.menu_rounded,
                          size: 30,
                          // blendMode: BlendMode.src,
                          color: Colors.white,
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
                    ? buildContentSmall()
                    : (screenType == ScreenTypeEnum.md.index
                        ? buildContentMedium()
                        : buildContentLarge()),
                Container(
                  color: isDark ? Colors.black : Colors.white,
                  child: buildCircleProgressLoader(
                    showLoading,
                    _controller,
                    isDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
