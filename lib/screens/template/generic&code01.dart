class DeviceGeneric {
  final String? id;
  final String? template;
  final bool? status;
  final int? lastActive;
  final int? lastConnected;
  final int? lastDisconnected;

  DeviceGeneric({
    this.id,
    this.template,
    this.status,
    this.lastActive,
    this.lastConnected,
    this.lastDisconnected,
  });

  factory DeviceGeneric.fromJson(Map<String, dynamic> json) {
    return DeviceGeneric(
      id: json['id'] as String?,
      template: json['template'] as String?,
      status: json['status'] as bool?,
      lastActive: json['lastActive'] as int?,
      lastConnected: json['lastConnected'] as int?,
      lastDisconnected: json['lastDisconnected'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'template': template,
      'status': status,
      'lastActive': lastActive,
      'lastConnected': lastConnected,
      'lastDisconnected': lastDisconnected,
    };
  }
}


class DeviceCode01 {
  final String? id;
  final String? template;
  final String? info;
  final String? hwVersion;
  final String? fwVersion;
  final String? name;
  final dynamic? priority; //Previous type is Int and now string;
  final String? IPaddress;
  final String? mac;
  final int? rssi;
  final String? wifiNetwork;
  final String? status; // previous type is boll
  final int? lastActive;
  final int? lastConnected;
  final int? lastDisconnected;

  DeviceCode01({
    this.id,
    this.template,
    this.info,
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
  });

  factory DeviceCode01.fromJson(Map<String, dynamic> json) {
    return DeviceCode01(
      id: json['id'] as String?,
      template: json['template'] as String?,
      info: json['info'] as String?,
      hwVersion: json['hwVersion'] as String?,
      fwVersion: json['fwVersion'] as String?,
      name: json['name'] as String?,
      priority: json['priority'],
      IPaddress: json['IPaddress'] as String?,
      mac: json['mac'] as String?,
      rssi: json['rssi'] as int?,
      wifiNetwork: json['wifiNetwork'] as String?,
      status: json['status'],
      lastActive: json['lastActive'] as int?,
      lastConnected: json['lastConnected'] as int?,
      lastDisconnected: json['lastDisconnected'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'template': template,
      'info': info,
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
    };
  }
}
