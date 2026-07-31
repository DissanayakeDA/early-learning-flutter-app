import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../core/assets/app_assets.dart';

class ExplorerBackground extends StatelessWidget {
  const ExplorerBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: AppAssets.image('assets/images/background/main_bg.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.18),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        const _FloatingNatureDecorations(),
        const IgnorePointer(child: _FloatingSparkles()),
        child,
      ],
    );
  }
}

class _FloatingNatureDecorations extends StatelessWidget {
  const _FloatingNatureDecorations();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 60,
          left: 12,
          child: _GentleFloat(
            delay: Duration.zero,
            child: Text('🍃', style: TextStyle(fontSize: 24)),
          ),
        ),
        Positioned(
          top: 120,
          right: 20,
          child: _GentleFloat(
            delay: Duration(milliseconds: 400),
            child: Text('🦋', style: TextStyle(fontSize: 22)),
          ),
        ),
        Positioned(
          bottom: 100,
          left: 24,
          child: _GentleFloat(
            delay: Duration(milliseconds: 800),
            child: Text('🌸', style: TextStyle(fontSize: 26)),
          ),
        ),
        Positioned(
          bottom: 60,
          right: 16,
          child: _GentleFloat(
            delay: Duration(milliseconds: 600),
            child: Text('🌿', style: TextStyle(fontSize: 28)),
          ),
        ),
        Positioned(
          top: 200,
          left: 50,
          child: _GentleFloat(
            delay: Duration(milliseconds: 1200),
            child: Text('🐛', style: TextStyle(fontSize: 18)),
          ),
        ),
        Positioned(
          bottom: 180,
          right: 45,
          child: _GentleFloat(
            delay: Duration(milliseconds: 1000),
            child: Text('🌼', style: TextStyle(fontSize: 22)),
          ),
        ),
      ],
    );
  }
}

class _GentleFloat extends StatefulWidget {
  const _GentleFloat({required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<_GentleFloat> createState() => _GentleFloatState();
}

class _GentleFloatState extends State<_GentleFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        return Transform.translate(
          offset: Offset(0, -5 * t),
          child: Opacity(opacity: 0.5 + 0.3 * t, child: child),
        );
      },
      child: widget.child,
    );
  }
}

class _FloatingSparkles extends StatefulWidget {
  const _FloatingSparkles();

  @override
  State<_FloatingSparkles> createState() => _FloatingSparklesState();
}

class _FloatingSparklesState extends State<_FloatingSparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return CustomPaint(
          painter: _SparklePainter(_ctrl.value),
        );
      },
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.progress);

  final double progress;

  static final List<_SparkleData> _sparkles = List.generate(20, (i) {
    final rng = math.Random(i * 42);
    return _SparkleData(
      xFrac: rng.nextDouble(),
      yFrac: rng.nextDouble(),
      phase: rng.nextDouble(),
      size: rng.nextDouble() * 2.5 + 1.0,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in _sparkles) {
      final t = ((progress + s.phase) % 1.0);
      final alpha = (math.sin(t * math.pi * 2) * 0.5 + 0.5) * 0.35;
      if (alpha < 0.05) continue;
      paint.color = const Color(0xFFFFD700).withValues(alpha: alpha);
      final x = s.xFrac * size.width + math.sin(t * math.pi * 2) * 8;
      final y = s.yFrac * size.height;
      canvas.drawCircle(Offset(x, y), s.size, paint);
      paint.color = Colors.white.withValues(alpha: alpha * 0.6);
      canvas.drawCircle(Offset(x, y), s.size * 1.8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => true;
}

class _SparkleData {
  const _SparkleData({
    required this.xFrac,
    required this.yFrac,
    required this.phase,
    required this.size,
  });

  final double xFrac;
  final double yFrac;
  final double phase;
  final double size;
}
