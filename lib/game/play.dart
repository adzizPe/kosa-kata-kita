import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'engine.dart';
import '../widgets/art.dart';

class Mountains extends CustomPainter {
  final bool playing;
  Mountains(this.playing);
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    if (playing) {
      c.drawCircle(
        Offset(w * .78, 88),
        40,
        Paint()..color = const Color(0xcce1e5b9),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(.28 * w, .62 * h)
        ..lineTo(.54 * w, .894 * h)
        ..lineTo(.79 * w, .719 * h)
        ..lineTo(w, .88 * h)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xff105d55),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .38, h)
        ..lineTo(w * .79, h * .724)
        ..lineTo(w, h * .865)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xff154e49),
    );
  }

  @override
  bool shouldRepaint(Mountains old) => playing != old.playing;
}

class Board extends StatelessWidget {
  final Level level;
  final Run run;
  const Board(this.level, this.run, {super.key});
  @override
  Widget build(BuildContext context) {
    final visible = run.visible(level);
    return LayoutBuilder(
      builder: (context, c) {
        final step = min(
          48.0,
          min(c.maxWidth / level.width, c.maxHeight / level.height),
        );
        return Center(
          child: SizedBox(
            width: level.width * step,
            height: level.height * step,
            child: Stack(
              children: [
                for (final e in level.cells.entries)
                  Positioned(
                    left: e.key.$1 * step + 1.5,
                    top: e.key.$2 * step + 1.5,
                    width: max(1, step - 3),
                    height: max(1, step - 3),
                    child: cell(
                      context,
                      e.value,
                      visible.contains(keyOf(e.key)),
                      run.revealed.contains(keyOf(e.key)),
                      step,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget cell(
    BuildContext context,
    String letter,
    bool shown,
    bool hint,
    double size,
  ) {
    final fill = hint ? const Color(0xffffcf56) : const Color(0xffc3fff3);
    return Semantics(
      label: shown ? letter : 'Kosong',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey((letter, shown, hint)),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
        ),
        tween: Tween(begin: shown ? 0.65 : 1, end: 1),
        curve: Curves.easeOutBack,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: shown ? fill : const Color(0xe20c2857),
            borderRadius: BorderRadius.circular(min(10, size * .2)),
            boxShadow: const [
              BoxShadow(color: Color(0x60000b2f), offset: Offset(0, 3)),
            ],
            border: Border.all(
              width: 1.7,
              color: shown ? Colors.white : const Color(0xff9dbfee),
            ),
          ),
          child: shown
              ? fitText(
                  letter,
                  color: hint ? const Color(0xff5e481d) : navy,
                  size: min(26, size * .61),
                )
              : null,
        ),
      ),
    );
  }
}

class Wheel extends StatefulWidget {
  final Level level;
  final void Function(String) submit;
  final VoidCallback sound, hint, rocket;
  final int hints, rockets;
  final String feedback;
  const Wheel({
    super.key,
    required this.level,
    required this.submit,
    required this.sound,
    required this.hint,
    required this.rocket,
    required this.hints,
    required this.rockets,
    required this.feedback,
  });
  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  final selection = Selection();
  late final order = List.generate(widget.level.letters.length, (i) => i);
  int? pointer;
  bool composing = false;
  void clear() {
    pointer = null;
    selection.ids.clear();
    composing = false;
  }

  void choose(int i) {
    if (selection.choose(i)) {
      widget.sound();
      setState(() => composing = true);
    }
  }

  void submit() {
    final word = selection.word(widget.level.letters);
    setState(clear);
    if (word.isNotEmpty) widget.submit(word);
  }

  void shuffle() {
    setState(() {
      clear();
      order.shuffle();
    });
    widget.sound();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final space = c.maxHeight > 270 ? 52.0 : 35.0;
      final d = max(1.0, min(c.maxHeight - space, c.maxWidth - 102));
      final origin = Offset((c.maxWidth - d) / 2, space);
      final center = origin + Offset(d / 2, d / 2);
      final positions = [
        for (var i = 0; i < order.length; i++)
          center +
              Offset.fromDirection(
                -pi / 2 + order.indexOf(i) * 2 * pi / order.length,
                d * .35,
              ),
      ];
      void hit(Offset at, double radius) {
        int? nearest;
        for (final (i, pos) in positions.indexed) {
          final dist = (pos - at).distance;
          if (dist < radius) {
            radius = dist;
            nearest = i;
          }
        }
        if (nearest != null) choose(nearest);
      }

      final message = composing
          ? selection.word(widget.level.letters)
          : widget.feedback;
      return Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.enter) {
            submit();
          } else if (event.logicalKey == LogicalKeyboardKey.escape) {
            setState(clear);
          } else if (event.logicalKey == LogicalKeyboardKey.backspace &&
              selection.ids.isNotEmpty) {
            setState(() {
              selection.ids.removeLast();
              composing = selection.ids.isNotEmpty;
            });
          } else {
            final key = event.character?.toUpperCase();
            final pos = order
                .where(
                  (i) =>
                      widget.level.letters[i] == key &&
                      !selection.ids.contains(i),
                )
                .firstOrNull;
            if (pos == null) return KeyEventResult.ignored;
            choose(pos);
          }
          return KeyEventResult.handled;
        },
        child: Listener(
          onPointerDown: (e) {
            if (pointer != null || e.buttons != 1) return;
            if ((e.localPosition - center).distance <= 24) return;
            if (!positions.any((p) => (p - e.localPosition).distance < 24)) {
              return;
            }
            clear();
            pointer = e.pointer;
            hit(e.localPosition, 24);
          },
          onPointerMove: (e) {
            if (e.pointer == pointer) hit(e.localPosition, d * .11);
          },
          onPointerUp: (e) {
            if (e.pointer == pointer) submit();
          },
          onPointerCancel: (e) {
            if (e.pointer == pointer) setState(clear);
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: space - 9,
                child: Semantics(
                  liveRegion: true,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 21,
                        vertical: 3,
                      ),
                      decoration: composing
                          ? const ShapeDecoration(
                              color: gold,
                              shape: StadiumBorder(),
                            )
                          : null,
                      child: fitText(
                        message,
                        size: composing ? 21 : 14,
                        color: composing ? navy : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: origin & Size.square(d),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    gradient: const SweepGradient(
                      transform: GradientRotation(-1.012),
                      colors: [
                        Color(0xfffaf7e2),
                        Color(0xfffaf7e2),
                        Color(0xfff5f2df),
                        Color(0xfff5f2df),
                        Color(0xfffbf8e6),
                        Color(0xfffbf8e6),
                      ],
                      stops: [0, .328, .328, .639, .639, 1],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0xff062855), spreadRadius: 3),
                      BoxShadow(color: Color(0xc85adffb), spreadRadius: 4.5),
                      BoxShadow(
                        color: Color(0x65001133),
                        offset: Offset(0, 7),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: LinkPath([
                      for (final i in selection.ids) positions[i],
                    ]),
                  ),
                ),
              ),
              for (final (i, p) in positions.indexed)
                Positioned.fromRect(
                  rect: Rect.fromCenter(center: p, width: 48, height: 48),
                  child: Semantics(
                    key: ValueKey('letter-$i'),
                    button: true,
                    label: 'Huruf ${widget.level.letters[i]}',
                    selected: selection.ids.contains(i),
                    onTap: () => choose(i),
                    excludeSemantics: true,
                    child: AnimatedScale(
                      scale: selection.ids.contains(i) ? 1.08 : 1,
                      duration: Duration(
                        milliseconds: MediaQuery.disableAnimationsOf(context)
                            ? 0
                            : 100,
                      ),
                      child: Center(
                        child: SizedBox.square(
                          dimension: min(44, d * .22),
                          child: circle(
                            fitText(
                              widget.level.letters[i],
                              color: teal,
                              size: 26,
                            ),
                            color: selection.ids.contains(i)
                                ? gold
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fromRect(
                rect: Rect.fromCenter(center: center, width: 48, height: 48),
                child: Press(
                  'Acak huruf',
                  shuffle,
                  ClipOval(
                    child: Sprite(
                      'bulb',
                      const Size(780, 1688),
                      box(332, 1242, 116, 116),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: space + d * .05,
                child: booster(
                  'Roket',
                  widget.rockets,
                  widget.rockets > 0 ? widget.rocket : null,
                ),
              ),
              Positioned(
                right: 0,
                top: space + d * .05,
                child: booster('Bantuan', widget.hints, widget.hint),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: Semantics(
                  label: 'Periksa kata',
                  button: true,
                  onTap: submit,
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  Widget booster(String name, int n, VoidCallback? action) => SizedBox(
    width: 52,
    height: 48,
    child: Press(
      '$name, $n',
      action,
      Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xff82d6ff), width: 1.6),
                boxShadow: const [
                  BoxShadow(color: Color(0x71051b44), offset: Offset(0, 3)),
                ],
              ),
              child: ClipOval(
                child: name == 'Roket'
                    ? Sprite(
                        'panel-koleksi',
                        const Size(1085, 1449),
                        box(144, 655, 120, 120),
                      )
                    : Sprite(
                        'bulb',
                        const Size(780, 1688),
                        box(647, 1184, 81, 81),
                      ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: -8,
            child: Container(
              alignment: Alignment.center,
              height: 23,
              constraints: const BoxConstraints(minWidth: 23),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: action == null
                    ? const Color(0xff516181)
                    : const Color(0xffed212b),
              ),
              child: fitText('$n', size: 14),
            ),
          ),
        ],
      ),
    ),
  );
}

class LinkPath extends CustomPainter {
  final List<Offset> points;
  LinkPath(this.points);
  @override
  void paint(Canvas c, Size size) {
    if (points.length < 2) return;
    c.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = const Color(0xffffbd32)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 11,
    );
  }

  @override
  bool shouldRepaint(LinkPath old) => true;
}
