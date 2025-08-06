import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart' show DeviceBloc;
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/components/responsive/orientation_layout.dart'
    show OrientationLayout;
import 'package:horizon_grid_app/components/responsive/screen_type_layouts.dart'
    show ScreenTypeLayout;
import 'package:horizon_grid_app/components/text_scale_factor_clamper.dart'
    show TextScaleFactorClamper;
import 'package:horizon_grid_app/utils/custom_colors.dart' show CustomColors;
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/enums.dart' show ScreenTypeEnum;
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/model/device/device_list_response.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/screens/device/device_details/device_details_layout.dart';

class DeviceDetails extends StatefulWidget {
  final bool deviceRunning;
  final bool webSocketConnected;
  final DeviceDetailsListModel? deviceData;

  const DeviceDetails({
    super.key,
    required this.deviceRunning,
    required this.webSocketConnected,
    this.deviceData,
  });

  @override
  State<DeviceDetails> createState() => _DeviceDetailsState();
}

class _DeviceDetailsState extends State<DeviceDetails>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey<ScaffoldState>();

  bool showLoading = false;
  bool reload = false;
  String themeChangeModeData = "3";
  bool socketConnected = false;
  late AnimationController _controller;
  bool deviceOnline=true;

  @override
  void initState() {
    // TODO: implement initState
    socketConnected=widget.webSocketConnected;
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
        if(deviceOnline) {
          Navigator.pop(context, reload);
        }
        else{
          Navigator.pop(context, 1);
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
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.pop(context, reload);
                      },
                      child: Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    SizedBox(width: 20,),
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

                    Row(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            GoRouter.of(context).pushNamed(
                              RoutePath.logsPageScreen,
                              // extra: widget.deviceData!.id,
                              extra : "534b0bc0-3c76-11f0-b3a7-cde7f4b138d8"
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0), // 👈 adjust as needed
                            child: SvgPicture.asset(
                              "assets/images/activity_log_icon.svg",
                              height: 25,
                              width: 25,
                              color: Colors.white,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Container(
                          height: 20,
                          width: 20,
                          margin: EdgeInsets.only(left: 10),
                          decoration: BoxDecoration(
                            color: socketConnected ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // appBar: AppBar(
            //   centerTitle: true,
            //   backgroundColor: isDark ? Colors.black : Colors.black,
            //   shape: const RoundedRectangleBorder(
            //     borderRadius: BorderRadius.only(
            //       bottomRight: Radius.circular(15),
            //       bottomLeft: Radius.circular(15),
            //     ),
            //   ),
            //   title: Row(
            //     mainAxisAlignment: MainAxisAlignment.center,
            //     children: [
            //       Container(
            //         height: 15,
            //         width: 20,
            //         decoration: BoxDecoration(
            //           color: socketConnected ? Colors.green : Colors.red,
            //           shape: BoxShape.circle,
            //         ),
            //       ),
            //       Expanded(
            //         child: Align(
            //           alignment: Alignment.center,
            //           child: SvgPicture.asset(
            //             "assets/images/dash_logo.svg",
            //             width: 170,
            //             height: 30,
            //             semanticsLabel: 'Dart Logo',
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            //   systemOverlayStyle: const SystemUiOverlayStyle(
            //     // Status bar color
            //     statusBarColor: Colors.white,
            //
            //     // Status bar brightness (optional)
            //     statusBarIconBrightness: Brightness.dark,
            //     // For Android (dark icons)
            //     statusBarBrightness: Brightness.light, // For iOS (dark icons)
            //   ),
            //   actions: [
            //     GestureDetector(
            //       onTap: () {},
            //       child: const Icon(
            //         Icons.menu_rounded,
            //         size: 30,
            //         // blendMode: BlendMode.src,
            //         color: Colors.white,
            //       ),
            //     ),
            //   ],
            // ),
            body: Stack(
              children: [
                screenType == ScreenTypeEnum.sm.index
                    ? buildContentSmall(
                      widget.deviceRunning,
                      widget.deviceData,
                    )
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
