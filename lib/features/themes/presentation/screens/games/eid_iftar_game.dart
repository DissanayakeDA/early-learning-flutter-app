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
  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  final List<Map<String, dynamic>> _iftarFoods = [
    {
      'id': 'dates',
      'emoji': '🌴',
      'label': 'රටඉඳි',
      'color': const Color(0xFFB5541A),
      'glowColor': const Color(0xFFFF8C42),
    },
    {
      'id': 'water',
      'emoji': '💧',
      'label': 'වතුර වීදුරුව',
      'color': const Color(0xFF1565C0),
      'glowColor': const Color(0xFF42A5F5),
    },
    {
      'id': 'fruits',
      'emoji': '🍉',
      'label': 'පළතුරු පිඟාන',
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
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
    ThemeSounds.play('audio/themes/eid_iftar_prompt.mp3');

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
      return '🎉 වාව්! නියමයි! ඉෆ්තාර් මේසය සූදානම් කරලා ඉවරයි! දැන් පවුලේ සැමට එකතු වෙලා උපවාසය අවසන් කරන්න පුළුවන්. 🍉💧🌴🏡';
    }
    if (_showError) return _errorMsg;
    final remaining = 3 - _droppedItems.length;
    if (remaining == 3) {
      return '🍽️ උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පලතුරු එකතු කරමු!';
    }
    return '✨ නියමයි! තව කෑම වර්ග $remaining ක් මේසය මත තියන්න!';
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
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) _buildSpeechBubble(),

                // Draggable Tray Panel
                _buildDraggableTray(size),
              ],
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
                              fontSize: 16, fontWeight: FontWeight.bold),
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
                          itemColor.withValues(alpha: 0.25),
                          itemColor.withValues(alpha: 0.12),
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
                        Text(item['emoji'] as String,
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
    final hasFruits = _droppedItems.contains('fruits');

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

            // ── Table cloth / large oval table ──
            Positioned(
              bottom: h * 0.06,
              child: AnimatedBuilder(
                animation: _tablePattern,
                builder: (_, child) => Container(
                  width: w * 0.82,
                  height: h * 0.52,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.85,
                      colors: [
                        const Color(0xFF6D2400), // warm mahogany center
                        const Color(0xFF4A1700), // deep brown edge
                      ],
                    ),
                    borderRadius: BorderRadius.all(
                      Radius.elliptical(w * 0.41, h * 0.26),
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withValues(alpha: _tablePattern.value),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B4513).withValues(alpha: 0.6),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.15 * _tablePattern.value),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: child,
                ),
                child: CustomPaint(
                  painter: _IslamicPatternPainter(),
                ),
              ),
            ),

            // ── Center Plate ──
            Positioned(
              bottom: h * 0.2,
              child: AnimatedBuilder(
                animation: _tablePattern,
                builder: (_, child) => Container(
                  width: w * 0.44,
                  height: h * 0.26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFF8F0), Color(0xFFFFECB3)],
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withValues(alpha: _tablePattern.value),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                        blurRadius: 16,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: child,
                ),
                child: !_isCompleted && _droppedItems.isEmpty
                    ? const Text(
                        'කෑම මේසයට\nඇදලා දාන්න',
                        style: TextStyle(
                          color: Color(0xFFB5541A),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      )
                    : null,
              ),
            ),

            // ── Food Items placed on table ──
            if (hasDates)
              Positioned(
                bottom: h * 0.26,
                left: w * 0.30,
                child: _buildPlacedItem('🌴', 50,
                    const Color(0xFFFF8C42), _glowAnim),
              ),
            if (hasWater)
              Positioned(
                bottom: h * 0.32,
                left: w * 0.48,
                child: _buildPlacedItem('💧', 50,
                    const Color(0xFF42A5F5), _glowAnim),
              ),
            if (hasFruits)
              Positioned(
                bottom: h * 0.20,
                left: w * 0.46,
                child: _buildPlacedItem('🍉', 56,
                    const Color(0xFFEF5350), _glowAnim),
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

  Widget _buildPlacedItem(
      String emoji, double size, Color glowColor, Animation<double> anim) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, child) => Transform.scale(
        scale: 0.9 + 0.1 * anim.value,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: glowColor.withValues(alpha: 0.6 * anim.value),
                blurRadius: 16,
                spreadRadius: 4,
              ),
            ],
          ),
          child: child,
        ),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size)),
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
//  Islamic Geometric Pattern Painter (on table)
// ──────────────────────────────────────────────────────────
class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) * 0.85;

    // Draw concentric decorative circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(Offset(cx, cy), r * i / 3, paint);
    }

    // Draw 8-pointed star pattern
    final starPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int j = 0; j < 8; j++) {
      final angle = j * math.pi / 4;
      final x = cx + r * 0.8 * math.cos(angle);
      final y = cy + r * 0.8 * math.sin(angle);
      canvas.drawLine(Offset(cx, cy), Offset(x, y), starPaint);
    }

    // Small dots at cardinal points
    final dotPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    for (int k = 0; k < 8; k++) {
      final angle = k * math.pi / 4;
      final x = cx + r * 0.55 * math.cos(angle);
      final y = cy + r * 0.55 * math.sin(angle);
      canvas.drawCircle(Offset(x, y), 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
