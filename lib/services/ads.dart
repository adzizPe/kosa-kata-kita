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
  final Game game;
  final VoidCallback changed;
  Ads(this.game, this.changed);
  bool ready = false, busy = false, disposed = false, loading = false;
  InterstitialAd? _inter;
  DateTime? _loadedAt;
  final Stopwatch _sinceReward = Stopwatch();
  bool get automatic {
    if (!ready || disposed) return false;
    if (game.p.adFree) return false;
    if (!game.online) return true;
    final economy = game.state?['economy'];
    return economy?['adFree'] == false &&
        (economy?['crownUntil'] as int? ?? 0) <= game.sync!.now;
  }

  bool supports(Prize kind) {
    if (kind == Prize.diamonds || !game.live) return false;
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
  Timer? _retry;
  bool privacyRequired = false;
  Future<void> updatePrivacy() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      if (disposed) return;
      privacyRequired = status == PrivacyOptionsRequirementStatus.required;
      changed();
    } catch (_) {
      // Keep the last valid decision during a temporary UMP failure.
    }
  }

  bool _starting = false, _requesting = false;
  int _attempt = 0;
  String status = 'Menyiapkan iklan';
  static final diagnostics = <String, int>{};
  static void result(String format, [int? error]) {
    if (error == null) {
      diagnostics.remove(format);
    } else {
      diagnostics[format] = error;
    }
  }

  String get info => [
    status,
    for (final e in diagnostics.entries) '\n${e.key} · kode ${e.value}',
  ].join();
  void _later(String reason) {
    if (disposed || ready) return;
    debugPrint('K3 Ads $reason');
    status = reason;
    changed();
    _retry?.cancel();
    _retry = Timer(
      Duration(seconds: [10, 30, 60, 120][_attempt.clamp(0, 3)]),
      setup,
    );
    _attempt++;
  }

  Future<void> setup() async {
    if (!enabled || disposed || ready || _requesting) return;
    _requesting = true;
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          if (disposed) return;
          ConsentForm.loadAndShowConsentFormIfRequired((e) {
            unawaited(updatePrivacy());
            _requesting = false;
            allow(e?.errorCode);
          });
        },
        (e) {
          _requesting = false;
          unawaited(updatePrivacy());
          allow(e.errorCode);
        },
      );
      // A saved consent decision may already allow ads.
      await allow();
    } catch (_) {
      _requesting = false;
      _later('Koneksi AdMob tertunda');
    }
  }

  Future<void> allow([int? error]) async {
    if (_starting || ready || disposed) return;
    var startedHere = false;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) {
        if (!_requesting) {
          _later(
            error == null
                ? 'Periksa pilihan iklan'
                : 'Persetujuan iklan tertunda ($error)',
          );
        }
        return;
      }
      if (_starting || ready || disposed) return;
      startedHere = true;
      _starting = true;
      await MobileAds.instance.initialize().timeout(
        const Duration(seconds: 35),
      );
      if (disposed) return;
      ready = true;
      _attempt = 0;
      _retry?.cancel();
      status = 'AdMob siap';
      changed();
      preload();
    } catch (_) {
      _later('AdMob belum tersambung');
    } finally {
      if (startedHere) _starting = false;
    }
  }

  Future<void> privacy() async {
    ready = false;
    _inter?.dispose();
    _inter = null;
    changed();
    await ConsentForm.showPrivacyOptionsForm((e) => allow(e?.errorCode));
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
            result('Interstisial');
            _inter = ad;
            _loadedAt = game.clock();
          },
          onAdFailedToLoad: (error) {
            result('Interstisial', error.code);
            debugPrint('K3 Ads interstisial ${error.code}');
            loading = false;
            _retry?.cancel();
            if (!disposed) _retry = Timer(const Duration(seconds: 60), preload);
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
    final session = game.sync!;
    final mode = game.mode;
    const unit = rewardId;
    final account = game.account;
    if (account == null) {
      busy = false;
      throw const GameError('Periksa koneksi internet.');
    }
    String? nonce;
    bool shown = false, earned = false;
    RewardedAd? current;
    try {
      final intent = await account.request('ads/start', {'reward': kind.name});
      nonce = intent['nonce'];
      if (intent['adUnit'] != unit ||
          intent['userId'] != session.owner ||
          intent['reward'] != kind.name ||
          nonce == null ||
          !RegExp(r'^k3_[a-f0-9]{48}$').hasMatch(nonce)) {
        throw const GameError('Unit atau hadiah iklan belum sesuai.');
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
              result('Hadiah');
              load.complete(ad);
            }
          },
          onAdFailedToLoad: (error) {
            result('Hadiah', error.code);
            debugPrint('K3 Ads reward ${error.code}');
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
      await ad.setServerSideOptions(
        ServerSideVerificationOptions(userId: session.owner, customData: nonce),
      );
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
      if (!earned) return 'Iklan belum selesai. Jatah tetap tersedia.';
      for (int i = 0; i < 4 && session == game.sync; i++) {
        final receipt = await account.request('ads/receipt?nonce=$nonce');
        if (receipt['completed'] == true && session == game.sync) {
          if (receipt['reward'] != kind.name) {
            throw const GameError('Periksa jenis hadiah.');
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
      if (!shown && nonce != null) {
        try {
          await account.request('ads/cancel', {'nonce': nonce});
        } catch (_) {}
      }
    }
  }

  void close() {
    disposed = true;
    _retry?.cancel();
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
  Timer? retry;
  void again(int w) {
    if (!mounted || w != width) return;
    retry?.cancel();
    retry = Timer(const Duration(seconds: 45), () => load(w));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    final w = (size.width - padding.horizontal).floor();
    if (width != w) {
      retry?.cancel();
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
      if (!mounted || w != width) return;
      if (size == null) {
        again(w);
        return;
      }
      ad = BannerAd(
        size: size,
        adUnitId: Ads.bannerId,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (a) {
            Ads.result('Banner');
            if (mounted && ad == a) setState(() => loaded = true);
          },
          onAdFailedToLoad: (a, error) {
            Ads.result('Banner', error.code);
            debugPrint('K3 Ads banner ${error.code}');
            if (ad == a) {
              ad = null;
              if (mounted) setState(() => loaded = false);
              again(w);
            }
            a.dispose();
          },
        ),
      );
      await ad!.load();
    } catch (_) {
      if (mounted && w == width) {
        ad?.dispose();
        ad = null;
        again(w);
      }
    }
  }

  @override
  void dispose() {
    retry?.cancel();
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
