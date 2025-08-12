import 'package:horizon_grid_app/screens/template/model/scheduler_response.dart';

class DeviceHGWC3P2MV1 {
  final String? id;
  final String? template;
  final String? hwVersion;
  final String? fwVersion;
  String? name;
  final dynamic priority;
  final String? IPaddress;
  final String? mac;
  final dynamic rssi;
  final String? wifiNetwork;
  final bool? status;
  final int? lastActive;
  final int? lastConnected;
  final int? lastDisconnected;
  final Voltage? voltage;
  final dynamic rtc;
  final Scheduler? scheduler;
  final List<ApplianceGroup>? appliances;

  DeviceHGWC3P2MV1({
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
    this.scheduler,
    this.appliances,
  });

  factory DeviceHGWC3P2MV1.fromJson(Map<String, dynamic> json) {
    return DeviceHGWC3P2MV1(
      id: json['id'],
      template: json['template'],
      hwVersion: json['hwVersion'],
      fwVersion: json['fwVersion'],
      name: json['name'],
      priority: json['priority'] != "0" ? json['priority'] : 0,
      IPaddress: json['IPaddress'],
      mac: json['mac'],
      rssi: json['rssi'],
      wifiNetwork: json['wifiNetwork'],
      status: json['status'],
      lastActive: json['lastActive'],
      lastConnected: json['lastConnected'],
      lastDisconnected: json['lastDisconnected'],
      voltage:
          json['voltage'] != null ? Voltage.fromJson(json['voltage']) : null,
      rtc: json['rtc'],
      scheduler:
          json['scheduler'] != null
              ? Scheduler.fromJson(json['scheduler'])
              : null,
      appliances:
          json['appliances'] != null
              ? List<ApplianceGroup>.from(
                json['appliances'].map((x) => ApplianceGroup.fromJson(x)),
              )
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
      'scheduler': scheduler?.toJson(),
      'appliances': appliances?.map((x) => x.toJson()).toList(),
    };
  }
}

class Voltage {
  final String? r;
  final String? y;
  final String? b;
  final String? hvTh;
  final String? lvTh;
  final String? elStat;

  Voltage({this.r, this.y, this.b, this.hvTh, this.lvTh, this.elStat});

  factory Voltage.fromJson(Map<String, dynamic> json) {
    return Voltage(
      r: json['r'],
      y: json['y'],
      b: json['b'],
      hvTh: json['hvTh'],
      lvTh: json['lvTh'],
      elStat: json['elStat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'r': r,
      'y': y,
      'b': b,
      'hvTh': hvTh,
      'lvTh': lvTh,
      'elStat': elStat,
    };
  }
}

class ApplianceGroup {
  final List<Appliance>? a1;
  final List<Appliance>? a2;

  ApplianceGroup({this.a1, this.a2});

  factory ApplianceGroup.fromJson(Map<String, dynamic> json) {
    return ApplianceGroup(
      a1:
          json['a1'] != null
              ? List<Appliance>.from(
                json['a1'].map((x) => Appliance.fromJson(x)),
              )
              : null,
      a2:
          json['a2'] != null
              ? List<Appliance>.from(
                json['a2'].map((x) => Appliance.fromJson(x)),
              )
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (a1 != null) 'a1': a1!.map((x) => x.toJson()).toList(),
      if (a2 != null) 'a2': a2!.map((x) => x.toJson()).toList(),
    };
  }
}

class Appliance {
  String? name;
  String? icon;
  String? status;
  String? aplEvent;
  int? aplEventTs;
  String? dryrunTh;
  String? overloadTh;
  Mode? mode;
  Current? current;

  Appliance({
    this.name,
    this.icon,
    this.status,
    this.aplEvent,
    this.aplEventTs,
    this.dryrunTh,
    this.overloadTh,
    this.mode,
    this.current,
  });

  factory Appliance.fromJson(Map<String, dynamic> json) {
    return Appliance(
      name: json['name'],
      icon: json['icon'],
      status: json['status'],
      aplEvent: json['aplEvent'],
      aplEventTs: json['aplEventTs'],
      dryrunTh: json['dryrunTh'],
      overloadTh: json['overloadTh'],
      mode:
          json['mode'] is Map<String, dynamic>
              ? Mode.fromJson(json['mode'])
              : (json['mode'] is Mode ? json['mode'] : null),

      current:
          json['current'] != null ? Current.fromJson(json['current']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon': icon,
      'status': status,
      'aplEvent': aplEvent,
      'aplEventTs': aplEventTs,
      'dryrunTh': dryrunTh,
      'overloadTh': overloadTh,
      'mode': mode?.toJson(),
      'current': current?.toJson(),
    };
  }
}

class Mode {
  String? opearation;
  String? autoDelay;
  String? cyclic;
  String? countdown;

  Mode({this.opearation, this.autoDelay, this.cyclic, this.countdown});

  factory Mode.fromJson(Map<String, dynamic> json) {
    return Mode(
      opearation: json['opearation'],
      autoDelay: json['autoDelay'],
      cyclic: json['cyclic'],
      countdown: json['countdown'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opearation': opearation,
      if (autoDelay != null) 'autoDelay': autoDelay,
      if (cyclic != null) 'cyclic': cyclic,
      if (countdown != null) 'countdown': countdown,
    };
  }
}

class Current {
  final String? r;
  final String? y;
  final String? b;

  Current({this.r, this.y, this.b});

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(r: json['r'], y: json['y'], b: json['b']);
  }

  Map<String, dynamic> toJson() {
    return {'r': r, 'y': y, 'b': b};
  }
}
