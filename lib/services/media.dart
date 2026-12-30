import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../widgets/art.dart';

class LoopArt extends StatefulWidget {
  final bool victory, active;
  const LoopArt({super.key, this.victory = false, this.active = true});
  @override
  State<LoopArt> createState() => _LoopArtState();
}

class _LoopArtState extends State<LoopArt> {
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
      if (ready && !failed && !MediaQuery.disableAnimationsOf(context))
        VideoPlayer(current!),
    ],
  );
}

class Sound {
  static const bgm = 'menu.mp3';
  final bool enabled;
  Sound(this.enabled);
  AudioPlayer? _fx, _music;
  bool active = true, _closed = false, _wanted = false;
  Future<void> _queue = Future.value();
  Future<void> effect([String id = 'tap']) async {
    if (!active || !enabled || _closed) return;
    try {
      final fx = _fx ??= AudioPlayer();
      await fx.play(
        AssetSource('audio/sfx/$id.wav'),
        ctx: AudioContext(
          android: const AudioContextAndroid(
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } catch (_) {}
  }

  void sync(bool foreground, bool music) {
    active = foreground;
    _wanted = foreground && music;
    if (!enabled || _closed) return;
    _queue = _queue
        .then((_) async {
          if (!active) await _fx?.stop();
          if (_closed) return;
          if (!_wanted) {
            await _music?.pause();
            return;
          }
          if (_music == null) {
            final p = _music = AudioPlayer();
            await p.setReleaseMode(ReleaseMode.loop);
            await p.setVolume(.12);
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
          if (_wanted && !_closed && _music!.state != PlayerState.playing) {
            await _music!.resume();
          }
        })
        .catchError((Object _) {});
  }

  void close() {
    _closed = true;
    _fx?.dispose();
    _music?.dispose();
  }
}
