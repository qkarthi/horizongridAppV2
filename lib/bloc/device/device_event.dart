import 'package:equatable/equatable.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';

abstract class DeviceEvent extends Equatable {}

class GetDeviceListEvent extends DeviceEvent {
  GetDeviceListEvent();

  @override
  List<Object?> get props => [];
}

class DeviceONOFFEvent extends DeviceEvent {
  final String deviceId;
  final DeviceONOFF request;

  DeviceONOFFEvent(this.request, this.deviceId);

  @override
  List<Object?> get props => [request];
}

class DeviceDetailsEvent extends DeviceEvent{
  final Update socketResponse;

  DeviceDetailsEvent(this.socketResponse);

  @override
  // TODO: implement props
  List<Object?> get props => [socketResponse];

}

class DeviceOfflineCheckEvent extends DeviceEvent{
  final DeviceONOFF offlineCheck;
  final String deviceId;

  DeviceOfflineCheckEvent(this.offlineCheck, this.deviceId);

  @override
  // TODO: implement props
  List<Object?> get props => [offlineCheck];

}


class ShowDeviceAuthLoaderEvent extends DeviceEvent {
  final bool showLoader;

  ShowDeviceAuthLoaderEvent(this.showLoader);

  @override
  List<Object?> get props => [showLoader];
}

class DeviceThemeModeLoaderEvent extends DeviceEvent {
  final String isDark;

  DeviceThemeModeLoaderEvent(this.isDark);

  @override
  List<Object?> get props => [isDark];
}

class SocketConnectionEvent extends DeviceEvent {
  final bool isConnected;

  SocketConnectionEvent(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
