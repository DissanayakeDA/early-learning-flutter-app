import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DeepawaliCountingDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliCountingDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliCountingDiyaGame> createState() =>
      _DeepawaliCountingDiyaGameState();
}

class _DeepawaliCountingDiyaGameState extends State<DeepawaliCountingDiyaGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  int _count = 0;
  final int _targetCount = 5;

  // Track tapped status for 5 items
  final List<bool> _isTappedList = List.generate(5, (_) => false);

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
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_count == _targetCount) {
      return 'හරිම දක්ෂයි! ඔයා පහන් $_targetCount ම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemTapped(int index) {
    if (!_isTappedList[index]) {
      setState(() {
        _isTappedList[index] = true;
        _count++;
      });

      TtsHelper.speak('$_count');

      if (_count == _targetCount) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        Future.delayed(const Duration(milliseconds: 800), () {
          TtsHelper.speak('හරිම දක්ෂයි! ඔයා පහන් $_targetCount ම ගණන් කළා.');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Color(0xFF2B2D42), // Deep Night Blue
              Color(0xFFD90429), // Festive Red
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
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

              // --- Main Game Area ---
              Expanded(
                child: Stack(
                  children: [
                    // Counting Items (Diyas)
                    Center(
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        alignment: WrapAlignment.center,
                        children: List.generate(_targetCount, (index) {
                          final isTapped = _isTappedList[index];
                          return GestureDetector(
                            onTap: () => _onItemTapped(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.elasticOut,
                              transform: Matrix4.identity()
                                ..scale(isTapped ? 1.2 : 1.0)
                                ..translate(0.0, isTapped ? -10.0 : 0.0),
                              decoration: BoxDecoration(
                                color: isTapped
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: isTapped
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFFFFB703)
                                              .withValues(alpha: 0.6),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        )
                                      ]
                                    : [],
                              ),
                              padding: const EdgeInsets.all(10),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // The item emoji
                                  const Text('🪔',
                                      style: TextStyle(fontSize: 80)),
                                  // Checkmark overlay if tapped
                                  if (isTapped)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.check,
                                            color: Colors.white, size: 24),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // --- Success Overlay ---
                    if (_count == _targetCount)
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
                                    color: const Color(0xFFFFB703), width: 5),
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
                                      style: TextStyle(fontSize: 80)),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'නියමයි!',
                                    style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFD90429)),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AvuruduCompletionScreen(
                                          completedActivity: widget.activity,
                                          module: widget.module,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.star,
                                        color: Colors.white),
                                    label: const Text('ඉදිරියට',
                                        style: TextStyle(fontSize: 20)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFB703),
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

              // --- Progress Bar ---
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                child: Column(
                  children: [
                    Text(
                      'ගණන: $_count / $_targetCount',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                              color: Colors.black45,
                              blurRadius: 4,
                              offset: Offset(0, 2))
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _count / _targetCount,
                        minHeight: 15,
                        backgroundColor: Colors.white30,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFFB703)),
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
