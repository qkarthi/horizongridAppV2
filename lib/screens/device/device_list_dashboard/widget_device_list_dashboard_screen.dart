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
import 'package:horizon_grid_app/bloc/device_list_page/device_list_bloc.dart';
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

  late DeviceListBloc _deviceListBloc;


  String themeChangeModeData = "3";
  int previousAppLifeCycle = AppLifeCycleStateEnum.newState.index;

  bool isDark = false;

  // Connectivity Check

  // Theme
  var session = PreferenceHelper();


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
     _deviceListBloc.checkNetworkAndFetchAPIFunction();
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
    _deviceListBloc=BlocProvider.of<DeviceListBloc>(context);
    getThemeData();
    _deviceListBloc.checkNetworkAndFetchAPIFunction();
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
    log("Rebuilding");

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

    //List State
    if (state is GetDeviceListLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetDeviceListErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      showAppToast(
        msg: state.error,
        textColor: CustomColors.darkPrimaryColor,
        bgColor: CustomColors.containerBG,
      );
    } else if (state is GetDeviceListLoadedState) {
      _deviceListBloc.deviceList = state.resp;
      //log("List Bloc"+state.resp.toJson().toString());

      if (_deviceListBloc.deviceList != null &&
          _deviceListBloc.deviceList!.deviceDetails != null &&
          _deviceListBloc.deviceList!.deviceDetails!.isNotEmpty) {
        if (_deviceListBloc.clearDeviceOfflineList) {
          _deviceListBloc.deviceOffline.clear();
        }

        _addPriorityDropDownFunction();
       _deviceListBloc.handleApiResponseTemplateFunction();
          _deviceListBloc.clearDeviceOfflineList = true;

        // Connect and listen to socket only On and off status
        _deviceListBloc.connectAndListenWebSocketFunction();
      }

      //Valid session expired after api hit
      _sessionExpireFunction();
      _deviceListBloc.updateLightStatus();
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

      if (index < _deviceListBloc.devicePriority.length) {
        BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
          DeviceEditEvent(
            _deviceListBloc.devicePriority[index],
            _deviceListBloc.devicePriority[index].deviceId!,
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
    _deviceListBloc.deviceList!.deviceDetails!.sort(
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

  _sessionExpireFunction() async {
    if (_deviceListBloc.deviceList?.userDetails?.fname == "NA") {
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
    return
         RefreshIndicator(
          onRefresh: () async {
            _deviceListBloc.checkNetworkAndFetchAPIFunction();
          },
          child: BlocSelector<DeviceBloc,DeviceState,bool?>(
            selector: (state) => (state is InternetConnectionLoadedState)?state.isConnected:_deviceListBloc.internetConnected,
            builder:(context, internetConnected) =>  internetConnected != null?ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children:
              internetConnected!
                      ? [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),

                          child:
                          _deviceListBloc.deviceList != null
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
            ):Container()
          ),
        )
        ;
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
              "${_deviceListBloc.deviceList!.userDetails != null && _deviceListBloc.deviceList!.userDetails!.fname != null ?
              _deviceListBloc.deviceList!.userDetails!.fname.toString().capitalize() : ""} ${_deviceListBloc.deviceList!.userDetails!.lname != null ?
              _deviceListBloc.deviceList!.userDetails!.lname.toString().capitalize() : ""}",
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
                    _deviceListBloc.deviceList!.userDetails != null &&
                        _deviceListBloc.deviceList!.userDetails!.lastLogin != null &&
                        _deviceListBloc.deviceList!.userDetails!.lastLogin! > 0
                            ? formatTimestamp(
                      _deviceListBloc.deviceList!.userDetails!.lastLogin,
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
        _deviceListBloc.deviceList != null &&
            _deviceListBloc.deviceList!.deviceDetails != null &&
            _deviceListBloc.deviceList!.deviceDetails!.length > 2
            ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setDropDownValuesFunction();
                _showPriorityDialog(_deviceListBloc.parentDropDown);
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
      itemCount: _deviceListBloc.deviceList!.deviceDetails!.length,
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
              (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]
                  as Map<String, dynamic>)['name'],
            ),
            SizedBox(height: 4),
            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P1MV1_0.value)
              _deviceListBloc.deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P1MV1(
                    DeviceFWMC3P1MV1.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P1MV2_0.value)
              _deviceListBloc.deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P1MV2(
                    DeviceHGWC3P1MV2.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWC3P2MV1_0.value)
              _deviceListBloc.deviceList!.deviceDetails![devicesIndex]['status']
                  ? templateHGFWMC3P2MV1(
                    DeviceHGWC3P2MV1.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ),
                  )
                  : deviceOffStatusBuilder(
                    DeviceGeneric.fromJson(
                      _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                    ).lastDisconnected,
                    true,
                  ),

            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.generic.value)
              deviceOffStatusBuilder(
                DeviceGeneric.fromJson(
                  _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                ).lastDisconnected,
                true,
              ),

            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.CODE_01.value)
              deviceOffStatusBuilder(
                DeviceCode01.fromJson(
                  _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
                ).lastDisconnected,
                true,
              ),

            if (_deviceListBloc.deviceList!.deviceDetails![devicesIndex]['template'] ==
                TemplateEnum.HGWWSV1_0.value)
              templateHGFWWSV1(
                DeviceWeatherStation.fromJson(
                  _deviceListBloc.deviceList!.deviceDetails![devicesIndex],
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
          name != null  && name.toString().isNotEmpty?name.toString().capitalize() ?? "-":"-",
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
                                    for (var element in _deviceListBloc.parentDropDown) {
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
                                      _deviceListBloc.devicePriority.add(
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
                                        _deviceListBloc.devicePriority[0],
                                        _deviceListBloc.devicePriority[0].deviceId!,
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
                  ? _deviceListBloc.firstDropDown
                  : index == 2
                  ? _deviceListBloc.secondDropDown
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
                    deviceRunning: _deviceListBloc.checkMotorRunningFunction(
                      deviceDetails.id,
                      0,
                    ),
                    deviceData: deviceDetails,
                    webSocketConnected: _deviceListBloc.socketConnected,
                  ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent(1));
            }
            if (value != null && value == 1) {
                _deviceListBloc.clearDeviceOfflineList = false;
                _deviceListBloc.deviceOffline.add(
                  _deviceListBloc.devicesStatus[_deviceListBloc.devicesStatus.indexWhere(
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
                    deviceRunning: _deviceListBloc.checkMotorRunningFunction(
                      deviceDetails.id,
                      0,
                    ),
                    deviceData: deviceDetails,
                    webSocketConnected: _deviceListBloc.socketConnected,
                  ),
            ),
          ).then((value) {
            _deviceListBloc.navigationHandlingFunctions(value, deviceDetails.id);
            _deviceListBloc.updateLightStatus();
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
                      device1Running: _deviceListBloc.checkMotorRunningFunction(
                        deviceDetails.id,
                        0,
                      ),
                      device2Running: _deviceListBloc.checkMotorRunningFunction(
                        deviceDetails.id,
                        1,
                      ),
                      deviceData: deviceDetails,
                      webSocketConnected: _deviceListBloc.socketConnected,
                      applianceId: "a1",
                    ),
              ),
            ).then((value) {
              _deviceListBloc.navigationHandlingFunctions(value, deviceDetails.id);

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
                      device1Running: _deviceListBloc.checkMotorRunningFunction(
                        deviceDetails.id,
                        0,
                      ),
                      device2Running: _deviceListBloc.checkMotorRunningFunction(
                        deviceDetails.id,
                        1,
                      ),
                      deviceData: deviceDetails,
                      webSocketConnected: _deviceListBloc.socketConnected,
                      applianceId: "a2",
                    ),
              ),
            ).then((value) {
              _deviceListBloc.navigationHandlingFunctions(value, deviceDetails.id);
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
          _deviceListBloc.checkMotorRunningFunction(deviceDetails.id, 0)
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
                _deviceListBloc.checkMotorRunningFunction(deviceDetails.id, 0) ? "ON" : "OFF",
                style: TextStyle(
                  color:
                  _deviceListBloc.checkMotorRunningFunction(deviceDetails.id, 0)
                          ? Colors.green.shade700
                          : Colors.grey,
                  fontSize:
                  _deviceListBloc.checkMotorRunningFunction(deviceDetails.id, 0) ? 18 : 14,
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
            color: _deviceListBloc.bgColorBasedOnEvent(deviceDetails),
          ),
          child: Stack(
            children: [
              if (_deviceListBloc.checkMotorRunningFunction(id, index))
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
                        _deviceListBloc.checkMotorRunningFunction(id!, index)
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
                        _deviceListBloc.checkMotorRunningFunction(id, index)
                            ? SvgPicture.asset(
                              "assets/images/well_motor_on.svg",
                            )
                            : SvgPicture.asset(
                              "assets/images/well_motor_off.svg",
                            ),
                        SizedBox(height: 5),
                        Text(
                          _deviceListBloc.checkMotorRunningFunction(id, index)
                              ? "Running"
                              : "Stopped",
                          style: TextStyle(
                            color:
                            _deviceListBloc.checkMotorRunningFunction(id, index)
                                    ? Colors.green.shade700
                                    : Colors.grey,
                            fontSize:
                            _deviceListBloc.checkMotorRunningFunction(id, index) ? 18 : 14,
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
                                    _deviceListBloc.checkMotorRunningFunction(id, index)
                                            ? Colors.green.shade800
                                            : Colors.black54,
                                  ),
                                ),
                                Text(
                                  getOperationModeDisplay(mode).capitalize(),
                                  style: TextStyle(
                                    color:
                                    _deviceListBloc.checkMotorRunningFunction(id, index)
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


  //Dropdown
  dropDownFunction() {
    //Dropdown 1 Function
    if (dropDownController2.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      _deviceListBloc.firstDropDown = parentList();

      if (dropDownController2.dropDownValue != null &&
          dropDownController2.dropDownValue!.value != null &&
          dropDownController2.dropDownValue!.value != "") {
        _deviceListBloc.firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController2.dropDownValue?.value,
        );
      }

      if (dropDownController3.dropDownValue != null &&
          dropDownController3.dropDownValue!.value != null &&
          dropDownController3.dropDownValue!.value != "") {
        _deviceListBloc.firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    } else {
      _deviceListBloc.firstDropDown.clear();
      _deviceListBloc.firstDropDown = parentList();
    }

    //Dropdown 2 Function

    if (dropDownController1.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      _deviceListBloc.secondDropDown = parentList();
      if (dropDownController1.dropDownValue != null &&
          dropDownController1.dropDownValue!.value != null &&
          dropDownController1.dropDownValue!.value != "") {
        _deviceListBloc.secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController1.dropDownValue?.value,
        );
      }

      if (dropDownController3.dropDownValue != null &&
          dropDownController3.dropDownValue!.value != null &&
          dropDownController3.dropDownValue!.value != "") {
        _deviceListBloc.secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    } else {
      _deviceListBloc.secondDropDown.clear();
      _deviceListBloc.secondDropDown = parentList();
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
    _deviceListBloc.parentDropDown.clear();
    for (var devicesElement in _deviceListBloc.deviceList!.deviceDetails!) {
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
        _deviceListBloc.parentDropDown.add(
          DropDownValueModelParent(
            name: devicesElement['name'].toString().capitalize(),
            value: devicesElement['id'].toString(),
          ),
        );
      }
    }
    _deviceListBloc.firstDropDown = parentList();
    _deviceListBloc.secondDropDown = parentList();
    thirdDropDown = parentList();

    if (dropDownController1.dropDownValue != null ||
        dropDownController2.dropDownValue != null ||
        dropDownController3.dropDownValue != null) {
      if (dropDownController1.dropDownValue != null &&
          dropDownController1.dropDownValue!.value != null &&
          dropDownController1.dropDownValue!.value != "") {
        _deviceListBloc.secondDropDown.removeWhere(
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
        _deviceListBloc.firstDropDown.removeWhere(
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
        _deviceListBloc.firstDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
        _deviceListBloc.secondDropDown.removeWhere(
          (element) =>
              element.value == dropDownController3.dropDownValue?.value,
        );
      }
    }
  }

  List<DropDownValueModel> parentList() {
    return _deviceListBloc.parentDropDown
        .map(
          (e) => DropDownValueModel(name: e.name.capitalize(), value: e.value),
        )
        .toList();
  }

  //Network check and API

  //Websockets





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


}
