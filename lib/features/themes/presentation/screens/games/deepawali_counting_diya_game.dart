import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.45, -0.08),
        end: const Alignment(0.45, 0.28),
        targets: const [
          Alignment(-0.45, -0.08),
          Alignment(0.0, 0.08),
          Alignment(0.45, 0.28),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_counting_diya_prompt.mp3');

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
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_count == _targetCount) {
      return 'හරිම දක්ෂයි! ඔයා පහන් පහ ම ගණන් කළා.';
    }
    return 'පහන් එකින් එක ගණන් කරමු.';
  }

  void _onItemTapped(int index) {
    if (!_isTappedList[index]) {
      setState(() {
        _isTappedList[index] = true;
        _count++;
      });

      if (_count == _targetCount) {
        widget.activity.isCompleted = true;
        _successCtrl.forward();
        Future.delayed(const Duration(milliseconds: 800), () {
          ThemeSounds.play('audio/themes/deepawali_counting_diya_completed.mp3');
        });
      } else {
        ThemeSounds.playCorrectDing();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (_count == _targetCount) {
                    ThemeSounds.play('audio/themes/deepawali_counting_diya_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_counting_diya_prompt.mp3');
                  }
                },
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : Colors.white.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isTapped
                                      ? const Color(0xFFFFB703)
                                      : Colors.white24,
                                  width: 2.0,
                                ),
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
                              padding: const EdgeInsets.all(12),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // The item emoji
                                  const Text('🪔',
                                      style: TextStyle(fontSize: 80, fontFamily: 'Roboto')),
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

                    if (_count == _targetCount)
                      AutoNavigateOverlay(
                        activity: widget.activity,
                        module: widget.module,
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
