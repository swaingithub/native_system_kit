
import 'package:flutter/services.dart';

/// System Event Listener Module.
class SystemEvents {
  final EventChannel _eventChannel;

  SystemEvents(this._eventChannel);

  Stream<String>? _stream;

  /// Stream of various system events (Screen on/off, Connectivity, etc.).
  Stream<String> get eventStream {
    _stream ??= _eventChannel.receiveBroadcastStream().map((event) => event.toString());
    return _stream!;
  }
}
