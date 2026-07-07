import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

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
  final Set<String> _placedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  // 4 items to place: 3 stars, 1 moon
  final List<Map<String, dynamic>> _decorations = [
    {'id': 'moon', 'emoji': '🌙', 'label': 'අඩ හඳ', 'target': 'dome'},
    {'id': 'star1', 'emoji': '⭐', 'label': 'තරුව 1', 'target': 'spireLeft'},
    {'id': 'star2', 'emoji': '⭐', 'label': 'තරුව 2', 'target': 'spireRight'},
    {'id': 'star3', 'emoji': '⭐', 'label': 'තරුව 3', 'target': 'skyCenter'},
  ];

  late AnimationController _glowCtrl;
  late AnimationController _lanternCtrl;
  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;

  late Animation<double> _glowAnim;
  late Animation<double> _lanternSwing;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.15),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.15),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_mosque_prompt.mp3');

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

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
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
    _glowCtrl.dispose();
    _lanternCtrl.dispose();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  bool get _isCompleted => _placedItems.length == 4;

  void _onItemDropped(String itemId, String targetId) {
    if (_isCompleted) return;

    final item = _decorations.firstWhere((d) => d['id'] == itemId);
    final expectedTarget = item['target'] as String;

    if (expectedTarget == targetId) {
      setState(() {
        _placedItems.add(itemId);
        _showError = false;
      });

      if (_isCompleted) {
        ThemeSounds.play('audio/themes/eid_mosque_completed.mp3');
        _successCtrl.forward();
      } else {
        ThemeSounds.play('audio/themes/eid_mosque_placed.mp3');
      }
    } else {
      setState(() {
        _showError = true;
        _errorMsg = '❌ අයියෝ! "${item['label']}" එතනට ගැලපෙන්නේ නැහැ!';
      });
      ThemeSounds.playWrongVoice();
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) setState(() => _showError = false);
      });
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! පල්ලිය ලස්සනට සැරසුවා! දැන් පල්ලිය ලස්සනට ආලෝකමත් වෙලා තියෙනවා!';
    }
    if (_showError) return _errorMsg;

    final remaining = 4 - _placedItems.length;
    if (remaining == 4)
      return '🕌 අපි පල්ලිය ලස්සනට සරසමු! තරු සහ සඳ පල්ලිය උඩට ඇදලා දාන්න!';
    return '✨ නියමයි! තව සැරසිලි $remaining ක් තියෙනවා!';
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
                    Color(0xFF0A0A2E), // Deep midnight
                    Color(0xFF1A0A4E), // Indigo night
                    Color(0xFF2D1B69), // Rich purple
                    Color(0xFF4A2080), // Violet
                    Color(0xFF7B3F20), // Warm dusk horizon
                    Color(0xFFB5601A), // Golden horizon
                  ],
                  stops: [0.0, 0.25, 0.45, 0.60, 0.80, 1.0],
                ),
              ),
            ),
          ),

          // Play Area (Mosque Silhouette & Drop Targets)
          SafeArea(
            child: Column(
              children: [
                _buildLanternsRow(),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(24),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.15)),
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

                // Brain Mascot Speech Bubble
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) AnimatedBuilder(
                  animation: _brainAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _brainAnim.value),
                    child: child,
                  ),
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  ThemeSounds.play('audio/themes/eid_mosque_completed.mp3');
                                } else {
                                  ThemeSounds.play('audio/themes/eid_mosque_prompt.mp3');
                                }
                              },
                              child: Image(image: AppAssets.image(
                                'assets/images/items_and_objects/fairy_guide.png'),
                                height: 58,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧚',
                                    style: TextStyle(fontSize: 40)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: _showError
                                      ? const Color(0xFFFFEBEE)
                                      : _isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: _showError
                                        ? Colors.red.shade200
                                        : _isCompleted
                                            ? Colors.green.shade300
                                            : Colors.amber.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
_speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFF1E3C72),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom Panel Tray (Draggable Items)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.16,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.2), width: 1.5),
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
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
                                            module: widget.module,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text(
                                      'නියමයි! ඊළඟට යමු 🎉',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade500,
                                      foregroundColor: const Color(0xFF1E3C72),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 6,
                                    ),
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

                              final Widget itemCard = Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.amber.shade400, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Text(item['emoji'] as String,
                                    style: const TextStyle(fontSize: 32)),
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

          return Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isMatched
                    ? Colors.transparent
                    : isHovering
                        ? Colors.amberAccent
                        : Colors.white.withOpacity(0.35),
                width: 2,
                style: BorderStyle.solid,
              ),
              shape: BoxShape.circle,
              color: isHovering
                  ? Colors.amber.withOpacity(0.15)
                  : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: isMatched
                ? Text(expectedEmoji,
                    style: TextStyle(
                        fontSize: width * 0.65, color: Colors.amberAccent))
                : Text(
                    expectedEmoji,
                    style: TextStyle(
                      fontSize: width * 0.55,
                      color: Colors.white.withOpacity(0.15),
                    ),
                  ),
          );
        },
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

    // Silhouette of Mosque Base
    final mosquePaint = Paint()
      ..color = const Color(0xFF0F1E24).withOpacity(0.9);

    final groundPath = Path()
      ..moveTo(0, h * 0.9)
      ..lineTo(w, h * 0.9)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(groundPath, mosquePaint);

    // Left Minaret Column
    canvas.drawRect(
        Rect.fromLTWH(w * 0.12, h * 0.35, w * 0.08, h * 0.55), mosquePaint);
    // Left Spire Top
    final leftSpirePath = Path()
      ..moveTo(w * 0.12, h * 0.35)
      ..lineTo(w * 0.16, h * 0.28)
      ..lineTo(w * 0.20, h * 0.35)
      ..close();
    canvas.drawPath(leftSpirePath, mosquePaint);

    // Right Minaret Column
    canvas.drawRect(
        Rect.fromLTWH(w * 0.67, h * 0.35, w * 0.08, h * 0.55), mosquePaint);
    // Right Spire Top
    final rightSpirePath = Path()
      ..moveTo(w * 0.67, h * 0.35)
      ..lineTo(w * 0.71, h * 0.28)
      ..lineTo(w * 0.75, h * 0.35)
      ..close();
    canvas.drawPath(rightSpirePath, mosquePaint);

    // Main Mosque Wall
    canvas.drawRect(
        Rect.fromLTWH(w * 0.20, h * 0.55, w * 0.47, h * 0.35), mosquePaint);

    // Main Dome
    final domeRect = Rect.fromLTWH(w * 0.28, h * 0.30, w * 0.31, w * 0.31);
    final domePath = Path()
      ..moveTo(w * 0.28, h * 0.55)
      ..arcTo(domeRect, math.pi, math.pi, false)
      ..close();
    canvas.drawPath(domePath, mosquePaint);

    // Dome Spire
    canvas.drawLine(
      Offset(w * 0.435, h * 0.30),
      Offset(w * 0.435, h * 0.24),
      Paint()
        ..color = const Color(0xFF0F1E24)
        ..strokeWidth = 3,
    );

    // Draw window arches (they light up yellow/amber if isLit is true)
    final windowPaint = Paint()
      ..color = isLit ? Colors.amberAccent : const Color(0xFF1E333C)
      ..style = PaintingStyle.fill;

    final windowGlowPaint = Paint()
      ..color = Colors.amberAccent.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    void drawArchWindow(double x, double y, double ww, double wh) {
      final archPath = Path()
        ..moveTo(x, y + wh)
        ..lineTo(x, y + wh * 0.4)
        ..quadraticBezierTo(x + ww / 2, y, x + ww, y + wh * 0.4)
        ..lineTo(x + ww, y + wh)
        ..close();
      if (isLit) {
        canvas.drawPath(archPath, windowGlowPaint);
      }
      canvas.drawPath(archPath, windowPaint);
    }

    // Windows in Mosque Wall
    drawArchWindow(w * 0.27, h * 0.64, w * 0.08, h * 0.16);
    drawArchWindow(w * 0.40, h * 0.64, w * 0.08, h * 0.16);
    drawArchWindow(w * 0.52, h * 0.64, w * 0.08, h * 0.16);

    // Small stars inside sky when isLit
    if (isLit) {
      final starsPaint = Paint()
        ..color = Colors.amberAccent.withOpacity(glowScale);
      canvas.drawCircle(Offset(w * 0.10, h * 0.12), 3, starsPaint);
      canvas.drawCircle(Offset(w * 0.85, h * 0.08), 2.5, starsPaint);
      canvas.drawCircle(Offset(w * 0.28, h * 0.06), 3.5, starsPaint);
      canvas.drawCircle(Offset(w * 0.70, h * 0.14), 2, starsPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
