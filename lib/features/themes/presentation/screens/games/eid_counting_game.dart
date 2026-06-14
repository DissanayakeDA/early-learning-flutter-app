import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';

class EidCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidCountingGame> createState() => _EidCountingGameState();
}

class _EidCountingGameState extends State<EidCountingGame>
    with TickerProviderStateMixin {
  final int targetCount = 5;
  final Set<int> _countedLanterns = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _sparkleCtrl;

  final List<Offset> _lanternPositions = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(_speechText);

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    final random = Random(15); // Fixed seed for layout stability

    for (int i = 0; i < 7; i++) {
      double x = 0.1 + random.nextDouble() * 0.7;
      double y = 0.15 + random.nextDouble() * 0.65;
      _lanternPositions.add(Offset(x, y));
    }
  }

  String get _speechText {
    if (_countedLanterns.length == targetCount) {
      return 'සුපිරි! ඔයා ලන්තෑරුම් ඔක්කොම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _tapLantern(int index) {
    if (_countedLanterns.contains(index)) return;
    if (_countedLanterns.length >= targetCount) return;

    setState(() {
      _countedLanterns.add(index);
    });

    if (_countedLanterns.length == targetCount) {
      TtsHelper.speak('හරිම විශිෂ්ටයි! ඔයා සාර්ථකව ගණන් කර අවසන් කළා.');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      TtsHelper.speak('${_countedLanterns.length}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedLanterns.length == targetCount;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F2027), // Deep Night Blue
              Color(0xFF203A43), // Dark Teal
              Color(0xFF2C5364), // Teal Blue
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Top Progress Bar ---
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(targetCount, (index) {
                        bool filled = index < _countedLanterns.length;
                        return Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color:
                              filled ? const Color(0xFFFFD166) : Colors.white54,
                          size: 32,
                        );
                      }),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '🏮 ${_countedLanterns.length} / $targetCount',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => TtsHelper.speak(_speechText),
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F3A60),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Game Area ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox.expand(
                    child: Stack(
                      children: [
                        Positioned.fill(child: const SizedBox()),
                        // Sparkle Twinkle Stars
                        AnimatedBuilder(
                          animation: _sparkleCtrl,
                          builder: (context, _) {
                            return SizedBox.expand(
                              child: Stack(
                                children: [
                                  Positioned.fill(child: const SizedBox()),
                                  ...List.generate(12, (index) {
                                    final rand = Random(index * 2);
                                    final twinkle = sin(
                                        _sparkleCtrl.value * 2 * pi +
                                            rand.nextDouble() * 2 * pi);
                                    return Positioned(
                                      left: rand.nextDouble() * size.width,
                                      top:
                                          rand.nextDouble() * size.height * 0.5,
                                      child: Opacity(
                                        opacity:
                                            0.3 + (twinkle * 0.5 + 0.5) * 0.7,
                                        child: const Text('⭐',
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.amberAccent)),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        ),

                        // Lanterns
                        ...List.generate(_lanternPositions.length, (index) {
                          final pos = _lanternPositions[index];
                          final isCounted = _countedLanterns.contains(index);

                          return Positioned(
                            left: pos.dx * (size.width - 100),
                            top: pos.dy * (size.height * 0.45),
                            child: GestureDetector(
                              onTap: () => _tapLantern(index),
                              child: AnimatedScale(
                                scale: isCounted ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.elasticOut,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    if (isCounted)
                                      Container(
                                        width: 75,
                                        height: 75,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFD166)
                                                  .withValues(alpha: 0.8),
                                              blurRadius: 20,
                                              spreadRadius: 6,
                                            )
                                          ],
                                        ),
                                      ),
                                    const Text('🏮',
                                        style: TextStyle(fontSize: 55)),
                                    if (isCounted)
                                      Positioned(
                                        top: -22,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFD4AF37),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${_countedLanterns.toList().indexOf(index) + 1}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay automatically handles routing
                        if (isCompleted)
                          Positioned.fill(
                            child: Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Container(
                                  padding: const EdgeInsets.all(30),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        color: const Color(0xFFFFD166),
                                        width: 5),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 20,
                                          offset: Offset(0, 10))
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🎉',
                                          style: TextStyle(fontSize: 85)),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'නියමයි!',
                                        style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1F3A60)),
                                      ),
                                      const SizedBox(height: 16),
                                      AutoNavigateOverlay(
                                        activity: widget.activity,
                                        module: widget.module,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
