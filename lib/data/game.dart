import '../game/engine.dart';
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
  Game(this.levels, this.store) {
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
    final next = Progress.restore(levels, p.toJson());
    final result = next.apply(op, practice: practice);
    await store.write(mode, next.toJson());
    p = next;
    return result;
  }

  bool available(String id) {
    final product = products[id]!;
    if (!online) return practice && id != 'adfree';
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
