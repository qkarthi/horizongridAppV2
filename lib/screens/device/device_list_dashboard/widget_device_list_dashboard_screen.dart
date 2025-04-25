import 'dart:convert';
import 'dart:developer';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/screens/device/device_details/device_details.dart';
import 'package:intl/intl.dart';
import '../../../bloc/device/device_bloc.dart';
import '../../../bloc/device/device_event.dart';
import '../../../bloc/device/device_state.dart';
import '../../../model/device/device_list_response.dart';
import '../../../service/app_constants.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/route_path.dart';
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
  bool internetConnected = false;
  bool isDark = false;

  WebsocketSingleton? websocketSingleton;
  ConnectionStatusSingleton connectivity =
      ConnectionStatusSingleton.getInstance();

  List<ManageDevices> devicesStatus = [];

  // JSON message to send as the first message
  Map<String, dynamic> data = {};

  String themeChangeModeData = "3";
  String token = "";

  @override
  void initState() {
    // TODO: implement initState
    getThemeData();
    checkNetwork();

    super.initState();
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );
    final getToken = await preferenceHelper.getString(PreferenceHelper.TOKEN);
    token = getToken ?? "";

    themeChangeModeData = themeMode ?? "3";
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenerDeviceBloc(context, state);
      },
      builder: (context, DeviceState state) {
        return buildDeviceList(context);
      },
    );
  }

  _listenerDeviceBloc(context, state) {
    if (state is GetDeviceListLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    } else if (state is GetDeviceListErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      toastMessage(
        state.error,
        CustomColors.darkPrimaryColor,
        CustomColors.containerBG,
      );
    } else if (state is GetDeviceListLoadedState) {
      deviceList = state.resp;

      if (deviceList != null &&
          deviceList!.deviceDetails != null &&
          deviceList!.deviceDetails!.isNotEmpty) {
        for (var devicesElement in deviceList!.deviceDetails!) {
          List<String> appliance = [];

          if (devicesElement.appliances != null &&
              devicesElement.appliances!.isNotEmpty) {
            for (var appliancesElement in devicesElement.appliances!) {
              for (
                int index = 0;
                index < appliancesElement.a1!.length;
                index++
              ) {
                devicesStatus.add(
                  ManageDevices(
                    id: devicesElement.id.toString(),
                    appliancesStatus: [
                      ManageDeviceApplianceStatus(
                        devicesStatus:
                            appliancesElement.a1![index].status == "1",
                        id: "a${index + 1}sta",
                      ),
                    ],
                  ),
                );
              }
            }

            data.addEntries(
              {
                devicesElement.id.toString(): {"TIME_SERIES":
                devicesElement.appliances!.length ==1 ?
                ["a1sta", "volr", "voly", "volb", "curb"]:
                ["a1sta","a2sta" "volr", "voly", "volb", "curb"]

                },
              }.entries,
            );
          } else {
            appliance.add("0");
            devicesStatus.add(
              ManageDevices(
                id: "0",
                appliancesStatus: [
                  ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
                ],
              ),
            );
          }
          listenWebSocket();
        }
      }

      if (deviceList?.userDetails?.fname == "NA") {
        GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
        Fluttertoast.showToast(msg: "Session expired, Please login again to continue.");

      }
    }

    if (state is DeviceThemeModeLoadedState) {
      setState(() {
        themeChangeModeData = state.isDark;
      });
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
    return internetConnected
        ? Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),

          child:
              deviceList != null
                  ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      loginDetails(),
                      SizedBox(height: 20),
                      devicesListBuilder(),
                    ],
                  )
                  : Container(),
        )
        : internetConnectError();
  }

  Widget loginDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deviceList!.userDetails != null &&
                      deviceList!.userDetails!.fname != null
                  ? deviceList!.userDetails!.fname.toString()
                  : "",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: switchTextColor(),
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
                      fontSize: 15,
                    ),
                  ),
                  TextSpan(
                    text:
                        deviceList!.userDetails != null &&
                                deviceList!.userDetails!.lastLogin != null &&
                                deviceList!.userDetails!.lastLogin! > 0
                            ? formatTimestamp(deviceList!.userDetails!.lastLogin)
                            : "-",
                    style: TextStyle(
                      color: switchTextColor(),
                      fontFamily: AppConstants.poppinsFamily,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
        Text("Sort",style: TextStyle(fontSize: 16,color: Colors.grey),),
        Text("Sort1",style: TextStyle(fontSize: 16,color: Colors.grey),)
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
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            deviceNameBuilder(devicesIndex),
            SizedBox(height: 4),
            deviceList!.deviceDetails![devicesIndex].status! &&
                    deviceList!.deviceDetails![devicesIndex].appliances !=
                        null &&
                    deviceList!
                        .deviceDetails![devicesIndex]
                        .appliances!
                        .isNotEmpty
                ? Row(
                  mainAxisSize: MainAxisSize.max,
                  spacing: 5,
                  children: widgetDevicesAppliancesBuilder(devicesIndex),
                )
                : deviceOffStatusBuilder(
                  deviceList!.deviceDetails![devicesIndex].lastDisconnected,
                  deviceList!.deviceDetails![devicesIndex].template=="generic",
                ),
          ],
        ),
      ),
    );
  }

  Widget deviceNameBuilder(index) {
    return Text(
      deviceList!.deviceDetails![index].name != null &&
              deviceList!.deviceDetails![index].name!.isNotEmpty
          ? deviceList!.deviceDetails![index].name.toString()
          : "-",
      style: TextStyle(
        color: switchTextColor(),
        fontFamily: AppConstants.poppinsFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  List<Widget> widgetDevicesAppliancesBuilder(devicesIndex) {
    List<Widget> widgetList = <Widget>[];
    for (
      int appliancesIndex = 0;
      appliancesIndex <
          deviceList!.deviceDetails![devicesIndex].appliances!.length;
      appliancesIndex++
    ) {
      widgetList = widgetDevicesAppliancesList(devicesIndex, appliancesIndex);
    }
    ;
    return widgetList;
  }

  List<Widget> widgetDevicesAppliancesList(devicesIndex, appliancesIndex) {
    final widgetList = <Widget>[
      for (
        int index = 0;
        index <
            deviceList!
                .deviceDetails![devicesIndex]
                .appliances![appliancesIndex]
                .a1!
                .length;
        index++
      )
        deviceApplianceOnStatusBuilder(
          devicesStatus[devicesIndex].appliancesStatus![index].devicesStatus!,
          deviceList!
              .deviceDetails![devicesIndex]
              .appliances![appliancesIndex]
              .a1!
              .length,
          devicesIndex,
          appliancesIndex,
        ),
    ];
    return widgetList;
  }

  // online Devices Appliances Status widgets
  Widget deviceApplianceOnStatusBuilder(
    bool devicesApplianceOn,
    applianceCount,
    devicesIndex,
    applianceIndex,
  ) {
    return Expanded(
      flex: 1,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DeviceDetails(
                    deviceRunning:
                        devicesStatus[devicesIndex]
                            .appliancesStatus![applianceIndex]
                            .devicesStatus!,
                    deviceData: deviceList!.deviceDetails![devicesIndex],
                    websocketSingleton: websocketSingleton!,
                  ),
            ),
          ).then((value) {
            if(value != null && value==true){
              BlocProvider.of<DeviceBloc>(context).add(GetDeviceListEvent());
            }
          },);
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color:
                devicesApplianceOn
                    ? Colors.green.shade300
                    : Colors.grey.shade100,
          ),
          child: devicesApplianceOnlineStatus(devicesApplianceOn),
        ),
      ),
    );
  }

  Widget devicesApplianceOnlineStatus(bool devicesOn) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          devicesOn
              ? SvgPicture.asset("assets/images/well_motor_on.svg")
              : SvgPicture.asset("assets/images/well_motor_off.svg"),
          SizedBox(height: 5),
          Text(
            devicesOn ? "Running" : "Stopped",
            style: TextStyle(
              color: devicesOn ? Colors.green.shade700 : Colors.grey,
              fontSize: devicesOn ? 20 : 16,
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  //Offline Status Widgets
  Widget deviceOffStatusBuilder(timeStamp,isGenericDevice) {
    return GestureDetector(
      onTap: (){
        if(isGenericDevice){
          Fluttertoast.showToast(msg: "Currently services are "
              "unavailable, Please try refreshing the page");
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

  String formatTimestamp(int? timestamp) {
    if (timestamp != null) {
      DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return DateFormat('dd MMM yyyy hh:mm a').format(date);
    }
    return '-';
  }

  // Future<dynamic> get<T>() async {
  //   try {
  //     var request = http.Request(
  //         'GET',
  //         Uri.parse("http://qkarthi.asuscomm.com:8085/getData"),
  //       )
  //       ..headers.addAll({
  //         "Authorization": "Bearer $token",
  //         HttpHeaders.contentTypeHeader: "application/json",
  //         "callMethod": "DOCTOR_AVAILABILITY",
  //       });
  //     var params = {};
  //     request.body = jsonEncode(params);
  //
  //     final response = await request.send().timeout(
  //       const Duration(seconds: 100),
  //     );
  //     dynamic body = await response.stream.bytesToString();
  //     if (response.statusCode == 200) {
  //       var responseJson = jsonDecode(body);
  //       deviceList = ListDetails.fromJson(responseJson);
  //       if (deviceList != null &&
  //           deviceList!.deviceDetails != null &&
  //           deviceList!.deviceDetails!.isNotEmpty) {
  //         for (var devicesElement in deviceList!.deviceDetails!) {
  //           List<String> appliance = [];
  //
  //           if (devicesElement.appliances != null &&
  //               devicesElement.appliances!.isNotEmpty) {
  //             for (var appliancesElement in devicesElement.appliances!) {
  //               for (
  //                 int index = 0;
  //                 index < appliancesElement.a1!.length;
  //                 index++
  //               ) {
  //                 appliance.add("a${index + 1}sta");
  //                 devicesStatus.add(
  //                   ManageDevices(
  //                     id: devicesElement.id.toString(),
  //                     appliancesStatus: [
  //                       ManageDeviceApplianceStatus(
  //                         devicesStatus:
  //                             appliancesElement.a1![index].status == "1",
  //                         id: "a${index + 1}sta",
  //                       ),
  //                     ],
  //                   ),
  //                 );
  //               }
  //             }
  //
  //             data.addEntries(
  //               {
  //                 devicesElement.id.toString(): {"TIME_SERIES": appliance},
  //               }.entries,
  //             );
  //           } else {
  //             appliance.add("0");
  //             devicesStatus.add(
  //               ManageDevices(
  //                 id: "0",
  //                 appliancesStatus: [
  //                   ManageDeviceApplianceStatus(devicesStatus: false, id: "0"),
  //                 ],
  //               ),
  //             );
  //           }
  //         }
  //         listenWebSocket();
  //       }
  //     }
  //   } catch (ex) {}
  // }

  void checkNetwork() async {
    connectivity.initialize();

    connectivity.connectionChange.listen((event) {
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

  Widget internetConnectError() {
    return Container(
      alignment: Alignment.center,
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Internet Disconnected",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 18,
              fontFamily: AppConstants.poppinsFamily,
            ),
          ),
          ElevatedButton(
            onPressed: () {
              AppSettings.openAppSettings(
                type: AppSettingsType.wifi,
              ).then((value) {});
            },
            child: Text("Go To Setting"),
          ),
        ],
      ),
    );
  }

  void listenWebSocket() {
    if (deviceList != null &&
        deviceList!.deviceDetails != null &&
        deviceList!.deviceDetails!.isNotEmpty) {
      websocketSingleton = WebsocketSingleton(token, data);
      websocketSingleton!.initialize();
      websocketSingleton!.webSocketStream.listen((event) {
        List<WebSocketResponse> socketResponse=[];
        if (websocketSingleton!.checkConnection()) {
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

      websocketSingleton!.webSocketErrorStream.listen((event) {
        Fluttertoast.showToast(msg: event.toString());
        if (mounted) {
          setState(() {
            socketConnected = websocketSingleton!.checkConnection();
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
      for(WebSocketResponse res in response) {
        if (res.update != null && res.update!.isNotEmpty) {
          for (var socketElement in res.update!) {
            if (socketElement.latest != null &&
                socketElement.latest!.tIMESERIES != null &&
                socketElement.latest!.tIMESERIES!.a1sta != null) {
              int deviceIndex = devicesStatus.indexWhere(
                    (element) => element.id == socketElement.entityId!.id,
              );
              devicesStatus[deviceIndex].appliancesStatus![i].devicesStatus =
                  socketElement.latest!.tIMESERIES!.a1sta!.value == "1";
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

  Color switchTextColor() {
    if (isDark) {
      return Colors.white;
    }
    return Colors.black;
  }
}
