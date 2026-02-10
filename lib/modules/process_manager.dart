
import 'package:flutter/services.dart';

/// Process & App Lifecycle Module.
class ProcessManager {
  final MethodChannel _channel;
  final EventChannel _lifecycleStream;

  ProcessManager(this._channel, this._lifecycleStream);

  Stream<String>? _stream;

  /// Stream of app lifecycle state changes.
  Stream<String> get lifecycleStream {
    _stream ??= _lifecycleStream.receiveBroadcastStream().map((event) => event.toString());
    return _stream!;
  }

  /// Checks if the process is declared 'important' by the system.
  Future<bool> isProcessImportant() async {
    return await _channel.invokeMethod('process.isProcessImportant') ?? false;
  }

  /// Checks if the app was recently restarted (e.g. after crash/kill).
  Future<bool> wasRestartedAfterCrash() async {
    return await _channel.invokeMethod('process.wasRestartedAfterCrash') ?? false;
  }
}
