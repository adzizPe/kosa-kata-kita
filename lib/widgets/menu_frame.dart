import 'dart:math';
import 'package:flutter/material.dart';
import 'art.dart';

const _sheet = Size(720, 1600);

/// The poster and the movie have the same registration. Recover the clean
/// outlines from the original artwork without freezing the sky or pack light.
class MenuDetail extends StatelessWidget {
  const MenuDetail({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ClipPath(
      clipper: const _DetailContours(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pixels =
              constraints.maxWidth * MediaQuery.devicePixelRatioOf(context);
          return Image.asset(
            imagePath('menu'),
            fit: BoxFit.fill,
            filterQuality: pixels > _sheet.width
                ? FilterQuality.high
                : FilterQuality.medium,
            excludeFromSemantics: true,
          );
        },
      ),
    ),
  );
}

class _DetailContours extends CustomClipper<Path> {
  const _DetailContours();

  // Trace only stationary silhouettes in the 720 x 1600 source coordinates.
  static final _artwork = Path()
    // Logo, orbit and title ribbon. The gaps inside the orbit stay animated.
    ..moveTo(194, 437)
    ..lineTo(194, 399)
    ..quadraticBezierTo(194, 371, 220, 369)
    ..lineTo(273, 363)
    ..quadraticBezierTo(297, 361, 302, 383)
    ..quadraticBezierTo(321, 353, 338, 355)
    ..quadraticBezierTo(386, 355, 399, 363)
    ..cubicTo(446, 329, 521, 329, 548, 377)
    ..cubicTo(670, 379, 676, 457, 560, 508)
    ..quadraticBezierTo(557, 543, 525, 562)
    ..lineTo(585, 565)
    ..cubicTo(646, 571, 634, 667, 568, 656)
    ..quadraticBezierTo(365, 629, 172, 657)
    ..cubicTo(108, 663, 102, 578, 153, 566)
    ..cubicTo(53, 549, 85, 482, 194, 437)
    ..close()
    ..moveTo(194, 443)
    ..cubicTo(99, 492, 82, 549, 197, 557)
    ..close()
    ..moveTo(551, 386)
    ..quadraticBezierTo(568, 416, 552, 451)
    ..quadraticBezierTo(560, 462, 561, 482)
    ..cubicTo(635, 440, 637, 391, 551, 386)
    ..close()
    // Astronaut, lunar horizon and Mulai share a single foreground edge.
    // Include the glow around the button to cover the movie's block artifacts.
    ..moveTo(193, 906)
    ..cubicTo(147, 859, 178, 760, 254, 760)
    ..cubicTo(334, 759, 381, 860, 314, 907)
    ..lineTo(338, 934)
    ..quadraticBezierTo(386, 927, 382, 974)
    ..quadraticBezierTo(400, 1000, 402, 1034)
    ..cubicTo(438, 1031, 450, 1072, 423, 1076)
    ..quadraticBezierTo(588, 1117, 720, 1242)
    ..lineTo(720, 1376)
    ..lineTo(0, 1376)
    ..lineTo(0, 1107)
    ..quadraticBezierTo(80, 1074, 154, 1057)
    ..quadraticBezierTo(148, 1033, 170, 1016)
    ..quadraticBezierTo(164, 1009, 164, 989)
    ..lineTo(164, 937)
    ..quadraticBezierTo(164, 911, 193, 910)
    ..close()
    // Leave the animated face of the pack visible inside its rim.
    ..addRRect(RRect.fromLTRBR(173, 924, 236, 1009, const Radius.circular(16)))
    ..fillType = PathFillType.evenOdd;

  @override
  Path getClip(Size size) => _artwork.transform(
    Matrix4.diagonal3Values(
      size.width / _sheet.width,
      size.height / _sheet.height,
      1,
    ).storage,
  );

  @override
  bool shouldReclip(_DetailContours oldClipper) => false;
}

/// Align the text controls with the original movie, including on notched phones.
Rect menuBounds(Size viewport, EdgeInsets insets) {
  final safe = insets.deflateRect(Offset.zero & viewport);
  const content = Rect.fromLTRB(16, 72, 708, 1552);
  final cover = max(
    viewport.width / _sheet.width,
    viewport.height / _sheet.height,
  );
  final scale = min(
    cover,
    min(safe.width / content.width, safe.height / content.height),
  );
  final width = _sheet.width * scale, height = _sheet.height * scale;
  double align(double extent, double used, double start, double end) =>
      ((extent - used) / 2).clamp(min(start, end), max(start, end));
  return Rect.fromLTWH(
    align(
      viewport.width,
      width,
      safe.right - content.right * scale,
      safe.left - content.left * scale,
    ),
    align(
      viewport.height,
      height,
      safe.bottom - content.bottom * scale,
      safe.top - content.top * scale,
    ),
    width,
    height,
  );
}

class MenuFrame extends StatelessWidget {
  final Widget movie;
  final List<Widget> Function(Plane plane, double? header, double? footer)
  controls;
  const MenuFrame({super.key, required this.movie, required this.controls});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = c.biggest;
      final padding = MediaQuery.paddingOf(context);
      final safe = padding.deflateRect(Offset.zero & size);
      var r = menuBounds(size, padding);
      // Short screens can fill the width by placing just the outer two
      // rows of controls in the safe area. Never cut into the logo or Mulai.
      final compact = r.width < size.width - .1 && safe.height >= 310;
      double? header, footer;
      if (compact) {
        // Reserve both rows of labels and their touch targets.
        final band = max(56.0, safe.height * .122);
        final factor = min(safe.width / 720, (safe.height - band * 2) / 970);
        r = Rect.fromCenter(
          center: safe.center - Offset(0, 15 * factor),
          width: 720 * factor,
          height: 1600 * factor,
        );
        header = (safe.top + band * .51 - r.top) / factor;
        footer = (safe.bottom - band * .51 - r.top) / factor;
      }
      final x = r.left > .1 || r.right < size.width - .1;
      final scale = r.width / _sheet.width;
      return Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: _Sky(r))),
          Positioned.fromRect(
            rect: r,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _EdgeBlend(horizontal: x, child: movie),
                ...controls(Plane(_sheet, scale), header, footer),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _EdgeBlend extends StatelessWidget {
  final Widget child;
  final bool horizontal;
  const _EdgeBlend({required this.child, required this.horizontal});
  @override
  Widget build(BuildContext context) {
    Widget soften(Widget source, bool across, double fade) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: across ? Alignment.centerLeft : Alignment.topCenter,
        end: across ? Alignment.centerRight : Alignment.bottomCenter,
        colors: const [
          Colors.transparent,
          Colors.white,
          Colors.white,
          Colors.transparent,
        ],
        // Hide the two rows of baked-in menu icons, even on tall devices.
        stops: across ? [0, fade, 1 - fade, 1] : const [.12, .197, .815, .859],
      ).createShader(r),
      child: source,
    );
    Widget result = child;
    if (horizontal) result = soften(result, true, .125);
    result = soften(result, false, .036);
    return result;
  }
}

// Continue the stars and nebula outside the recorded field on wider screens.
// A static layer avoids another video decoder and keeps the movie sharp.
class _Sky extends CustomPainter {
  final Rect frame;
  const _Sky(this.frame);
  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = const Color(0xff01042d));
    final w = frame.width, h = frame.height;
    final fog = Paint();
    void cloud(double x, double y, double rx, double ry, int color) {
      final center = Offset(frame.left + x * w, frame.top + y * h);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(rx * w, ry * h);
      const disc = Rect.fromLTRB(-1, -1, 1, 1);
      fog.shader = RadialGradient(
        colors: [Color(color), Color(color & 0x00ffffff)],
      ).createShader(disc);
      canvas.drawCircle(Offset.zero, 1, fog);
      canvas.restore();
    }

    cloud(.9, .18, 1.4, .38, 0xff0c1adf);
    cloud(1.2, .13, .65, .17, 0xac522aff);
    cloud(-.03, .54, .96, .4, 0xff062795);
    cloud(.84, .56, 1.15, .56, 0xff061a86);
    cloud(1, .48, .48, .18, 0xff1841ae);
    cloud(1.05, .46, .50, .12, 0xaa3a66ea);
    cloud(0, .635, .52, .09, 0xff657dff);
    cloud(0, .668, .36, .032, 0xff82a8ff);
    cloud(.5, .95, 1.55, .25, 0xff061357);
    cloud(1.02, .747, .46, .09, 0xff4073ef);
    cloud(.99, .765, .3, .07, 0xcc1b368f);
    cloud(.5, .14, .9, .18, 0xaf020440);
    cloud(.5, .863, 1.1, .16, 0xef030e56);
    final random = Random(33);
    final paint = Paint();
    for (var i = 0; i < area.width * area.height / 480; i++) {
      final point = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      if (frame.deflate(w * .09).contains(point)) continue;
      final bright = random.nextDouble();
      paint.color = Colors.white.withValues(alpha: .10 + .7 * bright);
      final radius = (.13 + .6 * bright) * min(2, w / 340);
      canvas.drawCircle(point, radius, paint);
      if (bright > .975) {
        paint.strokeWidth = radius * .55;
        canvas.drawLine(
          point - Offset(0, 4 * radius),
          point + Offset(0, 4 * radius),
          paint,
        );
        canvas.drawLine(
          point - Offset(3 * radius, 0),
          point + Offset(3 * radius, 0),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Sky old) => old.frame != frame;
}
