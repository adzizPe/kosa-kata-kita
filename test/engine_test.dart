import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosa_kata_kita/game/engine.dart';

void main() {
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  final reference =
      jsonDecode(File('test/fixtures/engine.json').readAsStringSync()) as List;
  test(
    '30 papan, jalur, huruf dan petunjuk identik dengan engine referensi',
    () {
      expect(levels.length, 30);
      final p = Progress(levels)..hints = 1000;
      for (final l in levels) {
        final ref = reference[l.id - 1];
        expect(l.letters, ref['letters']);
        expect(l.words, ref['words']);
        expect(l.paths.map((e) => e.toJson()).toList(), ref['board']['words']);
        expect(
          l.cells.entries
              .map((e) => {'x': e.key.$1, 'y': e.key.$2, 'char': e.value})
              .toList(),
          ref['board']['cells'],
        );
        expect(
          [l.width, l.height],
          [ref['board']['width'], ref['board']['height']],
        );
        for (final path in l.paths) {
          expect(path.points.map((q) => l.cells[q]).join(), path.word);
          final available = List.of(l.letters);
          for (final c in path.word.split('')) {
            expect(available.remove(c), true);
          }
        }
        for (final step in ref['hints']) {
          final result = p.apply({'action': 'hint', 'level': l.id});
          expect([result['key'], p.run(l.id).found.toList()], step);
        }
        expect(p.completed.contains(l.id), true);
      }
    },
  );
  test('Semua kata, replay, progres parsial, bonus dan level terakhir', () {
    var p = Progress(levels, practice: true);
    expect(() => p.run(2), throwsA(isA<GameError>()));
    for (final l in levels) {
      for (var round = 0; round < 2; round++) {
        Json submit(String word) => p.apply({
          'action': 'word',
          'level': l.id,
          'word': word,
        }, practice: true);
        p.apply({'action': 'start', 'level': l.id});
        expect(submit('SALAH')['status'], 'invalid');
        for (final w in l.words) {
          expect(submit(w)['status'], 'correct');
          p = Progress.restore(levels, jsonDecode(jsonEncode(p)));
          expect(submit(w)['status'], 'duplicate');
        }
        expect(p.completed.length, l.id);
        expect(p.diamonds, 100 + 20 * l.id);
        expect(p.coins, 5 + l.id ~/ 10 * 5);
      }
    }
    expect(p.unlocked, 30);
  });
  test('Batas saldo, bantuan, Roket dan inventori', () {
    final p = Progress(levels, practice: true);
    void buy(String item) =>
        p.apply({'action': 'buy', 'product': item}, practice: true);
    buy('rockets');
    expect(() => buy('rockets'), throwsA(isA<GameError>()));
    expect(p.diamonds, 0);
    for (final w in levels.first.words) {
      expect(p.apply({'action': 'rocket', 'level': 1})['word'], w);
    }
    expect(
      () => p.apply({'action': 'hint', 'level': 1}),
      throwsA(isA<GameError>()),
    );
    expect([p.rockets, p.hints], [2, 3]);
  });
  test('Seleksi mundur satu langkah, tanpa menggunakan posisi dua kali', () {
    final s = Selection()
      ..choose(1)
      ..choose(2)
      ..choose(3);
    expect(s.choose(1), false);
    s.choose(2);
    expect(s.ids, [1, 2]);
  });
}
