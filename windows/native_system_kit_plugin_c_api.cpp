#include "include/native_system_kit/native_system_kit_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "native_system_kit_plugin.h"

void NativeSystemKitPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  native_system_kit::NativeSystemKitPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
