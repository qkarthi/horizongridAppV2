class DeviceListResponseModel {
  UserPersonalDetailModel? userDetails;
  List<DeviceDetailsListModel>? deviceDetails;

  DeviceListResponseModel({this.userDetails, this.deviceDetails});

  DeviceListResponseModel.fromJson(Map<String, dynamic> json) {
    userDetails = json['userDetails'] != null
        ? UserPersonalDetailModel.fromJson(json['userDetails'])
        : null;
    if (json['deviceDetails'] != null) {
      deviceDetails = <DeviceDetailsListModel>[];
      json['deviceDetails'].forEach((v) {
        deviceDetails!.add(DeviceDetailsListModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (userDetails != null) {
      data['userDetails'] = userDetails!.toJson();
    }
    if (deviceDetails != null) {
      data['deviceDetails'] =
          deviceDetails!.map((v) => v.toJson()).toList();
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fname'] = fname;
    data['lname'] = lname;
    data['email'] = email;
    data['lastLogin'] = lastLogin;
    return data;
  }
}

class DeviceDetailsListModel {
  String? id;
  dynamic? priority;
  String? name;
  String? template;
  String? fwVersion;
  String? iPaddress;
  String? mac;
  dynamic? rssi;
  String? wifiNetwork;
  int? dcron;
  dynamic? status;
  int? lastActive;
  int? lastConnected;
  int? lastDisconnected;
  Voltage? voltage;
  Current? current;
  List<Appliances>? appliances;
  String? info;
  String? hwVersion;
  String? led;
  String? rtc;
  Sensors? sensors;
  Data? data;
  Telemetry? telemetry;
  Calibration? calibration;
  Thr? thr;
  Power? power;
  Scheduler? scheduler;

  DeviceDetailsListModel(
      {this.id,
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
        this.lastActive,
        this.lastConnected,
        this.lastDisconnected,
        this.voltage,
        this.current,
        this.appliances,
        this.info,
        this.hwVersion,
        this.led,
        this.rtc,
        this.sensors,
        this.data,
        this.telemetry,
        this.calibration,
        this.thr,
        this.power,
        this.scheduler});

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
    lastActive = json['lastActive'];
    lastConnected = json['lastConnected'];
    lastDisconnected = json['lastDisconnected'];
    voltage =
    json['voltage'] != null ? Voltage.fromJson(json['voltage']) : null;
    current =
    json['current'] != null ? Current.fromJson(json['current']) : null;
    if (json['appliances'] != null) {
      appliances = <Appliances>[];
      json['appliances'].forEach((v) {
        appliances!.add(Appliances.fromJson(v));
      });
    }
    info = json['info'];
    hwVersion = json['hwVersion'];
    led = json['led'];
    rtc = json['rtc'];
    sensors =
    json['sensors'] != null ? Sensors.fromJson(json['sensors']) : null;
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    telemetry = json['telemetry'] != null
        ? Telemetry.fromJson(json['telemetry'])
        : null;
    calibration = json['calibration'] != null
        ? Calibration.fromJson(json['calibration'])
        : null;
    thr = json['Thr'] != null ? Thr.fromJson(json['Thr']) : null;
    power = json['power'] != null ? Power.fromJson(json['power']) : null;
    scheduler = json['scheduler'] != null
        ? Scheduler.fromJson(json['scheduler'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['priority'] = priority;
    data['name'] = name;
    data['template'] = template;
    data['fwVersion'] = fwVersion;
    data['IPaddress'] = iPaddress;
    data['mac'] = mac;
    data['rssi'] = rssi;
    data['wifiNetwork'] = wifiNetwork;
    data['dcron'] = dcron;
    data['status'] = status;
    data['lastActive'] = lastActive;
    data['lastConnected'] = lastConnected;
    data['lastDisconnected'] = lastDisconnected;
    if (voltage != null) {
      data['voltage'] = voltage!.toJson();
    }
    if (current != null) {
      data['current'] = current!.toJson();
    }
    if (appliances != null) {
      data['appliances'] = appliances!.map((v) => v.toJson()).toList();
    }
    data['info'] = info;
    data['hwVersion'] = hwVersion;
    data['led'] = led;
    data['rtc'] = rtc;
    if (sensors != null) {
      data['sensors'] = sensors!.toJson();
    }
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    if (telemetry != null) {
      data['telemetry'] = telemetry!.toJson();
    }
    if (calibration != null) {
      data['calibration'] = calibration!.toJson();
    }
    if (thr != null) {
      data['Thr'] = thr!.toJson();
    }
    if (power != null) {
      data['power'] = power!.toJson();
    }
    if (scheduler != null) {
      data['scheduler'] = scheduler!.toJson();
    }
    return data;
  }
}

class Voltage {
  String? r;
  String? y;
  String? b;
  String? hv;
  String? lv;
  String? hvTh;
  String? lvTh;
  String? elStat;

  Voltage(
      {this.r,
        this.y,
        this.b,
        this.hv,
        this.lv,
        this.hvTh,
        this.lvTh,
        this.elStat});

  Voltage.fromJson(Map<String, dynamic> json) {
    r = json['r'];
    y = json['y'];
    b = json['b'];
    hv = json['hv'];
    lv = json['lv'];
    hvTh = json['hvTh'];
    lvTh = json['lvTh'];
    elStat = json['elStat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['r'] = r;
    data['y'] = y;
    data['b'] = b;
    data['hv'] = hv;
    data['lv'] = lv;
    data['hvTh'] = hvTh;
    data['lvTh'] = lvTh;
    data['elStat'] = elStat;
    return data;
  }
}

class Current {
  String? b;
  String? y;
  String? r;

  Current({this.b,this.y,this.r});

  Current.fromJson(Map<String, dynamic> json) {
    b = json['b'];
    y = json['y'];
    r = json['r'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['b'] = b;
    data['y'] = y;
    data['r'] = r;
    return data;
  }
}

class Appliances {
  List<A1>? a1;
  List<A2>? a2;

  Appliances({this.a1, this.a2});

  Appliances.fromJson(Map<String, dynamic> json) {
    if (json['a1'] != null) {
      a1 = <A1>[];
      json['a1'].forEach((v) {
        a1!.add(A1.fromJson(v));
      });
    }
    if (json['a2'] != null) {
      a2 = <A2>[];
      json['a2'].forEach((v) {
        a2!.add(A2.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (a1 != null) {
      data['a1'] = a1!.map((v) => v.toJson()).toList();
    }
    if (a2 != null) {
      data['a2'] = a2!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class A1 {
  String? name;
  dynamic? icon;
  dynamic? status;
  int? staEventTs;
  String? dryrun;
  String? overload;
  dynamic? autoOn;
  int? startupDelay;
  Mode? mode;
  List<Scheduler>? scheduler;
  TimerClass? timer;
  String? a1aon;
  String? aplEvent;
  int? aplEventTs;
  String? dryrunTh;
  String? overloadTh;
  Current? current;

  A1(
      {this.name,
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
        this.aplEvent,
        this.aplEventTs,
        this.dryrunTh,
        this.overloadTh,
        this.current});

  A1.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    staEventTs = json['staEventTs'];
    dryrun = json['dryrun'];
    overload = json['overload'];
    autoOn = json['autoOn'];
    startupDelay = json['startupDelay'];
    mode = json['mode'] != null && json['mode'] != "0"? Mode.fromJson(json['mode']):null;
    if (json['scheduler'] != null) {
      scheduler = <Scheduler>[];
      json['scheduler'].forEach((v) {
        scheduler!.add(Scheduler.fromJson(v));
      });
    }
    timer = json['timer'] != null && json['timer'] != "" ? TimerClass.fromJson(json['timer']) : null;
    a1aon = json['a1aon'];
    aplEvent = json['aplEvent'];
    aplEventTs = json['aplEventTs'];
    dryrunTh = json['dryrunTh'];
    overloadTh = json['overloadTh'];
    current =
    json['current'] != null ? Current.fromJson(json['current']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['name'] = name;
    data['icon'] = icon;
    data['status'] = status;
    data['staEventTs'] = staEventTs;
    data['dryrun'] = dryrun;
    data['overload'] = overload;
    data['autoOn'] = autoOn;
    data['startupDelay'] = startupDelay;
    data['mode'] = mode;
    if (scheduler != null) {
      data['scheduler'] = scheduler!.map((v) => v.toJson()).toList();
    }
    if (timer != null) {
      data['timer'] = timer!.toJson();
    }
    data['a1aon'] = a1aon;
    data['aplEvent'] = aplEvent;
    data['aplEventTs'] = aplEventTs;
    data['dryrunTh'] = dryrunTh;
    data['overloadTh'] = overloadTh;
    if (current != null) {
      data['current'] = current!.toJson();
    }
    return data;
  }
}


class TimerClass {
  String? basicTimer;
  String? cyclic;

  TimerClass({this.basicTimer, this.cyclic});

  TimerClass.fromJson(Map<String, dynamic> json) {
    basicTimer = json['basicTimer'];
    cyclic = json['cyclic'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['basicTimer'] = basicTimer;
    data['cyclic'] = cyclic;
    return data;
  }
}


class A2 {
  String? name;
  dynamic? icon;
  String? status;
  String? aplEvent;
  int? aplEventTs;
  String? dryrunTh;
  String? overloadTh;
  Mode? mode;
  Current? current;

  A2(
      {this.name,
        this.icon,
        this.status,
        this.aplEvent,
        this.aplEventTs,
        this.dryrunTh,
        this.overloadTh,
        this.mode,
        this.current});

  A2.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    aplEvent = json['aplEvent'];
    aplEventTs = json['aplEventTs'];
    dryrunTh = json['dryrunTh'];
    overloadTh = json['overloadTh'];
    mode = json['mode'] != null && json['mode'] != "0" ? Mode.fromJson(json['mode']) : null;
    current =
    json['current'] != null ? Current.fromJson(json['current']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['name'] = name;
    data['icon'] = icon;
    data['status'] = status;
    data['aplEvent'] = aplEvent;
    data['aplEventTs'] = aplEventTs;
    data['dryrunTh'] = dryrunTh;
    data['overloadTh'] = overloadTh;
    if (mode != null) {
      data['mode'] = mode!.toJson();
    }
    if (current != null) {
      data['current'] = current!.toJson();
    }
    return data;
  }
}

class Mode {
  String? opearation;
  String? countdown;

  Mode({this.opearation, this.countdown});

  Mode.fromJson(Map<String, dynamic> json) {
    opearation = json['opearation'];
    countdown = json['countdown'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['opearation'] = opearation;
    data['countdown'] = countdown;
    return data;
  }
}

class Sensors {
  String? temperature;
  String? humidity;
  String? windSpeed;
  String? windDirection;
  String? barometer;
  String? rainRate;
  String? rainLevel;
  String? uv;
  String? sunlight;
  String? pm1_0;
  String? pm25;
  String? pm10;
  String? compass;
  String? lat;
  String? lon;

  Sensors(
      {this.temperature,
        this.humidity,
        this.windSpeed,
        this.windDirection,
        this.barometer,
        this.rainRate,
        this.rainLevel,
        this.uv,
        this.sunlight,
        this.pm1_0,
        this.pm25,
        this.pm10,
        this.compass,
        this.lat,
        this.lon});

  Sensors.fromJson(Map<String, dynamic> json) {
    temperature = json['temperature'];
    humidity = json['humidity'];
    windSpeed = json['windSpeed'];
    windDirection = json['windDirection'];
    barometer = json['barometer'];
    rainRate = json['rainRate'];
    rainLevel = json['rainLevel'];
    uv = json['uv'];
    sunlight = json['sunlight'];
    pm1_0 = json['pm1.0'];
    pm25 = json['pm2.5'];
    pm10 = json['pm10'];
    compass = json['compass'];
    lat = json['lat'];
    lon = json['lon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['temperature'] = temperature;
    data['humidity'] = humidity;
    data['windSpeed'] = windSpeed;
    data['windDirection'] = windDirection;
    data['barometer'] = barometer;
    data['rainRate'] = rainRate;
    data['rainLevel'] = rainLevel;
    data['uv'] = uv;
    data['sunlight'] = sunlight;
    data['pm1.0'] = this.pm1_0;
    data['pm2.5'] = pm25;
    data['pm10'] = this.pm10;
    data['compass'] = compass;
    data['lat'] = lat;
    data['lon'] = lon;
    return data;
  }
}

class Data {
  String? logging;
  String? storageSpace;

  Data({this.logging, this.storageSpace});

  Data.fromJson(Map<String, dynamic> json) {
    logging = json['logging'];
    storageSpace = json['StorageSpace'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['logging'] = logging;
    data['StorageSpace'] = storageSpace;
    return data;
  }
}

class Telemetry {
  String? lastUpdateTs;
  String? postFreq;
  String? err;

  Telemetry({this.lastUpdateTs, this.postFreq, this.err});

  Telemetry.fromJson(Map<String, dynamic> json) {
    lastUpdateTs = json['lastUpdateTs'];
    postFreq = json['postFreq'];
    err = json['err'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['lastUpdateTs'] = lastUpdateTs;
    data['postFreq'] = postFreq;
    data['err'] = err;
    return data;
  }
}

class Calibration {
  String? temperature;
  String? humidity;
  String? windSpeed;
  String? windDirection;
  String? barometer;
  String? uv;
  String? pm1_0;
  String? pm25;
  String? pm10;
  String? compass;
  String? sunlight;

  Calibration(
      {this.temperature,
        this.humidity,
        this.windSpeed,
        this.windDirection,
        this.barometer,
        this.uv,
        this.pm10,
        this.pm25,
        this.pm1_0,
        this.compass,
        this.sunlight});

  Calibration.fromJson(Map<String, dynamic> json) {
    temperature = json['temperature'];
    humidity = json['humidity'];
    windSpeed = json['windSpeed'];
    windDirection = json['windDirection'];
    barometer = json['barometer'];
    uv = json['uv'];
    pm1_0 = json['pm1.0'];
    pm25 = json['pm2.5'];
    pm10 = json['pm10'];
    compass = json['compass'];
    sunlight = json['sunlight'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['temperature'] = temperature;
    data['humidity'] = humidity;
    data['windSpeed'] = windSpeed;
    data['windDirection'] = windDirection;
    data['barometer'] = barometer;
    data['uv'] = uv;
    data['pm1.0'] = this.pm1_0;
    data['pm2.5'] = pm25;
    data['pm10'] = this.pm10;
    data['compass'] = compass;
    data['sunlight'] = sunlight;
    return data;
  }
}

class Thr {
  String? temperature;
  String? humidity;
  String? windSpeed;
  String? windDirection;
  String? barometer;
  String? rainRate;
  String? rainCount;
  String? uv;
  String? pm1_0;
  String? pm25;
  String? pm10;
  String? compass;
  String? sunlight;

  Thr(
      {this.temperature,
        this.humidity,
        this.windSpeed,
        this.windDirection,
        this.barometer,
        this.rainRate,
        this.rainCount,
        this.uv,
        this.pm10,
        this.pm25,
        this.pm1_0,
        this.compass,
        this.sunlight});

  Thr.fromJson(Map<String, dynamic> json) {
    temperature = json['temperature'];
    humidity = json['humidity'];
    windSpeed = json['windSpeed'];
    windDirection = json['windDirection'];
    barometer = json['barometer'];
    rainRate = json['rainRate'];
    rainCount = json['rainCount'];
    uv = json['uv'];
    pm1_0 = json['pm1.0'];
    pm25 = json['pm2.5'];
    pm10 = json['pm10'];
    compass = json['compass'];
    sunlight = json['sunlight'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['temperature'] = temperature;
    data['humidity'] = humidity;
    data['windSpeed'] = windSpeed;
    data['windDirection'] = windDirection;
    data['barometer'] = barometer;
    data['rainRate'] = rainRate;
    data['rainCount'] = rainCount;
    data['uv'] = uv;
    data['pm1.0'] = this.pm1_0;
    data['pm2.5'] = pm25;
    data['pm10'] = this.pm10;
    data['compass'] = compass;
    data['sunlight'] = sunlight;
    return data;
  }
}

class Power {
  String? batV;
  String? solarV;
  String? usagemA;

  Power({this.batV, this.solarV, this.usagemA});

  Power.fromJson(Map<String, dynamic> json) {
    batV = json['batV'];
    solarV = json['solarV'];
    usagemA = json['usagemA'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['batV'] = batV;
    data['solarV'] = solarV;
    data['usagemA'] = usagemA;
    return data;
  }
}

class Scheduler {
  String? s0;
  String? s1;
  String? s2;
  String? s3;
  String? s4;
  String? s5;
  String? s6;
  String? s7;
  String? s8;
  String? s9;

  Scheduler({this.s0,
    this.s1,
    this.s2,
    this.s3,
    this.s4,
    this.s5,
    this.s6,
    this.s7,
    this.s8,
    this.s9});

  Scheduler.fromJson(Map<String, dynamic> json) {
    s0 = json['s0'];
    s1 = json['s1'];
    s2 = json['s2'];
    s3 = json['s3'];
    s4 = json['s4'];
    s5 = json['s5'];
    s6 = json['s6'];
    s7 = json['s7'];
    s8 = json['s8'];
    s9 = json['s9'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['s0'] = s0;
    data['s1'] = s1;
    data['s2'] = s2;
    data['s3'] = s3;
    data['s4'] = s4;
    data['s5'] = s5;
    data['s6'] = s6;
    data['s7'] = s7;
    data['s8'] = s8;
    data['s9'] = s9;
    return data;
  }
}