import 'package:equatable/equatable.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';

import '../../model/device/raw_dynamic_request.dart';

abstract class DeviceEvent extends Equatable {}

class GetDeviceListEvent extends DeviceEvent {
  final dynamic  eventHit;
  GetDeviceListEvent(this.eventHit);

  @override
  List<Object?> get props => [eventHit];
}

class DeviceONOFFEvent extends DeviceEvent {
  final String deviceId;
  final DeviceONOFF request;

  DeviceONOFFEvent(this.request, this.deviceId);

  @override
  List<Object?> get props => [request];
}


class DeviceOfflineCheckEvent extends DeviceEvent{
  final DeviceONOFF offlineCheck;
  final String deviceId;

  DeviceOfflineCheckEvent(this.offlineCheck, this.deviceId);

  @override
  // TODO: implement props
  List<Object?> get props => [offlineCheck];

}

class DeviceSyncEvent extends DeviceEvent{
  final DeviceONOFF offlineCheck;
  final String deviceId;

  DeviceSyncEvent(this.offlineCheck, this.deviceId);

  @override
  // TODO: implement props
  List<Object?> get props => [offlineCheck];

}

class DeviceEditEvent extends DeviceEvent{
  final dynamic deviceEdit;
  final String deviceId;
  final int? index;

  DeviceEditEvent(this.deviceEdit,this.deviceId,this.index);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceEdit];

}

class UpdateSharedScopeEvent extends DeviceEvent{
  final RawDynamic? deviceEdit;
  final String deviceId;
  final RawDynamic? returnResp;

  UpdateSharedScopeEvent(this.deviceEdit,this.deviceId,this.returnResp);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceEdit];

}

class GetScheduleEvent extends DeviceEvent{
  final RawDynamic? bodyReq;

  GetScheduleEvent(this.bodyReq);

  @override
  // TODO: implement props
  List<Object?> get props => [bodyReq];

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

class InternetConnectionEvent extends DeviceEvent {
  final bool isConnected;

  InternetConnectionEvent(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

class GetLogsEvent extends DeviceEvent{
  final String deviceId;
  final String keys;
  final String startTs;
  final String endTs;
  final String limit;

  GetLogsEvent(this.deviceId,this.keys,this.startTs,this.endTs, this.limit);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceId,keys, startTs, endTs, limit];

}
