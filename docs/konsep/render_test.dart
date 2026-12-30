// Render only. Never loaded by lib/main.dart.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/game/engine.dart';

const output = 'docs/konsep';
const navy = Color(0xff071d49),
    white = Colors.white,
    mint = Color(0xff85ffe6),
    gold = Color(0xffffd45c),
    ink = Color(0xff0c2c51),
    paper = Color(0xfffff6dc);
late ui.Image sea, whale;
late Canvas c;
late Progress progress;
late Level board;
const full = Rect.fromLTWH(0, 0, 400, 856);
const center = Alignment.center;
Paint fill(Color color) => Paint()..color = color;
Paint line(Color color, double width) => fill(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;
void text(
  String str,
  double x,
  double y,
  double size, {
  Color color = white,
  String face = 'Bold',
  double spacing = 0,
  double max = 400,
  bool shadow = false,
  Alignment align = center,
}) {
  final t = TextPainter(
    textDirection: TextDirection.ltr,
    maxLines: 1,
    text: TextSpan(
      text: str,
      style: TextStyle(
        fontFamily: face,
        fontSize: size,
        color: color,
        height: 1.1,
        letterSpacing: spacing,
        shadows: shadow
            ? const [
                Shadow(
                  color: Color(0x99000f44),
                  offset: Offset(0, 2),
                  blurRadius: 3,
                ),
              ]
            : null,
      ),
    ),
  )..layout();
  expect(t.width, lessThanOrEqualTo(max), reason: str);
  final pos = Offset(
    x - t.width * (1 + align.x) / 2,
    y - t.height * (1 + align.y) / 2,
  );
  expect(pos.dx, greaterThanOrEqualTo(-.1), reason: str);
  expect(pos.dx + t.width, lessThanOrEqualTo(400.1), reason: str);
  t.paint(c, pos);
  t.dispose();
}

Paint gradient(Rect r, List<Color> colors) => Paint()
  ..shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
  ).createShader(r);
RRect round(Rect r, double k) => RRect.fromRectAndRadius(r, Radius.circular(k));
void glow(Offset p, double radius, Color color) {
  c.drawCircle(
    p,
    radius,
    Paint()
      ..shader = RadialGradient(
        colors: [color, color.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: p, radius: radius)),
  );
}

void spark(double x, double y, double r, Color color) {
  final path = Path()
    ..moveTo(x, y - r)
    ..quadraticBezierTo(x + r * .08, y - r * .12, x + r * .78, y)
    ..quadraticBezierTo(x + r * .08, y + r * .12, x, y + r)
    ..quadraticBezierTo(x - r * .08, y + r * .12, x - r * .78, y)
    ..quadraticBezierTo(x - r * .08, y - r * .12, x, y - r);
  c.drawPath(path, fill(color));
}

void gem(double x, double y) {
  final points = [
    Offset(x - 11, y - 2),
    Offset(x - 7, y - 8),
    Offset(x + 7, y - 8),
    Offset(x + 11, y - 2),
    Offset(x, y + 10),
  ];
  c.drawPath(Path()..addPolygon(points, true), fill(const Color(0xffffa000)));
  c.drawPath(
    Path()..addPolygon([points[0], points[1], points[2], points[3]], true),
    fill(gold),
  );
  c.drawPath(
    Path()..addPolygon([points[1], Offset(x + 4, y - 2), points[0]], true),
    fill(const Color(0xfffffaac)),
  );
  c.drawPath(
    Path()..addPolygon([
      Offset(x - 5, y - 2),
      Offset(x + 5, y - 2),
      points[4],
    ], true),
    fill(const Color(0xffffe052)),
  );
  c.drawPath(
    Path()..addPolygon([points[3], Offset(x + 5, y - 2), points[4]], true),
    fill(const Color(0xffe77506)),
  );
}

void coin(double x, double y) {
  final p = Offset(x, y);
  c.drawCircle(p, 10, fill(const Color(0xff126e38)));
  c.drawCircle(
    p,
    9.5,
    gradient(Rect.fromCircle(center: p, radius: 9.5), const [
      Color(0xff94ec37),
      Color(0xff12a32b),
    ]),
  );
  c.drawCircle(p, 9.4, line(const Color(0xffbafa64), 1));
  text('K', x, y - .4, 13, face: 'Heavy');
}

void disk(Offset p, double radius, {bool active = false, bool done = false}) {
  final rect = Rect.fromCircle(center: p, radius: radius);
  c.drawCircle(p.translate(0, 4), radius + 1, fill(const Color(0xa0051745)));
  c.drawCircle(
    p.translate(0, 2),
    radius,
    fill(
      active
          ? const Color(0xffbf660d)
          : done
          ? const Color(0xff05616e)
          : const Color(0xff132556),
    ),
  );
  c.drawCircle(
    p,
    radius,
    gradient(
      rect,
      active
          ? const [Color(0xffffffdb), Color(0xffffb323), Color(0xfff88d12)]
          : done
          ? const [Color(0xff77ffed), Color(0xff35dcca), Color(0xff0faaab)]
          : const [Color(0xff376bcc), Color(0xff163d8f), Color(0xff112c70)],
    ),
  );
  c.drawCircle(
    p,
    radius,
    line(
      active
          ? paper
          : done
          ? mint
          : const Color(0xff88beff),
      1.6,
    ),
  );
  c.drawArc(
    rect.deflate(3.3),
    -2.44,
    1.6,
    false,
    line(white.withAlpha(110), 1.5),
  );
}

void bg({double shade = 0}) {
  paintImage(
    canvas: c,
    rect: full,
    image: sea,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.high,
  );
  c.drawRect(
    full,
    gradient(full, [
      const Color(0x42000b3f),
      Colors.transparent,
      navy.withValues(alpha: shade),
    ]),
  );
  for (final (x, y, r) in [
    (58, 145, 4),
    (319, 117, 3),
    (222, 46, 3),
    (22, 193, 2),
    (357, 166, 4),
    (118, 97, 2),
  ]) {
    spark(x.toDouble(), y.toDouble(), r.toDouble(), white.withAlpha(190));
  }
}

void pill(
  String label,
  double x,
  double y,
  double width, {
  double height = 39,
  double size = 14,
}) {
  final shape = round(
    Rect.fromCenter(center: Offset(x, y), width: width, height: height),
    height / 2,
  );
  c.drawRRect(shape.shift(const Offset(0, 2)), fill(navy));
  c.drawRRect(
    shape,
    gradient(shape.outerRect, const [
      Color(0xff3261b4),
      Color(0xff15397f),
      Color(0xff122e69),
    ]),
  );
  c.drawRRect(shape, line(const Color(0xff8dc8ff), 1.4));
  text(label, x, y - 1, size, max: width - 8);
}

void bar(int step) {
  pill(step == 0 ? 'Beranda' : 'Kembali', 58, 55, 84);
  if (step != 2) pill('Pengaturan', 334, 55, 100);
  for (final k in [true, false]) {
    final x = k ? 236.0 : 151.0;
    text(k ? 'Koin K' : 'Diamond', x, 44, 12, color: k ? mint : gold);
    text(
      k ? '${progress.coins}' : '${progress.diamonds}',
      x,
      64,
      18,
      face: 'Heavy',
    );
  }
}

void eyebrow(String s, double y, {Color color = mint}) {
  text(s, 200, y, 12.5, color: color, spacing: 2.25, face: 'Bold', max: 324);
}

void heading(String s, double y, [double size = 35]) {
  text(s, 200, y, size, face: 'Heavy', spacing: -1.25, shadow: true, max: 380);
}

void stageMap() {
  bg(shade: .1);
  bar(0);
  eyebrow('EKSPEDISI  01 / 03', 111);
  heading('Teluk Bintang', 151, 37);
  text(
    '${progress.completed.length} dari 10 level selesai',
    200,
    191,
    16,
    shadow: true,
  );
  const stops = [
    Offset(108, 670),
    Offset(213, 649),
    Offset(296, 599),
    Offset(251, 531),
    Offset(156, 528),
    Offset(84, 475),
    Offset(144, 417),
    Offset(238, 423),
    Offset(300, 370),
    Offset(192, 310),
  ];
  final route = Path()..moveTo(stops[0].dx, stops[0].dy);
  for (int n = 1; n < stops.length; n++) {
    final p0 = stops[math.max(0, n - 2)],
        p1 = stops[n - 1],
        p2 = stops[n],
        p3 = stops[math.min(n + 1, stops.length - 1)];
    final a = p1 + (p2 - p0) / 6, b = p2 - (p3 - p1) / 6;
    route.cubicTo(a.dx, a.dy, b.dx, b.dy, p2.dx, p2.dy);
  }
  for (final metric in route.computeMetrics()) {
    for (double d = 0; d < metric.length; d += 11) {
      c.drawCircle(
        metric.getTangentForOffset(d)!.position,
        2.4,
        fill(d > metric.length - 118 ? gold : mint),
      );
    }
  }
  for (int i = 0; i < stops.length; i++) {
    final p = stops[i], active = i + 1 == progress.unlocked;
    if (active) {
      glow(p, 61, const Color(0x90ffc236));
      c.drawCircle(p, 38, line(const Color(0xcaffdd69), 1.7));
      spark(p.dx - 32, p.dy - 26, 8, paper);
      spark(p.dx + 38, p.dy - 9, 5, white);
    }
    disk(p, active ? 31 : 23, active: active, done: !active);
    text(
      '${i + 1}',
      p.dx,
      p.dy - 1,
      active ? 26 : 19,
      color: active ? const Color(0xff633002) : ink,
      face: 'Heavy',
    );
  }
  final wash = const Rect.fromLTWH(0, 690, 400, 166);
  c.drawRect(
    wash,
    gradient(wash, [navy.withAlpha(0), const Color(0xdd07183f), navy]),
  );
  c.save();
  c.translate(77, 767);
  c.rotate(-.13);
  c.drawRRect(
    round(const Rect.fromLTWH(-47, -30, 96, 67), 5),
    fill(const Color(0x85000329)),
  );
  c.drawRRect(round(const Rect.fromLTWH(-47, -34, 94, 66), 5), fill(paper));
  paintImage(
    canvas: c,
    rect: const Rect.fromLTWH(-43, -30, 86, 54),
    image: whale,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.high,
  );
  c.restore();
  text(
    'Kartu pos pertama',
    146,
    745,
    19,
    face: 'Heavy',
    align: Alignment.centerLeft,
    max: 240,
  );
  text(
    'Selesaikan Level 10 untuk',
    146,
    772,
    15,
    face: 'Normal',
    align: Alignment.centerLeft,
    max: 235,
  );
  text(
    'membuka kartu pos ini.',
    146,
    792,
    15,
    face: 'Normal',
    align: Alignment.centerLeft,
    max: 235,
  );
}

void stagePlay() {
  bg(shade: .33);
  c.drawRect(
    const Rect.fromLTWH(0, 155, 400, 415),
    gradient(const Rect.fromLTWH(0, 155, 400, 415), [
      navy.withAlpha(0),
      navy.withAlpha(70),
      navy.withAlpha(0),
    ]),
  );
  bar(1);
  heading('Level ${board.id}', 119, 33);
  final run = progress.run(board.id);
  final seen = run.visible(board);
  for (int n = 0; n < board.words.length; n++) {
    final rect = round(Rect.fromLTWH(141 + n * 41, 155, 36, 6), 5);
    c.drawRRect(
      rect,
      fill(n < run.found.length ? mint : const Color(0x65091640)),
    );
  }
  text(
    '${run.found.length} dari ${board.words.length} kata',
    200,
    180,
    15,
    shadow: true,
  );
  const step = 51.0;
  for (final entry in board.cells.entries) {
    final p = Offset(
      200 + (entry.key.$1 - (board.width - 1) / 2) * step,
      233 + entry.key.$2 * step,
    );
    final box = Rect.fromCenter(center: p, width: 46, height: 46);
    final tile = round(box, 10);
    final visible = seen.contains(keyOf(entry.key));
    c.drawRRect(
      tile.shift(const Offset(0, 3)),
      fill(visible ? const Color(0xff23a7ad) : const Color(0x70011952)),
    );
    c.drawRRect(
      tile,
      gradient(
        box,
        visible
            ? const [Color(0xffeefffc), Color(0xffadffea)]
            : const [Color(0xff173b75), Color(0xff10275a)],
      ),
    );
    c.drawRRect(tile, line(visible ? white : const Color(0xff98c1e8), 1.6));
    if (visible) {
      text(entry.value, p.dx, p.dy - 1, 25, color: ink, face: 'Heavy');
    }
  }
  const middle = Offset(200, 619);
  final pad = Rect.fromCircle(center: middle, radius: 129);
  c.drawCircle(middle.translate(0, 6), 132, fill(const Color(0xb504173e)));
  c.drawCircle(middle, 133, line(const Color(0x9958dcf3), 1.7));
  c.drawCircle(
    middle,
    128,
    gradient(pad, const [white, Color(0xfffff4d9), Color(0xfff9e2b2)]),
  );
  c.drawCircle(middle, 127, line(white, 3));
  c.drawCircle(middle, 119, line(const Color(0x56c48949), 1.4));
  final points = [
    for (int i = 0; i < board.letters.length; i++)
      middle +
          Offset.fromDirection(
            -math.pi / 2 + i * 2 * math.pi / board.letters.length,
            89,
          ),
  ];
  final selected = Selection();
  for (final letter in board.words.first.split('')) {
    selected.choose(board.letters.indexOf(letter));
  }
  final answer = selected.word(board.letters);
  expect(answer, 'HUJAN');
  final wordBox = round(const Rect.fromLTWH(135, 432, 130, 43), 23);
  c.drawRRect(wordBox.shift(const Offset(0, 3)), fill(const Color(0xffb36108)));
  c.drawRRect(
    wordBox,
    gradient(wordBox.outerRect, const [Color(0xffffeb92), Color(0xffffbd37)]),
  );
  text(answer, 200, 452, 21, color: ink, face: 'Heavy', spacing: 1.5);
  c.drawPath(
    Path()..addPolygon(selected.ids.map((i) => points[i]).toList(), false),
    line(const Color(0xffffbd32), 11)..strokeJoin = StrokeJoin.round,
  );
  for (final (i, p) in points.indexed) {
    if (selected.ids.contains(i)) {
      c.drawCircle(p.translate(0, 2), 23, fill(const Color(0xffec8d0b)));
      c.drawCircle(p, 23, fill(gold));
    }
    text(board.letters[i], p.dx, p.dy - 1, 27, color: ink, face: 'Heavy');
  }
  c.drawCircle(middle, 25, fill(const Color(0xffc9f5ea)));
  c.drawCircle(middle, 25, line(const Color(0xffa0dacf), 1.4));
  text('Acak', 200, 618, 14, color: ink);
  for (final rocket in [true, false]) {
    final p = Offset(rocket ? 57 : 343, 510);
    pill(rocket ? 'Roket' : 'Bantuan', p.dx, p.dy, 82, size: 14);
    final count = p.translate(29, -18);
    c.drawCircle(count, 12, fill(navy));
    c.drawCircle(count, 10.5, fill(gold));
    text(
      rocket ? '${progress.rockets}' : '${progress.hints}',
      count.dx,
      count.dy - .5,
      13,
      face: 'Heavy',
      color: ink,
    );
  }
  text(
    'Lepaskan untuk mengirim kata',
    200,
    797,
    15,
    color: white,
    shadow: true,
  );
}

void stageWin(Json reward) {
  bg(shade: .56);
  bar(2);
  eyebrow('LEVEL 10 SELESAI', 111, color: gold);
  heading('Kartu pos baru!', 154, 36);
  final glowCenter = const Offset(200, 325);
  glow(glowCenter, 230, const Color(0xccff9b5d));
  for (final (x, y, r) in [
    (59, 170, 10),
    (341, 149, 8),
    (32, 104, 4),
    (308, 96, 4),
    (368, 519, 9),
    (50, 489, 8),
  ]) {
    spark(x.toDouble(), y.toDouble(), r.toDouble(), gold);
  }
  c.save();
  c.translate(200, 338);
  c.rotate(-.061);
  const frame = Rect.fromLTWH(-161, -135, 322, 270);
  c.drawShadow(
    Path()..addRRect(round(frame, 10)),
    const Color(0xff03092f),
    14,
    true,
  );
  c.drawRRect(
    round(frame.shift(const Offset(0, 3)), 10),
    fill(const Color(0xffcfbaa0)),
  );
  c.drawRRect(round(frame, 10), fill(paper));
  const picture = Rect.fromLTWH(-152, -126, 304, 202);
  c.save();
  c.clipRRect(round(picture, 5));
  paintImage(
    canvas: c,
    rect: picture,
    image: whale,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.high,
  );
  c.restore();
  c.translate(-161, -135);
  text(
    'Teluk Bintang',
    16,
    240,
    21,
    color: ink,
    face: 'Heavy',
    align: Alignment.centerLeft,
  );
  const stampColor = Color(0xff226776);
  c.save();
  c.translate(273, 222);
  c.rotate(.25);
  c.translate(-273, -222);
  c.drawCircle(const Offset(273, 222), 33, fill(paper.withAlpha(204)));
  c.drawCircle(const Offset(273, 222), 31, line(stampColor, 1.8));
  c.drawCircle(const Offset(273, 222), 27.5, line(stampColor, .9));
  text('K3', 273, 217, 18, face: 'Heavy', color: stampColor);
  text('01 / 03', 273, 233, 10, color: stampColor);
  for (int n = 0; n < 3; n++) {
    final y = 216 + n * 6.0;
    c.drawPath(
      Path()
        ..moveTo(198, y)
        ..cubicTo(211, y - 7, 219, y + 6, 229, y)
        ..quadraticBezierTo(237, y - 4, 246, y),
      line(stampColor, 1.2),
    );
  }
  c.restore();
  c.restore();
  text('Kartu pos pertama tersimpan di Profil.', 200, 522, 16, shadow: true);
  final top = const Rect.fromLTWH(0, 550, 400, 120);
  c.drawRect(
    top,
    gradient(top, [navy.withAlpha(0), navy.withAlpha(60), navy.withAlpha(0)]),
  );
  eyebrow('HADIAH LEVEL 10', 584);
  gem(72, 630);
  text(
    '+${reward['diamonds']} Diamond',
    144,
    629,
    16.5,
    max: 112,
    face: 'Heavy',
  );
  coin(238, 630);
  text('+${reward['coins']} Koin K', 296, 629, 16.5, max: 83, face: 'Heavy');
  text(
    'Hadiah sudah masuk ke saldo.',
    200,
    668,
    14,
    face: 'Normal',
    color: const Color(0xffd0e5ff),
  );
  final start = round(const Rect.fromLTWH(54, 732, 292, 64), 36);
  c.drawRRect(start.shift(const Offset(0, 5)), fill(const Color(0xff035241)));
  c.drawRRect(
    start,
    gradient(start.outerRect, const [
      Color(0xff95f44c),
      Color(0xff32c835),
      Color(0xff099728),
    ]),
  );
  c.drawRRect(start, line(const Color(0xffc6ffa3), 2));
  c.drawRRect(start.deflate(4), line(const Color(0x62ffffff), 1.5));
  text(
    'Mainkan Level ${progress.unlocked}',
    200,
    762,
    21,
    face: 'Heavy',
    shadow: true,
  );
}

Future<void> save(
  ui.Picture picture,
  String name,
  int width,
  int height,
  double scale,
) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..scale(scale);
  canvas.drawPicture(picture);
  final scene = rec.endRecording();
  final result = await scene.toImage(
    (width * scale).round(),
    (height * scale).round(),
  );
  final data = await result.toByteData(format: ui.ImageByteFormat.png);
  File('$output/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  result.dispose();
  scene.dispose();
}

Future<ui.Image> load(String filename) async {
  final codec = await ui.instantiateImageCodec(
    File('assets/expedition/$filename.png').readAsBytesSync(),
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Ekspedisi K3 menggunakan data level dan hadiah dari permainan',
    () async {
      for (final (name, file) in [
        ('Heavy', 'seguibl'),
        ('Bold', 'segoeuib'),
        ('Normal', 'segoeui'),
      ]) {
        final font = FontLoader(name);
        font.addFont(
          Future.value(
            ByteData.sublistView(
              File('C:/Windows/Fonts/$file.ttf').readAsBytesSync(),
            ),
          ),
        );
        await font.load();
      }
      sea = await load('samudra');
      whale = await load('paus');
      final levels = Level.load(
        File('assets/data/levels.json').readAsStringSync(),
      );
      progress = Progress(levels, practice: true);
      board = levels[9];
      Json action(String name, int id, [String word = '']) => progress.apply({
        'action': name,
        'level': id,
        'word': word,
      }, practice: true);
      progress.apply({'action': 'buy', 'product': 'rockets'}, practice: true);
      for (final l in levels.take(9)) {
        action('start', l.id);
        for (final w in l.words) {
          action('word', l.id, w);
        }
      }
      expect(
        [
          progress.unlocked,
          progress.diamonds,
          progress.coins,
          progress.hints,
          progress.rockets,
        ],
        [10, 180, 5, 3, 5],
      );
      final pictures = <ui.Picture>[];
      void render(void Function() stage) {
        final rec = ui.PictureRecorder();
        c = Canvas(rec)..clipRect(full);
        stage();
        pictures.add(rec.endRecording());
      }

      render(stageMap);
      action('start', 10);
      action('word', 10, 'HAJI');
      action('word', 10, 'JAUH');
      expect(progress.run(10).found.length, 2);
      render(stagePlay);
      final result = action('word', 10, 'HUJAN');
      expect(result['complete'], true);
      expect(
        [progress.unlocked, progress.diamonds, progress.coins],
        [11, 200, 10],
      );
      render(() => stageWin(result['reward']));
      for (final (i, picture) in pictures.indexed) {
        await save(
          picture,
          ['01-peta', '02-bermain', '03-kartu-pos'][i],
          400,
          856,
          2,
        );
      }
      final rec = ui.PictureRecorder();
      c = Canvas(rec);
      c.drawRect(
        const Rect.fromLTWH(0, 0, 1264, 888),
        fill(const Color(0xff030d28)),
      );
      for (final (i, picture) in pictures.indexed) {
        c.save();
        c.translate(16 + i * 416, 16);
        c.clipRRect(round(full, 28), doAntiAlias: true);
        c.drawPicture(picture);
        c.restore();
      }
      final sheet = rec.endRecording();
      await save(sheet, 'ekspedisi-kata', 1264, 888, 1);
      for (final picture in [...pictures, sheet]) {
        picture.dispose();
      }
      sea.dispose();
      whale.dispose();
    },
  );
}
