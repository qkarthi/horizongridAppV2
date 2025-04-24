

import 'package:equatable/equatable.dart';
import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/utils/web_socket/web_socket_response.dart';

import '../../model/device/device_list_response.dart';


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
  final DeviceListResponseModel resp;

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


// Using Only for the Websocket Response for Volt and Current

class DeviceDetailsLoadedState extends DeviceState{
  final Update socketResponse;

  DeviceDetailsLoadedState(this.socketResponse);

  @override
  // TODO: implement props
  List<Object?> get props => [socketResponse];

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