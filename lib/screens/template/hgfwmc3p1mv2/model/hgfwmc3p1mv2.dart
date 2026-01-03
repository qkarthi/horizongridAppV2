import 'package:horizon_grid_app/screens/template/model/scheduler_response.dart';

class DeviceHGWC3P1MV2 {
  String? id;
  String? template;
  String? hwVersion;
  String? fwVersion;
  String? name;
  dynamic priority;
  String? iPaddress;
  String? mac;
  int? rssi;
  String? wifiNetwork;
  bool? status;
  int? lastActive;
  int? lastConnected;
  int? lastDisconnected;
  Voltage? voltage;
  dynamic? rtc;
  Scheduler? scheduler;
  List<Appliances>? appliances;

  DeviceHGWC3P1MV2(
      {this.id,
        this.template,
        this.hwVersion,
        this.fwVersion,
        this.name,
        this.priority,
        this.iPaddress,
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
        this.appliances});

  DeviceHGWC3P1MV2.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    template = json['template'];
    hwVersion = json['hwVersion'];
    fwVersion = json['fwVersion'];
    name = json['name'];
    priority = json['priority'];
    iPaddress = json['IPaddress'];
    mac = json['mac'];
    rssi = json['rssi'];
    wifiNetwork = json['wifiNetwork'];
    status = json['status'];
    lastActive = json['lastActive'];
    lastConnected = json['lastConnected'];
    lastDisconnected = json['lastDisconnected'];
    voltage =
    json['voltage'] != null ? new Voltage.fromJson(json['voltage']) : null;
    rtc = json['rtc'];
    scheduler = json['scheduler'] != null
        ? new Scheduler.fromJson(json['scheduler'])
        : null;
    if (json['appliances'] != null) {
      appliances = <Appliances>[];
      json['appliances'].forEach((v) {
        appliances!.add(new Appliances.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['template'] = this.template;
    data['hwVersion'] = this.hwVersion;
    data['fwVersion'] = this.fwVersion;
    data['name'] = this.name;
    data['priority'] = this.priority;
    data['IPaddress'] = this.iPaddress;
    data['mac'] = this.mac;
    data['rssi'] = this.rssi;
    data['wifiNetwork'] = this.wifiNetwork;
    data['status'] = this.status;
    data['lastActive'] = this.lastActive;
    data['lastConnected'] = this.lastConnected;
    data['lastDisconnected'] = this.lastDisconnected;
    if (this.voltage != null) {
      data['voltage'] = this.voltage!.toJson();
    }
    data['rtc'] = this.rtc;
    if (this.scheduler != null) {
      data['scheduler'] = this.scheduler!.toJson();
    }
    if (this.appliances != null) {
      data['appliances'] = this.appliances!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Voltage {
  String? r;
  String? y;
  String? b;
  String? hvTh;
  String? lvTh;
  String? elStat;

  Voltage({this.r, this.y, this.b, this.hvTh, this.lvTh, this.elStat});

  Voltage.fromJson(Map<String, dynamic> json) {
    r = json['r'];
    y = json['y'];
    b = json['b'];
    hvTh = json['hvTh'];
    lvTh = json['lvTh'];
    elStat = json['elStat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['r'] = this.r;
    data['y'] = this.y;
    data['b'] = this.b;
    data['hvTh'] = this.hvTh;
    data['lvTh'] = this.lvTh;
    data['elStat'] = this.elStat;
    return data;
  }
}


class Appliances {
  List<A1>? a1;
  List<A1>? a2;

  Appliances({this.a1});

  Appliances.fromJson(Map<String, dynamic> json) {
    if (json['a1'] != null) {
      a1 = <A1>[];
      json['a1'].forEach((v) {
        a1!.add(new A1.fromJson(v));
      });
    }
    if (json['a2'] != null) {
      a2 = <A1>[];
      json['a2'].forEach((v) {
        a2!.add(new A1.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.a1 != null) {
      data['a1'] = this.a1!.map((v) => v.toJson()).toList();
    }
    if (this.a2 != null) {
      data['a2'] = this.a2!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class A1 {
  String? name;
  String? icon;
  String? status;
  String? aplEvent;
  int? aplEventTs;
  String? dryrunTh;
  int? eventTs;
  String? overloadTh;
  Mode? mode;
  Current? current;

  A1(
      {this.name,
        this.icon,
        this.status,
        this.aplEvent,
        this.aplEventTs,
        this.eventTs,
        this.dryrunTh,
        this.overloadTh,
        this.mode,
        this.current});

  A1.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    aplEvent = json['aplEvent'];
    aplEventTs = json['aplEventTs'];
    eventTs = json['eventTs'];
    dryrunTh = json['dryrunTh'];
    overloadTh = json['overloadTh'];
    mode= json['mode'] is Map<String, dynamic>
        ? Mode.fromJson(json['mode'])
        : (json['mode'] is Mode ? json['mode'] : null);
    current =
    json['current'] != null ? new Current.fromJson(json['current']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['status'] = this.status;
    data['aplEvent'] = this.aplEvent;
    data['aplEventTs'] = this.aplEventTs;
    data['eventTs'] = this.eventTs;
    data['dryrunTh'] = this.dryrunTh;
    data['overloadTh'] = this.overloadTh;
    if (this.mode != null) {
      data['mode'] = this.mode!.toJson();
    }
    if (this.current != null) {
      data['current'] = this.current!.toJson();
    }
    return data;
  }
}

class Mode {
  String? opearation;
  String? autoDelay;
  String? countdown;
  String? cyclic;
  String? lastStateRem;

  Mode({this.opearation, this.autoDelay, this.countdown, this.cyclic});

  Mode.fromJson(Map<String, dynamic> json) {
    opearation = json['opearation'];
    autoDelay = json['autoDelay'];
    countdown = json['countdown'];
    cyclic = json['cyclic'];
    lastStateRem = json['laStaRem'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['opearation'] = this.opearation;
    data['autoDelay'] = this.autoDelay;
    data['countdown'] = this.countdown;
    data['cyclic'] = this.cyclic;
    data['laStaRem'] = this.lastStateRem ?? 0;
    return data;
  }
}

class Current {
  String? r;
  String? y;
  String? b;

  Current({this.r, this.y, this.b});

  Current.fromJson(Map<String, dynamic> json) {
    r = json['r'];
    y = json['y'];
    b = json['b'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['r'] = this.r;
    data['y'] = this.y;
    data['b'] = this.b;
    return data;
  }
}
