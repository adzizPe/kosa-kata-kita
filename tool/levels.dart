import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:kosa_kata_kita/game/engine.dart';

String signature(Iterable<String> letters) => (letters.toList()..sort()).join();

bool connected(Level level) {
  final seen = <Point2>{};
  for (final path in level.paths) {
    if (seen.isNotEmpty && !path.points.any(seen.contains)) return false;
    seen.addAll(path.points);
  }
  return true;
}

// Use one distinct primary word per puzzle. Prefer words not seen recently.
// A new wheel can add one letter to the primary word for its crossings.
void main() {
  final source =
      jsonDecode(File('test/fixtures/engine.json').readAsStringSync()) as List;
  final rows = [for (final row in source) List<String>.from(row['words'])];
  if (rows.length != 30) throw StateError('Periksa versi referensi.');
  final pool = File(
    'tool/kata.txt',
  ).readAsStringSync().trim().split(RegExp(r'\s+'));
  final rng = Random(251230);
  final primaries = pool.where((w) => w.length >= 5).toList()..shuffle(rng);
  final used = <String, int>{};
  final last = <String, int>{};
  final wheels = <String>{};
  void remember(Level l) {
    for (final w in l.words) {
      used[w] = 1 + (used[w] ?? 0);
      last[w] = l.id;
    }
    wheels.add(signature(l.letters));
  }

  for (final (i, row) in rows.indexed) {
    remember(Level(i + 1, row));
  }
  primaries.removeWhere(used.containsKey);
  final letters = {for (final w in pool) w: w.split('')};
  final choices = <String, List<(String, String)>>{};
  List<(String, String)> matches(String root) => choices.putIfAbsent(root, () {
    final list = <(String, String)>[];
    for (final word in pool) {
      if (word.length > root.length || word == root) continue;
      final left = [...letters[root]!];
      var extra = '';
      for (final c in letters[word]!) {
        if (!left.remove(c)) extra += c;
        if (extra.length > 1) break;
      }
      if (extra.length <= 1) list.add((word, extra));
    }
    return list;
  });
  for (int id = 31; id <= 500; id++) {
    final tier = (id - 31) ~/ 100;
    final target = min(
      6,
      3 +
          (id % 10 == 0 ? 1 : 0) +
          (id % 3 == 0 ? 1 : 0) +
          (tier >= 1 ? 1 : 0) +
          (tier >= 3 ? 1 : 0),
    );
    final limit = min(8, 6 + tier);
    Level? selected;
    for (final count in [for (var k = target; k >= 3; k--) k]) {
      for (final root in primaries) {
        if (root.length > limit ||
            (last[root] ?? -100) > id - 25 ||
            (tier >= 2 && root.length < 6)) {
          continue;
        }
        final options = matches(root)
            .where(
              (q) =>
                  (last[q.$1] ?? -100) < id - 20 &&
                  (used[q.$1] ?? 0) < 6 &&
                  (q.$2.isEmpty || root.length < limit),
            )
            .toList();
        int score((String, String) item) =>
            (used[item.$1] ?? 0) * 9 +
            (item.$2.isEmpty ? 0 : 3) +
            (item.$1.length == 3 ? 3 : 0);
        options.shuffle(rng);
        options.sort((a, b) => score(a).compareTo(score(b)));
        for (final extra in {'', ...options.map((q) => q.$2)}) {
          final words = [root];
          for (final q in options) {
            if (q.$2.isNotEmpty && q.$2 != extra) continue;
            final test = Level(id, [...words, q.$1]);
            if (test.width > 9 || test.height > 9 || !connected(test)) continue;
            if (test.words.length == count) {
              if (wheels.contains(signature(test.letters))) continue;
              selected = test;
              break;
            }
            words.add(q.$1);
          }
          if (selected != null) break;
        }
        if (selected != null) break;
      }
      if (selected != null) break;
    }
    if (selected == null) throw StateError('Belum lengkap di level $id');
    rows.add(selected.words);
    primaries.remove(selected.words.first);
    remember(selected);
  }
  final data = jsonEncode(rows);
  File('assets/data/levels.json').writeAsStringSync(data);
  final metadata = File('assets/data/content_version.json');
  final meta = jsonDecode(metadata.readAsStringSync()) as Json;
  meta.addAll({
    'version': 2,
    'levels': rows.length,
    'levelsSha256': sha256.convert(utf8.encode(data)).toString(),
  });
  metadata.writeAsStringSync(
    "${const JsonEncoder.withIndent('  ').convert(meta)}\n",
  );
  stdout.writeln([
    rows.length,
    rows.expand((row) => row).length,
    used.length,
    wheels.length,
  ]);
}
