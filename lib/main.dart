import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'app.dart';
import 'data/game.dart';
import 'data/store.dart';
import 'game/engine.dart';

Future<Game> loadGame() async {
  final (metadata, data, directory) = await (
    rootBundle.loadString('assets/data/content_version.json'),
    rootBundle.loadString('assets/data/levels.json'),
    getApplicationSupportDirectory(),
  ).wait;
  final version = jsonDecode(metadata);
  if (version['version'] != contentVersion) {
    throw const GameError('Versi level tidak sesuai.');
  }
  if (version['levelsSha256'] != sha256.convert(utf8.encode(data)).toString()) {
    throw const GameError('Berkas level tidak sesuai.');
  }
  final levels = Level.load(data);
  if (levels.length != version['levels'] || levels.length != 500) {
    throw const GameError('Jumlah level tidak sesuai.');
  }
  return Game(levels, Store(directory));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.deferFirstFrame();
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<Game> future = loadGame();
  @override
  void initState() {
    super.initState();
    // Keep Android's themed launch screen until the local load finishes.
    future
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(WidgetsBinding.instance.allowFirstFrame);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Game>(
    future: future,
    builder: (_, s) {
      if (s.hasData) return K3App(s.data!);
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xff030a37),
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (s.hasError)
                Image.asset('assets/images/splash.webp', fit: BoxFit.cover),
              if (s.hasError)
                Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Progres belum dapat dibaca. Periksa penyimpanan atau versi K3.',
                          ),
                          FilledButton(
                            onPressed: () =>
                                setState(() => future = loadGame()),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
