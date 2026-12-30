part of '../app.dart';

const _mint = Color(0xff85ffe6);
const _paper = Color(0xfffff6dc);
const _ink = Color(0xff0c2c51);

Widget expeditionText(
  String label, {
  double size = 16,
  Color color = Colors.white,
  double spacing = 0,
  FontWeight weight = FontWeight.w700,
}) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    label,
    maxLines: 1,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      color: color,
      height: 1.18,
      shadows: const [
        Shadow(color: Color(0xdd031447), offset: Offset(0, 2), blurRadius: 4),
      ],
    ),
  ),
);

Color? _tint(Expedition e) => switch (e.index) {
  0 => null,
  1 => const Color(0xc000d4dd),
  2 => const Color(0xdfff7972),
  _ => HSVColor.fromAHSV(.74, (e.index * 137.508) % 360, .78, .98).toColor(),
};

Widget _picture(Expedition e, int width) => e.index >= 3
    ? RepaintBoundary(
        child: CustomPaint(painter: _Landscape(e), size: Size.infinite),
      )
    : Transform.flip(
        flipX: (e.index ~/ 3).isOdd,
        child: Image.asset(
          e.picture,
          fit: BoxFit.cover,
          cacheWidth: width,
          color: e.index < 3 ? null : _tint(e),
          colorBlendMode: BlendMode.softLight,
          excludeFromSemantics: true,
        ),
      );

class Ocean extends StatelessWidget {
  final Expedition expedition;
  final Widget child;
  final bool dark;
  const Ocean({
    super.key,
    required this.expedition,
    required this.child,
    this.dark = false,
  });
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: expedition.index >= 3
            ? CustomPaint(painter: _Landscape(expedition, background: true))
            : Transform.flip(
                flipX: expedition.index.isOdd,
                child: Image.asset(
                  'assets/expedition/samudra.png',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.68),
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                  colorBlendMode: BlendMode.softLight,
                  color: _tint(expedition),
                ),
              ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0x35010a34),
              Colors.transparent,
              dark ? const Color(0xe0051843) : const Color(0x5003153e),
            ],
          ),
        ),
      ),
      SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: child,
            ),
          ),
        ),
      ),
    ],
  );
}

class ExpeditionMap extends StatefulWidget {
  const ExpeditionMap({
    super.key,
    required this.initial,
    required this.progress,
    required this.header,
    required this.start,
  });
  final int initial;
  final Progress progress;
  final Widget header;
  final ValueChanged<int> start;
  @override
  State<ExpeditionMap> createState() => _ExpeditionMapState();
}

class _ExpeditionMapState extends State<ExpeditionMap> {
  late final PageController pages = PageController(
    initialPage: widget.initial,
    keepPage: false,
  );
  late int current = widget.initial;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    final count = Expedition.values.length;
    return Ocean(
      expedition: Expedition.values[min(current, count - 1)],
      child: Column(
        children: [
          widget.header,
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  ...ScrollConfiguration.of(context).dragDevices,
                  PointerDeviceKind.mouse,
                },
              ),
              child: PageView.builder(
                controller: pages,
                itemCount: count,
                onPageChanged: (index) => setState(() => current = index),
                itemBuilder: (_, i) => _Chart(
                  expedition: Expedition.values[i],
                  progress: p,
                  start: widget.start,
                  navigate: (page) {
                    if (!pages.hasClients || page < 0 || page >= count) return;
                    if (MediaQuery.disableAnimationsOf(context) ||
                        (page - current).abs() > 1) {
                      pages.jumpToPage(page);
                    } else {
                      pages.animateToPage(
                        page,
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageArrow extends StatelessWidget {
  final bool forward;
  final VoidCallback? tap;
  const _PageArrow(this.forward, this.tap);
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: tap == null
        ? null
        : Press(
            forward ? 'Bab berikutnya' : 'Bab sebelumnya',
            tap,
            Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xff8cecff),
                    width: 1.4,
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xff157bd6),
                      Color(0xff083377),
                      Color(0xff051f57),
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x90002051), offset: Offset(0, 3)),
                  ],
                ),
                child: CustomPaint(painter: _Chevron(forward)),
              ),
            ),
          ),
  );
}

class _Chevron extends CustomPainter {
  const _Chevron(this.forward);
  final bool forward;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    if (!forward) canvas.scale(-1, 1);
    final arrow = Path()
      ..moveTo(-3, -8)
      ..lineTo(5, 0)
      ..lineTo(-3, 8);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_Chevron oldDelegate) => oldDelegate.forward != forward;
}

class _Chart extends StatelessWidget {
  const _Chart({
    required this.expedition,
    required this.progress,
    required this.start,
    required this.navigate,
  });
  final Expedition expedition;
  final Progress progress;
  final ValueChanged<int> start;
  final ValueChanged<int> navigate;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final e = expedition, owned = e.earned(progress);
      final height = max(415.0, c.maxHeight);
      final small = height < 570;
      final header = small ? 76.0 : min(136.0, height * .18);
      final footer = small ? 66.0 : min(100.0, height * .135);
      final chart = SizedBox(
        height: height,
        child: Column(
          children: [
            SizedBox(
              height: header,
              child: Row(
                children: [
                  _PageArrow(
                    false,
                    e.index == 0 ? null : () => navigate(e.index - 1),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          flex: 2,
                          child: expeditionText(
                            'BAB  ${e.number} / ${Expedition.values.length}',
                            size: 13,
                            color: _accent(e),
                            spacing: 2,
                          ),
                        ),
                        SizedBox(height: small ? 2 : 6),
                        Flexible(
                          flex: 4,
                          child: expeditionText(
                            e.title,
                            size: small ? 29 : 37,
                            weight: FontWeight.w900,
                            spacing: -.7,
                          ),
                        ),
                        SizedBox(height: small ? 2 : 7),
                        Flexible(
                          flex: 2,
                          child: expeditionText(
                            '${e.count(progress)} dari 10 level selesai',
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PageArrow(
                    true,
                    e == Expedition.values.last
                        ? null
                        : () => navigate(e.index + 1),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) {
                  final size = box.biggest;
                  final points = _points(size, e.index);
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _Trail(e, progress.unlocked),
                          ),
                        ),
                      ),
                      for (final (i, pos) in points.indexed)
                        _node(e.first + i, pos, box.maxHeight < 355),
                    ],
                  );
                },
              ),
            ),
            SizedBox(
              height: footer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Transform.rotate(
                    angle: -.115,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _paper,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            offset: Offset(0, 4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: SizedBox(
                        width: small ? 68 : 87,
                        height: small ? 45 : 58,
                        child: _picture(e, 300),
                      ),
                    ),
                  ),
                  SizedBox(width: small ? 14 : 22),
                  Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: expeditionText(
                            owned
                                ? 'Kartu pos tersimpan'
                                : 'Kartu pos ${e.number}',
                            size: small ? 16 : 19,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Flexible(
                          child: expeditionText(
                            owned
                                ? 'Buka album di Profil.'
                                : 'Tuntaskan Level ${e.last} untuk',
                            size: 14,
                            weight: FontWeight.w600,
                          ),
                        ),
                        if (!owned)
                          Flexible(
                            child: expeditionText(
                              'membuka kartu pos ini.',
                              size: 14,
                              weight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      return c.maxHeight < height ? SingleChildScrollView(child: chart) : chart;
    },
  );

  Widget _node(int level, Offset position, bool compact) {
    final done = progress.completed.contains(level);
    final locked = level > progress.unlocked;
    final active = !done && !locked;
    final d = active ? (compact ? 54.0 : 64.0) : (compact ? 41.0 : 46.0);
    final tint = active
        ? _paper
        : done
        ? _mint
        : const Color(0xff8cadd8);
    return Positioned.fromRect(
      rect: Rect.fromCenter(
        center: position,
        width: max(48, d),
        height: max(48, d),
      ),
      child: Press(
        'Level $level${locked
            ? ', terkunci'
            : done
            ? ', selesai'
            : ''}',
        locked ? null : () => start(level),
        Center(
          child: Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tint, width: active ? 2 : 1.5),
              boxShadow: [
                if (active)
                  const BoxShadow(
                    color: Color(0x99ffc229),
                    blurRadius: 18,
                    spreadRadius: 6,
                  ),
                BoxShadow(
                  color: active
                      ? const Color(0xff9c5812)
                      : const Color(0xa000103a),
                  offset: const Offset(0, 3),
                ),
              ],
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: active
                    ? const [
                        Color(0xfffff6be),
                        Color(0xffffb323),
                        Color(0xffff9412),
                      ]
                    : done
                    ? const [
                        Color(0xff7effed),
                        Color(0xff35dcca),
                        Color(0xff0faaab),
                      ]
                    : const [
                        Color(0xff2a508f),
                        Color(0xff152e64),
                        Color(0xff0b2049),
                      ],
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (active)
                  Positioned.fill(child: CustomPaint(painter: _Orbit())),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: fitText(
                    '$level',
                    size: active ? 26 : 19,
                    color: locked
                        ? const Color(0xffbdd2f6)
                        : active
                        ? const Color(0xff613400)
                        : _ink,
                  ),
                ),
                if (locked)
                  Positioned(
                    right: -3,
                    bottom: -2,
                    width: 16,
                    height: 16,
                    child: ClipOval(
                      child: Sprite(
                        'lock',
                        const Size(780, 1688),
                        box(211, 383, 70, 70),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Use the very same geometry for the painted course and the hit areas.
List<Offset> _points(Size size, int page) {
  const anchors = [
    Offset(.235, 1),
    Offset(.545, .94),
    Offset(.81, .80),
    Offset(.66, .615),
    Offset(.365, .605),
    Offset(.148, .46),
    Offset(.325, .30),
    Offset(.623, .315),
    Offset(.827, .165),
    Offset(.48, 0),
  ];
  final top = min(size.height * .19, 94.0);
  // Keep each row's spacing while curving the course for later chapters.
  double bend(double y) => page < 3 ? 0 : .047 * sin(y * 2 * pi + page * 2.4);
  return [
    for (final (i, point) in anchors.indexed)
      Offset(
        14 +
            (bend(point.dy) +
                    (page % 3 == 1
                        ? 1 - point.dx
                        : page % 3 == 2
                        ? point.dx + .055 * sin(i * 1.5)
                        : point.dx)) *
                (size.width - 28),
        top + point.dy * (size.height - top - 43),
      ),
  ];
}

class _Trail extends CustomPainter {
  final Expedition e;
  final int unlocked;
  const _Trail(this.e, this.unlocked);
  @override
  void paint(Canvas canvas, Size size) {
    final pts = _points(size, e.index);
    final pen = Paint();
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final u = a + (b - pts[max(0, i - 2)]) / 6,
          v = b - (pts[min(pts.length - 1, i + 1)] - a) / 6;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(u.dx, u.dy, v.dx, v.dy, b.dx, b.dy);
      final metric = path.computeMetrics().first;
      final id = e.first + i;
      pen.color = id > unlocked
          ? const Color(0x998fadd7)
          : id == unlocked
          ? gold
          : _mint;
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 2.15, pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Trail old) => old.e != e || old.unlocked != unlocked;
}

class _Orbit extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 + 7;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xcaffdf69),
    );
    canvas.drawCircle(
      center + Offset.fromDirection(-2.3, radius),
      3.2,
      Paint()..color = _paper,
    );
  }

  @override
  bool shouldRepaint(_Orbit old) => false;
}

class Postcard extends StatelessWidget {
  final Expedition expedition;
  const Postcard(this.expedition, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Kartu pos ${expedition.title}. ${expedition.description}.',
    image: true,
    excludeSemantics: true,
    child: AspectRatio(
      aspectRatio: 322 / 270,
      child: FittedBox(
        child: SizedBox(
          width: 322,
          height: 270,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(_paper, _accent(expedition), .18),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x88021240),
                  offset: Offset(0, 12),
                  blurRadius: 15,
                ),
                BoxShadow(color: Color(0xffcdbb9d), offset: Offset(0, 3)),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 9,
                  left: 9,
                  right: 9,
                  height: 202,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: _picture(expedition, 960),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 10,
                  height: 40,
                  width: 194,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: fitText(expedition.title, color: _ink, size: 21),
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 15,
                  width: 66,
                  height: 66,
                  child: Transform.rotate(
                    angle: .25,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _paper.withAlpha(230),
                        shape: BoxShape.circle,
                        border: Border.all(color: teal, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: teal),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: fitText('K3', color: teal, size: 18),
                              ),
                              Flexible(
                                child: fitText(
                                  '${expedition.number} / ${Expedition.values.length}',
                                  color: teal,
                                  size: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

extension _Souvenirs on _UniverseState {
  Widget postcardResult() {
    final e = Expedition.ofLevel(id);
    final last = id == game.levels.length;
    final prize = cardReward;
    final action = last ? 'Lihat album' : 'Mainkan Level ${id + 1}';
    return Ocean(
      expedition: e,
      dark: true,
      child: LayoutBuilder(
        builder: (_, c) {
          final height = max(480.0, c.maxHeight);
          final size = min(336.0, min(c.maxWidth * .90, height * .46));
          final compact = height < 600;
          final contents = SizedBox(
            height: height,
            child: Column(
              children: [
                hud(result: true),
                const Spacer(),
                SizedBox(
                  height: 21,
                  child: expeditionText(
                    'LEVEL $id SELESAI',
                    size: 14,
                    color: gold,
                    spacing: 2,
                  ),
                ),
                SizedBox(
                  height: compact ? 38 : 54,
                  child: expeditionText(
                    newCard ? 'Kartu pos baru!' : 'Ekspedisi selesai!',
                    size: compact ? 28 : 36,
                    weight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: reduced ? 0 : 550),
                  curve: Curves.easeOutBack,
                  tween: Tween(begin: reduced ? 1.0 : .68, end: 1.0),
                  builder: (_, value, child) => Transform.rotate(
                    angle: -.06 + (1 - value) * .24,
                    child: Transform.scale(scale: value, child: child),
                  ),
                  child: SizedBox(width: size, child: Postcard(e)),
                ),
                SizedBox(height: compact ? 17 : 30),
                SizedBox(
                  height: 23,
                  child: expeditionText(
                    last
                        ? 'Semua kartu pos tersimpan di Profil.'
                        : 'Kartu pos tersimpan di Profil.',
                    size: 16,
                  ),
                ),
                const Spacer(flex: 2),
                if (prize != null) ...[
                  SizedBox(
                    height: 21,
                    child: expeditionText(
                      'HADIAH LEVEL $id',
                      size: 13,
                      spacing: 1.8,
                      color: _mint,
                    ),
                  ),
                  SizedBox(
                    height: compact ? 35 : 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final coin in [false, true])
                          if (prize[coin ? 'coins' : 'diamonds']
                              case final int n when n > 0)
                            Semantics(
                              label: '$n ${coin ? 'Koin K' : 'Diamond'}',
                              excludeSemantics: true,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Row(
                                  children: [
                                    currency(coin),
                                    const SizedBox(width: 8),
                                    expeditionText('+$n', size: 21),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 21,
                    child: expeditionText(
                      'Hadiah sudah masuk ke saldo.',
                      size: 14,
                      weight: FontWeight.w500,
                    ),
                  ),
                ] else
                  SizedBox(
                    height: 30,
                    child: expeditionText(
                      '${e.count(p)} dari 10 level selesai',
                      size: 16,
                      color: _mint,
                    ),
                  ),
                const Spacer(flex: 2),
                SizedBox(
                  height: compact ? 49 : 64,
                  width: min(300, c.maxWidth * .86),
                  child: Press(
                    action,
                    () => last ? leaveResult('album') : start(id + 1),
                    keyFace(
                      action,
                      tone: KeyTone.green,
                      fontSize: 21,
                      padding: 20,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          );
          return height > c.maxHeight
              ? SingleChildScrollView(child: contents)
              : contents;
        },
      ),
    );
  }

  Widget album() {
    final count = Expedition.collected(p);
    return Ocean(
      expedition: Expedition.bay,
      dark: true,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 48,
                  child: Press(
                    scene == 'play'
                        ? 'Kembali ke daftar level'
                        : 'Kembali ke Profil',
                    back,
                    Padding(
                      padding: const EdgeInsets.all(3),
                      child: backIcon(),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: expeditionText('Album kartu pos', size: 27),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          SizedBox(
            height: 33,
            child: expeditionText(
              '$count dari ${Expedition.values.length} kartu pos',
              size: 16,
              color: _mint,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              itemCount: Expedition.values.length,
              itemBuilder: (context, index) {
                final e = Expedition.values[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: e.earned(p)
                      ? Postcard(e)
                      : Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xdb071c47),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0x887babbf)),
                          ),
                          child: Column(
                            children: [
                              expeditionText(e.title, size: 21),
                              const SizedBox(height: 7),
                              expeditionText(
                                'Selesaikan Level ${e.first} sampai ${e.last}',
                                size: 14,
                                weight: FontWeight.w600,
                              ),
                              const SizedBox(height: 9),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: e.count(p) / Expedition.length,
                                  minHeight: 6,
                                  color: _mint,
                                  backgroundColor: const Color(0xff355488),
                                ),
                              ),
                              const SizedBox(height: 5),
                              expeditionText(
                                '${e.count(p)} dari 10 level selesai',
                                size: 13,
                                color: _mint,
                              ),
                            ],
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
