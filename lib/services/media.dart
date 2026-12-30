import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../widgets/art.dart';
import '../widgets/menu_frame.dart';

class LoopArt extends StatefulWidget {
  final bool victory, active;
  const LoopArt({super.key, this.victory = false, this.active = true});
  @override
  State<LoopArt> createState() => _LoopArtState();
}

class _LoopArtState extends State<LoopArt> {
  static Future<bool>? _lightMode;
  Future<bool> _checkDevice() async {
    if (Theme.of(context).platform != TargetPlatform.android) return false;
    try {
      return await const MethodChannel(
            'k3/device',
          ).invokeMethod<bool>('lightMode') ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  VideoPlayerController? current;
  bool ready = false, failed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(LoopArt old) {
    super.didUpdateWidget(old);
    sync();
  }

  Future<void> sync() async {
    final play = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (!play) {
      if (current != null) {
        await current!.pause();
      }
      return;
    }
    if (failed) return;
    try {
      if (await (_lightMode ??= _checkDevice()) ||
          !mounted ||
          !widget.active ||
          MediaQuery.disableAnimationsOf(context)) {
        return;
      }
      if (current == null) {
        final c = VideoPlayerController.asset(
          'assets/video/${widget.victory ? 'victory/selamat-level-k3.mp4' : 'menu/k3mainmenu_1080x2400_60fps.mp4'}',
          videoPlayerOptions: VideoPlayerOptions(
            mixWithOthers: true,
            allowBackgroundPlayback: false,
          ),
        );
        current = c;
        c.addListener(() {
          if (mounted && !failed && c.value.hasError) {
            setState(() => failed = true);
          }
        });
        await c.initialize();
        if (!mounted) return;
        await c.setVolume(0);
        await c.setLooping(true);
        if (!mounted) return;
        setState(() => ready = true);
      }
      if (ready &&
          mounted &&
          widget.active &&
          !MediaQuery.disableAnimationsOf(context)) {
        await current!.play();
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    current?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      art(widget.victory ? 'selamat-level-k3-poster' : 'menu'),
      if (ready && !failed && !MediaQuery.disableAnimationsOf(context)) ...[
        VideoPlayer(current!),
        if (!widget.victory) const MenuDetail(),
      ],
    ],
  );
}

class Sound {
  static const bgm = 'menu.mp3';
  final bool enabled;
  Sound(this.enabled);
  AudioPlayer? _fx, _music, _correct;
  static const menuVolume = .36, playVolume = .08, effectVolume = 1.0;
  static String effectPath(String id) =>
      id == 'word' ? 'audio/sfx/correctnew.mp3' : 'audio/sfx/$id.wav';
  double _volume = menuVolume;
  bool active = true, _closed = false, _wanted = false;
  Future<void> _queue = Future.value();
  Future<void> effect([String id = 'tap']) async {
    if (!active || !enabled || _closed) return;
    try {
      final fx = id == 'word'
          ? (_correct ??= AudioPlayer())
          : (_fx ??= AudioPlayer());
      if (fx.state == PlayerState.playing) await fx.stop();
      if (!active || _closed) return;
      await fx.play(
        AssetSource(effectPath(id)),
        volume: effectVolume,
        ctx: AudioContext(
          android: const AudioContextAndroid(
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } catch (_) {}
  }

  void sync(bool foreground, bool music, {required bool menu}) {
    _volume = menu ? menuVolume : playVolume;
    active = foreground;
    _wanted = foreground && music;
    if (!enabled || _closed) return;
    _queue = _queue
        .then((_) async {
          if (!active) {
            await _fx?.stop();
            await _correct?.stop();
          }
          if (_closed) return;
          if (!_wanted) {
            await _music?.pause();
            return;
          }
          if (_music == null) {
            final p = _music = AudioPlayer();
            await p.setReleaseMode(ReleaseMode.loop);
            await p.setVolume(_volume);
            await p.setAudioContext(
              AudioContext(
                android: const AudioContextAndroid(
                  usageType: AndroidUsageType.game,
                  audioFocus: AndroidAudioFocus.gain,
                ),
              ),
            );
            await p.setSource(AssetSource('audio/bgm/$bgm'));
          }
          if (_closed) return;
          await _music!.setVolume(_volume);
          if (_wanted && !_closed && _music!.state != PlayerState.playing) {
            await _music!.resume();
          }
        })
        .catchError((Object _) {});
  }

  void close() {
    _closed = true;
    _fx?.dispose();
    _correct?.dispose();
    _music?.dispose();
  }
}
