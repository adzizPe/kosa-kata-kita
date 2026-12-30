#pragma once
#include <flutter/plugin_registry.h>
#include <audioplayers_windows/audioplayers_windows_plugin.h>
#include <video_player_win/video_player_win_plugin_c_api.h>

inline void RegisterPlugins(flutter::PluginRegistry* registry) {
  AudioplayersWindowsPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("AudioplayersWindowsPlugin"));
  VideoPlayerWinPluginCApiRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("VideoPlayerWinPluginCApi"));
}
