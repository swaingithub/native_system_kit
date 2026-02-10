
import 'package:flutter/services.dart';

/// Power Management Module for wake locks and battery optimization.
class PowerManager {
  final MethodChannel _channel;

  PowerManager(this._channel);

  /// Acquires a wake lock to keep the device awake.
  /// [timeoutMillis] - optional timeout.
  Future<void> acquireWakeLock({int? timeoutMillis}) async {
    await _channel.invokeMethod('power.acquireWakeLock', {
      'timeout': timeoutMillis,
    });
  }

  /// Releases an acquired wake lock.
  Future<void> releaseWakeLock() async {
    await _channel.invokeMethod('power.releaseWakeLock');
  }

  /// Requests ignoring battery optimizations.
  Future<void> requestIgnoreBatteryOptimizations() async {
    await _channel.invokeMethod('power.requestIgnoreBatteryOptimizations');
  }

  /// Checks if battery saver mode is enabled.
  Future<bool> isBatterySaverEnabled() async {
    return await _channel.invokeMethod('power.isBatterySaverEnabled') ?? false;
  }
}
