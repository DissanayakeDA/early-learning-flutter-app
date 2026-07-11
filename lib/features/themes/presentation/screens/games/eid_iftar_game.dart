import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

class EidIftarGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidIftarGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidIftarGame> createState() => _EidIftarGameState();
}

class _EidIftarGameState extends State<EidIftarGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final Set<String> _droppedItems = {};
  bool _showError = false;
  final String _errorMsg = '';

  final List<Map<String, dynamic>> _iftarFoods = [
    {
      'id': 'dates',
      'emoji': '🫘',
      'label': 'රටඉඳි',
      'color': const Color(0xFFB5541A),
      'glowColor': const Color(0xFFFF8C42),
    },
    {
      'id': 'water',
      'emoji': '🫗',
      'label': 'වතුර ජොගුව',
      'color': const Color(0xFF1565C0),
      'glowColor': const Color(0xFF42A5F5),
    },
    {
      'id': 'sweets',
      'emoji': '🍮',
      'label': 'කෑම',
      'color': const Color(0xFFC62828),
      'glowColor': const Color(0xFFEF5350),
    },
  ];

  // Animation controllers
  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _starCtrl;
  late AnimationController _moonCtrl;
  late AnimationController _lanternCtrl;
  late AnimationController _tablePatternCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _starAnim;
  late Animation<double> _moonGlow;
  late Animation<double> _lanternSwing;
  late Animation<double> _tablePattern;

  // Stars for the background
  late List<_StarParticle> _stars;
  final _rng = math.Random(42);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final duration = await ThemeSounds.playPrompt('audio/themes/eid_iftar_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _stars = List.generate(60, (_) => _StarParticle(_rng));

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12, end: 12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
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

    _lanternCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _lanternSwing = Tween<double>(begin: -0.08, end: 0.08).animate(
      CurvedAnimation(parent: _lanternCtrl, curve: Curves.easeInOut),
    );

    _tablePatternCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _tablePattern = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _tablePatternCtrl, curve: Curves.easeInOut),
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
    _lanternCtrl.dispose();
    _tablePatternCtrl.dispose();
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
      ThemeSounds.play('audio/themes/eid_iftar_completed.mp3');
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/eid_iftar_correct.mp3');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! ඉෆ්තාර් මේසය සූදානම් කරලා ඉවරයි! දැන් පවුලේ සැමට එකතු වෙලා උපවාසය අවසන් කරන්න පුළුවන්. 🍮💧🌴🏡';
    }
    if (_showError) return _errorMsg;
    final remaining = 3 - _droppedItems.length;
    if (remaining == 3) {
      return '🍽️ උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ කෑම එකතු කරමු!';
    }
    return '✨ නියමයි! තව කෑම වර්ග $remaining ක් මේසය මත තියන්න!';
  }

  Widget _buildGuideOverlay() {
    if (_isCompleted) return const SizedBox.shrink();

    String? nextId;
    int fromIndex = -1;
    for (int i = 0; i < _iftarFoods.length; i++) {
      final id = _iftarFoods[i]['id'] as String;
      if (!_droppedItems.contains(id)) {
        nextId = id;
        fromIndex = i;
        break;
      }
    }

    if (nextId == null || fromIndex == -1) return const SizedBox.shrink();

    // Spaced horizontally: dates at index 0, water at index 1, sweets at index 2
    final startX = (fromIndex - 1.0) * 0.6;

    final Alignment endAlign;
    if (nextId == 'dates') {
      endAlign = const Alignment(-0.68, 0.38);
    } else if (nextId == 'water') {
      endAlign = const Alignment(0.68, 0.26);
    } else {
      endAlign = const Alignment(0.0, 0.12);
    }

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(nextId),
        action: AvuruduGuideAction.drag,
        guideType: TeacherGuideType.hand,
        start: Alignment(startX, 0.72),
        end: endAlign,
        targets: [
          Alignment(startX, 0.72),
          endAlign,
        ],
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
          // ── Ramadan Night Sky Background ──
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
                painter: _StarryNightPainter(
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
                    // Moon glow halo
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

          // ── Main Content ──
          SafeArea(
            child: IgnorePointer(
              ignoring: _isNarrating,
              child: Column(
              children: [
                // Swinging Lanterns Header
                _buildLanternsRow(),

                // Dining Scene (main area)
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                          width: 1.5,
                        ),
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
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: _buildDiningScene(size),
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
                _buildDraggableTray(size),
                if (!_isCompleted) _buildGuideOverlay(),
              ],
            ),
          ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Swinging Lanterns Row
  // ─────────────────────────────────────────────
  Widget _buildLanternsRow() {
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(5, (i) {
          // Alternating swing phases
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

  // ─────────────────────────────────────────────
  //  Fairy Guide Speech Bubble
  // ─────────────────────────────────────────────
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
                      ThemeSounds.play('audio/themes/eid_iftar_completed.mp3');
                    } else {
                      ThemeSounds.play('audio/themes/eid_iftar_prompt.mp3');
                    }
                  },
                  child: Image(image: AppAssets.image(
                    'assets/images/items_and_objects/fairy_guide.png'),
                    height: 58,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Text('🧚', style: TextStyle(fontSize: 40)),
                  ),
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

  // ─────────────────────────────────────────────
  //  Draggable Tray at Bottom
  // ─────────────────────────────────────────────
  Widget _buildDraggableTray(Size size) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
      child: Container(
        height: size.height * 0.17,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0A4E),
              Color(0xFF2D1B69),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.5),
            width: 2,
          ),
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
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          foregroundColor: const Color(0xFF1A0A4E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 8,
                          shadowColor:
                              const Color(0xFFFFD700).withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _iftarFoods.map((item) {
                  final String id = item['id'] as String;
                  final bool isPlaced = _droppedItems.contains(id);

                  if (isPlaced) {
                    return const SizedBox(width: 76);
                  }

                  final Color itemColor = item['color'] as Color;
                  final Color glowColor = item['glowColor'] as Color;

                  final Widget itemCard = Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          itemColor.withValues(alpha: 0.30),
                          itemColor.withValues(alpha: 0.15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: glowColor, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: glowColor.withValues(alpha: 0.5),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        id == 'dates'
                            ? const CuteDatesPlateGraphic(size: 38)
                            : Text(item['emoji'] as String,
                                style: const TextStyle(fontSize: 34)),
                        const SizedBox(height: 2),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: glowColor,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );

                  return Draggable<String>(
                    data: id,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Transform.scale(scale: 1.15, child: itemCard),
                    ),
                    childWhenDragging: Opacity(opacity: 0.25, child: itemCard),
                    child: MouseRegion(
                        cursor: SystemMouseCursors.grab, child: itemCard),
                  );
                }).toList(),
              ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Dining Scene with Beautiful Iftar Table
  // ─────────────────────────────────────────────
  Widget _buildDiningScene(Size size) {
    final hasDates = _droppedItems.contains('dates');
    final hasWater = _droppedItems.contains('water');
    final hasSweets = _droppedItems.contains('sweets');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // ── Decorative arch / window glow at the top ──
            Positioned(
              top: 0,
              child: Container(
                width: w * 0.6,
                height: h * 0.22,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFD700).withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // ── Beautiful wooden dining table with white tablecloth ──
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _tablePattern,
                builder: (_, child) => Container(
                  width: w,
                  height: h * 0.48,
                  decoration: BoxDecoration(
                    // Wood table surface
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF5D3A1A),
                        Color(0xFF3E2005),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFD700)
                          .withValues(alpha: _tablePattern.value * 0.6),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: child,
                ),
                child: Stack(
                  children: [
                    // White tablecloth layer
                    Positioned(
                      top: 6,
                      left: 10,
                      right: 10,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                            width: 1.5,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                        ),
                        child: CustomPaint(
                          painter: _LacePatternPainter(),
                        ),
                      ),
                    ),
                    // Gold fringe at bottom
                    Positioned(
                      bottom: 0,
                      left: 10,
                      right: 10,
                      child: SizedBox(
                        height: 14,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(
                            24,
                            (i) => Container(
                              width: 6,
                              height: 14,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700)
                                    .withValues(alpha: 0.75),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(3),
                                  bottomRight: Radius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Red oval serving plate (always visible, center) ──
            Positioned(
              bottom: h * 0.25,
              child: AnimatedBuilder(
                animation: _tablePattern,
                builder: (_, child) => Container(
                  width: w * 0.55,
                  height: h * 0.10,
                  decoration: BoxDecoration(
                    gradient: const RadialGradient(
                      colors: [Color(0xFFD32F2F), Color(0xFF7F0000)],
                    ),
                    borderRadius: BorderRadius.all(
                      Radius.elliptical(w * 0.275, h * 0.05),
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFD700)
                          .withValues(alpha: _tablePattern.value),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD32F2F).withValues(alpha: 0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: child,
                ),
                child: !_isCompleted && _droppedItems.isEmpty
                    ? const Center(
                        child: Text(
                          'කෑම මේසයට\nඇදලා දාන්න',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : null,
              ),
            ),

            // ── Drop target hint: dashed circles for empty slots ──
            if (!hasDates && !_isCompleted)
              Positioned(
                bottom: h * 0.27,
                left: w * 0.08,
                child: _buildDropHintCircle(w * 0.20, h * 0.10),
              ),
            if (!hasWater && !_isCompleted)
              Positioned(
                bottom: h * 0.33,
                right: w * 0.08,
                child: _buildDropHintCircle(w * 0.14, h * 0.08),
              ),
            if (!hasSweets && !_isCompleted)
              Positioned(
                bottom: h * 0.38,
                left: w * 0.35,
                child: _buildDropHintCircle(w * 0.28, h * 0.09),
              ),

            // ── Food Items placed on table ──

            // Dates bowl – left side
            if (hasDates)
              Positioned(
                bottom: h * 0.26,
                left: w * 0.06,
                child: _buildPremiumDatesItem(w, h),
              ),

            // Water jug – right side
            if (hasWater)
              Positioned(
                bottom: h * 0.28,
                right: w * 0.06,
                child: _buildPremiumWaterJug(w, h),
              ),

            // Sweets – top-center of table
            if (hasSweets)
              Positioned(
                bottom: h * 0.36,
                left: w * 0.25,
                child: _buildPremiumSweets(w, h),
              ),

            // ── Completion: Stars & Glow ──
            if (_isCompleted) ...[
              // Star burst at top
              Positioned(
                top: h * 0.04,
                left: w * 0.10,
                child: _buildPulsingEmoji('⭐', 36, _glowAnim),
              ),
              Positioned(
                top: h * 0.02,
                right: w * 0.14,
                child: _buildPulsingEmoji('✨', 32, _glowAnim),
              ),
              Positioned(
                top: h * 0.08,
                left: w * 0.42,
                child: _buildPulsingEmoji('🌟', 40, _glowAnim),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPulsingEmoji(
      String emoji, double size, Animation<double> anim) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, child) =>
          Transform.scale(scale: anim.value, child: child),
      child: Text(emoji, style: TextStyle(fontSize: size)),
    );
  }

  Widget _buildDropHintCircle(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h / 2)),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.35),
          width: 2,
          // Dashed look is achieved via low opacity
        ),
        color: const Color(0xFFFFD700).withValues(alpha: 0.06),
      ),
    );
  }

  Widget _buildPremiumDatesItem(double w, double h) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, child) => Transform.scale(
        scale: 0.92 + 0.08 * (_glowAnim.value - 0.85) / 0.30,
        child: child,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Brown oval plate
          Container(
            width: w * 0.26,
            height: h * 0.10,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Color(0xFFB5541A), Color(0xFF6D2A0A)],
              ),
              borderRadius: BorderRadius.all(
                Radius.elliptical(w * 0.13, h * 0.05),
              ),
              border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.8),
                  width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB5541A).withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Dates graphic
          CuteDatesPlateGraphic(size: w * 0.18),
        ],
      ),
    );
  }

  Widget _buildPremiumWaterJug(double w, double h) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, child) => Transform.scale(
        scale: 0.95 + 0.05 * (_glowAnim.value - 0.85) / 0.30,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF42A5F5)
                    .withValues(alpha: 0.6 * _glowAnim.value),
                blurRadius: 16,
                spreadRadius: 4,
              ),
            ],
          ),
          child: child,
        ),
      ),
      child: CustomPaint(
        size: Size(w * 0.18, h * 0.22),
        painter: _WaterJugPainter(),
      ),
    );
  }

  Widget _buildPremiumSweets(double w, double h) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, child) => Transform.scale(
        scale: 0.95 + 0.05 * (_glowAnim.value - 0.85) / 0.30,
        child: child,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSweetBowl(w * 0.10, h * 0.09, const Color(0xFFD32F2F),
              const Color(0xFFFFD700), '🍮'),
          SizedBox(width: w * 0.02),
          _buildSweetBowl(w * 0.10, h * 0.09, const Color(0xFFAD1457),
              const Color(0xFFFF80AB), '🧁'),
          SizedBox(width: w * 0.02),
          _buildSweetBowl(w * 0.10, h * 0.09, const Color(0xFF6A1B9A),
              const Color(0xFFCE93D8), '🍯'),
        ],
      ),
    );
  }

  Widget _buildSweetBowl(
      double w, double h, Color plateColor, Color glowColor, String emoji) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: TextStyle(fontSize: w * 1.2)),
        Container(
          width: w,
          height: h * 0.3,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [plateColor, plateColor.withValues(alpha: 0.6)],
            ),
            borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h * 0.15)),
            border: Border.all(
                color: glowColor.withValues(alpha: 0.8), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

}

// ──────────────────────────────────────────────────────────
//  Starry Night Custom Painter
// ──────────────────────────────────────────────────────────
class _StarParticle {
  double x, y, size, speed, twinkle;
  _StarParticle(math.Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble() * 0.55,
        size = 1.0 + rng.nextDouble() * 2.5,
        speed = 0.5 + rng.nextDouble() * 1.5,
        twinkle = rng.nextDouble() * math.pi * 2;
}

class _StarryNightPainter extends CustomPainter {
  final List<_StarParticle> stars;
  final double t;
  final Size screenSize;

  _StarryNightPainter(
      {required this.stars, required this.t, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var star in stars) {
      final twinkle = (math.sin(t * math.pi * 2 * star.speed + star.twinkle) + 1) / 2;
      paint.color =
          Colors.white.withValues(alpha: 0.3 + 0.7 * twinkle);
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


// ──────────────────────────────────────────────────────────
//  Lace pattern painter for tablecloth
// ──────────────────────────────────────────────────────────
class _LacePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw simple dashed border lace
    const dashWidth = 8.0;
    const dashSpace = 6.0;
    const margin = 8.0;

    // Top border
    double x = margin;
    while (x < size.width - margin) {
      canvas.drawLine(Offset(x, margin), Offset(x + dashWidth, margin), paint);
      x += dashWidth + dashSpace;
    }
    // Bottom border
    x = margin;
    while (x < size.width - margin) {
      canvas.drawLine(Offset(x, size.height - margin),
          Offset(x + dashWidth, size.height - margin), paint);
      x += dashWidth + dashSpace;
    }
    // Small floral dots along top
    final dotPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    for (double dx = margin + 12; dx < size.width - margin; dx += 32) {
      canvas.drawCircle(Offset(dx, margin + 8), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ──────────────────────────────────────────────────────────
//  Water Jug CustomPainter
// ──────────────────────────────────────────────────────────
class _WaterJugPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Jug body
    final bodyPaint = Paint()
      ..color = const Color(0xFF1565C0).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final bodyPath = Path()
      ..moveTo(w * 0.20, h * 0.15)
      ..lineTo(w * 0.10, h * 0.85)
      ..quadraticBezierTo(w * 0.10, h * 0.95, w * 0.25, h * 0.97)
      ..lineTo(w * 0.75, h * 0.97)
      ..quadraticBezierTo(w * 0.90, h * 0.95, w * 0.90, h * 0.85)
      ..lineTo(w * 0.80, h * 0.15)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Water level inside jug
    final waterPaint = Paint()
      ..color = const Color(0xFF42A5F5).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    final waterPath = Path()
      ..moveTo(w * 0.22, h * 0.45)
      ..lineTo(w * 0.13, h * 0.85)
      ..quadraticBezierTo(w * 0.13, h * 0.92, w * 0.27, h * 0.94)
      ..lineTo(w * 0.73, h * 0.94)
      ..quadraticBezierTo(w * 0.87, h * 0.92, w * 0.87, h * 0.85)
      ..lineTo(w * 0.78, h * 0.45)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // Jug neck
    final neckPaint = Paint()
      ..color = const Color(0xFF0D47A1).withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.05, w * 0.44, h * 0.12),
            const Radius.circular(6)),
        neckPaint);

    // Jug spout
    final spoutPath = Path()
      ..moveTo(w * 0.72, h * 0.08)
      ..quadraticBezierTo(w * 1.0, h * 0.05, w * 1.05, h * 0.18)
      ..lineTo(w * 0.85, h * 0.20)
      ..quadraticBezierTo(w * 0.88, h * 0.12, w * 0.72, h * 0.16)
      ..close();
    canvas.drawPath(spoutPath, neckPaint);

    // Handle
    final handlePaint = Paint()
      ..color = const Color(0xFF1565C0).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(w * 0.08, h * 0.55), width: w * 0.28, height: h * 0.35),
        -math.pi / 2,
        math.pi,
        false,
        handlePaint);

    // Gold border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(bodyPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 🌴 Cute Custom Dates Plate Graphic Widget
class CuteDatesPlateGraphic extends StatelessWidget {
  final double size;

  const CuteDatesPlateGraphic({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9F9), // Clean white plate
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD5D8DC), width: size * 0.05),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.75,
          height: size * 0.75,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Date 1
              Positioned(
                top: size * 0.22,
                left: size * 0.12,
                child: _buildDateFruit(size * 0.38, size * 0.22),
              ),
              // Date 2
              Positioned(
                top: size * 0.12,
                right: size * 0.12,
                child: Transform.rotate(
                  angle: 0.5,
                  child: _buildDateFruit(size * 0.38, size * 0.22),
                ),
              ),
              // Date 3
              Positioned(
                bottom: size * 0.12,
                left: size * 0.22,
                child: Transform.rotate(
                  angle: -0.4,
                  child: _buildDateFruit(size * 0.38, size * 0.22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateFruit(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: const Color(0xFF4E2C17), // Deep dark brown date color
        borderRadius: BorderRadius.circular(h * 0.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 1,
            offset: Offset(0, 0.8),
          ),
        ],
      ),
    );
  }
}
