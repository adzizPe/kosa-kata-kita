part of '../app.dart';

// Each chapter has an art direction, skyline and palette. The same scene
// becomes a tall backdrop behind the game and a wide print in the album.
Color _accent(Expedition e) => e.index < 3
    ? _mint
    : HSVColor.fromAHSV(1, (e.index * 137.508 + 42) % 360, .39, 1).toColor();

class _Landscape extends CustomPainter {
  final Expedition e;
  final bool background;
  const _Landscape(this.e, {this.background = false});
  @override
  bool shouldRepaint(_Landscape old) =>
      old.e != e || old.background != background;
  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final i = e.index;
    final random = Random(i * 1243);
    double r() => random.nextDouble();
    const motifs = [
      0,
      0,
      0,
      0,
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      1,
      0,
      4,
      7,
      2,
      8,
      6,
      3,
      7,
      9,
      8,
      5,
      4,
      2,
      0,
      3,
      6,
      1,
      7,
      4,
      2,
      5,
      9,
      8,
      3,
      0,
      6,
      5,
      2,
      0,
      7,
      9,
      1,
      4,
      3,
      8,
      6,
    ];
    final motif = motifs[i];
    final hue = (i * 137.508 + 42) % 360;
    Color hsv(double shift, double s, double v) =>
        HSVColor.fromAHSV(1, (hue + shift) % 360, s, v).toColor();
    final sky = hsv(25, .74, .53), glow = hsv(-18, .52, 1);
    final sea = hsv(60, .78, .57), ink = hsv(82, .84, .20);
    const light = Color(0xfffff4cb);
    final p = Paint();
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 600);
    final h = size.height * 600 / size.width;
    final horizon = h * (background ? .263 : .54) + 20 * sin(i.toDouble());
    void gradient(double a, double b, List<Color> colors) {
      final rect = Rect.fromLTRB(0, a, 600, b);
      c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(rect),
      );
    }

    void dot(double x, double y, double rad, Color color) =>
        c.drawCircle(Offset(x, y), rad, p..color = color);
    void shape(Path path, Color color) => c.drawPath(path, p..color = color);
    void line(
      double x,
      double y,
      double u,
      double v,
      double width,
      Color color,
    ) {
      c.drawLine(
        Offset(x, y),
        Offset(u, v),
        p
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    gradient(0, horizon + 1, [const Color(0xff07123b), sky, glow]);
    for (int n = 0; n < 100; n++) {
      final x = 600 * r(), y = horizon * r();
      dot(x, y, .45 + r(), light.withAlpha(60 + random.nextInt(150)));
      if (n % 15 == 0) {
        line(x - 3, y, x + 3, y, 1, light);
        line(x, y - 4, x, y + 4, 1, light);
      }
    }
    final sx = 110 + 380 * r(),
        sy = horizon - 58 - 54 * r(),
        radius = 27 + 35 * r();
    for (int ring = 4; ring > 0; ring--) {
      dot(sx, sy, radius + ring * 13, light.withAlpha(18));
    }
    dot(sx, sy, radius, light);
    if (motif == 7 || motif == 1) {
      dot(sx + radius * .36, sy - radius * .28, radius * .88, sky);
    }
    if (motif == 6 || motif == 9) {
      for (var k = 0; k < 5; k++) {
        final path = Path()
          ..moveTo(0, sy - 40 + k * 7)
          ..cubicTo(180, sy - 145, 360, sy + 110, 600, sy - 96 + k * 10);
        c.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = hsv(40.0 * k, .56, 1).withAlpha(128),
        );
      }
    }
    for (int layer = 0; layer < 3; layer++) {
      final hills = Path()..moveTo(0, horizon + 1);
      for (double x = 0; x <= 620; x += 20) {
        final edge = pow((x - 300).abs() / 300, 1.7);
        final y =
            horizon - (3 - layer) * ((19 + r() * 30) * edge + 8 * r() + 4);
        hills.lineTo(x, y);
      }
      hills.lineTo(620, horizon + 1);
      shape(
        hills,
        Color.lerp(sky, ink, layer * .44)!.withAlpha(164 + 40 * layer),
      );
    }
    gradient(horizon, h, [sea, ink, const Color(0xff020b2d)]);
    for (int j = 0; j < 390; j++) {
      final t = r(), y = horizon + t * t * (h - horizon), x = 600 * r();
      final lit = (x - sx).abs() < radius * (.26 + 1.7 * t);
      line(
        x,
        y,
        x + 3 + r() * 27,
        y,
        1 + t * 2,
        (lit ? light : _accent(e)).withAlpha(lit ? 145 : 50),
      );
    }
    final x = sx > 300 ? 146.0 : 454.0, y = horizon + 42;
    c.save();
    c.translate(x, y);
    if (i.isEven) c.scale(-1, 1);
    final scale = .74 + r() * .39;
    c.scale(scale, scale);
    void triangle(
      double a,
      double b,
      double u,
      double v,
      double q,
      double z,
      Color col,
    ) => shape(
      Path()
        ..moveTo(a, b)
        ..lineTo(u, v)
        ..lineTo(q, z)
        ..close(),
      col,
    );
    final warm = hsv(-35, .72, 1);
    switch (motif) {
      case 0: // Branching coral and pearls.
        for (int n = -3; n <= 3; n++) {
          final u = n * 28.0, v = -70 - r() * 80;
          line(0, 10, u, v, 13, warm);
          for (final side in [-1, 1]) {
            line(u * .65, v * .65, u * .65 + side * 26, v * .65 - 29, 8, glow);
            dot(u * .65 + side * 26, v * .65 - 29, 6, light);
          }
        }
        dot(0, -19, 29, light);
        dot(-8, -29, 11, Colors.white);
      case 1: // Twin sails.
        shape(
          Path()
            ..moveTo(-106, -2)
            ..lineTo(99, -2)
            ..lineTo(65, 24)
            ..lineTo(-70, 24)
            ..close(),
          ink,
        );
        line(0, 0, 0, -177, 5, ink);
        triangle(-6, -165, -6, -12, -87, -12, light);
        triangle(7, -121, 7, -12, 84, -12, warm);
        triangle(0, -176, 53, -161, 0, -149, warm);
      case 2: // Beacon on a rocky point.
        triangle(-130, 13, 3, -46, 114, 13, ink);
        final tower = Path()
          ..moveTo(-28, -14)
          ..lineTo(-16, -140)
          ..lineTo(16, -140)
          ..lineTo(28, -14)
          ..close();
        shape(tower, light);
        line(-17, -89, 18, -89, 18, warm);
        line(-18, -138, 18, -138, 10, ink);
        triangle(-27, -164, 0, -185, 27, -164, ink);
        dot(0, -152, 11, light);
        triangle(0, -152, 260, -190, 260, -115, light.withAlpha(52));
      case 3: // Breaking wave.
        for (int k = 0; k < 4; k++) {
          final s = 1 - k * .15;
          c.save();
          c.scale(s);
          shape(
            Path()
              ..moveTo(-185, 32)
              ..cubicTo(-32, 4, -79, -182, 72, -153)
              ..quadraticBezierTo(145, -141, 147, -73)
              ..cubicTo(61, -170, -17, -5, 166, 32)
              ..close(),
            k.isEven ? _accent(e) : sea,
          );
          c.restore();
        }
        for (int n = 0; n < 19; n++) {
          dot(91 + 91 * r(), -85 - 77 * r(), 2 + r() * 5, light);
        }
      case 4: // Palm cay.
        c.drawOval(const Rect.fromLTWH(-133, -22, 266, 47), p..color = ink);
        for (final d in [-1, 1]) {
          c.save();
          c.scale(d * 1.0, d == 1 ? 1 : .72);
          line(0, 0, 43, -130, 11, ink);
          for (int n = 0; n < 6; n++) {
            final a = n * 1.047;
            shape(
              Path()
                ..moveTo(43, -130)
                ..quadraticBezierTo(
                  43 + cos(a) * 81,
                  -183 + sin(a) * 40,
                  43 + cos(a) * 91,
                  -99 + sin(a) * 59,
                )
                ..close(),
              ink,
            );
          }
          c.restore();
        }
      case 5: // Crystal spires.
        for (int k = -2; k <= 2; k++) {
          final a = k * 42.0, b = -70 - r() * 118;
          triangle(a - 43, 13, a, b, a + 44, 13, ink);
          triangle(a - 43, 13, a, b, a + 9, 13, glow);
          triangle(a - 12, b * .72, a, b, a + 12, b * .72, light);
        }
      case 6: // Ringed world.
        dot(0, -87, 73, warm);
        c.translate(0, -87);
        c.rotate(-.34);
        c.drawOval(
          const Rect.fromLTWH(-137, -27, 274, 54),
          Paint()
            ..color = light
            ..strokeWidth = 9
            ..style = PaintingStyle.stroke,
        );
        dot(90, -60, 16, glow);
      case 7: // Lantern festival.
        for (int k = -2; k <= 2; k++) {
          final a = k * 52.0, b = -35 - r() * 136;
          dot(a, b, 34, light.withAlpha(38));
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(a, b), width: 32, height: 47),
              const Radius.circular(9),
            ),
            p..color = warm,
          );
          dot(a, b + 6, 10, light);
          line(a, b + 23, a, b + 39, 3, light);
        }
      case 8: // Sea arch.
        shape(
          Path()
            ..moveTo(-138, 8)
            ..cubicTo(-128, -207, 113, -230, 141, 9)
            ..lineTo(70, 9)
            ..cubicTo(33, -135, -60, -108, -71, 9)
            ..close(),
          ink,
        );
        dot(2, -38, 18, light);
      default: // Islands suspended above the water.
        for (int k = -1; k <= 1; k++) {
          final u = k * 102.0, v = -134.0 + 62 * k.abs();
          triangle(u - 55, v, u + 54, v, u, v + 69, ink);
          triangle(u - 55, v, u + 4, v - 38, u + 54, v, glow);
          line(u - 13, v, u - 13, 5, 5, _mint.withAlpha(156));
        }
    }
    c.restore();
    if (background) {
      gradient(0, h, [
        const Color(0xa9010e36),
        const Color(0x33132358),
        const Color(0x8c010729),
      ]);
    }
    c.restore();
  }
}
