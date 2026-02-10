
import 'package:flutter/services.dart';

/// Background Service Module for persistent services and tasks.
class BackgroundService {
  final MethodChannel _channel;

  BackgroundService(this._channel);

  /// Starts a persistent foreground service.
  Future<void> startPersistentService({
    required String title,
    required String content,
    bool autoRestart = true,
    String? icon,
  }) async {
    await _channel.invokeMethod('service.startPersistentService', {
      'title': title,
      'content': content,
      'autoRestart': autoRestart,
      'icon': icon,
    });
  }

  /// Stops the persistent foreground service.
  Future<void> stopPersistentService() async {
    await _channel.invokeMethod('service.stopPersistentService');
  }

  /// Registers a background task.
  Future<void> registerBackgroundTask({
    required String taskId,
    required bool isTypesPeriodic,
    required int intervalMillis,
  }) async {
     await _channel.invokeMethod('service.registerBackgroundTask', {
      'taskId': taskId,
      'isPeriodic': isTypesPeriodic,
      'intervalMillis': intervalMillis,
    });
  }
}
