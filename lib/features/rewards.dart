part of '../app.dart';

/// A shared plated frame for shop receipts and the wheel. Only the inner
/// content scrolls on narrow, landscape or large text configurations.
class _PrizeFrame extends CustomPainter {
  const _PrizeFrame();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Path contour(double inset) {
      final r = 24 - inset * .38;
      return Path()
        ..moveTo(inset + r, inset)
        ..lineTo(w - inset - r, inset)
        ..lineTo(w - inset, inset + r)
        ..lineTo(w - inset, h - inset - r)
        ..lineTo(w - inset - r, h - inset)
        ..lineTo(inset + r, h - inset)
        ..lineTo(inset, h - inset - r)
        ..lineTo(inset, inset + r)
        ..close();
    }

    final rect = Offset.zero & size;
    final paint = Paint();
    canvas.drawShadow(contour(2), const Color(0xff0076ff), 12, false);
    void layer(double inset, List<Color> colors, [bool across = false]) {
      paint.shader = LinearGradient(
        begin: across ? Alignment.topLeft : Alignment.topCenter,
        end: across ? Alignment.bottomRight : Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect);
      canvas.drawPath(contour(inset), paint);
    }

    layer(0, const [
      Color(0xffffcb42),
      Colors.white,
      Color(0xff5485c5),
      Colors.white,
      Color(0xffffbf22),
    ], true);
    layer(2, const [Color(0xff184389), Color(0xff031040)]);
    layer(4, const [
      Color(0xffddffff),
      Color(0xff14dfff),
      Color(0xff0056dc),
      Color(0xff35ebff),
    ]);
    layer(5.5, const [
      Color(0xff0e46ae),
      Color(0xff081e62),
      Color(0xff041341),
      Color(0xff030d35),
    ]);
    paint.shader = null;
    final rand = Random(806);
    for (var i = 0; i < 68; i++) {
      final x = 12 + rand.nextDouble() * (w - 24),
          y = 12 + rand.nextDouble() * (h - 24);
      if (x + y < 42 ||
          w - x + y < 42 ||
          x + h - y < 42 ||
          w - x + h - y < 42) {
        continue;
      }
      final radius = rand.nextDouble();
      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint..color = const Color(0x8899dfff),
      );
    }
    for (final side in [false, true]) {
      canvas.save();
      if (side) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      final trim = Path()
        ..moveTo(0, 28)
        ..lineTo(26, 0)
        ..lineTo(64, 0)
        ..lineTo(56, 7)
        ..lineTo(29, 7)
        ..lineTo(6, 31)
        ..lineTo(6, 59)
        ..lineTo(0, 65)
        ..close();
      paint.shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xffdf6d00),
          Color(0xffffdf51),
          Colors.white,
          Color(0xffffc12b),
          Color(0xffae4700),
        ],
      ).createShader(const Rect.fromLTWH(0, 0, 48, 48));
      canvas.drawPath(trim, paint);
      paint.shader = null;
      canvas.drawPath(
        trim.transform(
          (Matrix4.identity()
                ..translateByDouble(0, h, 0, 1)
                ..scaleByDouble(1, -1, 1, 1))
              .storage,
        ),
        paint..color = const Color(0xff94c6fa),
      );
      canvas.restore();
    }
    for (final i in [-1, 0, 1]) {
      final x = w / 2 + i * 12;
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, h + 2)
          ..lineTo(x - 1, h - 5)
          ..lineTo(x + 6, h - 5)
          ..lineTo(x + 1, h + 2)
          ..close(),
        paint..color = const Color(0xff45edff),
      );
    }
  }

  @override
  bool shouldRepaint(_PrizeFrame old) => false;
}

Widget photoForReceipt() => ClipOval(
  child: Sprite(
    '07-profil-anime-chibi',
    const Size(1448, 1086),
    box(112, 264, 202, 202),
  ),
);
Widget _giftPicture(String kind, double size) => SizedBox.square(
  dimension: size,
  child: switch (kind) {
    'coins' || 'diamonds' => FittedBox(child: currency(kind == 'coins')),
    'adfree' => ClipOval(
      child: Sprite(
        'toko-revisi',
        const Size(911, 1726),
        box(489, 664, 157, 157),
      ),
    ),
    'chibi' => photoForReceipt(),
    'crown' => Center(child: crownArt()),
    'hints' => _prizeIcon(Prize.hints, size),
    _ => _prizeIcon(Prize.rockets, size),
  },
);

Widget _spendLabel() => FittedBox(
  fit: BoxFit.scaleDown,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      expeditionText('Gunakan 2', size: 19, weight: FontWeight.w900),
      const SizedBox(width: 6),
      currency(true),
    ],
  ),
);

Widget _modalKey(
  String name,
  VoidCallback tap, {
  bool secondary = false,
  bool spend = false,
}) => SizedBox(
  height: 50,
  width: double.infinity,
  child: Press(
    name,
    tap,
    DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Color(0xff9cbaf2),
            Color(0xff3b569a),
            Color(0xffffc648),
            Colors.white,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: keyFace(
          name,
          tone: secondary ? KeyTone.blue : KeyTone.green,
          fontSize: 18,
          content: spend ? _spendLabel() : null,
        ),
      ),
    ),
  ),
);

extension _Rewards on _UniverseState {
  Future<bool?> _dialog(String? title, Widget Function(BuildContext) body) =>
      showGeneralDialog<bool>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Tutup',
        barrierColor: const Color(0xbb010724),
        transitionDuration: Duration(milliseconds: reduced ? 0 : 270),
        transitionBuilder: (_, a, _, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: .84, end: 1.0).animate(
              CurvedAnimation(
                parent: a,
                curve: Curves.easeOutBack,
                reverseCurve: Curves.easeIn,
              ),
            ),
            child: child,
          ),
        ),
        pageBuilder: (ctx, _, _) => SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 355),
                child: Material(
                  type: MaterialType.transparency,
                  child: CustomPaint(
                    painter: const _PrizeFrame(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(21, 23, 21, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title != null) ...[
                            SizedBox(
                              height: 34,
                              child: expeditionText(
                                title,
                                size: 24,
                                weight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          body(ctx),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> receipt(
    String title,
    String kind,
    String value, {
    String? extra,
  }) async {
    if (!mounted) return;
    fx('correct');
    await _dialog(
      title,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(width: 2, color: gold),
              boxShadow: const [
                BoxShadow(color: Color(0xaa007dff), blurRadius: 24),
              ],
              gradient: const RadialGradient(
                colors: [
                  Color(0xff1681fa),
                  Color(0xff093899),
                  Color(0xff04144d),
                  Color(0xff1daaff),
                ],
                stops: [0, .72, .94, 1],
              ),
            ),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduced ? 1 : .48, end: 1),
                curve: Curves.easeOutBack,
                duration: Duration(milliseconds: reduced ? 0 : 470),
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: _giftPicture(kind, 88),
              ),
            ),
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 35,
            child: expeditionText(
              value,
              color: gold,
              size: 26,
              weight: FontWeight.w900,
            ),
          ),
          if (extra != null)
            SizedBox(
              height: 26,
              child: expeditionText(extra, size: 17, color: _mint),
            ),
          const SizedBox(height: 18),
          _modalKey('Oke', () => Navigator.pop(ctx, true)),
        ],
      ),
    );
  }

  Future<bool?> confirmSpin(List prizes) => _dialog(
    null,
    (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0x99011140),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xff3376d5)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: expeditionText('Hadiah', size: 14, color: _mint),
                    ),
                  ),
                  expeditionText('Peluang', size: 14, color: _mint),
                ],
              ),
              const SizedBox(height: 5),
              for (final entry in prizes)
                Container(
                  height: 41,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0x443b9fff))),
                  ),
                  child: Row(
                    children: [
                      _giftPicture(entry['kind'], 28),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: expeditionText(
                            '${entry['amount']} ${rewardNames[entry['kind']]}',
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      SizedBox(
                        width: 46,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: expeditionText(
                            '${entry['weight']}%',
                            color: gold,
                            size: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: _modalKey(
                'Batal',
                () => Navigator.pop(ctx, false),
                secondary: true,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              flex: 7,
              child: _modalKey(
                'Gunakan 2 Koin K',
                () => Navigator.pop(ctx, true),
                spend: true,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
