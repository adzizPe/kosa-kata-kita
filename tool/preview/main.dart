import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:kosa_kata_kita/app.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/main.dart' as k3;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:video_player_win/video_player_win.dart';
import 'expedition.dart';

// Keep the desktop trial separate from the app and from automated tests.
class _PreviewPaths extends PathProviderPlatform {
  @override
  Future<String> getApplicationSupportPath() async {
    final folder = Directory(Platform.resolvedExecutable).parent;
    final save = Directory('${folder.path}/saves');
    await save.create(recursive: true);
    return save.path;
  }

  @override
  Future<String> getTemporaryPath() async => Directory.systemTemp.path;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _PreviewPaths();
  WindowsVideoPlayer.registerWith();
  if (Platform.environment['K3_PREVIEW_EXPEDITION'] == '1') {
    final levels = Level.load(
      await rootBundle.loadString('assets/data/levels.json'),
    );
    runApp(K3App(await expeditionPreviewGame(levels)));
    return;
  }
  k3.main();
}
