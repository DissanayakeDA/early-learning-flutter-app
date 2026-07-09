import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

class MemoryCard {
  final String emoji;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class ChristmasMemoryGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasMemoryGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasMemoryGame> createState() => _ChristmasMemoryGameState();
}

class _ChristmasMemoryGameState extends State<ChristmasMemoryGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🎄', '⭐', '🎁', '🍬'];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    _initCards();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
        start: const Alignment(-0.48, -0.18),
        end: const Alignment(0.48, 0.38),
        targets: const [
          Alignment(-0.48, -0.18),
          Alignment(0.0, 0.10),
          Alignment(0.48, 0.38),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_memory_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  void _initCards() {
    final List<String> deck = [..._emojis, ..._emojis];
    deck.shuffle();
    _cards = deck.map((e) => MemoryCard(emoji: e)).toList();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_cards.every((c) => c.isMatched)) {
      return 'හරිම දක්ෂයි! ඔයා ඔක්කොම කාඩ් ගැළපුවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onCardTap(int index) async {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched) {
      return;
    }

    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _isProcessing = true;
      final firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].emoji == _cards[index].emoji) {
        // Match!
        ThemeSounds.playCorrectVoice();
        setState(() {
          _cards[firstIndex].isMatched = true;
          _cards[index].isMatched = true;
        });

        if (_cards.every((c) => c.isMatched)) {
          ThemeSounds.play('audio/themes/christmas_memory_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        }

        _firstSelectedIndex = null;
        _isProcessing = false;
      } else {
        // No match
        ThemeSounds.playWrongVoice();
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          setState(() {
            _cards[firstIndex].isFlipped = false;
            _cards[index].isFlipped = false;
            _firstSelectedIndex = null;
            _isProcessing = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _cards.every((c) => c.isMatched);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_memory_prompt.mp3'),
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4, // 4 columns looks much better for 8 cards landscape
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                      ),
                      itemCount: _cards.length,
                      itemBuilder: (context, index) {
                        final card = _cards[index];
                        final showFront = card.isFlipped || card.isMatched;

                        Color borderAccent = const Color(0xFFE53935); // Berry Red back border
                        Color cardBackTheme = const Color(0xFF2F9E44); // Forest Green back color
                        if (showFront) {
                          borderAccent = card.isMatched ? const Color(0xFF2F9E44) : const Color(0xFF4361EE); // green if matched, blue if flipped
                        }

                        return Pressable3DCard(
                          onTap: () => _onCardTap(index),
                          borderAccent: borderAccent,
                          borderRadius: 20,
                          backgroundColor: showFront ? Colors.white : cardBackTheme,
                          child: Center(
                            child: showFront
                                ? Text(card.emoji, style: const TextStyle(fontSize: 46))
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('🎄', style: TextStyle(fontSize: 32)),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (isCompleted)
                ScaleTransition(
                  scale: _successAnim,
                  child: AutoNavigateOverlay(
                    activity: widget.activity,
                    module: widget.module,
                  ),
                ),
            ],
          ),
        ),
      )),
    );
  }
}

class Pressable3DCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;
  final double scale;

  const Pressable3DCard({
    super.key,
    required this.child,
    required this.onTap,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeOptionCard(
        accentColor: borderAccent,
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Center(child: child),
      ),
    );
  }
}


