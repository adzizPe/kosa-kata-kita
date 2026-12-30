import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'app.dart';
import 'data/game.dart';
import 'data/store.dart';
import 'game/engine.dart';

Future<Game> loadGame() async {
  final version = jsonDecode(
    await rootBundle.loadString('assets/data/content_version.json'),
  );
  if (version['version'] != contentVersion) {
    throw const GameError('Versi level tidak sesuai.');
  }
  final levels = Level.load(
    await rootBundle.loadString('assets/data/levels.json'),
  );
  final directory = await getApplicationSupportDirectory();
  return Game(levels, Store(directory));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
