part of '../app.dart';

const panelSizes = <String, Size>{
  'settings': Size(1010, 1335),
  'collection': Size(1085, 1449),
  'profile': Size(1079, 1457),
  'spin': Size(1058, 1486),
  'shop': Size(911, 1726),
  'crown': Size(1024, 1536),
  'victory': Size(1080, 1416),
};
const panelNames = {
  'settings': 'panel-pengaturan',
  'collection': 'panel-koleksi',
  'profile': 'panel-profil',
  'spin': 'spin-wheel-revisi',
  'shop': 'toko-revisi',
  'crown': 'langgananmahkota',
  'victory': 'selamat-level-k3-poster',
  'hint': '01-kunci-jawaban',
  'leave': '02-keluar-level',
  'adfree': '03-bebas-iklan',
  'rockets': '04-lima-roket',
  'diamonds': '05-diamond-kuning',
  'hints': '06-kata-kunci',
  'chibi': '07-profil-anime-chibi',
};
const sectors = [
  ('diamonds', 10),
  ('diamonds', 25),
  ('hints', 1),
  ('rockets', 1),
  ('coins', 1),
  ('diamonds', 100),
];
bool wheelMatches(List? prizes) {
  if (prizes == null || prizes.length != sectors.length) return false;
  for (final (index, sector) in sectors.indexed) {
    final p = prizes[index];
    if (p['kind'] != sector.$1 ||
        p['amount'] != sector.$2 ||
        p['weight'] is! int) {
      return false;
    }
  }
  return true;
}

const rewardNames = {
  'diamonds': 'Diamond',
  'coins': 'Koin K',
  'hints': 'Bantuan',
  'rockets': 'Roket',
};
double spinTarget(double previous, int index, int count) =>
    previous + 4 + ((1 - index / count - previous % 1) % 1);

extension _Panels on _UniverseState {
  Widget panelView() => LayoutBuilder(
    builder: (context, c) {
      final size = panelSizes[panel] ?? const Size(1448, 866);
      final offer = !panelSizes.containsKey(panel);
      final width = min(
        c.maxWidth - 20,
        min(
          offer ? 510.0 : 430.0,
          max(300.0, (c.maxHeight - 20) * size.aspectRatio),
        ),
      );
      return Center(
        child: SingleChildScrollView(
          key: ValueKey(panel),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            width: width,
            child: Material(
              color: Colors.transparent,
              child: panel == 'packs'
                  ? packsView()
                  : panel == 'crown'
                  ? crownView()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        canvas(size, (s) {
                          final image = panelNames[panel]!;
                          final close = switch (panel) {
                            'settings' => box(847, 72, 133, 133),
                            'collection' => box(906, 78, 140, 140),
                            'profile' => box(899, 55, 135, 135),
                            'spin' => box(874, 40, 150, 150),
                            _ => box(1200, 48, 168, 168),
                          };
                          return [
                            ClipPath(
                              clipper: PanelOutline(panel),
                              child: panel == 'victory' && widget.media
                                  ? LoopArt(
                                      victory: true,
                                      active: foreground && !external,
                                    )
                                  : panel == 'settings' || offer
                                  ? panelSlices(s, image)
                                  : art(image),
                            ),
                            ...switch (panel) {
                              'settings' => settings(s),
                              'collection' => collection(s),
                              'profile' => profile(s),
                              'spin' => spin(s),
                              'shop' => shop(s),
                              'victory' => victory(s),
                              _ => offerView(s),
                            },
                            if (!['shop', 'crown', 'victory'].contains(panel))
                              s.hit(
                                switch (panel) {
                                  'leave' => 'Batal keluar',
                                  'hint' =>
                                    fromHint == 'settings'
                                        ? 'Kembali ke pengaturan'
                                        : 'Kembali bermain',
                                  _ => offer ? 'Kembali ke Toko' : 'Tutup',
                                },
                                close,
                                back,
                              ),
                          ];
                        }),
                        if (panel == 'hint' &&
                            !ads.canWatch(Prize.hints) &&
                            !external)
                          note(adStatus(Prize.hints)),
                        if (products.containsKey(panel) &&
                            !game.available(panel))
                          note(
                            'Periksa koneksi internet untuk menggunakan Koin K.',
                          ),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
  // The text control in the header dismisses these dialogs. Join the trim below
  // the primary action to the original lower edge without the duplicate row.
  Widget panelSlices(Plane s, String image) {
    final source = panel == 'settings'
        ? const Size(1010, 1557)
        : const Size(1448, 1086);
    final cut = switch (panel) {
      'settings' => 1110.0,
      'hint' => 675.0,
      'adfree' => 729.0,
      'rockets' => 709.0,
      _ => 690.0,
    };
    final spacing = panel == 'settings' ? 68.0 : 0.0;
    final tail = s.size.height - cut - spacing;
    return Stack(
      children: [
        s.at(
          box(0, 0, source.width, cut),
          Sprite(image, source, box(0, 0, source.width, cut)),
        ),
        if (spacing > 0)
          s.at(
            box(0, cut - 1, source.width, spacing + 2),
            Sprite(image, source, box(0, 1105, 1010, 6)),
          ),
        s.at(
          box(0, cut + spacing, source.width, tail),
          Sprite(
            image,
            source,
            panel == 'settings'
                ? box(79, source.height - tail, 817, tail)
                : box(0, source.height - tail, source.width, tail),
          ),
        ),
      ],
    );
  }

  Widget note(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 13, color: Color(0xfffff5cc)),
    ),
  );
  Widget field(
    String text, {
    Color color = Colors.white,
    Color bg = navy,
    double size = 22,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(bg, Colors.blue, .12)!, bg],
      ),
    ),
    child: Center(
      child: fitText(text, color: color, size: size),
    ),
  );
  Widget buttonLabel(String text, {Widget? face}) => Center(
    child: FractionallySizedBox(
      widthFactor: .83,
      heightFactor: .58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff46d700), Color(0xff0d9200)],
          ),
        ),
        child: Center(child: face ?? fitText(text, size: 19)),
      ),
    ),
  );
  Widget patch(String image, Rect rect) =>
      Sprite(image, panelSizes[panel]!, rect);
  Widget control(
    Plane s,
    String label,
    Rect r,
    VoidCallback? onTap, {
    Widget? overlay,
  }) {
    return s.hit(
      label,
      r,
      onTap == null
          ? null
          : () {
              fx();
              onTap();
            },
      glow: r.deflate(r.height * .07),
      child: onTap != null
          ? overlay
          : Stack(
              fit: StackFit.expand,
              children: [
                ?overlay,
                Center(
                  child: FractionallySizedBox(
                    widthFactor: .92,
                    heightFactor: .79,
                    child: const DecoratedBox(
                      decoration: ShapeDecoration(
                        color: Color(0x55061b44),
                        shape: StadiumBorder(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> settings(Plane s) {
    void toggle(bool music) => guard(() async {
      if (music) {
        game.music = !game.music;
      } else {
        game.sound = !game.sound;
      }
      updateAudio();
      await game.preferences();
    });
    return [
      for (final (index, label, enabled) in [
        (0, 'Beranda', true),
        (1, 'SFX', game.sound),
        (2, 'Musik', game.music),
      ])
        s.hit(
          index == 0 ? label : '$label ${enabled ? 'aktif' : 'mati'}',
          box(80 + index * 304, 316, 235, 235),
          () {
            fx();
            if (index == 0) {
              leave('menu');
            } else {
              toggle(index == 2);
            }
          },
          child: enabled
              ? null
              : Center(
                  child: FractionallySizedBox(
                    widthFactor: .76,
                    heightFactor: .76,
                    child: Transform.rotate(
                      angle: -pi / 4,
                      child: Center(
                        child: FractionallySizedBox(
                          widthFactor: .94,
                          heightFactor: .115,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              shape: const StadiumBorder(
                                side: BorderSide(
                                  color: Color(0xff441839),
                                  width: 1.2,
                                ),
                              ),
                              color: const Color(0xffff4545),
                              shadows: const [
                                BoxShadow(
                                  color: Color(0x88031548),
                                  blurRadius: 2,
                                  offset: Offset(1, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      s.at(
        box(406, 542, 198, 56),
        Stack(
          fit: StackFit.expand,
          children: [
            Sprite(
              'panel-pengaturan',
              const Size(1010, 1557),
              box(610, 542, 32, 56),
            ),
            Center(
              child: FittedBox(
                child: Text(
                  'SFX',
                  style: TextStyle(
                    fontSize: 47 * s.scale,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    color: const Color(0xff54280e),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      s.at(
        box(130, 1118, 750, 65),
        Center(
          child: fitText(
            'Kunci jawaban yang dimiliki  ${p.hints}',
            size: 16,
            color: const Color(0xff54280e),
          ),
        ),
      ),
      s.hit(
        'Data dan izin',
        box(18, 79, 118, 118),
        () {
          fx();
          _dialog('Data dan izin', settingsLinks);
        },
        child: const CustomPaint(painter: _DataShield()),
      ),
      control(s, 'Toko', box(53, 624, 905, 181), () => open('shop')),
      control(
        s,
        'Dapatkan satu bantuan',
        box(50, 814, 910, 158),
        () => open('hint'),
      ),
      for (var i = 0; i < 5; i++)
        s.at(
          box(155 + 152 * i, 1004, 85, 85),
          Semantics(
            label: i == 0 ? '${p.hints} bantuan' : null,
            child: circle(
              FittedBox(
                child: Icon(
                  Icons.lightbulb_outline,
                  size: 23,
                  color: i < p.hints ? teal : Colors.white,
                ),
              ),
              color: i < p.hints ? gold : const Color(0xffbcbdb6),
            ),
          ),
        ),
    ];
  }

  List<Widget> collection(Plane s) => [
    s.at(box(152, 481, 110, 110), currency(true)),
    for (final (value, y) in [
      (p.diamonds, 310),
      (p.coins, 490),
      (p.rockets, 671),
    ])
      s.at(
        box(765, y, 180, 77),
        field(
          '$value',
          color: const Color(0xffffef55),
          bg: const Color(0xff032b80),
        ),
      ),
    control(s, 'Toko', box(77, 841, 928, 180), () => open('shop')),
    s.hit(
      'Beli Koin K',
      box(77, 1043, 928, 181),
      () => open('packs'),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: .91,
          heightFactor: .75,
          child: keyFace('Beli Koin K', fontSize: 20),
        ),
      ),
    ),
  ];
  Widget photo(String value) => ClipOval(
    child: value == 'chibi'
        ? Sprite(
            '07-profil-anime-chibi',
            const Size(1448, 1086),
            box(112, 264, 202, 202),
          )
        : art('pprofil'),
  );
  List<Widget> profile(Plane s) => [
    s.at(box(430, 254, 217, 217), photo(avatar)),
    if (p.chibi)
      s.hit('Ganti foto', box(711, 310, 297, 112), () {
        avatar = avatar == 'chibi' ? 'K' : 'chibi';
        fx();
        refresh();
      }, child: keyFace('Ganti foto', fontSize: 14)),
    for (final (value, x) in [(p.completed.length, 271), (p.unlocked, 649)])
      s.at(box(x, 506, 177, 77), field('$value', bg: const Color(0xff063591))),
    s.at(
      box(123, 799, 827, 88),
      ColoredBox(
        color: const Color(0xff041437),
        child: TextField(
          controller: name,
          maxLength: 24,
          textAlignVertical: TextAlignVertical.center,
          style: TextStyle(
            fontSize: min(18, 52 * s.scale),
            color: Colors.white,
          ),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 5),
            isDense: true,
            filled: false,
            hintText: 'Nama penjelajah',
            counterText: '',
            border: InputBorder.none,
          ),
        ),
      ),
    ),
    s.at(
      box(65, 937, 950, 168),
      patch('panel-profil', box(200, 1315, 650, 24)),
    ),
    s.hit(
      'Album kartu pos',
      box(199, 962, 681, 125),
      () {
        fx();
        open('album');
      },
      child: marked(
        keyFace(
          'Album ${Expedition.collected(p)} dari ${Expedition.values.length}',
          fontSize: 14,
        ),
        'album',
        unreadCards,
      ),
    ),
    control(
      s,
      'Simpan',
      box(125, 1107, 831, 192),
      () => guard(() async {
        await game.act({
          'action': 'profile',
          'name': name.text.trim().isEmpty ? 'Penjelajah' : name.text.trim(),
          'avatar': avatar,
        });
        open('');
      }),
    ),
  ];
  Widget settingsLinks(BuildContext ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextButton(
        onPressed: () => guard(() async {
          if (!await launchUrl(
            Uri.parse('https://k3.azuriumstore.web.id/privacy'),
            mode: LaunchMode.externalApplication,
          )) {
            throw const GameError('Halaman tidak dapat dibuka.');
          }
        }),
        child: const Text('Penggunaan data'),
      ),
      if (game.sync?.device == true)
        TextButton(
          onPressed: () => guard(() async {
            final uri = Uri(
              scheme: 'mailto',
              path: 'azuriumstudio@gmail.com',
              query:
                  'subject=Penghapusan%20data%20K3&body=ID%20K3%20${Uri.encodeComponent(game.sync!.owner)}',
            );
            if (!await launchUrl(uri)) {
              throw const GameError(
                'Hubungi azuriumstudio@gmail.com untuk penghapusan data.',
              );
            }
          }),
          child: const Text('Penghapusan data'),
        ),
      if (ads.privacyRequired)
        TextButton(onPressed: ads.privacy, child: const Text('Pilihan iklan')),
      TextButton(
        onPressed: () => showLicensePage(
          context: context,
          applicationName: 'Kosa Kata Kita (K3)',
          applicationVersion: '8.0.7',
        ),
        child: const Text('Lisensi'),
      ),
      _modalKey('Tutup', () => Navigator.pop(ctx)),
    ],
  );
  List<Widget> shop(Plane s) => [
    s.at(box(222, 1330, 470, 50), patch('toko-revisi', box(222, 1380, 470, 8))),
    s.at(box(77, 1529, 755, 146), patch('toko-revisi', box(77, 1380, 755, 8))),
    s.at(box(608, 52, 77, 47), field('${p.diamonds}', size: 14)),
    s.at(box(803, 52, 66, 47), field('${p.coins}', size: 14)),
    s.hit(
      fromShop == 'settings' ? 'Kembali ke pengaturan' : 'Kembali ke Koleksi',
      box(35, 27, 149, 134),
      back,
    ),
    for (final (id, rect) in [
      ('rockets', box(234, 530, 206, 76)),
      ('hints', box(656, 530, 200, 76)),
      ('diamonds', box(233, 772, 207, 76)),
      ('adfree', box(656, 772, 201, 76)),
      ('chibi', box(452, 1033, 382, 111)),
    ])
      control(
        s,
        'Beli ${products[id]!.$1}',
        rect,
        () => open(id),
        overlay: id == 'chibi' && p.chibi ? buttonLabel('Dimiliki') : null,
      ),
    s.hit(
      'Beli Koin K',
      box(104, 1538, 700, 118),
      () => open('packs'),
      child: keyFace('Beli Koin K', tone: KeyTone.amber, fontSize: 18),
    ),
    control(
      s,
      'Lihat Paket Mahkota',
      box(89, 1392, 731, 132),
      () => open('crown'),
    ),
  ];
  List<Widget> offerView(Plane s) {
    if (panel == 'hint') {
      return [
        control(
          s,
          'Tonton iklan',
          box(125, 470, 1195, 203),
          ads.canWatch(Prize.hints) ? () => watch(Prize.hints) : null,
        ),
      ];
    }
    final buy = switch (panel) {
      'adfree' => box(140, 529, 1165, 194),
      'rockets' => box(140, 511, 1165, 194),
      _ => box(135, 485, 1165, 200),
    };
    if (panel == 'leave') {
      return [
        s.at(
          box(82, 228, 1298, 253),
          ClipPath.shape(
            shape: const BeveledRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xff13348a),
                    Color(0xff051d64),
                    Color(0xff021142),
                  ],
                ),
              ),
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: .94,
                  heightFactor: .83,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Kata yang sudah ditemukan\ntetap tersimpan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        control(s, 'Lanjut keluar', buy, () => move(destination)),
      ];
    }
    final owned = panel == 'chibi' && p.chibi;
    return [
      control(
        s,
        owned ? 'Dimiliki' : 'Beli',
        buy,
        !owned
            ? () => guard(() async {
                if (!game.available(panel)) await game.connect();
                if (!game.available(panel)) {
                  throw const GameError(
                    'Periksa harga di Toko lalu coba lagi.',
                  );
                }
                final product = panel;
                await game.act({'action': 'buy', 'product': product});
                if (!mounted) return;
                open('shop');
                await receipt(
                  'Pembelian berhasil',
                  product,
                  products[product]!.$1,
                );
              })
            : null,
        overlay: owned ? buttonLabel('Dimiliki') : null,
      ),
    ];
  }

  bool get crownActive =>
      game.live &&
      (game.state?['economy']?['crownUntil'] as int? ?? 0) > game.sync!.now;
  int get crownGiftEnd =>
      game.state?['economy']?['crownGiftUntil'] as int? ??
      game.state?['economy']?['crownUntil'] as int? ??
      0;
  bool get giftPeriodOpen => crownActive && game.sync!.now < crownGiftEnd;
  bool get lastCrownDay =>
      crownGiftEnd <=
      (wibDay(game.now) + 1) * Duration.millisecondsPerDay -
          7 * Duration.millisecondsPerHour;
  bool get canClaimCrown =>
      giftPeriodOpen && game.state!['economy']['lastCrown'] != wibDay(game.now);
  bool get canBuy =>
      billing.ready &&
      billing.product != null &&
      !busy &&
      !billing.waiting &&
      !crownActive;
  void purchase({bool restore = false, String sku = 'k3_mahkota'}) =>
      guard(() async {
        external = true;
        updateAudio();
        try {
          await billing.start(restore: restore, sku: sku);
        } finally {
          if (!billing.waiting || restore) {
            external = false;
            updateAudio();
          }
        }
      });
  Widget framed(Widget child) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff102f94), Color(0xff160955), Color(0xff090e40)],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xff7edbff), width: 1.6),
      boxShadow: const [BoxShadow(color: Color(0x663d71ff), blurRadius: 22)],
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
  Widget shopAction(
    String title,
    VoidCallback? tap, {
    KeyTone tone = KeyTone.green,
  }) => SizedBox(
    width: double.infinity,
    height: 50,
    child: Press(
      title,
      tap,
      keyFace(title, tone: tap == null ? KeyTone.muted : tone, fontSize: 18),
    ),
  );
  Widget crownView() {
    final active = crownActive, claim = canClaimCrown;
    final offer = billing.product;
    final pending = checking || billing.waiting;
    final action = active
        ? (claim
              ? 'Ambil hadiah'
              : giftPeriodOpen
              ? 'Sudah diambil'
              : 'Periode selesai')
        : canBuy
        ? 'Berlangganan'
        : pending
        ? 'Memeriksa'
        : 'Coba lagi';
    final until = active
        ? DateTime.fromMillisecondsSinceEpoch(
            game.state!['economy']['crownUntil'],
            isUtc: true,
          ).add(const Duration(hours: 7))
        : null;
    final status = active
        ? 'Aktif hingga ${until!.day}/${until.month}/${until.year}'
        : canBuy
        ? '${offer!.price} per minggu'
        : pending
        ? 'Memeriksa Google Play'
        : 'Mahkota mingguan';
    return framed(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          canvas(
            const Size(1024, 1070),
            (s) => [
              const Sprite(
                'langgananmahkota',
                Size(1024, 1536),
                Rect.fromLTWH(0, 0, 1024, 1070),
              ),
              s.hit(
                fromCrown == 'shop' ? 'Kembali ke Toko' : 'Kembali',
                box(20, 20, 116, 116),
                back,
                child: backIcon(),
              ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xff140a55)],
                      stops: [.976, 1],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
            child: Column(
              children: [
                expeditionText(status, size: 21, color: gold),
                const SizedBox(height: 6),
                Text(
                  active
                      ? (claim
                            ? 'Ambil sebelum pukul 00.00 WIB'
                            : lastCrownDay
                            ? 'Jatah hadiah minggu ini selesai'
                            : 'Hadiah berikutnya pukul 00.00 WIB')
                      : canBuy
                      ? 'Hadiah harian hangus pukul 00.00 WIB. Langganan diperpanjang setiap minggu hingga dibatalkan di Google Play.'
                      : pending
                      ? 'Menghubungkan ke Google Play'
                      : 'Periksa internet dan pastikan K3 dipasang dari Google Play.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xffdceaff),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                shopAction(
                  action,
                  active
                      ? claim
                            ? () => guard(() async {
                                final result = await game.act({
                                  'action': 'crown-daily',
                                  'claimDay': wibDay(game.now),
                                });
                                if (result['claimed'] == true) {
                                  await receipt(
                                    'Hadiah Mahkota',
                                    'crown',
                                    '150 Diamond',
                                    extra: '20 Roket',
                                  );
                                } else {
                                  notice('Hadiah hari ini sudah diambil.');
                                }
                              })
                            : null
                      : canBuy
                      ? purchase
                      : pending
                      ? null
                      : () => checkServices(products: true),
                ),
                TextButton(
                  onPressed: () => guard(() async {
                    if (!await launchUrl(
                      Uri.parse(
                        'https://play.google.com/store/account/subscriptions?sku=k3_mahkota&package=com.games.k3',
                      ),
                      mode: LaunchMode.externalApplication,
                    )) {
                      throw const GameError('Google Play belum tersedia.');
                    }
                  }),
                  child: const Text(
                    'Kelola langganan di Google Play',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xfface5ff)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget packsView() => framed(
    Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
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
                  Padding(padding: const EdgeInsets.all(4), child: backIcon()),
                ),
              ),
              Expanded(child: expeditionText('Paket Koin K', size: 24)),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 12),
          for (final entry in Billing.packs.entries)
            if (entry.key != 'k3_bebas_48j' || (!crownActive && !p.adFree))
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x99042160),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xff507dd9)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox.square(
                          dimension: 42,
                          child: entry.key == 'k3_bebas_48j'
                              ? ClipOval(
                                  child: Sprite(
                                    'toko-revisi',
                                    const Size(911, 1726),
                                    box(489, 664, 157, 157),
                                  ),
                                )
                              : FittedBox(child: currency(true)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.value.$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                              Text(
                                billing.offers[entry.key]?.price ??
                                    (checking
                                        ? 'Memeriksa harga'
                                        : 'Harga belum dimuat'),
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (billing.offered(entry.key) &&
                        billing.offers.containsKey(entry.key)) ...[
                      const SizedBox(height: 9),
                      shopAction(
                        'Beli',
                        billing.waiting ? null : () => purchase(sku: entry.key),
                      ),
                    ],
                  ],
                ),
              ),
          if (!checking &&
              Billing.packs.keys.any(
                (sku) =>
                    !billing.offers.containsKey(sku) &&
                    (sku != 'k3_bebas_48j' || !p.adFree),
              ))
            shopAction(
              'Muat ulang harga',
              () => checkServices(products: true),
              tone: KeyTone.blue,
            ),
          if (Billing.approved)
            TextButton(
              onPressed: billing.waiting
                  ? null
                  : () async {
                      if (!game.live) await checkServices(products: true);
                      if (mounted) purchase(restore: true);
                    },
              child: const Text('Pulihkan pembelian'),
            ),
        ],
      ),
    ),
  );
  List<Widget> victory(Plane s) {
    return [
      // The blue level selector already handles returning to the level list.
      s.at(
        box(884, 56, 137, 140),
        const DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xff0b2256), Color(0xff0b2256), Color(0x000b2256)],
              stops: [0, .75, 1],
            ),
          ),
        ),
      ),
      s.at(
        box(98, 694, 884, 350),
        const FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.square(
            dimension: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Color(0xff102d6e),
                    Color(0xff102d6e),
                    Color(0x00102d6e),
                  ],
                  stops: [0, .8, 1],
                ),
              ),
            ),
          ),
        ),
      ),
      s.at(
        box(180, 739, 720, 247),
        Column(
          children: [
            Expanded(child: fitText('Level $id selesai', size: 21)),
            if (cardReward?['diamonds'] case final int n when n > 0)
              Expanded(
                flex: 2,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      label: 'Hadiah $n Diamond',
                      excludeSemantics: true,
                      child: TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: reduced ? 0 : 480),
                        curve: Curves.easeOutBack,
                        tween: Tween(begin: reduced ? 1 : .5, end: 1),
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 19,
                            vertical: 4,
                          ),
                          decoration: ShapeDecoration(
                            color: const Color(0xff061b55),
                            shadows: const [
                              BoxShadow(
                                color: Color(0x88599dff),
                                blurRadius: 11,
                              ),
                            ],
                            shape: const StadiumBorder(
                              side: BorderSide(color: gold, width: 1.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _giftPicture('diamonds', 32),
                              const SizedBox(width: 9),
                              expeditionText(
                                '+$n',
                                size: 24,
                                color: gold,
                                weight: FontWeight.w900,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: fitText(
                  '${level.words.length} kata ditemukan',
                  size: 14,
                  bold: false,
                ),
              ),
          ],
        ),
      ),
      s.hit('Klik selanjutnya', box(88, 1027, 904, 125), () => start(id + 1)),
      s.hit(
        'Pilih Level',
        box(88, 1184, 904, 125),
        () => leaveResult('levels'),
      ),
    ];
  }

  List<Widget> spin(Plane s) {
    // Keep the last confirmed wheel visible during the server recheck.
    final snapshot = game.state ?? (busy || checking ? game.sync?.state : null);
    final eco = snapshot?['economy'];
    final free = eco?['freeSpin'] == true;
    final prizes = snapshot?['spinRewards'] as List?;
    final available = prizes != null && wheelMatches(prizes);
    final label = free ? 'Putar Gratis' : 'Gunakan 2 Koin K';
    final status = !available
        ? ''
        : free
        ? 'Satu putaran gratis setiap hari'
        : 'Gratis lagi pukul 00.00 WIB';
    final reel = box(190, 254, 670, 662),
        hub = box(445, 502, 164, 164),
        pointer = box(485, 206, 84, 82);
    return [
      s.at(
        reel,
        ClipOval(
          child: AnimatedRotation(
            turns: turns,
            duration: Duration(milliseconds: reduced ? 0 : 3200),
            curve: Curves.easeInOutCubic,
            // The printed pointer also touches the green sector. Fill the sliver
            // with a clean part of that sector so only the fixed pointer remains.
            child: Stack(
              fit: StackFit.expand,
              children: [
                patch('spin-wheel-revisi', reel),
                Align(
                  alignment: Alignment.topCenter,
                  child: FractionallySizedBox(
                    widthFactor: .092,
                    heightFactor: .054,
                    child: patch('spin-wheel-revisi', box(470, 265, 23, 24)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      s.at(hub, ClipOval(child: patch('spin-wheel-revisi', hub))),
      s.at(
        pointer,
        ClipPath(
          clipper: ArrowClip(),
          child: patch('spin-wheel-revisi', pointer),
        ),
      ),
      s.at(
        box(78, 1246, 640, 82),
        patch('spin-wheel-revisi', box(78, 1308, 640, 20)),
      ),
      s.at(box(74, 968, 910, 72), field(status, size: 14)),
      control(
        s,
        available ? label : 'Coba lagi',
        box(78, 1048, 900, 190),
        available
            ? () => roll(prizes, free)
            : checking
            ? null
            : () => checkServices(),
        overlay: buttonLabel(
          available
              ? label
              : checking
              ? 'Menyiapkan'
              : 'Coba lagi',
          face: available && !free ? _spendLabel() : null,
        ),
      ),
    ];
  }

  void roll(List prizes, bool free) => guard(() async {
    // Recheck another device's use of the free spin before posting a debit.
    await game.act();
    if (!mounted || !foreground || panel != 'spin') return;
    final latest = game.state?['spinRewards'] as List?;
    if (!wheelMatches(latest) ||
        game.state?['economy']['freeSpin'] != free ||
        prizes.indexed.any((e) => e.$2['weight'] != latest![e.$1]['weight'])) {
      throw const GameError(
        'Status putaran berubah. Periksa kembali sebelum memutar.',
      );
    }
    if (!free) {
      if (p.coins < 2) {
        throw const GameError(
          'Butuh 2 Koin K. Putaran gratis kembali pukul 00.00 WIB.',
        );
      }
      final confirm = await confirmSpin(prizes);
      if (confirm != true ||
          !mounted ||
          !foreground ||
          panel != 'spin' ||
          updateRequired) {
        return;
      }
    }
    final result = await game.act({
      'action': 'spin',
      if (game.sync?.device == true) 'free': free,
    });
    final int index = result['index'];
    if (!mounted) return;
    if (index < 0 ||
        index >= prizes.length ||
        result['prize']['kind'] != sectors[index].$1 ||
        result['prize']['amount'] != sectors[index].$2) {
      throw const GameError(
        'Hasil sudah diproses. Periksa Koleksi dan perbarui aplikasi.',
      );
    }
    turns = spinTarget(turns, index, prizes.length);
    refresh();
    fx();
    if (!reduced) {
      await Future<void>.delayed(const Duration(milliseconds: 3250));
    }
    if (!mounted) return;
    final prize = result['prize'];
    await receipt(
      'Hadiah putaran',
      prize['kind'],
      '${prize['amount']} ${rewardNames[prize['kind']]}',
    );
  });
}

class ArrowClip extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(size.width / 2, size.height)
    ..close();
  @override
  bool shouldReclip(ArrowClip old) => false;
}

class _DataShield extends CustomPainter {
  const _DataShield();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 48, size.height / 48);
    const rect = Rect.fromLTWH(0, 0, 48, 48);
    final paint = Paint();
    for (final (r, colors) in [
      (
        23.0,
        const [
          Color(0xfffff8d8),
          Color(0xffffbf37),
          Color(0xff94530a),
          Color(0xffffdf76),
        ],
      ),
      (20.0, const [Color(0xff051637), Color(0xff8bedff)]),
      (18.5, const [Color(0xff289bff), Color(0xff064cc6), Color(0xff031b83)]),
    ]) {
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(rect);
      c.drawCircle(rect.center, r, paint);
    }
    paint.shader = null;
    final shield = Path()
      ..moveTo(24, 11)
      ..lineTo(35, 15)
      ..lineTo(35, 23)
      ..quadraticBezierTo(35, 31, 24, 37)
      ..quadraticBezierTo(13, 31, 13, 23)
      ..lineTo(13, 15)
      ..close();
    c.drawPath(shield, paint..color = Colors.white);
    c.drawPath(
      Path()
        ..moveTo(24, 15)
        ..lineTo(31.5, 17.7)
        ..lineTo(31.5, 23)
        ..quadraticBezierTo(31.5, 29, 24, 33)
        ..close(),
      paint..color = const Color(0xff1c66cf),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_DataShield oldDelegate) => false;
}
