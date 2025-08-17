import 'package:equatable/equatable.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/service/response/base_response.dart';
import '../../model/device/device_list_response.dart' as device_list;
import '../../model/device/raw_dynamic_request.dart';
import '../../model/log_response.dart';
import '../../screens/template/model/scheduler_response.dart';


abstract class DeviceState extends Equatable {}


class GetDeviceListInitialState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetDeviceListLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetDeviceListLoadedState extends DeviceState {
  final device_list.DeviceListResponseModel resp;

  GetDeviceListLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class GetDeviceListErrorState extends DeviceState {
  final String error;

  GetDeviceListErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class GetScheduleLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetScheduleLoadedState extends DeviceState {
  final Scheduler? resp;

  GetScheduleLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class GetScheduleErrorState extends DeviceState {
  final String error;

  GetScheduleErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class GetDeviceONOFFLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetDeviceONOFFLoadedState extends DeviceState {

  GetDeviceONOFFLoadedState();

  @override
  List<Object?> get props => [];
}

class GetDeviceONOFFErrorState extends DeviceState {
  final String error;

  GetDeviceONOFFErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class GetDeviceOfflineCheckLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetDeviceOfflineCheckLoadedState extends DeviceState {
  final DeviceCheck checkResponse ;

  GetDeviceOfflineCheckLoadedState(this.checkResponse);

  @override
  List<Object?> get props => [checkResponse];
}

class GetDeviceOfflineCheckErrorState extends DeviceState {
  final String error;

  GetDeviceOfflineCheckErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class GetSyncLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetSyncLoadedState extends DeviceState {
  final DeviceCheck checkResponse ;

  GetSyncLoadedState(this.checkResponse);

  @override
  List<Object?> get props => [checkResponse];
}

class GetSyncErrorState extends DeviceState {
  final String error;

  GetSyncErrorState(this.error);

  @override
  List<Object?> get props => [error];
}


// Device Name, Priority

class DeviceEditLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class DeviceEditLoadedState extends DeviceState {
  final BaseResponseModel response ;
  final int index ;

  DeviceEditLoadedState(this.response,this.index);

  @override
  List<Object?> get props => [response];
}

class DeviceEditErrorState extends DeviceState {
  final String error;

  DeviceEditErrorState(this.error);

  @override
  List<Object?> get props => [error];
}


class UpdateSharedScopeLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class UpdateSharedScopeLoadedState extends DeviceState {
  final BaseResponseModel response ;
  final RawDynamic returnResp ;

  UpdateSharedScopeLoadedState(this.response,this.returnResp);

  @override
  List<Object?> get props => [response];
}

class UpdateSharedScopeErrorState extends DeviceState {
  final String error;

  UpdateSharedScopeErrorState(this.error);

  @override
  List<Object?> get props => [error];
}


class ShowDeviceLoaderLoadedState extends DeviceState {
  final bool showLoader;

  ShowDeviceLoaderLoadedState(this.showLoader);

  @override
  List<Object?> get props => [showLoader];
}

class DeviceThemeModeLoadedState extends DeviceState {
  final String isDark;

  DeviceThemeModeLoadedState(this.isDark);

  @override
  List<Object?> get props => [isDark];
}

class SocketConnectionLoadedState extends DeviceState {
  final bool isConnected;

  SocketConnectionLoadedState(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

class InternetConnectionLoadedState extends DeviceState {
  final bool isConnected;

  InternetConnectionLoadedState(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

class GetLogsLoadingState extends DeviceState {
  @override
  List<Object?> get props => [];
}

class GetLogsLoadedState extends DeviceState {
  final LogResponse resp;

  GetLogsLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class GetLogsErrorState extends DeviceState {
  final String error;

  GetLogsErrorState(this.error);

  @override
  List<Object?> get props => [error];
}