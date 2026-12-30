import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
// Access the plugin's in-memory registry only to simulate native callbacks.
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/daily.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/services/ads.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  late Ads ads;
  late Game game;
  late int displayed;
  late bool earn, available;
  setUp(() async {
    game = Game(levels, Store(null));
    await game.visit();
    displayed = 0;
    earn = true;
    available = true;
    ads = Ads(game, () {});
    messenger.setMockMethodCallHandler(instanceManager.channel, (call) async {
      final args = call.arguments as Map;
      final id = args['adId'] as int;
      final ad = instanceManager.adFor(id);
      switch (call.method) {
        case 'loadRewardedAd':
          expect(args['adUnitId'], Ads.rewardId);
          final reward = ad as RewardedAd;
          if (available) {
            reward.rewardedAdLoadCallback.onAdLoaded(reward);
          } else {
            reward.rewardedAdLoadCallback.onAdFailedToLoad(_NoFill());
          }
        case 'loadInterstitialAd':
          expect(args['adUnitId'], Ads.interId);
          final inter = ad as InterstitialAd;
          inter.adLoadCallback.onAdLoaded(inter);
        case 'showAdWithoutView':
          displayed++;
          if (ad is RewardedAd) {
            if (earn) {
              for (int i = 0; i < 2; i++) {
                ad.onUserEarnedRewardCallback!(ad, RewardItem(1, 'access'));
              }
            }
            ad.fullScreenContentCallback!.onAdDismissedFullScreenContent!(ad);
          } else if (ad is InterstitialAd) {
            ad.fullScreenContentCallback!.onAdDismissedFullScreenContent!(ad);
          }
        case 'disposeAd':
          break;
        default:
          fail(call.method);
      }
      return null;
    });
  });
  tearDown(() {
    ads.close();
    messenger.setMockMethodCallHandler(instanceManager.channel, null);
  });
  test(
    'Tanpa persetujuan, tanpa isi atau halaman berubah tidak mengurangi jatah',
    () async {
      await expectLater(
        ads.reward(Prize.hints, () => true),
        throwsA(isA<GameError>()),
      );
      ads.ready = true;
      available = false;
      await expectLater(
        ads.reward(Prize.rockets, () => true),
        throwsA(isA<GameError>()),
      );
      available = true;
      await expectLater(
        ads.reward(Prize.hints, () => false),
        throwsA(isA<GameError>()),
      );
      expect(displayed, 0);
      expect(game.p.daily.boostTimes, isEmpty);
      expect(ads.busy, false);
    },
  );
  test(
    'Tutup dini tanpa kredit, dua callback tetap satu hadiah, jeda interstisial',
    () async {
      ads.ready = true;
      earn = false;
      await ads.reward(Prize.rockets, () => true);
      expect(game.p.rockets, 0);
      earn = true;
      await ads.reward(Prize.rockets, () => true);
      await ads.reward(Prize.hints, () => true);
      expect([game.p.hints, game.p.rockets], [4, 1]);
      expect(game.p.daily.boostTimes.length, 2);
      await ads.between(() => true);
      expect(displayed, 3);
    },
  );
  test('Interstisial hanya saat siap dan hasil masih terlihat', () async {
    ads.ready = true;
    await ads.between(() => true);
    await ads.preload();
    await ads.between(() => false);
    expect(displayed, 0);
    await ads.between(() => true);
    expect(displayed, 1);
    expect(ads.busy, false);
  });
}

class _NoFill extends LoadAdError {
  _NoFill() : super(3, 'qa', 'Tidak ada iklan', null);
}
