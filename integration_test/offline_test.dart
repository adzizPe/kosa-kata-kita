import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kosa_kata_kita/main.dart' as app;
import 'package:kosa_kata_kita/widgets/art.dart';
import 'package:video_player/video_player.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Menu lokal, video, dialog dan level pertama', (t) async {
    app.main();
    final menu = find.byKey(const ValueKey('Mulai'));
    for (int i = 0; i < 100 && menu.evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(menu, findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    final player = t.widget<VideoPlayer>(find.byType(VideoPlayer)).controller;
    expect(player.value.isLooping, true);
    expect(player.value.volume, 0);
    final at = player.value.position;
    await t.pump(const Duration(milliseconds: 700));
    expect(player.value.position, isNot(at));
    await t.tap(find.byKey(const ValueKey('Pengaturan')));
    await t.pump(const Duration(milliseconds: 500));
    expect(player.value.isPlaying, false);
    await t.tap(find.byKey(const ValueKey('Tutup')));
    await t.pump(const Duration(milliseconds: 500));
    expect(player.value.isPlaying, true);
    await t.tap(menu);
    await t.pumpAndSettle();
    await t.tap(
      find
          .byWidgetPredicate(
            (w) => w is Press && w.tap != null && w.label.startsWith('Level '),
          )
          .first,
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('letter-0')), findsOneWidget);
  });
}
