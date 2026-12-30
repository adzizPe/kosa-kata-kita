part of '../app.dart';

const panelSizes = <String, Size>{
  'settings': Size(1010, 1267),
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
const inactive = 'Paket Mahkota kamu belum aktif. Lakukan pembelian sekarang.';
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
              color: panel == 'account' ? navy : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: panel == 'account' ? Clip.antiAlias : Clip.none,
              child: panel == 'account'
                  ? accountView()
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
                              'crown' => crown(s),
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
                        if (panel == 'crown') terms(),
                        if (panel == 'shop' && billing.ready && !game.practice)
                          for (final entry in billing.offers.entries)
                            if (entry.key != 'k3_bebas_48j' ||
                                (!crownActive &&
                                    game.state?['economy']?['adFree'] == false))
                              FilledButton(
                                onPressed: busy || billing.waiting
                                    ? null
                                    : () => purchase(sku: entry.key),
                                child: Text(
                                  '${Billing.packs[entry.key]!.$1} · ${entry.value.price}',
                                ),
                              ),
                        if (panel == 'shop' && !game.online)
                          note(
                            game.practice
                                ? 'Latihan lokal • Inventori terpisah dari akun.'
                                : 'Gunakan Diamond lokal untuk membeli bantuan dan Roket.',
                          ),
                        if (panel == 'hint' && !ads.canWatch(Prize.hints))
                          note(adStatus(Prize.hints)),
                        if (products.containsKey(panel) &&
                            !game.available(panel))
                          note(
                            'Penawaran ini belum tersedia. Diperlukan akun online dan katalog yang sesuai.',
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
      'settings' => 1130.0,
      'hint' => 675.0,
      'adfree' => 729.0,
      'rockets' => 709.0,
      _ => 690.0,
    };
    final tail = s.size.height - cut;
    return Stack(
      children: [
        s.at(
          box(0, 0, source.width, cut),
          Sprite(image, source, box(0, 0, source.width, cut)),
        ),
        s.at(
          box(0, cut, source.width, tail),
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
  Widget buttonLabel(String text) => Center(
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
        child: Center(child: fitText(text, size: 19)),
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
        (1, 'Suara', game.sound),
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
              : ClipOval(
                  child: ColoredBox(
                    color: const Color(0xac061843),
                    child: Center(child: fitText('Mati', size: 16)),
                  ),
                ),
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
    control(
      s,
      'Klaim harian Mahkota',
      box(77, 1043, 928, 181),
      () => guard(() async {
        if (!game.online) {
          throw const GameError('Masuk ke akun K3 untuk memeriksa Mahkota.');
        }
        await game.act();
        if (!crownActive) throw const GameError(inactive);
        final result = await game.act({'action': 'crown-daily'});
        notice(
          result['claimed'] == true
              ? '150 Diamond dan 20 Roket masuk ke akun.'
              : 'Hadiah hari ini sudah diklaim.',
        );
      }),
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
    s.hit('Akun dan penyimpanan', box(126, 962, 355, 125), () {
      fx();
      open('account');
    }, child: keyFace('Akun')),
    s.hit(
      'Album kartu pos',
      box(507, 962, 443, 125),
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
  Widget accountView() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                game.label,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(onPressed: () => open(''), child: const Text('Tutup')),
          ],
        ),
        if (!game.online) ...[
          note(
            'Tamu dan latihan disimpan terpisah di perangkat. Latihan memiliki saldo sendiri untuk mencoba Roket dan toko. Progres lokal tidak diunggah ke akun.',
          ),
          FilledButton.tonal(
            onPressed: () => guard(() async {
              game.local(game.practice ? 'guest' : 'practice');
              await game.preferences();
              await game.visit();
              if (mounted) scheduleMidnight();
              move('menu');
            }),
            child: Text(game.practice ? 'Main sebagai tamu' : 'Latihan lokal'),
          ),
          if (!Account.configured)
            note('Login Google untuk K3 belum dikonfigurasi.'),
          if (Account.configured)
            FilledButton(
              onPressed: () => guard(() async {
                await game.connect();
                billing.bind();
                ads.preload();
                move('menu');
              }),
              child: const Text('Masuk dengan Google'),
            ),
          if (Account.configured)
            TextButton(
              onPressed: () => guard(() async {
                await game.connect(interactive: false);
                if (!game.online) {
                  throw const GameError('Masuk kembali dengan Google.');
                }
                billing.bind();
                ads.preload();
                move('menu');
              }),
              child: const Text('Lanjutkan sesi akun'),
            ),
        ] else ...[
          note(
            game.sync!.pending
                ? 'Satu tindakan menunggu konfirmasi.'
                : 'Progres akun mengikuti server. Progres lokal tetap tersimpan.',
          ),
          FilledButton(
            onPressed: () => guard(() async {
              await game.act();
              billing.bind();
              notice('Progres akun diperbarui.');
            }),
            child: const Text('Sinkronkan akun'),
          ),
          TextButton(
            onPressed: () => purchase(restore: true),
            child: const Text('Pulihkan transaksi Google Play'),
          ),
          TextButton(
            onPressed: () => guard(() async {
              billing.close();
              await game.logout();
              await game.visit();
              if (mounted) scheduleMidnight();
              move('menu');
            }),
            child: const Text('Keluar akun'),
          ),
          TextButton(
            child: const Text('Hapus akun K3'),
            onPressed: () async {
              final yes = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Hapus akun K3?'),
                  content: const Text(
                    'Progres online, inventori dan saldo akan dihapus permanen. Progres tamu tetap ada. Batalkan langganan di Google Play terlebih dahulu.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Hapus permanen'),
                    ),
                  ],
                ),
              );
              if (yes != true || !mounted) return;
              await guard(() async {
                final key = game.sync!.key;
                final seen = albumKey;
                await game.account!.request('delete', {'confirm': true});
                billing.close();
                await game.logout();
                await game.store.erase(key);
                await game.store.erase(seen);
                _seenCards.remove(seen);
                await game.visit();
                move('menu');
              });
            },
          ),
        ],
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Kebijakan Privasi'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Kosa Kata Kita (K3) · $privacyDate'),
                    for (final (title, body) in privacySections) ...[
                      const SizedBox(height: 16),
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SelectableText(body),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
          child: const Text('Kebijakan Privasi'),
        ),
        if (Ads.enabled)
          TextButton(
            onPressed: ads.privacy,
            child: const Text('Privasi iklan'),
          ),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'Kosa Kata Kita (K3)',
            applicationVersion: '8.0.4',
          ),
          child: const Text('Lisensi perangkat lunak'),
        ),
      ],
    ),
  );
  List<Widget> shop(Plane s) => [
    s.at(box(222, 1330, 470, 50), patch('toko-revisi', box(222, 1380, 470, 8))),
    s.at(box(77, 1529, 755, 146), patch('toko-revisi', box(77, 1380, 755, 8))),
    s.at(box(608, 52, 77, 47), field('${p.diamonds}', size: 14)),
    s.at(box(803, 52, 66, 47), field('${p.coins}', size: 14)),
    s.hit('Kembali ke pengaturan', box(35, 27, 149, 134), back),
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
        !owned && game.available(panel)
            ? () => guard(() async {
                await game.act({'action': 'buy', 'product': panel});
                open('shop');
                notice('Item sudah masuk ke inventori.');
                fx('correct');
              })
            : null,
        overlay: owned ? buttonLabel('Dimiliki') : null,
      ),
    ];
  }

  bool get crownActive =>
      game.live && game.state!['economy']['crownUntil'] > game.sync!.now;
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
  List<Widget> crown(Plane s) => [
    s.hit('Kembali ke Toko', box(20, 20, 116, 116), back, child: backIcon()),
    control(
      s,
      'Berlangganan Paket Mahkota',
      box(138, 1090, 748, 185),
      canBuy ? purchase : null,
      overlay: canBuy
          ? buttonLabel('Berlangganan')
          : buttonLabel(
              crownActive
                  ? 'Mahkota aktif'
                  : busy
                  ? 'Memeriksa'
                  : 'Belum tersedia',
            ),
    ),
    s.at(
      box(135, 1307, 750, 102),
      field(
        canBuy ? 'Dapat dibatalkan di Google Play' : 'Paket mingguan opsional',
        size: 16,
        bg: const Color(0xff210766),
      ),
    ),
  ];
  Widget terms() => Column(
    children: [
      if (!busy && game.live && !crownActive) note(inactive),
      if (!game.live && !busy)
        note('Hubungkan akun untuk memeriksa status Mahkota.'),
      note(
        '${canBuy ? '${billing.product!.price}/minggu. ' : ''}Langganan opsional, diperpanjang otomatis sampai dibatalkan. Klaim 150 Diamond dan 20 Roket per hari UTC melalui Koleksi. Bebas iklan otomatis.',
      ),
      TextButton(
        onPressed: () => guard(() async {
          if (!await launchUrl(
            Uri.parse('https://play.google.com/store/account/subscriptions'),
            mode: LaunchMode.externalApplication,
          )) {
            throw const GameError('Google Play belum tersedia.');
          }
        }),
        child: const Text('Kelola langganan di Google Play'),
      ),
    ],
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
        box(189, 774, 702, 190),
        Column(
          children: [
            Expanded(flex: 3, child: fitText('Level $id selesai', size: 20)),
            Expanded(
              flex: 2,
              child: fitText(
                '${level.words.length} kata berhasil ditemukan.',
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
    final eco = game.state?['economy'];
    final free = eco?['freeSpin'] == true;
    final prizes = game.state?['spinRewards'] as List?;
    final available = prizes != null && wheelMatches(prizes);
    final label = free ? 'Putar Gratis' : 'Putar dengan 2 Koin K';
    final when = available && !free
        ? DateTime.fromMillisecondsSinceEpoch(eco['freeSpinAt']).toLocal()
        : null;
    final status = !available
        ? 'Hubungkan akun K3 untuk memutar roda.'
        : free
        ? 'Satu putaran gratis setiap 24 jam.'
        : 'Gratis lagi ${when.toString().substring(0, 16)}';
    final reel = box(184, 241, 686, 686),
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
            child: patch('spin-wheel-revisi', reel),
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
        available ? label : 'Putar',
        box(78, 1048, 900, 190),
        available ? () => roll(prizes, free) : null,
        overlay: buttonLabel(available ? label : 'Putar'),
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
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Putar dengan 2 Koin K?'),
          content: Text(
            prizes
                .map(
                  (e) =>
                      '${e['amount']} ${rewardNames[e['kind']]}  ·  ${e['weight']}%',
                )
                .join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Putar'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }
    final result = await game.act({'action': 'spin'});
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
    fx('correct');
    notice('Hadiah ${prize['amount']} ${rewardNames[prize['kind']]}');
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
