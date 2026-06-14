import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';

class ChristmasCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasCountingGame> createState() => _ChristmasCountingGameState();
}

class _ChristmasCountingGameState extends State<ChristmasCountingGame>
    with TickerProviderStateMixin {
  final int targetCount = 6;
  Set<int> _countedGifts = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;
  late AnimationController _snowCtrl;

  // To store random positions for gifts
  List<Offset> _giftPositions = [];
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

    _snowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    _snowCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;
    final random = Random(123);

    // Distribute gifts around the screen
    for (int i = 0; i < targetCount; i++) {
      double x = 0.1 + random.nextDouble() * 0.7;
      double y = 0.2 + random.nextDouble() * 0.6;
      _giftPositions.add(Offset(x, y));
    }
  }

  String get _speechText {
    if (_countedGifts.length == targetCount) {
      return 'සුපිරි! තෑගි ඔක්කොම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _tapGift(int index) {
    if (_countedGifts.contains(index)) return;
    if (_countedGifts.length >= targetCount) return;

    setState(() {
      _countedGifts.add(index);
    });

    if (_countedGifts.length == targetCount) {
      TtsHelper.speak('හරිම හොඳයි! ඔයා හොඳට ගණන් කළා.');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      TtsHelper.speak('${_countedGifts.length}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedGifts.length == targetCount;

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
              Color(0xFF1D3557), // Night Blue
              Color(0xFF2A9D8F), // Pine Green transition
              Color(0xFFBDE0FE), // Snow Blue horizon
            ],
            stops: [0.0, 0.5, 1.0],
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
                        bool filled = index < _countedGifts.length;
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
                        '🎁 ${_countedGifts.length} / $targetCount',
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
                            color: Color(0xFF7A1F2B),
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
                        // Background snow
                        AnimatedBuilder(
                          animation: _snowCtrl,
                          builder: (context, _) {
                            return SizedBox.expand(
                              child: Stack(
                                children: [
                                  Positioned.fill(child: const SizedBox()),
                                  ...List.generate(20, (index) {
                                    final rand = Random(index);
                                    final fall =
                                        (_snowCtrl.value + rand.nextDouble()) %
                                            1.0;
                                    return Positioned(
                                      left: rand.nextDouble() * size.width,
                                      top: fall * size.height * 0.6,
                                      child: Opacity(
                                        opacity: 0.8,
                                        child: const Text('❄️',
                                            style: TextStyle(fontSize: 14)),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        ),

                        // Gifts
                        ...List.generate(_giftPositions.length, (index) {
                          final pos = _giftPositions[index];
                          final isCounted = _countedGifts.contains(index);

                          return Positioned(
                            left: pos.dx * (size.width - 100),
                            top: pos.dy * (size.height * 0.5),
                            child: GestureDetector(
                              onTap: () => _tapGift(index),
                              child: AnimatedScale(
                                scale: isCounted ? 1.2 : 1.0,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.elasticOut,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Opacity(
                                      opacity: isCounted ? 0.5 : 1.0,
                                      child: const Text('🎁',
                                          style: TextStyle(fontSize: 60)),
                                    ),
                                    if (isCounted)
                                      Positioned(
                                        top: -10,
                                        right: -10,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFD166),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2),
                                          ),
                                          child: Text(
                                            '${_countedGifts.toList().indexOf(index) + 1}',
                                            style: const TextStyle(
                                              color: Color(0xFFE63946),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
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

                        // Success Overlay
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
                                      const Text('🎄',
                                          style: TextStyle(fontSize: 80)),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'නියමයි!',
                                        style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFE63946)),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AvuruduCompletionScreen(
                                              completedActivity:
                                                  widget.activity,
                                              module: widget.module,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(Icons.star,
                                            color: Colors.white),
                                        label: const Text('ඉදිරියට',
                                            style: TextStyle(fontSize: 20)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF2A9D8F),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 30, vertical: 15),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                        ),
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
