class BaseResponseModel<T> {
  final T? data;
  final ErrorModel? error;

  BaseResponseModel.success(this.data) : error = null;
  BaseResponseModel.error(this.error) : data = null;

  bool get isSuccess => data != null;
}

class ErrorModel {
  final String? message;
  final int? code;

  ErrorModel({required this.message, this.code});

  @override
  String toString() => 'ErrorModel(message: $message, code: $code)';
}
