
import 'package:flutter/services.dart';

/// Device Hardware Module for controlling physical hardware and system settings.
class DeviceHardware {
  final MethodChannel _channel;

  DeviceHardware(this._channel);

  /// Turns the flashlight (torch) on or off.
  Future<void> setFlashlight(bool enabled) async {
    await _channel.invokeMethod('hardware.setFlashlight', {'enabled': enabled});
  }

  /// Toggles the flashlight.
  /// Note: This is a blind toggle based on presumed state if not tracked natively. 
  /// For robust usage, stick to setFlashlight(true/false) with your own state management.
  Future<void> toggleFlashlight(bool currentKnownState) async {
    await setFlashlight(!currentKnownState);
  }

  /// Sets the screen brightness (0.0 to 1.0).
  /// Note: On Android, this usually affects the window attributes.
  Future<void> setBrightness(double brightness) async {
    await _channel.invokeMethod('hardware.setBrightness', {'brightness': brightness});
  }

  /// Gets the current screen brightness (0.0 to 1.0).
  Future<double> getBrightness() async {
    return await _channel.invokeMethod('hardware.getBrightness') ?? 0.5;
  }
  
  /// Maximizes brightness (useful for displaying QR codes/Barcodes).
  Future<void> setMaxBrightness() async {
      await setBrightness(1.0);
  }

  /// Sets the media volume (0.0 to 1.0).
  Future<void> setVolume(double volume) async {
    await _channel.invokeMethod('hardware.setVolume', {'volume': volume});
  }

  /// Gets the current media volume (0.0 to 1.0).
  Future<double> getVolume() async {
    return await _channel.invokeMethod('hardware.getVolume') ?? 0.5;
  }
  
  /// Mutes the media volume.
  Future<void> mute() async {
      await setVolume(0.0);
  }
  
  /// Sets volume to maximum.
  Future<void> setMaxVolume() async {
      await setVolume(1.0);
  }
}
