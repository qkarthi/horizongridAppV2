class DeviceEditRequest {
  String? deviceId;
  String? name;
  int? prior;

  DeviceEditRequest({this.name, this.prior,this.deviceId});

  DeviceEditRequest.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    deviceId = json['deviceId'];
    prior = json['prior'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['deviceId'] = this.deviceId;
    data['name'] = this.name;
    data['prior'] = this.prior;
    return data;
  }
}
