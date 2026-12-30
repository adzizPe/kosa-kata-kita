#include "flutter_window.h"

#include <algorithm>

extern "C" __declspec(dllimport) void FlushAudioEvents();

// Only the Windows host window lives here. Flutter renders and runs K3.
int APIENTRY wWinMain(HINSTANCE, HINSTANCE, wchar_t*, int) {
  constexpr auto title = L"K3  |  Pratinjau lokal";
  if (const auto existing = FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", title)) {
    if (IsIconic(existing)) ShowWindow(existing, SW_RESTORE);
    SetForegroundWindow(existing);
    return 0;
  }
  CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  RECT area{};
  SystemParametersInfoW(SPI_GETWORKAREA, 0, &area, 0);
  const auto dpi = FlutterDesktopGetDpiForMonitor(
      MonitorFromPoint({0, 0}, MONITOR_DEFAULTTOPRIMARY));
  const double scale = dpi / 96.0;
  const int height = std::min(844, int((area.bottom - area.top) / scale) - 64);
  const int width = std::max(320, height * 390 / 844);
  RECT frame{0, 0, LONG(width * scale), LONG(height * scale)};
  AdjustWindowRectExForDpi(&frame, WS_OVERLAPPEDWINDOW, false, 0, dpi);
  const int w = (frame.right - frame.left) / scale;
  const int h = (frame.bottom - frame.top) / scale;
  const int x = std::max(0, int((area.right + area.left) / scale - w) / 2);
  const int y = std::max(0, int((area.bottom + area.top) / scale - h) / 2);
  {
    flutter::DartProject project(L"data");
    FlutterWindow window(project);
    if (!window.Create(title, {unsigned(x), unsigned(y)}, {unsigned(w), unsigned(h)})) {
      return EXIT_FAILURE;
    }
    window.SetQuitOnClose(true);
    MSG message{};
    while (GetMessage(&message, nullptr, 0, 0) > 0) {
      if (!message.hwnd && message.message == WM_APP + 305) {
        FlushAudioEvents();
        continue;
      }
      TranslateMessage(&message);
      DispatchMessage(&message);
    }
  }
  CoUninitialize();
  return EXIT_SUCCESS;
}
