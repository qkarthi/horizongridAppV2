import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/bloc/auth/auth_event.dart';
import 'package:horizon_grid_app/bloc/auth/auth_state.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/account/login_response_model.dart';
import 'package:horizon_grid_app/model/device/device_edit_request.dart';
import 'package:horizon_grid_app/model/device/device_list_response.dart';
import 'package:horizon_grid_app/screens/template/generic&code01.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv1/model/hgfwmc3p1mv1.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv1/screen/hgfwmc3p1mv1_screen.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/screen/hgfwmc3p1mv2_screen.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/screen/hgfwmc3p2mv1_screen.dart';
import 'package:horizon_grid_app/screens/template/hghwwsv1.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/search_dropdown.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/utils/web_socket/check_connectivity.dart';
import 'package:horizon_grid_app/utils/web_socket/manage_device_status.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';
import 'package:water_animation/water_animation.dart';

class WidgetDeviceListDashboardScreen extends StatefulWidget {
  const WidgetDeviceListDashboardScreen({super.key, required this.screenType});

  final int screenType;

  @override
  State<WidgetDeviceListDashboardScreen> createState() =>
      _WidgetDeviceListDashboardScreenState();
}

class _WidgetDeviceListDashboardScreenState
    extends State<WidgetDeviceListDashboardScreen>
    with WidgetsBindingObserver {
  DeviceListResponseModel? deviceList;

  String themeChangeModeData = "3";
  int previousAppLifeCycle = AppLifeCycleStateEnum.newState.index;

  bool socketConnected = false;
  bool clearDeviceOfflineList = true;
  bool? internetConnected;
  bool isDark = false;
  List deviceOffline = [];

  // Connectivity Check
  final connectivity = ConnectionStatusSingleton();
  Map<String, dynamic> data = {};
  List<ManageDevices> devicesStatus = [];

  // Theme
  var session = PreferenceHelper();

  // Priority DropDown
  List<DeviceEditRequest> devicePriority =
      []; // To Stored Selected Priority Device Data
  List<DropDownValueModelParent> parentDropDown =
      []; // Parent List which share data to dropdowns list when priority changes
  List<DropDownValueModel> firstDropDown = [];
  List<DropDownValueModel> secondDropDown = [];
  List<DropDownValueModel> thirdDropDown = [];

  SingleValueDropDownController dropDownController1 =
      SingleValueDropDownController();
  SingleValueDropDownController dropDownController2 =
      SingleValueDropDownController();
  SingleValueDropDownController dropDownController3 =
      SingleValueDropDownController();

  static BuildContext? deviceBlocContext;
  BuildContext? authBlocContext;

  //Storing blocContext after app goes background

  //App State Functions
  // handleAppCycleState() {
  //   AppLifecycleListener(
  //     onResume: () => _handleTransition('resume'),
  //     onInactive: () => _handleTransition('inactive'),
  //     onPause: () => _handleTransition('pause'),
  //     onDetach: () => _handleTransition('detach'),
  //   );
  // }

  void _handleTransition(AppLifecycleState state) {
    //previousAppLifeCycle used make sure app reloaded when app in paused which completed is shutdown it activity....

    if (state == AppLifecycleState.resumed &&
        (previousAppLifeCycle == AppLifeCycleStateEnum.paused.index ||
            previousAppLifeCycle == AppLifeCycleStateEnum.newState.index)) {
      previousAppLifeCycle = AppLifeCycleStateEnum.resumed.index;
      checkNetworkAndFetchAPIFunction();
    } else if (state == AppLifecycleState.paused) {
      previousAppLifeCycle = AppLifeCycleStateEnum.paused.index;
      WebsocketPool.disposeAll();
    } else {
      if (previousAppLifeCycle != AppLifeCycleStateEnum.paused.index) {
        previousAppLifeCycle = AppLifeCycleStateEnum.otherState.index;
      }
    }

    // if (state == AppLifecycleState.resumed) {
    //   checkNetworkAndFetchAPIFunction();
    // } else if (state == AppLifecycleState.paused) {
    //   WebsocketPool.disposeAll();
    // }
  }

  @override
  void initState() {
    //Storing device bloc context
    internetConnected = null;
    connectivity.initialize(); //
    getThemeData();
    checkNetworkAndFetchAPIFunction();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _handleTransition(state);
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );
    themeChangeModeData = themeMode ?? "3";
  }

  @override
  void dispose() {
    WebsocketPool.disposeInstance("0");
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenerDeviceBloc(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            _listenerAuthBloc(context, state);
          },
          builder: (context, AuthState state) {
            authBlocContext = context;
            return body(context);
          },
        );
      },
    );
  }

  // Device Bloc Functions   ---------------------------------------------
  _listenerDeviceBloc(context, state) async {
    //Internet State
    if (state is InternetConnectionLoadedState) {
      setState(() {
        internetConnected = state.isConnected;
      });
    }

    //List State
    if (state is GetDeviceListLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetDeviceListErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      showAppToast(
        msg: "${state.error}",
        textColor: CustomColors.darkPrimaryColor,
        bgColor: CustomColors.containerBG,
      );
    } else if (state is GetDeviceListLoadedState) {
      deviceList = state.resp;
      //log("List Bloc"+state.resp.toJson().toString());

      if (deviceList != null &&
          deviceList!.deviceDetails != null &&
          deviceList!.deviceDetails!.isNotEmpty) {
        if (clearDeviceOfflineList) {
          deviceOffline.clear();
        }

        _addPriorityDropDownFunction();
        _handleApiResponseTemplateFunction();
        setState(() {
          clearDeviceOfflineList = true;
        });

        // Connect and listen to socket only On and off status
        _connectAndListenWebSocketFunction();
      }

      //Valid session expired after api hit
      _sessionExpireFunction();
      updateLightStatus();
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }

    //Theme State
    if (state is DeviceThemeModeLoadedState) {
      setState(() {
        themeChangeModeData = state.isDark;
      });
    }

    //Device Priority Edit STate
    if (state is DeviceEditLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is DeviceEditErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is DeviceEditLoadedState) {
      int index = state.index + 1;

      if (index < devicePriority.length) {
        BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
          DeviceEditEvent(
            devicePriority[index],
            devicePriority[index].deviceId!,
            index,
          ),
        );
      } else {
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(ShowDeviceAuthLoaderEvent(false));
        BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(0));
      }
    }
  }

  _addPriorityDropDownFunction() {
    deviceList!.deviceDetails!.sort(
      (a, b) => (a['priority'] != null &&
                  a['priority'].toString().isNotEmpty &&
                  a['priority'] != "0"
              ? a['priority'] is int
                  ? a['priority']
                  : int.parse(a['priority'])
              : 9999)
          .compareTo(
            b['priority'] != null &&
                    b['priority'].toString().isNotEmpty &&
                    b['priority'] != "0"
                ? b['priority'] is int
                    ? b['priority']
                    : int.parse(b['priority'])
                : 9999,
          ),
    );
  }

  _handleApiResponseTemplateFunction() {
    devicesStatus.clear();
    for (var (devicesElement as Map<String, dynamic>)
        in deviceList!.deviceDetails!) {
      devicesElement['status'] =
          deviceOffline.contains(devicesElement['id'])
              ? false
              : devicesElement['status'];

      //Template 3P1MV1 function
      handlingTemplate3P1MV1(devicesElement);

      //Template 3P1MV12 functions
      handlingTemplate3P1MV2(devicesElement);

      //Template 3P2MV12 functions
      handlingTemplate3P2MV2(devicesElement);
    }
  }

  //Template 3P1MV1
  handlingTemplate3P1MV1(Map<String, dynamic> devicesElement) {
    if (devicesElement['template'].toString() ==
        TemplateEnum.HGWC3P1MV1_0.value) {
      DeviceFWMC3P1MV1 deviceFWMC3P1MV1 = DeviceFWMC3P1MV1.fromJson(
        devicesElement,
      );
      if (deviceFWMC3P1MV1.appliances!.isNotEmpty) {
        for (var appliancesElement in devicesElement['appliances']! as List) {
          for (
            int index = 0;
            index < appliancesElement['a1']!.length;
            index++
          ) {
            //Adding device current status
            devicesStatus.add(
              ManageDevices(
                id: devicesElement['id'].toString(),
                appliancesStatus: [
                  ManageDeviceApplianceStatus(
                    devicesStatus:
                        appliancesElement['a1']![index]['status'] == "1",
                    id: "a${index + 1}sta",
                  ),
                ],
              ),
            );
          }
        }

        // adding websocket first msg data
        data.addEntries(
          {
            devicesElement['id'].toString(): {
              "TIME_SERIES": ["a1sta", "a1st", "l"],
            },
          }.entries,
        );
      } else {
        // adding device status as offline
        devicesStatus.add(
          ManageDevices(
            id: "0",
            appliancesStatus: [
              ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
            ],
          ),
        );
      }
    }
  }

  //Template 3P1MV2
  handlingTemplate3P1MV2(Map<String, dynamic> devicesElement) {
    if (devicesElement['template'].toString() ==
        TemplateEnum.HGWC3P1MV2_0.value) {
      DeviceHGWC3P1MV2 deviceHGWC3P1MV2 = DeviceHGWC3P1MV2.fromJson(
        devicesElement,
      );
      if (deviceHGWC3P1MV2.appliances!.isNotEmpty) {
        for (var appliancesElement in devicesElement['appliances']) {
          for (
            int index = 0;
            index < appliancesElement['a1']!.length;
            index++
          ) {
            //Adding device current status
            devicesStatus.add(
              ManageDevices(
                id: devicesElement['id'].toString(),
                appliancesStatus: [
                  ManageDeviceApplianceStatus(
                    devicesStatus:
                        appliancesElement['a1'][index]['status'] == "1",
                    id: "a${index + 1}sta",
                  ),
                ],
              ),
            );
          }
        }

        // adding websocket first msg data
        data.addEntries(
          {
            devicesElement['id'].toString(): {
              "TIME_SERIES": ["j"],
            },
          }.entries,
        );
      } else {
        //Adding device status as offline
        devicesStatus.add(
          ManageDevices(
            id: "0",
            appliancesStatus: [
              ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
            ],
          ),
        );
      }
    }
  }

  //Template 3P2MV2
  handlingTemplate3P2MV2(Map<String, dynamic> devicesElement) {
    if (devicesElement['template'].toString() ==
        TemplateEnum.HGWC3P2MV1_0.value) {
      DeviceHGWC3P2MV1 deviceHGWC3P2MV1 = DeviceHGWC3P2MV1.fromJson(
        devicesElement,
      );
      if (deviceHGWC3P2MV1.appliances != null &&
          deviceHGWC3P2MV1.appliances!.isNotEmpty) {
        // adding current device status
        devicesStatus.add(
          ManageDevices(
            id: devicesElement['id'].toString(),
            appliancesStatus: [
              ManageDeviceApplianceStatus(
                devicesStatus:
                    deviceHGWC3P2MV1.appliances![0].a1![0].status == "1",
                id: "a1sta",
              ),
              ManageDeviceApplianceStatus(
                devicesStatus:
                    deviceHGWC3P2MV1.appliances![0].a2![0].status == "1",
                id: "a2sta",
              ),
            ],
          ),
        );

        //adding websocket first msg data
        data.addEntries(
          {
            devicesElement['id'].toString(): {
              "TIME_SERIES": ["a1sta", "a1st", "a2sta", "a2st"],
            },
          }.entries,
        );
      } else {
        //adding device status as offline
        devicesStatus.add(
          ManageDevices(
            id: "0",
            appliancesStatus: [
              ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
            ],
          ),
        );
      }
    } else {
      //adding device status as offline
      devicesStatus.add(
        ManageDevices(
          id:
              devicesElement['id'] != null &&
                      devicesElement['id'].toString().isNotEmpty
                  ? devicesElement['id']
                  : "0",
          appliancesStatus: [
            ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
          ],
        ),
      );
    }
  }

  _sessionExpireFunction() async {
    if (deviceList?.userDetails?.fname == "NA") {
      final preferenceHelper = PreferenceHelper();
      final data = await preferenceHelper.getString(
        PreferenceHelper.USER_DETAILS,
      );

      if (data!.isNotEmpty == true) {
        final correctedData = data
            .replaceAllMapped(
              RegExp(r'(\w+):'),
              (match) => '"${match[1]}":',
            ) // Add quotes to keys
            .replaceAllMapped(
              RegExp(r':\s*([^,"{\}\[\]]+)'),
              (match) => ': "${match[1]}"',
            ); // Add quotes to string values

        final Map<String, dynamic> user = jsonDecode(correctedData);

        LoginRequest loginRequest = LoginRequest(
          username: user['username'],
          password: user['password'],
        );

        BlocProvider.of<AuthBloc>(
          authBlocContext!,
        ).add(GetAuthTokenEvent(loginRequest));
      } else {
        GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
        showAppToast(
          msg: "Session expired, Please login again to continue.",
          bgColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  // Auth Bloc Functions  -----------------------------------------------
  _listenerAuthBloc(context, state) {
    if (state is GetAuthTokenLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetAuthTokenErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      showAppToast(
        msg: state.error,
        textColor: CustomColors.darkPrimaryColor,
        bgColor: CustomColors.containerBG,
      );
      GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
    } else if (state is GetAuthTokenLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      if (state.resp.token!.isNotEmpty) {
        session.saveString(PreferenceHelper.TOKEN, "${state.resp.token}");
        //checkNetworkAndFetchAPIFunction();
      } else {
        showAppToast(
          msg: "Auth token is empty",
          textColor: CustomColors.darkPrimaryColor,
          bgColor: CustomColors.containerBG,
        );
        GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
      }
    }
  }

  // UI ----------------------------------------

  Widget body(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return internetConnected != null
        ? RefreshIndicator(
          onRefresh: () async {
            checkNetworkAndFetchAPIFunction();
          },
          child: ListView(
            physics: AlwaysScrollableScrollPhysics(),
            children:
                internetConnected!
                    ? [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),

                        child:
                            deviceList != null
                                ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 20),
                                    loginDetails(),
                                    SizedBox(height: 20),
                                    listBody(),
                                  ],
                                )
                                : SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.85,
                                  child: Center(
                                    child: Text(
                                      "Devices not found...",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 20,
                                        fontFamily: AppConstants.poppinsFamily,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                      ),
                    ]
                    : [internetConnectError(context)],
          ),
        )
        : Container();
  }

  // User Login UI ----------------------------

  Widget loginDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${deviceList!.userDetails != null && deviceList!.userDetails!.fname != null ? deviceList!.userDetails!.fname.toString().capitalize() : ""} ${deviceList!.userDetails!.lname != null ? deviceList!.userDetails!.lname.toString().capitalize() : ""}",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: switchThemeColorDarkToWhite(),
                fontSize: 20,
              ),
            ),

            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Last Login On : ",
                    style: TextStyle(
                      color: Colors.grey,
                      fontFamily: AppConstants.poppinsFamily,
                      fontSize: 12,
                    ),
                  ),
                  TextSpan(
                    text:
                        deviceList!.userDetails != null &&
                                deviceList!.userDetails!.lastLogin != null &&
                                deviceList!.userDetails!.lastLogin! > 0
                            ? formatTimestamp(
                              deviceList!.userDetails!.lastLogin,
                            )
                            : "-",
                    style: TextStyle(
                      color: switchThemeColorDarkToWhite(),
                      fontFamily: AppConstants.poppinsFamily,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
        deviceList != null &&
                deviceList!.deviceDetails != null &&
                deviceList!.deviceDetails!.length > 2
            ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setDropDownValuesFunction();
                _showPriorityDialog(parentDropDown);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                decoration: BoxDecoration(
                  color: switchThemeColorDarkToWhite(),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade100, width: 1),
                ),
                child: Text(
                  "Sort",
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppConstants.poppinsFamily,
                    fontWeight: FontWeight.w500,
                    color: switchThemeColorWhiteToDark(),
                  ),
                ),
              ),
            )
            : Container(),
      ],
    );
  }

  // List UI -----------------------------------

  Widget listBody() {
    return ListView.builder(
      itemCount: deviceList!.deviceDetails!.length,
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return devices(index);
      },
    );
  }

  Widget devices(devicesIndex) {
    return GestureDetector(
      child: Container(
        padding: EdgeInsets.all(8),

        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),

          border: Border.all(
            color:
                isDark ? CustomColors.darkPrimaryColor : Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            deviceNameBuilder(
              (deviceList!.deviceDetails![devicesIndex]
                  as Map<String, dynamic>)['name'],
            ),
            SizedBox(height: 4),
            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P1MV1_0.value)
              deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P1MV1(
                    DeviceFWMC3P1MV1.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P1MV2_0.value)
              deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P1MV2(
                    DeviceHGWC3P1MV2.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P2MV1_0.value)
              deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P2MV1(
                    DeviceHGWC3P2MV1.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.generic.value)
              deviceOffStatusBuilder(
                DeviceGeneric.fromJson(
                  deviceList!.deviceDetails![devicesIndex],
                ).lastDisconnected,
                true,
              ),

            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.CODE_01.value)
              deviceOffStatusBuilder(
                DeviceCode01.fromJson(
                  deviceList!.deviceDetails![devicesIndex],
                ).lastDisconnected,
                true,
              ),

            if (deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWWSV1_0.value)
              templateHGFWWSV1(
                DeviceWeatherStation.fromJson(
                  deviceList!.deviceDetails![devicesIndex],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget deviceNameBuilder(name) {
    return Center(
      child: Text(
        name.toString().capitalize() ?? "-",
        style: TextStyle(
          color: switchThemeColorDarkToWhite(),
          fontFamily: AppConstants.poppinsFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Priority Dropdown UI------------------------

  void _showPriorityDialog(parentListData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder:
              (statefulContext, setState) => Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: switchThemeColorWhiteToDark(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 20,
                    children: [
                      Text(
                        'Sort Devices',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppConstants.poppinsFamily,
                          color:
                              isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                      ),
                      priorityDropdownSearch(
                        1,
                        dropDownController1,
                        setState,
                        statefulContext,
                      ),
                      priorityDropdownSearch(
                        2,
                        dropDownController2,
                        setState,
                        statefulContext,
                      ),
                      priorityDropdownSearch(
                        3,
                        dropDownController3,
                        setState,
                        statefulContext,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 19.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: elevatedButton(
                                () {
                                  Navigator.of(context).pop();
                                },
                                "Cancel",
                                8,
                                Colors.red,
                                Colors.white,
                              ),
                            ),

                            SizedBox(width: 16),
                            Expanded(
                              child: elevatedButton(
                                () {
                                  if (dropDownController1.dropDownValue !=
                                          null &&
                                      dropDownController2.dropDownValue !=
                                          null &&
                                      dropDownController3.dropDownValue !=
                                          null) {
                                    for (var element in parentDropDown) {
                                      int prior =
                                          dropDownController1
                                                      .dropDownValue!
                                                      .value ==
                                                  element.value
                                              ? 1
                                              : dropDownController2
                                                      .dropDownValue!
                                                      .value ==
                                                  element.value
                                              ? 2
                                              : dropDownController3
                                                      .dropDownValue!
                                                      .value ==
                                                  element.value
                                              ? 3
                                              : 10;
                                      devicePriority.add(
                                        DeviceEditRequest(
                                          prior: prior,
                                          deviceId: element.value,
                                        ),
                                      );
                                    }

                                    BlocProvider.of<DeviceBloc>(
                                      deviceBlocContext!,
                                    ).add(
                                      DeviceEditEvent(
                                        devicePriority[0],
                                        devicePriority[0].deviceId!,
                                        0,
                                      ),
                                    );
                                    // Save logic
                                    Navigator.of(context).pop();
                                  } else {
                                    showAppToast(
                                      msg:
                                          "Please select an option for all dropdown",
                                      bgColor: Colors.red,
                                      textColor: Colors.white,
                                    );
                                  }
                                },
                                "Update",
                                8,
                                isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                                isDark ? Colors.black : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        );
      },
    );
  }

  Widget priorityDropdownSearch(index, controller, setState, context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Device $index",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            fontFamily: AppConstants.poppinsFamily,
            color: isDark ? Colors.white : Colors.grey.shade600,
          ),
        ),
        SizedBox(height: 8),
        DropDownTextField(
          controller: controller,
          clearOption: true,
          readOnly: true,
          dropdownRadius: 16,
          listPadding: ListPadding(top: 10, bottom: 10),
          enableSearch: true,
          dropDownItemCount: 5,
          listTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: AppConstants.poppinsFamily,
          ),
          textStyle: TextStyle(color: Colors.black87, fontSize: 16),

          textFieldDecoration: InputDecoration(
            hintText: "Choose a motor",
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              vertical: 14.0,
              horizontal: 18.0,
            ),
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 16),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
            ),
          ),

          clearIconProperty: IconProperty(color: Colors.red.shade400, size: 22),
          dropDownIconProperty: IconProperty(
            color: Colors.blueAccent,
            size: 24,
          ),

          searchTextStyle: TextStyle(color: Colors.black87, fontSize: 16),
          searchDecoration: InputDecoration(
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            hintText: "Search motor...",
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),

          validator: (value) {
            if (value == null) {
              return "Motor selection is required";
            }
            return null;
          },

          dropDownList:
              index == 1
                  ? firstDropDown
                  : index == 2
                  ? secondDropDown
                  : thirdDropDown,
          onChanged: (val) {
            setState(() {
              dropDownFunction();
            });
          },
        ),
      ],
    );
  }

  // Template List UI------------------------------

  Widget templateHGFWMC3P1MV1(DeviceFWMC3P1MV1 deviceDetails) {
    return GestureDetector(
      onTap: () {
        if (deviceDetails.status!) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceTemplateHGFWMC3P1MV1Details(
                    deviceRunning: checkMotorRunningFunction(
                      deviceDetails.id,
                      0,
                    ),
                    deviceData: deviceDetails,
                    webSocketConnected: socketConnected,
                  ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(1));
            }
            if (value != null && value == 1) {
              setState(() {
                clearDeviceOfflineList = false;
              });
              deviceOffline.add(
                devicesStatus[devicesStatus.indexWhere(
                      (element) => element.id == deviceDetails.id,
                    )]
                    .id,
              );
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(2));
            }
          });
        }
      },
      child: deviceMotorUIBuilder(
        id: deviceDetails.id,
        index: 0,
        name: deviceDetails.appliances![0].a1![0].name ?? "-",
        mode: deviceDetails.appliances![0].a1![0].mode!,
      ),
    );
  }

  Widget templateHGFWMC3P1MV2(DeviceHGWC3P1MV2 deviceDetails) {
    return GestureDetector(
      onTap: () {
        if (deviceDetails.status != null && deviceDetails.status!) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceTemplateHGWC3P1MV2Details(
                    deviceRunning: checkMotorRunningFunction(
                      deviceDetails.id,
                      0,
                    ),
                    deviceData: deviceDetails,
                    webSocketConnected: socketConnected,
                  ),
            ),
          ).then((value) {
            navigationHandlingFunctions(value, deviceDetails.id);
            updateLightStatus();
            // if (value != null && value == true) {
            //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            // }
            // if (value != null && value == 1) {
            //   setState(() {
            //     clearDeviceOfflineList = false;
            //   });
            //   deviceOffline.add(
            //     devicesStatus[devicesStatus.indexWhere(
            //           (element) => element.id == deviceDetails.id,
            //         )]
            //         .id,
            //   );
            //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            // }
          });
        }
      },
      child: deviceMotorUIBuilder(
        id: deviceDetails.id,
        index: 0,
        name: deviceDetails.appliances![0].a1![0].name ?? "-",
        mode: deviceDetails.appliances![0].a1![0].mode!.opearation,
        deviceDetails: deviceDetails.toJson(),
      ),
    );
  }

  Widget templateHGFWMC3P2MV1(DeviceHGWC3P2MV1 deviceDetails) {
    List<Widget> widgets = [
      Expanded(
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => DeviceTemplateHGFWMC3P2MV1Details(
                      device1Running: checkMotorRunningFunction(
                        deviceDetails.id,
                        0,
                      ),
                      device2Running: checkMotorRunningFunction(
                        deviceDetails.id,
                        1,
                      ),
                      deviceData: deviceDetails,
                      webSocketConnected: socketConnected,
                      applianceId: "a1",
                    ),
              ),
            ).then((value) {
              navigationHandlingFunctions(value, deviceDetails.id);

              // if (value != null && value == true) {
              //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
              // }
              // if (value != null && value == 1) {
              //   setState(() {
              //     clearDeviceOfflineList = false;
              //   });
              //   deviceOffline.add(
              //     devicesStatus[devicesStatus.indexWhere(
              //           (element) => element.id == deviceDetails.id,
              //         )]
              //         .id,
              //   );
              //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
              // }
            });
          },
          child: deviceMotorUIBuilder(
            id: deviceDetails.id,
            index: 0,
            name: deviceDetails.appliances![0].a1![0].name.toString(),
            mode: deviceDetails.appliances![0].a1![0].mode!.opearation,
          ),
        ),
      ),
      SizedBox(width: 20),
      Expanded(
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => DeviceTemplateHGFWMC3P2MV1Details(
                      device1Running: checkMotorRunningFunction(
                        deviceDetails.id,
                        0,
                      ),
                      device2Running: checkMotorRunningFunction(
                        deviceDetails.id,
                        1,
                      ),
                      deviceData: deviceDetails,
                      webSocketConnected: socketConnected,
                      applianceId: "a2",
                    ),
              ),
            ).then((value) {
              navigationHandlingFunctions(value, deviceDetails.id);
              // if (value != null && value == true) {
              //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
              // }
              // if (value != null && value == 1) {
              //   setState(() {
              //     clearDeviceOfflineList = false;
              //   });
              //   deviceOffline.add(
              //     devicesStatus[devicesStatus.indexWhere(
              //           (element) => element.id == deviceDetails.id,
              //         )]
              //         .id,
              //   );
              //   BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
              // }
            });
          },
          child: deviceMotorUIBuilder(
            id: deviceDetails.id,
            index: 1,
            name: deviceDetails.appliances![0].a2![0].name.toString(),
            mode: deviceDetails.appliances![0].a2![0].mode!.opearation,
          ),
        ),
      ),
    ];
    return GestureDetector(onTap: () {}, child: Row(children: widgets));
  }

  Widget templateHGFWWSV1(DeviceWeatherStation deviceDetails) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color:
              checkMotorRunningFunction(deviceDetails.id, 0)
                  ? Colors.green.shade300
                  : Colors.grey.shade100,
        ),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              Text(
                checkMotorRunningFunction(deviceDetails.id, 0) ? "ON" : "OFF",
                style: TextStyle(
                  color:
                      checkMotorRunningFunction(deviceDetails.id, 0)
                          ? Colors.green.shade700
                          : Colors.grey,
                  fontSize:
                      checkMotorRunningFunction(deviceDetails.id, 0) ? 18 : 14,
                  fontFamily: AppConstants.poppinsFamily,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Shared UI For This Page ----------------------

  Widget deviceMotorUIBuilder({
    String? id,
    String? name,
    int? index,
    String? mode,
    dynamic deviceDetails,
  }) {
    return Stack(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: bgColorBasedOnEvent(deviceDetails),
          ),
          child: Stack(
            children: [
              if (checkMotorRunningFunction(id, index))
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: WaterAnimation(
                    width: MediaQuery.of(context).size.width,
                    waterFillFraction: 0.6,
                    // 50% fill level
                    fillTransitionDuration: Duration(seconds: 1),
                    fillTransitionCurve: Curves.easeInOut,
                    amplitude: 20,
                    frequency: 1,
                    speed: 3,
                    waterColor: Colors.blue,
                    gradientColors: [Colors.blue, Colors.lightBlueAccent],
                    enableRipple: true,
                    enableShader: false,
                    enableSecondWave: true,
                    secondWaveColor: Colors.blueAccent,
                    secondWaveAmplitude: 10.0,
                    secondWaveFrequency: 1.5,
                    secondWaveSpeed: 1.0,
                    realisticWave: true,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0, bottom: 4),
                    child: Text(
                      name!.capitalize(),
                      style: TextStyle(
                        color:
                            checkMotorRunningFunction(id!, index)
                                ? Colors.white
                                : Colors.black,
                        fontSize: 13,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        checkMotorRunningFunction(id, index)
                            ? SvgPicture.asset(
                              "assets/images/well_motor_on.svg",
                            )
                            : SvgPicture.asset(
                              "assets/images/well_motor_off.svg",
                            ),
                        SizedBox(height: 5),
                        Text(
                          checkMotorRunningFunction(id, index)
                              ? "Running"
                              : "Stopped",
                          style: TextStyle(
                            color:
                                checkMotorRunningFunction(id, index)
                                    ? Colors.green.shade700
                                    : Colors.grey,
                            fontSize:
                                checkMotorRunningFunction(id, index) ? 18 : 14,
                            fontFamily: AppConstants.poppinsFamily,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(
                      top: 8.0,
                      bottom: 8,
                      left: 4,
                      right: 4,
                    ),
                    margin: const EdgeInsets.only(
                      top: 8.0,
                      bottom: 8,
                      left: 10,
                      right: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Mode : ",
                                  style: TextStyle(
                                    color:
                                        checkMotorRunningFunction(id, index)
                                            ? Colors.green.shade800
                                            : Colors.black54,
                                  ),
                                ),
                                Text(
                                  getOperationModeDisplay(mode).capitalize(),
                                  style: TextStyle(
                                    color:
                                        checkMotorRunningFunction(id, index)
                                            ? Colors.green.shade800
                                            : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        lightONIndicationIcon(deviceDetails),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget deviceOffStatusBuilder(timeStamp, isGenericDevice) {
    return GestureDetector(
      onTap: () {
        if (isGenericDevice) {
          showAppToast(
            msg:
                "Currently services are "
                "unavailable, Please try refreshing the page",
            textColor: Colors.white,
            bgColor: Colors.red,
          );
        }
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.red.shade100,
        ),
        child: devicesOfflineStatus(timeStamp),
      ),
    );
  }

  Widget devicesOfflineStatus(timeStamp) {
    return GestureDetector(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 40, horizontal: 10),
        padding: EdgeInsets.all(10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Device Offline ",
                style: TextStyle(
                  color: Colors.red,
                  fontFamily: AppConstants.poppinsFamily,
                  fontSize: 15,
                ),
              ),
              timeStamp > 0
                  ? TextSpan(
                    text: ": ${formatTimestamp(timeStamp)}",
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w800,
                      fontFamily: AppConstants.poppinsFamily,
                      fontSize: 16,
                    ),
                  )
                  : TextSpan(),
            ],
          ),
          textAlign: TextAlign.left,
        ),
      ),
    );
  }

  // Functions ------------------------------------

  lightONIndicationIcon(deviceDetails) {
    if (deviceDetails != null &&
        DeviceHGWC3P1MV2.fromJson(
              deviceDetails,
            ).appliances?.first.a2?.isNotEmpty ==
            true &&
        DeviceHGWC3P1MV2.fromJson(
              deviceDetails,
            ).appliances!.first.a2!.first.status ==
            "1") {
      return Icon(Icons.lightbulb_circle, color: Colors.amber, size: 30);
    }
    return Container();
  }

  //Bg color change

  bgColorBasedOnEvent(deviceDetails) {
    DeviceHGWC3P1MV2 details = DeviceHGWC3P1MV2.fromJson(deviceDetails);
    return (details != null &&
                    details.appliances?.first.a1?.isNotEmpty == true &&
                    details.appliances!.first.a1!.first.aplEvent ==
                        ApplianceEventA1.dryRunOff.index.toString() ||
                details.appliances!.first.a1!.first.aplEvent ==
                    ApplianceEventA1.overLoadOff.index.toString()) ||
            (details != null &&
                    details.voltage != null &&
                    (details.voltage!.elStat ==
                        Elst.overVoltage.index.toString()) ||
                details.voltage!.elStat == Elst.underVoltage.index.toString())
        ? Colors.red.shade300
        : Colors.grey.shade100;
  }

  //Dropdown
  dropDownFunction() {
    //Dropdown 1 Function
    if (dropDownController2.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      firstDropDown = parentList();

      if (dropDownController2.dropDownValue != null &&
          dropDownController2.dropDownValue!.value != null &&
          dropDownController2.dropDownValue!.value != "") {
        firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController2.dropDownValue?.value,
        );
      }

      if (dropDownController3.dropDownValue != null &&
          dropDownController3.dropDownValue!.value != null &&
          dropDownController3.dropDownValue!.value != "") {
        firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    } else {
      firstDropDown.clear();
      firstDropDown = parentList();
    }

    //Dropdown 2 Function

    if (dropDownController1.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      secondDropDown = parentList();
      if (dropDownController1.dropDownValue != null &&
          dropDownController1.dropDownValue!.value != null &&
          dropDownController1.dropDownValue!.value != "") {
        secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController1.dropDownValue?.value,
        );
      }

      if (dropDownController3.dropDownValue != null &&
          dropDownController3.dropDownValue!.value != null &&
          dropDownController3.dropDownValue!.value != "") {
        secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    } else {
      secondDropDown.clear();
      secondDropDown = parentList();
    }

    //Dropdown 3 Function
    if (dropDownController1.dropDownValue != null ||
        dropDownController2.dropDownValue != null) {
      thirdDropDown = parentList();

      if (dropDownController1.dropDownValue != null &&
          dropDownController1.dropDownValue!.value != null &&
          dropDownController1.dropDownValue!.value != "") {
        thirdDropDown.removeWhere(
          (element) =>
              element.value == dropDownController1.dropDownValue?.value,
        );
      }

      if (dropDownController2.dropDownValue != null &&
          dropDownController2.dropDownValue!.value != null &&
          dropDownController2.dropDownValue!.value != "") {
        thirdDropDown.removeWhere(
          (element) =>
              element.value == dropDownController2.dropDownValue?.value,
        );
      }
    } else {
      thirdDropDown.clear();
      thirdDropDown = parentList();
    }
  }

  setDropDownValuesFunction() {
    parentDropDown.clear();
    for (var devicesElement in deviceList!.deviceDetails!) {
      if (devicesElement['priority'] != null &&
          devicesElement['priority'] == 1) {
        dropDownController1.setDropDown(
          DropDownValueModel(
            name: devicesElement['name'].toString().capitalize(),
            value: devicesElement['id'],
          ),
        );
      }
      if (devicesElement['priority'] != null &&
          devicesElement['priority'] == 2) {
        dropDownController2.setDropDown(
          DropDownValueModel(
            name: devicesElement['name'].toString().capitalize(),
            value: devicesElement['id'],
          ),
        );
      }
      if (devicesElement['priority'] != null &&
          devicesElement['priority'] == 3) {
        dropDownController3.setDropDown(
          DropDownValueModel(
            name: devicesElement['name'].toString().capitalize(),
            value: devicesElement['id'],
          ),
        );
      }
      if (devicesElement['priority'] != null) {
        parentDropDown.add(
          DropDownValueModelParent(
            name: devicesElement['name'].toString().capitalize(),
            value: devicesElement['id'].toString(),
          ),
        );
      }
    }
    firstDropDown = parentList();
    secondDropDown = parentList();
    thirdDropDown = parentList();

    if (dropDownController1.dropDownValue != null ||
        dropDownController2.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      if (dropDownController1.dropDownValue != null &&
          dropDownController1.dropDownValue!.value != null &&
          dropDownController1.dropDownValue!.value != "") {
        secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController1.dropDownValue?.value,
        );
        thirdDropDown.removeWhere(
          (element) =>
              element.value == dropDownController1.dropDownValue?.value,
        );
      }
      if (dropDownController2.dropDownValue != null &&
          dropDownController2.dropDownValue!.value != null &&
          dropDownController2.dropDownValue!.value != "") {
        firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController2.dropDownValue?.value,
        );
        thirdDropDown.removeWhere(
          (element) =>
              element.value == dropDownController2.dropDownValue?.value,
        );
      }

      if (dropDownController3.dropDownValue != null &&
          dropDownController3.dropDownValue!.value != null &&
          dropDownController3.dropDownValue!.value != "") {
        firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
        secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    }
  }

  List<DropDownValueModel> parentList() {
    return parentDropDown
        .map(
          (e) => DropDownValueModel(name: e.name.capitalize(), value: e.value),
        )
        .toList();
  }

  //Network check and API
  void checkNetworkAndFetchAPIFunction() async {
    log("APICalled");
    try {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
      connectivity.connectionStream.distinctUnique().listen((event) async {
        if (mounted) {
          // BlocProvider.of<DeviceBloc>(
          //   context,
          // ).add(ShowDeviceAuthLoaderEvent(false));
          if (event != null && event) {
            //Updating internet connected
            BlocProvider.of<DeviceBloc>(
              context,
            ).add(InternetConnectionEvent(event));

            //Used context stored variable in case of app goes on background
            BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(3));
          } else {
            WebsocketPool.disposeAll();
          }
        } else {
          internetConnected =
              await InternetConnectionChecker.instance.hasConnection;
          // BlocProvider.of<DeviceBloc>(deviceBlocContext!)
          //     .add(InternetConnectionEvent(await InternetConnectionChecker.instance.hasConnection));
        }
      });
    } catch (ex) {
      if (deviceBlocContext != null &&
          !BlocProvider.of<DeviceBloc>(deviceBlocContext!).isClosed) {
        BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
          InternetConnectionEvent(
            await InternetConnectionChecker.instance.hasConnection,
          ),
        );
      }
    }
  }

  //Websockets
  Future<void> _connectAndListenWebSocketFunction() async {
    if (deviceList != null &&
        deviceList!.deviceDetails != null &&
        deviceList!.deviceDetails!.isNotEmpty) {
      var socket = WebsocketPool.getInstance("deviceListPage", data);
      socket.initialize();

      await Future.delayed(Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            socketConnected = socket.socketConnected;
            BlocProvider.of<DeviceBloc>(
              context,
            ).add(SocketConnectionEvent(socketConnected));
          });
        }
      });
      socket.websocketListSubject.listen((event) {
        //In this page websocket response filtered and receive only on and off data
        List<WebSocketResponse> socketResponse = [];
        if (socket.socketConnected) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          socketResponse.add(response);
          handleWebSocketResponseFunction(socketResponse);
          if (mounted) {
            setState(() {
              socketConnected = true;
              BlocProvider.of<DeviceBloc>(
                context,
              ).add(SocketConnectionEvent(socketConnected));
            });
          }
        }
      });

      //Websocket error handling stream
      socket.websocketErrorSubject.distinctUnique().listen((event) {
        showAppToast(
          msg: event.toString(),
          textColor: Colors.white,
          bgColor: Colors.red,
        );
        if (mounted) {
          setState(() {
            socketConnected = socket.socketConnected ?? false;
            BlocProvider.of<DeviceBloc>(
              context,
            ).add(SocketConnectionEvent(socketConnected));
          });
        }
      });
    }
  }

  handleWebSocketResponseFunction(List<WebSocketResponse> response) {
    if (devicesStatus.isNotEmpty && response.isNotEmpty) {
      int i = 0;
      for (WebSocketResponse res in response) {
        if (res.update != null && res.update!.isNotEmpty) {
          if (deviceOffline.contains(res.update!.first!.entityId!.id)) {
            BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(4));
          }

          for (var socketElement in res.update!) {
            if (socketElement.latest != null &&
                socketElement.latest!.tIMESERIES != null) {
              int deviceIndex = devicesStatus.indexWhere(
                (element) => element.id == socketElement.entityId!.id,
              );
              if (socketElement.latest!.tIMESERIES!.a1sta != null) {
                devicesStatus[deviceIndex].appliancesStatus![i].devicesStatus =
                    socketElement.latest!.tIMESERIES!.a1sta!.value == "1";
              }

              if (socketElement.latest!.tIMESERIES!.a2sta != null) {
                devicesStatus[deviceIndex].appliancesStatus![i].devicesStatus =
                    socketElement.latest!.tIMESERIES!.a2sta!.value == "1";
              }

              if (socketElement.latest!.tIMESERIES!.a1st != null) {
                devicesStatus[deviceIndex].appliancesStatus![0].devicesStatus =
                    socketElement.latest!.tIMESERIES!.a1st!.value == "1";
              }

              if (socketElement.latest!.tIMESERIES!.a2st != null) {
                devicesStatus[deviceIndex].appliancesStatus![1].devicesStatus =
                    socketElement.latest!.tIMESERIES!.a2st!.value == "1";
              }

              if (socketElement.latest != null &&
                  socketElement.latest!.tIMESERIES != null &&
                  socketElement.latest!.tIMESERIES!.a1et != null &&
                  socketElement.latest!.tIMESERIES!.a1et!.value != null &&
                  socketElement.latest!.tIMESERIES!.a1et!.value!.isNotEmpty) {
                updateDetailsBasedOnEvent(
                  socketElement.latest!.tIMESERIES!.a1et!.value!,
                );
              }

              if (socketElement.latest != null &&
                  socketElement.latest!.tIMESERIES != null &&
                  socketElement.latest!.tIMESERIES!.elst != null &&
                  socketElement.latest!.tIMESERIES!.elst!.value != null &&
                  socketElement.latest!.tIMESERIES!.elst!.value!.isNotEmpty) {
                // Motor Electric status.
                updateBasedOnElectricStatus(
                  socketElement.latest!.tIMESERIES!.elst!.value,
                  socketElement.entityId!.id,
                );
              }
              if (socketElement.latest!.tIMESERIES!.l != null) {
                updateLightStatus();
              }

              i++;
            }
          }
        }
      }
    }
    if (mounted) {
      setState(() {
        devicesStatus;
      });
    }
  }

  updateLightStatus() {
    deviceList?.deviceDetails!.forEach((deviceDetails) async {
      String? lightStatus = await PreferenceHelper().getLightStatus(
        deviceDetails['id'],
      );

      if (lightStatus != null) {
        // Appliances check
        final appliances = deviceDetails['appliances'];
        if (appliances is! List || appliances.isEmpty) return;

        final firstAppliance = appliances.first;
        if (firstAppliance is! Map) return;

        // a2 check
        final a2List = firstAppliance['a2'];
        if (a2List is! List || a2List.isEmpty) return;

        final a2Map = a2List.first;
        if (a2Map is! Map) return;

        a2Map['status'] = lightStatus;
      }
    });

    setState(() {
      deviceList;
    });
  }

  updateDetailsBasedOnEvent(event) {
    deviceList?.deviceDetails!.forEach((deviceDetails) async {
      if (event != null) {
        // Appliances check
        final appliances = deviceDetails['appliances'];
        if (appliances is! List || appliances.isEmpty) return;

        final firstAppliance = appliances.first;
        if (firstAppliance is! Map) return;

        // a1 check
        final a1List = firstAppliance['a1'];
        if (a1List is! List || a1List.isEmpty) return;

        final a1Map = a1List.first;
        if (a1Map is! Map) return;

        a1Map['aplEvent'] = event;
      }
    });

    setState(() {
      deviceList;
    });
  }

  updateBasedOnElectricStatus(event, id) {
    deviceList?.deviceDetails!.forEach((deviceDetails) async {
      if (event != null && deviceDetails['id'] == id) {
        // Appliances check
        final voltage = deviceDetails['voltage'];
        if (voltage is! Map || voltage.isEmpty) return;

        voltage['elStat'] = event;
      }
    });

    setState(() {
      deviceList;
    });
  }

  //Common
  checkMotorRunningFunction(id, applianceIndex) {
    int index = devicesStatus.indexWhere((element) => element.id == id);
    return devicesStatus.isNotEmpty &&
            devicesStatus.elementAt(index).appliancesStatus != null
        ? devicesStatus
            .elementAt(index)
            .appliancesStatus![applianceIndex]
            .devicesStatus
        : false;
  }

  Color switchThemeColorDarkToWhite() {
    if (isDark) {
      return Colors.white;
    }
    return CustomColors.darkPrimaryColor;
  }

  Color switchThemeColorWhiteToDark() {
    if (isDark) {
      return CustomColors.darkPrimaryColor;
    }
    return Colors.white;
  }

  //Reload function if navigated from details page

  navigationHandlingFunctions(value, deviceId) {
    //reload if data changed in details page
    if (value != null && value == true) {
      BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(6));
    }

    //Adding device as offline if device gone as offline while navigating to details page
    if (value != null && value == 1) {
      setState(() {
        clearDeviceOfflineList = false;
      });
      deviceOffline.add(
        devicesStatus[devicesStatus.indexWhere(
              (element) => element.id == deviceId,
            )]
            .id,
      );
      BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(5));
    }

    //Reconnected socket if disconnected
    if (!socketConnected) {
      checkNetworkAndFetchAPIFunction();
    }
  }
}
