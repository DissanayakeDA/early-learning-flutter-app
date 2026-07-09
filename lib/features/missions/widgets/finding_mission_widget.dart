import 'package:flutter/material.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/assets/app_assets.dart';

class HiddenItem {
  final String id;
  final String emoji;
  final String name;
  final Offset position;
  bool isFound;

  HiddenItem({
    required this.id,
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class FindingMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final Function(String)? playFairyAudio;

  const FindingMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.playFairyAudio,
  });

  @override
  ConsumerState<FindingMissionWidget> createState() => _FindingMissionWidgetState();
}

class _FindingMissionWidgetState extends ConsumerState<FindingMissionWidget> {
  late List<HiddenItem> _items;
  final AudioPlayer _sfxPlayer = AudioPlayer();
  late String _instructionText;
  late String _audioPromptPath;

  @override
  void dispose() {
    _sfxPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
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

    if (widget.mission.themeId == 'THEME_SCHOOL') {
      _instructionText = isEn
          ? "Let's find the things hidden in the classroom 🏫"
          : (isTa
              ? "வகுப்பறையில் மறைந்திருக்கும் பொருட்களைக் கண்டுபிடிப்போம் 🏫"
              : 'පන්ති කාමරේ හංගිලා ඇති දේ හොයමු 🏫');
      _items = [
        HiddenItem(id: 'pen', emoji: '✏️', name: 'පෑන', position: const Offset(0.2, 0.4)),
        HiddenItem(id: 'bag', emoji: '🎒', name: 'බෑගය', position: const Offset(0.8, 0.7)),
        HiddenItem(id: 'bottle', emoji: '🍼', name: 'බෝතලය', position: const Offset(0.5, 0.6)),
        HiddenItem(id: 'pencilcase', emoji: '👝', name: 'පැන්සල් පෙට්ටිය', position: const Offset(0.25, 0.2)),
        HiddenItem(id: 'globe', emoji: '🌍', name: 'ගෝලය', position: const Offset(0.7, 0.3)),
        HiddenItem(id: 'lamp', emoji: '💡', name: 'ලාම්පුව', position: const Offset(0.8, 0.5)),
      ];
      _audioPromptPath = 'audio/fairy_finding_mission.mp3';
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _instructionText = isEn
          ? "Let's find the things hidden in the village 🌳"
          : (isTa
              ? "கிராமத்தில் மறைந்திருக்கும் பொருட்களைக் கண்டுபிடிப்போம் 🌳"
              : 'ගමේ හංගිලා ඇති දේ හොයමු 🌳');
      _items = [
        HiddenItem(id: 'boat', emoji: '⛵', name: 'බෝට්ටුව', position: const Offset(0.85, 0.8)),
        HiddenItem(id: 'bridge', emoji: '🌉', name: 'පාලම', position: const Offset(0.15, 0.7)),
        HiddenItem(id: 'jackfruit', emoji: '🍈', name: 'කොස්', position: const Offset(0.3, 0.8)),
        HiddenItem(id: 'crane', emoji: '🦢', name: 'කොකා', position: const Offset(0.7, 0.75)),
        HiddenItem(id: 'duck', emoji: '🦆', name: 'තාරාවා', position: const Offset(0.75, 0.4)),
        HiddenItem(id: 'bucket', emoji: '🪣', name: 'බාල්දිය', position: const Offset(0.4, 0.65)),
      ];
      _audioPromptPath = 'audio/fairy_finding_mission.mp3';
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      _instructionText = isEn
          ? "Let's find the things hidden in the market 🏪"
          : (isTa
              ? "சந்தையில் மறைந்திருக்கும் பொருட்களைக் கண்டுபிடிப்போம் 🏪"
              : 'කඩේ හංගිලා ඇති දේ හොයමු 🏪');
      _items = [
        HiddenItem(id: 'fish', emoji: '🐟', name: 'මාළු', position: const Offset(0.2, 0.75)),
        HiddenItem(id: 'scale', emoji: '⚖️', name: 'තරාදිය', position: const Offset(0.5, 0.3)),
        HiddenItem(id: 'money', emoji: '🪙', name: 'සල්ලි', position: const Offset(0.8, 0.5)),
        HiddenItem(id: 'papaya', emoji: '🥭', name: 'පැපොල්', position: const Offset(0.85, 0.8)),
        HiddenItem(id: 'greens', emoji: '🥬', name: 'පළා මිටිය', position: const Offset(0.4, 0.55)),
      ];
      _audioPromptPath = 'audio/fairy_finding_mission.mp3';
    } else {
      _instructionText = isEn
          ? "Let's find the things hidden in the room 🏠"
          : (isTa
              ? "அறையில் மறைந்திருக்கும் பொருட்களைக் கண்டுபிடிப்போம் 🏠"
              : 'කාමරේ හංගිලා ඇති දේ හොයමු 🏠');
      _items = [
        HiddenItem(id: 'rabbit', emoji: '🐇', name: 'හාවා', position: const Offset(0.75, 0.15)),
        HiddenItem(id: 'car', emoji: '🚗', name: 'නිල් කාරය', position: const Offset(0.25, 0.7)),
        HiddenItem(id: 'calendar', emoji: '🗓️', name: 'දින දර්ශනය', position: const Offset(0.15, 0.4)),
        HiddenItem(id: 'books', emoji: '📚', name: 'පොත්', position: const Offset(0.75, 0.3)),
        HiddenItem(id: 'pen', emoji: '✏️', name: 'පෑන', position: const Offset(0.5, 0.55)),
      ];
      _audioPromptPath = 'audio/fairy_find_home_start.mp3';
    }
  }

  void _handleTap(int index) {
    if (_items[index].isFound) return;

    _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));
    setState(() {
      _items[index].isFound = true;
    });
    
    _completeFound(index);
  }

  void _completeFound(int index) {
    int foundCount = _items.where((item) => item.isFound).length;
    widget.onProgress(foundCount / _items.length);

    if (foundCount >= _items.length) {
      final isHome = widget.mission.themeId != 'THEME_SCHOOL' &&
          widget.mission.themeId != 'THEME_VILLAGE' &&
          widget.mission.themeId != 'THEME_MARKET';
          
      if (isHome) {
        widget.playFairyAudio?.call('audio/fairy_find_home_end.mp3');
      } else {
        _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
      }

      Future.delayed(Duration(milliseconds: isHome ? 3000 : 1000), () {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.white.withOpacity(0.4),
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () {
              final nextMission = MissionModel()
                ..missionId = 'M_DEMO_005'
                ..themeId = widget.mission.themeId
                ..activityType = 'drawing_game';

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
              );
            },
          ),
        );
      });
    }
  }

  // Soft Cute colors
  Color get _bgColor {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL': return const Color(0xFFE3F2FD);
      case 'THEME_MARKET': return const Color(0xFFFFF3E0);
      case 'THEME_VILLAGE': return const Color(0xFFE8F5E9);
      default: return const Color(0xFFFFFDF7);
    }
  }

  Color get _borderColor {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL': return const Color(0xFF90CAF9);
      case 'THEME_MARKET': return const Color(0xFFFFCC80);
      case 'THEME_VILLAGE': return const Color(0xFFA5D6A7);
      default: return const Color(0xFFFFE082);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Stack(
        children: [
          // Cute Solid Pastel Background
          Positioned.fill(
            child: Container(color: _bgColor),
          ),
          
          // Subtle decorative floating shapes (clouds/stars)
          Positioned(top: 50, left: 20, child: Text('☁️', style: TextStyle(fontSize: 60, color: Colors.white.withOpacity(0.5)))),
          Positioned(bottom: 150, right: 30, child: Text('☁️', style: TextStyle(fontSize: 80, color: Colors.white.withOpacity(0.5)))),
          Positioned(top: 200, right: 40, child: Text('✨', style: TextStyle(fontSize: 40, color: _borderColor))),
          Positioned(bottom: 200, left: 40, child: Text('✨', style: TextStyle(fontSize: 30, color: _borderColor))),

          // The hidden items
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: _items.asMap().entries.map((entry) {
                  int index = entry.key;
                  HiddenItem item = entry.value;

                  return Positioned(
                    left: item.position.dx * constraints.maxWidth - 40,
                    top: item.position.dy * constraints.maxHeight - 40,
                    child: GestureDetector(
                      onTap: () => _handleTap(index),
                      child: AnimatedScale(
                        scale: item.isFound ? 1.5 : 1.0,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.elasticOut,
                        child: AnimatedOpacity(
                          opacity: item.isFound ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 400),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              shape: BoxShape.circle,
                              border: Border.all(color: _borderColor, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: _borderColor.withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.emoji,
                              style: const TextStyle(fontSize: 40),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          // Instruction card at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MissionInstructionCard(
              themeId: widget.mission.themeId,
              text: _instructionText,
              onPlayAudio: () => _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath)),
            ),
          ),

          // Progress Counter
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _borderColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: _borderColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  '${_items.where((i) => i.isFound).length} / ${_items.length}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _borderColor.withOpacity(0.8).withAlpha(255), // Darken slightly
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
