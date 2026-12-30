import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kosa_kata_kita/app.dart';
import 'package:kosa_kata_kita/data/account.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/services/ads.dart';
import 'package:kosa_kata_kita/services/billing.dart';

void main() {
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  Json state(String user, {int diamonds = 100}) {
    final p = Progress(levels, practice: true)..diamonds = diamonds;
    return {
      'userId': user,
      'serverNow': 12345678,
      'protocol': 1,
      'progress': p.toJson()..remove('economy'),
      'economy': p.toJson()['economy'],
    };
  }

  test(
    'Gagal setelah debit, ulang terbatas dengan kunci yang sama setelah restart',
    () async {
      final store = Store(null);
      final keys = <String>{};
      int attempts = 0;
      Future<Json> request(String route, [Json? op]) async {
        if (route == 'state') return state('a');
        keys.add(op!['requestKey']);
        expect(op.keys, unorderedEquals(['action', 'product', 'requestKey']));
        if (++attempts < 3) throw const ApiError(0, 'timeout');
        return {'state': state('a', diamonds: 0), 'replayed': true};
      }

      final initial = Sync('a', store, request, levels);
      await initial.run();
      await expectLater(
        initial.run({'action': 'buy', 'product': 'rockets'}),
        throwsA(isA<ApiError>()),
      );
      expect(attempts, 2);
      expect(initial.pending, true);
      final other = Sync('b', store, request, levels);
      expect(other.pending, false);
      await expectLater(other.run(), throwsA(isA<GameError>()));
      expect(other.fresh, false);
      final recovered = Sync('a', store, request, levels);
      expect((await recovered.run())['replayed'], true);
      expect(keys.length, 1);
      expect(recovered.pending, false);
      expect(recovered.progress!.diamonds, 0);
    },
  );
  test(
    'Konflik server mengambil snapshot baru, tanpa menggabungkan saldo',
    () async {
      final sync = Sync('a', Store(null), (path, [body]) async {
        if (path == 'action') throw const ApiError(409, 'konflik');
        return state('a', diamonds: 2);
      }, levels);
      await sync.run();
      await expectLater(
        sync.run({'action': 'buy', 'product': 'hints'}),
        throwsA(isA<ApiError>()),
      );
      expect(sync.pending, false);
      expect(sync.progress!.diamonds, 2);
    },
  );
  test('Permintaan yang lambat tidak bisa ditimpa aksi paralel', () async {
    final gate = Completer<Json>();
    final s = Sync('a', Store(null), (path, [body]) => gate.future, levels);
    final first = s.run();
    await expectLater(s.run({'action': 'spin'}), throwsA(isA<GameError>()));
    gate.complete(state('a'));
    await first;
    expect(s.progress!.diamonds, 100);
  });
  test('Save dua generasi, data rusak, tamu dan latihan terisolasi', () async {
    final dir = await Directory.systemTemp.createTemp('k3-test-');
    try {
      final game = Game(levels, Store(dir));
      await game.act({'action': 'word', 'level': 1, 'word': 'LAUT'});
      await game.act({'action': 'word', 'level': 1, 'word': 'TUA'});
      final current = File('${dir.path}/k3-${digest("guest.0")}.json');
      expect(current.existsSync(), true);
      current.writeAsStringSync('{bad');
      final restart = Game(levels, Store(dir));
      expect(restart.store.recovered, true);
      expect(restart.p.run(1).found, {'LAUT'});
      restart.local('practice');
      await restart.act({'action': 'buy', 'product': 'rockets'});
      expect(restart.p.rockets, 5);
      restart.local('guest');
      expect(restart.p.rockets, 0);
      expect(restart.p.run(1).found, {'LAUT'});
    } finally {
      await dir.delete(recursive: true);
    }
  });
  test(
    'Harga, periode, trial dan pembayaran pending ditolak bila tidak sesuai',
    () {
      bool check({
        String period = 'P1W',
        int micros = 29000000000,
        String? offer,
      }) => eligiblePlan(
        'k3_mahkota',
        'mingguan',
        offer,
        period,
        'IDR',
        micros,
        true,
      );
      expect(check(), true);
      expect(check(period: 'P1M'), false);
      expect(check(micros: 10), false);
      expect(check(offer: 'trial'), false);
      for (final status in PurchaseStatus.values) {
        expect(
          canVerify(status),
          [PurchaseStatus.purchased, PurchaseStatus.restored].contains(status),
        );
      }
    },
  );
  test(
    'Kebijakan iklan, replay, modal, bebas iklan dan distribusi target roda',
    () {
      for (final scene in ['menu', 'levels', 'play', 'shop', 'victory']) {
        expect(
          AdPolicy.banner(scene, false, false),
          ['menu', 'levels'].contains(scene),
        );
        expect(AdPolicy.banner(scene, true, false), false);
        expect(AdPolicy.banner(scene, false, true), false);
      }
      for (int count = 0; count <= 30; count++) {
        expect(
          AdPolicy.interstitial(count, true, true, false),
          count > 0 && count % 3 == 0,
        );
        expect(AdPolicy.interstitial(count, false, true, false), false);
        expect(AdPolicy.interstitial(count, true, false, false), false);
        expect(AdPolicy.interstitial(count, true, true, true), false);
      }
      var turns = 0.0;
      for (final i in [0, 3, 1, 4, 5, 2, 2]) {
        final target = spinTarget(turns, i, 6);
        expect(target - turns, greaterThanOrEqualTo(4 - 1e-8));
        expect(target % 1, closeTo((1 - i / 6) % 1, 1e-8));
        turns = target;
      }
    },
  );
}
