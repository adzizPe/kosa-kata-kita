import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'daily.dart';

typedef Json = Map<String, dynamic>;
typedef Point2 = (int, int);
String keyOf(Point2 p) => '${p.$1},${p.$2}';
const contentVersion = 2;
const levelDiamonds = 5, chapterCoins = 3;
const products = <String, (String, int, String, int)>{
  'rockets': ('5 Roket', 100, 'diamonds', 5),
  'hints': ('10 Kata Kunci', 150, 'diamonds', 10),
  'diamonds': ('1000 Diamond Kuning', 25, 'coins', 1000),
  'adfree': ('Bebas Iklan 48 Jam', 20, 'coins', 172800000),
  'chibi': ('Profil Anime Chibi', 10000, 'diamonds', 1),
};

class GameError implements Exception {
  final String message;
  const GameError(this.message);
  @override
  String toString() => message;
}

class Placement {
  final String word;
  final int x, y;
  final bool horizontal;
  Placement(this.word, this.x, this.y, this.horizontal);
  Point2 point(int i) => (x + (horizontal ? i : 0), y + (horizontal ? 0 : i));
  Iterable<Point2> get points => Iterable.generate(word.length, point);
  Json toJson() => {
    'word': word,
    'x': x,
    'y': y,
    'dir': horizontal ? 'h' : 'v',
  };
}

// Parse the catalogue once. Crossword placement is needed only for opened boards.
class _Boards extends ListBase<Level> {
  final List<dynamic> rows;
  late final _cache = List<Level?>.filled(rows.length, null);
  _Boards(this.rows);
  @override
  int get length => rows.length;
  @override
  set length(int value) => throw UnsupportedError('Katalog tetap');
  @override
  Level operator [](int i) =>
      _cache[i] ??= Level(i + 1, List<String>.from(rows[i]));
  @override
  void operator []=(int i, Level value) =>
      throw UnsupportedError('Katalog tetap');
}

class Level {
  final int id;
  final List<String> words;
  final List<String> letters = [];
  final Map<Point2, String> cells = {};
  final List<Placement> paths = [];
  int width = 0, height = 0;
  static List<Level> load(String data) => _Boards(jsonDecode(data) as List);
  Level(this.id, this.words) {
    final maxCount = <String, int>{};
    for (final word in words) {
      final freq = <String, int>{};
      for (final c in word.split('')) {
        freq[c] = (freq[c] ?? 0) + 1;
        maxCount[c] = max(freq[c]!, maxCount[c] ?? 0);
      }
    }
    for (final c in maxCount.keys) {
      letters.addAll(List.filled(maxCount[c]!, c));
    }
    _layout();
  }
  // Insertion order resolves ties in the original layout and in hint selection.
  void _layout() {
    final used = <Point2, Set<bool>>{};
    void place(Placement p) {
      paths.add(p);
      for (var i = 0; i < p.word.length; i++) {
        final q = p.point(i);
        cells[q] = p.word[i];
        (used[q] ??= {}).add(p.horizontal);
      }
    }

    int span(Iterable<int> v) => v.reduce(max) - v.reduce(min) + 1;
    int? score(Placement p) {
      if (cells.containsKey(p.point(-1)) ||
          cells.containsKey(p.point(p.word.length))) {
        return null;
      }
      var crosses = 0;
      for (var i = 0; i < p.word.length; i++) {
        final q = p.point(i);
        if (cells.containsKey(q)) {
          if (cells[q] != p.word[i] || used[q]!.contains(p.horizontal)) {
            return null;
          }
          crosses++;
        } else {
          for (final d in [-1, 1]) {
            if (cells.containsKey((
              q.$1 + (p.horizontal ? 0 : d),
              q.$2 + (p.horizontal ? d : 0),
            ))) {
              return null;
            }
          }
        }
      }
      final all = [...cells.keys, ...p.points];
      final w = span(all.map((q) => q.$1)), h = span(all.map((q) => q.$2));
      return crosses == 0 || max(w, h) > 10 ? null : w * h - 3 * crosses;
    }

    final sorted = words.indexed.toList()
      ..sort((a, b) {
        final n = b.$2.length.compareTo(a.$2.length);
        return n == 0 ? a.$1.compareTo(b.$1) : n;
      });
    final pending = sorted.map((e) => e.$2).toList();
    place(Placement(pending.removeAt(0), 0, 0, true));
    while (pending.isNotEmpty) {
      final count = pending.length;
      for (var n = count - 1; n >= 0; n--) {
        final s = pending[n];
        Placement? best;
        var cost = 10000;
        for (final q in cells.keys) {
          for (var i = 0; i < s.length; i++) {
            if (cells[q] != s[i]) continue;
            for (final horizontal in [true, false]) {
              final p = Placement(
                s,
                q.$1 - (horizontal ? i : 0),
                q.$2 - (horizontal ? 0 : i),
                horizontal,
              );
              final val = score(p);
              if (val != null && val < cost) {
                cost = val;
                best = p;
              }
            }
          }
        }
        if (best != null) {
          place(best);
          pending.removeAt(n);
        }
      }
      if (pending.length == count) break;
    }
    for (final w in pending) {
      place(Placement(w, 0, cells.keys.map((q) => q.$2).reduce(max) + 2, true));
    }
    final x = cells.keys.map((e) => e.$1).reduce(min),
        y = cells.keys.map((e) => e.$2).reduce(min);
    final copy = List.of(paths);
    paths.clear();
    cells.clear();
    used.clear();
    for (final p in copy) {
      place(Placement(p.word, p.x - x, p.y - y, p.horizontal));
    }
    width = span(cells.keys.map((q) => q.$1));
    height = span(cells.keys.map((q) => q.$2));
  }
}

class Run {
  final found = <String>{}, revealed = <String>{};
  Json toJson() => {'found': found.toList(), 'revealed': revealed.toList()};
  Set<String> visible(Level level) => {
    ...revealed,
    for (final p in level.paths)
      if (found.contains(p.word)) ...p.points.map(keyOf),
  };
}

class Progress {
  final List<Level> levels;
  final completed = <int>{};
  final runs = <int, Run>{};
  int hints = 3, diamonds = 0, coins = 0, rockets = 0;
  String name = 'Penjelajah', avatar = 'K';
  bool chibi = false;
  Daily daily = Daily();
  // Last cumulative deliveries applied to this save, committed with inventory.
  Json deliveries = {};
  // Preserve the original solution if the board is replayed before sync.
  Json proofs = {};
  int get chapters => completed.length ~/ 10;
  int get adUntil => deliveries['adUntil'] as int? ?? 0;
  int get crownUntil => deliveries['crownUntil'] as int? ?? 0;
  bool get adFree =>
      max(adUntil, crownUntil) > DateTime.now().millisecondsSinceEpoch;
  void deliver(Json snapshot) {
    final economy = snapshot['economy'] as Json;
    final progress = snapshot['progress'] as Json;
    if (progress['device'] != true ||
        (deliveries['id'] != null && deliveries['id'] != snapshot['userId'])) {
      throw const GameError('Data pembelian berbeda. Hubungi dukungan K3.');
    }
    final next = <String, dynamic>{
      'id': snapshot['userId'],
      'hints': progress['hints'],
      for (final key in ['diamonds', 'rockets', 'adUntil', 'crownUntil'])
        key: economy[key],
    };
    int delta(String key) =>
        (next[key] as int) - (deliveries[key] as int? ?? 0);
    if (['hints', 'diamonds', 'rockets'].any((k) => delta(k) < 0)) {
      throw const GameError('Periksa ulang inventori.');
    }
    hints += delta('hints');
    diamonds += delta('diamonds');
    rockets += delta('rockets');
    coins =
        (economy['coins'] as int) +
        chapterCoins * max(0, chapters - (progress['chapters'] as int));
    deliveries = next;
    daily.boostTimes = List<int>.from(snapshot['daily']['boostTimes']);
  }

  void credit(Gift gift) {
    final (kind, n) = gift;
    switch (kind) {
      case Prize.hints:
        hints += n;
      case Prize.rockets:
        rockets += n;
      case Prize.diamonds:
        diamonds += n;
    }
  }

  int get unlocked {
    var n = 1;
    while (n < levels.length && completed.contains(n)) {
      n++;
    }
    return n;
  }

  Progress(this.levels, {bool practice = false}) {
    if (practice) {
      diamonds = 100;
      coins = 5;
    }
  }
  Json toJson() => {
    'version': 1,
    'daily': daily.toJson(),
    'deliveries': deliveries,
    'proofs': proofs,
    'completed': completed.toList(),
    'runs': {for (final e in runs.entries) e.key.toString(): e.value.toJson()},
    'hints': hints,
    'name': name,
    'economy': {
      'diamonds': diamonds,
      'coins': coins,
      'rockets': rockets,
      'avatar': avatar,
      'owned': [if (chibi) 'chibi'],
    },
  };

  /// Copy the run being changed. Other boards are read-only during a move.
  /// Parsing and validating the full save is needed only on load.
  Progress fork([int? id]) {
    final next = Progress(levels)
      ..deliveries = deliveries
      ..proofs = proofs
      ..hints = hints
      ..diamonds = diamonds
      ..coins = coins
      ..rockets = rockets
      ..name = name
      ..avatar = avatar
      ..chibi = chibi
      ..daily = Daily.restore(daily.toJson());
    next.completed.addAll(completed);
    next.runs.addAll(runs);
    final old = runs[id];
    if (id != null && old != null) {
      next.runs[id] = Run()
        ..found.addAll(old.found)
        ..revealed.addAll(old.revealed);
    }
    return next;
  }

  factory Progress.restore(List<Level> levels, Json data) {
    if (data['version'] != 1) {
      throw const GameError('Versi progres belum didukung.');
    }
    final p = Progress(levels)..daily = Daily.restore(data['daily'] as Json?);
    p.proofs = data['proofs'] as Json? ?? {};
    p.deliveries = data['deliveries'] as Json? ?? {};
    int count(dynamic v) =>
        v is int && v >= 0 ? v : throw const GameError('Data inventori rusak.');
    p.completed.addAll(
      (data['completed'] as List).whereType<int>().where(
        (i) => i > 0 && i <= levels.length,
      ),
    );
    p.hints = count(data['hints']);
    final name = (data['name'] as String).trim();
    if (name.isNotEmpty) p.name = String.fromCharCodes(name.runes.take(24));
    final economy = data['economy'] as Json;
    p.diamonds = count(economy['diamonds']);
    p.coins = count(economy['coins']);
    p.rockets = count(economy['rockets']);
    p.chibi = (economy['owned'] as List).contains('chibi');
    if (p.chibi && economy['avatar'] == 'chibi') p.avatar = 'chibi';
    final frontier = p.unlocked;
    for (var id = 1; id <= frontier; id++) {
      final raw = data['runs']['$id'];
      if (raw == null) continue;
      final level = levels[id - 1];
      final run = p.runs.putIfAbsent(level.id, Run.new);
      run.found.addAll(
        (raw['found'] as List).whereType<String>().where(level.words.contains),
      );
      final keys = level.cells.keys.map(keyOf).toSet();
      run.revealed.addAll(
        (raw['revealed'] as List).whereType<String>().where(keys.contains),
      );
    }
    return p;
  }
  Run run(int id) {
    if (id < 1 || id > unlocked) throw const GameError('Level belum terbuka.');
    return runs.putIfAbsent(id, Run.new);
  }

  Json apply(Json op, {bool practice = false}) {
    final action = op['action'];
    if (action == 'profile') {
      final value = (op['name'] as String).trim();
      if (value.isEmpty || value.length > 24) {
        throw const GameError('Gunakan nama sepanjang 1–24 karakter.');
      }
      if (op['avatar'] != 'K' && !(op['avatar'] == 'chibi' && chibi)) {
        throw const GameError('Avatar belum dimiliki.');
      }
      name = value;
      avatar = op['avatar'];
      return {'ok': true};
    }
    if (action == 'buy' &&
        (practice || const ['rockets', 'hints'].contains(op['product']))) {
      final String key = op['product'];
      final item = products[key];
      if (item == null || key == 'adfree') {
        throw const GameError('Periksa koneksi internet.');
      }
      if (key == 'chibi' && chibi) {
        throw const GameError('Profil sudah dimiliki.');
      }
      if (item.$2 > (item.$3 == 'coins' ? coins : diamonds)) {
        throw const GameError('Saldo belum cukup.');
      }
      if (item.$3 == 'coins') {
        coins -= item.$2;
      } else {
        diamonds -= item.$2;
      }
      switch (key) {
        case 'rockets':
          rockets += item.$4;
        case 'hints':
          hints += item.$4;
        case 'diamonds':
          diamonds += item.$4;
        case 'chibi':
          chibi = true;
      }
      return {'ok': true};
    }
    if (!['start', 'word', 'rocket', 'hint'].contains(action)) {
      throw const GameError('Periksa koneksi internet.');
    }
    final int id = op['level'];
    final r = run(id), level = levels[id - 1];
    final result = <String, dynamic>{};
    switch (action) {
      case 'start':
        if (r.found.length == level.words.length) {
          if (completed.contains(id) && !proofs.containsKey('$id')) {
            proofs = {...proofs, '$id': r.found.toList()};
          }
          runs[id] = Run();
        }
        return {'ok': true};
      case 'word':
        final String word = op['word'];
        if (!level.words.contains(word)) return {'status': 'invalid'};
        if (!r.found.add(word)) return {'status': 'duplicate'};
        result['status'] = 'correct';
      case 'rocket':
        final word = level.words.where((w) => !r.found.contains(w)).firstOrNull;
        if (rockets == 0 || word == null) {
          throw const GameError('Roket tidak tersedia.');
        }
        rockets--;
        r.found.add(word);
        result.addAll({'word': word, 'status': 'correct'});
      case 'hint':
        final visible = r.visible(level);
        final first = level.cells.keys
            .map(keyOf)
            .where((k) => !visible.contains(k))
            .firstOrNull;
        if (first == null || hints == 0) {
          throw const GameError('Bantuan tidak tersedia.');
        }
        hints--;
        r.revealed.add(first);
        visible.add(first);
        result['key'] = first;
        for (final path in level.paths) {
          if (path.points.map(keyOf).every(visible.contains)) {
            r.found.add(path.word);
          }
        }
    }
    final complete = r.found.length == level.words.length;
    result['complete'] = complete;
    if (complete && completed.add(id) && practice) {
      final bonus = id % 10 == 0 ? chapterCoins : 0;
      diamonds += levelDiamonds;
      coins += bonus;
      result['reward'] = {'diamonds': levelDiamonds, 'coins': bonus};
    }
    return result;
  }
}

class Selection {
  final ids = <int>[];
  bool choose(int i) {
    if (ids.length >= 2 && ids[ids.length - 2] == i) {
      ids.removeLast();
    } else if (!ids.contains(i)) {
      ids.add(i);
    } else {
      return false;
    }
    return true;
  }

  String word(List<String> letters) => ids.map((i) => letters[i]).join();
}
