import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';

/// Only the Windows preview and its tests use this in-memory practice game.
Future<Game> expeditionPreviewGame(List<Level> levels) async {
  final game = Game(levels, Store(null))..local('practice');
  await game.preferences();
  await game.act({'action': 'buy', 'product': 'rockets'});
  for (final level in levels.take(10)) {
    await game.act({'action': 'start', 'level': level.id});
    for (final word in level.words) {
      if (level.id == 10 && word == 'HUJAN') continue;
      await game.act({'action': 'word', 'level': level.id, 'word': word});
    }
  }
  return game;
}
