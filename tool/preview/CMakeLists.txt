cmake_minimum_required(VERSION 3.20)
project(K3Preview LANGUAGES CXX)

# Use the installed Flutter runner template, without changing the Android project
# or requiring Windows developer mode for plugin symlinks.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY_RELEASE "${PREVIEW}/runtime")
set(RUNNER "${SDK}/packages/flutter_tools/templates/app/windows.tmpl/runner")
set(WRAPPER "${PREVIEW}/runtime/cpp_client_wrapper")
add_compile_definitions(UNICODE _UNICODE NOMINMAX)
add_compile_options(/utf-8)

add_library(flutter_host STATIC
  "${WRAPPER}/core_implementations.cc"
  "${WRAPPER}/standard_codec.cc"
  "${WRAPPER}/plugin_registrar.cc"
  "${WRAPPER}/flutter_engine.cc"
  "${WRAPPER}/flutter_view_controller.cc")
target_include_directories(flutter_host PUBLIC "${WRAPPER}/include" "${PREVIEW}/runtime")
target_link_libraries(flutter_host PUBLIC "${PREVIEW}/runtime/flutter_windows.dll.lib")

# Build the plugin sources already pinned by pubspec.lock. WIL headers come
# from the verified local archive instead of two separate NuGet installations.
add_library(k3_audio SHARED audio_events.cpp
  "${AUDIO}/audioplayers_windows_plugin.cpp" "${AUDIO}/audio_player.cpp"
  "${AUDIO}/MediaEngineExtension.cpp" "${AUDIO}/MediaEngineWrapper.cpp")
target_include_directories(k3_audio PRIVATE "${WRAPPER}")
add_library(k3_video SHARED
  "${VIDEO}/video_player_win_plugin.cpp" "${VIDEO}/video_player_win_plugin_c_api.cpp"
  "${VIDEO}/my_grabber_player.cpp" "${VIDEO}/my_http_bytestream.cpp")
foreach(plugin IN ITEMS k3_audio k3_video)
  target_include_directories(${plugin} PRIVATE "${PREVIEW}/wil/include")
  target_compile_definitions(${plugin} PRIVATE FLUTTER_PLUGIN_IMPL)
  target_link_libraries(${plugin} PRIVATE flutter_host mfplat windowsapp shlwapi)
endforeach()

add_executable(K3Preview WIN32 runner.cpp "${RUNNER}/win32_window.cpp"
  "${RUNNER}/flutter_window.cpp" "${RUNNER}/runner.exe.manifest")
target_include_directories(K3Preview PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}" "${RUNNER}"
  "${AUDIO}/include" "${VIDEO}/include")
target_link_libraries(K3Preview PRIVATE flutter_host k3_audio k3_video dwmapi)
