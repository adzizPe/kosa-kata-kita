import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/services/media.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class Decoder extends VideoPlayerPlatform {
  final assets = <String>[];
  bool playing = false, loop = false;
  double volume = 1;
  int closed = 0;
  bool error = false;
  @override
  Future<void> init() async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    assets.add(options.dataSource.asset!);
    return assets.length;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    final controller = StreamController<VideoEvent>(onCancel: () async {});
    if (error) {
      controller.addError(PlatformException(code: 'video', message: 'decode'));
    } else {
      controller.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          size: const Size(1080, 2400),
          duration: const Duration(seconds: 12),
        ),
      );
    }
    return controller.stream;
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {
    loop = looping;
  }

  @override
  Future<void> setVolume(int playerId, double v) async {
    volume = v;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> play(int playerId) async {
    playing = true;
  }

  @override
  Future<void> pause(int playerId) async {
    playing = false;
  }

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> dispose(int playerId) async {
    closed++;
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

void main() {
  testWidgets(
    'Autoplay, mute, loop, pause, resume, dispose dan poster gerak dikurangi',
    (t) async {
      final old = VideoPlayerPlatform.instance;
      final fake = Decoder();
      VideoPlayerPlatform.instance = fake;
      addTearDown(() {
        VideoPlayerPlatform.instance = old;
      });
      Future<void> view({
        bool active = true,
        bool reduce = false,
        bool victory = false,
      }) async {
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: LoopArt(
                key: ValueKey(victory),
                active: active,
                victory: victory,
              ),
            ),
          ),
        );
        await t.pump(const Duration(milliseconds: 20));
        await t.pump(const Duration(milliseconds: 20));
      }

      await view(reduce: true);
      expect(fake.assets, isEmpty);
      await view();
      expect(fake.assets.single, endsWith('1080x2400_60fps.mp4'));
      expect(fake.playing, true);
      expect(fake.loop, true);
      expect(fake.volume, 0);
      await view(active: false);
      expect(fake.playing, false);
      await view();
      expect(fake.playing, true);
      expect(fake.assets.length, 1);
      await view(victory: true);
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(fake.closed, 1);
      expect(fake.assets.last, endsWith('selamat-level-k3.mp4'));
      await view(victory: true, reduce: true);
      expect(fake.playing, false);
      expect(find.byType(VideoPlayer), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(milliseconds: 200));
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump();
      expect(fake.closed, 2);
      fake.error = true;
      await view();
      expect(find.byType(VideoPlayer), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump();
    },
  );
}
