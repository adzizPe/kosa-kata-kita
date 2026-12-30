import 'dart:math';
import 'package:flutter/material.dart';
import 'art.dart';

const _sheet = Size(720, 1600);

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
