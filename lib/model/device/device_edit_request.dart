class DeviceEditRequest {
  String? deviceId;
  String? dname;
  int? prior;

  DeviceEditRequest({this.dname, this.prior,this.deviceId});

  DeviceEditRequest.fromJson(Map<String, dynamic> json) {
    dname = json['dname'];
    deviceId = json['deviceId'];
    prior = json['prior'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['deviceId'] = this.deviceId;
    data['dname'] = this.dname;
    data['prior'] = this.prior;
    return data;
  }
}
