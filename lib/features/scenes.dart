part of '../app.dart';

extension _Scenes on _UniverseState {
  Widget menu() => MenuFrame(
    movie: widget.media
        ? LoopArt(active: panel.isEmpty && foreground && !external)
        : art('menu'),
    controls: (s, header, footer) {
      Rect align(Rect rect, {bool bottom = false}) {
        final y = bottom ? (footer ?? 1468) - 22 : header;
        return y == null ? rect : rect.shift(Offset(0, y - rect.center.dy));
      }

      return [
        for (final coin in [false, true])
          s.hit(
            coin ? 'Koin K, ${p.coins}' : 'Diamond, ${p.diamonds}',
            align(coin ? box(227, 98, 151, 73) : box(32, 98, 188, 73)),
            () {
              fx();
              open('collection');
            },
            child: FittedBox(
              child: SizedBox(
                width: coin ? 76 : 94,
                height: 36,
                child: balance(coin, coin ? p.coins : p.diamonds),
              ),
            ),
          ),
        s.hit('Pengaturan', align(box(607, 94, 83, 83)), () {
          fx();
          open('settings');
        }, child: settingsIcon()),
        // The original green button and lettering already move with the video.
        s.hit('Mulai', box(121, 1144, 478, 141), () {
          fx();
          move('levels');
        }),
        s.hit(
          'Profil',
          align(box(36, 1411, 115, 115), bottom: true),
          () {
            fx();
            open('profile');
          },
          child: marked(
            menuDisc(box(36, 1411, 115, 115)),
            'profile',
            unreadCards,
          ),
        ),
        s.hit(
          'Roda hadiah',
          align(box(555, 1395, 146, 146), bottom: true),
          () {
            fx();
            open('spin');
          },
          child: marked(
            spinDisc(),
            'spin',
            game.state?['economy']?['freeSpin'] == true &&
                wheelMatches(game.state?['spinRewards'] as List?),
          ),
        ),
        s.hit(
          'Hadiah harian',
          align(box(294, 1402, 132, 132), bottom: true),
          () {
            fx();
            open('daily');
            refreshDaily();
          },
          child: marked(
            const CustomPaint(painter: _AttendanceCalendar()),
            'daily',
            game.dailySupported && p.daily.canClaim(game.now),
          ),
        ),
        if (crownActive)
          _FloatingCrown(
            game: game,
            scale: s.scale,
            top: header ?? 135,
            animate: foreground && panel.isEmpty && !external && !reduced,
            claim: canClaimCrown,
            onTap: () {
              fx();
              open('crown');
            },
          ),
      ];
    },
  );

  Widget hud({bool result = false}) {
    final isMap = scene == 'levels';
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox.square(
            dimension: 48,
            child: Press(
              isMap ? 'Beranda' : 'Kembali ke daftar level',
              back,
              Padding(
                padding: const EdgeInsets.all(3),
                child: isMap ? homeIcon() : backIcon(),
              ),
            ),
          ),
          for (final coin in [false, true])
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Semantics(
                  label: coin ? 'Koin K, ${p.coins}' : 'Diamond, ${p.diamonds}',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 35,
                    width: coin ? 80 : 99,
                    child: balance(coin, coin ? p.coins : p.diamonds),
                  ),
                ),
              ),
            ),
          SizedBox.square(
            dimension: 48,
            child: result
                ? null
                : Press(
                    'Pengaturan',
                    () {
                      fx();
                      open('settings');
                    },
                    Padding(
                      padding: const EdgeInsets.all(3),
                      child: settingsIcon(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget journey() {
    if (scene == 'levels') {
      return ExpeditionMap(
        progress: p,
        initial: mapIndex,
        header: hud(),
        start: start,
      );
    }
    return Ocean(
      expedition: Expedition.ofLevel(id),
      child: Column(
        children: [
          hud(),
          Expanded(child: playView()),
        ],
      ),
    );
  }

  Widget wordBar(int found, int count) => Semantics(
    label: '$found dari $count kata ditemukan',
    child: SizedBox(
      height: 8,
      width: min(210.0, count * 42.0),
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: i < found
                      ? const Color(0xff85ffe6)
                      : const Color(0xa004164a),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget playView() {
    final run = p.run(id);
    return LayoutBuilder(
      builder: (_, c) {
        final d = min(264.0, min(c.maxHeight * .35, c.maxWidth - 102));
        final board = Column(
          children: [
            SizedBox(
              height: c.maxHeight > 600 ? 56 : 36,
              child: expeditionText(
                'Level $id',
                size: 32,
                weight: FontWeight.w900,
              ),
            ),
            wordBar(run.found.length, level.words.length),
            SizedBox(
              height: c.maxHeight > 600 ? 38 : 24,
              child: expeditionText(
                '${run.found.length} dari ${level.words.length} kata',
                size: 15,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Board(level, run),
              ),
            ),
          ],
        );
        final wheel = Wheel(
          key: ValueKey((id, wheelKey)),
          level: level,
          feedback: feedback,
          submit: (word) => play('word', word),
          sound: fx,
          hint: () => play('hint'),
          rocket: () => play('rocket'),
          hints: p.hints,
          rockets: p.rockets,
        );
        if (c.maxHeight < 405 && c.maxWidth > 475) {
          return Row(
            children: [
              Expanded(child: board),
              SizedBox(
                width: c.maxWidth * .5,
                height: min(280, c.maxHeight),
                child: wheel,
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: board),
            SizedBox(height: d + (c.maxHeight > 600 ? 52 : 35), child: wheel),
            SizedBox(
              height: min(55, c.maxHeight * .065),
              child: Center(
                child: expeditionText(
                  'Seret huruf untuk menyusun kata',
                  size: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
