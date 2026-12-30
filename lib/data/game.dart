import 'dart:math';
import '../game/engine.dart';
import '../game/daily.dart';
import 'account.dart';
import 'store.dart';

class Game {
  final Store store;
  final List<Level> levels;
  Account? account;
  Sync? sync;
  late Progress p;
  String mode = 'guest';
  bool sound = true, music = true;
  bool get online => sync != null;
  bool get practice => mode == 'practice';
  bool get live => sync?.fresh == true;
  Json? get state => live ? sync!.state : null;
  String get label => online
      ? (live ? 'Akun K3' : 'Periksa koneksi')
      : practice
      ? 'Latihan lokal'
      : 'Tamu lokal';
  final DateTime Function() clock;
  Game(this.levels, this.store, {this.clock = DateTime.now}) {
    final prefs = store.read('prefs');
    sound = prefs?['sound'] != false;
    music = prefs?['music'] != false;
    local(prefs?['mode'] == 'practice' ? 'practice' : 'guest');
  }
  void local(String id) {
    mode = id;
    sync = null;
    final save = store.read(id);
    p = save == null
        ? Progress(levels, practice: practice)
        : Progress.restore(levels, save);
  }

  DateTime get now => online
      ? DateTime.fromMillisecondsSinceEpoch(sync!.now, isUtc: true)
      : clock();
  bool get dailySupported => !online || state?['daily'] is Json;
  Future<void> visit() async {
    if (online || wibDay(now) <= p.daily.day) return;
    final next = p.fork();
    next.daily.visit(now);
    await _save(next);
  }

  bool _saving = false;
  Future<void> _save(Progress next) async {
    if (_saving) throw const GameError('Penyimpanan sedang berlangsung.');
    _saving = true;
    final slot = mode;
    try {
      await store.write(slot, next.toJson());
      if (!online && slot == mode) p = next;
    } finally {
      _saving = false;
    }
  }

  Future<Gift> claimDaily() async {
    if (online) {
      if (!dailySupported) {
        throw const GameError('Hadiah harian belum tersedia untuk akun ini.');
      }
      final before = p.daily.gift(p.daily.index);
      final response = await act({'action': 'daily-login'});
      if (response['claimed'] != true || !p.daily.claimed) {
        throw const GameError('Periksa kembali status hadiah harian.');
      }
      return before;
    }
    final next = p.fork();
    next.daily.visit(now);
    final gift = next.daily.claim(now);
    if (gift == null) throw const GameError('Hadiah hari ini sudah diambil.');
    next.credit(gift);
    await _save(next);
    return gift;
  }

  Future<Gift> localAd(Prize kind) async {
    if (online) {
      throw const GameError('Hadiah akun memerlukan konfirmasi server.');
    }
    final next = p.fork();
    next.daily.visit(now);
    final gift = next.daily.earned(kind, now, Random.secure());
    if (gift == null) throw const GameError('Batas iklan berhadiah tercapai.');
    next.credit(gift);
    await _save(next);
    return gift;
  }

  Future<void> preferences() =>
      store.write('prefs', {'mode': mode, 'music': music, 'sound': sound});
  Future<void> connect({bool interactive = true}) async {
    final client = Account();
    try {
      final owner = await client.connect(interactive: interactive);
      if (owner == null) {
        client.close();
        return;
      }
      final s = Sync(owner, store, client.request, levels);
      await s.run();
      account?.close();
      account = client;
      sync = s;
      p = s.progress!;
    } catch (_) {
      client.close();
      rethrow;
    }
  }

  Future<void> logout() async {
    await account?.logout();
    account = null;
    local(mode);
  }

  Future<Json> act([Json? op]) async {
    final s = sync;
    if (s != null) {
      try {
        return await s.run(op);
      } finally {
        if (sync == s && s.progress != null) p = s.progress!;
      }
    }
    if (op == null) return {};
    final next = p.fork(op['level'] as int?);
    final result = next.apply(op, practice: practice);
    if (result['status'] != 'invalid' && result['status'] != 'duplicate') {
      await _save(next);
    }
    return result;
  }

  bool available(String id) {
    final product = products[id]!;
    if (!online) {
      return practice && id != 'adfree' ||
          const ['rockets', 'hints'].contains(id);
    }
    final catalog = state?['catalog'] as List?;
    return catalog?.any(
          (entry) =>
              entry['id'] == id &&
              entry['cost'] == product.$2 &&
              entry['currency'] == product.$3 &&
              entry['amount'] == product.$4,
        ) ==
        true;
  }
}
