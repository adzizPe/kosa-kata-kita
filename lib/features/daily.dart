part of '../app.dart';

Widget _prizeIcon(Prize kind, double size) => SizedBox.square(
  dimension: size,
  child: ClipOval(
    child: switch (kind) {
      Prize.diamonds => FittedBox(child: currency(false)),
      Prize.hints => Sprite(
        'bulb',
        const Size(780, 1688),
        box(647, 1184, 81, 81),
      ),
      Prize.rockets => Sprite(
        'panel-koleksi',
        const Size(1085, 1449),
        box(144, 655, 120, 120),
      ),
    },
  ),
);

class _AttendanceCalendar extends CustomPainter {
  const _AttendanceCalendar();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 72, size.height / 72);
    void plate(
      double x,
      double y,
      double w,
      double h,
      double r,
      List<int> colors,
    ) {
      final rect = Rect.fromLTWH(x, y, w, h);
      c.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(r)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors.map(Color.new).toList(),
          ).createShader(rect),
      );
    }

    c.drawCircle(
      const Offset(36, 37),
      31,
      Paint()
        ..color = const Color(0x994cbaff)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    plate(4, 10, 64, 59, 15, [0xff1a3273, 0xff001344]);
    plate(6, 10, 60, 56, 13, [0xffe3fcff, 0xff50eaff, 0xff216af1]);
    plate(8, 12, 56, 51, 11, [0xff265bc2, 0xff002077]);
    plate(10, 14, 52, 45, 9, [0xffffffff, 0xffe7fbff, 0xff86c5ff]);
    plate(10, 13, 52, 16, 7, [0xfffff392, 0xffffbc13, 0xffff7900]);
    plate(10, 23, 52, 6, 1, [0xffffa500, 0xffef5803]);
    for (final x in [19.0, 45.0]) {
      plate(x - 1, 5, 10, 18, 5, [0xff142e70, 0xff7c3803]);
      plate(x, 5, 8, 16, 4, [0xffaefaff, 0xff279eff, 0xff074acb]);
      plate(x + 1, 6, 5, 5, 3, [0xffffffff, 0xff82e5ff]);
    }
    final star = Path();
    for (int i = 0; i < 10; i++) {
      final a = pi * i / 5 - pi / 2;
      final r = i.isEven ? 14.0 : 7.4;
      final x = 36 + cos(a) * r, y = 44 + sin(a) * r;
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    c.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xff99440b),
    );
    c.drawPath(
      star,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffffee1), Color(0xffffdc14), Color(0xffff8400)],
        ).createShader(const Rect.fromLTWH(22, 30, 28, 28)),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_AttendanceCalendar oldDelegate) => false;
}

class _DayTile extends StatelessWidget {
  final Daily daily;
  final int index;
  const _DayTile(this.daily, this.index);

  @override
  Widget build(BuildContext context) {
    final (kind, n) = daily.gift(index);
    final taken = daily.taken(index);
    final available = index == daily.index && !taken;
    final expired = index < daily.index && !taken;
    final accent = taken
        ? _mint
        : available
        ? gold
        : expired
        ? const Color(0xffa4b7d2)
        : const Color(0xff73c1ff);
    final status = taken
        ? 'Diambil'
        : available
        ? 'Bisa diambil'
        : expired
        ? (daily.hasHistory(index) ? 'Lewat' : 'Selesai')
        : 'Belum tersedia';
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withAlpha(available || taken ? 255 : 135),
          width: available || taken ? 2 : 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: taken
              ? const [Color(0xff087b64), Color(0xff024038)]
              : available
              ? const [Color(0xff72500d), Color(0xff422040)]
              : const [Color(0xff133984), Color(0xff081e4f)],
        ),
        boxShadow: available
            ? const [BoxShadow(color: Color(0x5bffb91f), blurRadius: 10)]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 16,
            child: expeditionText('Hari ${index + 1}', size: 13, color: accent),
          ),
          _prizeIcon(kind, taken || expired ? 26 : 32),
          SizedBox(height: 18, child: expeditionText('$n', size: 16)),
          if (taken || expired)
            SizedBox(
              height: 15,
              child: expeditionText(status, size: 12, color: accent),
            ),
        ],
      ),
    );
    return Expanded(
      child: Semantics(
        label: 'Hari ${index + 1}, $n ${kind.label}, $status',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: SizedBox(
            height: 94,
            child: marked(tile, 'daily-gift', available),
          ),
        ),
      ),
    );
  }
}

extension _DailyRewards on _UniverseState {
  String adStatus(Prize kind) {
    if (!ads.supports(kind)) return 'Hadiah iklan ini belum tersedia.';
    if (!ads.ready) return 'Iklan belum tersedia. Kamu tetap bisa bermain.';
    if (p.daily.remaining(kind, game.now) == 0) {
      return kind == Prize.diamonds
          ? 'Jatah hari ini habis. Kembali besok.'
          : 'Batas bantuan dan Roket tercapai. Coba lagi nanti.';
    }
    return 'Iklan belum tersedia.';
  }

  void watch(Prize kind) => guard(() async {
    final origin = panel;
    external = true;
    updateAudio();
    try {
      final message = await ads.reward(
        kind,
        () => mounted && panel == origin && foreground,
      );
      if (!mounted) return;
      if (kind != Prize.diamonds) backFromAd(origin);
      notice(message);
    } finally {
      external = false;
      updateAudio();
    }
  });

  void backFromAd(String origin) => open(origin == 'hint' ? fromHint : '');

  void collectToday() => guard(() async {
    final gift = await game.claimDaily();
    await claimedToday();
    if (!mounted) return;
    fx('correct');
    notice('${gift.$2} ${gift.$1.label} masuk ke inventori.');
  });

  Widget rewardsView() {
    final daily = p.daily;
    final rocket = panel == 'rocketAd';
    final today = daily.day == wibDay(game.now);
    final gift = daily.gift(daily.index);
    final ready = game.dailySupported && today;
    final canClaim = ready && !daily.claimed;
    Widget line(String text, {Color color = Colors.white, double size = 13}) =>
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: size,
            height: 1.32,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        );
    Widget action(String title, VoidCallback tap, KeyTone tone) => SizedBox(
      height: 50,
      width: double.infinity,
      child: Press(title, tap, keyFace(title, tone: tone, fontSize: 18)),
    );
    final remaining = daily.remaining(Prize.diamonds, game.now);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 398),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xff70dcff), width: 2),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff124398),
                  Color(0xff061b55),
                  Color(0xff04133a),
                ],
                stops: [0, .42, 1],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x69109aff), blurRadius: 23),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 48,
                      child: Press(
                        'Kembali',
                        back,
                        Transform.translate(
                          offset: const Offset(-6, 0),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: backIcon(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: expeditionText(
                        rocket ? 'Roket' : 'Hadiah harian',
                        size: 26,
                        weight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 28),
                  ],
                ),
                const SizedBox(height: 8),
                if (rocket) ...[
                  _prizeIcon(Prize.rockets, 78),
                  const SizedBox(height: 12),
                  line('Satu Roket membuka satu kata.', size: 16),
                  const SizedBox(height: 14),
                  if (ads.canWatch(Prize.rockets))
                    action(
                      'Tonton iklan untuk 1 Roket',
                      () => watch(Prize.rockets),
                      KeyTone.green,
                    )
                  else
                    line(adStatus(Prize.rockets), color: _mint),
                ] else if (!ready) ...[
                  line(
                    !game.dailySupported
                        ? 'Hadiah akun belum tersedia.'
                        : 'Periksa tanggal perangkat atau sambungkan ulang akun.',
                  ),
                ] else ...[
                  expeditionText(
                    daily.streak == 1
                        ? 'Hari pertama'
                        : '${daily.streak} hari berturut-turut',
                    size: 19,
                    color: _mint,
                  ),
                  const SizedBox(height: 6),
                  line(
                    'Bonus hari ketujuh bertambah setiap minggu tanpa putus.',
                    color: const Color(0xffccdeff),
                  ),
                  const SizedBox(height: 12),
                  for (final row in [
                    [0, 1, 2, 3],
                    [4, 5, 6],
                  ])
                    Row(children: [for (final i in row) _DayTile(daily, i)]),
                  const SizedBox(height: 12),
                  if (canClaim)
                    action(
                      'Ambil ${gift.$2} ${gift.$1.label}',
                      collectToday,
                      KeyTone.green,
                    )
                  else
                    SizedBox(
                      height: 46,
                      child: Center(
                        child: expeditionText(
                          'Hadiah hari ini sudah diambil',
                          size: 17,
                          color: _mint,
                        ),
                      ),
                    ),
                  const SizedBox(height: 7),
                  line(
                    'Mulai lagi pukul 00.00 WIB',
                    size: 12,
                    color: const Color(0xffb6ceff),
                  ),
                  if (androidReminder)
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Pengingat harian',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Sekitar pukul 19.00 WIB',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: reminder,
                      onChanged: (_) => toggleReminder(),
                    ),
                  if (ads.supports(Prize.diamonds) && Ads.enabled) ...[
                    const Divider(height: 24, color: Color(0xff335f98)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _prizeIcon(Prize.diamonds, 28),
                        const SizedBox(width: 7),
                        Flexible(
                          child: expeditionText(
                            'Diamond Kuning',
                            size: 18,
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    line(
                      'Setiap iklan selesai memberi 1, 2, atau 3 Diamond secara acak dengan peluang sama.',
                    ),
                    const SizedBox(height: 8),
                    if (ads.canWatch(Prize.diamonds))
                      action(
                        'Tonton iklan',
                        () => watch(Prize.diamonds),
                        KeyTone.blue,
                      )
                    else
                      line(adStatus(Prize.diamonds), color: _mint),
                    if (remaining > 0)
                      line(
                        'Tersisa $remaining dari 2 kesempatan hari ini',
                        color: _mint,
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
