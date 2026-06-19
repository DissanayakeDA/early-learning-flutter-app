import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui';
import '../../themes/presentation/screens/fairy_guide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/services/audio_playback_service.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

// ─────────────────────────────────────────────────────────────
// Option data
// ─────────────────────────────────────────────────────────────
class _ListenOption {
  final String emoji;
  final String label;
  final String? imagePath;
  const _ListenOption(this.emoji, this.label, {this.imagePath});
}

class ListeningMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const ListeningMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  ConsumerState<ListeningMissionWidget> createState() =>
      _ListeningMissionWidgetState();
}

class _ListeningMissionWidgetState
    extends ConsumerState<ListeningMissionWidget> {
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
    _initThemeData();
    // Auto-play the mystery sound after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _playSound();
      });
    });
  }

  void _initThemeData() {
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
        _instructionText = 'ශබ්දය ශ්‍රවණය කර හරි පින්තූරය තෝරන්න 👂';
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
        _instructionText = 'ශබ්දය ශ්‍රවණය කර හරි සතා තෝරන්න 👂\nකුමන සතාද?';
        _roundTwoInstructionText = 'නියමයි! දැන් ඊළඟ ශබ්දය අහන්න 🐄\nකුමන සතාද?';
        break;

      default: // THEME_HOME
        _options = const [
          _ListenOption('🚪', 'දොර',
              imagePath: 'assets/images/home_listen_door.png'),
          _ListenOption('🛋️', 'සෝෆාව',
              imagePath: 'assets/images/home_listen_sofa.png'),
          _ListenOption('🗄️', 'අල්මාරිය',
              imagePath: 'assets/images/home_listen_wardrobe.png'),
        ];
        _correctAnswerIndex = 2; // Wardrobe / almariya
        _soundAudioPath = 'audio/almariya.mp3';
        _instructionText = 'ශබ්දය ශ්‍රවණය කර හරි දේ තෝරන්න 👂\nකුමන ශබ්දයක්ද?';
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
    if (_isCorrectAnswerChosen == true) return; // already answered correctly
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
                ref.read(audioPlaybackProvider)
                    .playAssetAudio('audio/fairy_village_round2.mp3');
                _audioSub?.cancel();
                _audioSub = ref.read(audioPlaybackProvider).onPlayerComplete.listen((_) {
                  if (mounted && _showFairyRound2) {
                    setState(() => _showFairyRound2 = false);
                    _playSound();
                  }
                });
              } else {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_003'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'finding_game'
                  ..learningOutcomes = []
                  ..evidenceTypes = [];

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) => MissionScreen(mission: nextMission)),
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
  // Theme colors
  // ─────────────────────────────────────────────────────────────
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
      case 'THEME_MARKET':
        return _ThemeColors(
          bgColor: const Color(0xFF0D47A1),
          bgImage: 'assets/images/school_listen_bg.png',
          soundBtnGradient: [const Color(0xFFFFEB3B), const Color(0xFFFFB300)],
          soundBtnGlow: const Color(0xFFFFB300),
          panelBg: const Color(0xFF263238).withValues(alpha: 0.88),
          panelBorder: const Color(0xFF00BCD4),
          optionBg: const Color(0xFF0D47A1),
          optionBorder: Colors.cyanAccent,
          optionSelectedBg: Colors.yellowAccent,
          optionSelectedBorder: Colors.amber,
          optionLabelColor: Colors.white,
          optionSelectedLabelColor: const Color(0xFF0D47A1),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgColor: const Color(0xFF1B5E20),
          bgImage: null,
          soundBtnGradient: [Colors.orangeAccent, Colors.deepOrange],
          soundBtnGlow: Colors.deepOrange,
          panelBg: Colors.black.withValues(alpha: 0.75),
          panelBorder: Colors.greenAccent,
          optionBg: Colors.teal.shade800,
          optionBorder: Colors.greenAccent.shade700,
          optionSelectedBg: Colors.greenAccent.shade400,
          optionSelectedBorder: Colors.white,
          optionLabelColor: Colors.greenAccent.shade100,
          optionSelectedLabelColor: Colors.black87,
        );
      default: // HOME
        return _ThemeColors(
          bgColor: const Color(0xFFFFF9C4),
          bgImage: 'assets/images/simple_home_bg.png',
          soundBtnGradient: [const Color(0xFFFFB74D), const Color(0xFFE65100)],
          soundBtnGlow: const Color(0xFFE65100),
          panelBg: Colors.white.withValues(alpha: 0.90),
          panelBorder: const Color(0xFFFFB300),
          optionBg: Colors.amber.shade50,
          optionBorder: const Color(0xFF8D6E63),
          optionSelectedBg: const Color(0xFFFFB300),
          optionSelectedBorder: Colors.white,
          optionLabelColor: const Color(0xFF5D4037),
          optionSelectedLabelColor: Colors.white,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final currentInstruction =
        (_isRoundTwo && _roundTwoInstructionText.isNotEmpty)
            ? _roundTwoInstructionText
            : _instructionText;

    Widget body = Container(
      decoration: c.bgImage != null
          ? BoxDecoration(
              image: DecorationImage(
                image: AssetImage(c.bgImage!),
                fit: BoxFit.cover,
              ),
            )
          : BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1B5E20),
                  Colors.teal.shade800,
                  const Color(0xFF1B5E20)
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
      child: Column(
        children: [
          // Instruction card at top
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: currentInstruction,
            onPlayAudio: _playSound,
          ),

          // Mystery sound button
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _isPlaying ? null : _playSound,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_isPlaying),
                  tween: Tween(begin: 0.0, end: _isPlaying ? 1.0 : 0.0),
                  duration:
                      Duration(milliseconds: _isPlaying ? 3000 : 300),
                  builder: (context, value, child) {
                    final double pulse =
                        1.0 + (math.sin(value * math.pi * 6) * 0.08);
                    final double glowR = 20.0 + (value * 40.0);

                    return Transform.scale(
                      scale: pulse,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_isPlaying)
                            Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: c.soundBtnGlow
                                        .withValues(alpha: 0.35 * value),
                                    blurRadius: glowR,
                                    spreadRadius: 15 * value,
                                  ),
                                ],
                              ),
                            ),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: c.soundBtnGradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 4 + (value * 3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: c.soundBtnGlow
                                      .withValues(alpha: 0.55 + value * 0.3),
                                  blurRadius: 20 + value * 20,
                                  spreadRadius: 4 + value * 6,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isPlaying
                                      ? Icons.graphic_eq_rounded
                                      : Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 56,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _isPlaying ? 'ශ්‍රවණය…' : 'ශ්‍රවණය',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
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

          // Options panel
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(36)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                decoration: BoxDecoration(
                  color: c.panelBg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(36)),
                  border: Border(
                      top: BorderSide(color: c.panelBorder, width: 2.0)),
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
                        padding:
                            const EdgeInsets.symmetric(horizontal: 6.0),
                        child: GestureDetector(
                          onTap: () => _onOptionSelected(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? c.optionSelectedBg
                                  : c.optionBg,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? c.optionSelectedBorder
                                    : c.optionBorder,
                                width: isSelected ? 3.5 : 2.0,
                              ),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: c.optionSelectedBg
                                        .withValues(alpha: 0.5),
                                    blurRadius: 14,
                                    spreadRadius: 3,
                                  ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (opt.imagePath != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      opt.imagePath!,
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Text(
                                    opt.emoji,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  opt.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? c.optionSelectedLabelColor
                                        : c.optionLabelColor,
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
  final Color bgColor;
  final String? bgImage;
  final List<Color> soundBtnGradient;
  final Color soundBtnGlow;
  final Color panelBg;
  final Color panelBorder;
  final Color optionBg;
  final Color optionBorder;
  final Color optionSelectedBg;
  final Color optionSelectedBorder;
  final Color optionLabelColor;
  final Color optionSelectedLabelColor;

  const _ThemeColors({
    required this.bgColor,
    required this.bgImage,
    required this.soundBtnGradient,
    required this.soundBtnGlow,
    required this.panelBg,
    required this.panelBorder,
    required this.optionBg,
    required this.optionBorder,
    required this.optionSelectedBg,
    required this.optionSelectedBorder,
    required this.optionLabelColor,
    required this.optionSelectedLabelColor,
  });
}
