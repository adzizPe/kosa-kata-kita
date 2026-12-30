import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
  static const oauth = String.fromEnvironment('K3_OAUTH_SERVER_ID');
  static const allowed = bool.fromEnvironment('K3_ACCOUNT_APPROVED');
  static bool get configured {
    final uri = Uri.tryParse(origin);
    return allowed &&
        oauth.endsWith('.apps.googleusercontent.com') &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.port == 443 &&
        uri.userInfo.isEmpty &&
        uri.origin == origin;
  }

  static const _session = FlutterSecureStorage();
  static const _key = 'k3-session-v1';
  static Future<void>? _init;
  final http.Client _http = http.Client();
  String? _cookie;
  String? _owner;
  Future<Json> _send(String path, [Json? body]) async {
    if (!configured) {
      throw const GameError('Layanan akun K3 belum dikonfigurasi.');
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
        if (res.statusCode == 401) await _session.delete(key: _key);
        throw ApiError(res.statusCode, switch (res.statusCode) {
          401 => 'Sesi berakhir. Masuk lagi dengan Google.',
          403 => 'Akses ditolak. Periksa akun dan kepemilikan.',
          409 => 'Status berubah atau saldo belum cukup. Periksa kembali.',
          429 => 'Batas permintaan tercapai. Coba nanti.',
          _ => 'Layanan K3 belum tersedia. Coba lagi.',
        });
      }
      if (path == 'auth/google') {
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
      throw const ApiError(0, 'Koneksi terputus. Periksa ulang tindakan akun.');
    }
  }

  Future<Json> request(String path, [Json? body]) => _send('k3/$path', body);
  Future<String?> connect({required bool interactive}) async {
    if (!configured) {
      throw const GameError(
        'Login Google untuk K3 belum tersedia. Progres lokal aman.',
      );
    }
    if (interactive) {
      _init ??= GoogleSignIn.instance.initialize(serverClientId: oauth);
      await _init;
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        throw const GameError('Kredensial Google belum tersedia.');
      }
      final user = (await _send('auth/google', {'credential': token}))['user'];
      if (user['email']?.toString().toLowerCase() !=
          account.email.toLowerCase()) {
        throw const GameError('Identitas akun tidak cocok.');
      }
      _owner = user['id'] as String;
    } else {
      final value = await _session.read(key: _key);
      if (value == null) return null;
      final data = jsonDecode(value);
      _cookie = data['cookie'];
      _owner = data['owner'];
    }
    final state = await request('state');
    if (state['userId'] != _owner || _owner == null) {
      throw const GameError('Identitas sesi berubah.');
    }
    await _session.write(
      key: _key,
      value: jsonEncode({'cookie': _cookie, 'owner': _owner}),
    );
    return _owner;
  }

  Future<void> logout() async {
    await _session.delete(key: _key);
    try {
      if (_cookie != null) {
        await _send('logout', {}).timeout(const Duration(seconds: 3));
      }
    } catch (_) {}
    _cookie = null;
    _owner = null;
    if (_init != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    _http.close();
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
  Sync(this.owner, this.store, this.request, this.levels);
  bool get pending => store.read(key)?['op'] != null;
  Future<void> _commit(Json next, {Json? pending}) async {
    if (next['protocol'] != 1 ||
        next['userId'] != owner ||
        next['serverNow'] is! int) {
      throw const GameError('Sesi atau versi akun berbeda.');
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
    if (_locked) throw const GameError('Akun masih diproses.');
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
      if (state == null) throw const GameError('Sambungkan ulang akun.');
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
