import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/data/account.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';

void main() {
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  test(
    'Progres tanpa login, klaim Mahkota sekali, kuota iklan dan saldo Play setelah restart',
    () async {
      final store = Store(null);
      int chapters = 0, claims = 0, coins = 5, hints = 0;
      Json snapshot() => {
        'protocol': 1,
        'contentVersion': 2,
        'userId': 'phone',
        'serverNow': DateTime.now().millisecondsSinceEpoch,
        'progress': {
          ...Progress(levels).toJson(),
          'hints': hints,
          'chapters': chapters,
          'device': true,
        },
        'economy': {
          ...Progress(levels).toJson()['economy'] as Json,
          'adUntil': 0,
          'crownUntil': DateTime.now().millisecondsSinceEpoch + 50000,
          'rockets': claims * 20,
          'diamonds': claims * 150,
          'coins': coins,
        },
        'daily': {...Progress(levels).daily.toJson(), 'boostTimes': <int>[]},
      };
      Future<Json> request(String path, [Json? op]) async {
        if (path == 'state') return snapshot();
        switch (op!['action']) {
          case 'chapter':
            expect(op['solutions'], hasLength(10));
            chapters++;
            coins += 3;
          case 'crown-daily':
            claims = 1;
        }
        return {'state': snapshot()};
      }

      Game load() =>
          Game(levels, store)
            ..sync = Sync('phone', store, request, levels, device: true);
      final game = load();
      await game.connect();
      for (final level in levels.take(10)) {
        for (final word in level.words) {
          await game.act({'action': 'word', 'word': word, 'level': level.id});
        }
      }
      await game.act({'action': 'start', 'level': 3});
      await game.act();
      expect(chapters, 1);
      expect(game.p.coins, 8);
      await game.act({'action': 'crown-daily'});
      await game.act({'action': 'rocket', 'level': 11});
      expect(game.p.rockets, 19);
      coins += 25;
      hints++;
      final restarted = load();
      await restarted.connect();
      await restarted.act();
      expect(restarted.p.unlocked, 11);
      expect(restarted.p.rockets, 19);
      expect(restarted.p.hints, 4);
      expect(restarted.p.coins, 33);
      expect(restarted.p.diamonds, 300);
      expect(restarted.p.adFree, true);
      expect(chapters, 1);
    },
  );
}
