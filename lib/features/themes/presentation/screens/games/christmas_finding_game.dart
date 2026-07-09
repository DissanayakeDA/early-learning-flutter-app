import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

class HiddenItem {
  final String emoji;
  final String name;
  final Offset position; // 0.0 to 1.0 for x and y
  bool isFound;

  HiddenItem({
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class ChristmasFindingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasFindingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasFindingGame> createState() => _ChristmasFindingGameState();
}

class _ChristmasFindingGameState extends State<ChristmasFindingGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<HiddenItem> _items = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.50, -0.22),
        end: const Alignment(0.55, 0.42),
        targets: const [
          Alignment(-0.50, -0.22),
          Alignment(0.35, -0.02),
          Alignment(-0.15, 0.35),
          Alignment(0.55, 0.42),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_finding_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Hardcode some decent scattered positions so they don't overlap too much
    _items = [
      HiddenItem(emoji: '🎁', name: 'තෑග්ග', position: const Offset(0.2, 0.45)),
      HiddenItem(emoji: '⭐', name: 'තරුව', position: const Offset(0.78, 0.22)),
      HiddenItem(emoji: '🔔', name: 'සීනුව', position: const Offset(0.35, 0.72)),
      HiddenItem(emoji: '🧦', name: 'මේස්', position: const Offset(0.72, 0.62)),
    ];
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      return 'සුපිරි! ඔයා හැම දෙයක්ම හොයාගත්තා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      ThemeSounds.play('audio/themes/christmas_finding_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.playCorrectVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_finding_prompt.mp3'),
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _items.map((item) {
                      return AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: item.isFound ? 1.0 : 0.25,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: item.isFound ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.isFound ? const Color(0xFFFFD166) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(item.emoji, style: const TextStyle(fontSize: 38)),
                        ),
                      );
                    }).toList(),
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
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 2),
                            ),
                          ),
                        ),

                        // Draw decorative background elements (furniture / room items)
                        Positioned(
                          left: -10,
                          bottom: 20,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🛋️', style: TextStyle(fontSize: 120)),
                          ),
                        ),
                        Positioned(
                          right: -10,
                          bottom: 80,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🎄', style: TextStyle(fontSize: 150)),
                          ),
                        ),
                        Positioned(
                          left: 50,
                          top: 20,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🖼️', style: TextStyle(fontSize: 80)),
                          ),
                        ),

                        // Hidden Items
                        ..._items.map((item) {
                          return Positioned(
                            left: item.position.dx * (size.width - 100), // padding
                            top: item.position.dy * (size.height * 0.5), // safe bounds
                            child: GestureDetector(
                              onTap: () => _onItemTap(item),
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 400),
                                opacity: item.isFound ? 1.0 : 0.65, // slightly blended when hidden
                                child: AnimatedScale(
                                  scale: item.isFound ? 1.3 : 1.0,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.elasticOut,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: item.isFound
                                        ? BoxDecoration(
                                            color: const Color(0xFFFFFDF9).withValues(alpha: 0.95),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: const Color(0xFFFFD166),
                                                width: 3.5),
                                            boxShadow: [
                                              BoxShadow(
                                                  color: const Color(0xFFFFD166).withValues(alpha: 0.6),
                                                  blurRadius: 16,
                                                  spreadRadius: 2)
                                            ],
                                          )
                                        : null,
                                    child: Text(item.emoji, style: const TextStyle(fontSize: 48)),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay
                        if (isCompleted)
                          AutoNavigateOverlay(
                            activity: widget.activity,
                            module: widget.module,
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
