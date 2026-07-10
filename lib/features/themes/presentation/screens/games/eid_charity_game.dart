import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';

class EidCharityGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidCharityGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidCharityGame> createState() => _EidCharityGameState();
}

class _EidCharityGameState extends State<EidCharityGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  // 3 items to place: Coins, Notes, Gift
  final List<Map<String, dynamic>> _charityItems = [
    {'id': 'coins', 'emoji': '🪙', 'label': 'කාසි', 'color': const Color(0xFFFFD700)},
    {'id': 'notes', 'emoji': '💵', 'label': 'මුදල්', 'color': const Color(0xFF4CAF50)},
    {'id': 'gift', 'emoji': '🎁', 'label': 'තෑග්ග', 'color': const Color(0xFFE91E63)},
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _starCtrl;
  late AnimationController _moonCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _starAnim;
  late Animation<double> _moonGlow;

  late List<_CharityStarParticle> _stars;
  final _rng = math.Random(77);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        guideType: TeacherGuideType.hand,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.12),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.12),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_charity_prompt.mp3');
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && _isNarrating) setState(() => _isNarrating = false);
    });

    _stars = List.generate(55, (_) => _CharityStarParticle(_rng));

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

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _starAnim = Tween<double>(begin: 0, end: 1).animate(_starCtrl);

    _moonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _moonGlow = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _moonCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    _starCtrl.dispose();
    _moonCtrl.dispose();
    super.dispose();
  }

  bool get _isCompleted => _droppedItems.length == 3;

  void _onItemDropped(String id) {
    if (_isCompleted) return;

    if (_droppedItems.contains(id)) return;

    setState(() {
      _droppedItems.add(id);
      _showError = false;
    });

    if (_isCompleted) {
      ThemeSounds.play('audio/themes/eid_charity_completed.mp3');
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/eid_charity_coin_instruction.mp3');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! ඔයා ගොඩක් අයට උදව් කළා! සදකා දීමෙන් අපිට ගොඩක් පින් ලැබෙනවා. 🪙🎁🕌';
    }
    if (_showError) return _errorMsg;

    final remaining = 3 - _droppedItems.length;
    if (remaining == 3)
      return '🪙 දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න.';
    return '✨ නියමයි! තව දේවල් $remaining ක් පෙට්ටියට දාන්න!';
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
          // ── Eid Night Sky Background ──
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

          // ── Animated Stars ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _starAnim,
              builder: (_, __) => CustomPaint(
                painter: _CharityStarryNightPainter(
                  stars: _stars,
                  t: _starAnim.value,
                  screenSize: size,
                ),
              ),
            ),
          ),

          // ── Crescent Moon ──
          Positioned(
            top: 60,
            right: 28,
            child: AnimatedBuilder(
              animation: _moonGlow,
              builder: (_, __) => Opacity(
                opacity: _moonGlow.value,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700)
                                .withValues(alpha: 0.4 * _moonGlow.value),
                            blurRadius: 30,
                            spreadRadius: 15,
                          ),
                        ],
                      ),
                    ),
                    const Text('🌙', style: TextStyle(fontSize: 52)),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: IgnorePointer(
              ignoring: _isNarrating,
              child: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                            width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.08),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: DragTarget<String>(
                        onWillAccept: (_) => !_isCompleted,
                        onAccept: (data) => _onItemDropped(data),
                        builder: (context, candidateData, rejectedData) {
                          final isHovering = candidateData.isNotEmpty;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isHovering
                                  ? const Color(0xFFFFD700).withValues(alpha: 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: _buildCharityScene(size),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Fairy Guide Speech Bubble
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  _buildSpeechBubble(),

                // Draggable Tray Panel
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1A0A4E),
                          Color(0xFF2D1B69),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                          width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text(
                                      'නියමයි! ඊළඟට යමු 🎉',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFD700),
                                      foregroundColor: const Color(0xFF1A0A4E),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 8,
                                      shadowColor: const Color(0xFFFFD700)
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _charityItems.map((item) {
                              final String id = item['id'] as String;
                              final bool isPlaced = _droppedItems.contains(id);

                              if (isPlaced) {
                                return const SizedBox(width: 85);
                              }

                              final Color baseColor = item['color'] as Color;

                              final Widget itemCard = _buildDraggableCard(
                                id: id,
                                emoji: item['emoji'] as String,
                                label: item['label'] as String,
                                baseColor: baseColor,
                              );

                              return Draggable<String>(
                                data: id,
                                feedback: Material(
                                    color: Colors.transparent,
                                    child: Transform.scale(
                                        scale: 1.15, child: itemCard)),
                                childWhenDragging:
                                    Opacity(opacity: 0.25, child: itemCard),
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

  Widget _buildDraggableCard({
    required String id,
    required String emoji,
    required String label,
    required Color baseColor,
  }) {
    // Pick gradient pair per item
    final List<Color> gradColors;
    if (id == 'coins') {
      gradColors = [const Color(0xFFFFD700), const Color(0xFFE85D04)];
    } else if (id == 'notes') {
      gradColors = [const Color(0xFF4CAF50), const Color(0xFF1B5E20)];
    } else {
      gradColors = [const Color(0xFFE91E63), const Color(0xFF880E4F)];
    }

    return Container(
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.2,
          colors: [
            gradColors[0].withValues(alpha: 0.35),
            gradColors[1].withValues(alpha: 0.20),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.8), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: gradColors[0].withValues(alpha: 0.45),
            blurRadius: 14,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 38)),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFFFD700).withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpeechBubble() {
    return AnimatedBuilder(
      animation: _brainAnim,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, _brainAnim.value), child: child),
      child: AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(_showError ? _shakeAnim.value : 0, 0),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A4E).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (_isCompleted) {
                      ThemeSounds.play('audio/themes/eid_charity_completed.mp3');
                    } else {
                      ThemeSounds.play('audio/themes/eid_charity_prompt.mp3');
                    }
                  },
                  child: const Text('🧚', style: TextStyle(fontSize: 40)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _showError
                          ? const Color(0xFF4A0010).withValues(alpha: 0.9)
                          : _isCompleted
                              ? const Color(0xFF003300).withValues(alpha: 0.9)
                              : const Color(0xFF0D1B3E).withValues(alpha: 0.9),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                      border: Border.all(
                        color: _showError
                            ? Colors.red.shade400
                            : _isCompleted
                                ? const Color(0xFF00E676)
                                : const Color(0xFFFFD700).withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      _speechText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _showError
                            ? const Color(0xFFFF8A80)
                            : _isCompleted
                                ? const Color(0xFF69F0AE)
                                : const Color(0xFFFFE082),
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
    );
  }

  Widget _buildCharityScene(Size size) {
    final hasCoins = _droppedItems.contains('coins');
    final hasNotes = _droppedItems.contains('notes');
    final hasGift = _droppedItems.contains('gift');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // ── Mosque silhouette at top ──
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                width: w,
                height: h * 0.22,
                child: CustomPaint(
                  painter: _MosquePainter(),
                ),
              ),
            ),

            // ── Premium Donation Box ──
            Positioned(
              bottom: h * 0.10,
              child: Container(
                width: w * 0.55,
                height: h * 0.50,
                decoration: BoxDecoration(
                  color: const Color(0xFF4A2C17), // Dark walnut brown
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFFFFD700), width: 5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: 4,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Gold Arabic-style decorative side panels
                    Positioned(
                      left: 10,
                      top: h * 0.08,
                      child: CustomPaint(
                        size: Size(w * 0.06, h * 0.25),
                        painter: _ArabicOrnamentPainter(),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      top: h * 0.08,
                      child: CustomPaint(
                        size: Size(w * 0.06, h * 0.25),
                        painter: _ArabicOrnamentPainter(),
                      ),
                    ),

                    // Gold stripe (slot area) near top
                    Positioned(
                      top: h * 0.50 * 0.30,
                      child: Container(
                        width: w * 0.45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),

                    // Coin slot opening
                    Positioned(
                      top: h * 0.50 * 0.30 - 10,
                      child: Container(
                        width: 40,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                              color: const Color(0xFFFFD700), width: 1),
                        ),
                      ),
                    ),

                    // Center label
                    Positioned(
                      top: h * 0.50 * 0.38,
                      child: const Text(
                        '💝 صدقة',
                        style: TextStyle(
                          fontSize: 22,
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                    // Pulsing heart at bottom
                    Positioned(
                      bottom: 16,
                      child: AnimatedBuilder(
                        animation: _glowAnim,
                        builder: (ctx, child) => Transform.scale(
                          scale: _glowAnim.value,
                          child: child,
                        ),
                        child: const Text('💖', style: TextStyle(fontSize: 40)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Dropped item: coins (top-left with golden glow) ──
            if (hasCoins)
              Positioned(
                bottom: h * 0.55,
                left: w * 0.05,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, -8 * (_glowAnim.value - 0.9) * 10),
                    child: Transform.scale(scale: _glowAnim.value, child: child),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.7),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Text('🪙', style: TextStyle(fontSize: 52)),
                  ),
                ),
              ),

            // ── Dropped item: notes (top-center) ──
            if (hasNotes)
              Positioned(
                bottom: h * 0.58,
                left: w * 0.38,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (_, child) => Transform.scale(
                      scale: _glowAnim.value * 0.98, child: child),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.6),
                          blurRadius: 16,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: const Text('💵', style: TextStyle(fontSize: 52)),
                  ),
                ),
              ),

            // ── Dropped item: gift (top-right) ──
            if (hasGift)
              Positioned(
                bottom: h * 0.54,
                right: w * 0.05,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, -4 * (_glowAnim.value - 0.9) * 10),
                    child: child,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE91E63).withValues(alpha: 0.6),
                          blurRadius: 16,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: const Text('🎁', style: TextStyle(fontSize: 56)),
                  ),
                ),
              ),

            if (_isCompleted) ...[
              Positioned(
                top: h * 0.24,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (ctx, _) => Transform.scale(
                    scale: _glowAnim.value * 1.5,
                    child: const Text('✨', style: TextStyle(fontSize: 70)),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────
//  Star Particle for charity game background
// ──────────────────────────────────────────────────────────
class _CharityStarParticle {
  double x, y, size, speed, twinkle;
  _CharityStarParticle(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble() * 0.55,
        size = 1.0 + rng.nextDouble() * 2.5,
        speed = 0.5 + rng.nextDouble() * 1.5,
        twinkle = rng.nextDouble() * math.pi * 2;
}

class _CharityStarryNightPainter extends CustomPainter {
  final List<_CharityStarParticle> stars;
  final double t;
  final Size screenSize;

  _CharityStarryNightPainter(
      {required this.stars, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var star in stars) {
      final twinkle =
          (math.sin(t * math.pi * 2 * star.speed + star.twinkle) + 1) / 2;
      paint.color = Colors.white.withValues(alpha: 0.3 + 0.7 * twinkle);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size * (0.7 + 0.3 * twinkle),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ──────────────────────────────────────────────────────────
//  Mosque Silhouette Painter
// ──────────────────────────────────────────────────────────
class _MosquePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A0A4E)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // ── Left minaret ──
    final leftMinaretRect = Rect.fromLTWH(w * 0.05, h * 0.30, w * 0.07, h * 0.70);
    canvas.drawRRect(
        RRect.fromRectAndRadius(leftMinaretRect, const Radius.circular(4)),
        paint);
    // Minaret top (small dome)
    final leftDomePath = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(w * 0.085, h * 0.28),
          width: w * 0.09,
          height: h * 0.14));
    canvas.drawPath(leftDomePath, paint);
    // Left crescent
    _drawCrescent(canvas, Offset(w * 0.085, h * 0.14), h * 0.10, paint);

    // ── Right minaret ──
    final rightMinaretRect = Rect.fromLTWH(w * 0.88, h * 0.30, w * 0.07, h * 0.70);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rightMinaretRect, const Radius.circular(4)),
        paint);
    final rightDomePath = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(w * 0.915, h * 0.28),
          width: w * 0.09,
          height: h * 0.14));
    canvas.drawPath(rightDomePath, paint);
    // Right crescent
    _drawCrescent(canvas, Offset(w * 0.915, h * 0.14), h * 0.10, paint);

    // ── Main building base ──
    final baseRect = Rect.fromLTWH(w * 0.18, h * 0.55, w * 0.64, h * 0.60);
    canvas.drawRRect(
        RRect.fromRectAndCorners(baseRect,
            topLeft: const Radius.circular(6),
            topRight: const Radius.circular(6)),
        paint);

    // ── Central dome ──
    final domePath = Path()
      ..moveTo(w * 0.18, h * 0.55)
      ..quadraticBezierTo(w * 0.50, -h * 0.10, w * 0.82, h * 0.55)
      ..close();
    canvas.drawPath(domePath, paint);

    // ── Doorway arch cutout (lighter) ──
    final archPaint = Paint()
      ..color = const Color(0xFF2D1B69)
      ..style = PaintingStyle.fill;
    final archPath = Path()
      ..moveTo(w * 0.43, h * 1.0)
      ..lineTo(w * 0.43, h * 0.72)
      ..quadraticBezierTo(w * 0.50, h * 0.58, w * 0.57, h * 0.72)
      ..lineTo(w * 0.57, h * 1.0)
      ..close();
    canvas.drawPath(archPath, archPaint);
  }

  void _drawCrescent(Canvas canvas, Offset center, double r, Paint paint) {
    final crescentPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    // Outer circle
    canvas.drawCircle(center, r * 0.5, crescentPaint);
    // Inner circle to carve crescent
    final cutPaint = Paint()
      ..color = const Color(0xFF1A0A4E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(center.dx + r * 0.18, center.dy - r * 0.08), r * 0.38, cutPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ──────────────────────────────────────────────────────────
//  Arabic Ornament Painter (side panel of donation box)
// ──────────────────────────────────────────────────────────
class _ArabicOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final cx = size.width / 2;
    final steps = 4;
    final stepH = size.height / steps;

    for (int i = 0; i < steps; i++) {
      final cy = stepH * i + stepH / 2;
      // Diamond shape
      final path = Path()
        ..moveTo(cx, cy - stepH * 0.35)
        ..lineTo(cx + size.width * 0.4, cy)
        ..lineTo(cx, cy + stepH * 0.35)
        ..lineTo(cx - size.width * 0.4, cy)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
