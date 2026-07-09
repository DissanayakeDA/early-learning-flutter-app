import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/assets/app_assets.dart';

class _PatternQuestion {
  final List<String> sequence;
  final String answer;
  final List<String> options;

  const _PatternQuestion({
    required this.sequence,
    required this.answer,
    required this.options,
  });
}

class PatternMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const PatternMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<PatternMissionWidget> createState() => _PatternMissionWidgetState();
}

class _PatternMissionWidgetState extends ConsumerState<PatternMissionWidget>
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
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = ref.watch(languageControllerProvider).languageCode;
    _initThemeData(langCode);
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    _instructionText = isEn
        ? "Recognize the pattern and select the next image 🧩"
        : (isTa
            ? "வடிவத்தை அடையாளம் கண்டு அடுத்த படத்தைத் தேர்ந்தெடுக்கவும் 🧩"
            : "රටාව හඳුනාගෙන, ඊළඟ රූපය පහළින් තෝරන්න 🧩");

    _audioPromptPath = 'audio/fairy_lets_play.mp3';

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _questions = [
          const _PatternQuestion(sequence: ['✏️', '📚', '✏️', '📚'], answer: '✏️', options: ['✏️', '📐', '🎒']),
          const _PatternQuestion(sequence: ['📏', '📐', '📏', '📐'], answer: '📏', options: ['📏', '✏️', '📚']),
          const _PatternQuestion(sequence: ['🎒', '✏️', '🎒', '✏️'], answer: '🎒', options: ['📚', '🎒', '📐']),
        ];
        break;
      case 'THEME_VILLAGE':
        _questions = [
          const _PatternQuestion(sequence: ['🌸', '🍃', '🌸', '🍃'], answer: '🌸', options: ['🌸', '🌾', '🐓']),
          const _PatternQuestion(sequence: ['🐓', '🌴', '🐓', '🌴'], answer: '🐓', options: ['🌸', '🐓', '🏡']),
          const _PatternQuestion(sequence: ['🏡', '🌾', '🏡', '🌾'], answer: '🏡', options: ['🐓', '🏡', '🍃']),
        ];
        break;
      case 'THEME_MARKET':
        _questions = [
          const _PatternQuestion(sequence: ['🍎', '🥕', '🍎', '🥕'], answer: '🍎', options: ['🍎', '🐟', '🥬']),
          const _PatternQuestion(sequence: ['🥕', '🐟', '🥕', '🐟'], answer: '🥕', options: ['🍎', '🥕', '🪙']),
          const _PatternQuestion(sequence: ['🪙', '🥬', '🪙', '🥬'], answer: '🪙', options: ['🐟', '🪙', '🥕']),
        ];
        break;
      default: // THEME_HOME
        _questions = [
          const _PatternQuestion(sequence: ['🛋️', '🖼️', '🛋️', '🖼️'], answer: '🛋️', options: ['🛋️', '🕯️', '🪴']),
          const _PatternQuestion(sequence: ['🪴', '🕯️', '🪴', '🕯️'], answer: '🪴', options: ['🛋️', '🪴', '🖼️']),
          const _PatternQuestion(sequence: ['🖼️', '🛋️', '🖼️', '🛋️'], answer: '🖼️', options: ['🕯️', '🖼️', '🪴']),
        ];
    }
    
    // Shuffle options
    for (var q in _questions) {
      final opts = List<String>.from(q.options);
      opts.shuffle();
      _questions[_questions.indexOf(q)] = _PatternQuestion(
        sequence: q.sequence,
        answer: q.answer,
        options: opts,
      );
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
      _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));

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
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!mounted) return;
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.white.withOpacity(0.4),
              builder: (_) => FeedbackPopup(
                isSuccess: true,
                onAction: () {
                  final nextMission = MissionModel()
                    ..missionId = 'M_DEMO_008'
                    ..themeId = widget.mission.themeId
                    ..activityType = 'shadow_game';
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                  );
                },
              ),
            );
          });
        }
      });
    } else {
      _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3'));
      widget.onError?.call();
    }
  }

  // Soft Cute colors
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF90CAF9),
          optionBg: const Color(0xFFE3F2FD),
          optionBorder: const Color(0xFF90CAF9),
          optionSelectedBg: const Color(0xFFBBDEFB),
          optionSelectedBorder: const Color(0xFF42A5F5),
          starColor: const Color(0xFF64B5F6),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFCC80),
          optionBg: const Color(0xFFFFF3E0),
          optionBorder: const Color(0xFFFFCC80),
          optionSelectedBg: const Color(0xFFFFE0B2),
          optionSelectedBorder: const Color(0xFFFFA726),
          starColor: const Color(0xFFFFB74D),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFA5D6A7),
          optionBg: const Color(0xFFE8F5E9),
          optionBorder: const Color(0xFFA5D6A7),
          optionSelectedBg: const Color(0xFFC8E6C9),
          optionSelectedBorder: const Color(0xFF66BB6A),
          starColor: const Color(0xFF81C784),
        );
      default: // HOME
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFE082),
          optionBg: const Color(0xFFFFFDF7),
          optionBorder: const Color(0xFFFFE082),
          optionSelectedBg: const Color(0xFFFFECB3),
          optionSelectedBorder: const Color(0xFFFFCA28),
          starColor: const Color(0xFFFFD54F),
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
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: () => _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath)),
          ),

          // Progress stars
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_questions.length, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AnimatedScale(
                    scale: i < _currentIndex ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      i < _currentIndex ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: i < _currentIndex ? Colors.amber : Colors.white38,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
          ),

          // Pattern display card (Train/Cloud style)
          Expanded(
            flex: 3,
            child: Center(
              child: isCompleted
                  ? ScaleTransition(
                      scale: _successAnim,
                      child: const Text('🎉', style: TextStyle(fontSize: 120)),
                    )
                  : Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                      decoration: BoxDecoration(
                        color: c.panelBg,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: c.panelBorder, width: 6),
                        boxShadow: [
                          BoxShadow(
                            color: c.panelBorder.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          // Sequence items
                          ..._questions[_currentIndex].sequence.map((emoji) {
                            return _buildEmojiCircle(emoji, c.optionBorder, false, false);
                          }),
                          // ? slot
                          _buildEmojiCircle(
                            _selectedAnswer ?? '?',
                            c.optionSelectedBorder,
                            true,
                            _selectedAnswer != null,
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // Options panel
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              decoration: BoxDecoration(
                color: c.panelBg,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: c.panelBorder, width: 6),
                boxShadow: [
                  BoxShadow(
                    color: c.panelBorder.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: isCompleted
                  ? const SizedBox.shrink()
                  : Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _questions[_currentIndex].options.map((option) {
                          final isSelected = option == _selectedAnswer;
                          return GestureDetector(
                            onTap: () => _onOptionTapped(option),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.elasticOut,
                              width: isSelected ? 90 : 80,
                              height: isSelected ? 90 : 80,
                              decoration: BoxDecoration(
                                color: isSelected ? c.optionSelectedBg : c.optionBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? c.optionSelectedBorder : c.optionBorder,
                                  width: 4.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.optionBorder.withOpacity(0.4),
                                    blurRadius: isSelected ? 12 : 6,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  option,
                                  style: const TextStyle(fontSize: 42),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiCircle(String emoji, Color border, bool isSlot, bool isFilled) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: isSlot && !isFilled ? border.withOpacity(0.1) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSlot ? border : border.withOpacity(0.5),
          width: isSlot ? 4.0 : 3.0,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Center(
        child: AnimatedScale(
          scale: isFilled ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Text(
            emoji,
            style: TextStyle(
              fontSize: isSlot && !isFilled ? 32 : 42,
              fontWeight: isSlot && !isFilled ? FontWeight.w900 : FontWeight.normal,
              color: isSlot && !isFilled ? border : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeColors {
  final Color panelBg;
  final Color panelBorder;
  final Color optionBg;
  final Color optionBorder;
  final Color optionSelectedBg;
  final Color optionSelectedBorder;
  final Color starColor;

  const _ThemeColors({
    required this.panelBg,
    required this.panelBorder,
    required this.optionBg,
    required this.optionBorder,
    required this.optionSelectedBg,
    required this.optionSelectedBorder,
    required this.starColor,
  });
}
