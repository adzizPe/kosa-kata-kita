import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import '../game/engine.dart';

String digest(String s) => sha256.convert(utf8.encode(s)).toString();

/// Two generations. A failed write leaves the newest valid slot untouched.
class Store {
  final Directory? directory;
  final _memory = <String, String>{};
  bool recovered = false;
  Store(this.directory);
  File _file(String id) => File('${directory!.path}/k3-${digest(id)}.json');
  (int, Json)? _read(String slot) {
    final file = directory == null ? null : _file(slot);
    try {
      final raw = file == null
          ? _memory[slot]
          : file.existsSync()
          ? file.readAsStringSync()
          : null;
      if (raw == null) return null;
      final envelope = jsonDecode(raw);
      final payload = envelope['payload'] as String;
      if (envelope['digest'] != digest(payload)) throw const FormatException();
      final doc = jsonDecode(payload) as Json;
      if (doc['schema'] != 1 || !{1, contentVersion}.contains(doc['content'])) {
        throw const GameError('Versi data berbeda. Perbarui K3.');
      }
      return (doc['seq'] as int, doc['data'] as Json);
    } on GameError {
      rethrow;
    } catch (_) {
      recovered = true;
      return null;
    }
  }

  (int, Json)? _latest(String id) {
    final a = _read('$id.0'), b = _read('$id.1');
    if (a == null) return b;
    return b == null || a.$1 > b.$1 ? a : b;
  }

  Future<void> erase(String id) async {
    for (final suffix in ['.0', '.1']) {
      final slot = '$id$suffix';
      _memory.remove(slot);
      if (directory != null) {
        final file = _file(slot);
        if (await file.exists()) await file.delete();
      }
    }
  }

  Json? read(String id) => _latest(id)?.$2;
  Future<void> write(String id, Json data) async {
    final seq = (_latest(id)?.$1 ?? 0) + 1;
    final key = '$id.${seq % 2}';
    final payload = jsonEncode({
      'seq': seq,
      'schema': 1,
      'content': contentVersion,
      'data': data,
    });
    final value = jsonEncode({'payload': payload, 'digest': digest(payload)});
    if (directory == null) {
      _memory[key] = value;
      return;
    }
    final target = _file(key);
    final temp = File('${target.path}.tmp');
    await temp.writeAsString(value, flush: true);
    await temp.rename(target.path);
  }
}
