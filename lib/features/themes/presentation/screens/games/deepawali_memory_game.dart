import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import 'dart:math';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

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
    TtsHelper.stop();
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
              Color(0xFF3A0CA3), // Deep Purple
              Color(0xFF4CC9F0), // Light Blue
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
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_memory_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_memory_prompt.mp3');
                          }
                        },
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

              Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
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
                                    ? Colors.transparent
                                    : (card.isFlipped
                                        ? Colors.white
                                        : const Color(0xFFFFB703)),
                                borderRadius: BorderRadius.circular(16),
                                border: card.isMatched
                                    ? Border.all(
                                        color: Colors.white54, width: 2)
                                    : Border.all(color: Colors.white, width: 3),
                                boxShadow: card.isMatched
                                    ? []
                                    : const [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(0, 4))
                                      ],
                              ),
                              child: Center(
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(card.isFlipped ? pi : 0),
                                  child: card.isFlipped || card.isMatched
                                      ? Text(card.emoji,
                                          style: const TextStyle(fontSize: 50))
                                      : const Icon(Icons.question_mark,
                                          size: 40, color: Colors.white),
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
