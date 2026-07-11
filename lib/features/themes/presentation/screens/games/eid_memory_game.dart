import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class MemoryCard {
  final String emoji;
  bool isFlipped;
  bool isMatched;
  bool isWrong;

  MemoryCard({
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
    this.isWrong = false,
  });
}

class EidMemoryGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidMemoryGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidMemoryGame> createState() => _EidMemoryGameState();
}

class _EidMemoryGameState extends State<EidMemoryGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<MemoryCard> _cards = [];
  int? _firstSelectedIndex;
  bool _isProcessing = false;

  final List<String> _emojis = ['🌙', '🕌', '⭐', '🎈'];

  @override
  void initState() {
    super.initState();
    _initCards();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      
      final targetEmoji = _cards[0].emoji;
      final firstIndex = 0;
      final secondIndex = _cards.indexWhere((c) => c.emoji == targetEmoji && c != _cards[0]);

      Offset getAlignment(int idx) {
        int r = idx ~/ 3;
        int c = idx % 3;
        double ax = (c - 1.0) * 0.65;
        double ay = (r - 1.0) * 0.38 - 0.05;
        return Offset(ax, ay);
      }

      final p1 = getAlignment(firstIndex);
      final p2 = getAlignment(secondIndex);

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
        action: AvuruduGuideAction.tap,
        start: Alignment(p1.dx, p1.dy),
        end: Alignment(p2.dx, p2.dy),
        targets: [
          Alignment(p1.dx, p1.dy),
          Alignment(p2.dx, p2.dy),
        ],
      );

      final duration = await ThemeSounds.playPrompt('audio/themes/eid_memory_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    Future.delayed(const Duration(milliseconds: 1500), _playTutorial);
  }

  Future<void> _playTutorial() async {
    if (!mounted || _cards.isEmpty) return;
    
    final targetEmoji = _cards[0].emoji;
    final firstIndex = 0;
    final secondIndex = _cards.indexWhere((c) => c.emoji == targetEmoji && c != _cards[0]);
    
    if (secondIndex != -1) {
      if (!mounted) return;
      setState(() => _cards[firstIndex].isFlipped = true);
      ThemeSounds.play('audio/themes/eid_memory_correct.mp3');
      
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      setState(() => _cards[secondIndex].isFlipped = true);
      ThemeSounds.play('audio/themes/eid_memory_correct.mp3');
      
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      setState(() {
        _cards[firstIndex].isMatched = true;
        _cards[secondIndex].isMatched = true;
      });
    }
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
      return 'හරිම දක්ෂයි! ඔයා ඔක්කොම කාඩ් ගැළපුවා.';
    }
    return widget.activity.voicePrompt;
  }

  List<int> _wrongSelections = [];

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
      final firstIndex = _firstSelectedIndex!;

      if (_cards[firstIndex].emoji == _cards[index].emoji) {
        // Match
        setState(() {
          _cards[firstIndex].isMatched = true;
          _cards[index].isMatched = true;
          _cards[firstIndex].isWrong = false;
          _cards[index].isWrong = false;
          
          for (final wIndex in _wrongSelections) {
            _cards[wIndex].isWrong = false;
            _cards[wIndex].isFlipped = false;
          }
          _wrongSelections.clear();
        });

        if (_cards.every((c) => c.isMatched)) {
          ThemeSounds.play('audio/themes/eid_memory_completed.mp3');
          widget.activity.isCompleted = true;
          _successCtrl.forward();
        } else {
          ThemeSounds.play('audio/themes/eid_memory_correct.mp3');
        }

        _firstSelectedIndex = null;
      } else {
        // No match
        setState(() {
          _cards[firstIndex].isWrong = true;
          _cards[index].isWrong = true;
          _wrongSelections.add(index);
        });
        ThemeSounds.play('audio/themes/eid_memory_wrong.mp3');
        // Do not flip back! Stay red.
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
      body: Container(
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
        child: IgnorePointer(
          ignoring: _isNarrating,
          child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),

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
                        ),
                        itemCount: _cards.length,
                        itemBuilder: (context, index) {
                          final card = _cards[index];
                          return GestureDetector(
                            onTap: () => _onCardTap(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              decoration: BoxDecoration(
                                color: card.isWrong
                                    ? Colors.red.shade100
                                    : card.isFlipped || card.isMatched
                                        ? Colors.white
                                        : const Color(0xFF1F3A60),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: card.isMatched
                                      ? const Color(0xFFFFD166)
                                      : card.isWrong
                                          ? Colors.red.shade400
                                          : Colors.white,
                                  width: card.isMatched || card.isWrong ? 4 : 2,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 3))
                                ],
                              ),
                              child: Center(
                                child: card.isFlipped || card.isMatched
                                    ? Text(card.emoji,
                                        style: const TextStyle(fontSize: 50))
                                    : const Icon(Icons.star,
                                        color: Color(0xFFFFD166), size: 40),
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
      ),
    );
  }
}
