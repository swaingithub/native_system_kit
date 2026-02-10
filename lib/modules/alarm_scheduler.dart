
import 'package:flutter/services.dart';

/// Alarm & Scheduling Module for precise and inexact alarms.
class AlarmScheduler {
  final MethodChannel _channel;

  AlarmScheduler(this._channel);

  /// Schedules an exact alarm.
  Future<void> scheduleExact({
    required String alarmId,
    required DateTime triggerTime,
    String? callbackMethod,
    Map<String, dynamic>? extras,
  }) async {
    await _channel.invokeMethod('alarm.scheduleExact', {
      'alarmId': alarmId,
      'triggerTime': triggerTime.millisecondsSinceEpoch,
      'callbackMethod': callbackMethod,
      'extras': extras,
    });
  }

  /// Cancels an existing alarm.
  Future<void> cancel(String alarmId) async {
    await _channel.invokeMethod('alarm.cancel', {'alarmId': alarmId});
  }

  /// Schedules a repeating alarm.
  Future<void> scheduleRepeating({
    required String alarmId,
    required DateTime triggerTime,
    required int intervalMillis,
    String? callbackMethod,
  }) async {
    await _channel.invokeMethod('alarm.scheduleRepeating', {
      'alarmId': alarmId,
      'triggerTime': triggerTime.millisecondsSinceEpoch,
      'intervalMillis': intervalMillis,
      'callbackMethod': callbackMethod,
    });
  }
  
  /// Requests permission to schedule exact alarms (Android 12+).
  Future<bool> requestExactAlarmPermission() async {
    final bool? result = await _channel.invokeMethod<bool>('alarm.requestExactAlarmPermission');
    return result ?? false;
  }
}
