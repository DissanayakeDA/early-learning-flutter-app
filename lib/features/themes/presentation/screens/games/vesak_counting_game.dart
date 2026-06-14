import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'dart:math';

class VesakCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakCountingGame> createState() => _VesakCountingGameState();
}

class _VesakCountingGameState extends State<VesakCountingGame>
    with TickerProviderStateMixin {
  final int targetCount = 5;
  Set<int> _countedLanterns = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _sparkleCtrl;

  // To store random positions for lanterns
  List<Offset> _lanternPositions = [];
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
    final random = Random(
        42); // Fixed seed for consistent layout during debug, can be randomized later

    // Distribute 6-8 lanterns around the screen
    for (int i = 0; i < 7; i++) {
      double x = 0.1 + random.nextDouble() * 0.7;
      double y = 0.1 + random.nextDouble() * 0.7;
      _lanternPositions.add(Offset(x, y));
    }
  }

  String get _speechText {
    if (_countedLanterns.length == targetCount) {
      return 'සුපිරි! වෙසක් කූඩු ගණන් කළා.';
    }
    return 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.';
  }

  void _tapLantern(int index) {
    if (_countedLanterns.contains(index)) return;
    if (_countedLanterns.length >= targetCount) return;

    setState(() {
      _countedLanterns.add(index);
    });

    if (_countedLanterns.length == targetCount) {
      TtsHelper.speak('හරිම හොඳයි! ඔයා හොඳට ගණන් කළා.');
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
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1D3557), // Deep Vesak Blue
              Color(0xFF3A2A72), // Night Purple
              Color(0xFFFFD166), // Lantern Gold horizon
            ],
            stops: [0.0, 0.6, 1.0],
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
                    color: const Color(0xFFFFF8E7),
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
                            color: Color(0xFF2B2D42),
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
                        // Background elements (stars, etc)
                        AnimatedBuilder(
                          animation: _sparkleCtrl,
                          builder: (context, _) {
                            return SizedBox.expand(
                              child: Stack(
                                children: [
                                  Positioned.fill(child: const SizedBox()),
                                  ...List.generate(10, (index) {
                                    final rand = Random(index);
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
                                        child: const Text('✨',
                                            style: TextStyle(fontSize: 12)),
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
                            top: pos.dy * (size.height * 0.5),
                            child: GestureDetector(
                              onTap: () => _tapLantern(index),
                              child: AnimatedScale(
                                scale: isCounted ? 1.1 : 1.0,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.elasticOut,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    if (isCounted)
                                      Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFD166)
                                                  .withValues(alpha: 0.8),
                                              blurRadius: 20,
                                              spreadRadius: 5,
                                            )
                                          ],
                                        ),
                                      ),
                                    const Text('🏮',
                                        style: TextStyle(fontSize: 50)),
                                    if (isCounted)
                                      Positioned(
                                        top: -20,
                                        left: 0,
                                        right: 0,
                                        child: TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 0.0, end: 1.0),
                                          duration:
                                              const Duration(milliseconds: 500),
                                          curve: Curves.easeOutBack,
                                          builder: (context, value, child) {
                                            return Transform.translate(
                                              offset: Offset(0, -20 * value),
                                              child: Opacity(
                                                opacity: value,
                                                child: child,
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFF77F00),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              '${_countedLanterns.toList().indexOf(index) + 1}',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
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
                      ],
                    ),
                  ),
                ),
              ),

              // --- Bottom Controls ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: isCompleted
                    ? ScaleTransition(
                        scale: _successAnim,
                        child: SizedBox(
                          width: double.infinity,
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
                            label: const Text('ඊළඟට',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD166),
                              foregroundColor: const Color(0xFF1D3557),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              elevation: 8,
                            ),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => TtsHelper.speak(_speechText),
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('නැවත අහන්න',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.9),
                              foregroundColor: const Color(0xFF1D3557),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
