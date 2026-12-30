import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../game/engine.dart';
import '../game/daily.dart';
import '../data/game.dart';

class AdPolicy {
  static bool banner(String scene, bool modal, bool adFree) =>
      !modal && !adFree && scene == 'menu';
  static bool interstitial(
    int count,
    bool first,
    bool resultVisible,
    bool adFree,
  ) => !adFree && resultVisible && first && count > 0 && count % 3 == 0;
}

class Ads {
  // Android release only. Desktop and QA never request live impressions.
  static bool get enabled =>
      kReleaseMode && defaultTargetPlatform == TargetPlatform.android;
  static const bannerId = 'ca-app-pub-8957974802215246/4013213140';
  static const interId = 'ca-app-pub-8957974802215246/9098018862';
  static const rewardId = 'ca-app-pub-8957974802215246/6399703339';
  static const diamondId = 'ca-app-pub-8957974802215246/2023831280';
  static bool validUnit(String id) =>
      RegExp(r'^ca-app-pub-8957974802215246/\d{10}$').hasMatch(id);
  static bool get hasDiamond =>
      validUnit(diamondId) &&
      !const [bannerId, interId, rewardId].contains(diamondId);
  final Game game;
  final VoidCallback changed;
  Ads(this.game, this.changed);
  bool ready = false, busy = false, disposed = false, loading = false;
  InterstitialAd? _inter;
  DateTime? _loadedAt;
  final Stopwatch _sinceReward = Stopwatch();
  bool get automatic {
    if (!ready || disposed) return false;
    if (!game.online) return true;
    final economy = game.state?['economy'];
    return economy?['adFree'] == false &&
        (economy?['crownUntil'] as int? ?? 0) <= game.sync!.now;
  }

  bool supports(Prize kind) {
    if (kind == Prize.diamonds && !hasDiamond) return false;
    if (!game.online) return true;
    final settings = game.state?['ads'];
    return settings?['ready'] == true &&
        (kind == Prize.hints ||
            (settings?['rewards'] as List?)?.contains(kind.name) == true);
  }

  bool canWatch(Prize kind) =>
      ready &&
      !disposed &&
      !busy &&
      supports(kind) &&
      (game.online && !game.dailySupported
          ? kind == Prize.hints
          : game.p.daily.remaining(kind, game.now) > 0);
  Future<void> setup() async {
    if (!enabled || disposed) return;
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        if (disposed) return;
        ConsentForm.loadAndShowConsentFormIfRequired((e) {
          if (e == null) allow();
        });
      },
      (_) {},
    );
  }

  Future<void> allow() async {
    try {
      if (!await ConsentInformation.instance.canRequestAds() || disposed) {
        return;
      }
      await MobileAds.instance.initialize();
      if (disposed) return;
      ready = true;
      changed();
      preload();
    } catch (_) {}
  }

  Future<void> privacy() async {
    ready = false;
    _inter?.dispose();
    _inter = null;
    changed();
    await ConsentForm.showPrivacyOptionsForm((e) {
      if (e == null) allow();
    });
  }

  bool get expired =>
      _loadedAt != null &&
      game.clock().difference(_loadedAt!) >= const Duration(minutes: 55);
  Future<void> preload() async {
    if (expired) {
      _inter?.dispose();
      _inter = null;
    }
    if (!automatic || _inter != null || loading || busy || disposed) return;
    loading = true;
    try {
      await InterstitialAd.load(
        adUnitId: interId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            loading = false;
            if (!automatic || disposed) {
              ad.dispose();
              return;
            }
            _inter = ad;
            _loadedAt = game.clock();
          },
          onAdFailedToLoad: (_) {
            loading = false;
          },
        ),
      );
    } catch (_) {
      loading = false;
    }
  }

  Future<void> between(bool Function() visible) async {
    if (expired) {
      preload();
      return;
    }
    if (_sinceReward.isRunning &&
        _sinceReward.elapsed < const Duration(minutes: 1)) {
      return;
    }
    final ad = _inter;
    if (ad == null || busy || !automatic || !visible()) return;
    _inter = null;
    busy = true;
    final done = Completer<void>();
    void end() {
      ad.dispose();
      if (!done.isCompleted) done.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => end(),
      onAdFailedToShowFullScreenContent: (_, _) => end(),
    );
    try {
      await ad.show();
      await done.future.timeout(const Duration(seconds: 120));
    } catch (_) {
      end();
    } finally {
      busy = false;
      preload();
    }
  }

  Future<String> reward(Prize kind, bool Function() visible) async {
    if (!canWatch(kind)) {
      throw const GameError('Iklan belum tersedia atau batas harian tercapai.');
    }
    busy = true;
    final session = game.sync;
    final mode = game.mode;
    final unit = kind == Prize.diamonds ? diamondId : rewardId;
    final account = game.account;
    String? nonce;
    bool shown = false, earned = false;
    RewardedAd? current;
    try {
      if (session != null) {
        if (account == null) throw const GameError('Masuk kembali ke akun K3.');
        final intent = await account.request('ads/start', {
          'reward': kind.name,
        });
        nonce = intent['nonce'];
        if (intent['adUnit'] != unit ||
            intent['userId'] != session.owner ||
            (kind != Prize.hints && intent['reward'] != kind.name) ||
            nonce == null ||
            !RegExp(r'^k3_[a-f0-9]{48}$').hasMatch(nonce)) {
          throw const GameError('Unit atau hadiah iklan belum sesuai.');
        }
      }
      final load = Completer<RewardedAd?>();
      await RewardedAd.load(
        adUnitId: unit,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (!busy || disposed || load.isCompleted) {
              ad.dispose();
            } else {
              load.complete(ad);
            }
          },
          onAdFailedToLoad: (_) {
            if (!load.isCompleted) load.complete(null);
          },
        ),
      );
      final ad = current = await load.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          load.complete(null);
          return null;
        },
      );
      if (ad == null) throw const GameError('Iklan belum tersedia.');
      if (session != null) {
        await ad.setServerSideOptions(
          ServerSideVerificationOptions(
            userId: session.owner,
            customData: nonce,
          ),
        );
      }
      if (disposed ||
          session != game.sync ||
          mode != game.mode ||
          !visible() ||
          !ready) {
        throw const GameError('Iklan dibatalkan.');
      }
      final done = Completer<bool>();
      void end(bool ok) {
        if (!done.isCompleted) done.complete(ok);
      }

      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => end(true),
        onAdFailedToShowFullScreenContent: (_, _) => end(false),
      );
      await ad.show(
        onUserEarnedReward: (_, _) {
          earned = true;
        },
      );
      shown = true;
      _sinceReward
        ..reset()
        ..start();
      if (!await done.future.timeout(const Duration(seconds: 180))) {
        shown = false;
        throw const GameError('Iklan gagal dibuka.');
      }
      _sinceReward.reset();
      if (disposed || session != game.sync || mode != game.mode) {
        throw const GameError('Sesi telah berubah.');
      }
      if (session == null) {
        if (!earned) return 'Iklan belum selesai. Jatah tetap tersedia.';
        final gift = await game.localAd(kind);
        return '${gift.$2} ${gift.$1.label} masuk ke inventori lokal.';
      }
      for (int i = 0; i < 4 && session == game.sync; i++) {
        final receipt = await account!.request('ads/receipt?nonce=$nonce');
        if (receipt['completed'] == true && session == game.sync) {
          if (kind != Prize.hints && receipt['reward'] != kind.name) {
            throw const GameError('Periksa jenis hadiah pada akun.');
          }
          await game.act();
          return 'Hadiah ${kind.label} dikonfirmasi server.';
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      return 'Hadiah belum dikonfirmasi server. Periksa saldo nanti.';
    } finally {
      current?.dispose();
      busy = false;
      preload();
      if (!shown && nonce != null && account != null) {
        try {
          await account.request('ads/cancel', {'nonce': nonce});
        } catch (_) {}
      }
    }
  }

  void close() {
    disposed = true;
    _inter?.dispose();
  }
}

class AdaptiveBanner extends StatefulWidget {
  const AdaptiveBanner({super.key});
  @override
  State<AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends State<AdaptiveBanner> {
  BannerAd? ad;
  int width = 0;
  bool loaded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    final w = (size.width - padding.horizontal).floor();
    if (width != w) {
      width = w;
      ad?.dispose();
      ad = null;
      loaded = false;
      load(w);
    }
  }

  Future<void> load(int w) async {
    if (w <= 0) return;
    try {
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w);
      if (!mounted || w != width || size == null) return;
      ad = BannerAd(
        size: size,
        adUnitId: Ads.bannerId,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (a) {
            if (mounted && ad == a) setState(() => loaded = true);
          },
          onAdFailedToLoad: (a, _) {
            if (ad == a) ad = null;
            a.dispose();
          },
        ),
      );
      await ad!.load();
    } catch (_) {
      if (mounted && w == width) {
        ad?.dispose();
        ad = null;
      }
    }
  }

  @override
  void dispose() {
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded
      ? SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 8),
          child: SizedBox(
            width: ad!.size.width.toDouble(),
            height: ad!.size.height.toDouble(),
            child: AdWidget(ad: ad!),
          ),
        )
      : const SizedBox.shrink();
}
