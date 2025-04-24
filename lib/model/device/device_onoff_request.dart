class DeviceONOFF {
  String? method;
  dynamic? params;
  bool? persistent;
  int? timeout;

  DeviceONOFF({this.method, this.params, this.persistent, this.timeout});

  DeviceONOFF.fromJson(Map<String, dynamic> json) {
    method = json['method'];
    params = json['params'];
    persistent = json['persistent'];
    timeout = json['timeout'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['method'] = this.method;
    data['params'] = this.params;
    data['persistent'] = this.persistent;
    data['timeout'] = this.timeout;
    return data;
  }
}

class DeviceCheck {
  String? method;
  int? value;

  DeviceCheck({this.method, this.value});

  DeviceCheck.fromJson(Map<String, dynamic> json) {
    method = json['method'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['method'] = this.method;
    data['value'] = this.value;
    return data;
  }
}