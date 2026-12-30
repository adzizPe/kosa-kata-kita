import 'dart:io';
import 'dart:convert';
import 'package:kosa_kata_kita/game/engine.dart';

void main() {
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  File('backend/boards.json').writeAsStringSync(
    jsonEncode([
      for (final l in levels)
        {
          'words': l.words,
          'cells': l.cells.keys.map(keyOf).toList(),
          'paths': {
            for (final p in l.paths) p.word: p.points.map(keyOf).toList(),
          },
        },
    ]),
  );
}
