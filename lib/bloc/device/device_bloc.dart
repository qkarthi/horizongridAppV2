import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repo/device_repo.dart';
import '../../service/http_service.dart';
import '../../service/response/base_response.dart';
import 'device_event.dart';
import 'device_state.dart';

class DeviceBloc extends Bloc<DeviceEvent, DeviceState> {
  DeviceBloc() : super(GetDeviceListInitialState()) {
    on<GetDeviceListEvent>(getDevice);
    on<ShowDeviceAuthLoaderEvent>(getDeviceLoaderStatus);
    on<DeviceThemeModeLoaderEvent>(deviceThemeMode);
    on<DeviceONOFFEvent>(getDeviceONOFFStatus);
    on<DeviceOfflineCheckEvent>(getDeviceOfflineCheck);
    on<DeviceEditEvent>(deviceEdit);
    on<SocketConnectionEvent>(socketConnectionStatus);
    on<InternetConnectionEvent>(internetConnectionStatus);
    on<GetLogsEvent>(getDeviceLogs);
    on<UpdateSharedScopeEvent>(updateSharedScope);
    on<GetScheduleEvent>(getSchedules);
    on<DeviceSyncEvent>(getSync);
  }
}

void getDevice(GetDeviceListEvent event, Emitter<DeviceState> emit) async {
  log("devicesss"+event.eventHit.toString());
  try {
    emit(GetDeviceListLoadingState());
    final data = await APIWeb().getDeviceList(DeviceRepo.getDeviceList());
    if (data is ErrorModel) {
      emit(GetDeviceListErrorState(data.message!));
    } else {
      emit(GetDeviceListLoadedState(data));
    }
  } catch (ex, stack) {
    print(stack);
    emit(GetDeviceListErrorState(ex.toString()));
  }
}

void getDeviceONOFFStatus(
  DeviceONOFFEvent event,
  Emitter<DeviceState> emit,
) async {
  try {
    emit(GetDeviceONOFFLoadingState());
    final data = await APIWeb().post(
      DeviceRepo.deviceOnOff(event.deviceId, event.request.toJson()),
    );
    if (data is ErrorModel) {
      emit(GetDeviceONOFFErrorState(data.message!));
    } else {
      emit(GetDeviceONOFFLoadedState());
    }
  } catch (ex) {
    emit(GetDeviceONOFFErrorState(ex.toString()));
  }
}

void deviceEdit(DeviceEditEvent event, Emitter<DeviceState> emit) async {
  try {
    emit(DeviceEditLoadingState());
    final data = await APIWeb().post(
      DeviceRepo.deviceEdit(event.deviceId, event.deviceEdit.toJson()),
    );
    if (data is ErrorModel) {
      emit(DeviceEditErrorState(data.message!));
    } else {
      emit(DeviceEditLoadedState(data, event.index!));
    }
  } catch (ex) {
    emit(DeviceEditErrorState(ex.toString()));
  }
}

void updateSharedScope(
  UpdateSharedScopeEvent event,
  Emitter<DeviceState> emit,
) async {
  try {
    emit(UpdateSharedScopeLoadingState());
    final data = await APIWeb().post(
      DeviceRepo.updateSharedScope(event.deviceId, event.deviceEdit!.data),
    );
    if (data is ErrorModel) {
      emit(UpdateSharedScopeErrorState(data.message!));
    } else {
      emit(UpdateSharedScopeLoadedState(data, event.returnResp!));
    }
  } catch (ex) {
    emit(UpdateSharedScopeErrorState(ex.toString()));
  }
}

void getSchedules(GetScheduleEvent event, Emitter<DeviceState> emit) async {
  try {
    emit(GetScheduleLoadingState());
    final data = await APIWeb().getDeviceList(
      DeviceRepo.getSchedule(event.bodyReq!.data),
    );
    if (data is ErrorModel) {
      emit(GetScheduleErrorState(data.message!));
    } else {
      emit(GetScheduleLoadedState(data));
    }
  } catch (ex) {
    emit(GetScheduleErrorState(ex.toString()));
  }
}

void getDeviceOfflineCheck(
  DeviceOfflineCheckEvent event,
  Emitter<DeviceState> emit,
) async {
  try {
    emit(GetDeviceOfflineCheckLoadingState());
    final data = await APIWeb().post(
      DeviceRepo.deviceOffCheck(event.deviceId, event.offlineCheck.toJson()),
    );
    if (data is ErrorModel) {
      emit(GetDeviceOfflineCheckErrorState(data.message!));
    } else {
      emit(GetDeviceOfflineCheckLoadedState(data));
    }
  } catch (ex) {
    emit(GetDeviceOfflineCheckErrorState(ex.toString()));
  }
}

void getSync(
    DeviceSyncEvent event,
    Emitter<DeviceState> emit,
    ) async {
  try {
    emit(GetSyncLoadingState());
    final data = await APIWeb().post(
      DeviceRepo.deviceOffCheck(event.deviceId, event.offlineCheck.toJson()),
    );
    if (data is ErrorModel) {
      emit(GetSyncErrorState(data.message!));
    } else {
      emit(GetSyncLoadedState(data));
    }
  } catch (ex) {
    emit(GetSyncErrorState(ex.toString()));
  }
}

void getDeviceLoaderStatus(
  ShowDeviceAuthLoaderEvent event,
  Emitter<DeviceState> emit,
) {
  try {
    emit(ShowDeviceLoaderLoadedState(event.showLoader));
  } catch (ex) {}
}

void deviceThemeMode(
  DeviceThemeModeLoaderEvent event,
  Emitter<DeviceState> emit,
) {
  try {
    emit(DeviceThemeModeLoadedState(event.isDark));
  } catch (ex) {}
}

void socketConnectionStatus(
  SocketConnectionEvent event,
  Emitter<DeviceState> emit,
) {
  try {
    emit(SocketConnectionLoadedState(event.isConnected));
  } catch (ex) {}
}

void internetConnectionStatus(
    InternetConnectionEvent event,
    Emitter<DeviceState> emit,
    ) {
  try {
    emit(InternetConnectionLoadedState(event.isConnected));
  } catch (ex) {}
}

void getDeviceLogs(GetLogsEvent event, Emitter<DeviceState> emit) async {
  try {
    emit(GetLogsLoadingState());
    var queryParameters = {
      'keys': event.keys.toString(),
      'startTs': event.startTs.toString(),
      'endTs': event.endTs.toString(),
      'limit': event.limit.toString(),
    };
    final data = await APIWeb().get(
      DeviceRepo.getLogs(event.deviceId, queryParameters),
    );
    if (data is ErrorModel) {
      emit(GetLogsErrorState(data.message!));
    } else {
      emit(GetLogsLoadedState(data));
    }
  } catch (ex) {
    emit(GetLogsErrorState(ex.toString()));
  }
}
