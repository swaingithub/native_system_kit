
import Flutter
import UIKit
import BackgroundTasks
import UserNotifications
import AVFoundation

public class NativeSystemKitPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  var eventSink: FlutterEventSink?
  var lifecycleSink: FlutterEventSink?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "native_system_kit", binaryMessenger: registrar.messenger())
    let instance = NativeSystemKitPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    let eventChannel = FlutterEventChannel(name: "native_system_kit/events", binaryMessenger: registrar.messenger())
    eventChannel.setStreamHandler(instance)
    
    // Lifecycle channel setup if needed
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method.hasPrefix("service.") {
      handleServiceMethod(call, result: result)
    } else if call.method.hasPrefix("alarm.") {
      handleAlarmMethod(call, result: result)
    } else if call.method.hasPrefix("power.") {
      handlePowerMethod(call, result: result)
    } else if call.method.hasPrefix("process.") {
      handleProcessMethod(call, result: result)
    } else {
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleServiceMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "service.startPersistentService":
      beginBackgroundKeepAlive()
      result(nil)
    case "service.stopPersistentService":
      endBackgroundKeepAlive()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private var bgTask: UIBackgroundTaskIdentifier = .invalid

  private func beginBackgroundKeepAlive() {
      if bgTask != .invalid {
          return
      }
      bgTask = UIApplication.shared.beginBackgroundTask(withName: "NativeSystemKitKeepAlive") {
          self.endBackgroundKeepAlive()
      }
  }

  private func endBackgroundKeepAlive() {
      if bgTask != .invalid {
          UIApplication.shared.endBackgroundTask(bgTask)
          bgTask = .invalid
      }
  }

  private func handleAlarmMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "alarm.scheduleExact":
      guard let args = call.arguments as? [String: Any],
            let alarmId = args["alarmId"] as? String,
            let triggerTime = args["triggerTime"] as? Int64 else {
         result(FlutterError(code: "INVALID_ARGS", message: "Missing args", details: nil))
         return
      }
      
      let content = UNMutableNotificationContent()
      content.title = "Alarm"
      content.body = "Time to wake up!"
      content.sound = UNNotificationSound.default
      
      let triggerDate = Date(timeIntervalSince1970: TimeInterval(triggerTime / 1000))
      let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: triggerDate)
      let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
      
      let request = UNNotificationRequest(identifier: alarmId, content: content, trigger: trigger)
      UNUserNotificationCenter.current().add(request) { error in
        if let error = error {
           result(FlutterError(code: "ALARM_ERROR", message: error.localizedDescription, details: nil))
        } else {
           result(nil)
        }
      }
      
    case "alarm.cancel":
      guard let args = call.arguments as? [String: Any],
            let alarmId = args["alarmId"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Missing alarmId", details: nil))
          return
      }
      UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alarmId])
      UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [alarmId])
      result(nil)
      
    case "alarm.requestExactAlarmPermission":
        // iOS requires user notification permission for alerts/sounds
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            result(granted)
        }

    default:
        result(FlutterMethodNotImplemented)
    }
  }

  private func handlePowerMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "power.acquireWakeLock":
        UIApplication.shared.isIdleTimerDisabled = true
        result(nil)
    case "power.releaseWakeLock":
        UIApplication.shared.isIdleTimerDisabled = false
        result(nil)
    case "power.isBatterySaverEnabled":
        result(ProcessInfo.processInfo.isLowPowerModeEnabled)
    default:
        result(FlutterMethodNotImplemented)
    }
  }

  private func handleProcessMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "process.isProcessImportant":
        result(UIApplication.shared.applicationState == .active)
    case "process.wasRestartedAfterCrash":
        // Detecting genuine crash restart is complex on iOS without persistent marker file
        result(false) 
    default:
        result(FlutterMethodNotImplemented)
    }
  }

  private func handleHardwareMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      switch call.method {
      case "hardware.setFlashlight":
          guard let args = call.arguments as? [String: Any],
                let enabled = args["enabled"] as? Bool else {
              result(FlutterError(code: "INVALID_ARGS", message: "Missing enabled arg", details: nil))
              return
          }
          guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else {
              result(FlutterError(code: "UNSUPPORTED", message: "No torch available", details: nil))
              return
          }
          do {
              try device.lockForConfiguration()
              device.torchMode = enabled ? .on : .off
              device.unlockForConfiguration()
              result(nil)
          } catch {
              result(FlutterError(code: "CAMERA_ERROR", message: error.localizedDescription, details: nil))
          }
      case "hardware.setBrightness":
          guard let args = call.arguments as? [String: Any],
                let brightness = args["brightness"] as? Double else {
              result(FlutterError(code: "INVALID_ARGS", message: "Missing brightness arg", details: nil))
              return
          }
          UIScreen.main.brightness = CGFloat(brightness)
          result(nil)
      case "hardware.getBrightness":
          result(UIScreen.main.brightness)
      case "hardware.setVolume":
           // Volume control on iOS is restrictive. usually done via MPVolumeView.
           // Setting system volume programmatically is deprecated/discouraged.
           result(FlutterMethodNotImplemented)
      case "hardware.getVolume":
           result(AVAudioSession.sharedInstance().outputVolume)
      default:
          result(FlutterMethodNotImplemented)
      }
  }

  private func handleInfoMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
      switch call.method {
      case "info.getTotalDiskSpace":
          let fileURL = URL(fileURLWithPath: NSHomeDirectory())
          do {
              let values = try fileURL.resourceValues(forKeys: [.volumeTotalCapacityKey])
              if let capacity = values.volumeTotalCapacity {
                  result(capacity)
              } else {
                  result(0)
              }
          } catch {
              result(0)
          }
      case "info.getFreeDiskSpace":
          let fileURL = URL(fileURLWithPath: NSHomeDirectory())
          do {
              let values = try fileURL.resourceValues(forKeys: [.volumeAvailableCapacityKey])
              if let capacity = values.volumeAvailableCapacity {
                  result(capacity)
              } else {
                  result(0)
              }
          } catch {
              result(0)
          }
      case "info.getTotalRam":
          result(ProcessInfo.processInfo.physicalMemory)
      case "info.getFreeRam":
          // iOS doesn't easily expose 'free' RAM in the same way due to jetsam/memory compression.
          // Returning -1 or implementing complex host_statistics logic.
          result(0)
      case "info.isDeviceRooted":
          // Simple jailbreak checks
          let isJailbroken = FileManager.default.fileExists(atPath: "/bin/bash") ||
                             FileManager.default.fileExists(atPath: "/Applications/Cydia.app") ||
                             FileManager.default.fileExists(atPath: "/private/var/lib/apt")
          result(isJailbroken)
      default:
          result(FlutterMethodNotImplemented)
      }
  }

  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    UIDevice.current.isBatteryMonitoringEnabled = true
    NotificationCenter.default.addObserver(self, selector: #selector(batteryStateDidChange), name: UIDevice.batteryStateDidChangeNotification, object: nil)
    NotificationCenter.default.addObserver(self, selector: #selector(batteryLevelDidChange), name: UIDevice.batteryLevelDidChangeNotification, object: nil)
    
    // Brightness
    NotificationCenter.default.addObserver(self, selector: #selector(brightnessDidChange), name: UIScreen.brightnessDidChangeNotification, object: nil)
    
    // Volume
    do {
        try AVAudioSession.sharedInstance().setActive(true)
        AVAudioSession.sharedInstance().addObserver(self, forKeyPath: "outputVolume", options: [.new], context: nil)
    } catch {
        print("Failed to activate audio session")
    }
    
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(self)
    // Remove KVO
    AVAudioSession.sharedInstance().removeObserver(self, forKeyPath: "outputVolume")
    eventSink = nil
    return nil
  }
  
  public override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
      if keyPath == "outputVolume" {
          // Send the same string expected by Dart (reusing the Android constant for simplicity or needing a unified constant)
          // The Dart code checks for "android.media.VOLUME_CHANGED_ACTION"
          eventSink?("android.media.VOLUME_CHANGED_ACTION")
      }
  }

  @objc func brightnessDidChange(_ notification: Notification) {
      eventSink?("BRIGHTNESS_CHANGED")
  }

  @objc func batteryStateDidChange(_ notification: Notification) {
    // Map state to string
    eventSink?("BatteryStateChanged")
  }
  
  @objc func batteryLevelDidChange(_ notification: Notification) {
      eventSink?("BatteryLevelChanged")
  }
}
