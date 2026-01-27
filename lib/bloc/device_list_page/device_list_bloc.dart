import 'dart:convert';
import 'dart:developer';
import 'dart:isolate';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/device/device_edit_request.dart';
import 'package:horizon_grid_app/model/device/device_list_response.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv1/model/hgfwmc3p1mv1.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p2mv1/model/hgfwmc3p2mv1.dart';
import 'package:horizon_grid_app/utils/enums.dart';
import 'package:horizon_grid_app/utils/search_dropdown.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';
import 'package:horizon_grid_app/utils/web_socket/check_connectivity.dart';
import 'package:horizon_grid_app/utils/web_socket/manage_device_status.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:rxdart/rxdart.dart';

class DeviceListBloc extends Bloc<DeviceListEvent, DeviceListState> {
  bool socketConnected = false;
  bool clearDeviceOfflineList = false;
  bool? internetConnected;

  DeviceBloc deviceBloc;

  DeviceListResponseModel? deviceList;
  List deviceOffline = [];
  List<ManageDevices> devicesStatus = [];
  Map<String, dynamic> data = {};

  final connectivity = ConnectionStatusSingleton();

  //Unused Variables...........
  // Priority DropDown
  List<DeviceEditRequest> devicePriority =
      []; // To Stored Selected Priority Device Data
  List<DropDownValueModelParent> parentDropDown =
      []; // Parent List which share data to dropdowns list when priority changes
  List<DropDownValueModel> firstDropDown = [];
  List<DropDownValueModel> secondDropDown = [];

  //.........


  Future<void> connectAndListenWebSocketFunction() async {
    if (deviceList != null &&
        deviceList!.deviceDetails != null &&
        deviceList!.deviceDetails!.isNotEmpty) {
      var socket = WebsocketPool.getInstance("deviceListPage", data);
      await socket.initialize();
      socketConnected = socket.isConnected();
      deviceBloc.add(SocketConnectionEvent(socketConnected));
      socket.websocketListSubject.debounceTime(Duration(milliseconds: 250)).distinct().listen((event) {
        //In this page websocket response filtered and receive only on and off data
        List<WebSocketResponse> socketResponse = [];
        if (socket.socketConnected) {
          WebSocketResponse response = WebSocketResponse.fromJson(
            jsonDecode(event),
          );
          socketResponse.add(response);
          handleWebSocketResponseFunction(socketResponse);
          socketConnected = true;
          if(!deviceBloc.isClosed) {
            deviceBloc.add(SocketConnectionEvent(socketConnected));
          }

        }
      });

      //Websocket error handling stream
      socket.websocketErrorSubject.debounceTime(Duration(milliseconds: 250)).distinct().listen((event) {
        showAppToast(
          msg: event.toString(),
          textColor: Colors.white,
          bgColor: Colors.red,
        );

        socketConnected = socket.socketConnected;
        deviceBloc.add(SocketConnectionEvent(socketConnected));
      });
    }
  }

  handleApiResponseTemplateFunction() {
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
              "TIME_SERIES": ["a1sta", "a1st",],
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
              "TIME_SERIES": ["j","l","o"],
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

  handleWebSocketResponseFunction(List<WebSocketResponse> response) {
    if (devicesStatus.isNotEmpty && response.isNotEmpty) {
      int i = 0;
      for (WebSocketResponse res in response) {
        if (res.update != null && res.update!.isNotEmpty) {
          if (deviceOffline.contains(res.update!.first!.entityId!.id)) {
            log("offline");
            deviceBloc.add(GetDeviceListEvent(4));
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
                log(socketElement.toJson().toString());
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

      if(!deviceBloc.isClosed) {
        deviceBloc.add(InternetConnectionEvent(true));
      }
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

  navigationHandlingFunctions(value, deviceId) {
    //reload if data changed in details page
    if (value != null && value == true) {
      deviceBloc.add(GetDeviceListEvent(6));
    }

    //Adding device as offline if device gone as offline while navigating to details page
    if (value != null && value == 1) {
      clearDeviceOfflineList = false;
      deviceOffline.add(
        devicesStatus[devicesStatus.indexWhere(
              (element) => element.id == deviceId,
            )]
            .id,
      );
      deviceBloc.add(GetDeviceListEvent(5));
    }

    //Reconnected socket if disconnected
    if (!socketConnected) {
      checkNetworkAndFetchAPIFunction();
    }
  }

  void checkNetworkAndFetchAPIFunction() async {
    try {
       connectivity.connectionStream.debounceTime(const Duration(milliseconds: 250))
          .distinct().listen((event) async {
        // BlocProvider.of<DeviceBloc>(
        //   context,
        // ).add(ShowDeviceAuthLoaderEvent(false));
        internetConnected=event ?? false;

        if (event != null) {
          if(!deviceBloc.isClosed) {
            deviceBloc.add(InternetConnectionEvent(internetConnected!));
            if(event) {
              deviceBloc.add(GetDeviceListEvent(3));
            }
          }
          //Used context stored variable in case of app goes on background
        } else {

          WebsocketPool.disposeAll();
        }
      });
    } catch (ex) {
      if (!deviceBloc.isClosed) {
        deviceBloc.add(
          InternetConnectionEvent(
            await InternetConnectionChecker.instance.hasConnection,
          ),
        );
      }
    }
  }

  bgColorBasedOnEvent(deviceDetails) {
    DeviceHGWC3P1MV2 details = DeviceHGWC3P1MV2.fromJson(deviceDetails);
    return (details.appliances?.first.a1?.isNotEmpty == true &&
        details.appliances!.first.a1!.first.aplEvent ==
            ApplianceEventA1.dryRunOff.index.toString() ||
        details.appliances!.first.a1!.first.aplEvent ==
            ApplianceEventA1.overLoadOff.index.toString()) ||
        (details.voltage != null &&
            (details.voltage!.elStat ==
                Elst.overVoltage.index.toString()) ||
            details.voltage!.elStat == Elst.underVoltage.index.toString())
        ? Colors.red.shade300
        : Colors.grey.shade100;
  }

  DeviceListBloc(this.deviceBloc) : super(DeviceListInitialState()) {}

}

abstract class DeviceListEvent extends Equatable {}

class InternetConnectCheckEvent extends DeviceListEvent{
final bool internetConnect;
  InternetConnectCheckEvent(this.internetConnect);
  @override
  // TODO: implement props
  List<Object?> get props => [internetConnect];

}


abstract class DeviceListState extends Equatable {}

class DeviceListInitialState extends DeviceListState {
  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}

