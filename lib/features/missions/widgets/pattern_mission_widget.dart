import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';

// ─────────────────────────────────────────────────────────────
// Pattern Question Data
// ─────────────────────────────────────────────────────────────
class _PatternQuestion {
  final List<String> sequence; // displayed items (without the ?)
  final String answer;         // correct emoji to fill ?
  final List<String> options;  // 3 choices
  final String answerLabel;

  const _PatternQuestion({
    required this.sequence,
    required this.answer,
    required this.options,
    required this.answerLabel,
  });
}

class PatternMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const PatternMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<PatternMissionWidget> createState() => _PatternMissionWidgetState();
}

class _PatternMissionWidgetState extends State<PatternMissionWidget>
    with TickerProviderStateMixin {
  late List<_PatternQuestion> _questions;
  late String _instructionText;
  late String _audioPromptPath;

  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _answered = false;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initThemeData();

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    // Shuffle options for each question
    for (var q in _questions) {
      q.options.shuffle();
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sfxPlayer.play(AssetSource(_audioPromptPath));
    });
  }

  void _initThemeData() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _questions = [
          _PatternQuestion(
            sequence: ['✏️', '📚', '✏️', '📚'],
            answer: '✏️',
            options: ['✏️', '📐', '🔔'],
            answerLabel: 'පෑන',
          ),
          _PatternQuestion(
            sequence: ['📏', '📐', '📏', '📐'],
            answer: '📏',
            options: ['📏', '✏️', '📚'],
            answerLabel: 'රූල',
          ),
          _PatternQuestion(
            sequence: ['🔔', '✏️', '🔔', '✏️'],
            answer: '🔔',
            options: ['📚', '🔔', '📐'],
            answerLabel: 'සීනුව',
          ),
        ];
        _instructionText = 'රටාව හොඳින් හඳුනාගෙන, ඊළඟට එන රූපය පහළින් තෝරන්න';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;

      case 'THEME_VILLAGE':
        _questions = [
          _PatternQuestion(
            sequence: ['🌸', '🍃', '🌸', '🍃'],
            answer: '🌸',
            options: ['🌸', '🌾', '🐓'],
            answerLabel: 'මල',
          ),
          _PatternQuestion(
            sequence: ['🐓', '🌴', '🐓', '🌴'],
            answer: '🐓',
            options: ['🌸', '🐓', '🏡'],
            answerLabel: 'කුකුළා',
          ),
          _PatternQuestion(
            sequence: ['🏡', '🌾', '🏡', '🌾'],
            answer: '🏡',
            options: ['🐓', '🏡', '🍃'],
            answerLabel: 'ගෙදර',
          ),
        ];
        _instructionText = 'රටාව හොඳින් හඳුනාගෙන, ඊළඟට එන රූපය පහළින් තෝරන්න';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;

      case 'THEME_MARKET':
        _questions = [
          _PatternQuestion(
            sequence: ['🍎', '🥕', '🍎', '🥕'],
            answer: '🍎',
            options: ['🍎', '🐟', '🥬'],
            answerLabel: 'ඇපල්',
          ),
          _PatternQuestion(
            sequence: ['🥕', '🐟', '🥕', '🐟'],
            answer: '🥕',
            options: ['🍎', '🥕', '🪙'],
            answerLabel: 'කැරට්',
          ),
          _PatternQuestion(
            sequence: ['🪙', '🥬', '🪙', '🥬'],
            answer: '🪙',
            options: ['🐟', '🪙', '🥕'],
            answerLabel: 'කාසිය',
          ),
        ];
        _instructionText = 'රටාව හොඳින් හඳුනාගෙන, ඊළඟට එන රූපය පහළින් තෝරන්න';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;

      default: // THEME_HOME
        _questions = [
          _PatternQuestion(
            sequence: ['🛋️', '🖼️', '🛋️', '🖼️'],
            answer: '🛋️',
            options: ['🛋️', '🕯️', '🪴'],
            answerLabel: 'සෝෆා',
          ),
          _PatternQuestion(
            sequence: ['🪴', '🕯️', '🪴', '🕯️'],
            answer: '🪴',
            options: ['🛋️', '🪴', '🖼️'],
            answerLabel: 'පැළය',
          ),
          _PatternQuestion(
            sequence: ['🖼️', '🛋️', '🖼️', '🛋️'],
            answer: '🖼️',
            options: ['🕯️', '🖼️', '🪴'],
            answerLabel: 'ළිත්ත',
          ),
        ];
        _instructionText = 'රටාව හොඳින් හඳුනාගෙන, ඊළඟට එන රූපය පහළින් තෝරන්න';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
    }
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _onOptionTapped(String option) {
    if (_answered) return;
    final question = _questions[_currentIndex];

    if (option == question.answer) {
      setState(() {
        _selectedAnswer = option;
        _answered = true;
      });
      _sfxPlayer.play(AssetSource('audio/correct.mp3'));

      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          _selectedAnswer = null;
          _answered = false;
          _currentIndex++;
        });

        final progress = _currentIndex / _questions.length;
        widget.onProgress(progress);

        if (_currentIndex >= _questions.length) {
          _successCtrl.forward();
          Future.delayed(const Duration(milliseconds: 400), () {
            if (!mounted) return;
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => FeedbackPopup(
                isSuccess: true,
                onAction: () {
                  final nextMission = MissionModel()
                    ..missionId = 'M_DEMO_007'
                    ..themeId = widget.mission.themeId
                    ..activityType = 'shadow_game'
                    ..learningOutcomes = []
                    ..evidenceTypes = [];
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                        builder: (_) => MissionScreen(mission: nextMission)),
                  );
                },
              ),
            );
          });
        }
      });
    } else {
      _sfxPlayer.play(AssetSource('audio/wrong.mp3'));
      widget.onError?.call();
    }
  }

  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1A237E), const Color(0xFF0288D1)],
          cardBg: Colors.white,
          cardBorder: const Color(0xFF0288D1),
          cardGlow: const Color(0xFF0288D1),
          slotBorder: const Color(0xFF0288D1),
          optionBg: Colors.white,
          optionBorder: Colors.cyanAccent,
          optionSelectedBg: Colors.yellowAccent,
          optionSelectedBorder: Colors.amber,
          optionLabelColor: const Color(0xFF0D47A1),
          starColor: Colors.cyanAccent,
          panelBg: Colors.white.withValues(alpha: 0.95),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgGradient: [const Color(0xFFBF360C), const Color(0xFFFF8F00)],
          cardBg: const Color(0xFFFFF8F0),
          cardBorder: Colors.orange,
          cardGlow: Colors.orange,
          slotBorder: Colors.deepOrange,
          optionBg: const Color(0xFFFFF3E0),
          optionBorder: Colors.orange,
          optionSelectedBg: Colors.greenAccent.shade400,
          optionSelectedBorder: Colors.green,
          optionLabelColor: Colors.deepOrange.shade700,
          starColor: Colors.amber,
          panelBg: Colors.white.withValues(alpha: 0.95),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1B5E20), const Color(0xFF388E3C)],
          cardBg: Colors.white,
          cardBorder: Colors.greenAccent,
          cardGlow: Colors.greenAccent,
          slotBorder: Colors.greenAccent,
          optionBg: Colors.white,
          optionBorder: Colors.greenAccent,
          optionSelectedBg: Colors.greenAccent.shade400,
          optionSelectedBorder: Colors.white,
          optionLabelColor: Colors.teal.shade900,
          starColor: Colors.greenAccent,
          panelBg: Colors.white.withValues(alpha: 0.95),
        );
      default:
        return _ThemeColors(
          bgGradient: [const Color(0xFFFFF8DC), const Color(0xFFFFE082)],
          cardBg: Colors.white,
          cardBorder: const Color(0xFFFFB300),
          cardGlow: const Color(0xFFFFB300),
          slotBorder: const Color(0xFFFFB300),
          optionBg: Colors.amber.shade50,
          optionBorder: const Color(0xFFFFB300),
          optionSelectedBg: const Color(0xFFFFB300),
          optionSelectedBorder: Colors.white,
          optionLabelColor: const Color(0xFF5D4037),
          starColor: Colors.amber,
          panelBg: Colors.white.withValues(alpha: 0.95),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final isCompleted = _currentIndex >= _questions.length;

    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          // Gradient overlay at top for readability
          Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          Transform.translate(
            offset: const Offset(0, -100),
            child: MissionInstructionCard(
              themeId: widget.mission.themeId,
              text: _instructionText,
              onPlayAudio: () => _sfxPlayer.play(AssetSource(_audioPromptPath)),
            ),
          ),

          // Progress stars
          Transform.translate(
            offset: const Offset(0, -80),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_questions.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      i < _currentIndex
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: i < _currentIndex ? c.starColor : Colors.white38,
                      size: 40,
                    ),
                  );
                }),
              ),
            ),
          ),

          // Pattern display card
          Expanded(
            flex: 3,
            child: Transform.translate(
              offset: const Offset(0, -60),
              child: Center(
                child: isCompleted
                    ? ScaleTransition(
                        scale: _successAnim,
                        child: const Text('🎉',
                            style: TextStyle(fontSize: 120)),
                      )
                    : Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.symmetric(
                            vertical: 24, horizontal: 12),
                        decoration: BoxDecoration(
                          color: c.cardBg,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                              color: c.cardBorder, width: 6),
                          boxShadow: [
                            BoxShadow(
                              color: c.cardBorder.withValues(alpha: 0.5),
                              offset: const Offset(0, 8),
                            ),
                            const BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            // Sequence items
                            ..._questions[_currentIndex].sequence.map((emoji) {
                              return _buildEmojiCircle(emoji, c.cardBorder, false, false, null, c);
                            }),
                            // ? slot
                            _buildEmojiCircle(
                              _selectedAnswer ?? '?',
                              c.slotBorder,
                              true,
                              _selectedAnswer != null,
                              _selectedAnswer != null ? _questions[_currentIndex].answerLabel : null,
                              c,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),

          // Options panel
          Expanded(
            flex: 2,
            child: Transform.translate(
              offset: const Offset(0, -40),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                decoration: BoxDecoration(
                  color: c.panelBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                      color: c.cardBorder, width: 6),
                  boxShadow: [
                    BoxShadow(
                      color: c.cardBorder.withValues(alpha: 0.5),
                      offset: const Offset(0, 8),
                    ),
                    const BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: isCompleted
                    ? const SizedBox.shrink()
                    : Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children:
                              _questions[_currentIndex].options.map((option) {
                            final isSelected = option == _selectedAnswer;
                            return GestureDetector(
                              onTap: () => _onOptionTapped(option),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOutBack,
                                width: isSelected ? 84 : 76,
                                height: isSelected ? 84 : 76,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? c.optionSelectedBg
                                      : c.optionBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? c.optionSelectedBorder
                                        : c.optionBorder,
                                    width: isSelected ? 4.0 : 3.0,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: c.optionSelectedBg
                                                .withValues(alpha: 0.5),
                                            blurRadius: 14,
                                            spreadRadius: 3,
                                          ),
                                        ]
                                      : [
                                          const BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                ),
                                child: Center(
                                  child: Text(
                                    option,
                                    style: const TextStyle(
                                        fontSize: 40, fontFamily: 'Roboto'),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiCircle(String emoji, Color border, bool isSlot,
      bool isFilled, String? label, _ThemeColors c) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: isSlot && !isFilled
                ? border.withValues(alpha: 0.08)
                : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSlot ? border : border.withValues(alpha: 0.4),
              width: isSlot ? 3.0 : 2.0,
            ),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
            ],
          ),
          child: Center(
            child: Text(
              emoji,
              style: TextStyle(
                fontSize: isSlot && !isFilled ? 28 : 36,
                fontWeight: isSlot && !isFilled
                    ? FontWeight.w900
                    : FontWeight.normal,
                color: isSlot && !isFilled ? border : null,
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: c.optionLabelColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _ThemeColors {
  final List<Color> bgGradient;
  final Color cardBg;
  final Color cardBorder;
  final Color cardGlow;
  final Color slotBorder;
  final Color optionBg;
  final Color optionBorder;
  final Color optionSelectedBg;
  final Color optionSelectedBorder;
  final Color optionLabelColor;
  final Color starColor;
  final Color panelBg;

  const _ThemeColors({
    required this.bgGradient,
    required this.cardBg,
    required this.cardBorder,
    required this.cardGlow,
    required this.slotBorder,
    required this.optionBg,
    required this.optionBorder,
    required this.optionSelectedBg,
    required this.optionSelectedBorder,
    required this.optionLabelColor,
    required this.starColor,
    required this.panelBg,
  });
}
