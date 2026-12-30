import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const navy = Color(0xff041755);
const teal = Color(0xff105b54);
const gold = Color(0xffffc425);
const cream = Color(0xfffff8df);
String imagePath(String name) =>
    'assets/images/$name.${name == 'bulb' || name == 'lock' ? 'jpeg' : 'webp'}';
Widget art(String name) =>
    Image.asset(imagePath(name), fit: BoxFit.fill, excludeFromSemantics: true);
Widget fitText(
  String text, {
  Color color = Colors.white,
  double size = 24,
  bool bold = true,
}) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    text,
    maxLines: 1,
    style: TextStyle(
      fontSize: size,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: color,
    ),
  ),
);

// Crop within the original source plane. Multiple sprites share Flutter's decoded image.
class Sprite extends StatelessWidget {
  final String name;
  final Size sheet;
  final Rect region;
  const Sprite(this.name, this.sheet, this.region, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final w = c.maxWidth / region.width, h = c.maxHeight / region.height;
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: -region.left * w,
            top: -region.top * h,
            width: sheet.width * w,
            height: sheet.height * h,
            child: art(name),
          ),
        ],
      );
    },
  );
}

class Press extends StatefulWidget {
  final String label;
  final Widget child;
  final VoidCallback? tap;
  // Already-painted controls use only a transparent hit region. The original
  // photograph or video stays visible through this widget.
  final Rect? artwork;
  const Press(this.label, this.tap, this.child, {super.key, this.artwork});
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool down = false, focus = false;
  Timer? cooldown;
  @override
  void didUpdateWidget(Press oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      cooldown?.cancel();
      cooldown = null;
      down = false;
    }
  }

  @override
  void dispose() {
    cooldown?.cancel();
    super.dispose();
  }

  void pressButton() {
    if (widget.tap == null || cooldown != null) return;
    cooldown = Timer(const Duration(milliseconds: 300), () => cooldown = null);
    widget.tap!();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.tap != null;
    return Semantics(
      label: widget.label,
      button: true,
      enabled: enabled,
      excludeSemantics: true,
      onTap: enabled ? pressButton : null,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => focus = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              pressButton();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? pressButton : null,
          onTapDown: enabled ? (_) => setState(() => down = true) : null,
          onTapUp: (_) => setState(() => down = false),
          onTapCancel: () => setState(() => down = false),
          child: Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              if (widget.artwork == null)
                AnimatedContainer(
                  duration: Duration(milliseconds: reduce ? 0 : 85),
                  transformAlignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..translateByDouble(0, down && !reduce ? 2 : 0, 0, 1)
                    ..scaleByDouble(
                      down && !reduce ? .95 : 1,
                      down && !reduce ? .95 : 1,
                      1,
                      1,
                    ),
                  child: widget.child,
                )
              else
                widget.child,
              if (widget.artwork case final rect?)
                Positioned.fromRect(
                  rect: rect,
                  child: IgnorePointer(
                    child: _Glow(focus: focus, down: down),
                  ),
                )
              else if (focus || down && reduce)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _Glow(focus: focus, down: down),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.focus, required this.down});
  final bool focus, down;
  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: focus || down ? 1 : 0,
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context)
          ? 0
          : down
          ? 40
          : 110,
    ),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: focus
              ? const BorderSide(color: Colors.yellowAccent, width: 2)
              : BorderSide.none,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x6cffffff), Color(0x24ffffff), Color(0x40030c57)],
        ),
      ),
    ),
  );
}

class Plane {
  final Size size;
  final double scale;
  Plane(this.size, this.scale);
  Widget at(Rect r, Widget child) => Positioned.fromRect(
    rect: Rect.fromLTWH(
      r.left * scale,
      r.top * scale,
      r.width * scale,
      r.height * scale,
    ),
    child: child,
  );
  Widget hit(
    String label,
    Rect r,
    VoidCallback? tap, {
    Widget? child,
    Rect? glow,
  }) {
    final w = max(48.0, r.width * scale), h = max(48.0, r.height * scale);
    final left = (r.center.dx * scale - w / 2).clamp(
      0.0,
      max(0.0, size.width * scale - w),
    );
    final top = (r.center.dy * scale - h / 2).clamp(
      0.0,
      max(0.0, size.height * scale - h),
    );
    Rect local(Rect area) => Rect.fromLTWH(
      area.left * scale - left,
      area.top * scale - top,
      area.width * scale,
      area.height * scale,
    );
    return Positioned(
      left: left.toDouble(),
      top: top.toDouble(),
      width: w,
      height: h,
      child: Press(
        label,
        tap,
        Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            if (child != null)
              Positioned.fromRect(rect: local(r), child: child),
          ],
        ),
        artwork: local(glow ?? r),
        key: ValueKey(label),
      ),
    );
  }
}

typedef Layers = List<Widget> Function(Plane);
Widget canvas(Size size, Layers layers) => AspectRatio(
  aspectRatio: size.aspectRatio,
  child: LayoutBuilder(
    builder: (_, c) => Stack(
      fit: StackFit.expand,
      children: layers(Plane(size, c.maxWidth / size.width)),
    ),
  ),
);
Rect box(num x, num y, num w, num h) =>
    Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble());

/// Crops always refer to the original Marendal artwork plane.
Widget menuDisc(Rect crop) =>
    ClipOval(child: Sprite('menu', const Size(720, 1600), crop));
Widget currency(bool coin) => SizedBox.square(
  dimension: 25,
  child: coin
      ? menuDisc(box(236, 108, 54, 54))
      : ClipPath(
          clipper: const DiamondClip(),
          child: Sprite('menu', const Size(720, 1600), box(42, 105, 65, 65)),
        ),
);

class DiamondClip extends CustomClipper<Path> {
  const DiamondClip();
  @override
  Path getClip(Size size) =>
      (Path()
            ..moveTo(16, 8)
            ..lineTo(50, 8)
            ..lineTo(63, 25)
            ..lineTo(33, 59)
            ..lineTo(2, 25)
            ..close())
          .transform(
            Matrix4.diagonal3Values(
              size.width / 65,
              size.height / 65,
              1,
            ).storage,
          );
  @override
  bool shouldReclip(DiamondClip oldClipper) => false;
}

Widget marked(Widget child, String id, bool show) => Stack(
  fit: StackFit.expand,
  clipBehavior: Clip.none,
  children: [
    child,
    if (show)
      Positioned(
        right: 0,
        top: -2,
        child: IgnorePointer(
          child: Container(
            key: ValueKey('badge-$id'),
            width: id == 'daily' ? 19 : 16,
            height: id == 'daily' ? 19 : 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xffff6063), Color(0xffee0028)],
              ),
              border: Border.all(color: Colors.white, width: 1.6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xcc4c0824),
                  offset: Offset(0, 2),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ),
  ],
);

// The recorded red dot covers the upper-right rim. Restore that arc from
// the other side of the same wheel before placing a live badge above it.
class _WheelRim extends CustomClipper<Path> {
  const _WheelRim();
  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(
        center: Offset(size.width * .805, size.height * .165),
        radius: size.width * .143,
      ),
    );
  @override
  bool shouldReclip(_WheelRim oldClipper) => false;
}

Widget spinDisc() {
  final wheel = menuDisc(box(555, 1395, 146, 146));
  return Stack(
    fit: StackFit.expand,
    children: [
      wheel,
      ClipPath(
        clipper: const _WheelRim(),
        child: Transform.flip(flipX: true, child: wheel),
      ),
    ],
  );
}

Widget settingsIcon() => menuDisc(box(607, 94, 83, 83));
Widget backIcon() => const ClipOval(
  child: Sprite(
    'paket-mahkota',
    Size(1080, 1631),
    Rect.fromLTWH(20, 20, 116, 116),
  ),
);
Widget homeIcon() => ClipOval(
  child: Sprite(
    'panel-pengaturan',
    const Size(1010, 1557),
    box(78, 313, 239, 239),
  ),
);

enum KeyTone { blue, green, amber, muted }

Widget keyFace(
  String title, {
  KeyTone tone = KeyTone.blue,
  String? detail,
  double fontSize = 15,
  double padding = 7,
}) {
  final colors = switch (tone) {
    KeyTone.blue => const [
      Color(0xff347be4),
      Color(0xff144497),
      Color(0xff0b2a71),
    ],
    KeyTone.green => const [
      Color(0xff77ed12),
      Color(0xff29c300),
      Color(0xff008f13),
    ],
    KeyTone.amber => const [
      Color(0xffffed89),
      Color(0xffffc227),
      Color(0xffe99a08),
    ],
    KeyTone.muted => const [
      Color(0xff4d6784),
      Color(0xff314867),
      Color(0xff233958),
    ],
  };
  return DecoratedBox(
    decoration: ShapeDecoration(
      shape: StadiumBorder(
        side: BorderSide(
          color: switch (tone) {
            KeyTone.green => const Color(0xffd5ff83),
            KeyTone.amber => const Color(0xfffff3b2),
            _ => const Color(0xff95d6ff),
          },
          width: 1.4,
        ),
      ),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ),
      shadows: const [
        BoxShadow(
          color: Color(0x70031646),
          offset: Offset(0, 2),
          blurRadius: 3,
        ),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 3),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  color: tone == KeyTone.amber ? navy : Colors.white,
                  shadows: tone == KeyTone.amber
                      ? null
                      : const [
                          Shadow(
                            color: Color(0x90001948),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize * .82,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget balance(bool coin, int amount) => DecoratedBox(
  decoration: const ShapeDecoration(
    color: Color(0xe304123e),
    shape: StadiumBorder(
      side: BorderSide(color: Color(0xaa6298f1), width: 1.2),
    ),
  ),
  child: Padding(
    padding: const EdgeInsets.fromLTRB(5, 4, 9, 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Flexible(flex: 3, child: FittedBox(child: currency(coin))),
        const SizedBox(width: 4),
        Flexible(flex: 4, child: fitText('$amount', size: 17)),
      ],
    ),
  ),
);
Widget circle(Widget child, {Color color = teal}) => DecoratedBox(
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  child: Center(child: child),
);
