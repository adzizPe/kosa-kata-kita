import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/app.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/account.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/game/expedition.dart';
import 'package:kosa_kata_kita/widgets/art.dart';
import '../tool/preview/expedition.dart';

Finder button(String label) =>
    find.byWidgetPredicate((w) => w is Press && w.label == label);
Future<void> touch(WidgetTester t, String label) async {
  final matches = button(label);
  expect(matches, findsWidgets, reason: label);
  final target = matches.last;
  if (target.hitTestable().evaluate().isEmpty) await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<void> trace(
  WidgetTester t,
  List<int> path, {
  ui.PointerDeviceKind kind = ui.PointerDeviceKind.touch,
}) async {
  Offset pos(int i) => t.getCenter(find.byKey(ValueKey('letter-$i')));
  final g = await t.startGesture(pos(path.first), kind: kind);
  for (final i in path.skip(1)) {
    await g.moveTo(pos(i));
    await t.pump();
  }
  await g.up();
  if (kind == ui.PointerDeviceKind.mouse) await g.removePointer();
  await t.pumpAndSettle();
}

const capture = bool.fromEnvironment('CAPTURE');

class _PlayTest extends PlayUpdates {
  bool? result;
  int launches = 0;
  @override
  Future<bool?> available() async => result;
  @override
  Future<bool> open() async {
    launches++;
    return false;
  }
}

final boundary = GlobalKey();
Future<void> shot(WidgetTester t, String id) async {
  final buttons = find.byWidgetPredicate(
    (w) => w is Press || w is ButtonStyleButton,
  );
  expect(
    find.descendant(
      of: buttons,
      matching: find.byWidgetPredicate((w) => w is Icon),
    ),
    findsNothing,
    reason: id,
  );
  final labels = find.descendant(of: buttons, matching: find.byType(Text));
  for (final text in t.widgetList<Text>(labels)) {
    expect(text.data, matches(RegExp(r'^[a-zA-Z0-9 ]+$')), reason: id);
  }
  expect(find.byType(IconButton), findsNothing, reason: id);
  if (!capture) return;
  await t.runAsync(() async {
    for (final image in t.widgetList<Image>(find.byType(Image))) {
      await precacheImage(image.image, boundary.currentContext!);
    }
  });
  await t.pumpAndSettle();
  await t.runAsync(() async {
    final b =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final picture = await b.toImage(pixelRatio: 1);
    final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('.work/screens')..createSync(recursive: true);
    File('${dir.path}/$id.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    picture.dispose();
    if (id == '50-kartu') {
      File('${dir.path}/$id.png').copySync('docs/konsep/$id.png');
    }
    if (id == '390-paus') {
      await expeditionPreview(dir, [
        'teluk',
        'hujan',
        'paus',
      ], 'ekspedisi-live');
    }
    if (id == '390-bab50') {
      await expeditionPreview(dir, ['bab2', 'bab50', 'harian'], 'bab-harian');
    }
    if (id == '807-confirm') {
      await expeditionPreview(
        dir,
        ['806-spend', '807-confirm', '806-spin-gift'],
        'spin-807',
        prefix: '',
      );
    }
    if (id == '806-settings') {
      await expeditionPreview(
        dir,
        ['806-menu', '806-mahkota', '806-spin'],
        'menu-806',
        prefix: '',
      );
    }
    if (id == '390-diambil') {
      await expeditionPreview(dir, ['absen', 'harian', 'diambil'], 'absen');
    }
  });
}

/// Place the three actual widget captures side by side, at their native size.
Future<void> expeditionPreview(
  Directory dir,
  List<String> names,
  String output, {
  String prefix = '390-',
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawColor(const Color(0xff030d28), BlendMode.src);
  for (final (i, name) in names.indexed) {
    final codec = await ui.instantiateImageCodec(
      File('${dir.path}/$prefix$name.png').readAsBytesSync(),
    );
    final frame = await codec.getNextFrame();
    canvas.drawImage(frame.image, Offset(14 + i * 404.0, 14), Paint());
    frame.image.dispose();
    codec.dispose();
  }
  final picture = recorder.endRecording();
  final sheet = await picture.toImage(1226, 872);
  final png = await sheet.toByteData(format: ui.ImageByteFormat.png);
  File('docs/konsep/$output.png').writeAsBytesSync(png!.buffer.asUint8List());
  sheet.dispose();
  picture.dispose();
}

Future<void> loadPreviewFonts() async {
  if (capture) {
    for (final family in ['Roboto', 'Ahem']) {
      final loader = FontLoader(family);
      for (final file in ['segoeui', 'segoeuib']) {
        loader.addFont(
          Future.value(
            ByteData.sublistView(
              File('C:/Windows/Fonts/$file.ttf').readAsBytesSync(),
            ),
          ),
        );
      }
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  setUpAll(loadPreviewFonts);
  testWidgets(
    'Pembaruan wajib mengikuti ketersediaan Play dan tidak bisa ditutup',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final play = _PlayTest();
      final game = Game(levels, Store(null));
      await t.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(useMaterial3: true),
            home: Universe(game, false, updates: play),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(button('Mulai'), findsOneWidget);
      play.result = true;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(button('Mulai'), findsNothing);
      expect(find.text('Pembaruan wajib'), findsOneWidget);
      await shot(t, 'update-wajib');
      await t.binding.handlePopRoute();
      await t.tapAt(const Offset(5, 10));
      await t.pumpAndSettle();
      expect(button('Perbarui sekarang'), findsOneWidget);
      play.result = null;
      t.view.physicalSize = const Size(320, 480);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await touch(t, 'Perbarui sekarang');
      expect(play.launches, 1);
      expect(find.textContaining('belum bisa dibuka'), findsOneWidget);
      expect(button('Mulai'), findsNothing);
      play.result = false;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(button('Mulai'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Album menampilkan 50 kartu pos', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1200, 2040);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Material(
            color: const Color(0xff030d28),
            child: Column(
              children: [
                for (int row = 0; row < 10; row++)
                  Expanded(
                    child: Row(
                      children: [
                        for (final e in Expedition.values.skip(row * 5).take(5))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Postcard(e),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(Postcard), findsNWidgets(50));
    await shot(t, '50-kartu');
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'Pratinjau Windows menerima seretan mouse dan keyboard',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 656);
      addTearDown(t.view.reset);
      final game = Game(levels, Store(null));
      await t.pumpWidget(K3App(game, media: false));
      await t.pumpAndSettle();
      await touch(t, 'Mulai');
      await touch(t, 'Level 1');
      await trace(t, [0, 1, 2, 3], kind: ui.PointerDeviceKind.mouse);
      expect(game.p.run(1).found, contains('LAUT'));
      for (final key in [
        LogicalKeyboardKey.keyU,
        LogicalKeyboardKey.keyL,
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyT,
      ]) {
        await t.sendKeyEvent(key, character: key.keyLabel.toLowerCase());
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(game.p.run(1).found, contains('ULAT'));
      await trace(t, [3, 2, 1], kind: ui.PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 650));
      await t.pumpAndSettle();
      await touch(t, 'Klik selanjutnya');
      expect(find.text('Level 2'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'Menu tanpa tombol rangkap, kontrol aman dari takik dan bilah sistem',
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final (w, h, top, bottom) in [
        (320, 568, 24, 24),
        (360, 640, 24, 24),
        (360, 800, 40, 24),
        (390, 844, 47, 34),
        (412, 915, 38, 20),
        (360, 900, 44, 34),
        (800, 1280, 26, 24),
      ]) {
        t.view.physicalSize = Size(w.toDouble(), h.toDouble());
        t.view.padding = FakeViewPadding(
          top: top.toDouble(),
          bottom: bottom.toDouble(),
        );
        final game = Game(levels, Store(null));
        await t.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: K3App(game, media: false, key: ValueKey(w * 10000 + h)),
          ),
        );
        await t.pumpAndSettle();
        expect(button('Info dan privasi'), findsNothing);
        for (final label in [
          'Pengaturan',
          'Roda hadiah',
          'Hadiah harian',
          'Profil',
          'Mulai',
          'Diamond, 100',
          'Koin K, 5',
        ]) {
          final target = button(label);
          expect(target, findsOneWidget);
          final r = t.getRect(target);
          final why = '$label pada ${w}x$h $r';
          expect(r.width, greaterThanOrEqualTo(47.99), reason: why);
          expect(r.height, greaterThanOrEqualTo(47.99), reason: why);
          expect(r.left, greaterThanOrEqualTo(-.01), reason: why);
          expect(r.right, lessThanOrEqualTo(w + .01), reason: why);
          expect(r.top, greaterThanOrEqualTo(top - .01), reason: why);
          expect(r.bottom, lessThanOrEqualTo(h - bottom + .01), reason: why);
          expect(target.hitTestable(), findsOneWidget, reason: why);
        }
        await shot(t, 'hp-${w}x$h');
        await t.pumpWidget(const SizedBox());
      }
    },
  );
  for (final size in [
    const Size(390, 844),
    const Size(320, 568),
    const Size(1080, 2400),
    const Size(800, 1280),
  ]) {
    testWidgets('Main, seret, simpan dan navigasi $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      if (size.width == 320) {
        t.platformDispatcher.textScaleFactorTestValue = 1.6;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final store = Store(null), game = Game(levels, store);
      await t.pumpWidget(
        RepaintBoundary(key: boundary, child: K3App(game, media: false)),
      );
      await t.pumpAndSettle();
      final prefix = size.width.toInt();
      await shot(t, '$prefix-menu');
      final hold = await t.startGesture(t.getCenter(button('Pengaturan')));
      await t.pump(const Duration(milliseconds: 180));
      await t.pump(const Duration(milliseconds: 100));
      await shot(t, '$prefix-pressed');
      await hold.cancel();
      await t.pumpAndSettle();
      if (prefix == 390 || prefix == 320) {
        await touch(t, 'Profil');
        await shot(t, '$prefix-profil');
        expect(button('Info dan privasi'), findsNothing);
        expect(find.text('Info'), findsNothing);
        await t.enterText(find.byType(TextField), 'Awan');
        await touch(t, 'Simpan');
        expect(game.p.name, 'Awan');
        await touch(t, 'Roda hadiah');
        await shot(t, '$prefix-spin');
        await touch(t, 'Tutup');
        await touch(t, 'Diamond, 100');
        await shot(t, '$prefix-koleksi');
        await touch(t, 'Tutup');
        await touch(t, 'Pengaturan');
        expect(find.text('Privasi'), findsNothing);
        await shot(t, '$prefix-settings');
        await touch(t, 'Data dan izin');
        expect(find.text('Penggunaan data'), findsOneWidget);
        await touch(t, 'Tutup');
        await touch(t, 'SFX aktif');
        expect(game.sound, false);
        expect(button('SFX mati'), findsOneWidget);
        await touch(t, 'Musik aktif');
        expect(game.music, false);
        expect(find.text('Mati'), findsNothing);
        await shot(t, '$prefix-senyap');
        await touch(t, 'Musik mati');
        expect(game.music, true);
        await touch(t, 'Dapatkan satu bantuan');
        await shot(t, '$prefix-bantuan');
        await touch(t, 'Kembali ke pengaturan');
        await touch(t, 'Toko');
        await shot(t, '$prefix-shop');
        await touch(t, 'Beli Koin K');
        await shot(t, '$prefix-packs');
        await touch(t, 'Kembali');
        for (final MapEntry(key: product, value: item) in products.entries) {
          await touch(t, 'Beli ${item.$1}');
          await shot(t, '$prefix-${product == 'rockets' ? 'roket' : product}');
          await touch(t, 'Kembali ke Toko');
        }
        await touch(t, 'Lihat Paket Mahkota');
        await shot(t, '$prefix-mahkota');
        await touch(t, 'Kembali ke Toko');
        await touch(t, 'Kembali ke pengaturan');
        await touch(t, 'Tutup');
      }
      await touch(t, 'Mulai');
      await shot(t, '$prefix-levels');
      await touch(t, 'Level 1');
      await shot(t, '$prefix-play');
      if (prefix == 390) {
        await touch(t, 'Pengaturan');
        await shot(t, '$prefix-game-settings');
        await touch(t, 'Tutup');
      }
      await trace(t, [0, 1, 2, 3]);
      expect(game.p.run(1).found, contains('LAUT'));
      await trace(t, [0, 1, 2, 3]);
      expect(find.text('Kata sudah ditemukan'), findsOneWidget);
      await trace(t, [0, 3]);
      expect(find.text('Belum tepat. Coba lagi.'), findsOneWidget);
      await touch(t, 'Bantuan, 3');
      expect(game.p.hints, 2);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await shot(t, '$prefix-keluar');
      await touch(t, 'Batal keluar');
      await touch(t, 'Kembali ke daftar level');
      await touch(t, 'Lanjut keluar');
      expect(Game(levels, store).p.run(1).found, contains('LAUT'));
      expect(find.text('LANJUT'), findsNothing);
      expect(find.text('MAIN'), findsNothing);
      await touch(t, 'Level 1');
      await trace(t, [2, 0, 1, 3]);
      await trace(t, [3, 2, 1]);
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(game.p.unlocked, 2);
      expect(find.text('+5'), findsOneWidget);
      await shot(t, '$prefix-victory');
      await touch(t, 'Klik selanjutnya');
      expect(find.text('Level 2'), findsOneWidget);
      await touch(t, 'Acak huruf');
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
  for (final width in [320, 390]) {
    testWidgets(
      'Ekspedisi Level 10 dengan kartu, geser, album dan replay $width',
      (t) async {
        final compact = width == 320;
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width.toDouble(), compact ? 568 : 844);
        t.view.padding = FakeViewPadding(
          top: compact ? 24 : 42,
          bottom: compact ? 24 : 28,
        );
        addTearDown(t.view.reset);
        if (compact) {
          t.platformDispatcher.textScaleFactorTestValue = 1.6;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        }
        final game = await expeditionPreviewGame(levels);
        final store = game.store;
        expect(store.directory, isNull);
        expect([game.p.diamonds, game.p.coins, game.p.rockets], [45, 5, 5]);
        await t.pumpWidget(
          RepaintBoundary(key: boundary, child: K3App(game, media: false)),
        );
        await t.pumpAndSettle();
        await touch(t, 'Mulai');
        expect(find.text('9 dari 10 level selesai'), findsOneWidget);
        expect(button('Diamond, 45'), findsNothing);
        expect(find.byType(Sprite), findsAtLeastNWidgets(4));
        await shot(t, '$width-teluk');
        await touch(t, 'Level 10');
        final ids = 'HUJAN'.split('').map(levels[9].letters.indexOf).toList();
        Offset coord(int i) => t.getCenter(find.byKey(ValueKey('letter-$i')));
        final g = await t.startGesture(coord(ids.first));
        for (final i in ids.skip(1)) {
          await g.moveTo(coord(i));
        }
        await t.pumpAndSettle();
        expect(find.text('2 dari 3 kata'), findsOneWidget);
        expect(find.text('HUJAN'), findsOneWidget);
        await shot(t, '$width-hujan');
        await g.up();
        await t.pumpAndSettle();
        await t.pump(const Duration(milliseconds: 600));
        await t.pumpAndSettle();
        expect(find.text('Kartu pos baru!'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('+5'), findsOneWidget);
        expect(
          [game.p.diamonds, game.p.coins, Expedition.collected(game.p)],
          [50, 8, 1],
        );
        await shot(t, '$width-paus');
        await touch(t, 'Mainkan Level 11');
        expect(find.text('Level 11'), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await touch(t, 'Lanjut keluar');
        expect(find.text('Selat Aurora'), findsOneWidget);
        await shot(t, '$width-selat');
        await t.drag(
          find.byType(PageView),
          const Offset(310, 0),
          kind: compact
              ? ui.PointerDeviceKind.touch
              : ui.PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        expect(find.text('Teluk Bintang'), findsOneWidget);
        await touch(t, 'Level 10, selesai');
        for (var n = 5; n > 2; n--) {
          await touch(t, 'Roket, $n');
        }
        expect(find.text('Kartu pos baru!'), findsNothing);
        expect(
          [game.p.diamonds, game.p.coins, Expedition.collected(game.p)],
          [50, 8, 1],
        );
        await touch(t, 'Pilih Level');
        expect(find.text('Teluk Bintang'), findsOneWidget);
        await touch(t, 'Beranda');
        await touch(t, 'Profil');
        await t.enterText(find.byType(TextField), 'Nara');
        await touch(t, 'Album kartu pos');
        expect(find.text('1 dari 50 kartu pos'), findsOneWidget);
        await shot(t, '$width-album');
        await touch(t, 'Kembali ke Profil');
        expect(find.text('Nara'), findsOneWidget);
        await touch(t, 'Simpan');
        expect(Expedition.collected(Game(levels, store).p), 1);
        game.local('guest');
        expect(Expedition.collected(game.p), 0);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets('Progres lama dan penyelesaian Level 20 lewat akun simulasi', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final store = Store(null), game = Game(levels, store);
    final server = Progress(levels, practice: true)
      ..completed.addAll(List.generate(19, (i) => i + 1));
    final level = levels[19];
    server.run(20).found.addAll(level.words.skip(1));
    Json state() => {
      'protocol': 1,
      'serverNow': 500000,
      'userId': 'tester',
      'progress': server.toJson()..remove('economy'),
      'economy': server.toJson()['economy'],
    };
    game.sync = Sync('tester', store, (path, [op]) async {
      if (path == 'state') return state();
      final result = server.apply(op!, practice: true);
      return {...result, 'state': state()};
    }, levels);
    await game.act();
    expect(Expedition.collected(game.p), 1);
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(game, media: false)),
    );
    await t.pumpAndSettle();
    await touch(t, 'Mulai');
    expect(find.text('Selat Aurora'), findsOneWidget);
    await touch(t, 'Level 20');
    final indices = List.generate(level.letters.length, (i) => i);
    await trace(t, [
      for (final ch in level.words.first.split(''))
        indices.removeAt(indices.indexWhere((i) => level.letters[i] == ch)),
    ]);
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(Expedition.collected(game.p), 2);
    expect(find.text('Kartu pos baru!'), findsOneWidget);
    await shot(t, '390-pari');
    await touch(t, 'Kembali ke daftar level');
    expect(find.text('Selat Aurora'), findsOneWidget);
    await t.drag(find.byType(PageView), const Offset(-330, 0));
    await t.pumpAndSettle();
    expect(find.text('Pulau Fajar'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Ganti foto hanya tersedia jika Chibi sudah dimiliki', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    final game = Game(levels, Store(null));
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(game, media: false)),
    );
    await t.pumpAndSettle();
    await touch(t, 'Profil');
    expect(button('Ganti foto'), findsNothing);
    await touch(t, 'Tutup');
    game.p.chibi = true;
    await t.pump(const Duration(milliseconds: 300));
    await touch(t, 'Profil');
    await touch(t, 'Ganti foto');
    await shot(t, '320-foto');
    await touch(t, 'Simpan');
    expect(game.p.avatar, 'chibi');
    await t.pump(const Duration(milliseconds: 300));
    await touch(t, 'Profil');
    await touch(t, 'Ganti foto');
    await touch(t, 'Simpan');
    expect(game.p.avatar, 'K');
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Mahkota tanpa login menampilkan tanda klaim sekali per hari', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final game = Game(levels, Store(null));
    final time = DateTime.utc(2027, 1, 1, 9);
    var claimed = false;
    final server = Progress(levels)
      ..hints = 0
      ..coins = 5
      ..daily.visit(time);
    Json sample() => {
      'protocol': 1,
      'userId': 'install',
      'serverNow': time.millisecondsSinceEpoch,
      'progress': {...server.toJson(), 'device': true, 'chapters': 0},
      'daily': server.daily.toJson(),
      'economy': {
        ...server.toJson()['economy'] as Json,
        'adUntil': 0,
        'freeSpin': true,
        'crownUntil': time.add(const Duration(days: 7)).millisecondsSinceEpoch,
        if (claimed) 'lastCrown': server.daily.day,
      },
      'spinRewards': [
        for (final (i, s) in sectors.indexed)
          {
            'amount': s.$2,
            'kind': s.$1,
            'weight': [9, 4, 46, 36, 4, 1][i],
          },
      ],
    };
    game.sync = Sync(
      'install',
      game.store,
      (path, [op]) async {
        if (path == 'state') return sample();
        expect(op?['action'], 'crown-daily');
        expect(claimed, false);
        claimed = true;
        server.diamonds += 150;
        server.rockets += 20;
        return {'claimed': true, 'state': sample()};
      },
      levels,
      device: true,
    );
    await game.act();
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(game, media: false)),
    );
    await t.pumpAndSettle();
    await shot(t, '806-menu');
    expect(find.byKey(const ValueKey('badge-crown')), findsOneWidget);
    final crown = button('Mahkota mingguan');
    final initial = t.getCenter(crown);
    await t.drag(crown, const Offset(310, 100));
    await t.pumpAndSettle();
    expect(t.getCenter(crown).dx, greaterThan(initial.dx + 180));
    expect(game.store.read('crown-position'), isNotNull);
    await shot(t, '806-drag');
    await touch(t, 'Mahkota mingguan');
    await shot(t, '806-mahkota');
    await touch(t, 'Ambil hadiah');
    expect(find.text('Hadiah Mahkota'), findsOneWidget);
    await shot(t, '806-crown-gift');
    await touch(t, 'Oke');
    expect(find.byKey(const ValueKey('badge-crown')), findsNothing);
    expect([game.p.diamonds, game.p.rockets], [250, 20]);
    await touch(t, 'Kembali');
    await touch(t, 'Roda hadiah');
    await shot(t, '806-spin');
    await touch(t, 'Tutup');
    await touch(t, 'Pengaturan');
    await shot(t, '806-settings');
    await touch(t, 'Tutup');
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(K3App(game, media: false));
    await t.pumpAndSettle();
    expect(t.getCenter(crown).dx, greaterThan(initial.dx + 180));
    game.sync!.state!['economy']['crownUntil'] = 0;
    await touch(t, 'Pengaturan');
    await touch(t, 'Tutup');
    expect(crown, findsNothing);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Pembelian, roket, level akhir dan progres tanpa login', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final game = Game(levels, Store(null));
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: K3App(game, media: false)),
    );
    await t.pumpAndSettle();
    expect(button('Mahkota mingguan'), findsNothing);
    await shot(t, '806-default');
    await touch(t, 'Pengaturan');
    await touch(t, 'Toko');
    await touch(t, 'Beli 5 Roket');
    await touch(t, 'Beli');
    expect([game.p.diamonds, game.p.rockets], [0, 5]);
    expect(find.text('Pembelian berhasil'), findsOneWidget);
    expect(find.text('5 Roket'), findsOneWidget);
    await shot(t, '806-purchase');
    await touch(t, 'Oke');
    await touch(t, 'Kembali ke pengaturan');
    await touch(t, 'Tutup');
    await touch(t, 'Mulai');
    await touch(t, 'Level 1');
    await touch(t, 'Roket, 5');
    expect(game.p.run(1).found, {'LAUT'});
    await touch(t, 'Kembali ke daftar level');
    await touch(t, 'Lanjut keluar');
    await touch(t, 'Beranda');
    await touch(t, 'Profil');
    expect(button('Info dan privasi'), findsNothing);
    expect(find.textContaining('tamu'), findsNothing);
    await touch(t, 'Tutup');
    expect(game.p.run(1).found, {'LAUT'});
    expect(game.p.rockets, 4);
    game.p.completed.addAll(List.generate(499, (i) => i + 1));
    game.p.rockets = levels.last.words.length;
    await touch(t, 'Mulai');
    await shot(t, '390-pulau');
    await touch(t, 'Level 500');
    for (int count = levels.last.words.length; count > 0; count--) {
      await touch(t, 'Roket, $count');
    }
    expect(game.p.completed.length, 500);
    expect(button('Pilih Level'), findsNothing);
    expect(find.textContaining('Level 501'), findsNothing);
    expect(find.text('HADIAH LEVEL 500'), findsOneWidget);
    await shot(t, '390-penyu');
    await touch(t, 'Lihat album');
    await shot(t, '390-lengkap');
    expect(find.text('50 dari 50 kartu pos'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Ujung Samudra'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Spin dari server, label harga, animasi dan batal tanpa debit kedua',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final store = Store(null), game = Game(levels, Store(null));
      var actions = 0;
      Json sample() {
        final p = Progress(levels, practice: true)
          ..diamonds = 100 + actions * 25
          ..coins = actions > 1 ? 3 : 5;
        return {
          'protocol': 1,
          'serverNow': 500000,
          'userId': 'tester',
          'progress': p.toJson()..remove('economy'),
          'economy': <String, dynamic>{
            ...p.toJson()['economy'] as Json,
            'freeSpin': actions == 0,
            'freeSpinAt': 86900000,
            'adFree': false,
            'crownUntil': 0,
          },
          'billing': {'ready': false},
          'spinRewards': [
            for (final (index, value) in sectors.indexed)
              {
                'amount': value.$2,
                'kind': value.$1,
                'weight': [9, 4, 46, 36, 4, 1][index],
              },
          ],
        };
      }

      game.sync = Sync('tester', store, (path, [op]) async {
        if (path == 'state') return sample();
        expect(op?['action'], 'spin');
        actions++;
        return {
          'state': sample(),
          'index': 1,
          'prize': {'kind': 'diamonds', 'amount': 25},
          'free': actions == 1,
        };
      }, levels);
      await game.act();
      await t.pumpWidget(
        RepaintBoundary(key: boundary, child: K3App(game, media: false)),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('badge-spin')), findsOneWidget);
      await shot(t, '390-spin-ready');
      await touch(t, 'Roda hadiah');
      await touch(t, 'Putar Gratis');
      await t.pump(const Duration(milliseconds: 3500));
      await t.pumpAndSettle();
      expect(actions, 1);
      expect(game.p.diamonds, 125);
      expect(find.text('Hadiah putaran'), findsOneWidget);
      expect(find.text('25 Diamond'), findsOneWidget);
      await shot(t, '806-spin-gift');
      await touch(t, 'Oke');
      await shot(t, '806-spend');
      expect(
        t.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns % 1,
        closeTo(5 / 6, 1e-6),
      );
      await t.tap(button('Gunakan 2 Koin K'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
      expect(find.textContaining('46%'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('Putaran tambahan'), findsNothing);
      expect(find.textContaining('Hubungkan internet'), findsNothing);
      await shot(t, '807-confirm');
      await t.tap(find.text('Batal'));
      await t.pumpAndSettle();
      expect(actions, 1);
      expect(game.p.coins, 5);
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await touch(t, 'Gunakan 2 Koin K');
      await shot(t, '806-compact');
      await touch(t, 'Gunakan 2 Koin K');
      await t.pump(const Duration(milliseconds: 3500));
      await t.pumpAndSettle();
      expect(actions, 2);
      expect(game.p.coins, 3);
      expect(game.p.diamonds, 150);
      await touch(t, 'Oke');
      await touch(t, 'Tutup');
      await t.pumpWidget(const SizedBox());
    },
  );
  for (final width in [320, 390]) {
    testWidgets('Hadiah, panah bab dan kunci level $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width.toDouble(), width == 320 ? 568 : 844);
      addTearDown(t.view.reset);
      if (width == 320) {
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        t.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final game = Game(levels, Store(null));
      await t.pumpWidget(
        RepaintBoundary(key: boundary, child: K3App(game, media: false)),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('badge-daily')), findsOneWidget);
      expect(find.byKey(const ValueKey('badge-spin')), findsNothing);
      expect(find.text('Hadiah harian'), findsNothing);
      await shot(t, '$width-absen');
      await touch(t, 'Hadiah harian');
      expect(find.byKey(const ValueKey('badge-daily-gift')), findsOneWidget);
      await shot(t, '$width-harian');
      await touch(t, 'Ambil');
      expect(game.p.hints, 4);
      expect(find.byKey(const ValueKey('badge-daily')), findsNothing);
      expect(button('Ambil'), findsNothing);
      await touch(t, 'Kembali');
      await touch(t, 'Hadiah harian');
      expect(find.text('Hadiah hari ini sudah diambil'), findsOneWidget);
      expect(find.text('Diambil'), findsOneWidget);
      expect(find.byKey(const ValueKey('badge-daily-gift')), findsNothing);
      await shot(t, '$width-diambil');
      await touch(t, 'Kembali');
      await touch(t, 'Mulai');
      expect(button('Bab sebelumnya'), findsNothing);
      await touch(t, 'Bab berikutnya');
      expect(find.text('Selat Aurora'), findsOneWidget);
      expect(t.widget<Press>(button('Level 11, terkunci')).tap, isNull);
      await touch(t, 'Level 11, terkunci');
      expect(game.p.unlocked, 1);
      await shot(t, '$width-bab2');
      await touch(t, 'Bab sebelumnya');
      await touch(t, 'Level 1');
      await touch(t, 'Roket, 0');
      expect(find.text('Satu Roket membuka satu kata.'), findsOneWidget);
      await shot(t, '$width-roket-iklan');
      await touch(t, 'Kembali');
      await trace(t, [0, 1, 2, 3]);
      expect(find.text('LAUT'), findsOneWidget);
      expect(find.textContaining('✓'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      if (width == 390) {
        final last = Game(levels, Store(null));
        last.p.completed.addAll(List.generate(499, (i) => i + 1));
        await t.pumpWidget(
          RepaintBoundary(key: boundary, child: K3App(last, media: false)),
        );
        await t.pumpAndSettle();
        await touch(t, 'Mulai');
        expect(button('Level 500'), findsOneWidget);
        await shot(t, '390-bab50');
        await t.pumpWidget(const SizedBox.shrink());
      }
    });
  }
  testWidgets('Semua 50 bab dapat dilihat. Level tetap terbuka berurutan', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    final game = Game(levels, Store(null));
    await t.pumpWidget(K3App(game, media: false));
    await t.pumpAndSettle();
    await touch(t, 'Mulai');
    for (final e in Expedition.values) {
      if (e.index > 0) await touch(t, 'Bab berikutnya');
      expect(find.text(e.title), findsOneWidget);
      for (int id = e.first; id <= e.last; id++) {
        final label = id == 1 ? 'Level 1' : 'Level $id, terkunci';
        final press = t.widget<Press>(button(label));
        expect(press.tap == null, id != 1, reason: label);
        expect(button(label).hitTestable(), findsOneWidget, reason: label);
      }
    }
    expect(button('Bab berikutnya'), findsNothing);
    expect(find.textContaining('501'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
    '2263 jawaban lewat gesture dari Level 1 hingga 500 tanpa jaringan',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      final game = Game(levels, Store(null));
      await t.pumpWidget(K3App(game, media: false));
      await t.pumpAndSettle();
      await touch(t, 'Mulai');
      await touch(t, 'Level 1');
      int answers = 0;
      for (final level in levels) {
        expect(find.text('Level ${level.id}'), findsOneWidget);
        for (final word in level.words) {
          final free = List.generate(level.letters.length, (i) => i);
          final path = <int>[];
          for (final c in word.split('')) {
            final index = free.firstWhere((i) => level.letters[i] == c);
            free.remove(index);
            path.add(index);
          }
          await trace(t, path);
          expect(
            game.p.run(level.id).found,
            contains(word),
            reason: 'Level ${level.id}',
          );
          answers++;
        }
        await t.pump(const Duration(milliseconds: 600));
        await t.pumpAndSettle();
        expect(game.p.completed.length, level.id);
        await touch(
          t,
          level.id == 500
              ? 'Lihat album'
              : level.id % 10 == 0
              ? 'Mainkan Level ${level.id + 1}'
              : 'Klik selanjutnya',
        );
      }
      expect(answers, 2263);
      expect(Expedition.collected(game.p), 50);
      expect(game.p.unlocked, 500);
      expect(game.p.diamonds, 2600);
      await t.pumpWidget(const SizedBox());
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
