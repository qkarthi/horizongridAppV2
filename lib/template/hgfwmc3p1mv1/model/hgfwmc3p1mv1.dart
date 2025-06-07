import 'package:horizon_grid_app/model/device/device_list_response.dart';

class DeviceFWMC3P1MV1 {
  final String id;
   dynamic priority;
   String? name;
  final String template;
  final String fwVersion;
  final String IPaddress;
  final String mac;
  final dynamic rssi;
  final String wifiNetwork;
  final dynamic dcron;
  final bool status;
  final int lastActive;
  final int lastConnected;
  final int lastDisconnected;
  final Voltage? voltage;
  final Current? current;
  final List<ApplianceWrapper> appliances;

  DeviceFWMC3P1MV1({
    required this.id,
    required this.priority,
    required this.name,
    required this.template,
    required this.fwVersion,
    required this.IPaddress,
    required this.mac,
    required this.rssi,
    required this.wifiNetwork,
    required this.dcron,
    required this.status,
    required this.lastActive,
    required this.lastConnected,
    required this.lastDisconnected,
    required this.voltage,
    required this.current,
    required this.appliances,
  });

  factory DeviceFWMC3P1MV1.fromJson(Map<String, dynamic> json) {
    return DeviceFWMC3P1MV1(
      id: json['id'],
      priority: json['priority'],
      name: json['name'],
      template: json['template'],
      fwVersion: json['fwVersion'],
      IPaddress: json['IPaddress'],
      mac: json['mac'],
      rssi: json['rssi'],
      wifiNetwork: json['wifiNetwork'],
      dcron: json['dcron'],
      status: json['status'],
      lastActive: json['lastActive'],
      lastConnected: json['lastConnected'],
      lastDisconnected: json['lastDisconnected'],
      voltage: Voltage.fromJson(json['voltage']),
      current: json['current'] != null ?Current.fromJson(json['current']):null,
      appliances: (json['appliances'] as List)
          .map((e) => ApplianceWrapper.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'priority': priority,
    'name': name,
    'template': template,
    'fwVersion': fwVersion,
    'IPaddress': IPaddress,
    'mac': mac,
    'rssi': rssi,
    'wifiNetwork': wifiNetwork,
    'dcron': dcron,
    'status': status,
    'lastActive': lastActive,
    'lastConnected': lastConnected,
    'lastDisconnected': lastDisconnected,
    'voltage': voltage!.toJson(),
    'current': current!.toJson(),
    'appliances': appliances.map((e) => e.toJson()).toList(),
  };
}

class Voltage {
  final String? r;
  final String? y;
  final String? b;
  final String? hv;
  final String? lv;

  Voltage({
    required this.r,
    required this.y,
    required this.b,
    required this.hv,
    required this.lv,
  });

  factory Voltage.fromJson(Map<String, dynamic> json) => Voltage(
    r: json['r'],
    y: json['y'],
    b: json['b'],
    hv: json['hv'],
    lv: json['lv'],
  );

  Map<String, dynamic> toJson() => {
    'r': r,
    'y': y,
    'b': b,
    'hv': hv,
    'lv': lv,
  };
}

class Current {
   String? b;
   String? r;
   String? y;

  Current({required this.b,this.y,this.r});

  factory Current.fromJson(
      Map<String, dynamic> json) => Current(
    b: json['b'],
    r: json['r'],
    y: json['y'],
  );

  Map<String, dynamic> toJson() => {
    'b': b,
    'r': r,
    'y': y,
  };
}

class ApplianceWrapper {
  final List<Appliance> a1;

  ApplianceWrapper({required this.a1});

  factory ApplianceWrapper.fromJson(Map<String, dynamic> json) =>
      ApplianceWrapper(
        a1: (json['a1'] as List)
            .map((item) => Appliance.fromJson(item))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'a1': a1.map((e) => e.toJson()).toList(),
  };
}

class Appliance {
  final String name;
  final dynamic icon;
  final String status;
  final int? staEventTs;
  final String? dryrun;
  final String? overload;
  final dynamic? autoOn;
  final int? startupDelay;
  final Mode? mode;
  final List<Scheduler>? scheduler;
  final TimerClass? timer;
  final String? a1aon;

  Appliance({
    required this.name,
    required this.icon,
    required this.status,
    required this.staEventTs,
    required this.dryrun,
    required this.overload,
    required this.autoOn,
    required this.startupDelay,
    required this.mode,
    required this.scheduler,
    required this.timer,
    required this.a1aon,
  });

  factory Appliance.fromJson(Map<String, dynamic> json) => Appliance(
    name: json['name'],
    icon: json['icon'],
    status: json['status'],
    staEventTs: json['staEventTs'],
    dryrun: json['dryrun'],
    overload: json['overload'],
    autoOn: json['autoOn'],
    startupDelay: json['startupDelay'],
    mode: json['mode'] != null && json['mode'] != "0" ?Mode.fromJson(json['mode']):null,
    scheduler:json['scheduler'] != null ? (json['scheduler'] as List)
        .map((s) => Scheduler.fromJson(s))
        .toList():[],
    timer: json['timer'] != null ?TimerClass.fromJson(json['timer']):null,
    a1aon: json['a1aon'],
  );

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
    'scheduler':scheduler != null ? scheduler!.map((e) => e.toJson()).toList():null,
    'timer': timer?.toJson(),
    'a1aon': a1aon,
  };
}

class Scheduler {
  final String s1;
  final String s2;
  final String s3;
  final String s4;
  final String s5;
  final String s6;

  Scheduler({
    required this.s1,
    required this.s2,
    required this.s3,
    required this.s4,
    required this.s5,
    required this.s6,
  });

  factory Scheduler.fromJson(Map<String, dynamic> json) => Scheduler(
    s1: json['s1'],
    s2: json['s2'],
    s3: json['s3'],
    s4: json['s4'],
    s5: json['s5'],
    s6: json['s6'],
  );

  Map<String, dynamic> toJson() => {
    's1': s1,
    's2': s2,
    's3': s3,
    's4': s4,
    's5': s5,
    's6': s6,
  };
}

class TimerClass {
  final String basicTimer;
  final String cyclic;

  TimerClass({
    required this.basicTimer,
    required this.cyclic,
  });

  factory TimerClass.fromJson(Map<String, dynamic> json) => TimerClass(
    basicTimer: json['basicTimer'],
    cyclic: json['cyclic'],
  );

  Map<String, dynamic> toJson() => {
    'basicTimer': basicTimer,
    'cyclic': cyclic,
  };
}
