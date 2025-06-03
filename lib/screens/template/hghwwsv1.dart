// hum, temp, wind direc, wind speed

class DeviceWeatherStation {
  final String? id;
  final String? template;
  final String? hwVersion;
  final String? fwVersion;
  final String? name;
  final String? priority;
  final String? IPaddress;
  final String? mac;
  final dynamic rssi;
  final String? wifiNetwork;
  final bool? status;
  final int? lastActive;
  final int? lastConnected;
  final int? lastDisconnected;
  final String? led;
  final String? rtc;
  final Sensors? sensors;
  final Data? data;
  final Telemetry? telemetry;
  final Calibration? calibration;
  final Threshold? thr;
  final Power? power;

  DeviceWeatherStation({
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
    this.led,
    this.rtc,
    this.sensors,
    this.data,
    this.telemetry,
    this.calibration,
    this.thr,
    this.power,
  });

  factory DeviceWeatherStation.fromJson(Map<String, dynamic> json) {
    return DeviceWeatherStation(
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
      led: json['led'],
      rtc: json['rtc'],
      sensors: json['sensors'] != null ? Sensors.fromJson(json['sensors']) : null,
      data: json['data'] != null ? Data.fromJson(json['data']) : null,
      telemetry: json['telemetry'] != null ? Telemetry.fromJson(json['telemetry']) : null,
      calibration: json['calibration'] != null ? Calibration.fromJson(json['calibration']) : null,
      thr: json['Thr'] != null ? Threshold.fromJson(json['Thr']) : null,
      power: json['power'] != null ? Power.fromJson(json['power']) : null,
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
      'led': led,
      'rtc': rtc,
      'sensors': sensors?.toJson(),
      'data': data?.toJson(),
      'telemetry': telemetry?.toJson(),
      'calibration': calibration?.toJson(),
      'Thr': thr?.toJson(),
      'power': power?.toJson(),
    };
  }
}

class Sensors {
  final String? temperature;
  final String? humidity;
  final String? windSpeed;
  final String? windDirection;
  final String? barometer;
  final String? rainRate;
  final String? rainLevel;
  final String? uv;
  final String? sunlight;
  final String? pm10;
  final String? pm25;
  final String? pm1;
  final String? compass;
  final String? lat;
  final String? lon;

  Sensors({
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.windDirection,
    this.barometer,
    this.rainRate,
    this.rainLevel,
    this.uv,
    this.sunlight,
    this.pm10,
    this.pm25,
    this.pm1,
    this.compass,
    this.lat,
    this.lon,
  });

  factory Sensors.fromJson(Map<String, dynamic> json) {
    return Sensors(
      temperature: json['temperature'],
      humidity: json['humidity'],
      windSpeed: json['windSpeed'],
      windDirection: json['windDirection'],
      barometer: json['barometer'],
      rainRate: json['rainRate'],
      rainLevel: json['rainLevel'],
      uv: json['uv'],
      sunlight: json['sunlight'],
      pm10: json['pm10'],
      pm25: json['pm2.5'],
      pm1: json['pm1.0'],
      compass: json['compass'],
      lat: json['lat'],
      lon: json['lon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'barometer': barometer,
      'rainRate': rainRate,
      'rainLevel': rainLevel,
      'uv': uv,
      'sunlight': sunlight,
      'pm10': pm10,
      'pm2.5': pm25,
      'pm1.0': pm1,
      'compass': compass,
      'lat': lat,
      'lon': lon,
    };
  }
}

class Data {
  final String? logging;
  final String? storageSpace;

  Data({this.logging, this.storageSpace});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      logging: json['logging'],
      storageSpace: json['StorageSpace'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'logging': logging,
      'StorageSpace': storageSpace,
    };
  }
}

class Telemetry {
  final String? lastUpdateTs;
  final String? postFreq;
  final String? err;

  Telemetry({this.lastUpdateTs, this.postFreq, this.err});

  factory Telemetry.fromJson(Map<String, dynamic> json) {
    return Telemetry(
      lastUpdateTs: json['lastUpdateTs'],
      postFreq: json['postFreq'],
      err: json['err'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lastUpdateTs': lastUpdateTs,
      'postFreq': postFreq,
      'err': err,
    };
  }
}

class Calibration {
  final String? temperature;
  final String? humidity;
  final String? windSpeed;
  final String? windDirection;
  final String? barometer;
  final String? uv;
  final String? pm10;
  final String? pm25;
  final String? pm1;
  final String? compass;
  final String? sunlight;

  Calibration({
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.windDirection,
    this.barometer,
    this.uv,
    this.pm10,
    this.pm25,
    this.pm1,
    this.compass,
    this.sunlight,
  });

  factory Calibration.fromJson(Map<String, dynamic> json) {
    return Calibration(
      temperature: json['temperature'],
      humidity: json['humidity'],
      windSpeed: json['windSpeed'],
      windDirection: json['windDirection'],
      barometer: json['barometer'],
      uv: json['uv'],
      pm10: json['pm10'],
      pm25: json['pm2.5'],
      pm1: json['pm1.0'],
      compass: json['compass'],
      sunlight: json['sunlight'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'barometer': barometer,
      'uv': uv,
      'pm10': pm10,
      'pm2.5': pm25,
      'pm1.0': pm1,
      'compass': compass,
      'sunlight': sunlight,
    };
  }
}

class Threshold {
  final String? temperature;
  final String? humidity;
  final String? windSpeed;
  final String? windDirection;
  final String? barometer;
  final String? rainRate;
  final String? rainCount;
  final String? uv;
  final String? pm10;
  final String? pm25;
  final String? pm1;
  final String? compass;
  final String? sunlight;

  Threshold({
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.windDirection,
    this.barometer,
    this.rainRate,
    this.rainCount,
    this.uv,
    this.pm10,
    this.pm25,
    this.pm1,
    this.compass,
    this.sunlight,
  });

  factory Threshold.fromJson(Map<String, dynamic> json) {
    return Threshold(
      temperature: json['temperature'],
      humidity: json['humidity'],
      windSpeed: json['windSpeed'],
      windDirection: json['windDirection'],
      barometer: json['barometer'],
      rainRate: json['rainRate'],
      rainCount: json['rainCount'],
      uv: json['uv'],
      pm10: json['pm10'],
      pm25: json['pm2.5'],
      pm1: json['pm1.0'],
      compass: json['compass'],
      sunlight: json['sunlight'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'windDirection': windDirection,
      'barometer': barometer,
      'rainRate': rainRate,
      'rainCount': rainCount,
      'uv': uv,
      'pm10': pm10,
      'pm2.5': pm25,
      'pm1.0': pm1,
      'compass': compass,
      'sunlight': sunlight,
    };
  }
}

class Power {
  final String? batV;
  final String? solarV;
  final String? usagemA;

  Power({this.batV, this.solarV, this.usagemA});

  factory Power.fromJson(Map<String, dynamic> json) {
    return Power(
      batV: json['batV'],
      solarV: json['solarV'],
      usagemA: json['usagemA'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batV': batV,
      'solarV': solarV,
      'usagemA': usagemA,
    };
  }
}
