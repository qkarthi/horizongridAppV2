import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_grid_app/screens/template/hgfwmc3p1mv2/model/hgfwmc3p1mv2.dart' show DeviceHGWC3P1MV2;

//Bloc
class Hgfwmc3p1mv2Bloc extends Bloc<Hgfwmc3p1mv2Event, Hgfwmc3p1mv2State> {
  bool deviceRunning = false;
  bool deviceOnline = true;
  bool socketConnected=false;
  bool? internetConnect;
  bool reload=false;
  DeviceHGWC3P1MV2? deviceData;
  int selectedTabIndex=0;




  //Event Handler
  Hgfwmc3p1mv2Bloc() : super(Hgfwmc3p1mv2InitialState()) {
    on<SetDataParentTabDetailsPageEvent>(_updateState);
    on<UpdateDeviceNameEvent>(_updateDeviceName);
    on<UpdateDeviceVoltageCurrentEvent>(_updateVoltageCurrent);
    on<UpdateDeviceModeEvent>(_updateDeviceMode);
    on<UpdateDeviceAplEvent>(_updateDeviceAplEVent);
    on<UpdateDeviceElectricStatusEvent>(_updateDeviceElectricStatus);
    on<UpdateTabIndexEvent>(_updateTabIndex);
  }

  //Functions
  void _updateState(
    SetDataParentTabDetailsPageEvent event,
    Emitter<Hgfwmc3p1mv2State> emit,
  ) {

    //Updating UI and state of device running status
    if(event.setData['deviceRunning'] != null) {
      deviceRunning = event.setData['deviceRunning'];
      emit(UpdateDeviceRunningStatus(event.setData['deviceRunning']));
    }

    //Updating state of device online status
    if(event.setData['deviceOnline'] != null) {
      deviceOnline=event.setData['deviceOnline'];
      emit(UpdateDeviceOfflineStatus(event.setData['deviceOnline']));
    }

    //Updating the device details
    if(event.setData['deviceData'] != null) {
      deviceData=event.setData['deviceData'];
      emit(UpdateDeviceData(event.setData['deviceData']));
    }
  }

  //Updating Device name for settings
  void _updateDeviceName(UpdateDeviceNameEvent event,Emitter<Hgfwmc3p1mv2State> emit){
    deviceData!.name=event.deviceName;
    reload=true;
    emit(UpdateDeviceName(event.deviceName));
  }

  //Updating Device voltage and current in control page
  void _updateVoltageCurrent(UpdateDeviceVoltageCurrentEvent event,Emitter<Hgfwmc3p1mv2State> emit){
    emit(UpdateDeviceData(deviceData!));
  }

  //Updating Device mode in control page

  void _updateDeviceMode(UpdateDeviceModeEvent event,Emitter<Hgfwmc3p1mv2State> emit){
    deviceData!
        .appliances![0]
        .a1![0]
        .mode!
        .opearation = event.mode;
    emit(UpdateDeviceMode(event.mode!));
  }

  //Updating Device Appliance event in control page
  void _updateDeviceAplEVent(UpdateDeviceAplEvent event,Emitter<Hgfwmc3p1mv2State> emit){
   deviceData!.appliances![0].a1![0].aplEvent =
    event.aplEventAndTS['aplEvent'];
    deviceData!.appliances![0].a1![0].aplEventTs =
    event.aplEventAndTS['aplEventTs'];
    emit(UpdateDeviceApl(event.aplEventAndTS));
  }

  //Updating Device Electric status in control page
  void _updateDeviceElectricStatus(UpdateDeviceElectricStatusEvent event,Emitter<Hgfwmc3p1mv2State> emit){
    deviceData!.voltage?.elStat=event.electricStatus;
    emit(UpdateDeviceElectricStatus(event.electricStatus));
  }

  //Building Selected Tab
  void _updateTabIndex(UpdateTabIndexEvent event,Emitter<Hgfwmc3p1mv2State> emit){
    selectedTabIndex=event.selectedIndex;
    emit(UpdateTabIndex(selectedTabIndex));
  }
}

// Event
abstract class Hgfwmc3p1mv2Event extends Equatable {}

class SetDataParentTabDetailsPageEvent extends Hgfwmc3p1mv2Event {
  final Map<String, dynamic> setData;

  SetDataParentTabDetailsPageEvent(this.setData);

  @override
  // TODO: implement props
  List<Object?> get props => [setData];
}

class UpdateDeviceNameEvent extends Hgfwmc3p1mv2Event {
  final String deviceName;

  UpdateDeviceNameEvent(this.deviceName);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceName];
}

class UpdateDeviceVoltageCurrentEvent extends Hgfwmc3p1mv2Event {

  UpdateDeviceVoltageCurrentEvent();

  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UpdateDeviceModeEvent extends Hgfwmc3p1mv2Event {
  final String mode;

  UpdateDeviceModeEvent(this.mode);

  @override
  // TODO: implement props
  List<Object?> get props => [mode];
}

class UpdateDeviceElectricStatusEvent extends Hgfwmc3p1mv2Event {
  final String electricStatus;

  UpdateDeviceElectricStatusEvent(this.electricStatus);

  @override
  // TODO: implement props
  List<Object?> get props => [electricStatus];
}

class UpdateDeviceAplEvent extends Hgfwmc3p1mv2Event {
  final Map aplEventAndTS;

  UpdateDeviceAplEvent(this.aplEventAndTS);

  @override
  // TODO: implement props
  List<Object?> get props => [aplEventAndTS];
}

class UpdateTabIndexEvent extends Hgfwmc3p1mv2Event {
  final int selectedIndex;

  UpdateTabIndexEvent(this.selectedIndex);

  @override
  // TODO: implement props
  List<Object?> get props => [selectedIndex];
}

//States
abstract class Hgfwmc3p1mv2State extends Equatable {}


class UpdateDeviceRunningStatus extends Hgfwmc3p1mv2State {
  final bool deviceRunningStatus;

  UpdateDeviceRunningStatus(this.deviceRunningStatus);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceRunningStatus];
}

class UpdateDeviceOfflineStatus extends Hgfwmc3p1mv2State {
  final bool deviceOfflineStatus;

  UpdateDeviceOfflineStatus(this.deviceOfflineStatus);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceOfflineStatus];
}

class UpdateDeviceName extends Hgfwmc3p1mv2State {
  final String deviceName;

  UpdateDeviceName(this.deviceName);
  @override
  // TODO: implement props
  List<Object?> get props => [deviceName];
}


class UpdateDeviceData extends Hgfwmc3p1mv2State {
  final DeviceHGWC3P1MV2 deviceData;

  UpdateDeviceData(this.deviceData);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceData];
}

class UpdateDeviceApl extends Hgfwmc3p1mv2State {
  final Map deviceAplEventAndTs;

  UpdateDeviceApl(this.deviceAplEventAndTs);

  @override
  // TODO: implement props
  List<Object?> get props => [deviceAplEventAndTs];
}

class UpdateDeviceMode extends Hgfwmc3p1mv2State {
  final String mode;

  UpdateDeviceMode(this.mode);

  @override
  // TODO: implement props
  List<Object?> get props => [mode];
}

class UpdateDeviceElectricStatus extends Hgfwmc3p1mv2State {
  final String electricStatus;

  UpdateDeviceElectricStatus(this.electricStatus);

  @override
  // TODO: implement props
  List<Object?> get props => [electricStatus];
}

class UpdateTabIndex extends Hgfwmc3p1mv2State {
  final int updatedIndex;

  UpdateTabIndex(this.updatedIndex);

  @override
  // TODO: implement props
  List<Object?> get props => [updatedIndex];
}

class Hgfwmc3p1mv2InitialState extends Hgfwmc3p1mv2State {
  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
