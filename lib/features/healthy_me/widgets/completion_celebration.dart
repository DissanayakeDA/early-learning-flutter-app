import 'dart:math';
import 'package:flutter/material.dart';

class CompletionCelebration extends StatefulWidget {
  final VoidCallback onNext;
  final String? message;

  const CompletionCelebration({
    required this.onNext,
    this.message,
    super.key,
  });

  @override
  State<CompletionCelebration> createState() => _CompletionCelebrationState();
}

class _CompletionCelebrationState extends State<CompletionCelebration>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();

    // Generate random particles
    for (int i = 0; i < 30; i++) {
      _particles.add(_Particle(
        x: 0,
        y: 0,
        color: Colors.primaries[_random.nextInt(Colors.primaries.length)],
        angle: _random.nextDouble() * 2 * pi,
        speed: _random.nextDouble() * 150 + 50,
        radius: _random.nextDouble() * 8 + 4,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      alignment: Alignment.center,
      child: Stack(
        children: [
          // Particle effect
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: _ParticlePainter(_particles, _controller.value),
                child: Container(),
              );
            },
          ),
          // Content
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Card(
                elevation: 16,
                shadowColor: Colors.black54,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 32),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE0F2F1), Colors.white],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32.0, vertical: 40.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '🎉 🥳 🌟',
                          style: TextStyle(fontSize: 54),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.message ??
                              (Localizations.localeOf(context).languageCode == 'ta'
                                  ? 'அருமை! நீங்கள் வெற்றி பெற்றீர்கள்! 🌟'
                                  : Localizations.localeOf(context).languageCode == 'en'
                                      ? 'Great! You won! 🌟'
                                      : 'නියමයි! ඔයා ජයග්‍රහණය කළා! 🌟'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D8B6F),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: widget.onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D8B6F),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 36, vertical: 18),
                            textStyle: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(Localizations.localeOf(context).languageCode == 'ta'
                                  ? 'முன்னேறுவோம்'
                                  : Localizations.localeOf(context).languageCode == 'en'
                                      ? 'Let\'s Go'
                                      : 'ඉදිරියට යමු'),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 22),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  double x;
  double y;
  final Color color;
  final double angle;
  final double speed;
  final double radius;

  _Particle({
    required this.x,
    required this.y,
    required this.color,
    required this.angle,
    required this.speed,
    required this.radius,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;

    for (var particle in particles) {
      final distance = particle.speed * progress;
      final x = center.dx + cos(particle.angle) * distance;
      final y = center.dy + sin(particle.angle) * distance;

      paint.color = particle.color.withValues(alpha: 1 - progress);
      canvas.drawCircle(Offset(x, y), particle.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
