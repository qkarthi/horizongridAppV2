import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/device/device_edit_request.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/utils/web_socket/check_connectivity.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';
import 'package:intl/intl.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import '../../../model/device/raw_dynamic_request.dart';
import '../../../screens/mode/component.dart';
import '../../../screens/mode/scheduler_shared_utility.dart';
import '../../model/scheduler_response.dart';

class WidgetDetailsTemplateHGFWMC3P2MV1 extends StatefulWidget {
  final int screenType;
  final bool device1Running;
  final bool device2Running;
  final DeviceHGWC3P2MV1? deviceData;
  final String applianceId;

  const WidgetDetailsTemplateHGFWMC3P2MV1({
    super.key,
    required this.device1Running,
    required this.device2Running,
    required this.screenType,
    this.deviceData,
    required this.applianceId,
  });

  @override
  State<WidgetDetailsTemplateHGFWMC3P2MV1> createState() =>
      _WidgetDetailsTemplateHGFWMC3P2MV1State();
}

class _WidgetDetailsTemplateHGFWMC3P2MV1State
    extends State<WidgetDetailsTemplateHGFWMC3P2MV1>
    with TickerProviderStateMixin {
  final PageController _controller = PageController();
  int selectedIndex = 0;
  String themeChangeModeData = "3";
  bool isDark = false;
  bool? deviceOnline;
  bool device1Running = false;
  bool device2Running = false;
  bool internetConnected = true;
  DeviceHGWC3P2MV1? deviceData;
  ConnectionStatusSingleton connectivity =
      ConnectionStatusSingleton.getInstance();
  BuildContext? deviceBlocContext;

  late final AppLifecycleListener _listener;
  WebsocketManager? socket;

  @override
  void initState() {
    device1Running = widget.device1Running;
    device2Running = widget.device2Running;
    deviceData = widget.deviceData;

    getThemeData();
    checkNetwork();
    handleAppCycleState();
    super.initState();
  }


  handleAppCycleState(){
    _listener = AppLifecycleListener(
      onResume: () => _handleTransition('resume'),
      onInactive: () => _handleTransition('inactive'),
      onPause: () => _handleTransition('pause'),
      onDetach: () => _handleTransition('detach'),
    );

  }



  void _handleTransition(String name) {
      log(name+"name");
    if(name == "resume"){
      getThemeData();
    }
    else{
      WebsocketPool.disposeInstance( deviceData!.id!);
    }
  }

  void initializeWebSocket() async {

    Map<String,dynamic> data=
    {
      deviceData!.id!: {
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
          "curf",
        ],
      },
    };
    socket =WebsocketPool.getInstance(deviceData!.id!, data);
    socket!.initialize();
  }


  void checkNetwork() async {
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

  setDeviceDetails(DeviceHGWC3P2MV1 details, device1running, device2running) {
    setState(() {
      deviceData = details;
      device1Running = device1running;
      device2Running = device2running;
    });
  }

  updateDeviceName(dName) {
    setState(() {
      deviceData!.name = dName;
    });
  }

  updateApplianceMode(applianceType, value) {
    setState(() {
      if (applianceType == "a1ops") {
        widget.deviceData!.appliances![0].a1![0].mode!.opearation = value;
      } else if (applianceType == "a2ops") {
        widget.deviceData!.appliances![0].a2![0].mode!.opearation = value;
      }
    });
  }

  updateModeVal(modeType, value) {
    setState(() {
      if (modeType == "a1auDly") {
        widget.deviceData!.appliances![0].a1![0].mode!.autoDelay = value;
      } else if (modeType == "a1cyc") {
        widget.deviceData!.appliances![0].a1![0].mode!.cyclic = value;
      } else if (modeType == "a2cTmr") {
        widget.deviceData!.appliances![0].a2![0].mode!.countdown = value;
      }
    });
  }

  void tabChange(int value) {
    setState(() {
      if (value <= 2) {
        selectedIndex = value;
        _controller.jumpToPage(value);
      } else {
        selectedIndex = value - 1;
        _controller.jumpToPage(value - 1);
      }
    });
  }

  getThemeData() async {
    if(mounted){
    DeviceONOFF request = DeviceONOFF(
      method: "checkStatus",
      params: {},
      persistent: false,
      timeout: 5000,
    );
    BlocProvider.of<DeviceBloc>(
      context,
    ).add(DeviceOfflineCheckEvent(request, widget.deviceData!.id.toString()));
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );

    setState(() {
      themeChangeModeData = themeMode ?? "3";
    });
    }
  }

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        listenerDevice(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return internetConnected
            ? deviceOnline != null
                ? deviceOnline!
                    ? buildDeviceDetailsTab()
                    : deviceOfflineMsg()
                : Container()
            : internetConnectError(context);
      },
    );
  }

  listenerDevice(context, state) {
    if (state is GetDeviceOfflineCheckLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is GetDeviceOfflineCheckErrorState) {
      setState(() {
        deviceOnline = false;
      });
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is GetDeviceOfflineCheckLoadedState) {
      setState(() {
        deviceOnline = state.checkResponse.value == 1;
      });
      if(deviceOnline!) {
        log("subash");
        initializeWebSocket();
      }

      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
  }

  Widget buildDeviceDetailsTab() {
    return Container(
      color: isDark ? CustomColors.primaryColor : Colors.white,
      margin: EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8),
            child: Center(
              child: Text(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                deviceData != null && deviceData!.name != null
                    ? deviceData!.name!.capitalize()
                    : "-",
                style: TextStyle(
                  fontFamily: AppConstants.poppinsFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: Container(
              padding: const EdgeInsets.only(left: 10, right: 10),
              height: 50,
              decoration: BoxDecoration(
                color:
                    isDark
                        ? CustomColors.darkPrimaryColor
                        : CustomColors.containerBG,
                borderRadius: const BorderRadius.all(Radius.circular(50)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.transparent : Colors.grey.shade300,
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildTabTitle("Control", 0),
                  const SizedBox(width: 5),
                  buildTabTitle("Mode", 1),
                  const SizedBox(width: 5),
                  buildTabTitle("Settings", 2),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              allowImplicitScrolling: false,
              onPageChanged: (int value) {
                setState(() {
                  tabChange(value);
                });
              },
              children: [buildTabControl(), buildTabMode(), buildTabSettings()],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTabTitle(String title, index) {
    return Expanded(
      child: InkWell(
        onTap: () {
          tabChange(index);
        },
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color:
                selectedIndex == index
                    ? isDark
                        ? CustomColors.darkPrimaryBG
                        : CustomColors.primaryColor
                    : isDark
                    ? CustomColors.darkPrimaryColor
                    : CustomColors.containerBG,
            borderRadius: BorderRadius.all(Radius.circular(50)),
          ),
          child: Center(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    selectedIndex == index
                        ? isDark
                            ? CustomColors.primaryColor
                            : CustomColors.containerBG
                        : isDark
                        ? Colors.white
                        : Colors.black,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTabControl() {
    return DeviceControlTab(
      deviceData: deviceData!,
      device1Running: device1Running,
      device2Running: device2Running,
      setDeviceDetails: setDeviceDetails,
      applianceId : widget.applianceId
    );
  }

  // Widget buildTabSchedule() {
  //   return DeviceScheduleTab();
  // }

  Widget buildTabMode() {
    return DeviceModeTab(
      deviceData: widget.deviceData!,
      updateApplianceMode: updateApplianceMode,
      updateModeVal: updateModeVal,
    );
  }

  Widget buildTabSettings() {
    return DeviceSettingTab(
      details: widget.deviceData!,
      updateDeviceName: updateDeviceName,
    );
  }

  Widget deviceOfflineMsg() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Device offline detected, Waiting for acknowledgement 15 mins",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
              fontSize: 20,
              color: Colors.red,
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, 1);
            },
            child: Text("Go Back"),
          ),
        ],
      ),
    );
  }
}

//Device On,Off functions tab
class DeviceControlTab extends StatefulWidget {
  final DeviceHGWC3P2MV1 deviceData;
  final bool device1Running;
  final bool device2Running;
  final Function setDeviceDetails;
  final String applianceId;

  const DeviceControlTab({
    super.key,
    required this.deviceData,
    required this.device1Running,
    required this.device2Running,
    required this.setDeviceDetails,
    required this.applianceId,
  });

  @override
  State<DeviceControlTab> createState() => _DeviceControlTabState();
}

class _DeviceControlTabState extends State<DeviceControlTab> {
  Timer? onTimer;
  Timer? offTimer;
  Timer? blinking;
  int selectedIndex = 0;

  bool _visible = false;
  bool device1Running = false;
  bool device2Running = false;
  bool socketConnected = true;
  String token = "";
  String themeChangeModeData = "3";

  PageController _controller = PageController();

  DeviceHGWC3P2MV1? deviceData;
  Voltage? voltage;
  Current? current;
  String? vr;
  String? vy;
  String? vb;
  String? cr;
  String? cb;
  String? cy;
  bool? isDark;

  WebsocketManager? socket;

  Map<String, dynamic> data = {};

  @override
  void dispose() {
    if (blinking != null) {
      blinking!.cancel();
    }
    WebsocketPool.disposeInstance( deviceData!.id!);

    super.dispose();
  }

  @override
  void initState() {
    deviceData = widget.deviceData;
    device1Running = widget.device1Running;
    device2Running = widget.device2Running;
    if (widget.applianceId == "a1") {
      selectedIndex = 0;
      _controller =  PageController(initialPage: selectedIndex);
    } else if (widget.applianceId == "a2") {
      selectedIndex = 1;
      _controller =  PageController(initialPage: selectedIndex);

    }

    blinkingTimerInitialize();
    getThemeData();
    listenWebSocket();
    super.initState();
  }

  blinkingTimerInitialize() async {
    if (deviceData!.appliances![0].a1![0].dryrunTh == "1" ||
        (widget.deviceData.voltage?.hvTh == '1' ||
            widget.deviceData.voltage?.lvTh == '1') ||
        deviceData!.appliances![0].a1![0].overloadTh == "1") {
      blinking = Timer.periodic(Duration(milliseconds: 500), (timer) {
        setState(() {
          _visible = !_visible;
        });
      });
    }
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );
    final getToken = await preferenceHelper.getString(PreferenceHelper.TOKEN);
    setState(() {
      token = getToken ?? "";
    });

    themeChangeModeData = themeMode ?? "3";
  }

  void listenWebSocket() async {
    log("listenWebSocket");
    vr = deviceData!.voltage!.r;
    vb = deviceData!.voltage!.b;
    vy = deviceData!.voltage!.y;
    voltage = Voltage(
      r: vr,
      y: vy,
      b: vb,
      hvTh: deviceData!.voltage!.hvTh!,
      lvTh: deviceData!.voltage!.lvTh!,
    );
    // Map<String,dynamic> data=
    // {
    //   deviceData!.id!: {
    //     "TIME_SERIES": [
    //       "a1sta",
    //       "a1st",
    //       "a2sta",
    //       "a2st",
    //       "volr",
    //       "voly",
    //       "volb",
    //       "curb",
    //       "cury",
    //       "curr",
    //       "curd",
    //       "cure",
    //       "curf",
    //     ],
    //   },
    // };
     socket =WebsocketPool.getInstance(deviceData!.id!,{});
    //socket!.initialize();
    socket!.websocketSubject.listen((event) {
      if (mounted) {
        socketConnected = true;
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(SocketConnectionEvent(socketConnected));
        if (socket!.isConnected() != null &&
            socket!.isConnected()!) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          if (response.update != null && response.update!.isNotEmpty) {
            if (response.update![0].entityId!.id == widget.deviceData.id) {
              handleWebSocketResponse(response);
            }
          }
        }
      }
    });

    socket!.websocketErrorSubject.listen((event) {
      if (mounted) {
        socketConnected =
        socket!.isConnected() != null
                ? socket!.isConnected()!
                : false;
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(SocketConnectionEvent(socketConnected));
        Fluttertoast.showToast(msg: event.toString());
      }
    });
  }

  handleWebSocketResponse(WebSocketResponse res) async {
    if (res.update != null && res.update!.isNotEmpty) {
      for (var socketElement in res.update!) {
        if (socketElement.entityId!.id == widget.deviceData.id) {
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.a2st != null &&
              socketElement.latest!.tIMESERIES!.a2st!.value != null &&
              socketElement.latest!.tIMESERIES!.a2st!.value!.isNotEmpty) {
            setState(() {
              device2Running =
                  socketElement.latest!.tIMESERIES!.a2st!.value == "1";
            });
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.a1st != null &&
              socketElement.latest!.tIMESERIES!.a1st!.value != null &&
              socketElement.latest!.tIMESERIES!.a1st!.value!.isNotEmpty) {
            setState(() {
              device1Running =
                  socketElement.latest!.tIMESERIES!.a1st!.value == "1";
              BlocProvider.of<DeviceBloc>(
                context,
              ).add(ShowDeviceAuthLoaderEvent(false));
            });
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.volr != null &&
              socketElement.latest!.tIMESERIES!.volr!.value != null &&
              socketElement.latest!.tIMESERIES!.volr!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.volr!.value!) >
                  0) {
            vr = socketElement.latest!.tIMESERIES!.volr!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.voly != null &&
              socketElement.latest!.tIMESERIES!.voly!.value != null &&
              socketElement.latest!.tIMESERIES!.voly!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.voly!.value!) >
                  0) {
            vy = socketElement.latest!.tIMESERIES!.voly!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.volb != null &&
              socketElement.latest!.tIMESERIES!.volb!.value != null &&
              socketElement.latest!.tIMESERIES!.volb!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.volb!.value!) >
                  0) {
            vb = socketElement.latest!.tIMESERIES!.volb!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curb != null &&
              socketElement.latest!.tIMESERIES!.curb!.value != null &&
              socketElement.latest!.tIMESERIES!.curb!.value!.isNotEmpty) {
            cb = socketElement.latest!.tIMESERIES!.curb!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.cury != null &&
              socketElement.latest!.tIMESERIES!.cury!.value != null &&
              socketElement.latest!.tIMESERIES!.cury!.value!.isNotEmpty) {
            cy = socketElement.latest!.tIMESERIES!.cury!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curr != null &&
              socketElement.latest!.tIMESERIES!.curr!.value != null &&
              socketElement.latest!.tIMESERIES!.curr!.value!.isNotEmpty) {
            cr = socketElement.latest!.tIMESERIES!.curr!.value!;
          }
        }
      }
    }

    voltage = Voltage(
      r: vr,
      y: vy,
      b: vb,
      hvTh: deviceData!.voltage!.hvTh!,
      lvTh: deviceData!.voltage!.lvTh!,
    );

    current = Current(b: cb, y: cy, r: cr);

    deviceData = DeviceHGWC3P2MV1(
      id: deviceData!.id,
      priority: deviceData!.priority,
      name: deviceData!.name,
      template: deviceData!.template,
      fwVersion: deviceData!.fwVersion,
      IPaddress: deviceData!.IPaddress,
      mac: deviceData!.mac,
      rssi: deviceData!.rssi,
      wifiNetwork: deviceData!.wifiNetwork,
      status: deviceData!.status,
      lastConnected: deviceData!.lastConnected,
      lastDisconnected: deviceData!.lastDisconnected,
      voltage: voltage,
      hwVersion: deviceData!.hwVersion,
      appliances: deviceData!.appliances,
    );
    deviceData!.appliances![0].a1![0].status = device1Running ? "1" : "0";
    deviceData!.appliances![0].a2![0].status = device2Running ? "1" : "0";
    if (mounted) {
      setState(() {
        voltage;
        current;
        deviceData;
        widget.setDeviceDetails(deviceData, device1Running, device2Running);
      });
    }
  }

  BuildContext? deviceBlocContext;

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;
    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenOnOff(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return deviceControl();
      },
    );
  }

  _listenOnOff(context, state) async {
    if (state is GetDeviceONOFFErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }

    if(state is GetDeviceOfflineCheckLoadedState){
      listenWebSocket();
    }
  }

  Widget deviceControl() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 0),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              devicesVoltage(),
              const SizedBox(height: 20),
              buildDeviceMotorTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget devicesVoltage() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        // border: Border.all(color: isDark! ? Colors.transparent : Colors.grey, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark! ? Colors.transparent : Colors.grey,
            blurRadius: 2,
          ),
        ],
        color: isDark! ? CustomColors.darkPrimaryColor : Colors.white,
      ),
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                flex: 1,
                child: deviceVoltageBuilder(
                  title: "RY",
                  bgColor: Colors.red,
                  voltage:
                      deviceData != null &&
                              deviceData!.voltage != null &&
                              deviceData!.voltage!.r != null &&
                              deviceData!.voltage!.r!.isNotEmpty
                          ? deviceData!.voltage!.r.toString()
                          : "0",
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                flex: 1,
                child: deviceVoltageBuilder(
                  title: "YB",
                  bgColor: Color(0xFFFFAA32),
                  voltage:
                      deviceData != null &&
                              deviceData!.voltage != null &&
                              deviceData!.voltage!.y != null &&
                              deviceData!.voltage!.y!.isNotEmpty
                          ? deviceData!.voltage!.y.toString()
                          : "0",
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                flex: 1,
                child: deviceVoltageBuilder(
                  title: "BR",
                  bgColor: Colors.blue,
                  voltage:
                      deviceData != null &&
                              deviceData!.voltage != null &&
                              deviceData!.voltage!.b != null &&
                              deviceData!.voltage!.b!.isNotEmpty
                          ? deviceData!.voltage!.b.toString()
                          : "0",
                ),
              ),
            ],
          ),
          // const SizedBox(height: 15),
          // Row(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   mainAxisAlignment: MainAxisAlignment.spaceAround,
          //   children: [
          //     // Expanded(
          //     //   flex: 1,
          //     //   child: deviceCurrentBuilder(
          //     //     bgColor: Colors.red,
          //     //     current:
          //     //     deviceData != null &&
          //     //         deviceData!.current != null &&
          //     //         deviceData!.current!.r != null &&
          //     //         deviceData!.current!.r!.isNotEmpty
          //     //         ? deviceData!.current!.r.toString()
          //     //         : "0",
          //     //   ),
          //     // ),
          //     // const SizedBox(width: 15),
          //     Expanded(
          //       flex: 1,
          //       child: deviceCurrentBuilder(
          //         bgColor: Color(0xFFFFAA32),
          //         current:
          //             deviceRunning &&
          //                     deviceData != null &&
          //                     deviceData!.current != null &&
          //                     deviceData!.current!.b != null &&
          //                     deviceData!.current!.b!.isNotEmpty
          //                 ? deviceData!.current!.b.toString()
          //                 : "0",
          //       ),
          //     ),
          //     // const SizedBox(width: 15),
          //     // Expanded(
          //     //   flex: 1,
          //     //   child: deviceCurrentBuilder(
          //     //     bgColor: Colors.blue,
          //     //     current:
          //     //     deviceData != null &&
          //     //         deviceData!.current != null &&
          //     //         deviceData!.current!.b != null &&
          //     //         deviceData!.current!.b!.isNotEmpty
          //     //         ? deviceData!.current!.b.toString()
          //     //         : "0",
          //     //   ),
          //     // ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget deviceVoltageBuilder({
    Color? bgColor,
    String? voltage,
    String? title,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toString(),
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color: bgColor,
              fontSize: 25,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${double.parse(voltage!).ceilToDouble().toInt()}',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontFamily: AppConstants.poppinsFamily,
                    color: Colors.black,
                    fontSize: 25,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 3.0),
                  child: Text(
                    ' V',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontFamily: AppConstants.poppinsFamily,
                      color: Colors.black,
                      fontSize: 17,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget deviceCurrentBuilder({Color? bgColor, String? current}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        border: Border.all(color: Colors.grey.shade200, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Text(
              'Amp : ',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.poppinsFamily,
                color: Colors.grey.shade700,
                fontSize: 17,
              ),
            ),
          ),

          Text(
            current.toString(),
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color: Colors.black,
              fontSize: 25,
            ),
          ),
        ],
      ),
    );
  }

  // ON ,OFF
  Widget buildDeviceMotorTab() {
    return Container(
      color: isDark! ? CustomColors.primaryColor : Colors.white,
      height: MediaQuery.of(context).size.height,
      margin: EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: Container(
              padding: const EdgeInsets.only(left: 10, right: 10),
              height: 50,
              decoration: BoxDecoration(
                color:
                    isDark!
                        ? CustomColors.darkPrimaryColor
                        : CustomColors.containerBG,
                borderRadius: const BorderRadius.all(Radius.circular(50)),
                boxShadow: [
                  BoxShadow(
                    color: isDark! ? Colors.transparent : Colors.grey.shade300,
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment:
                    deviceData != null &&
                            deviceData!.appliances != null &&
                            deviceData!.appliances![0].a2 != null
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                children: [
                  buildTabTitle("Motor1", 0),
                  const SizedBox(width: 5),
                  deviceData != null &&
                          deviceData!.appliances != null &&
                          deviceData!.appliances![0].a2 != null
                      ? buildTabTitle("Motor 2", 1)
                      : Container(),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              allowImplicitScrolling: false,
              onPageChanged: (int value) {
                setState(() {
                  tabChange(value);
                });
              },
              children: [
                buildTabMotor1(),
                if (deviceData != null &&
                    deviceData!.appliances != null &&
                    deviceData!.appliances![0].a2 != null)
                  buildTabMotor2(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTabTitle(String title, index) {
    return Expanded(
      child: InkWell(
        onTap: () {
          tabChange(index);
        },
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color:
                selectedIndex == index
                    ? isDark!
                        ? CustomColors.darkPrimaryBG
                        : CustomColors.primaryColor
                    : isDark!
                    ? CustomColors.darkPrimaryColor
                    : CustomColors.containerBG,
            borderRadius: BorderRadius.all(Radius.circular(50)),
          ),
          child: Center(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    selectedIndex == index
                        ? isDark!
                            ? CustomColors.primaryColor
                            : CustomColors.containerBG
                        : isDark!
                        ? Colors.white
                        : Colors.black,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTabMotor1() {
    return DeviceControlMotorDetails(
      deviceData: deviceData!,
      device1Running: device1Running,
      device2Running: device2Running,
      deviceNo: 1,
      setDeviceDetails: widget.setDeviceDetails,
      blocContext: deviceBlocContext!,
    );
  }

  Widget buildTabMotor2() {
    return DeviceControlMotorDetails(
      deviceData: deviceData!,
      device2Running: device2Running,
      device1Running: device1Running,
      deviceNo: 2,
      setDeviceDetails: widget.setDeviceDetails,
      blocContext: deviceBlocContext!,
    );
  }

  void tabChange(int value) {
    setState(() {
      if (value <= 2) {
        selectedIndex = value;
        _controller.jumpToPage(value);
      } else {
        selectedIndex = value - 1;
        _controller.jumpToPage(value - 1);
      }
    });
  }
}

class DeviceControlMotorDetails extends StatefulWidget {
  final bool device2Running;
  final bool device1Running;
  final int deviceNo;
  final DeviceHGWC3P2MV1? deviceData;
  final Function setDeviceDetails;
  final BuildContext blocContext;

  const DeviceControlMotorDetails({
    super.key,
    required this.device1Running,
    required this.device2Running,
    this.deviceData,
    required this.deviceNo,
    required this.setDeviceDetails,
    required this.blocContext,
  });

  @override
  State<DeviceControlMotorDetails> createState() =>
      _DeviceControlMotorDetailsState();
}

class _DeviceControlMotorDetailsState extends State<DeviceControlMotorDetails> {
  Timer? onTimer;
  Timer? offTimer;
  Timer? blinking;
  bool _visible = false;
  bool isDark = false;
  bool deviceRunning = false;
  bool socketConnected = true;
  String token = "";
  String themeChangeModeData = "3";
  DeviceHGWC3P2MV1? deviceData;

  final player = AudioPlayer();

  Current? current;
  String? cr;
  String? cb;
  String? cy;
  String? vy;
  String? vr;
  String? vb;

  @override
  void initState() {
    deviceData = widget.deviceData;
    deviceRunning =
        widget.deviceNo == 1 ? widget.device1Running : widget.device2Running;

    blinkingTimerInitialize();
    getThemeData();
    listenWebSocket();
    super.initState();
  }

  blinkingTimerInitialize() async {
    if (deviceData!.appliances![0].a1![0].dryrunTh == "1" ||
        (widget.deviceData!.voltage?.hvTh == '1' ||
            widget.deviceData!.voltage?.lvTh == '1') ||
        deviceData!.appliances![0].a1![0].overloadTh == "1") {
      blinking = Timer.periodic(Duration(milliseconds: 500), (timer) {
        setState(() {
          _visible = !_visible;
        });
      });
    }
  }

  getThemeData() async {
    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(
      PreferenceHelper.CHANGE_THEME_MODE,
    );
    final getToken = await preferenceHelper.getString(PreferenceHelper.TOKEN);
    setState(() {
      token = getToken ?? "";
    });

    themeChangeModeData = themeMode ?? "3";
  }

  void listenWebSocket() async {
    var socket =WebsocketPool.getInstance(deviceData!.id!,null);

    socket!.websocketSubject.listen((event) {
      if (mounted) {
        socketConnected = true;
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(SocketConnectionEvent(socketConnected));
        if (socket!.isConnected() != null &&
            socket!.isConnected()!) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          if (response.update != null && response.update!.isNotEmpty) {
            if (response.update![0].entityId!.id == widget.deviceData!.id) {
              handleWebSocketResponse(response);
            }
          }
        }
      }
    });

    socket!.websocketErrorSubject.listen((event) {
      if (mounted) {
        socketConnected =
        socket!.isConnected() != null
                ? socket!.isConnected()!
                : false;
        BlocProvider.of<DeviceBloc>(
          context,
        ).add(SocketConnectionEvent(socketConnected));
        Fluttertoast.showToast(msg: event.toString());
      }
    });
  }

  handleWebSocketResponse(WebSocketResponse res) async {
    if (res.update != null && res.update!.isNotEmpty) {
      for (var socketElement in res.update!) {
        if (socketElement.entityId!.id == widget.deviceData!.id) {
          if (((socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a1sta != null &&
                      socketElement.latest!.tIMESERIES!.a1sta!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a1sta!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a1sta!.value! == "1") ||
                  (socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a2sta != null &&
                      socketElement.latest!.tIMESERIES!.a2sta!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a2sta!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a2sta!.value! ==
                          "1")) &&
              !deviceRunning) {
            if (onTimer != null) {
              onTimer!.cancel();
            }
            if (mounted) {
              setState(() {
                deviceRunning = true;
                BlocProvider.of<DeviceBloc>(
                  context,
                ).add(ShowDeviceAuthLoaderEvent(false));
              });
              player.play(AssetSource("audio/bell_sound.mpeg"));
            }
          }

          if (((socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a1st != null &&
                      socketElement.latest!.tIMESERIES!.a1st!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a1st!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a1st!.value! == "1") ||
                  (socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a2st != null &&
                      socketElement.latest!.tIMESERIES!.a2st!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a2st!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a2st!.value! == "1")) &&
              !deviceRunning) {
            if (onTimer != null) {
              onTimer!.cancel();
            }
            if (mounted) {
              setState(() {
                deviceRunning = true;
                BlocProvider.of<DeviceBloc>(
                  context,
                ).add(ShowDeviceAuthLoaderEvent(false));
              });
              player.play(AssetSource("audio/bell_sound.mpeg"));
            }
          }
          if (((socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a1st != null &&
                      socketElement.latest!.tIMESERIES!.a1st!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a1st!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a1st!.value! == "0") ||
                  (socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a2st != null &&
                      socketElement.latest!.tIMESERIES!.a2st!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a2st!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a2st!.value! == "0")) &&
              deviceRunning) {
            log("off");
            if (offTimer != null) {
              offTimer!.cancel();
            }

            player.play(AssetSource("audio/double_beep.mp3"));
            if (mounted) {
              setState(() {
                deviceRunning = false;
                BlocProvider.of<DeviceBloc>(
                  context,
                ).add(ShowDeviceAuthLoaderEvent(false));
              });
            }
          }
          if (((socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a1sta != null &&
                      socketElement.latest!.tIMESERIES!.a1sta!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a1sta!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a1sta!.value! == "0") ||
                  (socketElement.latest != null &&
                      socketElement.latest!.tIMESERIES!.a2sta != null &&
                      socketElement.latest!.tIMESERIES!.a2sta!.value != null &&
                      socketElement
                          .latest!
                          .tIMESERIES!
                          .a2sta!
                          .value!
                          .isNotEmpty &&
                      socketElement.latest!.tIMESERIES!.a2sta!.value! ==
                          "0")) &&
              deviceRunning) {
            if (offTimer != null) {
              offTimer!.cancel();
            }

            player.play(AssetSource("audio/double_beep.mp3"));
            if (mounted) {
              setState(() {
                deviceRunning = false;
                BlocProvider.of<DeviceBloc>(
                  context,
                ).add(ShowDeviceAuthLoaderEvent(false));
              });
            }
          }
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.volr != null &&
              socketElement.latest!.tIMESERIES!.volr!.value != null &&
              socketElement.latest!.tIMESERIES!.volr!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.volr!.value!) >
                  0) {
            vr = socketElement.latest!.tIMESERIES!.volr!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.voly != null &&
              socketElement.latest!.tIMESERIES!.voly!.value != null &&
              socketElement.latest!.tIMESERIES!.voly!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.voly!.value!) >
                  0) {
            vy = socketElement.latest!.tIMESERIES!.voly!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.volb != null &&
              socketElement.latest!.tIMESERIES!.volb!.value != null &&
              socketElement.latest!.tIMESERIES!.volb!.value!.isNotEmpty &&
              double.parse(socketElement.latest!.tIMESERIES!.volb!.value!) >
                  0) {
            vb = socketElement.latest!.tIMESERIES!.volb!.value!;
          }
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curb != null &&
              socketElement.latest!.tIMESERIES!.curb!.value != null &&
              socketElement.latest!.tIMESERIES!.curb!.value!.isNotEmpty) {
            cb = socketElement.latest!.tIMESERIES!.curb!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.cury != null &&
              socketElement.latest!.tIMESERIES!.cury!.value != null &&
              socketElement.latest!.tIMESERIES!.cury!.value!.isNotEmpty) {
            cy = socketElement.latest!.tIMESERIES!.cury!.value!;
          }

          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curr != null &&
              socketElement.latest!.tIMESERIES!.curr!.value != null &&
              socketElement.latest!.tIMESERIES!.curr!.value!.isNotEmpty) {
            cr = socketElement.latest!.tIMESERIES!.curr!.value!;
          }
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curd != null &&
              socketElement.latest!.tIMESERIES!.curd!.value != null &&
              socketElement.latest!.tIMESERIES!.curd!.value!.isNotEmpty) {
            cb = socketElement.latest!.tIMESERIES!.curd!.value!;
          }
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.cure != null &&
              socketElement.latest!.tIMESERIES!.cure!.value != null &&
              socketElement.latest!.tIMESERIES!.cure!.value!.isNotEmpty) {
            cy = socketElement.latest!.tIMESERIES!.cure!.value!;
          }
          if (socketElement.latest != null &&
              socketElement.latest!.tIMESERIES!.curf != null &&
              socketElement.latest!.tIMESERIES!.curf!.value != null &&
              socketElement.latest!.tIMESERIES!.curf!.value!.isNotEmpty) {
            cr = socketElement.latest!.tIMESERIES!.curf!.value!;
          }
        }
      }
    }
    setState(() {
      current = Current(r: cr, y: cy, b: cb);
    });

    deviceData = DeviceHGWC3P2MV1(
      id: deviceData!.id,
      priority: deviceData!.priority,
      name: deviceData!.name,
      template: deviceData!.template,
      fwVersion: deviceData!.fwVersion,
      IPaddress: deviceData!.IPaddress,
      mac: deviceData!.mac,
      rssi: deviceData!.rssi,
      wifiNetwork: deviceData!.wifiNetwork,
      status: deviceData!.status,
      voltage: Voltage(
        b: vb,
        y: vy,
        r: vr,
        elStat: deviceData!.voltage!.elStat,
        lvTh: deviceData!.voltage!.lvTh,
        hvTh: deviceData!.voltage!.hvTh,
      ),
      lastConnected: deviceData!.lastConnected,
      lastDisconnected: deviceData!.lastDisconnected,
      appliances: deviceData!.appliances,
      lastActive: deviceData!.lastActive,
    );
    deviceData!.appliances![0].a1![0].current = current;
    deviceData!.appliances![0].a2![0].current = current;
    if (mounted) {
      setState(() {
        deviceData;
        widget.setDeviceDetails(
          deviceData,
          widget.deviceNo == 1 ? deviceRunning : widget.device1Running,
          widget.deviceNo == 2 ? deviceRunning : widget.device2Running,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
    themeChangeModeData == "1"
        ? false
        : themeChangeModeData == "2"
        ? true
        : brightness == Brightness.dark;
    return Column(spacing: 20, children: [currentBuilder(), motorDetails()]);
  }

  Widget motorDetails() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        //border: Border.all(color: isDark! ? Colors.transparent : Colors.grey, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.grey,
            blurRadius: 2,
          ),
        ],
        color: isDark ? CustomColors.darkPrimaryColor : Colors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          deviceRunningText(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              InkWell(
                onTap: () async {
                  if (deviceData!.appliances![0].a1![0].dryrunTh != "1" &&
                      deviceData!.voltage?.hvTh != '1' &&
                      deviceData!.voltage?.lvTh != '1' &&
                      deviceData!.appliances![0].a1![0].overloadTh != "1") {
                    if (socketConnected) {
                      if (deviceRunning == false) {
                        DeviceONOFF request = DeviceONOFF(
                          method: widget.deviceNo == 1 ? "a1On" : "a2On",
                          params: true,
                          persistent: false,
                          timeout: 5000,
                        );

                        _showTurnOnDialog(context, request);
                      }
                    } else {
                      Fluttertoast.showToast(
                        msg: "Something went wrong, please try again later",
                      );
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg:
                          "Unable to operate motor. Check if sufficient water or voltage or current are available",
                    );
                  }
                },
                child: Column(
                  children: [
                    SizedBox(height: 140, child: onSwitch()),
                    deviceRunning ? motorStatusText() : greyColorText("ON"),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  if (deviceData!.appliances![0].a1![0].dryrunTh != "1" &&
                      deviceData!.voltage?.hvTh != '1' &&
                      deviceData!.voltage?.lvTh != '1' &&
                      deviceData!.appliances![0].a1![0].overloadTh != "1") {
                    if (socketConnected) {
                      if (deviceRunning == true) {
                        DeviceONOFF request = DeviceONOFF(
                          method: widget.deviceNo == 1 ? "a1On" : "a2On",
                          params: false,
                          persistent: false,
                          timeout: 5000,
                        );
                        _showTurnOffDialog(context, request);
                      }
                    } else {
                      Fluttertoast.showToast(
                        msg: "Something went wrong, please try again later",
                      );
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg:
                          "Unable to operate motor. Check if sufficient water or voltage or current are available",
                    );
                  }
                },
                child: Column(
                  children: [
                    SizedBox(height: 140, child: offSwitch()),
                    deviceRunning == false
                        ? motorStatusText()
                        : greyColorText("OFF"),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          issues(),
        ],
      ),
    );
  }

  Widget motorStatusText() {
    return Container(
      decoration: BoxDecoration(),
      child: Text(
        deviceRunning ? "ON" : "OFF",
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: deviceRunning ? Colors.green : Colors.red,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget greyColorText(String status) {
    return Text(
      status.toUpperCase(),
      style: TextStyle(
        fontWeight: FontWeight.w800,
        color: Colors.grey,
        fontSize: 16,
      ),
    );
  }

  Widget onSwitch() {
    return deviceRunning == true
        ? SvgPicture.asset(
          height: 140,
          width: 140,
          "assets/images/green_button.svg",
          fit: BoxFit.contain,
        )
        : SvgPicture.asset(
          height: 105,
          width: 105,
          "assets/images/white_button.svg",
          fit: BoxFit.contain,
        );
  }

  Widget offSwitch() {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(100)),
      ),
      child:
          deviceRunning == false
              ? SvgPicture.asset(
                height: 140,
                width: 140,
                "assets/images/red_button.svg",
                fit: BoxFit.fill,
              )
              : SvgPicture.asset(
                height: 105,
                width: 105,
                "assets/images/white_button.svg",
                fit: BoxFit.contain,
              ),

      // const Icon(
      //   Icons.power_settings_new_rounded,
      //   size: 85,
      //   color: Colors.white,
      // ),
    );
  }

  Widget currentBuilder() {
    return Container(
      margin: EdgeInsets.only(top: 15),
      padding: EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          deviceCurrentBuilder(
            bgColor: Colors.red,
            current:
                widget.deviceNo == 0
                    ? deviceRunning &&
                            deviceData != null &&
                            deviceData!.appliances![0] != null &&
                            deviceData!.appliances![0].a1![0] != null &&
                            deviceData!.appliances![0].a1![0].current != null &&
                            deviceData!.appliances![0].a1![0].current!.r !=
                                null &&
                            deviceData!
                                .appliances![0]
                                .a1![0]
                                .current!
                                .r!
                                .isNotEmpty
                        ? deviceData!.appliances![0].a1![0].current!.r
                            .toString()
                        : "0"
                    : deviceRunning &&
                        deviceData != null &&
                        deviceData!.appliances![0] != null &&
                        deviceData!.appliances![0].a2![0] != null &&
                        deviceData!.appliances![0].a2![0].current != null &&
                        deviceData!.appliances![0].a2![0].current!.r != null &&
                        deviceData!.appliances![0].a2![0].current!.r!.isNotEmpty
                    ? deviceData!.appliances![0].a2![0].current!.r.toString()
                    : "0",
            title: "R",
          ),
          const SizedBox(width: 15),
          deviceCurrentBuilder(
            bgColor: Color(0xFFFFAA32),
            current:
                widget.deviceNo == 0
                    ? deviceRunning &&
                            deviceData != null &&
                            deviceData!.appliances![0] != null &&
                            deviceData!.appliances![0].a1![0] != null &&
                            deviceData!.appliances![0].a1![0].current != null &&
                            deviceData!.appliances![0].a1![0].current!.y !=
                                null &&
                            deviceData!
                                .appliances![0]
                                .a1![0]
                                .current!
                                .y!
                                .isNotEmpty
                        ? deviceData!.appliances![0].a1![0].current!.y
                            .toString()
                        : "0"
                    : deviceRunning &&
                        deviceData != null &&
                        deviceData!.appliances![0] != null &&
                        deviceData!.appliances![0].a2![0] != null &&
                        deviceData!.appliances![0].a2![0].current != null &&
                        deviceData!.appliances![0].a2![0].current!.y != null &&
                        deviceData!.appliances![0].a2![0].current!.y!.isNotEmpty
                    ? deviceData!.appliances![0].a2![0].current!.y.toString()
                    : "0",
            title: "Y",
          ),
          const SizedBox(width: 15),
          deviceCurrentBuilder(
            bgColor: Colors.blue,
            current:
                widget.deviceNo == 0
                    ? deviceRunning &&
                            deviceData != null &&
                            deviceData!.appliances![0] != null &&
                            deviceData!.appliances![0].a1![0] != null &&
                            deviceData!.appliances![0].a1![0].current != null &&
                            deviceData!.appliances![0].a1![0].current!.b !=
                                null &&
                            deviceData!
                                .appliances![0]
                                .a1![0]
                                .current!
                                .b!
                                .isNotEmpty
                        ? deviceData!.appliances![0].a1![0].current!.b
                            .toString()
                        : "0"
                    : deviceRunning &&
                        deviceData != null &&
                        deviceData!.appliances![0] != null &&
                        deviceData!.appliances![0].a2![0] != null &&
                        deviceData!.appliances![0].a2![0].current != null &&
                        deviceData!.appliances![0].a2![0].current!.b != null &&
                        deviceData!.appliances![0].a2![0].current!.b!.isNotEmpty
                    ? deviceData!.appliances![0].a2![0].current!.b.toString()
                    : "0",
            title: "B",
          ),
        ],
      ),
    );
  }

  Widget deviceCurrentBuilder({
    Color? bgColor,
    String? current,
    String? title,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        border: Border.all(color: Colors.grey.shade200, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: Text(
              "${title!}:",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontFamily: AppConstants.poppinsFamily,
                color: bgColor,
                fontSize: 20,
              ),
            ),
          ),

          Text(
            "$current ",
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color: Colors.black,
              fontSize: 20,
            ),
          ),
          Text(
            " A",
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.poppinsFamily,
              color: Colors.black,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  //ISSUES Widgets

  Widget issues() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        issueBuilder(
          deviceData!.appliances![0].a1![0].dryrunTh == "1",
          "assets/images/water.svg",
          'Dry run',
        ),
        issueBuilder(
          widget.deviceData!.voltage?.hvTh == '1' ||
              widget.deviceData!.voltage?.lvTh == '1',
          "assets/images/thunder.svg",
          'Voltage',
        ),
        issueBuilder(
          deviceData!.appliances![0].a1![0].overloadTh == "1",
          "assets/images/overloaded.svg",
          'Low Power',
        ),
      ],
    );
  }

  Widget issueBuilder(isWarning, icon, issueType) {
    return Column(
      children: [
        isWarning
            ? AnimatedOpacity(
              opacity: _visible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 500),
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    icon,
                    colorFilter: ColorFilter.mode(
                      isWarning ? Colors.red : Colors.grey,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            )
            : Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              child: Center(
                child: SvgPicture.asset(
                  icon,
                  colorFilter: ColorFilter.mode(
                    isWarning ? Colors.red : Colors.grey,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
        const SizedBox(height: 10),
        Text(
          issueType.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isWarning ? Colors.red : Colors.grey,
            fontSize: 9,
          ),
        ),
        SizedBox(height: 10),
      ],
    );
  }

  Widget deviceRunningText() {
    return Container(
      margin: EdgeInsets.only(top: 8),
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: deviceRunning ? Colors.green.shade50 : Colors.red.shade50,
      ),
      child: Text(
        deviceRunning ? "Device Running" : "Device Stopped",
        style: TextStyle(
          fontFamily: AppConstants.poppinsFamily,
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: deviceRunning ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  void _showTurnOffDialog(BuildContext context, request) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => buildDialog(
            context,
            icon: Icons.power_settings_new,
            iconColor: Colors.redAccent,
            title: 'Are you sure?',
            message: 'Do you want to turn OFF the motor?',
            confirmText: 'Yes',
            cancelText: 'Keep On',

            onConfirm: () async {
              BlocProvider.of<DeviceBloc>(
                widget.blocContext,
              ).add(ShowDeviceAuthLoaderEvent(true));
              Navigator.of(context).pop();
              await Future.delayed(Duration(seconds: 1), () {});
              offTimer = Timer(Duration(seconds: 20), () {
                if (!offTimer!.isActive) {
                  BlocProvider.of<DeviceBloc>(
                    widget.blocContext,
                  ).add(ShowDeviceAuthLoaderEvent(false));
                  Fluttertoast.showToast(
                    msg:
                        "Something went wrong with device , please try again after 15 mins",
                  );
                }
              });
              BlocProvider.of<DeviceBloc>(
                widget.blocContext,
              ).add(DeviceONOFFEvent(request, widget.deviceData!.id!));
            },
            onCancel: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Motor remains ON'),
                  duration: Duration(milliseconds: 750),
                ),
              );
            },
          ),
    );
  }

  void _showTurnOnDialog(BuildContext context, request) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Container(
            child: buildDialog(
              context,
              icon: Icons.power_settings_new,
              iconColor: Colors.green,
              title: 'Start Motor?',
              message: 'Are you sure you want to turn ON the motor?',
              confirmText: 'Start',
              cancelText: 'Cancel',
              onConfirm: () async {
                BlocProvider.of<DeviceBloc>(
                  widget.blocContext,
                ).add(ShowDeviceAuthLoaderEvent(true));
                Navigator.of(context).pop();

                await Future.delayed(Duration(seconds: 1), () {});

                onTimer = Timer(Duration(seconds: 20), () {
                  if (!onTimer!.isActive) {
                    BlocProvider.of<DeviceBloc>(
                      widget.blocContext,
                    ).add(ShowDeviceAuthLoaderEvent(false));
                    Fluttertoast.showToast(
                      msg:
                          "Something went wrong with device , please try again after 15 mins",
                    );
                  }
                });
                BlocProvider.of<DeviceBloc>(
                  widget.blocContext,
                ).add(DeviceONOFFEvent(request, widget.deviceData!.id!));
              },
              onCancel: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Motor remains OFF'),
                    duration: Duration(milliseconds: 750),
                  ),
                );
              },
            ),
          ),
    );
  }

  AlertDialog buildDialog(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String confirmText,
    required String cancelText,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: iconColor,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
        decoration: BoxDecoration(color: Colors.white),
        child: Text(message, textAlign: TextAlign.center),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        Container(
          padding: EdgeInsets.only(top: 10, bottom: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: iconColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onConfirm,
                child: Text(confirmText),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onCancel,
                child: Text(cancelText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DeviceModeTab extends StatefulWidget {
  const DeviceModeTab({
    super.key,
    required this.deviceData,
    required this.updateApplianceMode,
    required this.updateModeVal,
  });

  final Function updateApplianceMode;
  final Function updateModeVal;

  final DeviceHGWC3P2MV1? deviceData;

  @override
  State<DeviceModeTab> createState() => _DeviceModeTabState();
}

class _DeviceModeTabState extends State<DeviceModeTab> {
  bool isDark = false;
  String themeChangeModeData = "3";
  BuildContext? deviceBlocContext;
  Scheduler? scheduler;
  Map<String, String>? schedulerMap;
  Map<String, String>? validSchedulerMap;

  @override
  void initState() {
    getThemeData();
    scheduler = widget.deviceData!.scheduler;

    schedulerMap = scheduler!.toJson().map(
      (key, value) => MapEntry(key, value ?? ''),
    );

    validSchedulerMap = Map.fromEntries(
      schedulerMap!.entries.where((entry) => isValidSchedule(entry.value)),
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenDevice(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return buildMode(context);
      },
    );
  }

  _listenDevice(context, state) {
    if (state is UpdateSharedScopeLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is UpdateSharedScopeErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is UpdateSharedScopeLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      // widget.updateDeviceName(deviceNameController.text);
      //deviceDetails!.name = deviceNameController.text;
      if (state.returnResp.data['type'] == "a1ops") {
        setState(() {
          widget.deviceData!.appliances![0].a1![0].mode!.opearation =
              state.returnResp.data['id'];
          toggleStates.updateAll(
            (key, _) => key == state.returnResp.data['label'],
          );
        });
        widget.updateApplianceMode("a1ops", state.returnResp.data['id']);
        Fluttertoast.showToast(msg: "Mode Changed Successfully");
      } else if (state.returnResp.data['type'] == "a2ops") {
        setState(() {
          widget.deviceData!.appliances![0].a2![0].mode!.opearation =
              state.returnResp.data['id'];
          toggleStates.updateAll(
            (key, _) => key == state.returnResp.data['label'],
          );
        });
        widget.updateApplianceMode("a2ops", state.returnResp.data['id']);
        Fluttertoast.showToast(msg: "Mode Changed Successfully");
      } else if (state.returnResp.data['type'] == "a1auDly") {
        setState(() {
          widget.deviceData!.appliances![0].a1![0].mode!.autoDelay =
              state.returnResp.data['id'];
        });
        widget.updateModeVal("a1auDly", state.returnResp.data['id']);
        Fluttertoast.showToast(msg: "Auto Mode delay updated successfully");
      } else if (state.returnResp.data['type'] == "a1cyc") {
        setState(() {
          widget.deviceData!.appliances![0].a1![0].mode!.cyclic =
              state.returnResp.data['id'];
        });
        widget.updateModeVal("a1cyc", state.returnResp.data['id']);
        Fluttertoast.showToast(msg: "Cyclic Timer updated successfully");
      } else if (state.returnResp.data['type'] == "a2cTmr") {
        setState(() {
          widget.deviceData!.appliances![0].a2![0].mode!.countdown =
              state.returnResp.data['id'];
        });
        widget.updateModeVal("a2cTmr", state.returnResp.data['id']);
        Fluttertoast.showToast(msg: "Count Down updated successfully");
      }
    }

    if (state is GetScheduleLoadingState) {}
    if (state is GetScheduleErrorState) {}
    if (state is GetScheduleLoadedState) {
      scheduler = state.resp;

      schedulerMap = scheduler!.toJson().map(
        (key, value) => MapEntry(key, value ?? ''),
      );

      setState(() {
        validSchedulerMap = Map.fromEntries(
          schedulerMap!.entries.where((entry) => isValidSchedule(entry.value)),
        );
      });
    }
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

  Map<String, bool> toggleStates = {
    'Normal': false,
    'Auto On': false,
    'Cyclic Timer': false,
    'Count Down': false,
    'Schedule': false,
  };

  Map<String, bool> toggleStates1 = {
    'Normal': false,
    'Count Down': false,
    //'Schedule': false,
  };

  final List<Map<String, dynamic>> options = [
    {'label': 'Normal', 'id': '0', 'icon': Icons.indeterminate_check_box_sharp},
    {'label': 'Auto On', 'id': '1', 'icon': Icons.auto_mode},
    {'label': 'Cyclic Timer', 'id': '3', 'icon': Icons.loop},
    {'label': 'Count Down', 'id': '2', 'icon': Icons.timer},
    {'label': 'Schedule', 'id': '4', 'icon': Icons.calendar_today},
  ];

  final List<Map<String, dynamic>> options1 = [
    {'label': 'Normal', 'id': '0', 'icon': Icons.indeterminate_check_box_sharp},
    {'label': 'Count Down', 'id': '2', 'icon': Icons.timer},
   // {'label': 'Schedule', 'id': '4', 'icon': Icons.calendar_today},
  ];

  updateAutoMode(min, sec) {
    RawDynamic request = RawDynamic(data: {"a1auDly": "z$min$sec"});

    RawDynamic returnRequest = RawDynamic(
      data: {'type': "a1auDly", 'id': "z$min$sec"},
    );

    BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
      UpdateSharedScopeEvent(request, widget.deviceData!.id!, returnRequest),
    );
  }

  updateCyclicMode(onHrs, onMin, offHrs, offMin) {
    RawDynamic request = RawDynamic(
      data: {"a1cyc": "z$onHrs$onMin$offHrs$offMin"},
    );

    RawDynamic returnRequest = RawDynamic(
      data: {'type': "a1cyc", 'id': "z$onHrs$onMin$offHrs$offMin"},
    );

    BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
      UpdateSharedScopeEvent(request, widget.deviceData!.id!, returnRequest),
    );
  }

  updateCountDownMode(hrs, min) {
    RawDynamic request = RawDynamic(data: {"a2cTmr": "z$hrs$min"});

    RawDynamic returnRequest = RawDynamic(
      data: {'type': "a2cTmr", 'id': "z$hrs$min"},
    );

    BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
      UpdateSharedScopeEvent(request, widget.deviceData!.id!, returnRequest),
    );
  }

  Widget buildMode(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16),
        child: Column(
          children: [
            Column(
              children: [
                Center(
                  child: Text(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    widget.deviceData != null &&
                            widget.deviceData!.appliances![0].a1![0].name !=
                                null
                        ? widget.deviceData!.appliances![0].a1![0].name!
                            .capitalize()
                        : "-",
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 10),

                GridView.count(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1 / 1.2,
                  children:
                      options.map((option) {
                        final label = option['label'];
                        final icon = option['icon'] as IconData;
                        final id = option['id'];

                        String? operationId =
                            widget
                                .deviceData!
                                .appliances![0]
                                .a1![0]
                                .mode!
                                .opearation;

                        final defaultLabel =
                            operationId == "0"
                                ? "Normal"
                                : operationId == "1"
                                ? "Auto On"
                                : operationId == "3"
                                ? "Cyclic Timer"
                                : operationId == "2"
                                ? "Count Down"
                                : operationId == "4"
                                ? "Schedule"
                                : "";

                        toggleStates.updateAll((key, _) => key == defaultLabel);
                        return GestureDetector(
                          onTap: () {
                            if (toggleStates[label] != true) {
                              _showChangeModeDialog(
                                context,
                                "a1ops",
                                id,
                                label,
                              );
                            } else if (label == "Normal") {
                            } else if (label == "Auto On") {
                              String timePart = widget
                                  .deviceData!
                                  .appliances![0]
                                  .a1![0]
                                  .mode!
                                  .autoDelay!
                                  .substring(1); // "0005"

                              // Parse minutes and seconds
                              int minutes = int.parse(
                                timePart.substring(0, 2),
                              ); // "00" → 0
                              int seconds = int.parse(
                                timePart.substring(2, 4),
                              ); // "05" → 5

                              buildAutoModePopup(
                                context,
                                updateAutoMode,
                                minutes,
                                seconds,
                              );
                            } else if (label == "Cyclic Timer") {
                              String timePart = widget
                                  .deviceData!
                                  .appliances![0]
                                  .a1![0]
                                  .mode!
                                  .cyclic!
                                  .substring(1); // Remove 'z'

                              int onHr = int.parse(
                                timePart.substring(0, 2),
                              ); // "00" → 0
                              int onMin = int.parse(
                                timePart.substring(2, 4),
                              ); // "00" → 0
                              int offHr = int.parse(
                                timePart.substring(4, 6),
                              ); // "00" → 0
                              int offMin = int.parse(
                                timePart.substring(6, 8),
                              ); // "00" → 0

                              buildCyclicPopup(
                                context,
                                updateCyclicMode,
                                onHr,
                                onMin,
                                offHr,
                                offMin,
                              );
                            } else if (label == "Count Down") {
                              String timePart = widget
                                  .deviceData!
                                  .appliances![0]
                                  .a1![0]
                                  .mode!
                                  .countdown!
                                  .substring(1); // "0005"

                              // Parse minutes and seconds
                              int hrs = int.parse(
                                timePart.substring(0, 2),
                              ); // "00" → 0
                              int min = int.parse(
                                timePart.substring(2, 4),
                              ); // "05" → 5

                              buildCountDownPopup(
                                context,
                                updateCountDownMode,
                                hrs,
                                min,
                              );
                            } else if (label == "Schedule") {
                              GoRouter.of(context)
                                  .pushNamed(
                                    RoutePath.scheduleListScreen,
                                    extra: widget.deviceData,
                                  )
                                  .then(
                                    (value) =>
                                        value != null ? _pageReload() : null,
                                  );
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  toggleStates[label]!
                                      ? Colors.green
                                      : isDark
                                      ? CustomColors.darkPrimaryColor
                                      : Colors.grey.shade100,

                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    isDark
                                        ? CustomColors.darkPrimaryColor
                                        : Colors.grey.shade100,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color:
                                      isDark
                                          ? CustomColors.darkPrimaryColor
                                          : Colors.grey.shade100,
                                  blurRadius: 1,
                                ),
                              ],
                            ),

                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon,
                                    size: 32,
                                    color:
                                        toggleStates[label]!
                                            ? Colors.white
                                            : isDark
                                            ? Colors.white
                                            : CustomColors.primaryColor,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          toggleStates[label]!
                                              ? Colors.white
                                              : isDark
                                              ? Colors.white
                                              : CustomColors.primaryColor,
                                    ),
                                  ),
                                  Radio<bool>(
                                    value: true,
                                    groupValue: toggleStates[label],
                                    activeColor: CustomColors.powerON,
                                    onChanged:
                                        toggleStates[label]!
                                            ? null
                                            : (value) {
                                              if (toggleStates[label] != true) {
                                                _showChangeModeDialog(
                                                  context,
                                                  "a1ops",
                                                  id,
                                                  label,
                                                );
                                              } else if (label == "Normal") {
                                              } else if (label == "Auto On") {
                                              } else if (label ==
                                                  "Cyclic Timer") {
                                              } else if (label == "Schedule") {
                                                GoRouter.of(context)
                                                    .pushNamed(
                                                      RoutePath
                                                          .scheduleListScreen,
                                                      extra: widget.deviceData,
                                                    )
                                                    .then(
                                                      (value) =>
                                                          value != null
                                                              ? _pageReload()
                                                              : null,
                                                    );
                                              }
                                            },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ],
            ),

            SizedBox(height: 10),

            Column(
              children: [
                Center(
                  child: Text(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    widget.deviceData != null &&
                            widget.deviceData!.appliances![0].a2![0].name !=
                                null
                        ? widget.deviceData!.appliances![0].a2![0].name!
                            .capitalize()
                        : "-",
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                SizedBox(height: 10),

                GridView.count(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1 / 1.2,
                  children:
                      options1.map((option) {
                        final label = option['label'];
                        final icon = option['icon'] as IconData;
                        final id = option['id'];

                        String? operationId =
                            widget
                                .deviceData!
                                .appliances![0]
                                .a2![0]
                                .mode!
                                .opearation;

                        final defaultLabel =
                            operationId == "0"
                                ? "Normal"
                                : operationId == "2"
                                ? "Count Down"
                                : operationId == "4"
                                ? "Schedule"
                                : "";

                        toggleStates1.updateAll(
                          (key, _) => key == defaultLabel,
                        );

                        return GestureDetector(
                          onTap: () {
                            if (toggleStates1[label] != true) {
                              _showChangeModeDialog(
                                context,
                                "a2ops",
                                id,
                                label,
                              );
                            } else if (label == "Normal") {
                            } else if (label == "Count Down") {
                              String timePart = widget
                                  .deviceData!
                                  .appliances![0]
                                  .a2![0]
                                  .mode!
                                  .countdown!
                                  .substring(1); // "0005"

                              // Parse minutes and seconds
                              int hrs = int.parse(
                                timePart.substring(0, 2),
                              ); // "00" → 0
                              int min = int.parse(
                                timePart.substring(2, 4),
                              ); // "05" → 5

                              buildCountDownPopup(
                                context,
                                updateCountDownMode,
                                hrs,
                                min,
                              );
                            } else if (label == "Schedule") {
                              GoRouter.of(context)
                                  .pushNamed(
                                    RoutePath.scheduleListScreen,
                                    extra: widget.deviceData,
                                  )
                                  .then(
                                    (value) =>
                                        value != null ? _pageReload() : null,
                                  );
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  toggleStates1[label]!
                                      ? Colors.green
                                      : isDark
                                      ? CustomColors.darkPrimaryColor
                                      : Colors.grey.shade100,

                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    isDark
                                        ? CustomColors.darkPrimaryColor
                                        : Colors.grey.shade100,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color:
                                      isDark
                                          ? CustomColors.darkPrimaryColor
                                          : Colors.grey.shade100,
                                  blurRadius: 1,
                                ),
                              ],
                            ),

                            child: Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon,
                                    size: 32,
                                    color:
                                        toggleStates1[label]!
                                            ? Colors.white
                                            : isDark
                                            ? Colors.white
                                            : CustomColors.primaryColor,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          toggleStates1[label]!
                                              ? Colors.white
                                              : isDark
                                              ? Colors.white
                                              : CustomColors.primaryColor,
                                    ),
                                  ),
                                  Radio<bool>(
                                    value: true,
                                    groupValue: toggleStates1[label],
                                    activeColor: CustomColors.powerON,
                                    onChanged:
                                        toggleStates1[label]!
                                            ? null
                                            : (value) {
                                              if (toggleStates1[label] !=
                                                  true) {
                                                _showChangeModeDialog(
                                                  context,
                                                  "a2ops",
                                                  id,
                                                  label,
                                                );
                                              } else if (label == "Normal") {
                                              } else if (label ==
                                                  "Count Down") {
                                              } else if (label == "Schedule") {
                                                GoRouter.of(context)
                                                    .pushNamed(
                                                      RoutePath
                                                          .scheduleListScreen,
                                                      extra: widget.deviceData,
                                                    )
                                                    .then(
                                                      (value) =>
                                                          value != null
                                                              ? _pageReload()
                                                              : null,
                                                    );
                                              }
                                            },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ],
            ),

            SizedBox(height: 20),

            if (validSchedulerMap!.isNotEmpty &&
                (widget.deviceData!.appliances![0].a1![0].mode!.opearation ==
                        "4" ||
                    widget.deviceData!.appliances![0].a2![0].mode!.opearation ==
                        "4"))
              Column(
                children: [
                  Center(
                    child: Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      "Schedules",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  CompactScheduleTable(
                    schedulerMap: validSchedulerMap!,
                    deviceData: widget.deviceData!,
                  ),
                ],
              ),


            if (validSchedulerMap!.isNotEmpty &&
                (widget.deviceData!.appliances![0].a1![0].mode!.opearation ==
                    "1" ||
                    widget.deviceData!.appliances![0].a2![0].mode!.opearation ==
                        "1"))
              Column(
                children: [
                  Center(
                    child: Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      "Auto On",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  CompactAutoOnTable(
                    deviceData: widget.deviceData!,
                  ),
                ],
              ),


            if (validSchedulerMap!.isNotEmpty &&
                (widget.deviceData!.appliances![0].a1![0].mode!.opearation ==
                    "3" ||
                    widget.deviceData!.appliances![0].a2![0].mode!.opearation ==
                        "3"))
              Column(
                children: [
                  Center(
                    child: Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      "Cyclic Timer",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  CompactCyclicTimerTable(
                    deviceData: widget.deviceData!,
                  ),
                ],
              ),


            if (validSchedulerMap!.isNotEmpty &&
                (widget.deviceData!.appliances![0].a1![0].mode!.opearation ==
                    "2" ||
                    widget.deviceData!.appliances![0].a2![0].mode!.opearation ==
                        "2"))
              Column(
                children: [
                  Center(
                    child: Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      "Count Down",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  CompactCountDownTable(
                    deviceData: widget.deviceData!,
                  ),
                ],
              ),


            // SingleChildScrollView(
            //   scrollDirection: Axis.horizontal,
            //   child: DataTable(
            //     columns: const [
            //       DataColumn(label: Text("ID")),
            //       DataColumn(label: Text("Enabled")),
            //       DataColumn(label: Text("Motor")),
            //       DataColumn(label: Text("ON Time")),
            //       DataColumn(label: Text("OFF Time")),
            //       DataColumn(label: Text("S")),
            //       DataColumn(label: Text("M")),
            //       DataColumn(label: Text("T")),
            //       DataColumn(label: Text("W")),
            //       DataColumn(label: Text("T")),
            //       DataColumn(label: Text("F")),
            //       DataColumn(label: Text("S")),
            //     ],
            //     rows: schedulerMap!.entries.map((entry) {
            //       final decoded = decodeSchedule(entry.value);
            //       return DataRow(cells: [
            //         DataCell(Text(entry.key)),
            //         DataCell(Text(decoded['enabled'])),
            //         DataCell(Text(decoded['motor'])),
            //         DataCell(Text(decoded['onTime'])),
            //         DataCell(Text(decoded['offTime'])),
            //         ...decoded['days'].map<DataCell>((d) => DataCell(Text(d))),
            //       ]);
            //     }).toList(),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // String to12HourFormat(String hourStr, String minStr) {
  //   int hour = int.tryParse(hourStr) ?? 0;
  //   int min = int.tryParse(minStr) ?? 0;
  //   final isPM = hour >= 12;
  //   final formattedHour = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour;
  //   final suffix = isPM ? 'PM' : 'AM';
  //   return '${formattedHour.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')} $suffix';
  // }
  //
  // Map<String, dynamic> decodeSchedule(String value) {
  //   return {
  //     'enabled': value.length > 1 && value[1] == '1' ? 'Yes' : 'No',
  //     'motor': value.length > 2 && value[2] == '1' ? 'A1' : 'A2',
  //     'onTime': value.length >= 7 ? to12HourFormat(value.substring(3, 5), value.substring(5, 7)) : '--:--',
  //     'offTime': value.length >= 11 ? to12HourFormat(value.substring(7, 9), value.substring(9, 11)) : '--:--',
  //     'days': value.length >= 18 ? value.substring(11, 18).split('') : ['0','0','0','0','0','0','0'],
  //   };
  // }

  _pageReload() {
    log("reload");
    RawDynamic request = RawDynamic(data: {'id': widget.deviceData!.id});
    BlocProvider.of<DeviceBloc>(
      deviceBlocContext!,
    ).add(GetScheduleEvent(request));
  }

  void _showChangeModeDialog(BuildContext context, type, id, label) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Container(
            child: buildDialog(
              context,
              icon: Icons.power_settings_new,
              iconColor: Colors.green,
              title: 'Change Mode?',
              message: 'Are you sure you want to change the mode?',
              confirmText: 'Confirm',
              cancelText: 'Cancel',
              onConfirm: () async {
                Navigator.of(context).pop();
                RawDynamic request = RawDynamic(data: {type: id});

                RawDynamic returnRequest = RawDynamic(
                  data: {'type': type, 'id': id, 'label': label},
                );

                BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
                  UpdateSharedScopeEvent(
                    request,
                    widget.deviceData!.id!,
                    returnRequest,
                  ),
                );
              },
              onCancel: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Mode remains same'),
                    duration: Duration(milliseconds: 750),
                  ),
                );
              },
            ),
          ),
    );
  }

  AlertDialog buildDialog(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String confirmText,
    required String cancelText,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: EdgeInsets.only(top: 12, left: 12, right: 12),
      contentPadding: EdgeInsets.only(left: 12, right: 12),
      actionsPadding: EdgeInsets.only(right: 12, left: 12, bottom: 12),
      backgroundColor: Colors.white,
      title: Container(
        padding: EdgeInsets.only(top: 15, bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Colors.white,
        ),
        child: Column(
          children: [
            // Icon(icon, color: iconColor, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      content: Container(
        padding: EdgeInsets.only(top: 10, bottom: 10, left: 12, right: 12),
        decoration: BoxDecoration(color: Colors.white),
        child: Text(message, textAlign: TextAlign.center),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        Container(
          padding: EdgeInsets.only(top: 10, bottom: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: iconColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onConfirm,
                child: Text(confirmText),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onCancel,
                child: Text(cancelText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// class CompactScheduleTable extends StatelessWidget {
//   final Map<String, String> schedulerMap;
//   DeviceHGWC3P2MV1 deviceData;
//
//   CompactScheduleTable({required this.schedulerMap, required this.deviceData});
//
//   String to12HourFormat(String hh, String mm) {
//     int hour = int.tryParse(hh) ?? 0;
//     int min = int.tryParse(mm) ?? 0;
//     final isPM = hour >= 12;
//     final formattedHour =
//         hour == 0
//             ? 12
//             : hour > 12
//             ? hour - 12
//             : hour;
//     final suffix = isPM ? 'PM' : 'AM';
//     return '${formattedHour.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')} $suffix';
//   }
//
//   Map<String, dynamic> decodeSchedule(String value) {
//     final isEnabled = value.length > 1 && value[1] == '1';
//     final isMotorA1 = value.length > 2 && value[2] == '1';
//     final onHour = value.length >= 5 ? value.substring(3, 5) : '00';
//     final onMin = value.length >= 7 ? value.substring(5, 7) : '00';
//     final offHour = value.length >= 9 ? value.substring(7, 9) : '00';
//     final offMin = value.length >= 11 ? value.substring(9, 11) : '00';
//     final days =
//         value.length >= 18
//             ? value.substring(11, 18).split('')
//             : ['0', '0', '0', '0', '0', '0', '0'];
//
//     return {
//       'enabled': isEnabled,
//       'motor':
//           isMotorA1
//               ? deviceData.appliances![0].a1![0].name
//               : deviceData.appliances![0].a2![0].name,
//       'onTime': to12HourFormat(onHour, onMin),
//       'offTime': to12HourFormat(offHour, offMin),
//       'days': days,
//     };
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       itemCount: schedulerMap.length,
//       itemBuilder: (context, index) {
//         final entry = schedulerMap.entries.elementAt(index);
//         final decoded = decodeSchedule(entry.value);
//
//         return Card(
//           margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '${entry.key.toUpperCase()} - ${decoded['enabled'] ? "Enabled" : "Disabled"}',
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                 ),
//                 SizedBox(height: 4),
//                 Row(
//                   children: [
//                     Text("${decoded['motor']}"),
//                     Spacer(),
//                     Text("ON: ${decoded['onTime']}"),
//                     SizedBox(width: 16),
//                     Text("OFF: ${decoded['offTime']}"),
//                   ],
//                 ),
//                 SizedBox(height: 8),
//                 Wrap(
//                   spacing: 8,
//                   children:
//                       ['S', 'M', 'T', 'W', 'T', 'F', 'S'].asMap().entries.map((
//                         e,
//                       ) {
//                         final isOn = decoded['days'][e.key] == '1';
//                         return Chip(
//                           label: Text(e.value),
//                           backgroundColor:
//                               isOn
//                                   ? Colors.green.shade200
//                                   : Colors.grey.shade300,
//                           labelStyle: TextStyle(
//                             color: isOn ? Colors.black : Colors.grey.shade700,
//                           ),
//                           visualDensity: VisualDensity.compact,
//                           materialTapTargetSize:
//                               MaterialTapTargetSize.shrinkWrap,
//                           padding: EdgeInsets.zero,
//                         );
//                       }).toList(),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


class ScheduleTable {
  final String id;
  final String motor;
  final TimeOfDay onTime;
  final TimeOfDay offTime;
  final List<String> days;

  ScheduleTable({
    required this.id,
    required this.motor,
    required this.onTime,
    required this.offTime,
    required this.days,
  });
}


class CompactScheduleTable extends StatelessWidget {
  final Map<String, String> schedulerMap;
  DeviceHGWC3P2MV1 deviceData;

  CompactScheduleTable({required this.schedulerMap, required this.deviceData});


  // final Map<String, String> scheduleStrings = {
  //   "S1": "z1a10700090011001",
  //   "S2": "z1a10730100011001",
  //   "S3": "z1a20730100010001",
  //   "S4": "z1a108001000011000",
  //   "S5": "z1a108301030010000",
  // };

  final List<String> weekDays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  final Map<String, Color> dayColors = {
    'Monday': Colors.blue.shade100,
    'Tuesday': Colors.red.shade100,
    'Wednesday': Colors.green.shade100,
    'Thursday': Colors.yellow.shade100,
    'Friday': Colors.blue.shade200,
    'Saturday': Colors.purple.shade100,
    'Sunday': Colors.orange.shade100,
  };

  // Decode schedule string
  ScheduleTable decodeSchedule(String id, String schedule) {
    String motor = schedule[2] == '1' ? '${deviceData.appliances![0].a1![0].name!}' : '${deviceData.appliances![0].a2![0].name!}';
    int onHour = int.parse(schedule.substring(3, 5));
    int onMin = int.parse(schedule.substring(5, 7));
    int offHour = int.parse(schedule.substring(7, 9));
    int offMin = int.parse(schedule.substring(9, 11));
    String daysBits = schedule.substring(11, 18);

    List<String> selectedDays = [];
    for (int i = 0; i < 7; i++) {
      if (daysBits[i] == '1') {
        selectedDays.add(weekDays[i]);
      }
    }

    return ScheduleTable(
      id: id,
      motor: motor,
      onTime: TimeOfDay(hour: onHour, minute: onMin),
      offTime: TimeOfDay(hour: offHour, minute: offMin),
      days: selectedDays,
    );
  }

  String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }

  Map<String, List<ScheduleTable>> groupSchedulesByDay(Map<String, String> schedules) {
    Map<String, List<ScheduleTable>> daySchedules = {};

    schedules.forEach((id, scheduleString) {
      final schedule = decodeSchedule(id, scheduleString);

      for (var day in schedule.days) {
        if (!daySchedules.containsKey(day)) {
          daySchedules[day] = [];
        }
        daySchedules[day]!.add(schedule);
      }
    });

    return daySchedules;
  }


  @override
  Widget build(BuildContext context) {


    final groupedSchedules = groupSchedulesByDay(schedulerMap);
    bool isFirstTile = true;
    return Column(
      children: weekDays.map((day) {
        final schedules = groupedSchedules[day] ?? [];

        if (schedules.isEmpty) return SizedBox.shrink();

        final showHeader = isFirstTile; // Show header only for first tile
        isFirstTile = false; // After first tile, set to false

        return Card(
          color: Colors.white,
          elevation: 4, // This adds the shadow
          shadowColor: Colors.grey.shade400, // Shadow color
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(
            color: Colors.grey.shade400, // Change color as needed
            width: 1, // Adjust border thickness
          ),),
          margin: EdgeInsets.symmetric(vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text(day, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black45))),
                SizedBox(height: 12),

                // Header Row
                if (showHeader)
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      // color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Center(child: Text('Scl', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                        Expanded(child: Center(child: Text('On', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                        Expanded(child: Center(child: Text('Off', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                        Expanded(child: Center(child: Text('Appliance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                      ],
                    ),
                  ),
                // SizedBox(height: 8),

                // Schedule Rows
                Column(
                  children: schedules.asMap().entries.map((entry) {
                    int index = entry.key + 1;
                    final schedule = entry.value;

                    return Container(
                      margin: EdgeInsets.symmetric(vertical: 6),
                      padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
                      decoration: BoxDecoration(
                        color: dayColors[day],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Center(child: Text('S$index', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                          Expanded(child: Center(child: Text(formatTime(schedule.onTime),style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text(formatTime(schedule.offTime),style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text(schedule.motor,style: TextStyle(color: Colors.black)))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );

  }
}



class CompactAutoOnTable extends StatelessWidget {

  DeviceHGWC3P2MV1 deviceData;

  CompactAutoOnTable({ required this.deviceData});





  String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }


  @override
  Widget build(BuildContext context) {

    String timePart = deviceData!
        .appliances![0]
        .a1![0]
        .mode!
        .autoDelay!
        .substring(1); // "0005"

    // Parse minutes and seconds
    int minutes = int.parse(
      timePart.substring(0, 2),
    ); // "00" → 0
    int seconds = int.parse(
      timePart.substring(2, 4),
    ); // "05" → 5



    return Column(
     children: [
       Card(
         color: Colors.white,
         elevation: 4, // This adds the shadow
         shadowColor: Colors.grey.shade400, // Shadow color
         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(
           color: Colors.grey.shade400, // Change color as needed
           width: 1, // Adjust border thickness
         ),),
         margin: EdgeInsets.symmetric(vertical: 8),
         child: Padding(
           padding: const EdgeInsets.all(12.0),
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Center(child: Text("On Delay", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black45))),
               SizedBox(height: 12),

               // Header Ro
               Container(
                 padding: EdgeInsets.symmetric(vertical: 8),
                 decoration: BoxDecoration(
                   // color: Colors.grey[300],
                   borderRadius: BorderRadius.circular(8),
                 ),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Expanded(child: Center(child: Text('Delay Time', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                     Expanded(child: Center(child: Text('Appliance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                   ],
                 ),
               ),
               // SizedBox(height: 8),

               // Schedule Rows
               Column(
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
                    decoration: BoxDecoration(
                      color: Colors.yellow[400],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Center(child: Text("$minutes Min $seconds Sec" ,style: TextStyle(color: Colors.black)))),
                        Expanded(child: Center(child: Text("Motor 1",style: TextStyle(color: Colors.black)))),
                      ],
                    ),
                  )
                ],
               ),
             ],
           ),
         ),
       )
     ],
    );

  }
}

class CompactCyclicTimerTable extends StatelessWidget {

  DeviceHGWC3P2MV1 deviceData;

  CompactCyclicTimerTable({ required this.deviceData});

  String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }


  @override
  Widget build(BuildContext context) {

    String timePart = deviceData!
        .appliances![0]
        .a1![0]
        .mode!
        .cyclic!
        .substring(1); // Remove 'z'

    int onHr = int.parse(
      timePart.substring(0, 2),
    ); // "00" → 0
    int onMin = int.parse(
      timePart.substring(2, 4),
    ); // "00" → 0
    int offHr = int.parse(
      timePart.substring(4, 6),
    ); // "00" → 0
    int offMin = int.parse(
      timePart.substring(6, 8),
    ); // "00" → 0



    return Column(
      children: [
        Card(
          color: Colors.white,
          elevation: 4, // This adds the shadow
          shadowColor: Colors.grey.shade400, // Shadow color
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(
            color: Colors.grey.shade400, // Change color as needed
            width: 1, // Adjust border thickness
          ),),
          margin: EdgeInsets.symmetric(vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text("Cyclic Duration", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black45))),
                SizedBox(height: 12),

                // Header Ro
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    // color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Center(child: Text('On Duration', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                      Expanded(child: Center(child: Text('Off Duration', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                      Expanded(child: Center(child: Text('Appliance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                    ],
                  ),
                ),
                // SizedBox(height: 8),

                // Schedule Rows
                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 6),
                      padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
                      decoration: BoxDecoration(
                        color: Colors.yellow[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Center(child: Text("$onHr Hr $onMin Min" ,style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text("$offHr Hr $offMin Min" ,style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text("Motor 1",style: TextStyle(color: Colors.black)))),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        )
      ],
    );

  }
}

class CompactCountDownTable extends StatelessWidget {

  DeviceHGWC3P2MV1 deviceData;

  CompactCountDownTable({ required this.deviceData});

  String formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }


  @override
  Widget build(BuildContext context) {



    String timePart = deviceData!
        .appliances![0]
        .a1![0]
        .mode!
        .countdown != null ?  deviceData!
        .appliances![0]
        .a1![0]
        .mode!
        .countdown!
        .substring(1) : "0000" ;// "0005"

    // Parse minutes and seconds
    int hrs = int.parse(
      timePart.substring(0, 2),
    ); // "00" → 0
    int min = int.parse(
      timePart.substring(2, 4),
    ); // "05" → 5


    String timePart2 = deviceData!
        .appliances![0]
        .a2![0]
        .mode!
        .countdown!
        .substring(1); // "0005"

    // Parse minutes and seconds
    int hrs2 = int.parse(
      timePart2.substring(0, 2),
    ); // "00" → 0
    int min2 = int.parse(
      timePart2.substring(2, 4),
    ); // "05"



    return Column(
      children: [
        Card(
          color: Colors.white,
          elevation: 4, // This adds the shadow
          shadowColor: Colors.grey.shade400, // Shadow color
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(
            color: Colors.grey.shade400, // Change color as needed
            width: 1, // Adjust border thickness
          ),),
          margin: EdgeInsets.symmetric(vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text("On Duration", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black45))),
                SizedBox(height: 12),

                // Header Ro
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    // color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Center(child: Text('On Duration', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                      Expanded(child: Center(child: Text('Appliance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                    ],
                  ),
                ),
                // SizedBox(height: 8),

                // Schedule Rows
                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 6),
                      padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
                      decoration: BoxDecoration(
                        color: Colors.yellow[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Center(child: Text("$hrs Hr $min Min" ,style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text("Motor 1",style: TextStyle(color: Colors.black)))),
                        ],
                      ),
                    )
                  ],
                ),

                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 6),
                      padding: EdgeInsets.fromLTRB(2, 6, 2, 6),
                      decoration: BoxDecoration(
                        color: Colors.yellow[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Center(child: Text("$hrs2 Hr $min2 Min" ,style: TextStyle(color: Colors.black)))),
                          Expanded(child: Center(child: Text("Motor 2",style: TextStyle(color: Colors.black)))),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        )
      ],
    );

  }
}


//Device Scheduling events tab
class DeviceScheduleTab extends StatefulWidget {
  const DeviceScheduleTab({super.key});

  @override
  State<DeviceScheduleTab> createState() => _DeviceScheduleTabState();
}

class _DeviceScheduleTabState extends State<DeviceScheduleTab> {
  int selectedAMPM = 2;
  int selectedMin = 45;
  int selectedHours = 5;
  List daysName = ["S", "M", "T", "W", "T", "F", "S"];
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return Container(child: pickTime());
  }

  Widget pickTime() {
    return Column(
      children: [
        Container(
          height: 150,
          margin: EdgeInsets.only(left: 16, right: 16, top: 16),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 12),
                height: 120,
                width: 80,
                child: hours(),
              ),
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 0),
                height: 60,
                width: 5,
                child: Text(
                  ":",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 12),
                height: 120,
                width: 80,
                child: minutes(),
              ),
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 12),
                height: 120,
                width: 80,
                child: dayOrNight(),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        selectedDevices(),
      ],
    );
  }

  Widget hours() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 1.25,
      useMagnifier: true,
      controller: FixedExtentScrollController(initialItem: 5),
      onSelectedItemChanged: (value) {
        setState(() {
          selectedHours = value;
        });
      },
      magnification: 1.5,
      physics: FixedExtentScrollPhysics(),
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 12,

        builder:
            (context, index) => Column(
              children: [
                Text(
                  "${index + 1}",
                  style: TextStyle(
                    fontSize: selectedHours == index ? 25 : 22,
                    fontWeight: FontWeight.w500,
                    color:
                        selectedHours == index ? Colors.white : Colors.white12,
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget minutes() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 1.25,
      useMagnifier: true,
      magnification: 1.5,
      controller: FixedExtentScrollController(initialItem: 45),
      onSelectedItemChanged: (value) {
        setState(() {
          selectedMin = value;
        });
      },
      physics: FixedExtentScrollPhysics(),

      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 60,
        builder:
            (context, index) => Column(
              children: [
                Text(
                  index < 10 ? "0$index" : "$index",
                  style: TextStyle(
                    fontSize: selectedMin == index ? 25 : 22,
                    fontWeight: FontWeight.w500,
                    color: selectedMin == index ? Colors.white : Colors.white12,
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget dayOrNight() {
    return ListWheelScrollView.useDelegate(
      itemExtent: 45,
      perspective: 0.005,
      diameterRatio: 1.25,
      useMagnifier: true,
      controller: FixedExtentScrollController(initialItem: 02),
      magnification: 1.5,
      onSelectedItemChanged: (value) {
        setState(() {
          selectedAMPM = value;
        });
      },
      physics: FixedExtentScrollPhysics(),

      childDelegate: ListWheelChildBuilderDelegate(
        childCount: 2,
        builder:
            (context, index) => Column(
              children: [
                Text(
                  index == 0 ? "Am" : "Pm",
                  style: TextStyle(
                    fontSize: selectedAMPM == index ? 25 : 22,
                    fontWeight: FontWeight.w500,
                    color:
                        selectedAMPM == index ? Colors.white : Colors.white12,
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Widget selectedDevices() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.25,
      padding: EdgeInsets.all(10),
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 1, color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            "Select days to use smart mode",
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: isDark ? Colors.white : Colors.grey.shade500,
            ),
          ),
          SizedBox(height: 15),
          selectDays(),
          SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Row(
                children: [
                  Text(
                    "Motor 1",
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(
                      top: 3,
                      bottom: 3,
                      left: 8,
                      right: 8,
                    ),
                    margin: EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: Colors.green.shade50,
                    ),
                    child: Text(
                      "Running",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                        color: isDark ? Colors.white : Colors.green.shade800,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "OFF",
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                      color: Colors.red,
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_right_outlined,
                    size: 20,
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget selectDays() {
    return Wrap(
      runSpacing: 10,
      spacing: 15,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: weekDays(),
    );
  }

  List<Widget> weekDays() {
    List<Widget> days = [
      for (int i = 0; i < 7; i++)
        Container(
          height: 33,
          width: 33,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade200, width: 0.5),
          ),
          child: Text(
            daysName[i],
            style: TextStyle(
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w500,
              fontSize: 18,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
    ];
    return days;
  }
}

//Device Settings tab
class DeviceSettingTab extends StatefulWidget {
  final DeviceHGWC3P2MV1 details;
  final Function updateDeviceName;

  const DeviceSettingTab({
    super.key,
    required this.details,
    required this.updateDeviceName,
  });

  @override
  State<DeviceSettingTab> createState() => _DeviceSettingTabState();
}

class _DeviceSettingTabState extends State<DeviceSettingTab> {
  DeviceHGWC3P2MV1? deviceDetails;
  bool isDark = false;
  String themeChangeModeData = "3";
  final TextEditingController deviceNameController = TextEditingController();

  final TextEditingController motor1DryRunController = TextEditingController();
  final TextEditingController motor2DryRunController = TextEditingController();
  final TextEditingController motor1OverloadController = TextEditingController();
  final TextEditingController motor2OverloadController = TextEditingController();
  final TextEditingController underVoltageController = TextEditingController();
  final TextEditingController overVoltageController = TextEditingController();

  @override
  void initState() {
    getThemeData();
    deviceDetails = widget.details;




    super.initState();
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

  String formatTimestamp(int? timestamp) {
    if (timestamp != null) {
      DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return DateFormat('dd MMM yyyy hh:mm a').format(date);
    }
    return '14 Jan 2024 12:30 PM';
  }

  String formatDuration(Duration duration) {
    int hours = duration.inHours;
    int minutes = duration.inMinutes % 60;
    int seconds = duration.inSeconds % 60;

    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(minutes);
    String twoDigitSeconds = twoDigits(seconds);

    return '$hours:$twoDigitMinutes:$twoDigitSeconds';
  }

  BuildContext? deviceBlocContext;

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return BlocConsumer<DeviceBloc, DeviceState>(
      listener: (context, state) {
        _listenDevice(context, state);
      },
      builder: (context, DeviceState state) {
        deviceBlocContext = context;
        return settingDetails();
      },
    );
  }

  _listenDevice(context, state) async {
    if (state is DeviceEditLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is DeviceEditErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is DeviceEditLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
      widget.updateDeviceName(deviceNameController.text);
      deviceDetails!.name = deviceNameController.text;
      Fluttertoast.showToast(msg: "Device Name Updated Successfully");
    }

    if (state is UpdateSharedScopeLoadingState) {
      BlocProvider.of<DeviceBloc>(context).add(ShowDeviceAuthLoaderEvent(true));
    }
    if (state is UpdateSharedScopeErrorState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));
    }
    if (state is UpdateSharedScopeLoadedState) {
      BlocProvider.of<DeviceBloc>(
        context,
      ).add(ShowDeviceAuthLoaderEvent(false));

      if (state.returnResp.data['type'] == "ProtectionVal") {
        Fluttertoast.showToast(msg: "Protection Val Updated Successfully");

        // await Future.delayed(Duration(seconds: 1), () {
        //   Navigator.pop(context, true);
        // });
      }
    }
  }

  Widget settingDetails() {
    int firstTime = 0;
    int secondTime = 0;
    try {
      firstTime = int.tryParse("${deviceDetails?.lastConnected}") ?? 0;
      secondTime = int.tryParse("${deviceDetails?.lastDisconnected}") ?? 0;
    } catch (e) {
      print("Error parsing times: $e");
    }

    var totalDuration = (secondTime - firstTime).abs();
    var duration = Duration(milliseconds: totalDuration);

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color:
                    isDark
                        ? CustomColors.darkPrimaryColor
                        : CustomColors.lightPrimaryColor,
                borderRadius: BorderRadius.all(Radius.circular(15)),
                // boxShadow: [
                //   BoxShadow(
                //     color: CustomColors.primaryColor,
                //     blurRadius: 1.9,
                //   ),
                // ]
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            deviceDetails?.wifiNetwork ?? 'Connected SSID',
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          SizedBox(height: 6),
                          // Text(
                          //   vm.device?.name?? 'Horizongrid',
                          //   textAlign: TextAlign.center,
                          //   overflow: TextOverflow.ellipsis,
                          //   maxLines: 1,
                          //   style: TextStyle(
                          //     fontFamily: AppConstants.poppinsFamily,
                          //     fontWeight: FontWeight.w700,
                          //     fontSize: 15,
                          //       color:  isDark? Colors.white : Colors.black
                          //   ),
                          // ),
                          SizedBox(height: 4),
                          Text(
                            deviceDetails?.IPaddress ?? '192.232.23.23',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Last Active',
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            formatTimestamp(deviceDetails!.lastDisconnected),
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w400,
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Last Running Duration',
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            formatDuration(duration),
                            style: TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w400,
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              SizedBox(
                                width: 150,
                                height: 140,
                                child: SleekCircularSlider(
                                  min: 0,
                                  max: 100,
                                  initialValue:
                                      double.tryParse(
                                        "${deviceDetails!.rssi}",
                                      ) ??
                                      66,
                                  appearance: CircularSliderAppearance(
                                    customColors: CustomSliderColors(
                                      dotColor: Colors.transparent,
                                      trackColor:
                                          isDark
                                              ? Colors.white
                                              : CustomColors.deviceError,
                                      hideShadow: true,
                                      progressBarColors: [
                                        isDark
                                            ? CustomColors.darkPrimaryBG
                                            : CustomColors.primaryTwo,
                                        CustomColors.primaryColor,
                                      ],
                                    ),
                                    customWidths: CustomSliderWidths(
                                      handlerSize: 13 / 5,
                                      progressBarWidth: 13,
                                      trackWidth: 7,
                                    ),
                                    infoProperties: InfoProperties(
                                      mainLabelStyle: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 30,
                                        color:
                                            isDark
                                                ? Colors.white
                                                : Colors.black,
                                        fontFamily: AppConstants.poppinsFamily,
                                      ),
                                    ),
                                  ),
                                  // onChange: (double value) {
                                  //   // callback providing a value while its being changed (with a pan gesture)
                                  // },
                                  // onChangeStart: (double startValue) {
                                  //   // callback providing a starting value (when a pan gesture starts)
                                  // },
                                  // onChangeEnd: (double endValue) {
                                  //   // ucallback providing an ending value (when a pan gesture ends)
                                  // },
                                ),
                              ),
                              Positioned(
                                left: 15,
                                bottom: 0,
                                child: Row(
                                  children: [
                                    Text(
                                      '0',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: AppConstants.poppinsFamily,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                        color:
                                            isDark
                                                ? Colors.white
                                                : Colors.black,
                                      ),
                                    ),
                                    SizedBox(width: 90),
                                    Text(
                                      '100',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: AppConstants.poppinsFamily,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                        color:
                                            isDark
                                                ? Colors.white
                                                : Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            settings(
              title: 'Current Firmware',
              subTitle: deviceDetails?.fwVersion ?? 'Io-8s-v6.3',
              btnTxt: 'Check Update',
              onTab: () {
                setState(() {
                  // vm.isAutoOn=true;
                });
              },
            ),
            const SizedBox(height: 20),
            settings(
              title: 'Hardware Name',
              subTitle: deviceDetails?.name ?? 'Assest Name',
              btnTxt: 'Rename Device',
              onTab: () {
                setState(() {
                  deviceNameController.text = deviceDetails?.name ?? "";
                  _showDeviceRenameDialog(deviceDetails?.name);
                });
              },
            ),
            const SizedBox(height: 20),
            settings(
              title: 'Warranty',
              subTitle: 'Register your product',
              btnTxt: 'Register',
              onTab: () {
                setState(() {
                  // vm.isAutoOn=true;
                });
              },
            ),

            const SizedBox(height: 20),
            settings(
              title: 'Device Logs',
              subTitle: 'View your logs',
              btnTxt: 'View Logs',
              onTab: () {
                GoRouter.of(context).pushNamed(
                    RoutePath.logsPageScreen,
                     extra: widget.details.id,
                    //extra : "534b0bc0-3c76-11f0-b3a7-cde7f4b138d8"
                );
              },
            ),

            const SizedBox(height: 20),
            settings(
              title: 'Protection Val',
              subTitle: 'Edit your protection val',
              btnTxt: 'Edit',
              onTab: () {
                motor1DryRunController.text = deviceDetails != null && deviceDetails!.appliances![0].a1![0].dryrunTh != null ? deviceDetails!.appliances![0].a1![0].dryrunTh! : "";
                motor2DryRunController.text = deviceDetails != null && deviceDetails!.appliances![0].a2![0].dryrunTh != null ? deviceDetails!.appliances![0].a2![0].dryrunTh! : "";
                motor1OverloadController.text = deviceDetails != null && deviceDetails!.appliances![0].a1![0].overloadTh != null ? deviceDetails!.appliances![0].a1![0].overloadTh! : "";
                motor2OverloadController.text = deviceDetails != null && deviceDetails!.appliances![0].a2![0].overloadTh != null ? deviceDetails!.appliances![0].a2![0].overloadTh! : "";
                underVoltageController.text = deviceDetails != null && deviceDetails!.voltage!.lvTh != null ? deviceDetails!.voltage!.lvTh! : "";
                overVoltageController.text = deviceDetails != null && deviceDetails!.voltage!.hvTh != null ? deviceDetails!.voltage!.hvTh! : "";

                _showProtectionValDialog(context);
              },
            ),

            //const SizedBox(height: 25),

            // Padding(
            //   padding: const EdgeInsets.all(8.0),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       Text(
            //         'Auto  On/Off',
            //         textAlign: TextAlign.center,
            //         style: TextStyle(
            //           fontFamily: AppConstants.poppinsFamily,
            //           fontWeight: FontWeight.w700,
            //           color: isDark ? Colors.white : CustomColors.primaryColor,
            //           fontSize: 18,
            //         ),
            //       ),
            //       Container(
            //         width: 130,
            //         height: 45,
            //         decoration: BoxDecoration(
            //           color:
            //               isDark
            //                   ? CustomColors.darkPrimaryBG
            //                   : CustomColors.containerBG,
            //           borderRadius: const BorderRadius.all(Radius.circular(50)),
            //           boxShadow: const [
            //             BoxShadow(color: Colors.grey, blurRadius: 2),
            //           ],
            //         ),
            //         child: Padding(
            //           padding: const EdgeInsets.all(5),
            //           child: Row(
            //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //             children: [
            //               1 == 1
            //                   ? InkWell(
            //                     onTap: () {
            //                       // vm.isAutoOnChange();
            //                       setState(() {});
            //                     },
            //                     child: Container(
            //                       width: 55,
            //                       height: 40,
            //                       decoration: BoxDecoration(
            //                         color: CustomColors.primaryColor,
            //                         borderRadius: BorderRadius.all(
            //                           Radius.circular(50),
            //                         ),
            //                       ),
            //                       child: const Center(
            //                         child: Text(
            //                           'off',
            //                           textAlign: TextAlign.center,
            //                           style: TextStyle(
            //                             fontFamily: AppConstants.poppinsFamily,
            //                             fontWeight: FontWeight.w600,
            //                             color: CustomColors.deviceError,
            //                             fontSize: 15,
            //                           ),
            //                         ),
            //                       ),
            //                     ),
            //                   )
            //                   : const SizedBox(width: 20),
            //               1 == 0
            //                   ? InkWell(
            //                     onTap: () {
            //                       setState(() {});
            //                     },
            //                     child: Container(
            //                       width: 55,
            //                       height: 40,
            //                       decoration: const BoxDecoration(
            //                         color: CustomColors.primaryColor,
            //                         borderRadius: BorderRadius.all(
            //                           Radius.circular(50),
            //                         ),
            //                       ),
            //                       child: const Center(
            //                         child: Text(
            //                           'on',
            //                           textAlign: TextAlign.center,
            //                           style: TextStyle(
            //                             fontFamily: AppConstants.poppinsFamily,
            //                             fontWeight: FontWeight.w600,
            //                             color: CustomColors.deviceError,
            //                             fontSize: 15,
            //                           ),
            //                         ),
            //                       ),
            //                     ),
            //                   )
            //                   : const SizedBox(width: 20),
            //             ],
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget settings({title, subTitle, onTab, btnTxt}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? CustomColors.darkPrimaryColor : Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(15)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : CustomColors.containerBG,
            blurRadius: 1,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 21,
          bottom: 21,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subTitle,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontFamily: AppConstants.poppinsFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () {
                  onTab!();
                },
                child: Container(
                  width: 130,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.transparent : Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                    border: Border.all(
                      color:
                          isDark
                              ? CustomColors.darkPrimaryBG
                              : CustomColors.primaryColor,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 5,
                      bottom: 5,
                    ),
                    child: Center(
                      child: Text(
                        btnTxt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppConstants.poppinsFamily,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeviceRenameDialog(deviceName) {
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
                    color:
                        isDark ? CustomColors.darkPrimaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 20,
                    children: [
                      Text(
                        'Rename Device',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppConstants.poppinsFamily,
                          color:
                              isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 5),

                      TextField(
                        maxLength: 30,
                        controller: deviceNameController,
                        style: TextStyle(
                          color:
                              isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                            isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Device Name',
                          labelStyle: TextStyle(
                            color:
                                isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: 'Device Name',
                          hintStyle: TextStyle(
                            color:
                                isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          focusColor:
                              isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                                  isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                                  isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                                  isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                              isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                                  isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 19.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.redAccent,
                                    width: 0.5,
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  'CANCEL',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppConstants.poppinsFamily,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CustomColors.primaryColor,
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () {
                                  if (deviceNameController.text.isEmpty) {
                                    Fluttertoast.showToast(
                                      msg: "Device Name is required",
                                    );
                                    return;
                                  }

                                  Navigator.of(context).pop();

                                  DeviceEditRequest editRequest =
                                      DeviceEditRequest(
                                        name: deviceNameController.text,
                                        prior: int.parse(
                                          widget.details.priority,
                                        ),
                                        deviceId: deviceDetails!.id,
                                      );

                                  BlocProvider.of<DeviceBloc>(
                                    deviceBlocContext!,
                                  ).add(
                                    DeviceEditEvent(
                                      editRequest,
                                      deviceDetails!.id!,
                                      0,
                                    ),
                                  );
                                },
                                child: Text(
                                  'Update',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppConstants.poppinsFamily,
                                    color: Colors.white,
                                  ),
                                ),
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

  void _showProtectionValDialog(deviceName) {
    final _formKey = GlobalKey<FormState>();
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
                color:
                isDark ? CustomColors.darkPrimaryColor : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),

              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 20,
                    children: [
                      Text(
                        'Protection Val',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppConstants.poppinsFamily,
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                      ),
                      SizedBox(height: 5),
                  
                      TextFormField(
                        maxLength: 5,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
                        ],
                        controller: motor1DryRunController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Motor 1 Dry Run',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000.0',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                  
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Value required';
                          }
                          final regex = RegExp(r'^\d{3}\.\d$');
                          if (!regex.hasMatch(value)) {
                            return 'Enter in 000.0 format';
                          }
                          return null;
                        },
                      ),
                  
                      TextFormField(
                        maxLength: 5,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
                        ],
                        controller: motor2DryRunController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Motor 2 Dry Run',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000.0',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Value required';
                          }
                          final regex = RegExp(r'^\d{3}\.\d$');
                          if (!regex.hasMatch(value)) {
                            return 'Enter in 000.0 format';
                          }
                          return null;
                        },
                      ),
                  
                      TextFormField(
                        maxLength: 5,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
                        ],
                        controller: motor1OverloadController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Motor 1 Overload',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000.0',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Value required';
                          }
                          final regex = RegExp(r'^\d{3}\.\d$');
                          if (!regex.hasMatch(value)) {
                            return 'Enter in 000.0 format';
                          }
                          return null;
                        },
                      ),
                  
                      TextFormField(
                        maxLength: 5,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
                        ],
                        controller: motor2OverloadController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Motor 2 Overload',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000.0',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                  
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Value required';
                          }
                          final regex = RegExp(r'^\d{3}\.\d$');
                          if (!regex.hasMatch(value)) {
                            return 'Enter in 000.0 format';
                          }
                          return null;
                        },
                      ),
                  
                      TextFormField(
                        maxLength: 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        controller: underVoltageController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Under Voltage',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Under Voltage is required';
                          }
                          final number = int.tryParse(value);
                          if (number == null) {
                            return 'Enter a valid number';
                          }
                          if (number < 0 || number > 999) {
                            return 'Max 3 digits allowed';
                          }
                          return null;
                        },
                      ),
                  
                      TextFormField(
                        maxLength: 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        controller: overVoltageController,
                        style: TextStyle(
                          color:
                          isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                        cursorColor:
                        isDark ? Colors.white : CustomColors.primaryColor,
                        decoration: InputDecoration(
                          labelText: 'Over Voltage',
                          labelStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 16,
                          ),
                          hintText: '000',
                          hintStyle: TextStyle(
                            color:
                            isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontSize: 10,
                          ),
                          counterText: '',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          focusColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          fillColor:
                          isDark ? Colors.white : CustomColors.primaryColor,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                              isDark
                                  ? CustomColors.darkPrimaryBG
                                  : CustomColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Over Voltage is required';
                          }
                          final number = int.tryParse(value);
                          if (number == null) {
                            return 'Enter a valid number';
                          }
                          if (number < 0 || number > 999) {
                            return 'Max 3 digits allowed';
                          }
                          return null;
                        },
                      ),
                  
                      Padding(
                        padding: const EdgeInsets.only(top: 19.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Colors.redAccent,
                                    width: 0.5,
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  'CANCEL',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppConstants.poppinsFamily,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CustomColors.primaryColor,
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    // All validations passed
                                    Navigator.of(context).pop();
                                    RawDynamic request = RawDynamic(
                                      data: {"a1dry": motor1DryRunController.text,
                                        "a2dry": motor2DryRunController.text,
                                        "a1ovl": motor1OverloadController.text,
                                        "a2ovl": motor2OverloadController.text,
                                        "hvTh": overVoltageController.text,
                                        "lvTh": underVoltageController.text,},
                                    );

                                    RawDynamic returnRequest = RawDynamic(
                                      data: {'type': "ProtectionVal", 'process': "Edit"},
                                    );

                                    BlocProvider.of<DeviceBloc>(deviceBlocContext!).add(
                                      UpdateSharedScopeEvent(request, widget.details.id!, returnRequest),
                                    );

                                  } else {
                                    // Validation failed — you can show a snackbar or toast if needed
                                  }
                                },
                                child: Text(
                                  'Update',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppConstants.poppinsFamily,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
