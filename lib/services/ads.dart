import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../game/engine.dart';
import '../data/game.dart';

class AdPolicy {
  static bool banner(String scene, bool modal, bool adFree) =>
      !modal && !adFree && ['menu', 'levels'].contains(scene);
  static bool interstitial(
    int count,
    bool first,
    bool resultVisible,
    bool adFree,
  ) => !adFree && resultVisible && first && count > 0 && count % 3 == 0;
}

class Ads {
  static const enabled =
      bool.fromEnvironment('K3_ADS_APPROVED') &&
      bool.fromEnvironment('K3_AUDIENCE_REVIEWED') &&
      !bool.fromEnvironment('K3_FAMILY_REVIEW', defaultValue: true);
  static const bannerId = kReleaseMode
      ? String.fromEnvironment('K3_BANNER')
      : 'ca-app-pub-3940256099942544/9214589741';
  static const interId = kReleaseMode
      ? String.fromEnvironment('K3_INTERSTITIAL')
      : 'ca-app-pub-3940256099942544/1033173712';
  static const rewardId = kReleaseMode
      ? String.fromEnvironment('K3_REWARDED')
      : 'ca-app-pub-3940256099942544/5224354917';
  final Game game;
  final VoidCallback changed;
  Ads(this.game, this.changed);
  bool ready = false, busy = false, disposed = false, loading = false;
  InterstitialAd? _inter;
  bool get automatic => ready && game.state?['economy']['adFree'] == false;
  Future<void> setup() async {
    if (!enabled ||
        [bannerId, interId, rewardId].any(
          (s) =>
              !RegExp(r'^ca-app-pub-\d{16}/\d{10}$').hasMatch(s) ||
              kReleaseMode && s.contains('3940256099942544'),
        )) {
      return;
    }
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

  void preload() {
    if (!automatic || _inter != null || loading || busy || disposed) return;
    loading = true;
    InterstitialAd.load(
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
        },
        onAdFailedToLoad: (_) {
          loading = false;
        },
      ),
    );
  }

  Future<void> between(bool Function() visible) async {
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

  Future<String> reward(bool Function() visible) async {
    if (!ready || busy || game.state?['ads']['ready'] != true) {
      throw const GameError(
        'Iklan membutuhkan akun online dan layanan iklan aktif.',
      );
    }
    busy = true;
    final account = game.account!;
    final session = game.sync!;
    String? nonce;
    bool shown = false;
    RewardedAd? current;
    try {
      final intent = await account.request('ads/start', {});
      nonce = intent['nonce'];
      if (intent['adUnit'] != rewardId ||
          intent['userId'] != session.owner ||
          nonce == null ||
          !RegExp(r'^k3_[a-f0-9]{48}$').hasMatch(nonce)) {
        throw const GameError('Unit iklan belum sesuai.');
      }
      final load = Completer<RewardedAd?>();
      await RewardedAd.load(
        adUnitId: rewardId,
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
      await ad.setServerSideOptions(
        ServerSideVerificationOptions(userId: session.owner, customData: nonce),
      );
      if (session != game.sync || !visible() || !ready) {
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
      await ad.show(onUserEarnedReward: (_, _) {});
      shown = true;
      if (!await done.future.timeout(const Duration(seconds: 180))) {
        shown = false;
        throw const GameError('Iklan gagal dibuka.');
      }
      for (int i = 0; i < 4 && session == game.sync; i++) {
        final receipt = await account.request('ads/receipt?nonce=$nonce');
        if (receipt['completed'] == true && session == game.sync) {
          await game.act();
          return 'Kunci jawaban masuk ke akun.';
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      return 'Hadiah belum dikonfirmasi server. Periksa saldo nanti.';
    } finally {
      current?.dispose();
      busy = false;
      if (!shown && nonce != null) {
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
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      w,
    );
    if (!mounted || w != width || size == null) return;
    ad = BannerAd(
      size: size,
      adUnitId: Ads.bannerId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (a) {
          if (mounted && ad == a) setState(() => loaded = true);
        },
        onAdFailedToLoad: (a, _) => a.dispose(),
      ),
    );
    await ad!.load();
  }

  @override
  void dispose() {
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded
      ? SizedBox(
          width: ad!.size.width.toDouble(),
          height: ad!.size.height.toDouble(),
          child: AdWidget(ad: ad!),
        )
      : const SizedBox.shrink();
}
