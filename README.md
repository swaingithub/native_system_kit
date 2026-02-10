
# Native System Kit

A production-grade Flutter plugin that exposes advanced OS-level system features using platform channels.

## Features

*   **Background Services**: Persistent foreground services, auto-restart, and background execution.
*   **Alarm & Scheduling**: Exact, repeating, and inexact alarms.
*   **Power Management**: Wake locks, battery optimization, and power state monitoring.
*   **Process Management**: Lifecycle events and process importance.
*   **System Events**: Monitoring screen, connectivity, power, and headset events.

## Installation

Add `native_system_kit` to your `pubspec.yaml`.

```yaml
dependencies:
  native_system_kit:
    path: ./
```

## Setup

### Android

Add the following permissions and service declarations to your `android/src/main/AndroidManifest.xml` (the plugin already includes these, but ensure your app merges them correctly):

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />

<application>
    <service
        android:name="com.example.native_system_kit.NativeSystemKitService"
        android:enabled="true"
        android:exported="false"
        android:foregroundServiceType="dataSync" />

    <receiver android:name="com.example.native_system_kit.AlarmReceiver" android:exported="false" />
</application>
```

### iOS

For Background Tasks, add "Background Modes" capability in Xcode:
*   `Background fetch`
*   `Background processing`

Add identifiers to `Info.plist` for `BGTaskSchedulerPermittedIdentifiers`.

## Usage

### Initialization

```dart
import 'package:native_system_kit/native_system_kit.dart';
```

### Background Service

```dart
// Start a persistent foreground service (Android)
await NativeSystemKit.instance.service.startPersistentService(
  title: "My App Service",
  content: "Running critical tasks...",
);

// Stop the service
await NativeSystemKit.instance.service.stopPersistentService();
```

### Alarm Scheduler

```dart
// Schedule an exact alarm
await NativeSystemKit.instance.alarm.scheduleExact(
  alarmId: "wake_up_1",
  triggerTime: DateTime.now().add(const Duration(hours: 1)),
);
```

### Power Management

```dart
// Acquire a Wake Lock
await NativeSystemKit.instance.power.acquireWakeLock();

// Release
await NativeSystemKit.instance.power.releaseWakeLock();
```

### System Events

```dart
NativeSystemKit.instance.events.eventStream.listen((event) {
  print("System Event: $event");
});
```
