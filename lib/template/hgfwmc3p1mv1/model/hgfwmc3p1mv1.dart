import 'package:horizon_grid_app/model/device/device_list_response.dart';


class DeviceFWMC3P1MV1 {
  String? id;
  String? template;
  String? hwVersion;
  String? fwVersion;
  String? name;
  int? priority;
  String? IPaddress;
  String? mac;
  int? rssi;
  String? wifiNetwork;
  bool? status;
  int? lastActive;
  int? lastConnected;
  int? lastDisconnected;
  Voltage? voltage;
  dynamic? rtc;
  Current? current;
  List<ApplianceModel>? appliances;

  DeviceFWMC3P1MV1({
    this.id,
    this.template,
    this.hwVersion,
    this.fwVersion,
    this.name,
    this.priority,
    this.IPaddress,
    this.mac,
    this.rssi,
    this.wifiNetwork,
    this.status,
    this.lastActive,
    this.lastConnected,
    this.lastDisconnected,
    this.voltage,
    this.rtc,
    this.current,
    this.appliances,
  });

  factory DeviceFWMC3P1MV1.fromJson(Map<String, dynamic> json) {
    return DeviceFWMC3P1MV1(
      id: json['id'],
      template: json['template'],
      hwVersion: json['hwVersion'],
      fwVersion: json['fwVersion'],
      name: json['name'],
      priority: json['priority'],
      IPaddress: json['IPaddress'],
      mac: json['mac'],
      rssi: json['rssi'],
      wifiNetwork: json['wifiNetwork'],
      status: json['status'],
      lastActive: json['lastActive'],
      lastConnected: json['lastConnected'],
      lastDisconnected: json['lastDisconnected'],
      voltage: json['voltage'] != null ? Voltage.fromJson(json['voltage']) : null,
      rtc: json['rtc'],
      current: json['current'] != null ? Current.fromJson(json['current']) : null,
      appliances: json['appliances'] != null
          ? (json['appliances'] as List).map((e) => ApplianceModel.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'template': template,
    'hwVersion': hwVersion,
    'fwVersion': fwVersion,
    'name': name,
    'priority': priority,
    'IPaddress': IPaddress,
    'mac': mac,
    'rssi': rssi,
    'wifiNetwork': wifiNetwork,
    'status': status,
    'lastActive': lastActive,
    'lastConnected': lastConnected,
    'lastDisconnected': lastDisconnected,
    'voltage': voltage?.toJson(),
    'rtc': rtc,
    'current': current?.toJson(),
    'appliances': appliances?.map((e) => e.toJson()).toList(),
  };
}




class ApplianceModel {
  List<A1Model>? a1;

  ApplianceModel({this.a1});

  factory ApplianceModel.fromJson(Map<String, dynamic> json) {
    return ApplianceModel(
      a1: json['a1'] != null
          ? (json['a1'] as List).map((e) => A1Model.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'a1': a1?.map((e) => e.toJson()).toList(),
  };
}

class A1Model {
  String? name;
  int? icon;
  String? status;
  int? staEventTs;
  String? dryrun;
  String? overload;
  int? autoOn;
  int? startupDelay;
  String? mode;
  List<SchedulerModel>? scheduler;
  TimerModel? timer;
  String? a1aon;

  A1Model({
    this.name,
    this.icon,
    this.status,
    this.staEventTs,
    this.dryrun,
    this.overload,
    this.autoOn,
    this.startupDelay,
    this.mode,
    this.scheduler,
    this.timer,
    this.a1aon,
  });

  factory A1Model.fromJson(Map<String, dynamic> json) {
    return A1Model(
      name: json['name'],
      icon: json['icon'],
      status: json['status'],
      staEventTs: json['staEventTs'],
      dryrun: json['dryrun'],
      overload: json['overload'],
      autoOn: json['autoOn'],
      startupDelay: json['startupDelay'],
      mode: json['mode'],
      scheduler: json['scheduler'] != null
          ? (json['scheduler'] as List)
          .map((e) => SchedulerModel.fromJson(e))
          .toList()
          : null,
      timer: json['timer'] != null ? TimerModel.fromJson(json['timer']) : null,
      a1aon: json['a1aon'],
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'icon': icon,
    'status': status,
    'staEventTs': staEventTs,
    'dryrun': dryrun,
    'overload': overload,
    'autoOn': autoOn,
    'startupDelay': startupDelay,
    'mode': mode,
    'scheduler': scheduler?.map((e) => e.toJson()).toList(),
    'timer': timer?.toJson(),
    'a1aon': a1aon,
  };
}

class SchedulerModel {
  String? s1;
  String? s2;
  String? s3;
  String? s4;
  String? s5;
  String? s6;

  SchedulerModel({this.s1, this.s2, this.s3, this.s4, this.s5, this.s6});

  factory SchedulerModel.fromJson(Map<String, dynamic> json) {
    return SchedulerModel(
      s1: json['s1'],
      s2: json['s2'],
      s3: json['s3'],
      s4: json['s4'],
      s5: json['s5'],
      s6: json['s6'],
    );
  }

  Map<String, dynamic> toJson() => {
    's1': s1,
    's2': s2,
    's3': s3,
    's4': s4,
    's5': s5,
    's6': s6,
  };
}

class TimerModel {
  String? basicTimer;
  String? cyclic;

  TimerModel({this.basicTimer, this.cyclic});

  factory TimerModel.fromJson(Map<String, dynamic> json) {
    return TimerModel(
      basicTimer: json['basicTimer'],
      cyclic: json['cyclic'],
    );
  }

  Map<String, dynamic> toJson() => {
    'basicTimer': basicTimer,
    'cyclic': cyclic,
  };
}
