//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <native_system_kit/native_system_kit_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) native_system_kit_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "NativeSystemKitPlugin");
  native_system_kit_plugin_register_with_registrar(native_system_kit_registrar);
}
