
package com.example.native_system_kit

import android.app.ActivityManager
import android.app.AlarmManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.ComponentCallbacks2
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.Configuration
import android.os.Build
import android.os.PowerManager
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import android.app.Activity

/** NativeSystemKitPlugin */
class NativeSystemKitPlugin: FlutterPlugin, MethodCallHandler, ComponentCallbacks2, ActivityAware {
  private lateinit var channel : MethodChannel
  private lateinit var eventChannel : EventChannel
  private lateinit var lifecycleChannel : EventChannel
  private lateinit var context: Context
  private var activity: Activity? = null
  private var wakeLock: PowerManager.WakeLock? = null
  private var lifecycleSink: EventChannel.EventSink? = null

  override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    context = flutterPluginBinding.applicationContext
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "native_system_kit")
    channel.setMethodCallHandler(this)

    eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "native_system_kit/events")
    eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
      private var receiver: BroadcastReceiver? = null
      private var brightnessObserver: android.database.ContentObserver? = null

      override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        receiver = createSystemEventReceiver(events)
        val filter = IntentFilter().apply {
          addAction(Intent.ACTION_SCREEN_ON)
          addAction(Intent.ACTION_SCREEN_OFF)
          addAction(Intent.ACTION_POWER_CONNECTED)
          addAction(Intent.ACTION_POWER_DISCONNECTED)
          addAction(Intent.ACTION_HEADSET_PLUG)
          addAction(Intent.ACTION_TIME_CHANGED)
          addAction(Intent.ACTION_TIMEZONE_CHANGED)
          addAction("android.media.VOLUME_CHANGED_ACTION")
        }
        context.registerReceiver(receiver, filter)
        
        brightnessObserver = object : android.database.ContentObserver(android.os.Handler(android.os.Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                events?.success("BRIGHTNESS_CHANGED")
            }
        }
        context.contentResolver.registerContentObserver(
            android.provider.Settings.System.getUriFor(android.provider.Settings.System.SCREEN_BRIGHTNESS),
            false,
            brightnessObserver!!
        )
      }
      override fun onCancel(arguments: Any?) {
        context.unregisterReceiver(receiver)
        if (brightnessObserver != null) {
            context.contentResolver.unregisterContentObserver(brightnessObserver!!)
            brightnessObserver = null
        }
        receiver = null
      }
    })

    lifecycleChannel = EventChannel(flutterPluginBinding.binaryMessenger, "native_system_kit/lifecycle")
    lifecycleChannel.setStreamHandler(object : EventChannel.StreamHandler {
       override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
           lifecycleSink = events
           context.registerComponentCallbacks(this@NativeSystemKitPlugin)
       }
       override fun onCancel(arguments: Any?) {
           context.unregisterComponentCallbacks(this@NativeSystemKitPlugin)
           lifecycleSink = null
       }
    })
  }

  // ActivityAware Implementation
  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
      activity = binding.activity
  }

  override fun onDetachedFromActivityForConfigChanges() {
      activity = null
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
      activity = binding.activity
  }

  override fun onDetachedFromActivity() {
      activity = null
  }

  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    when {
      call.method.startsWith("service.") -> handleServiceMethod(call, result)
      call.method.startsWith("alarm.") -> handleAlarmMethod(call, result)
      call.method.startsWith("power.") -> handlePowerMethod(call, result)
      call.method.startsWith("process.") -> handleProcessMethod(call, result)
      call.method.startsWith("hardware.") -> handleHardwareMethod(call, result)
      call.method.startsWith("info.") -> handleInfoMethod(call, result)
      else -> result.notImplemented()
    }
  }

  private fun handleServiceMethod(call: MethodCall, result: Result) {
    when (call.method) {
      "service.startPersistentService" -> {
        val title = call.argument<String>("title") ?: "Service"
        val content = call.argument<String>("content") ?: "Running"
        val intent = Intent(context, NativeSystemKitService::class.java).apply {
          action = NativeSystemKitService.ACTION_START
          putExtra("title", title)
          putExtra("content", content)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
          context.startForegroundService(intent)
        } else {
          context.startService(intent)
        }
        result.success(null)
      }
      "service.stopPersistentService" -> {
        val intent = Intent(context, NativeSystemKitService::class.java)
        context.stopService(intent)
        result.success(null)
      }
      else -> result.notImplemented()
    }
  }

  private fun handleAlarmMethod(call: MethodCall, result: Result) {
    val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    when (call.method) {
      "alarm.scheduleExact" -> {
        val alarmId = call.argument<String>("alarmId")?.hashCode() ?: 0
        val triggerTime = call.argument<Long>("triggerTime") ?: 0L
        
        val intent = Intent(context, AlarmReceiver::class.java).apply {
           putExtra("alarmId", call.argument<String>("alarmId"))
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context, alarmId, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (!alarmManager.canScheduleExactAlarms()) {
                 result.error("PERMISSION_DENIED", "Schedule exact alarm permission not granted", null)
                 return
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
        } else {
            alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
        }
        result.success(null)
      }
       "alarm.cancel" -> {
           // similar logic to cancel
           result.success(null)
       }
       "alarm.requestExactAlarmPermission" -> {
           if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
               if (!alarmManager.canScheduleExactAlarms()) {
                   val intent = Intent(android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
                   intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                   context.startActivity(intent)
                   result.success(false) 
               } else {
                   result.success(true)
               }
           } else {
               result.success(true)
           }
       }
      else -> result.notImplemented()
    }
  }

  private fun handlePowerMethod(call: MethodCall, result: Result) {
     val powerManager = context.getSystemService(Context.POWER_SERVICE) as PowerManager
     when (call.method) {
       "power.acquireWakeLock" -> {
         if (wakeLock == null) {
           wakeLock = powerManager.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "NativeSystemKit:WakeLock")
         }
         val timeout = call.argument<Int>("timeout")?.toLong()
         if (timeout != null) {
            wakeLock?.acquire(timeout)
         } else {
            wakeLock?.acquire()
         }
         result.success(null)
       }
       "power.releaseWakeLock" -> {
         if (wakeLock?.isHeld == true) {
            wakeLock?.release()
         }
         result.success(null)
       }
       "power.isBatterySaverEnabled" -> {
         result.success(powerManager.isPowerSaveMode)
       }
       "power.requestIgnoreBatteryOptimizations" -> {
          // Requires intent launching, usually done from Activity (requires ActivityAware)
          result.success(null) 
       }
       else -> result.notImplemented()
     }
  }


  // ... (previous handlers)

  private fun handleHardwareMethod(call: MethodCall, result: Result) {
      when (call.method) {
          "hardware.setFlashlight" -> {
              val enabled = call.argument<Boolean>("enabled") ?: false
              try {
                  val cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as android.hardware.camera2.CameraManager
                  val cameraId = cameraManager.cameraIdList[0] // Usually back camera
                  if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                      cameraManager.setTorchMode(cameraId, enabled)
                      result.success(null)
                  } else {
                      result.error("UNSUPPORTED", "Torch mode not supported on this version", null)
                  }
              } catch (e: Exception) {
                  result.error("CAMERA_ERROR", e.message, null)
              }
          }
          "hardware.setBrightness" -> {
              if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !android.provider.Settings.System.canWrite(context)) {
                  val intent = Intent(android.provider.Settings.ACTION_MANAGE_WRITE_SETTINGS)
                  intent.data = android.net.Uri.parse("package:" + context.packageName)
                  intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                  context.startActivity(intent)
                  result.error("PERMISSION_DENIED", "Write settings permission needed for system brightness", null)
              } else {
                  val brightness = call.argument<Double>("brightness") ?: 0.5
                  val sysBrightness = (brightness * 255).toInt().coerceIn(0, 255)
                  android.provider.Settings.System.putInt(context.contentResolver, android.provider.Settings.System.SCREEN_BRIGHTNESS, sysBrightness)
                  result.success(null)
              }
          }
          "hardware.getBrightness" -> {
               try {
                   val sysBrightness = android.provider.Settings.System.getInt(context.contentResolver, android.provider.Settings.System.SCREEN_BRIGHTNESS)
                   result.success(sysBrightness / 255.0)
               } catch (e: Exception) {
                   result.error("SETTINGS_ERROR", e.message, null)
               }
          }
          "hardware.setVolume" -> {
               val volume = call.argument<Double>("volume") ?: 0.5
               val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
               val maxVolume = audioManager.getStreamMaxVolume(android.media.AudioManager.STREAM_MUSIC)
               val targetVolume = (volume * maxVolume).toInt()
               audioManager.setStreamVolume(android.media.AudioManager.STREAM_MUSIC, targetVolume, 0)
               result.success(null)
          }
           "hardware.getVolume" -> {
               val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
               val currentVolume = audioManager.getStreamVolume(android.media.AudioManager.STREAM_MUSIC)
               val maxVolume = audioManager.getStreamMaxVolume(android.media.AudioManager.STREAM_MUSIC)
               result.success(currentVolume.toDouble() / maxVolume)
           }
          else -> result.notImplemented()
      }
  }
  
  private fun handleInfoMethod(call: MethodCall, result: Result) {
      when (call.method) {
          "info.getTotalDiskSpace" -> {
              val stat = android.os.StatFs(android.os.Environment.getDataDirectory().path)
              result.success(stat.totalBytes)
          }
          "info.getFreeDiskSpace" -> {
               val stat = android.os.StatFs(android.os.Environment.getDataDirectory().path)
               result.success(stat.availableBytes)
          }
          "info.getTotalRam" -> {
              val actManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
              val memInfo = ActivityManager.MemoryInfo()
              actManager.getMemoryInfo(memInfo)
              result.success(memInfo.totalMem)
          }
          "info.getFreeRam" -> {
              val actManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
              val memInfo = ActivityManager.MemoryInfo()
              actManager.getMemoryInfo(memInfo)
              result.success(memInfo.availMem)
          }
          "info.isDeviceRooted" -> {
              // Simple check
              val isRooted = java.io.File("/system/app/Superuser.apk").exists() || 
                             java.io.File("/system/xbin/su").exists() || 
                             java.io.File("/system/bin/su").exists()
              result.success(isRooted)
          }
          else -> result.notImplemented()
      }
  }

  private fun handleProcessMethod(call: MethodCall, result: Result) {
      when (call.method) {
          "process.isProcessImportant" -> {
              val appProcessInfo = ActivityManager.RunningAppProcessInfo()
              ActivityManager.getMyMemoryState(appProcessInfo)
              result.success(appProcessInfo.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND)
          }
          "process.wasRestartedAfterCrash" -> {
             if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                 val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                 val exitReasons = am.getHistoricalProcessExitReasons(null, 0, 1)
                 if (exitReasons.isNotEmpty()) {
                     val reason = exitReasons[0].reason
                     result.success(reason == 4) // REASON_CRASH_NATIVE = 5, REASON_CRASH = 4
                 } else {
                     result.success(false)
                 }
             } else {
                 result.success(false)
             }
          }
          else -> result.notImplemented()
      }
  }

  private fun createSystemEventReceiver(events: EventChannel.EventSink?): BroadcastReceiver {
      return object : BroadcastReceiver() {
          override fun onReceive(context: Context?, intent: Intent?) {
              events?.success(intent?.action)
          }
      }
  }

  // ComponentCallbacks2 implementation
  override fun onTrimMemory(level: Int) {
      lifecycleSink?.success("TRIM_MEMORY:$level")
  }

  override fun onConfigurationChanged(newConfig: Configuration) {
      // Handle config changes if needed
  }

  override fun onLowMemory() {
      lifecycleSink?.success("LOW_MEMORY")
  }

  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
    eventChannel.setStreamHandler(null)
    lifecycleChannel.setStreamHandler(null)
  }
}

class VolumeReceiver : BroadcastReceiver() {
    private var events: EventChannel.EventSink? = null
    
    fun setEvents(events: EventChannel.EventSink?) {
        this.events = events
    }

    override fun onReceive(context: Context, intent: Intent) {
        events?.success(intent.action)
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Handle alarm trigger - ideally call back to Dart via background isolate/engine
    }
}
