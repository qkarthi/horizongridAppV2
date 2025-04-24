class DeviceListResponseModel {
  UserPersonalDetailModel? userDetails;
  List<DeviceDetailsListModel>? deviceDetails;

  DeviceListResponseModel({this.userDetails, this.deviceDetails});

  DeviceListResponseModel.fromJson(Map<String, dynamic> json) {
    userDetails = json['userDetails'] != null
        ? new UserPersonalDetailModel.fromJson(json['userDetails'])
        : null;
    if (json['deviceDetails'] != null) {
      deviceDetails = <DeviceDetailsListModel>[];
      json['deviceDetails'].forEach((v) {
        deviceDetails!.add(new DeviceDetailsListModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.userDetails != null) {
      data['userDetails'] = this.userDetails!.toJson();
    }
    if (this.deviceDetails != null) {
      data['deviceDetails'] =
          this.deviceDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserPersonalDetailModel {
  String? fname;
  String? lname;
  String? email;
  int? lastLogin;

  UserPersonalDetailModel({this.fname, this.lname, this.email, this.lastLogin});

  UserPersonalDetailModel.fromJson(Map<String, dynamic> json) {
    fname = json['fname'];
    lname = json['lname'];
    email = json['email'];
    lastLogin = json['lastLogin'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fname'] = this.fname;
    data['lname'] = this.lname;
    data['email'] = this.email;
    data['lastLogin'] = this.lastLogin;
    return data;
  }
}

class DeviceDetailsListModel {
  String? id;
  int? priority;
  String? name;
  String? template;
  String? fwVersion;
  String? iPaddress;
  String? mac;
  int? rssi;
  String? wifiNetwork;
  dynamic dcron;
  bool? status;
  // int? lastActive;
  int? lastConnected;
  int? lastDisconnected;
  Voltage? voltage;
  Current? current;
  List<Appliances>? appliances;

  DeviceDetailsListModel({this.id,
    this.priority,
    this.name,
    this.template,
    this.fwVersion,
    this.iPaddress,
    this.mac,
    this.rssi,
    this.wifiNetwork,
    this.dcron,
    this.status,
    // this.lastActive,
    this.lastConnected,
    this.lastDisconnected,
    this.voltage,
    this.current,
    this.appliances});

  DeviceDetailsListModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    priority = json['priority'];
    name = json['name'];
    template = json['template'];
    fwVersion = json['fwVersion'];
    iPaddress = json['IPaddress'];
    mac = json['mac'];
    rssi = json['rssi'];
    wifiNetwork = json['wifiNetwork'];
    dcron = json['dcron'];
    status = json['status'];
    // lastActive = json['lastActive'];
    lastConnected = json['lastConnected'];
    lastDisconnected = json['lastDisconnected'];
    voltage =
    json['voltage'] != null ? new Voltage.fromJson(json['voltage']) : null;
    current =
    json['current'] != null ? new Current.fromJson(json['current']) : null;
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
    data['priority'] = this.priority;
    data['name'] = this.name;
    data['template'] = this.template;
    data['fwVersion'] = this.fwVersion;
    data['IPaddress'] = this.iPaddress;
    data['mac'] = this.mac;
    data['rssi'] = this.rssi;
    data['wifiNetwork'] = this.wifiNetwork;
    data['dcron'] = this.dcron;
    data['status'] = this.status;
    // data['lastActive'] = this.lastActive;
    data['lastConnected'] = this.lastConnected;
    data['lastDisconnected'] = this.lastDisconnected;
    if (this.voltage != null) {
      data['voltage'] = this.voltage!.toJson();
    }
    if (this.current != null) {
      data['current'] = this.current!.toJson();
    }
    if (this.appliances != null) {
      data['appliances'] = this.appliances!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Location {
  String? lat;
  String? lon;

  Location({this.lat, this.lon});

  Location.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lon = json['lon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lat'] = this.lat;
    data['lon'] = this.lon;
    return data;
  }
}

class Weather {
  String? tem;
  String? hum;
  String? rain;
  String? light;

  Weather({this.tem, this.hum, this.rain, this.light});

  Weather.fromJson(Map<String, dynamic> json) {
    tem = json['tem'];
    hum = json['hum'];
    rain = json['rain'];
    light = json['light'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tem'] = this.tem;
    data['hum'] = this.hum;
    data['rain'] = this.rain;
    data['light'] = this.light;
    return data;
  }
}

class Voltage {
  String? r;
  String? y;
  String? b;
  String? highVoltage;
  String? lowVoltage;

  Voltage({this.r, this.y, this.b, this.highVoltage, this.lowVoltage});

  Voltage.fromJson(Map<String, dynamic> json) {
    r = json['r'];
    y = json['y'];
    b = json['b'];
    highVoltage = json['hv'];
    lowVoltage = json['lv'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['r'] = this.r;
    data['y'] = this.y;
    data['b'] = this.b;
    data['hv'] = this.highVoltage;
    data['lv'] = this.lowVoltage;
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

class Appliances {
  List<ApplyModel>? a1;
  List<ApplyModel>? a2;

  Appliances({this.a1, this.a2});

  Appliances.fromJson(Map<String, dynamic> json) {
    if (json['a1'] != null) {
      a1 = <ApplyModel>[];
      json['a1'].forEach((v) {
        a1!.add(new ApplyModel.fromJson(v));
      });
    }
    if (json['a2'] != null) {
      a2 = <ApplyModel>[];
      json['a2'].forEach((v) {
        a2!.add(new ApplyModel.fromJson(v));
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

class ApplyModel {
  String? name;
  int? icon;
  String? status;
  int? staEventTs;
  String? dryrun;
  String? overload;
  // int? autoOn;
  int? startupDelay;
  String? mode;
  List<Scheduler>? scheduler;
  Timers? timer;
  bool isToggleButton= false;

  ApplyModel({this.name,
    this.icon,
    this.status,
    this.staEventTs,
    this.dryrun,
    this.overload,
    // this.autoOn,
    this.startupDelay,
    this.mode,
    this.scheduler,
    this.timer});

  ApplyModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    staEventTs = json['staEventTs'];
    dryrun = json['dryrun'];
    overload = json['overload'];
    // autoOn = json['autoOn'];
    startupDelay = json['startupDelay'];
    mode = json['mode'];
    if (json['scheduler'] != null) {
      scheduler = <Scheduler>[];
      json['scheduler'].forEach((v) {
        scheduler!.add(new Scheduler.fromJson(v));
      });
    }

    timer = json['timer'] != null ? new Timers.fromJson(json['timer']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['status'] = this.status;
    data['staEventTs'] = this.staEventTs;
    data['dryrun'] = this.dryrun;
    data['overload'] = this.overload;
    // data['autoOn'] = this.autoOn;
    data['startupDelay'] = this.startupDelay;
    data['mode'] = this.mode;
    if (this.scheduler != null) {
      data['scheduler'] = this.scheduler!.map((v) => v.toJson()).toList();
    }
    if (this.timer != null) {
      data['timer'] = this.timer!.toJson();
    }
    return data;
  }
}

class A1 {
  String? name;
  int? icon;
  String? status;
  int? staEventTs;
  String? dryrun;
  String? overload;
  // int? autoOn;
  int? startupDelay;
  String? mode;
  List<Scheduler>? scheduler;
  Timers? timer;

  A1({this.name,
    this.icon,
    this.status,
    this.staEventTs,
    this.dryrun,
    this.overload,
    // this.autoOn,
    this.startupDelay,
    this.mode,
    this.scheduler,
    this.timer});

  A1.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    staEventTs = json['staEventTs'];
    dryrun = json['dryrun'];
    overload = json['overload'];
    // autoOn = json['autoOn'];
    startupDelay = json['startupDelay'];
    mode = json['mode'];
    if (json['scheduler'] != null) {
      scheduler = <Scheduler>[];
      json['scheduler'].forEach((v) {
        scheduler!.add(new Scheduler.fromJson(v));
      });
    }
    timer = json['timer'] != null ? new Timers.fromJson(json['timer']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['status'] = this.status;
    data['staEventTs'] = this.staEventTs;
    data['dryrun'] = this.dryrun;
    data['overload'] = this.overload;
    // data['autoOn'] = this.autoOn;
    data['startupDelay'] = this.startupDelay;
    data['mode'] = this.mode;
    if (this.scheduler != null) {
      data['scheduler'] = this.scheduler!.map((v) => v.toJson()).toList();
    }
    if (this.timer != null) {
      data['timer'] = this.timer!.toJson();
    }
    return data;
  }
}


class A2 {
  String? name;
  int? icon;
  String? status;
  int? staEventTs;
  String? dryrun;
  String? overload;
  // int? autoOn;
  int? startupDelay;
  String? mode;
  List<Scheduler>? scheduler;
  Timers? timer;

  A2({this.name,
    this.icon,
    this.status,
    this.staEventTs,
    this.dryrun,
    this.overload,
    // this.autoOn,
    this.startupDelay,
    this.mode,
    this.scheduler,
    this.timer});

  A2.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    staEventTs = json['staEventTs'];
    dryrun = json['dryrun'];
    overload = json['overload'];
    // autoOn = json['autoOn'];
    startupDelay = json['startupDelay'];
    mode = json['mode'];
    if (json['scheduler'] != null) {
      scheduler = <Scheduler>[];
      json['scheduler'].forEach((v) {
        scheduler!.add(new Scheduler.fromJson(v));
      });
    }
    timer = json['timer'] != null ? new Timers.fromJson(json['timer']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['status'] = this.status;
    data['staEventTs'] = this.staEventTs;
    data['dryrun'] = this.dryrun;
    data['overload'] = this.overload;
    // data['autoOn'] = this.autoOn;
    data['startupDelay'] = this.startupDelay;
    data['mode'] = this.mode;
    if (this.scheduler != null) {
      data['scheduler'] = this.scheduler!.map((v) => v.toJson()).toList();
    }
    if (this.timer != null) {
      data['timer'] = this.timer!.toJson();
    }
    return data;
  }
}

class Scheduler {
  String? s1;
  String? s2;
  String? s3;
  String? s4;
  String? s5;
  String? s6;

  Scheduler({this.s1, this.s2, this.s3, this.s4, this.s5, this.s6});

  Scheduler.fromJson(Map<String, dynamic> json) {
    s1 = json['s1'];
    s2 = json['s2'];
    s3 = json['s3'];
    s4 = json['s4'];
    s5 = json['s5'];
    s6 = json['s6'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['s1'] = this.s1;
    data['s2'] = this.s2;
    data['s3'] = this.s3;
    data['s4'] = this.s4;
    data['s5'] = this.s5;
    data['s6'] = this.s6;
    return data;
  }
}

class Timers {
  String? basicOnTimer;
  String? basicOffTimer;
  String? cyclic;

  Timers({this.basicOnTimer, this.basicOffTimer, this.cyclic});

  Timers.fromJson(Map<String, dynamic> json) {
    basicOnTimer = json['basicOnTimer'];
    basicOffTimer = json['basicOffTimer'];
    cyclic = json['cyclic'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['basicOnTimer'] = this.basicOnTimer;
    data['basicOffTimer'] = this.basicOffTimer;
    data['cyclic'] = this.cyclic;
    return data;
  }
}