
import 'package:flutter/services.dart';

/// System Info Module for deep device monitoring.
class SystemInfo {
  final MethodChannel _channel;

  SystemInfo(this._channel);

  /// Returns total disk storage space in bytes.
  Future<int> getTotalDiskSpace() async {
    return await _channel.invokeMethod('info.getTotalDiskSpace') ?? 0;
  }

  /// Returns free disk storage space in bytes.
  
  Future<int> getFreeDiskSpace() async {
    return await _channel.invokeMethod('info.getFreeDiskSpace') ?? 0;
  }

  /// Returns total physical RAM in bytes.
  Future<int> getTotalRam() async {
    return await _channel.invokeMethod('info.getTotalRam') ?? 0;
  }

  /// Returns available physical RAM in bytes.
  Future<int> getFreeRam() async {
    return await _channel.invokeMethod('info.getFreeRam') ?? 0;
  }

  /// Checks if the device is rooted (Android) or Jailbroken (iOS).
  Future<bool> isDeviceRooted() async {
    return await _channel.invokeMethod('info.isDeviceRooted') ?? false;
  }
}
