import 'dart:async';
import 'dart:math';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:url_launcher/url_launcher.dart';
import 'data/account.dart';
import 'data/game.dart';
import 'game/engine.dart';
import 'game/daily.dart';
import 'game/expedition.dart';
import 'game/play.dart';
import 'services/media.dart';
import 'services/ads.dart';
import 'services/billing.dart';
import 'widgets/art.dart';
import 'widgets/panel_outline.dart';
import 'widgets/menu_frame.dart';
part 'features/scenes.dart';
part 'features/rewards.dart';
part 'features/crown.dart';
part 'features/panels.dart';
part 'features/expedition.dart';
part 'features/daily.dart';
part 'features/landscapes.dart';
part 'features/update.dart';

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
  final PlayUpdates? updates;
  @visibleForTesting
  final Billing Function(Game, void Function(String, String?))? billingFactory;
  const Universe(
    this.game,
    this.media, {
    super.key,
    this.updates,
    this.billingFactory,
  });
  @override
  State<Universe> createState() => _UniverseState();
}

class _UniverseState extends State<Universe> with WidgetsBindingObserver {
  late final PlayUpdates? updates =
      widget.updates ??
      (widget.media && defaultTargetPlatform == TargetPlatform.android
          ? PlayUpdates()
          : null);
  Timer? updateTimer;
  bool updateRequired = false, openingPlay = false, updateError = false;
  int updateCheck = 0;

  Future<void> checkUpdate() async {
    final play = updates;
    if (play == null || !mounted || !foreground) return;
    final request = ++updateCheck;
    final available = await play.available();
    if (!mounted ||
        request != updateCheck ||
        available == null ||
        available == updateRequired) {
      return;
    }
    if (available) {
      FocusManager.instance.primaryFocus?.unfocus();
      wheelKey++;
    }
    setState(() {
      updateRequired = available;
      updateError = false;
    });
    updateAudio();
  }

  Future<void> openPlay() async {
    if (openingPlay || !updateRequired) return;
    setState(() {
      openingPlay = true;
      updateError = false;
    });
    final launched = await updates!.open();
    if (!mounted) return;
    setState(() {
      openingPlay = false;
      updateError = !launched;
    });
    if (!launched) unawaited(checkUpdate());
  }

  Game get game => widget.game;
  Progress get p => game.p;
  Level get level => game.levels[id - 1];
  late final Sound audio = Sound(widget.media);
  late final Billing billing = (widget.billingFactory ?? Billing.new)(game, (
    s,
    sku,
  ) {
    if (!mounted) return;
    external = false;
    updateAudio();
    refresh();
    scheduleCrownCheck();
    if (sku == null) {
      if (s.isNotEmpty) notice(s);
      return;
    }
    final (kind, label) = switch (sku) {
      'k3_mahkota' => ('crown', 'Mahkota aktif'),
      'k3_bebas_48j' => ('adfree', 'Bebas iklan 48 jam'),
      _ => ('coins', Billing.packs[sku]!.$1),
    };
    unawaited(receipt('Pembelian berhasil', kind, label));
  });
  late final Ads ads = Ads(game, refresh);
  String scene = 'menu',
      panel = '',
      feedback = '',
      message = '',
      avatar = 'K',
      destination = 'levels',
      fromHint = '',
      fromShop = '',
      fromCrown = '',
      fromPacks = '';
  final name = TextEditingController();
  int id = 1, wheelKey = 0;
  int mapIndex = 0;
  bool newCard = false;
  String get albumKey =>
      'seen-cards:${game.online ? game.sync!.owner : game.mode}';
  final _seenCards = <String, int>{};
  bool get unreadCards =>
      Expedition.collected(p) >
      _seenCards.putIfAbsent(
        albumKey,
        () => game.store.read(albumKey)?['count'] as int? ?? 0,
      );
  Timer? spinRefresh, crownTimer;
  void scheduleCrownCheck() {
    crownTimer?.cancel();
    final expiry = game.state?['economy']?['crownUntil'] as int? ?? 0;
    if (!mounted || expiry == 0) return;
    final left = expiry - game.sync!.now;
    if (left <= 0) return;
    crownTimer = Timer(Duration(milliseconds: left + 100), () {
      if (!mounted) return;
      refresh();
      if (foreground && !external && !busy) unawaited(checkServices());
    });
  }

  static const _reminders = MethodChannel('k3/reminders');
  bool reminder = false;
  bool get androidReminder =>
      widget.media && defaultTargetPlatform == TargetPlatform.android;
  Future<void> loadReminder() async {
    if (!androidReminder) return;
    try {
      final state = await _reminders.invokeMethod<bool>('status');
      if (mounted) setState(() => reminder = state == true);
    } on PlatformException catch (_) {
      /* Device notification settings unavailable. */
    } on MissingPluginException catch (_) {}
  }

  void toggleReminder() => guard(() async {
    final enable = !reminder;
    final value = await _reminders.invokeMethod<bool>('toggle', enable);
    if (!mounted) return;
    setState(() => reminder = value == true);
    if (reminder && p.daily.claimed && p.daily.day == wibDay(game.now)) {
      await claimedToday();
    }
    if (enable && !reminder) {
      notice(
        'Izinkan notifikasi K3 di pengaturan HP untuk menerima pengingat.',
      );
    }
  });
  Future<void> claimedToday() async {
    if (!androidReminder) return;
    try {
      await _reminders.invokeMethod<void>('claimed', p.daily.day);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  Json? cardReward;
  bool foreground = true, busy = false, external = false, adDue = false;
  double turns = 0;
  Timer? hide, spinTimer, retry, midnight;
  int failures = 0, lifecycle = 0;
  bool get reduced => MediaQuery.disableAnimationsOf(context);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.billingFactory != null) billing.bind();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (updates != null) {
        unawaited(checkUpdate());
        updateTimer = Timer.periodic(
          const Duration(minutes: 15),
          (_) => checkUpdate(),
        );
      }
      updateAudio();
      if (!game.online) guard(game.visit);
      scheduleMidnight();
      scheduleCrownCheck();
      loadReminder();
      spinRefresh = Timer.periodic(const Duration(seconds: 30), (_) {
        if (foreground &&
            !busy &&
            !external &&
            scene == 'menu' &&
            (!game.live ||
                (!crownActive &&
                    (game.state?['economy']?['crownUntil'] as int? ?? 0) >
                        game.sync!.now - 600000))) {
          unawaited(checkServices());
        }
        final economy = game.state?['economy'];
        if (!foreground ||
            busy ||
            external ||
            scene != 'menu' ||
            panel.isNotEmpty ||
            economy?['freeSpin'] != false ||
            economy?['freeSpinAt'] is! int) {
          return;
        }
        if (game.sync!.now >= economy['freeSpinAt']) {
          guard(() async {
            await game.act();
          });
        }
      });
      if (game.store.recovered) {
        notice(
          'Data rusak terdeteksi. Memakai versi lokal terakhir yang terbaca.',
        );
      }
      if (widget.media) {
        ads.setup();
        if (androidReminder) billing.bind();
        unawaited(checkServices(products: true));
      }
    });
  }

  bool checking = false;
  Future<void> checkServices({bool products = false}) async {
    if (checking || !Account.configured || !widget.media || !androidReminder) {
      return;
    }
    checking = true;
    refresh();
    try {
      await game.connect();
      if (!mounted) return;
      ads.preload();
      if (products || panel == 'crown' || panel == 'packs') {
        await billing.query().timeout(const Duration(seconds: 15));
      }
    } catch (e) {
      debugPrint('K3 layanan: ${e.runtimeType}');
      if (['crown', 'packs', 'adfree', 'diamonds'].contains(panel)) {
        notice('Periksa koneksi internet dan Google Play, lalu coba lagi.');
      }
    } finally {
      checking = false;
      scheduleCrownCheck();
      refresh();
    }
  }

  void scheduleMidnight() {
    midnight?.cancel();
    final now = game.now;
    final reset = DateTime.fromMillisecondsSinceEpoch(
      (wibDay(now) + 1) * Duration.millisecondsPerDay -
          7 * Duration.millisecondsPerHour,
      isUtc: true,
    );
    midnight = Timer(reset.difference(now) + const Duration(seconds: 1), () {
      if (!mounted || !foreground) return;
      refreshDaily();
    });
  }

  void refreshDaily() {
    if (busy || external) {
      midnight?.cancel();
      midnight = Timer(const Duration(seconds: 5), refreshDaily);
      return;
    }
    guard(() async {
      if (game.online) {
        await game.act();
      } else {
        await game.visit();
      }
      if (mounted) scheduleMidnight();
      if (!game.online) unawaited(checkServices());
    });
  }

  void updateAudio() => audio.sync(
    foreground && !external && !updateRequired,
    game.music,
    menu: scene == 'menu',
  );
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
    final fromCheckout = billing.lifecycle(foreground);
    if (foreground) unawaited(checkUpdate());
    if (foreground) {
      loadReminder();
      if (widget.media && !ads.ready) ads.setup();
      if (!fromCheckout && !external && !busy) unawaited(checkServices());
    }
    if (!foreground) {
      wheelKey++;
      adDue = false;
    }
    if (foreground && !game.online && !fromCheckout) refreshDaily();
    if (foreground && game.online && !fromCheckout && !busy && !external) {
      guard(() async {
        await game.act();
        if (mounted) scheduleMidnight();
        ads.preload();
      });
    }
    updateAudio();
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    updateTimer?.cancel();
    spinTimer?.cancel();
    hide?.cancel();
    retry?.cancel();
    midnight?.cancel();
    name.dispose();
    spinRefresh?.cancel();
    crownTimer?.cancel();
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
    if (target == 'menu' || target == 'levels') ads.preload();
    if (target == 'menu' && !game.online) unawaited(checkServices());
    scene = target;
    updateAudio();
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
    if (target == 'shop' &&
        !products.containsKey(panel) &&
        !['packs', 'crown'].contains(panel)) {
      fromShop = panel;
    }
    if (target == 'crown') fromCrown = panel;
    if (target == 'packs') fromPacks = panel;
    if (target == 'hint') fromHint = panel;
    if (target == 'album' && unreadCards) {
      final key = albumKey;
      final count = Expedition.collected(p);
      unawaited(
        game.store.write(key, {'count': count}).then((_) {
          _seenCards[key] = count;
          refresh();
        }, onError: (_) => notice('Status album belum tersimpan.')),
      );
    }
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
    if ([
      'spin',
      'crown',
      'shop',
      'packs',
      'hint',
      'rocketAd',
      'adfree',
      'diamonds',
    ].contains(target)) {
      unawaited(
        checkServices(products: target == 'crown' || target == 'packs'),
      );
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
      leaveResult('levels');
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
        'crown' => fromCrown,
        'packs' => fromPacks,
        'shop' => fromShop,
        'hint' => fromHint,
        _ => products.containsKey(panel) ? 'shop' : '',
      });
    } else if (scene == 'play') {
      leave('levels');
    } else {
      move('menu');
    }
  }

  void leaveResult(String target) => guard(() async {
    await betweenLevels();
    if (!mounted) return;
    if (target == 'album') {
      open(target);
    } else {
      move(target);
    }
  });
  Future<void> betweenLevels() async {
    if (panel == 'victory' && adDue) {
      adDue = false;
      final token = lifecycle;
      try {
        if (game.online) await game.act();
        if (!mounted || !foreground || token != lifecycle) return;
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
  }

  void start(int n) => guard(() async {
    if (n < 1 || n > p.unlocked) return;
    fx();
    await betweenLevels();
    if (!mounted) return;
    await game.act({'action': 'start', 'level': n});
    if (!mounted) return;
    id = n;
    move('play');
  });
  void play(String action, [String word = '']) => guard(() async {
    if (action == 'rocket' && p.rockets == 0) {
      open('rocketAd');
      return;
    }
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
            : word,
    };
    fx(
      ok
          ? (p.run(id).found.length > before.run(id).found.length
                ? 'word'
                : 'correct')
          : 'invalid',
    );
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
    cardReward = reward is Json ? reward : null;
    adDue =
        foreground &&
        AdPolicy.interstitial(
          p.completed.length,
          !before.completed.contains(id) && p.completed.contains(id),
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
    if (updateRequired) {
      return _UpdatePanel(openingPlay ? null : openPlay, updateError);
    }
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
                    if (panel == 'daily' || panel == 'rocketAd')
                      SafeArea(child: stage(rewardsView()))
                    else if (panel == 'album')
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
            if (message.isNotEmpty)
              Positioned(
                left: 12,
                right: 12,
                bottom:
                    (showAd ? 100 : 12) + MediaQuery.paddingOf(context).bottom,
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
