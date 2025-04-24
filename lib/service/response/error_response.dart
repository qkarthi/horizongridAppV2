class ErrorResponseModel {
  int? status;
  String? message;
  int? errorCode;
  dynamic timestamp;

  ErrorResponseModel({status, message, errorCode, timestamp});

  ErrorResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    errorCode = json['errorCode'];
    timestamp = json['timestamp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['errorCode'] = errorCode;
    data['timestamp'] = timestamp;
    return data;
  }
}