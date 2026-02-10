
import 'package:flutter/services.dart';

import 'modules/background_service.dart';
import 'modules/alarm_scheduler.dart';
import 'modules/power_manager.dart';
import 'modules/process_manager.dart' as pk;
import 'modules/system_events.dart';
import 'modules/device_hardware.dart';
import 'modules/system_info.dart';

export 'modules/background_service.dart';
export 'modules/alarm_scheduler.dart';
export 'modules/power_manager.dart';
export 'modules/process_manager.dart';
export 'modules/system_events.dart';
export 'modules/device_hardware.dart';
export 'modules/system_info.dart';

/// The native system kit plugin facade.
/// 
/// Provides access to advanced native system features.
class NativeSystemKit {
  static final NativeSystemKit _instance = NativeSystemKit._internal();

  /// The singleton instance of [NativeSystemKit].
  static NativeSystemKit get instance => _instance;

  late final MethodChannel _methodChannel;
  late final EventChannel _eventChannel;
  late final EventChannel _lifecycleChannel;

  late final BackgroundService service;
  late final AlarmScheduler alarm;
  late final PowerManager power;
  late final pk.ProcessManager process;
  late final SystemEvents events;
  late final DeviceHardware hardware;
  late final SystemInfo info;

  NativeSystemKit._internal() {
    _methodChannel = const MethodChannel('native_system_kit');
    _eventChannel = const EventChannel('native_system_kit/events');
    _lifecycleChannel = const EventChannel('native_system_kit/lifecycle');

    service = BackgroundService(_methodChannel);
    alarm = AlarmScheduler(_methodChannel);
    power = PowerManager(_methodChannel);
    process = pk.ProcessManager(_methodChannel, _lifecycleChannel);
    events = SystemEvents(_eventChannel);
    hardware = DeviceHardware(_methodChannel);
    info = SystemInfo(_methodChannel);
  }
}
