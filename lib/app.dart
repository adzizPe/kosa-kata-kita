import 'dart:async';
import 'dart:math';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data/account.dart';
import 'data/game.dart';
import 'game/engine.dart';
import 'game/expedition.dart';
import 'game/play.dart';
import 'services/media.dart';
import 'services/ads.dart';
import 'services/billing.dart';
import 'widgets/art.dart';
import 'widgets/panel_outline.dart';
import 'widgets/menu_frame.dart';
part 'features/scenes.dart';
part 'features/panels.dart';
part 'features/expedition.dart';

class K3App extends StatelessWidget {
  final Game game;
  final bool media;
  const K3App(this.game, {super.key, this.media = true});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kosa Kata Kita (K3)',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xff030a37),
      iconTheme: const IconThemeData(color: Colors.white),
      // Flutter creates the navigation controls on its own license pages.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => fitText('Kembali', size: 13),
        closeButtonIconBuilder: (_) => fitText('Tutup', size: 13),
      ),
    ),
    home: Universe(game, media),
  );
}

class Universe extends StatefulWidget {
  final Game game;
  final bool media;
  const Universe(this.game, this.media, {super.key});
  @override
  State<Universe> createState() => _UniverseState();
}

class _UniverseState extends State<Universe> with WidgetsBindingObserver {
  Game get game => widget.game;
  Progress get p => game.p;
  Level get level => game.levels[id - 1];
  late final Sound audio = Sound(widget.media);
  late final Billing billing = Billing(game, (s) {
    external = false;
    updateAudio();
    notice(s);
  });
  late final Ads ads = Ads(game, refresh);
  String scene = 'menu',
      panel = '',
      feedback = '',
      message = '',
      avatar = 'K',
      destination = 'levels',
      fromHint = '';
  final name = TextEditingController();
  int id = 1, wheelKey = 0;
  int mapIndex = 0;
  bool newCard = false;
  Json? cardReward;
  bool foreground = true, busy = false, external = false, adDue = false;
  double turns = 0;
  Timer? hide, spinTimer, retry;
  int failures = 0, lifecycle = 0;
  bool get reduced => MediaQuery.disableAnimationsOf(context);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      updateAudio();
      if (game.store.recovered) {
        notice(
          'Data rusak terdeteksi. Memakai versi lokal terakhir yang terbaca.',
        );
      }
      if (widget.media) {
        ads.setup();
      }
    });
  }

  void updateAudio() => audio.sync(foreground && !external, game.music);
  void fx([String id = 'tap']) {
    if (game.sound) audio.effect(id);
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  void notice(String value) {
    if (!mounted) return;
    hide?.cancel();
    setState(() => message = value);
    hide = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => message = '');
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    lifecycle++;
    foreground = state == AppLifecycleState.resumed;
    if (!foreground) {
      wheelKey++;
      adDue = false;
    }
    if (foreground && game.online && !busy && !external) {
      guard(() async {
        await game.act();
        ads.preload();
      });
    }
    updateAudio();
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    spinTimer?.cancel();
    hide?.cancel();
    retry?.cancel();
    name.dispose();
    billing.close();
    ads.close();
    audio.close();
    game.account?.close();
    super.dispose();
  }

  Future<void> guard(Future<void> Function() task) async {
    if (busy || !mounted) return;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await task();
    } on ApiError catch (e) {
      notice(e.message);
      if (e.code == 0 || e.code >= 500) retryPending();
    } on GameError catch (e) {
      notice(e.message);
    } catch (_) {
      notice(
        'Tindakan gagal. Periksa penyimpanan, koneksi atau layanan perangkat.',
      );
    } finally {
      busy = false;
      refresh();
    }
  }

  void retryPending() {
    final session = game.sync;
    if (session == null || !session.pending || failures >= 2 || !mounted) {
      return;
    }
    retry?.cancel();
    retry = Timer(Duration(seconds: ++failures * 8), () {
      if (!mounted ||
          !foreground ||
          game.sync != session ||
          busy ||
          !session.pending) {
        return;
      }
      guard(() async {
        final before = p;
        final result = await game.act();
        failures = 0;
        if (!mounted) return;
        if (scene == 'play' &&
            panel.isEmpty &&
            result['complete'] == true &&
            p.run(id).found.length == level.words.length) {
          finishLevel(before, result);
        } else {
          notice('Tindakan sebelumnya sudah dikonfirmasi server.');
        }
      });
    });
  }

  void move(String target) {
    if (target == 'levels') {
      // Return to the expedition just played. From home start at the frontier.
      mapIndex = Expedition.ofLevel(
        scene == 'play' ? min(id, p.unlocked) : p.unlocked,
      ).index;
    }
    scene = target;
    panel = '';
    feedback = '';
    message = '';
    adDue = false;
    wheelKey++;
    refresh();
  }

  void open(String target) {
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    spinTimer?.cancel();
    message = '';
    if (target == 'profile' && panel != 'album') {
      name.text = p.name;
      avatar = p.avatar;
    }
    if (target == 'hint') fromHint = panel;
    if (target == 'spin') {
      turns = 0;
      spinTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || !foreground || busy || !game.live) return;
        if (game.state!['economy']['freeSpin'] == false &&
            game.sync!.now >= game.state!['economy']['freeSpinAt']) {
          guard(() async {
            await game.act();
          });
        }
      });
    }
    panel = target;
    wheelKey++;
    refresh();
    if (target == 'spin' && game.online) {
      guard(() async {
        await game.act();
      });
    }
    if (target == 'crown' && game.online) {
      guard(() async {
        await game.act();
        await billing.query();
      });
    }
  }

  void leave(String target) {
    if (scene != 'play') {
      move(target);
      return;
    }
    destination = target;
    open('leave');
  }

  void back() {
    if (busy) return;
    fx();
    if (panel == 'victory') {
      move('levels');
      return;
    }
    if (panel == 'album') {
      if (scene == 'play') {
        move('levels');
      } else {
        open('profile');
      }
      return;
    }
    if (panel.isNotEmpty) {
      open(switch (panel) {
        'crown' => 'shop',
        'shop' => 'settings',
        'hint' => fromHint,
        'account' => 'profile',
        _ => products.containsKey(panel) ? 'shop' : '',
      });
    } else if (scene == 'play') {
      leave('levels');
    } else {
      move('menu');
    }
  }

  void start(int n) => guard(() async {
    if (n < 1 || n > p.unlocked) return;
    fx();
    if (panel == 'victory' && adDue) {
      adDue = false;
      final token = lifecycle;
      try {
        await game.act();
        external = true;
        updateAudio();
        await ads.between(
          () =>
              mounted && token == lifecycle && foreground && panel == 'victory',
        );
      } finally {
        external = false;
        updateAudio();
      }
    }
    await game.act({'action': 'start', 'level': n});
    if (!mounted) return;
    id = n;
    move('play');
  });
  void play(String action, [String word = '']) => guard(() async {
    if (action == 'hint' && p.hints == 0) {
      open('hint');
      return;
    }
    if (action == 'word' && word.length < 2) {
      feedback = 'Belum tepat. Coba lagi.';
      fx('invalid');
      return;
    }
    final before = p;
    final result = await game.act({
      'action': action,
      'level': id,
      if (word.isNotEmpty) 'word': word,
    });
    if (!mounted) return;
    final ok = result['status'] == 'correct' || action == 'hint';
    feedback = switch (result['status']) {
      'duplicate' => 'Kata sudah ditemukan',
      'invalid' => 'Belum tepat. Coba lagi.',
      _ =>
        action == 'hint'
            ? 'Satu huruf terbuka'
            : action == 'rocket'
            ? '${result['word']} terbuka'
            : '$word  ✓',
    };
    fx(ok ? 'correct' : 'invalid');
    if (result['complete'] == true) {
      refresh();
      if (action == 'word' && !reduced) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (mounted) finishLevel(before, result);
    }
  });

  void finishLevel(Progress before, Json result) {
    final chapter = Expedition.ofLevel(id);
    newCard = !chapter.earned(before) && chapter.earned(p);
    final reward = result['reward'];
    cardReward = newCard && (game.practice || game.online) && reward is Json
        ? reward
        : null;
    adDue =
        game.online &&
        foreground &&
        AdPolicy.interstitial(
          p.completed.length,
          !before.completed.contains(id) && reward != null,
          true,
          !ads.automatic,
        );
    open('victory');
  }

  // Enlarge the whole coordinate system on large logical viewports.
  // Flutter maps pointer and accessibility coordinates through the same fit.
  Widget stage(Widget child) => LayoutBuilder(
    builder: (_, constraints) {
      final scale = max(
        1.0,
        min(constraints.maxWidth / 390, constraints.maxHeight / 844),
      );
      if (scale == 1) return child;
      return FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: constraints.maxWidth / scale,
          height: constraints.maxHeight / scale,
          child: child,
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final modal = panel.isNotEmpty;
    final showAd =
        ads.ready &&
        foreground &&
        AdPolicy.banner(scene, modal, !ads.automatic);
    return PopScope(
      canPop: !busy && !modal && scene == 'menu',
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            AbsorbPointer(
              absorbing: busy,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    excluding: modal,
                    child: ExcludeFocus(
                      excluding: modal,
                      child: Column(
                        children: [
                          Expanded(
                            child: scene == 'menu' ? menu() : stage(journey()),
                          ),
                          if (showAd) const AdaptiveBanner(),
                        ],
                      ),
                    ),
                  ),
                  if (modal) ...[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: panel == 'victory' ? null : back,
                      child: const ColoredBox(color: Color(0xb8010623)),
                    ),
                    if (panel == 'album')
                      stage(album())
                    else if (panel == 'victory' &&
                        (newCard || id == game.levels.length))
                      stage(postcardResult())
                    else
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.viewInsetsOf(context).bottom,
                        ),
                        child: SafeArea(child: stage(panelView())),
                      ),
                  ],
                ],
              ),
            ),
            if (busy && (game.online || external))
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 3, color: gold),
              ),
            if (message.isNotEmpty)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12 + MediaQuery.paddingOf(context).bottom,
                child: IgnorePointer(
                  child: Semantics(
                    liveRegion: true,
                    child: Material(
                      color: navy,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
