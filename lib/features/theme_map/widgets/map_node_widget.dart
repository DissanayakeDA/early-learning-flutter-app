import 'package:flutter/material.dart';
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

class _MapNodeWidgetState extends State<MapNodeWidget> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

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
      onTapDown: widget.isLocked ? null : (_) => setState(() => _isPressed = true),
      onTapUp: widget.isLocked ? null : (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: widget.isLocked ? null : () => setState(() => _isPressed = false),
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isPressed ? 0.95 : (widget.isLocked ? 1.0 : _pulseAnimation.value),
            child: child,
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Title Label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: widget.isLocked ? Colors.grey.shade300 : Colors.orange.shade200, width: 2),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
              child: Text(
                _getLocalizedTitle(context, widget.theme.titleKey),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: widget.isLocked ? Colors.grey.shade500 : Colors.orange.shade800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
