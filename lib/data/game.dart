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
  bool get online => sync != null && !sync!.device;
  bool get practice => mode == 'practice';
  bool get live => sync?.fresh == true;
  Json? get state => live ? sync!.state : null;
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
        ? Progress(levels, practice: true)
        : Progress.restore(levels, save);
  }

  DateTime get now => live
      ? DateTime.fromMillisecondsSinceEpoch(sync!.now, isUtc: true)
      : clock();
  bool get dailySupported => !online || state?['daily'] is Json;
  Future<void> visit() async {
    if (online || wibDay(now) <= p.daily.day) return;
    if (_writingRewards) await _waitForRewards();
    final next = p.fork();
    next.daily.visit(now);
    await _save(next);
  }

  bool _saving = false;
  bool _writingRewards = false;
  Future<void> _waitForRewards() async {
    while (_writingRewards) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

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
    if (_writingRewards) await _waitForRewards();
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
  Future<void>? _opening;
  Future<void> connect() =>
      _opening ??= _connect().whenComplete(() => _opening = null);
  Future<void> _connect() async {
    if (sync == null) {
      if (!Account.configured) {
        throw const GameError('Layanan online belum tersedia.');
      }
      final client = Account();
      try {
        final owner = await client.connect();
        sync = Sync(owner, store, client.request, levels, device: true);
        account = client;
      } catch (_) {
        client.close();
        rethrow;
      }
    }
    await act();
  }

  Future<void> _tail = Future.value();
  Future<Json> _remote(Sync s, Json? op) async {
    final result = await s.run(op);
    if (!s.device || sync != s) return result;
    // Credit ten completed boards once. Never accept a client balance.
    while ((s.state!['progress']['chapters'] as int) < p.chapters) {
      final chapter = s.state!['progress']['chapters'] as int;
      final solutions = <List<String>>[];
      for (int i = chapter * 10 + 1; i <= chapter * 10 + 10; i++) {
        final run = p.runs[i];
        final proof = p.proofs['$i'] as List?;
        final words = proof?.cast<String>() ?? run?.found.toList();
        if (words == null || words.length != levels[i - 1].words.length) break;
        solutions.add(words);
      }
      if (solutions.length != 10) break;
      await s.run({
        'action': 'chapter',
        'chapter': chapter + 1,
        'solutions': solutions,
      });
    }
    while (_saving) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    if (sync == s) {
      final next = p.fork()..deliver(s.state!);
      _writingRewards = true;
      try {
        await _save(next);
      } finally {
        _writingRewards = false;
      }
    }
    return result;
  }

  Future<Json> act([Json? op]) async {
    final s = sync;
    final wallet =
        op == null ||
        op['action'] == 'spin' ||
        op['action'] == 'crown-daily' ||
        (op['action'] == 'buy' && products[op['product']]?.$3 == 'coins');
    if (s != null && s.device && wallet) {
      final job = _tail.then((_) => _remote(s, op));
      _tail = job.then<void>((_) {}, onError: (Object _) {});
      return job;
    }
    if (s != null && !s.device) {
      try {
        return await s.run(op);
      } finally {
        if (sync == s && s.progress != null) p = s.progress!;
      }
    }
    if (op == null) return {};
    if (wallet) {
      throw const GameError('Periksa koneksi internet lalu coba lagi.');
    }
    if (_writingRewards) await _waitForRewards();
    final next = p.fork(op['level'] as int?);
    final result = next.apply(op, practice: true);
    if (result['status'] != 'invalid' && result['status'] != 'duplicate') {
      await _save(next);
    }
    return result;
  }

  bool available(String id) {
    final product = products[id]!;
    if (!online && product.$3 == 'diamonds') return true;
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
