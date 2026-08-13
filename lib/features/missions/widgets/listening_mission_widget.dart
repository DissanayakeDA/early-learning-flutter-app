import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../themes/presentation/screens/fairy_guide.dart';

// ─────────────────────────────────────────────────────────────
// Option data
// ─────────────────────────────────────────────────────────────
class _ListenOption {
  final String emoji;
  final String label;
  const _ListenOption(this.emoji, this.label);
}

class ListeningMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const ListeningMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<ListeningMissionWidget> createState() => _ListeningMissionWidgetState();
}

class _ListeningMissionWidgetState extends ConsumerState<ListeningMissionWidget> {
  bool _isPlaying = false;
  late int _correctAnswerIndex;
  bool? _isCorrectAnswerChosen;
  bool _isRoundTwo = false;
  bool _showFairyRound2 = false;
  StreamSubscription? _audioSub;
  late List<_ListenOption> _options;
  late String _soundAudioPath;
  late String _instructionText;
  late String _roundTwoInstructionText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _playSound();
      });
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
        ? "Listen to the sound and choose the correct thing 👂"
        : (isTa
            ? "சத்தத்தைக் கேட்டு சரியானதைத் தேர்ந்தெடுக்கவும் 👂"
            : "ශබ්දය ශ්‍රවණය කර හරි දේ තෝරන්න 👂");

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
      case 'THEME_MARKET':
        _options = const [
          _ListenOption('🔔', 'සීනුව'),
          _ListenOption('✏️', 'පෑන'),
          _ListenOption('📚', 'පොත'),
        ];
        _correctAnswerIndex = 0;
        _soundAudioPath = 'audio/school_bell.wav';
        _roundTwoInstructionText = '';
        break;

      case 'THEME_VILLAGE':
        _options = const [
          _ListenOption('🐄', 'එළදෙනා'),
          _ListenOption('🐓', 'කුකුළා'),
          _ListenOption('🐕', 'බල්ලා'),
        ];
        _correctAnswerIndex = 1; // Rooster first
        _soundAudioPath = 'audio/rooster.mp3';
        _roundTwoInstructionText = isEn 
            ? 'Great! Now listen to the next sound 🐄'
            : (isTa ? 'சிறப்பு! இப்போது அடுத்த சத்தத்தைக் கேளுங்கள் 🐄' : 'නියමයි! දැන් ඊළඟ ශබ්දය අහන්න 🐄');
        break;

      default: // THEME_HOME
        _options = const [
          _ListenOption('🚪', 'දොර'),
          _ListenOption('🛋️', 'සෝෆාව'),
          _ListenOption('🗄️', 'අල්මාරිය'),
        ];
        _correctAnswerIndex = 2; // Wardrobe
        _soundAudioPath = 'audio/almariya.mp3';
        _roundTwoInstructionText = '';
    }
  }

  Future<void> _playSound() async {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);

    final audioService = ref.read(audioPlaybackProvider);
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final path = (isVillage && _isRoundTwo) ? 'audio/cow.mp3' : _soundAudioPath;
    await audioService.playAssetAudio(path);

    _audioSub?.cancel();
    _audioSub = audioService.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });

    Future.delayed(const Duration(seconds: 6), () {
      if (mounted && _isPlaying) setState(() => _isPlaying = false);
    });
  }

  void _onOptionSelected(int index) {
    if (_isCorrectAnswerChosen == true) return;
    setState(() {
      _isCorrectAnswerChosen = index == _correctAnswerIndex;
    });

    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';

    if (index == _correctAnswerIndex) {
      if (isVillage && !_isRoundTwo) {
        widget.onProgress(0.5);
      } else {
        widget.onProgress(1.0);
      }

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.white.withOpacity(0.4),
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () {
              ref.read(audioPlaybackProvider).stop();
              if (isVillage && !_isRoundTwo) {
                // Move to round 2 — cow
                setState(() {
                  _isRoundTwo = true;
                  _isCorrectAnswerChosen = null;
                  _correctAnswerIndex = 0; // Cow
                  _showFairyRound2 = true;
                });
                ref.read(audioPlaybackProvider).playAssetAudio('audio/fairy_village_round2.mp3');
                _audioSub?.cancel();
                _audioSub = ref.read(audioPlaybackProvider).onPlayerComplete.listen((_) {
                  if (mounted && _showFairyRound2) {
                    setState(() => _showFairyRound2 = false);
                    _playSound();
                  }
                });
              } else {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_004'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'drawing_game'
                  ..learningOutcomes = []
                  ..evidenceTypes = [];

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                );
              }
            },
          ),
        );
      });
    } else {
      ref.read(audioPlaybackProvider).stop();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        setState(() => _isCorrectAnswerChosen = null);
      });
      widget.onError?.call();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Soft Cute Theme colors
  // ─────────────────────────────────────────────────────────────
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
      case 'THEME_MARKET':
        return _ThemeColors(
          soundBtnGradient: [const Color(0xFF64B5F6), const Color(0xFF2196F3)],
          soundBtnGlow: const Color(0xFF42A5F5),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF64B5F6),
          optionBg: const Color(0xFFE3F2FD),
          optionBorder: const Color(0xFF90CAF9),
          optionSelectedBg: const Color(0xFFBBDEFB),
          optionSelectedBorder: const Color(0xFF2196F3),
          optionLabelColor: const Color(0xFF1565C0),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          soundBtnGradient: [const Color(0xFF81C784), const Color(0xFF4CAF50)],
          soundBtnGlow: const Color(0xFF66BB6A),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF81C784),
          optionBg: const Color(0xFFE8F5E9),
          optionBorder: const Color(0xFFA5D6A7),
          optionSelectedBg: const Color(0xFFC8E6C9),
          optionSelectedBorder: const Color(0xFF4CAF50),
          optionLabelColor: const Color(0xFF2E7D32),
        );
      default: // HOME
        return _ThemeColors(
          soundBtnGradient: [const Color(0xFFFFD54F), const Color(0xFFFFB300)],
          soundBtnGlow: const Color(0xFFFFCA28),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFD54F),
          optionBg: const Color(0xFFFFFDF7),
          optionBorder: const Color(0xFFFFE082),
          optionSelectedBg: const Color(0xFFFFECB3),
          optionSelectedBorder: const Color(0xFFFFB300),
          optionLabelColor: const Color(0xFFF57F17),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final currentInstruction = (_isRoundTwo && _roundTwoInstructionText.isNotEmpty)
        ? _roundTwoInstructionText
        : _instructionText;

    Widget body = ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: currentInstruction,
            onPlayAudio: _playSound,
          ),

          // Mystery sound button (Cute Bubble)
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _isPlaying ? null : _playSound,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_isPlaying),
                  tween: Tween(begin: 0.0, end: _isPlaying ? 1.0 : 0.0),
                  duration: Duration(milliseconds: _isPlaying ? 3000 : 300),
                  builder: (context, value, child) {
                    final double pulse = 1.0 + (math.sin(value * math.pi * 6) * 0.05);
                    final double glowR = 20.0 + (value * 30.0);

                    return Transform.scale(
                      scale: pulse,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_isPlaying)
                            Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: c.soundBtnGlow.withOpacity(0.4 * value),
                                    blurRadius: glowR,
                                    spreadRadius: 10 * value,
                                  ),
                                ],
                              ),
                            ),
                          Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: c.soundBtnGradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 6),
                              boxShadow: [
                                BoxShadow(
                                  color: c.soundBtnGlow.withOpacity(0.4),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isPlaying ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Options panel (Soft Cartoon Tray)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: c.panelBg,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: c.panelBorder, width: 5),
              boxShadow: [
                BoxShadow(
                  color: c.panelBorder.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (index) {
                final isSelected = _isCorrectAnswerChosen != null &&
                    index == _correctAnswerIndex &&
                    _isCorrectAnswerChosen!;
                final opt = _options[index];

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: GestureDetector(
                      onTap: () => _onOptionSelected(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? c.optionSelectedBg : c.optionBg,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: isSelected ? c.optionSelectedBorder : c.optionBorder,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: c.optionBorder.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              opt.emoji,
                              style: const TextStyle(fontSize: 52),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              opt.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: c.optionLabelColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        body,
        if (_showFairyRound2)
          const Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Center(child: IgnorePointer(child: FairyGuide())),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _audioSub?.cancel();
    ref.read(audioPlaybackProvider).stop();
    super.dispose();
  }
}

class _ThemeColors {
  final List<Color> soundBtnGradient;
  final Color soundBtnGlow;
  final Color panelBg;
  final Color panelBorder;
  final Color optionBg;
  final Color optionBorder;
  final Color optionSelectedBg;
  final Color optionSelectedBorder;
  final Color optionLabelColor;

  const _ThemeColors({
    required this.soundBtnGradient,
    required this.soundBtnGlow,
    required this.panelBg,
    required this.panelBorder,
    required this.optionBg,
    required this.optionBorder,
    required this.optionSelectedBg,
    required this.optionSelectedBorder,
    required this.optionLabelColor,
  });
}
