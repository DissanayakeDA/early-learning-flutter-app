import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'dart:math';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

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

class DeepawaliMemoryGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliMemoryGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliMemoryGame> createState() => _DeepawaliMemoryGameState();
}

class _DeepawaliMemoryGameState extends State<DeepawaliMemoryGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🪔', '🌺', '✨', '🥮'];

  @override
  void initState() {
    super.initState();
    _initCards();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.48, -0.18),
        end: const Alignment(0.48, 0.38),
        targets: const [
          Alignment(-0.48, -0.18),
          Alignment(0.0, 0.10),
          Alignment(0.48, 0.38),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_memory_prompt.mp3');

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
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_cards.every((c) => c.isMatched)) {
      return 'හරිම විශිෂ්ටයි! ඔයා මතක ක්‍රීඩාව සාර්ථකව අවසන් කළා.';
    }
    return 'එක වගේ කාඩ් දෙක හොයමු.';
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
        setState(() {
          _cards[firstIndex].isMatched = true;
          _cards[index].isMatched = true;
        });

        if (_cards.every((c) => c.isMatched)) {
          ThemeSounds.play('audio/themes/deepawali_memory_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        } else {
          ThemeSounds.playCorrectVoice();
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
        themeColor: const Color(0xFFE85D04),
      ),
      body: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_memory_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_memory_prompt.mp3');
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

              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: _cards.length,
                      itemBuilder: (context, index) {
                        final card = _cards[index];
                        return GestureDetector(
                          onTap: () => _onCardTap(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOutBack,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(card.isFlipped ? pi : 0),
                            transformAlignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: card.isMatched
                                  ? Colors.white.withValues(alpha: 0.15)
                                  : (card.isFlipped
                                      ? Colors.white
                                      : const Color(0xFFFFB703)),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: card.isMatched
                                    ? Colors.white38
                                    : Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: card.isMatched
                                  ? []
                                  : [
                                      BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.15),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3))
                                    ],
                            ),
                            child: Center(
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..rotateY(card.isFlipped ? pi : 0),
                                child: card.isFlipped || card.isMatched
                                    ? Text(card.emoji,
                                        style: const TextStyle(fontSize: 40, fontFamily: 'Roboto'))
                                    : const Text(
                                        '🌸',
                                        style: TextStyle(
                                          fontSize: 34,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (isCompleted)
                AutoNavigateOverlay(
                  activity: widget.activity,
                  module: widget.module,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
