enum ScreenTypeEnum { sm, md, lg }

enum TemplateEnum { HGWWSV1_0, HGWC3P1MV1_0, HGWC3P1MV2_0,generic, CODE_01, HGWC3P2MV1_0 }

extension TemplateEnumExtension on TemplateEnum {
  String get value {
    switch (this) {
      case TemplateEnum.HGWWSV1_0:
        return 'HGWWSV1.0';
      case TemplateEnum.HGWC3P1MV1_0:
        return 'HGWC3P1MV1.0';
      case TemplateEnum.HGWC3P1MV2_0:
        return 'HGWC3P1MV2.0';
      case TemplateEnum.generic:
        return 'generic';
      case TemplateEnum.CODE_01:
        return 'CODE-01';
      case TemplateEnum.HGWC3P2MV1_0:
        return 'HGWC3P2MV1.0';
    }
  }
}

enum Operation {
  normal,       // 0
  auto,         // 1
  countdown,    // 2
  cyclic,       // 3
  scheduler     // 4
}


enum Elst {
  allOk,          // 0
  powerFailure,   // 1
  phaseCut,       // 2
  underVoltage,   // 3
  overVoltage     // 4
}

enum ApplianceEventA1 {
  nullEvent,               // 0
  normalModeSet,           // 1
  autoModeSet,             // 2
  countdownModeSet,        // 3
  cyclicModeSet,           // 4
  schedulerModeSet,        // 5
  manualOn,                // 6
  manualOff,               // 7
  remoteOn,                // 8
  remoteOff,               // 9
  appOn,                   // 10
  appOff,                  // 11
  modeAutoOn,              // 12
  modeAutoOff,             // 13
  modeCountdownOff,        // 14
  modeCyclicOn,            // 15
  modeCyclicOff,           // 16
  modeSchedulerOn,         // 17
  modeSchedulerOff,        // 18
  overVoltageOff,          // 19
  underVoltageOff,         // 20
  phaseFaultOff,           // 21
  dryRunOff,               // 22
  overloadOff,             // 23
  powerCutOff              // 24
}

extension ApplianceEventA1Extension on ApplianceEventA1 {
  String get label {
    switch (this) {
      case ApplianceEventA1.nullEvent:
        return 'Null Event';
      case ApplianceEventA1.normalModeSet:
        return 'Normal Mode Set';
      case ApplianceEventA1.autoModeSet:
        return 'Auto Mode Set';
      case ApplianceEventA1.countdownModeSet:
        return 'Countdown Mode Set';
      case ApplianceEventA1.cyclicModeSet:
        return 'Cyclic Mode Set';
      case ApplianceEventA1.schedulerModeSet:
        return 'Scheduler Mode Set';
      case ApplianceEventA1.manualOn:
        return 'Manual ON';
      case ApplianceEventA1.manualOff:
        return 'Manual OFF';
      case ApplianceEventA1.remoteOn:
        return 'Remote ON';
      case ApplianceEventA1.remoteOff:
        return 'Remote OFF';
      case ApplianceEventA1.appOn:
        return 'App ON';
      case ApplianceEventA1.appOff:
        return 'App OFF';
      case ApplianceEventA1.modeAutoOn:
        return 'Mode Auto ON';
      case ApplianceEventA1.modeAutoOff:
        return 'Mode Auto OFF';
      case ApplianceEventA1.modeCountdownOff:
        return 'Mode Countdown OFF';
      case ApplianceEventA1.modeCyclicOn:
        return 'Mode Cyclic ON';
      case ApplianceEventA1.modeCyclicOff:
        return 'Mode Cyclic OFF';
      case ApplianceEventA1.modeSchedulerOn:
        return 'Mode Scheduler ON';
      case ApplianceEventA1.modeSchedulerOff:
        return 'Mode Scheduler OFF';
      case ApplianceEventA1.overVoltageOff:
        return 'Over Voltage OFF';
      case ApplianceEventA1.underVoltageOff:
        return 'Under Voltage OFF';
      case ApplianceEventA1.phaseFaultOff:
        return 'Phase Fault OFF';
      case ApplianceEventA1.dryRunOff:
        return 'Dry Run OFF';
      case ApplianceEventA1.overloadOff:
        return 'Overload OFF';
      case ApplianceEventA1.powerCutOff:
        return 'Power Cut OFF';
    }
  }
}

enum ApplianceEventA2 {
  normalModeSet(31),
  autoModeSet(32),
  countdownModeSet(33),
  cyclicModeSet(34),
  schedulerModeSet(35),
  manualOn(36),
  manualOff(37),
  remoteOn(38),
  remoteOff(39),
  appOn(40),
  appOff(41),
  modeAutoOn(42),
  modeAutoOff(43),
  modeCountdownOff(44),
  modeCyclicOn(45),
  modeCyclicOff(46),
  modeSchedulerOn(47),
  modeSchedulerOff(48),
  overVoltageOff(49),
  underVoltageOff(50),
  phaseFaultOff(51),
  dryRunOff(52),
  overloadOff(53),
  powerCutOff(54);

  final int value;
  const ApplianceEventA2(this.value);

  static ApplianceEventA2? fromValue(int val) {
    for (var e in ApplianceEventA2.values) {
      if (e.value == val) return e;
    }
    return null; // returns null if no match
  }
}

String getApplianceEventLabel(String input) {
  final index = int.tryParse(input);
  if (index != null && index >= 0 && index < ApplianceEventA1.values.length) {
    return ApplianceEventA1.values[index].label;
  }
  return 'Unknown Event';
}




