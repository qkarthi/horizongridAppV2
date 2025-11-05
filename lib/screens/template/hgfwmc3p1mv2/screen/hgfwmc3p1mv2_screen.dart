import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/components/responsive/orientation_layout.dart';
import 'package:horizon_grid_app/components/responsive/screen_type_layouts.dart';
import 'package:horizon_grid_app/screens/device/device_list_dashboard/device_list_dashboard_screen.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/screen/hgfwmc3p1mv2_screen_layouts.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';

import '../../../../utils/route_path.dart';

class DeviceTemplateHGWC3P1MV2Details extends StatefulWidget {
  final bool deviceRunning;
  final bool webSocketConnected;
  final DeviceHGWC3P1MV2? deviceData;

  const DeviceTemplateHGWC3P1MV2Details({
    super.key,
    required this.deviceRunning,
    required this.webSocketConnected,
    this.deviceData,
  });

  @override
  State<DeviceTemplateHGWC3P1MV2Details> createState() =>
      _DeviceTemplateHGWC3P1MV2DetailsState();
}

class _DeviceTemplateHGWC3P1MV2DetailsState
    extends State<DeviceTemplateHGWC3P1MV2Details>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();

  String themeChangeModeData = "3";

  bool showLoading = false;
  bool reload = false;
  bool socketConnected = false;
  bool deviceOnline = true;

  late AnimationController _controller;

  @override
  void initState() {
    // TODO: implement initState
    socketConnected = widget.webSocketConnected;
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<DeviceBloc>(create: (context) => DeviceBloc()),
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
          if (state is GetDeviceONOFFLoadedState) {
            setState(() {
              reload = true;
            });
          }

          if (state is DeviceEditLoadedState) {
            setState(() {
              reload = true;
            });
          }

          if (state is UpdateSharedScopeLoadedState) {
            setState(() {
              reload = true;
            });
          }

          if (state is DeviceThemeModeLoadedState) {
            setState(() {
              themeChangeModeData = state.isDark;
            });
          }

          if (state is SocketConnectionLoadedState) {
            setState(() {
              socketConnected = state.isConnected;
            });
          }
          if (state is GetDeviceOfflineCheckErrorState) {
            setState(() {
              deviceOnline = false;
            });
          }
          if (state is GetDeviceOfflineCheckLoadedState) {
            setState(() {
              deviceOnline = state.checkResponse.value == 1;
            });
          }
        },
        builder: (context, DeviceState state) {
          return buildScreenTypeLayout();
        },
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
        if (Navigator.canPop(context)) {
          if (deviceOnline) {
            Navigator.pop(context, reload);
          } else {
            Navigator.pop(context, 1);
          }
        } else {
          GoRouter.of(context).pushReplacementNamed(RoutePath.deviceScreen);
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          if (deviceOnline) {
                            Navigator.pop(context, reload);
                          } else {
                            Navigator.pop(context, 1);
                          }
                        } else {
                          GoRouter.of(context).pushReplacementNamed(RoutePath.deviceScreen);
                          // WidgetsBinding.instance.addPostFrameCallback((_) {
                          //   Navigator.pushReplacement(
                          //     context,
                          //     MaterialPageRoute(
                          //       builder:
                          //           (context) => DeviceListDashboardScreen(),
                          //     ),
                          //   );
                          // });
                        }
                      },
                      child: Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Row(
                      children: [
                        Container(
                          height: 15,
                          width: 20,
                          decoration: BoxDecoration(
                            color: socketConnected ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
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
                        SizedBox(width: 50),
                      ],
                    ),
                    Container(),
                  ],
                ),
              ),
            ),
            body: Stack(
              children: [
                screenType == ScreenTypeEnum.sm.index
                    ? buildContentSmall(widget.deviceRunning, widget.deviceData)
                    : (screenType == ScreenTypeEnum.md.index
                        ? buildContentMedium(
                          widget.deviceRunning,
                          widget.deviceData,
                        )
                        : buildContentLarge(
                          widget.deviceRunning,
                          widget.deviceData,
                        )),
                buildCircleProgressLoader(showLoading, _controller, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
