import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../../../core/models/theme_model.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

class MapNodeWidget extends StatefulWidget {
  final ThemeModel theme;
  final bool isLocked;
  final int index;
  final VoidCallback onTap;

  const MapNodeWidget({
    Key? key,
    required this.theme,
    required this.isLocked,
    required this.index,
    required this.onTap,
  }) : super(key: key);

  @override
  State<MapNodeWidget> createState() => _MapNodeWidgetState();
}

class _MapNodeWidgetState extends State<MapNodeWidget> with TickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;
  late AnimationController _sparkleController;
  bool _isAnimatingSparkle = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (!widget.isLocked) {
      _pulseController.repeat(reverse: true);
    }

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Seed float progress to offset floating cycles across nodes
    _floatController.value = (widget.index * 0.25) % 1.0;
    _floatController.repeat(reverse: true);

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void didUpdateWidget(MapNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isLocked && oldWidget.isLocked) {
      _pulseController.repeat(reverse: true);
    } else if (widget.isLocked && !oldWidget.isLocked) {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  String _getLocalizedTitle(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'myHome': return l10n?.myHome ?? 'My Home';
      case 'mySchool': return l10n?.mySchool ?? 'My School';
      case 'theMarket': return l10n?.theMarket ?? 'The Market';
      case 'myVillage': return l10n?.myVillage ?? 'My Village';
      default: return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = widget.isLocked ? Colors.grey.shade400 : Colors.orangeAccent;
    final Color borderColor = widget.isLocked ? Colors.grey.shade600 : Colors.deepOrange;

    return GestureDetector(
      onTapDown: (widget.isLocked || _isAnimatingSparkle) ? null : (_) => setState(() => _isPressed = true),
      onTapUp: (widget.isLocked || _isAnimatingSparkle) ? null : (_) {
        setState(() {
          _isPressed = false;
          _isAnimatingSparkle = true;
        });
        _sparkleController.forward(from: 0.0).then((_) {
          if (mounted) {
            setState(() {
              _isAnimatingSparkle = false;
            });
            widget.onTap();
          }
        });
      },
      onTapCancel: (widget.isLocked || _isAnimatingSparkle) ? null : () => setState(() => _isPressed = false),
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseAnimation, _floatAnimation, _sparkleController]),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _floatAnimation.value),
            child: Transform.scale(
              scale: _isPressed ? 0.95 : (widget.isLocked ? 1.0 : _pulseAnimation.value),
              child: child,
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Node Bubble
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isLocked ? Colors.grey.shade300 : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: widget.isLocked ? Colors.black26 : Colors.amber.withOpacity(0.6),
                    blurRadius: widget.isLocked ? 10 : 20,
                    spreadRadius: widget.isLocked ? 0 : 6,
                    offset: _isPressed ? const Offset(0, 2) : const Offset(0, 6),
                  ),
                ],
                gradient: widget.isLocked 
                  ? null 
                  : const LinearGradient(
                      colors: [Color(0xFFFFD54F), Color(0xFFFF8A65)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              ),
              child: Container(
                margin: EdgeInsets.all(widget.isLocked ? 6 : 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isLocked ? Colors.grey.shade200 : Colors.white,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Icon
                    Icon(
                      widget.isLocked ? Icons.lock_rounded : Icons.star_rounded,
                      size: 50,
                      color: mainColor,
                    ),
                    // Level Indicator Badge
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: borderColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                        ),
                        child: Text(
                          '${widget.index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    // Tap sparkle overlay
                    if (_isAnimatingSparkle)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: NodeSparklePainter(progress: _sparkleController.value),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Title Label (Glassmorphic)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(widget.isLocked ? 0.6 : 0.72),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.isLocked 
                          ? Colors.grey.shade300.withOpacity(0.5) 
                          : Colors.orange.shade200.withOpacity(0.8),
                      width: 2,
                    ),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Text(
                    _getLocalizedTitle(context, widget.theme.titleKey),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: widget.isLocked ? Colors.grey.shade600 : Colors.orange.shade800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Sparkle particle burst custom painter for tap interaction
class NodeSparklePainter extends CustomPainter {
  final double progress;
  NodeSparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rand = math.Random(6789); // Seeded random to keep particle directions stable
    
    final paint = Paint()..style = PaintingStyle.fill;
    
    // 12 particles radiating outward
    for (int i = 0; i < 12; i++) {
      final double angle = rand.nextDouble() * 2 * math.pi;
      // Distance grows from 0 to 75 pixels
      final double distance = progress * 75.0;
      
      // Radius fades out as progress increases
      final double radius = (1.0 - progress) * 8.0;
      if (radius <= 0) continue;
      
      // Colors are vibrant gold, orange, and amber accents
      final colorVal = rand.nextInt(3);
      if (colorVal == 0) {
        paint.color = Colors.amberAccent.withOpacity(1.0 - progress);
      } else if (colorVal == 1) {
        paint.color = Colors.orangeAccent.withOpacity(1.0 - progress);
      } else {
        paint.color = Colors.yellow.withOpacity(1.0 - progress);
      }
      
      final double x = center.dx + math.cos(angle) * distance;
      final double y = center.dy + math.sin(angle) * distance;
      
      // Draw glowing particle
      canvas.drawCircle(Offset(x, y), radius, paint);
      // Subtle smaller inner white core
      canvas.drawCircle(Offset(x, y), radius * 0.4, Paint()..color = Colors.white.withOpacity(1.0 - progress));
    }
  }

  @override
  bool shouldRepaint(covariant NodeSparklePainter oldDelegate) => oldDelegate.progress != progress;
}
