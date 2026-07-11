import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/localization/localized_text.dart';

// Eid Color Palette
const _kGold   = Color(0xFFFFB703); // Crescent Gold
const _kGreen  = Color(0xFF2F9E44); // Mosque Green
const _kPurple = Color(0xFF4361EE); // Night Purple
const _kCream  = Color(0xFFFFFBF0); // Cream fill

class EidMosqueGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidMosqueGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidMosqueGame> createState() => _EidMosqueGameState();
}

class _EidMosqueGameState extends State<EidMosqueGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final Set<String> _placedItems = {};
  String _wrongTargetId = '';

  // 4 items to place: 3 stars, 1 moon
  final List<Map<String, dynamic>> _decorations = [
    {'id': 'moon', 'emoji': '🌙', 'label': 'අඩ හඳ', 'target': 'dome'},
    {'id': 'star1', 'emoji': '⭐', 'label': 'තරුව 1', 'target': 'spireLeft'},
    {'id': 'star2', 'emoji': '⭐', 'label': 'තරුව 2', 'target': 'spireRight'},
    {'id': 'star3', 'emoji': '⭐', 'label': 'තරුව 3', 'target': 'skyCenter'},
  ];

  late AnimationController _glowCtrl;
  late AnimationController _lanternCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;

  late Animation<double> _glowAnim;
  late Animation<double> _lanternSwing;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _showNextGuide();

      final duration = await ThemeSounds.playPrompt('audio/themes/eid_mosque_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _lanternCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _lanternSwing = Tween<double>(begin: -0.08, end: 0.08).animate(
      CurvedAnimation(parent: _lanternCtrl, curve: Curves.easeInOut),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _glowCtrl.dispose();
    _lanternCtrl.dispose();
    _pulseCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  bool get _isCompleted => _placedItems.length == 4;

  void _showNextGuide() {
    if (_isCompleted) return;

    // Bottom panel items are around y=+0.82 (near screen bottom)
    // Mosque drop targets:
    //   skyCenter  ≈ y=-0.55  (top of mosque area)
    //   dome       ≈ y=-0.20  (dome center)
    //   spireLeft  ≈ x=-0.55, y=-0.18
    //   spireRight ≈ x=+0.55, y=-0.18
    if (!_placedItems.contains('moon')) {
      // moon is 1st item in bottom panel (leftmost)
      _showGuide(const Alignment(-0.55, 0.85), const Alignment(0.0, -0.22));
    } else if (!_placedItems.contains('star1')) {
      // star1 is 2nd item
      _showGuide(const Alignment(-0.18, 0.85), const Alignment(-0.55, -0.20));
    } else if (!_placedItems.contains('star2')) {
      // star2 is 3rd item
      _showGuide(const Alignment(0.18, 0.85), const Alignment(0.55, -0.20));
    } else if (!_placedItems.contains('star3')) {
      // star3 is 4th item (rightmost)
      _showGuide(const Alignment(0.55, 0.85), const Alignment(0.0, -0.52));
    }
  }

  void _showGuide(Alignment start, Alignment end) {
    showAvuruduTeacherGuide(
      context,
      action: AvuruduGuideAction.drag,
      guideType: TeacherGuideType.hand,
      start: start,
      end: end,
      duration: const Duration(milliseconds: 3200),
      targets: const [],
    );
  }

  Future<void> _playVoiceAndLock(String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  Future<void> _playFeedbackAndLock({required bool isCorrect, String? customPath}) async {
    setState(() => _isNarrating = true);
    String path = customPath ?? '';
    if (path.isEmpty) {
      if (isCorrect) {
        path = 'audio/themes/eid_mosque_placed.mp3';
      } else {
        path = (AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta')
            ? 'audio/wrong.mp3'
            : 'audio/themes/avurudu_work_wrong.mp3';
      }
    }
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onItemDropped(String itemId, String targetId) {
    if (_isCompleted) return;

    final item = _decorations.firstWhere((d) => d['id'] == itemId);
    final expectedTarget = item['target'] as String;

    if (expectedTarget == targetId) {
      setState(() {
        _placedItems.add(itemId);
        _wrongTargetId = '';
      });

      if (_isCompleted) {
        _playVoiceAndLock('audio/themes/eid_mosque_completed.mp3');
        _successCtrl.forward();
      } else {
        _playFeedbackAndLock(isCorrect: true);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _showNextGuide();
        });
      }
    } else {
      setState(() {
        _wrongTargetId = targetId;
      });
      _playFeedbackAndLock(isCorrect: false);
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) {
          setState(() {
            _wrongTargetId = '';
          });
        }
      });
    }
  }

  Widget _buildLanternsRow() {
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(5, (i) {
          final phase = i.isEven ? _lanternSwing.value : -_lanternSwing.value;
          return AnimatedBuilder(
            animation: _lanternSwing,
            builder: (_, child) => Transform.rotate(
              angle: phase,
              alignment: Alignment.topCenter,
              child: child,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 2,
                  height: 16,
                  color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: [
                      const Color(0xFFD32F2F),
                      const Color(0xFFE65100),
                      const Color(0xFF880E4F),
                      const Color(0xFF1B5E20),
                      const Color(0xFF0D47A1),
                    ][i],
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: [
                          Colors.red,
                          Colors.orange,
                          Colors.pink,
                          Colors.green,
                          Colors.blue,
                        ][i].withValues(alpha: 0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Text('🏮', style: TextStyle(fontSize: 20)),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () async {
              if (_isNarrating) return;
              _playVoiceAndLock('audio/themes/eid_mosque_prompt.mp3');
            },
            icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
            tooltip: 'නැවත අහන්න',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Sunset Sky Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2C194D), // Soft evening purple
                    Color(0xFF5E2B66), // Pinkish purple
                    Color(0xFF90426F), // Rose
                    Color(0xFFC76466), // Peach
                    Color(0xFFE99C6A), // Orange sunset
                    Color(0xFFFFD185), // Golden horizon
                  ],
                  stops: [0.0, 0.25, 0.45, 0.65, 0.85, 1.0],
                ),
              ),
            ),
          ),

          // Play Area (Mosque Silhouette & Drop Targets)
          SafeArea(
            child: IgnorePointer(
              ignoring: _isNarrating,
              child: Column(
              children: [
                _buildLanternsRow(),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _kPurple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: _kGold,
                          width: 5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 0,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Custom Painted Mosque Base (Drawn using CustomPaint)
                          Positioned.fill(
                            child: AnimatedBuilder(
                              animation: _glowCtrl,
                              builder: (context, _) {
                                return CustomPaint(
                                  painter: MosqueDecoratePainter(
                                    isLit: _isCompleted,
                                    glowScale: _glowAnim.value,
                                  ),
                                );
                              },
                            ),
                          ),

                          // Target 1: Dome center (for moon)
                          _buildDropTarget('dome', size.width * 0.42,
                              size.height * 0.16, 60, 60, '🌙'),

                          // Target 2: Spire Left (for star1)
                          _buildDropTarget('spireLeft', size.width * 0.14,
                              size.height * 0.19, 45, 45, '⭐'),

                          // Target 3: Spire Right (for star2)
                          _buildDropTarget('spireRight', size.width * 0.69,
                              size.height * 0.19, 45, 45, '⭐'),

                          // Target 4: Sky Center (for star3)
                          _buildDropTarget('skyCenter', size.width * 0.44,
                              size.height * 0.04, 45, 45, '⭐'),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Bottom Panel Tray (Draggable Items)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.16,
                    decoration: BoxDecoration(
                      color: _kCream,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: _kGold,
                        width: 5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 0,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: _isCompleted
                        ? Stack(
                            children: [
                              AutoNavigateOverlay(
                                  activity: widget.activity, module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _Next3DButton(
                                    onPressed: () {
                                      Future.delayed(const Duration(seconds: 4), () {
                                        if (mounted) {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AvuruduCompletionScreen(
                                                completedActivity: widget.activity,
                                                module: widget.module,
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _decorations.map((item) {
                              final String id = item['id'] as String;
                              final bool isPlaced = _placedItems.contains(id);

                              if (isPlaced) {
                                return const SizedBox(width: 60);
                              }

                              final Widget itemCard = _DraggableItemCard(
                                emoji: item['emoji'] as String,
                              );

                              return Draggable<String>(
                                data: id,
                                feedback: Material(
                                    color: Colors.transparent, child: itemCard),
                                childWhenDragging:
                                    Opacity(opacity: 0.3, child: itemCard),
                                child: MouseRegion(
                                    cursor: SystemMouseCursors.grab,
                                    child: itemCard),
                              );
                            }).toList(),
                          ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropTarget(
    String targetId,
    double left,
    double top,
    double width,
    double height,
    String expectedEmoji,
  ) {
    // Check if the item matching this target is already placed
    final matchingItem =
        _decorations.firstWhere((d) => d['target'] == targetId);
    final isMatched = _placedItems.contains(matchingItem['id']);

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: DragTarget<String>(
        onWillAccept: (_) => !isMatched,
        onAccept: (data) => _onItemDropped(data, targetId),
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;

          return AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, child) {
              final double scale = (!isMatched && !isHovering) ? _pulseAnim.value : 1.0;
              final bool isWrong = _wrongTargetId == targetId;
              return Transform.scale(
                scale: scale,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isMatched
                          ? Colors.transparent
                          : isWrong
                              ? Colors.red.shade400
                              : isHovering
                                  ? Colors.amberAccent
                                  : Colors.white.withValues(alpha: 0.6),
                      width: isWrong ? 4.0 : 2.5,
                      style: BorderStyle.solid,
                    ),
                    shape: BoxShape.circle,
                    color: isWrong
                        ? Colors.red.withValues(alpha: 0.3)
                        : isHovering
                            ? Colors.amber.withValues(alpha: 0.3)
                            : isMatched
                               ? Colors.transparent
                               : Colors.white.withValues(alpha: 0.15),
                  ),
                  alignment: Alignment.center,
                  child: isMatched
                      ? Text(expectedEmoji,
                          style: TextStyle(
                              fontSize: width * 0.7, color: Colors.amberAccent, shadows: [
                                Shadow(blurRadius: 10, color: Colors.amber.shade200, offset: Offset.zero)
                              ]))
                      : Text(
                          expectedEmoji,
                          style: TextStyle(
                            fontSize: width * 0.5,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// 3D draggable item card for mosque game
class _DraggableItemCard extends StatelessWidget {
  final String emoji;
  const _DraggableItemCard({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: _kCream,
        shape: BoxShape.circle,
        border: Border.all(color: _kGold, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 0,
            offset: Offset(0, 4),
          )
        ],
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 32)),
    );
  }
}

/// Reusable 3D next-step button with Eid palette and press animation.
class _Next3DButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _Next3DButton({required this.onPressed});

  @override
  State<_Next3DButton> createState() => _Next3DButtonState();
}

class _Next3DButtonState extends State<_Next3DButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: _kGold,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _kGreen, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 0,
                offset: Offset(0, 5),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_rounded, size: 24, color: Color(0xFF1E3C72)),
              SizedBox(width: 8),
              Text(
                'නියමයි! ඊළඟට යමු 🎉',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3C72),
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MosqueDecoratePainter extends CustomPainter {
  final bool isLit;
  final double glowScale;

  MosqueDecoratePainter({required this.isLit, required this.glowScale});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // A kid-friendly, colorful Mosque!
    // Base colors
    final wallPaint = Paint()..color = const Color(0xFFFAF9F6); // Warm creamy white
    final domePaint = Paint()..color = const Color(0xFF48CAE4); // Soft pastel teal/blue
    final goldPaint = Paint()..color = const Color(0xFFFFD166); // Cartoon gold
    final shadowPaint = Paint()..color = Colors.black12;

    // Ground curve
    final groundPath = Path()
      ..moveTo(0, h * 0.95)
      ..quadraticBezierTo(w * 0.5, h * 0.85, w, h * 0.95)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(groundPath, Paint()..color = const Color(0xFFB5E48C)); // Cute grass/ground

    void drawPillarWithDome(double x, double y, double width, double height) {
      // Pillar shadow
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, y + 2, width, height), const Radius.circular(8)),
        shadowPaint,
      );
      // Pillar
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, width, height), const Radius.circular(8)),
        wallPaint,
      );
      // Pillar Dome
      final minaretDome = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + width / 2, y - width * 1.5, x + width, y)
        ..close();
      canvas.drawPath(minaretDome, domePaint);

      // Spire tip
      canvas.drawLine(
        Offset(x + width / 2, y - width * 1.3),
        Offset(x + width / 2, y - width * 2),
        goldPaint..strokeWidth = 3..strokeCap = StrokeCap.round,
      );
    }

    // Left Minaret
    drawPillarWithDome(w * 0.12, h * 0.45, w * 0.08, h * 0.45);
    // Right Minaret
    drawPillarWithDome(w * 0.67, h * 0.45, w * 0.08, h * 0.45);

    // Main Building Base
    final mainWallRect = Rect.fromLTWH(w * 0.22, h * 0.55, w * 0.43, h * 0.35);
    canvas.drawRRect(RRect.fromRectAndRadius(mainWallRect.translate(0, 4), const Radius.circular(16)), shadowPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(mainWallRect, const Radius.circular(16)), wallPaint);

    // Decorative wall strip
    canvas.drawRect(Rect.fromLTWH(w * 0.22, h * 0.6, w * 0.43, h * 0.03), domePaint);

    // Main Central Dome (Cute rounded onion dome)
    final domeCenter = Offset(w * 0.435, h * 0.55);
    final domeWidth = w * 0.38;

    final domePath = Path()
      ..moveTo(domeCenter.dx - domeWidth / 2, domeCenter.dy)
      ..quadraticBezierTo(domeCenter.dx - domeWidth / 2, domeCenter.dy - h * 0.2, domeCenter.dx, domeCenter.dy - h * 0.25)
      ..quadraticBezierTo(domeCenter.dx + domeWidth / 2, domeCenter.dy - h * 0.2, domeCenter.dx + domeWidth / 2, domeCenter.dy)
      ..close();

    // Dome shadow
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(domePath, shadowPaint);
    canvas.restore();

    canvas.drawPath(domePath, domePaint);

    // Golden Dome Base banding
    canvas.drawRect(Rect.fromLTWH(domeCenter.dx - domeWidth / 2, domeCenter.dy - h * 0.03, domeWidth, h * 0.03), goldPaint);

    // Main Dome Spire
    canvas.drawLine(
      Offset(domeCenter.dx, domeCenter.dy - h * 0.25),
      Offset(domeCenter.dx, domeCenter.dy - h * 0.35),
      goldPaint..strokeWidth = 4..strokeCap = StrokeCap.round,
    );

    // Light up windows if completed
    final windowPaint = Paint()
      ..color = isLit ? const Color(0xFFFFE066) : const Color(0xFFB0C4DE)
      ..style = PaintingStyle.fill;
    final windowShadow = Paint()
      ..color = isLit ? const Color(0xFFFFD166).withValues(alpha: 0.6 * glowScale) : Colors.transparent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    void drawCuteWindow(double x, double y, double width, double height) {
      final windowPath = Path()
        ..moveTo(x, y + height)
        ..lineTo(x, y + height * 0.4)
        ..quadraticBezierTo(x + width / 2, y - height * 0.2, x + width, y + height * 0.4)
        ..lineTo(x + width, y + height)
        ..close();

      if (isLit) canvas.drawPath(windowPath, windowShadow);
      canvas.drawPath(windowPath, windowPaint);
    }

    drawCuteWindow(w * 0.27, h * 0.68, w * 0.08, h * 0.14);
    // Main door
    drawCuteWindow(w * 0.395, h * 0.68, w * 0.08, h * 0.18);
    drawCuteWindow(w * 0.52, h * 0.68, w * 0.08, h * 0.14);

    // Floating sky stars if isLit
    if (isLit) {
      final starsPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.8 * glowScale)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(w * 0.15, h * 0.15), 4, starsPaint);
      canvas.drawCircle(Offset(w * 0.82, h * 0.12), 3, starsPaint);
      canvas.drawCircle(Offset(w * 0.28, h * 0.08), 5, starsPaint);
      canvas.drawCircle(Offset(w * 0.72, h * 0.2), 3, starsPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
