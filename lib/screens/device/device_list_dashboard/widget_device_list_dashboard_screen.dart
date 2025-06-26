import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/model/device/device_edit_request.dart';
import 'package:horizon_grid_app/template/generic&code01.dart';
import 'package:horizon_grid_app/template/hgfwmc3p1mv1/screen/hgfwmc3p1mv1_screen.dart';
import 'package:horizon_grid_app/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/template/hgfwmc3p1mv2/screen/hgfwmc3p1mv2_screen.dart';
import 'package:horizon_grid_app/template/hgfwmc3p2mv1/screen/hgfwmc3p2mv1_screen.dart';
import 'package:horizon_grid_app/template/hghwwsv1.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:rxdart/rxdart.dart';
import '../../../bloc/auth/auth_bloc.dart';
import '../../../bloc/auth/auth_event.dart';
import '../../../bloc/auth/auth_state.dart';
import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_event.dart';
import '../../../bloc/device/device_state.dart';
import '../../../model/account/login_response_model.dart';
import '../../../model/device/device_list_response.dart';
import '../../../service/app_constants.dart';
import '../../../template/hgfwmc3p1mv1/model/hgfwmc3p1mv1.dart';
import '../../../template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/route_path.dart';
import '../../../utils/search_dropdown.dart';
import '../../../utils/shared_preference.dart';
import '../../../utils/shared_utility.dart';
import '../../../utils/web_socket/check_connectivity.dart';
import '../../../utils/web_socket/manage_device_status.dart';
import '../../../utils/web_socket/web_socket.dart';
import '../../../utils/web_socket/web_socket_response.dart';

class WidgetDeviceListDashboardScreen extends StatefulWidget {
  const WidgetDeviceListDashboardScreen({super.key, required this.screenType});

  final int screenType;

  @override
  State<WidgetDeviceListDashboardScreen> createState() =>
      _WidgetDeviceListDashboardScreenState();
}

class _WidgetDeviceListDashboardScreenState
    extends State<WidgetDeviceListDashboardScreen> {
  DeviceListResponseModel? deviceList;

  bool socketConnected = false;
  bool clearDeviceOfflineList = true;
  bool? internetConnected;
  bool isDark = false;
  List deviceOffline = [];

  // Socket
  WebsocketSingleton? websocketSingleton;
  ConnectionStatusSingleton connectivity =
      ConnectionStatusSingleton.getInstance();
  Map<String, dynamic> data = {};
  List<ManageDevices> devicesStatus = [];

  // Theme
  String themeChangeModeData = "3";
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

  BuildContext? deviceBlocContext;
  BuildContext? authBlocContext;

  @override
  void initState() {
    getThemeData();
    checkNetwork();
    super.initState();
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
            return buildDeviceList(context);
          },
        );
      },
    );
  }

  _listenerDeviceBloc(context, state) async {
    if (state is GetDeviceListLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetDeviceListErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      toastMessage(
        "Api Error${state.error}",
        CustomColors.darkPrimaryColor,
        CustomColors.containerBG,
      );
    } else if (state is GetDeviceListLoadedState) {
      deviceList = state.resp;

      if (deviceList != null &&
          deviceList!.deviceDetails != null &&
          deviceList!.deviceDetails!.isNotEmpty) {
        if (clearDeviceOfflineList) {
          deviceOffline.clear();
        }
        // Api Response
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
        for (var (devicesElement as Map<String, dynamic>)
            in deviceList!.deviceDetails!) {
          devicesElement['status'] =
              deviceOffline.contains(devicesElement['id'])
                  ? false
                  : devicesElement['status'];

          if (devicesElement['template'].toString() ==
              TemplateEnum.HGWC3P1MV1_0.value) {
            DeviceFWMC3P1MV1 deviceFWMC3P1MV1 = DeviceFWMC3P1MV1.fromJson(
              devicesElement,
            );
            if (deviceFWMC3P1MV1.appliances!.isNotEmpty) {
              for (var appliancesElement
                  in devicesElement['appliances']! as List) {
                for (
                  int index = 0;
                  index < appliancesElement['a1']!.length;
                  index++
                ) {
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

              data.addEntries(
                {
                  devicesElement['id'].toString(): {
                    "TIME_SERIES": [
                      "a1sta",
                      "a1st",
                      "volr",
                      "voly",
                      "volb",
                      "curb",
                      "cury",
                      "curr",
                    ],
                  },
                }.entries,
              );
            } else {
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
                  devicesStatus.add(
                    ManageDevices(
                      id: devicesElement['id'].toString(),
                      appliancesStatus: [
                        ManageDeviceApplianceStatus(
                          devicesStatus:
                              appliancesElement['a1'!][index]['status'] == "1",
                          id: "a${index + 1}sta",
                        ),
                      ],
                    ),
                  );
                }
              }

              data.addEntries(
                {
                  devicesElement['id'].toString(): {
                    "TIME_SERIES": [
                      "a1sta",
                      "a1st",
                      "volr",
                      "voly",
                      "volb",
                      "curb",
                      "cury",
                      "curr",
                    ],
                  },
                }.entries,
              );
            } else {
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

          if (devicesElement['template'].toString() ==
              TemplateEnum.HGWC3P2MV1_0.value) {
            DeviceHGWC3P2MV1 deviceHGWC3P2MV1 = DeviceHGWC3P2MV1.fromJson(
              devicesElement,
            );
            if (deviceHGWC3P2MV1.appliances != null &&
                deviceHGWC3P2MV1.appliances!.isNotEmpty) {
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

              data.addEntries(
                {
                  devicesElement['id'].toString(): {
                    "TIME_SERIES": [
                      "a1sta",
                      "a1st",
                      "a2sta",
                      "a2st",
                      "volr",
                      "voly",
                      "volb",
                      "curb",
                      "cury",
                      "curr",
                      "curd",
                      "cure",
                      "curf"
                    ],
                  },
                }.entries,
              );
            } else {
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

        setState(() {
          clearDeviceOfflineList = true;
        });
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(ShowDeviceAuthLoaderEvent(false));
        // Connect to socket
        listenWebSocket();
      }

      // Handling Session Expire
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
          Fluttertoast.showToast(
            msg: "Session expired, Please login again to continue.",
          );
        }
      }
    }

    if (state is DeviceThemeModeLoadedState) {
      setState(() {
        themeChangeModeData = state.isDark;
      });
    }

    if (state is DeviceEditLoadingState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(true));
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
        BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
      }
    }
  }

  _listenerAuthBloc(context, state) {
    if (state is GetAuthTokenLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetAuthTokenErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      toastMessage(
        state.error,
        CustomColors.darkPrimaryColor,
        CustomColors.containerBG,
      );
      GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
    } else if (state is GetAuthTokenLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      if (state.resp.token!.isNotEmpty) {
        session.saveString(PreferenceHelper.TOKEN, "${state.resp.token}");
        checkNetwork();
      } else {
        toastMessage(
          "Auth token is empty",
          CustomColors.darkPrimaryColor,
          CustomColors.containerBG,
        );
        GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
      }
    }
  }

  Widget buildDeviceList(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return internetConnected != null
        ? internetConnected!
            ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),

              child:
                  deviceList != null
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          listHeader(),
                          SizedBox(height: 20),
                          devicesListBuilder(),
                        ],
                      )
                      : Container(
                        height: MediaQuery.of(context).size.height * 0.85,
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
            )
            : internetConnectError(context)
        : Container();
  }

  // List Widgets
  Widget listHeader() {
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

  Widget devicesListBuilder() {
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
        name ?? "-",
        style: TextStyle(
          color: switchThemeColorDarkToWhite(),
          fontFamily: AppConstants.poppinsFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // List<Widget> widgetDevicesAppliancesBuilder(devicesIndex) {
  //   List<Widget> widgetList = <Widget>[
  //   for (
  //     int appliancesIndex = 0;
  //     appliancesIndex <
  //         devicesStatus[devicesIndex].appliancesStatus!.length;
  //     appliancesIndex++
  //   )
  //     deviceOnlineStatusBuilder(devicesStatus[devicesIndex].appliancesStatus![appliancesIndex].devicesStatus!,
  //         devicesIndex,
  //         appliancesIndex),
  //
  //   ];
  //
  //   return widgetList;
  // }
  //
  //
  // // online Devices Appliances Status widgets
  // Widget deviceOnlineStatusBuilder(
  //   bool devicesApplianceOn,
  //   devicesIndex,
  //     appliancesIndex,
  // ) {
  //   return Expanded(
  //     flex: 1,
  //     child: GestureDetector(
  //       onTap: () {
  //         Navigator.push(
  //           context,
  //           MaterialPageRoute(
  //             builder:
  //                 (context) => DeviceDetails(
  //                   deviceRunning:
  //                       devicesStatus[devicesIndex]
  //                           .appliancesStatus![appliancesIndex]
  //                           .devicesStatus!,
  //                   deviceData: deviceList!.deviceDetails![devicesIndex],
  //                   webSocketConnected: socketConnected,
  //                 ),
  //           ),
  //         ).then((value) {
  //           if (value != null && value == true) {
  //             BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
  //           }
  //           if (value != null && value == 1) {
  //             setState(() {
  //               clearDeviceOfflineList=false;
  //             });
  //             deviceOffline.add(devicesStatus[devicesIndex].id);
  //             BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
  //           }
  //         });
  //       },
  //       child: Container(
  //         padding: EdgeInsets.all(8),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(10),
  //           color:
  //               devicesApplianceOn
  //                   ? Colors.green.shade300
  //                   : Colors.grey.shade100,
  //         ),
  //         child: Column(
  //           children: [
  //             Padding(
  //               padding: const EdgeInsets.only(top: 4.0,bottom: 4),
  //               child: Text(
  //                 appliancesIndex==0?deviceList!
  //                     .deviceDetails![devicesIndex]
  //                     .appliances![appliancesIndex].a1![0].name.toString():
  //                 deviceList!
  //                     .deviceDetails![devicesIndex]
  //                     .appliances![appliancesIndex].a2![0].name.toString(),
  //                 style: TextStyle(
  //                   color: devicesApplianceOn?Colors.white:Colors.black,
  //                   fontSize: 13,
  //                   fontFamily: AppConstants.poppinsFamily,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //             ),
  //             Container(
  //               padding: EdgeInsets.all(20),
  //               decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 children: [
  //                   devicesApplianceOn
  //                       ? SvgPicture.asset("assets/images/well_motor_on.svg")
  //                       : SvgPicture.asset("assets/images/well_motor_off.svg"),
  //                   SizedBox(height: 5),
  //                   Text(
  //                     devicesApplianceOn ? "Running" : "Stopped",
  //                     style: TextStyle(
  //                       color: devicesApplianceOn ? Colors.green.shade700 : Colors.grey,
  //                       fontSize: devicesApplianceOn ? 18 : 14,
  //                       fontFamily: AppConstants.poppinsFamily,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             Padding(
  //               padding: const EdgeInsets.only(top: 4.0,bottom: 4),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Text(
  //                     "Mode : ",
  //                     style: TextStyle(
  //                       color: devicesApplianceOn?Colors.white:Colors.black,
  //                       fontSize: 14,
  //                       fontFamily: AppConstants.poppinsFamily,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                   Text(
  //                     appliancesIndex==0?deviceList!
  //                         .deviceDetails![devicesIndex]
  //                         .appliances![appliancesIndex].a1![0].mode.toString():
  //                     deviceList!
  //                         .deviceDetails![devicesIndex]
  //                         .appliances![appliancesIndex].a2![0].mode.toString(),
  //                     style: TextStyle(
  //                       color: devicesApplianceOn?Colors.white:Colors.black,
  //
  //                       fontSize: 14,
  //                       fontFamily: AppConstants.poppinsFamily,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             )
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  //Offline Status Widgets

  // Priority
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
                                    Fluttertoast.showToast(
                                      msg:
                                          "Please select an option for all dropdown",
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

  //Template List UI------------------------------
  Widget deviceOffStatusBuilder(timeStamp, isGenericDevice) {
    return GestureDetector(
      onTap: () {
        if (isGenericDevice) {
          Fluttertoast.showToast(
            msg:
                "Currently services are "
                "unavailable, Please try refreshing the page",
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

  Widget templateHGFWMC3P1MV1(DeviceFWMC3P1MV1 deviceDetails) {
    return GestureDetector(
      onTap: () {
        if (deviceDetails.status!) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceTemplateHGFWMC3P1MV1Details(
                    deviceRunning: checkMotorRunning(deviceDetails.id, 0),
                    deviceData: deviceDetails,
                    webSocketConnected: socketConnected,
                  ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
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
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            }
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color:
              checkMotorRunning(deviceDetails.id, 0)
                  ? Colors.green.shade300
                  : Colors.grey.shade100,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 4),
              child: Text(
                deviceDetails.appliances![0].a1![0].name ?? "-",
                style: TextStyle(
                  color:
                      checkMotorRunning(deviceDetails.id, 0)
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
                  checkMotorRunning(deviceDetails.id, 0)
                      ? SvgPicture.asset("assets/images/well_motor_on.svg")
                      : SvgPicture.asset("assets/images/well_motor_off.svg"),
                  SizedBox(height: 5),
                  Text(
                    checkMotorRunning(deviceDetails.id, 0)
                        ? "Running"
                        : "Stopped",
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade700
                              : Colors.grey,
                      fontSize:
                          checkMotorRunning(deviceDetails.id, 0) ? 18 : 14,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8,left: 4,right: 4),
              margin: const EdgeInsets.only(top: 8.0, bottom: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Mode : ",
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade800

                              : Colors.black54,
                      fontSize: 14,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                      getOperationModeDisplay( deviceDetails.appliances![0].a1![0].mode).capitalize(),
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade800

                              : Colors.black,

                      fontSize: 15,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                    deviceRunning: checkMotorRunning(deviceDetails.id, 0),
                    deviceData: deviceDetails,
                    webSocketConnected: socketConnected,
                  ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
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
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            }
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color:
              checkMotorRunning(deviceDetails.id, 0)
                  ? Colors.green.shade300
                  : Colors.grey.shade100,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 4),
              child: Text(
                deviceDetails.appliances![0].a1![0].name ?? "-",
                style: TextStyle(
                  color:
                      checkMotorRunning(deviceDetails.id, 0)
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
                  checkMotorRunning(deviceDetails.id, 0)
                      ? SvgPicture.asset("assets/images/well_motor_on.svg")
                      : SvgPicture.asset("assets/images/well_motor_off.svg"),
                  SizedBox(height: 5),
                  Text(
                    checkMotorRunning(deviceDetails.id, 0)
                        ? "Running"
                        : "Stopped",
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade700
                              : Colors.grey,
                      fontSize:
                          checkMotorRunning(deviceDetails.id, 0) ? 18 : 14,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8,left: 4,right: 4),
              margin: const EdgeInsets.only(top: 8.0, bottom: 4),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Mode : ",
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade800

                              : Colors.black54,
                      fontSize: 14,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    getOperationModeDisplay(deviceDetails.appliances![0].a1![0].mode!.opearation).capitalize(),
                    style: TextStyle(
                      color:
                          checkMotorRunning(deviceDetails.id, 0)
                              ? Colors.green.shade800

                              : Colors.black,

                      fontSize: 14,
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget templateHGFWMC3P2MV1(DeviceHGWC3P2MV1 deviceDetails) {
    List<Widget> widgets = [
      GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceTemplateHGFWMC3P2MV1Details(
                device1Running: checkMotorRunning(deviceDetails.id, 0),
                device2Running: checkMotorRunning(deviceDetails.id, 1),
                deviceData: deviceDetails,
                webSocketConnected: socketConnected,
                applianceId : "a1"
              ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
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
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            }
          });
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color:
                checkMotorRunning(deviceDetails.id, 0)
                    ? Colors.green.shade300
                    : Colors.grey.shade100,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 4),
                child: Text(
                  deviceDetails.appliances![0].a1![0].name.toString(),

                  style: TextStyle(
                    color:
                        checkMotorRunning(deviceDetails.id, 0)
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
                    checkMotorRunning(deviceDetails.id, 0)
                        ? SvgPicture.asset("assets/images/well_motor_on.svg")
                        : SvgPicture.asset("assets/images/well_motor_off.svg"),
                    SizedBox(height: 5),
                    Text(
                      checkMotorRunning(deviceDetails.id, 0)
                          ? "Running"
                          : "Stopped",
                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 0)
                                ? Colors.green.shade700
                                : Colors.grey,
                        fontSize:
                            checkMotorRunning(deviceDetails.id, 0) ? 18 : 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8,left: 4,right: 4),
                margin: const EdgeInsets.only(top: 8.0, bottom: 4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Mode : ",
                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 0)
                                ? Colors.green.shade800

                                : Colors.black54,
                        fontSize: 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(

                      getOperationModeDisplay(deviceDetails.appliances![0].a1![0].mode!.opearation).capitalize(),
                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 0)
                                ? Colors.green.shade800

                                : Colors.black,

                        fontSize: 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceTemplateHGFWMC3P2MV1Details(
                device1Running: checkMotorRunning(deviceDetails.id, 0),
                device2Running: checkMotorRunning(deviceDetails.id, 1),
                deviceData: deviceDetails,
                webSocketConnected: socketConnected,
                applianceId : "a2"
              ),
            ),
          ).then((value) {
            if (value != null && value == true) {
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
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
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            }
          });
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color:
                checkMotorRunning(deviceDetails.id, 1)
                    ? Colors.green.shade300
                    : Colors.grey.shade100,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 4),
                child: Text(
                  deviceDetails.appliances![0].a2![0].name.toString(),
                  style: TextStyle(
                    color:
                        checkMotorRunning(deviceDetails.id, 1)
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
                    checkMotorRunning(deviceDetails.id, 1)
                        ? SvgPicture.asset("assets/images/well_motor_on.svg")
                        : SvgPicture.asset("assets/images/well_motor_off.svg"),
                    SizedBox(height: 5),
                    Text(
                      checkMotorRunning(deviceDetails.id, 1)
                          ? "Running"
                          : "Stopped",
                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 1)
                                ? Colors.green.shade700
                                : Colors.grey,
                        fontSize:
                            checkMotorRunning(deviceDetails.id, 1) ? 18 : 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8,left: 4,right: 4),
                margin: const EdgeInsets.only(top: 8.0, bottom: 4),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Mode : ",
                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 1)
                                ? Colors.green.shade800
                                : Colors.black54,
                        fontSize: 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(

                      getOperationModeDisplay(deviceDetails.appliances![0].a2![0].mode!.opearation).capitalize(),

                      style: TextStyle(
                        color:
                            checkMotorRunning(deviceDetails.id, 1)
                                ? Colors.green.shade800
                                : Colors.black,

                        fontSize: 14,
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
    return GestureDetector(
      onTap: () {

      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: widgets,
      ),
    );
  }

  Widget templateHGFWWSV1(DeviceWeatherStation deviceDetails) {
    return GestureDetector(
      onTap: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder:
        //         (context) => DeviceDetails(
        //       deviceRunning:
        //       devicesStatus[devicesIndex]
        //           .appliancesStatus![appliancesIndex]
        //           .devicesStatus!,
        //       deviceData: deviceList!.deviceDetails![devicesIndex],
        //       webSocketConnected: socketConnected,
        //     ),
        //   ),
        // ).then((value) {
        //   if (value != null && value == true) {
        //     BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
        //   }
        //   if (value != null && value == 1) {
        //     setState(() {
        //       clearDeviceOfflineList=false;
        //     });
        //     deviceOffline.add(devicesStatus[devicesIndex].id);
        //     BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
        //   }
        // });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color:
              checkMotorRunning(deviceDetails.id, 0)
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
              // checkMotorRunning(deviceDetails.id, 0)
              //     ? Text("Station is On")
              //     : Text("Station is Off"),
              // SizedBox(height: 5),
              Text(
                checkMotorRunning(deviceDetails.id, 0) ? "ON" : "OFF",
                style: TextStyle(
                  color:
                      checkMotorRunning(deviceDetails.id, 0)
                          ? Colors.green.shade700
                          : Colors.grey,
                  fontSize: checkMotorRunning(deviceDetails.id, 0) ? 18 : 14,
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

  // Functions------------------------------------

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
            name: devicesElement['name'!].toString().capitalize(),
            value: devicesElement['id'],
          ),
        );
      }
      if (devicesElement['priority'] != null &&
          devicesElement['priority'] == 2) {
        dropDownController2.setDropDown(
          DropDownValueModel(
            name: devicesElement['name'!].toString().capitalize(),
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
        // firstDropDown.removeWhere(
        //       (element) =>
        //   element.value == dropDownController1.dropDownValue?.value,
        // );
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
        // secondDropDown.removeWhere(
        //       (element) =>
        //   element.value == dropDownController2.dropDownValue?.value,
        // );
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
        // thirdDropDown.removeWhere(
        //       (element) =>
        //   element.value == dropDownController3.dropDownValue?.value,
        // );
      }
    }
  }

  void checkNetwork() async {
    connectivity.initialize();

    connectivity.connectionChangeSubject.listen((event) {
      if (mounted) {
        setState(() {
          internetConnected = event;
        });
        if (event) {
          BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
        }
      }
    });
  }

  Future<void> listenWebSocket() async {
    if (deviceList != null &&
        deviceList!.deviceDetails != null &&
        deviceList!.deviceDetails!.isNotEmpty) {
      websocketSingleton = WebsocketSingleton(data);


      websocketSingleton!.initialize();

      await Future.delayed(Duration(seconds: 2),(){
        if (mounted) {
          setState(() {
            socketConnected =  websocketSingleton!.checkConnection()!;
            BlocProvider.of<DeviceBloc>(
              context,
            ).add(SocketConnectionEvent(socketConnected));
          });
        }
      });
      websocketSingleton!.websocketListSubject.listen((event) {
        List<WebSocketResponse> socketResponse = [];
        if (websocketSingleton!.checkConnection() != null &&
            websocketSingleton!.checkConnection()!) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          socketResponse.add(response);
          handleWebSocketResponse(socketResponse);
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

      websocketSingleton!.websocketErrorSubject
          .switchMap((event) async* {
            yield await event;
          })
          .listen((event) {
            Fluttertoast.showToast(msg: event.toString());
            if (mounted) {
              setState(() {
                socketConnected =
                    websocketSingleton!.checkConnection() != null
                        ? websocketSingleton!.checkConnection()!
                        : false;
                BlocProvider.of<DeviceBloc>(
                  context,
                ).add(SocketConnectionEvent(socketConnected));
              });
            }
          });
    }
  }

  handleWebSocketResponse(List<WebSocketResponse> response) {
    if (devicesStatus.isNotEmpty && response.isNotEmpty) {
      int i = 0;
      for (WebSocketResponse res in response) {
        if (res.update != null && res.update!.isNotEmpty) {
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

  List<DropDownValueModel> parentList() {
    return parentDropDown
        .map(
          (e) => DropDownValueModel(name: e.name.capitalize(), value: e.value),
        )
        .toList();
  }

  checkMotorRunning(id, applianceIndex) {
    int index = devicesStatus.indexWhere((element) => element.id == id);
    return devicesStatus.elementAt(index).appliancesStatus != null
        ? devicesStatus
            .elementAt(index)
            .appliancesStatus![applianceIndex]
            .devicesStatus
        : false;
  }
}
