import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/assets/app_assets.dart';

// ─────────────────────────────────────────────
// Theme-specific item data
// ─────────────────────────────────────────────
class _CountItem {
  final String emoji;
  final String label;
  const _CountItem(this.emoji, this.label);
}

class CountingMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const CountingMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  ConsumerState<CountingMissionWidget> createState() => _CountingMissionWidgetState();
}

class _CountingMissionWidgetState extends ConsumerState<CountingMissionWidget>
    with TickerProviderStateMixin {
  late int _targetCount;
  late int _totalItems;
  late List<_CountItem> _items;
  late String _audioPromptPath;
  late String _instructionText;
  late String _nextMissionType;

  late List<bool> _selectedItems;
  late List<AnimationController> _bounceControllers;
  late List<Animation<double>> _bounceAnims;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    // Auto-play voice prompt after short delay
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _playPrompt();
    });
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _targetCount = 3;
        _totalItems = 4;
        _items = const [
          _CountItem('🧒', 'ළමයි'),
          _CountItem('🧒', 'ළමයි'),
          _CountItem('🧒', 'ළමයි'),
          _CountItem('🧒', 'ළමයි'),
        ];
        _audioPromptPath = 'audio/fairy_count_school.mp3';
        _instructionText = isEn 
            ? "Let's count the kids in the classroom! 🏫\nTap the kids to count!"
            : (isTa 
                ? "பள்ளிக்கூடத்தில் குழந்தைகள் எண்ணுவோம் 🏫\nமுதலில் தொடராலா எண்ணுங்கள்!" 
                : "පන්තියේ ළමයි ගණන් කරමු 🏫\nළමයි ඔබලා ගණන් කරන්න!");
        _nextMissionType = 'sorting_game';
        break;
      case 'THEME_MARKET':
        _targetCount = 4;
        _totalItems = 4;
        _items = const [
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
        ];
        _audioPromptPath = 'audio/fairy_count_market.mp3';
        _instructionText = isEn 
            ? "Let's count the apples in the market! 🏪\nTap the apples to count!"
            : (isTa 
                ? "பண்ணையில் இருக்கும் ஆப்பிள் பழங்களை எண்ணலாம் 🏪\nநன்றாக பார்த்து பதில் சொல்லுங்கள்!" 
                : "පොළේ තියෙන ඇපල් ගෙඩි ගණන් කරමු 🏪\nහරි උත්තරේ තෝරන්න!");
        _nextMissionType = 'sorting_game';
        break;
      case 'THEME_VILLAGE':
        _targetCount = 4;
        _totalItems = 4;
        _items = const [
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
        ];
        _audioPromptPath = 'audio/fairy_count_village.mp3';
        _instructionText = isEn 
            ? "Let's count the houses in the village! 🌳\nTap the houses to count!"
            : (isTa 
                ? "கிராமத்தின் வீடுகளை எண்ணலாம் 🌳\nசரியாக எண்ணி முதலில் பார்க்கலாம்!" 
                : "ගමේ ගෙවල් ගණන් කරමු 🌳\nහරියට ගණන් කරලා පහලින් තෝරන්න!");
        _nextMissionType = 'sorting_game';
        break;
      default: // THEME_HOME
        _targetCount = 3;
        _totalItems = 4;
        _items = const [
          _CountItem('🏠', 'පින්තූර'),
          _CountItem('🏠', 'පින්තූර'),
          _CountItem('🏠', 'පින්තූර'),
          _CountItem('🏠', 'පින්තූර'),
        ];
        _audioPromptPath = 'audio/fairy_count_mission.mp3';
        _instructionText = isEn 
            ? "Let's count the pictures at home! 🏠\nTap the pictures to count!"
            : (isTa 
                ? "வீட்டில் உள்ள படங்களை எண்ணுவோம்! 🏠\nபடங்களைத் தட்டி எண்ணுங்கள்!" 
                : "ගෙදර පින්තූර ගණන් කරමු 🏠\nපින්තූර ඔබලා ගණන් කරන්න!");
        _nextMissionType = 'sorting_game';
    }
  }

  void _setupControllers() {
    _selectedItems = List.generate(_totalItems, (_) => false);
    _bounceControllers = List.generate(
      _totalItems,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      ),
    );
    _bounceAnims = _bounceControllers.map((ctrl) {
      return Tween<double>(begin: 1.0, end: 1.3).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.elasticOut),
      );
    }).toList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = ref.watch(languageControllerProvider).languageCode;
    _initThemeData(langCode);
    _setupControllers();
  }

  @override
  void dispose() {
    for (var c in _bounceControllers) {
      c.dispose();
    }
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _playPrompt() {
    _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath));
  }

  void _toggleItem(int index) {
    if (_selectedItems[index]) return; // already tapped — don't uncount

    setState(() {
      _selectedItems[index] = true;
    });

    // Bounce animation
    _bounceControllers[index].forward(from: 0);

    final selectedCount = _selectedItems.where((s) => s).length;

    // Play tap sound
    _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3')); // Changed to a cute pop sound if available, otherwise fallback

    double currentProgress = (selectedCount / _targetCount).clamp(0.0, 1.0);
    widget.onProgress(currentProgress);

    // Auto-submit when the target count is reached
    if (selectedCount == _targetCount) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          _checkAnswer();
        }
      });
    }
  }

  void _checkAnswer() {
    final selectedCount = _selectedItems.where((s) => s).length;

    if (selectedCount == _targetCount) {
      _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
      widget.onProgress(1.0);

      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.white.withOpacity(0.4),
        builder: (_) => FeedbackPopup(
          isSuccess: true,
          onAction: () {
            final nextMission = MissionModel()
              ..missionId = 'M_DEMO_002'
              ..themeId = widget.mission.themeId
              ..activityType = _nextMissionType
              ..learningOutcomes = []
              ..evidenceTypes = [];

            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
            );
          },
        ),
      );
    } else {
      _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3'));
      setState(() {
        for (int i = 0; i < _totalItems; i++) {
          _selectedItems[i] = false;
        }
        widget.onProgress(0.0);
      });
      widget.onError?.call();
    }
  }

  // ─────────────────────────────────────────────
  // Theme colors & BG (Soft, Cute, Cartoon style)
  // ─────────────────────────────────────────────
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgStart: const Color(0xFFE3F2FD), // Baby Blue
          bgEnd: const Color(0xFFBBDEFB),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF64B5F6),
          itemBg: const Color(0xFF90CAF9),
          itemBorder: Colors.white,
          itemSelectedBg: const Color(0xFFFFF59D), // Soft Yellow
          itemSelectedBorder: Colors.white,
          itemLabelColor: const Color(0xFF1565C0),
          itemSelectedLabelColor: const Color(0xFFF57F17),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgStart: const Color(0xFFFFF3E0), // Pale Peach
          bgEnd: const Color(0xFFFFE0B2),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFB74D),
          itemBg: const Color(0xFFFFCC80),
          itemBorder: Colors.white,
          itemSelectedBg: const Color(0xFFA5D6A7), // Soft Green
          itemSelectedBorder: Colors.white,
          itemLabelColor: const Color(0xFFE65100),
          itemSelectedLabelColor: const Color(0xFF1B5E20),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgStart: const Color(0xFFE8F5E9), // Soft Mint Green
          bgEnd: const Color(0xFFC8E6C9),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF81C784),
          itemBg: const Color(0xFFA5D6A7),
          itemBorder: Colors.white,
          itemSelectedBg: const Color(0xFFFFF59D), // Soft Yellow
          itemSelectedBorder: Colors.white,
          itemLabelColor: const Color(0xFF2E7D32),
          itemSelectedLabelColor: const Color(0xFFF57F17),
        );
      default: // THEME_HOME
        return _ThemeColors(
          bgStart: const Color(0xFFFFFDF7), // Soft Cream/Yellow
          bgEnd: const Color(0xFFFFECB3),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFD54F),
          itemBg: const Color(0xFFFFE082),
          itemBorder: Colors.white,
          itemSelectedBg: const Color(0xFFF8BBD0), // Soft Pink
          itemSelectedBorder: Colors.white,
          itemLabelColor: const Color(0xFFFF8F00),
          itemSelectedLabelColor: const Color(0xFFC2185B),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final selectedCount = _selectedItems.where((s) => s).length;

    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          // Cute Fairy Instruction Banner
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: _playPrompt,
          ),
          
          const Spacer(),

          // Marshmallow style main panel
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.panelBg,
              borderRadius: BorderRadius.circular(40), // Very round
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top counters
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_targetCount, (index) {
                    bool isFilled = index < selectedCount;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isFilled ? c.itemSelectedBg : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isFilled ? c.itemSelectedBorder : c.panelBorder.withOpacity(0.5),
                          width: 3,
                        ),
                        boxShadow: isFilled
                            ? [
                                BoxShadow(
                                  color: c.itemSelectedBg.withOpacity(0.6),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 32),

                // Grid of cute bubbles
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: List.generate(_totalItems, (index) {
                    final isSelected = _selectedItems[index];
                    return GestureDetector(
                      onTap: () => _toggleItem(index),
                      child: ScaleTransition(
                        scale: _bounceAnims[index],
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutBack,
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: isSelected ? c.itemSelectedBg : c.itemBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? c.itemSelectedBorder : c.itemBorder,
                              width: 6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isSelected ? c.itemSelectedBg : c.itemBg).withOpacity(0.5),
                                blurRadius: 12,
                                spreadRadius: 2,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _items[index].emoji,
                            style: const TextStyle(fontSize: 42),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _ThemeColors {
  final Color bgStart;
  final Color bgEnd;
  final Color panelBg;
  final Color panelBorder;
  final Color itemBg;
  final Color itemBorder;
  final Color itemSelectedBg;
  final Color itemSelectedBorder;
  final Color itemLabelColor;
  final Color itemSelectedLabelColor;

  const _ThemeColors({
    required this.bgStart,
    required this.bgEnd,
    required this.panelBg,
    required this.panelBorder,
    required this.itemBg,
    required this.itemBorder,
    required this.itemSelectedBg,
    required this.itemSelectedBorder,
    required this.itemLabelColor,
    required this.itemSelectedLabelColor,
  });
}
