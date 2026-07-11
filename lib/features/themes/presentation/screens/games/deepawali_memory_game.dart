import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
import '../../../../../core/localization/localized_text.dart';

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
  bool _isNarrating = true;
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index1 = _cards.indexWhere((c) => c.emoji == _emojis[0]);
      final index2 = _cards.lastIndexWhere((c) => c.emoji == _emojis[0]);

      Offset getAlignment(int idx) {
        int r = idx ~/ 4;
        int c = idx % 4;
        double ax = (c - 1.5) * 0.55;
        double ay = (r - 0.5) * 0.40 + 0.2;
        return Offset(ax, ay);
      }

      final p1 = getAlignment(index1);
      final p2 = getAlignment(index2);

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
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_memory_prompt.mp3');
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
      return 'හරිම විශිෂ්ටයි! ඔයා මතක ක්‍රීඩාව සාර්ථකව අවසන් කළා.';
    }
    return 'එක වගේ කාඩ් දෙක හොයමු.';
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, String path, {VoidCallback? onComplete}) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) {
        setState(() => _isNarrating = false);
        if (onComplete != null) onComplete();
      }
    });
  }

  void _onCardTap(int index) async {
    if (_isProcessing || _cards[index].isFlipped || _cards[index].isMatched || _isNarrating) {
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
        _playFeedbackAndLock(true, 'audio/themes/vesak_sorting_correct.mp3', onComplete: () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isMatched = true;
              _cards[index].isMatched = true;
            });
          }

          if (_cards.every((c) => c.isMatched)) {
            widget.activity.isCompleted = true;
            _successCtrl.forward();
            _playFeedbackAndLock(true, 'audio/themes/deepawali_memory_completed.mp3');
          }

          _firstSelectedIndex = null;
          _isProcessing = false;
        });
      } else {
        // No match
        final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
        _playFeedbackAndLock(false, isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3', onComplete: () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isFlipped = false;
              _cards[index].isFlipped = false;
              _firstSelectedIndex = null;
              _isProcessing = false;
            });
          }
        });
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
      body: IgnorePointer(ignoring: _isNarrating, child: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_memory_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_memory_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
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
                    padding: const EdgeInsets.all(20.0),
                    child: _ThreeDContainer(
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      borderColor: const Color(0xFFFFB703),
                      shadowColor: const Color(0xFF7209B7),
                      borderRadius: 28,
                      borderWidth: 5.0,
                      shadowOffset: 5.0,
                      padding: const EdgeInsets.all(16),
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
                          return _ThreeDButton(
                            onTap: () => _onCardTap(index),
                            borderRadius: 18.0,
                            borderWidth: card.isMatched ? 2.0 : 4.0,
                            backgroundColor: card.isMatched
                                ? Colors.white.withValues(alpha: 0.2)
                                : (card.isFlipped
                                    ? Colors.white
                                    : const Color(0xFFFFB703)),
                            borderColor: card.isMatched ? Colors.white38 : Colors.white,
                            shadowColor: card.isMatched ? Colors.transparent : const Color(0xFFE85D04),
                            shadowOffset: card.isMatched ? 0.0 : 4.0,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOutBack,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(card.isFlipped ? pi : 0),
                              transformAlignment: Alignment.center,
                              width: double.infinity,
                              height: double.infinity,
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
              ),
              if (isCompleted)
                AutoNavigateOverlay(
                  activity: widget.activity,
                  module: widget.module,
                ),
            ],
          ),
        ),
      )),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  KIDS-FRIENDLY 3D UI WIDGETS
// ═══════════════════════════════════════════════════════════

class _ThreeDButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;

  const _ThreeDButton({
    required this.child,
    required this.onTap,
    this.backgroundColor = const Color(0xFFFFB703),
    this.borderColor = const Color(0xFFE85D04),
    this.shadowColor = const Color(0xFF7209B7),
    this.borderRadius = 20.0,
    this.borderWidth = 4.0,
    this.shadowOffset = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return GlossyThemeOptionCard(
      accentColor: borderColor,
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }
}



class _ThreeDContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  const _ThreeDContainer({
    required this.child,
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFFFB703),
    this.shadowColor = const Color(0xFFE85D04),
    this.borderRadius = 24.0,
    this.borderWidth = 5.0,
    this.shadowOffset = 5.0,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: GlossyThemeCard(
        accentColor: borderColor,
        borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        borderWidth: borderWidth,
        child: child,
      ),
    );
  }
}