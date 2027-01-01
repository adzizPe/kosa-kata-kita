part of '../app.dart';

class _FloatingCrown extends StatefulWidget {
  final Game game;
  final double scale, top;
  final bool animate, claim;
  final VoidCallback onTap;
  const _FloatingCrown({
    required this.game,
    required this.scale,
    required this.top,
    required this.claim,
    required this.animate,
    required this.onTap,
  });
  @override
  State<_FloatingCrown> createState() => _FloatingCrownState();
}

class _FloatingCrownState extends State<_FloatingCrown>
    with SingleTickerProviderStateMixin {
  static const _slot = 'crown-position';
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  );
  Timer? _timer;
  Offset? _fraction;
  bool dragging = false;
  @override
  void initState() {
    super.initState();
    final saved = widget.game.store.read(_slot);
    if (saved?['x'] is num && saved?['y'] is num) {
      _fraction = Offset(
        (saved!['x'] as num).toDouble(),
        (saved['y'] as num).toDouble(),
      );
    }
    schedule();
  }

  @override
  void didUpdateWidget(_FloatingCrown old) {
    super.didUpdateWidget(old);
    if (widget.animate != old.animate) schedule();
  }

  void schedule() {
    _timer?.cancel();
    _pulse.reset();
    if (!widget.animate || dragging) return;
    _timer = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _pulse.forward(from: 0),
    );
  }

  void stopDrag() {
    dragging = false;
    schedule();
    final pos = _fraction;
    if (pos != null) {
      unawaited(
        widget.game.store.write(_slot, {'x': pos.dx, 'y': pos.dy}).catchError((
          Object e,
        ) {
          debugPrint('Posisi Mahkota tidak tersimpan');
        }),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final diameter = (120 * s).clamp(48.0, 78.0);
    // Keep both the hit area and the notification clear of the HUD and Mulai.
    final left = 32 * s, top = widget.top * s + max(28.0, 52 * s) + 16;
    final dx = max(1.0, 720 * s - 2 * left - diameter),
        dy = max(1.0, 1144 * s - 12 - top - diameter);
    final pos =
        _fraction ?? Offset(.01, ((705 * s - top) / dy).clamp(0.0, 1.0));
    return Positioned(
      left: left + dx * pos.dx,
      top: top + dy * pos.dy,
      width: diameter,
      height: diameter,
      child: GestureDetector(
        onPanStart: (_) {
          dragging = true;
          schedule();
        },
        onPanUpdate: (d) => setState(() {
          final current = _fraction ?? pos;
          _fraction = Offset(
            (current.dx + d.delta.dx / dx).clamp(0.0, 1.0),
            (current.dy + d.delta.dy / dy).clamp(0.0, 1.0),
          );
        }),
        onPanEnd: (_) => stopDrag(),
        onPanCancel: stopDrag,
        child: Press(
          'Mahkota mingguan',
          widget.onTap,
          AnimatedBuilder(
            animation: _pulse,
            child: RepaintBoundary(
              child: marked(crownDisc(), 'crown', widget.claim),
            ),
            builder: (_, child) {
              final t = _pulse.value;
              final lift = t < .63
                  ? sin(pi * t / .63)
                  : .28 * sin(pi * (t - .63) / .37);
              return Transform.translate(
                offset: Offset(0, -lift * 6),
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }
}
