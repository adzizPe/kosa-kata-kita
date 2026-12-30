import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/account.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/daily.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/game/expedition.dart';
import 'package:kosa_kata_kita/services/ads.dart';
import 'package:kosa_kata_kita/services/media.dart';

void main() {
  final data = File('assets/data/levels.json').readAsStringSync();
  final levels = Level.load(data);
  final start = DateTime.utc(2026, 12, 30, 16, 59);
  test(
    'Simpanan lama mempertahankan klaim hari ini tanpa menebak hari lalu',
    () {
      final legacy = Daily().toJson()
        ..remove('trackedFrom')
        ..remove('taken')
        ..addAll({'day': wibDay(start), 'streak': 3, 'claimed': true});
      final saved = Daily.restore(legacy)
        ..visit(start.add(const Duration(days: 1)));
      expect(saved.hasHistory(1), isFalse);
      expect(saved.taken(2), isTrue);
      expect(saved.taken(3), isFalse);
    },
  );
  test(
    'Riwayat memisahkan kunjungan dan klaim lalu dimulai ulang tiap pekan',
    () {
      final daily = Daily()..visit(start);
      daily.claim(start);
      final saved = Daily.restore(daily.toJson());
      for (var i = 1; i <= 7; i++) {
        saved.visit(start.add(Duration(days: i)));
        expect(saved.taken(0), i < 7);
        expect(saved.taken(1), isFalse);
      }
      expect(saved.toJson()['taken'], 0);
    },
  );
  test(
    'Hadiah harian mengikuti WIB, aman saat masuk ulang dan berganti mode',
    () async {
      var time = start;
      final store = Store(null);
      Game load() => Game(levels, store, clock: () => time);
      final game = load();
      await game.visit();
      expect(await game.claimDaily(), (Prize.hints, 1));
      expect(game.p.hints, 4);
      await expectLater(load().claimDaily(), throwsA(isA<GameError>()));
      time = time.add(const Duration(minutes: 1));
      await game.visit();
      expect(game.p.daily.streak, 2);
      final claim = game.claimDaily();
      await expectLater(game.claimDaily(), throwsA(isA<GameError>()));
      expect(await claim, (Prize.diamonds, 3));
      expect(load().p.diamonds, 3);
      for (int day = 3; day <= 35; day++) {
        time = time.add(const Duration(days: 1));
        await game.visit();
        expect(game.p.daily.streak, day);
        if (day % 7 == 0) {
          expect(await game.claimDaily(), (
            Prize.diamonds,
            min(16, 8 + day ~/ 7 * 2),
          ));
        }
      }
      final balance = game.p.diamonds;
      time = start;
      await expectLater(game.claimDaily(), throwsA(isA<GameError>()));
      time = start.add(const Duration(days: 38));
      await game.visit();
      expect(game.p.daily.streak, 1);
      expect(game.p.diamonds, balance);
      game.local('practice');
      expect(game.p.daily.streak, 0);
      expect(game.p.diamonds, 100);
    },
  );
  test('Dua hadiah Diamond per hari dan kuota bantuan bersama Roket', () async {
    var time = start;
    final store = Store(null);
    Game load() => Game(levels, store, clock: () => time);
    final game = load();
    for (var i = 0; i < 2; i++) {
      final gift = await game.localAd(Prize.diamonds);
      expect(gift.$2, inInclusiveRange(1, 3));
    }
    await expectLater(
      load().localAd(Prize.diamonds),
      throwsA(isA<GameError>()),
    );
    expect(load().p.diamonds, inInclusiveRange(2, 6));
    for (var i = 0; i < 20; i++) {
      await game.localAd(i.isEven ? Prize.hints : Prize.rockets);
    }
    expect([game.p.hints, game.p.rockets], [13, 10]);
    time = start.add(const Duration(minutes: 2));
    await game.localAd(Prize.diamonds);
    await expectLater(game.localAd(Prize.rockets), throwsA(isA<GameError>()));
    time = start.add(const Duration(days: 1));
    expect(await game.localAd(Prize.hints), (Prize.hints, 1));
  });
  test('Akun menunggu server dan menolak hadiah lokal', () async {
    final game = Game(levels, Store(null));
    final server = Progress(levels)..daily.visit(start);
    Json state() => {
      'protocol': 1,
      'contentVersion': 2,
      'userId': 'qa',
      'serverNow': start.millisecondsSinceEpoch,
      'progress': server.toJson(),
      'economy': server.toJson()['economy'],
      'daily': server.daily.toJson(),
    };
    game.sync = Sync('qa', game.store, (path, [op]) async {
      if (path == 'state') return state();
      expect(op?['action'], 'daily-login');
      final gift = server.daily.claim(start);
      if (gift != null) server.credit(gift);
      return {'state': state(), 'claimed': gift != null};
    }, levels);
    await game.act();
    await expectLater(game.localAd(Prize.diamonds), throwsA(isA<GameError>()));
    expect(await game.claimDaily(), (Prize.hints, 1));
    await expectLater(game.claimDaily(), throwsA(isA<GameError>()));
    expect(game.p.hints, 4);
  });
  test('Versi 1 tetap membuka Level 31 dengan simpanan yang sama', () async {
    final temp = Directory.systemTemp.createTempSync('k3_migration_');
    addTearDown(() => temp.deleteSync(recursive: true));
    final legacy = Progress(levels.take(30).toList())..rockets = 7;
    legacy.completed.addAll(List.generate(30, (i) => i + 1));
    legacy.run(29).found.add('AYAH');
    final payload = jsonEncode({
      'schema': 1,
      'content': 1,
      'seq': 1,
      'data': legacy.toJson()..remove('daily'),
    });
    File('${temp.path}/k3-${digest("guest.1")}.json').writeAsStringSync(
      jsonEncode({'payload': payload, 'digest': digest(payload)}),
    );
    final game = Game(levels, Store(temp));
    expect(game.p.unlocked, 31);
    expect(game.p.run(29).found, contains('AYAH'));
    await game.visit();
    expect(Game(levels, Store(temp)).p.rockets, 7);
    expect(Expedition.values.length, 50);
    expect(Expedition.values.map((e) => e.title).toSet().length, 50);
    expect(Expedition.ofLevel(500).last, 500);
    expect(Expedition.collected(game.p), 3);
    await expectLater(
      game.act({'action': 'start', 'level': 32}),
      throwsA(isA<GameError>()),
    );
  });
  test('Konfigurasi iklan, sumber suara dan metadata katalog', () {
    final manifest = jsonDecode(
      File('assets/data/content_version.json').readAsStringSync(),
    );
    expect(manifest['version'], contentVersion);
    expect(manifest['levelsSha256'], digest(data));
    expect(Ads.enabled, false);
    expect(Ads.hasDiamond, true);
    expect(Ads.diamondId, endsWith('/2023831280'));
    expect(Ads.bannerId, endsWith('/4013213140'));
    expect(Ads.interId, endsWith('/9098018862'));
    expect(Ads.rewardId, endsWith('/6399703339'));
    expect(Ads.validUnit(''), false);
    expect(Ads.validUnit('ca-app-pub-3940256099942544/5224354917'), false);
    expect(Sound.menuVolume, greaterThan(Sound.playVolume));
    expect(Sound.effectVolume, greaterThan(Sound.menuVolume));
    expect(Sound.effectPath('word'), 'audio/sfx/correctnew.mp3');
    expect(File('assets/${Sound.effectPath("word")}').existsSync(), true);
  });
}
