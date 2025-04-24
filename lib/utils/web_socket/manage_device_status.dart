class ManageDevices {
  String? id;
  List<ManageDeviceApplianceStatus>? appliancesStatus;

  ManageDevices({this.id, this.appliancesStatus});

  ManageDevices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    appliancesStatus = json['appliancesStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['appliancesStatus'] = this.appliancesStatus;
    return data;
  }
}

class ManageDeviceApplianceStatus {
  String? id;
  bool? devicesStatus;

  ManageDeviceApplianceStatus({this.id, this.devicesStatus});

  ManageDeviceApplianceStatus.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    devicesStatus = json['devicesStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['devicesStatus'] = this.devicesStatus;
    return data;
  }
}
