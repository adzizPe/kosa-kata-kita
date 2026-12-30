import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/services/media.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'video_test.dart' show Decoder;

void main() {
  testWidgets(
    'HP dengan memori terbatas tidak membuka dekoder menu atau kemenangan',
    (t) async {
      const channel = MethodChannel('k3/device');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final old = VideoPlayerPlatform.instance;
      final fake = Decoder();
      var requests = 0;
      VideoPlayerPlatform.instance = fake;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'lightMode');
        requests++;
        return true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        VideoPlayerPlatform.instance = old;
      });
      for (final victory in [false, true]) {
        await t.pumpWidget(
          MaterialApp(
            home: LoopArt(key: ValueKey(victory), victory: victory),
          ),
        );
        await t.pumpAndSettle();
        expect(fake.assets, isEmpty);
        expect(find.byType(Image), findsOneWidget);
      }
      expect(requests, 1);
    },
  );
}
