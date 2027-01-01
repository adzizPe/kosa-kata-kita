import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../game/engine.dart';
import 'store.dart';

class ApiError extends GameError {
  final int code;
  const ApiError(this.code, super.message);
}

typedef Request = Future<Json> Function(String path, [Json? body]);

class Account {
  static const origin = String.fromEnvironment('K3_ORIGIN');
  static const allowed = bool.fromEnvironment('K3_DEVICE_APPROVED');
  static bool get configured {
    final uri = Uri.tryParse(origin);
    return allowed &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.port == 443 &&
        uri.userInfo.isEmpty &&
        uri.origin == origin;
  }

  static const _session = FlutterSecureStorage();
  static const _key = 'k3-install-v1';
  final http.Client _http = http.Client();
  String? _cookie;
  Future<Json> _send(String path, [Json? body]) async {
    if (!configured) {
      throw const GameError('Layanan K3 belum dikonfigurasi.');
    }
    final req = http.Request(
      body == null ? 'GET' : 'POST',
      Uri.parse('$origin/api/mpay/$path'),
    )..followRedirects = false;
    if (_cookie != null) req.headers['Cookie'] = _cookie!;
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    try {
      final res = await _http
          .send(req)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        if (res.statusCode == 401) _cookie = null;
        throw ApiError(res.statusCode, switch (res.statusCode) {
          401 => 'Koneksi perlu diperbarui. Coba lagi.',
          403 => 'Akses ditolak. Periksa kepemilikan produk.',
          409 => 'Status berubah atau saldo belum cukup. Periksa kembali.',
          429 => 'Batas permintaan tercapai. Coba nanti.',
          _ => 'Layanan K3 belum tersedia. Coba lagi.',
        });
      }
      if (path == 'auth/device') {
        final header = res.headers['set-cookie'] ?? '';
        _cookie = RegExp(
          r'^mpay_session=[A-Za-z0-9_-]{43}(?=;)',
        ).firstMatch(header)?.group(0);
        if (_cookie == null) throw const GameError('Sesi K3 tidak valid.');
      }
      return jsonDecode(utf8.decode(res.bodyBytes)) as Json;
    } on GameError {
      rethrow;
    } catch (_) {
      throw const ApiError(0, 'Koneksi terputus. Coba lagi.');
    }
  }

  Future<Json> request(String path, [Json? body]) async {
    if (_cookie == null) await connect();
    try {
      return await _send('k3/$path', body);
    } on ApiError catch (e) {
      if (e.code != 401) rethrow;
      await connect();
      return _send('k3/$path', body);
    }
  }

  Future<String> connect() async {
    var credential = await _session.read(key: _key);
    if (credential == null) {
      final random = Random.secure();
      credential = List.generate(
        32,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await _session.write(key: _key, value: credential);
    }
    final result = await _send('auth/device', {'credential': credential});
    return result['user']['id'] as String;
  }

  void close() => _http.close();
}

class Sync {
  final String owner;
  final Store store;
  final Request request;
  final List<Level> levels;
  final _clock = Stopwatch();
  bool _locked = false;
  Json? state;
  Progress? progress;
  bool fresh = false;
  int get now =>
      (state?['serverNow'] as int? ?? 0) + _clock.elapsedMilliseconds;
  String get key => 'account:$owner';
  final bool device;
  Sync(
    this.owner,
    this.store,
    this.request,
    this.levels, {
    this.device = false,
  });
  bool get pending => store.read(key)?['op'] != null;
  Future<void> _commit(Json next, {Json? pending}) async {
    if (next['protocol'] != 1 ||
        next['userId'] != owner ||
        next['serverNow'] is! int) {
      throw const GameError('Sesi atau versi data berbeda.');
    }
    final p = Progress.restore(levels, {
      ...next['progress'] as Json,
      'economy': next['economy'],
      if (next['daily'] != null) 'daily': next['daily'],
    });
    await store.write(key, {'state': next, 'op': pending});
    state = next;
    progress = p;
    _clock
      ..reset()
      ..start();
    fresh = true;
  }

  Future<Json> _post(Json op) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await request('action', op);
      } on ApiError catch (e) {
        if (e.code >= 400 && e.code < 500 && e.code != 401 && e.code != 429) {
          await store.write(key, {'state': state, 'op': null});
          await _commit(await request('state'));
        }
        if (attempt != 0 || e.code != 0 && e.code < 500) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    }
  }

  Future<Json> run([Json? wanted]) async {
    if (_locked) throw const GameError('Tunggu sebentar.');
    _locked = true;
    fresh = false;
    try {
      final old = store.read(key)?['op'] as Json?;
      if (old != null) {
        final confirmed = await _post(old);
        await _commit(confirmed['state']);
        if (wanted != null) {
          throw const GameError(
            'Tindakan sebelumnya sudah diperiksa. Periksa saldo sebelum melanjutkan.',
          );
        }
        return confirmed;
      }
      if (wanted == null) {
        await _commit(await request('state'));
        return {};
      }
      if (state == null) throw const GameError('Coba sambungkan ulang.');
      if ((wanted['level'] as int? ?? 0) > 30 &&
          state?['contentVersion'] != contentVersion) {
        throw const GameError(
          'Server akun belum mendukung 500 level. Progres lokal tetap tersedia.',
        );
      }
      final rng = Random.secure();
      final op = {
        ...wanted,
        'requestKey':
            'k3:${List.generate(16, (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}',
      };
      await store.write(key, {'state': state, 'op': op});
      final result = await _post(op);
      await _commit(result['state']);
      return result;
    } finally {
      _locked = false;
    }
  }
}
