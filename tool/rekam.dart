import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/app.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import '../test/widget_test.dart' show touch, boundary;

void main() {
  testWidgets('Rekam permainan K3', (t) async {
    await t.runAsync(() async {
      for (final family in ['Roboto', 'Ahem']) {
        final loader = FontLoader(family);
        for (final font in ['segoeui', 'segoeuib']) {
          loader.addFont(
            Future.value(
              ByteData.sublistView(
                File('C:/Windows/Fonts/$font.ttf').readAsBytesSync(),
              ),
            ),
          );
        }
        await loader.load();
      }
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    t.view.devicePixelRatio = 3;
    t.view.physicalSize = const Size(1080, 1920);
    addTearDown(t.view.reset);
    final levels = Level.load(
      File('assets/data/levels.json').readAsStringSync(),
    );
    final game = Game(levels, Store(null));
    final dir = Directory('.work/film')..createSync(recursive: true);
    final frames = <String>[];
    final sounds = <int>[];
    int seq = 0;
    Future<void> frame({String? name, int repeat = 1}) async {
      if (repeat > 1 || name != null) {
        await t.runAsync(() async {
          for (final img in t.widgetList<Image>(find.byType(Image))) {
            await precacheImage(img.image, boundary.currentContext!);
          }
        });
        await t.pump();
      }
      await t.runAsync(() async {
        final b =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 3);
        final bytes = (await img.toByteData(
          format: ui.ImageByteFormat.png,
        ))!.buffer.asUint8List();
        final file = 'f${seq++}.png';
        File('${dir.path}/$file').writeAsBytesSync(bytes);
        if (name != null) {
          File('play-store/screenshots/$name.png').writeAsBytesSync(bytes);
        }
        frames.addAll(List.filled(repeat, file));
        img.dispose();
      });
    }

    Future<void> recordWord(Level level, String word, {String? photo}) async {
      Offset pos(String c) => t.getCenter(
        find.byKey(ValueKey('letter-${level.letters.indexOf(c)}')),
      );
      final drag = await t.startGesture(pos(word[0]));
      for (int j = 1; j < word.length; j++) {
        for (int k = 1; k <= 9; k++) {
          await drag.moveTo(
            Offset.lerp(pos(word[j - 1]), pos(word[j]), k / 9)!,
          );
          await t.pump(const Duration(milliseconds: 50));
          await frame();
        }
      }
      await frame(name: photo, repeat: 10);
      sounds.add(frames.length * 50);
      await drag.up();
      for (int k = 0; k < 15; k++) {
        await t.pump(const Duration(milliseconds: 50));
        await frame();
      }
      await t.pumpAndSettle();
    }

    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(game, media: false)),
    );
    await t.pumpAndSettle();
    await frame(name: '08-menu', repeat: 24);
    await touch(t, 'Mulai');
    await frame(repeat: 22);
    await touch(t, 'Level 1');
    await frame(repeat: 10);
    for (final word in levels.first.words) {
      await recordWord(
        levels.first,
        word,
        photo: word == 'ULAT' ? '01-susun-kata' : null,
      );
    }
    await frame(repeat: 23);
    await t.pumpWidget(const SizedBox());
    final second = Game(levels, Store(null));
    for (final level in levels.take(10)) {
      await second.act({'action': 'start', 'level': level.id});
      for (final word in level.words) {
        if (word != 'HUJAN') {
          await second.act({'action': 'word', 'word': word, 'level': level.id});
        }
      }
    }
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(second, media: false)),
    );
    await t.pumpAndSettle();
    await touch(t, 'Mulai');
    await frame(name: '02-peta', repeat: 35);
    await touch(t, 'Level 10');
    await frame(repeat: 10);
    await recordWord(levels[9], 'HUJAN', photo: '03-hujan');
    await frame(name: '04-kartu-pos', repeat: 42);
    await touch(t, 'Mainkan Level 11');
    await touch(t, 'Kembali ke daftar level');
    await t.pumpAndSettle();
    await touch(t, 'Lanjut keluar');
    await frame(name: '05-selat-aurora', repeat: 32);
    await touch(t, 'Beranda');
    await touch(t, 'Profil');
    await touch(t, 'Album kartu pos');
    await frame(name: '06-album', repeat: 32);
    await touch(t, 'Kembali ke Profil');
    await touch(t, 'Simpan');
    await touch(t, 'Hadiah harian');
    await frame(name: '07-harian', repeat: 34);
    await touch(t, 'Kembali');
    await frame(repeat: 38);
    File('.work/film/timeline.txt').writeAsStringSync(frames.join('\n'));
    File('.work/film/sounds.txt').writeAsStringSync(sounds.join('\n'));
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
