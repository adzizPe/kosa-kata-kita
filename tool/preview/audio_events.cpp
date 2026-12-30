// Media Foundation delivers audio events on worker threads. Only our copy of
// the audio plugin's messenger needs this adapter. Leave the SDK and Pub cache
// untouched and keep all event bytes owned until the Flutter thread sends them.
#include <windows.h>
#include <flutter_messenger.h>

#include <memory>
#include <mutex>
#include <queue>
#include <string>
#include <vector>

namespace {
const auto platform_thread = GetCurrentThreadId();
struct AudioEvent {
  std::shared_ptr<FlutterDesktopMessenger> messenger;
  std::string channel;
  std::vector<uint8_t> bytes;
};
std::mutex event_mutex;
std::queue<AudioEvent> events;

bool SendAudioEvent(FlutterDesktopMessengerRef messenger, const char* channel,
                    const uint8_t* bytes, size_t size) {
  if (GetCurrentThreadId() == platform_thread) {
    return FlutterDesktopMessengerSend(messenger, channel, bytes, size);
  }
  auto ref = std::shared_ptr<FlutterDesktopMessenger>(
      FlutterDesktopMessengerAddRef(messenger), FlutterDesktopMessengerRelease);
  std::lock_guard<std::mutex> lock(event_mutex);
  events.push({std::move(ref), channel, {bytes, bytes + size}});
  return PostThreadMessage(platform_thread, WM_APP + 305, 0, 0) != 0;
}
}  // namespace

extern "C" __declspec(dllexport) void FlushAudioEvents() {
  std::queue<AudioEvent> pending;
  {
    std::lock_guard<std::mutex> lock(event_mutex);
    events.swap(pending);
  }
  while (!pending.empty()) {
    const auto& event = pending.front();
    const auto messenger = event.messenger.get();
    if (FlutterDesktopMessengerIsAvailable(messenger)) {
      FlutterDesktopMessengerSend(messenger, event.channel.c_str(),
                                  event.bytes.data(), event.bytes.size());
    }
    pending.pop();
  }
}

// Flutter's non-reply channel is used for event streams.
#define FlutterDesktopMessengerSend SendAudioEvent
#include "core_implementations.cc"
#undef FlutterDesktopMessengerSend
