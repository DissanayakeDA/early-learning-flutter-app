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
class _SortItem {
  final String id;
  final String emoji;
  final String targetId;
  const _SortItem(this.id, this.emoji, this.targetId);
}

class _SortTarget {
  final String id;
  final String label;
  final String emoji;
  const _SortTarget(this.id, this.label, this.emoji);
}

class SortingMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SortingMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<SortingMissionWidget> createState() => _SortingMissionWidgetState();
}

class _SortingMissionWidgetState extends ConsumerState<SortingMissionWidget>
    with TickerProviderStateMixin {
  late List<_SortItem> _items;
  late List<_SortTarget> _targets;
  late String _audioPromptPath;
  late String _instructionText;
  late String _nextMissionType;

  late List<_SortItem> _remainingItems;
  late Map<String, int> _targetCounts;
  late Map<String, int> _currentPlacements;
  int _correctPlacements = 0;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _playPrompt();
    });
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    _instructionText = isEn 
        ? "Let's put matching things in matching places, drag to select."
        : (isTa 
            ? "பொருத்தமான பொருட்களை பொருத்தமான இடத்தில் வைப்போம், இழுத்துத் தேர்ந்தெடுக்கவும்." 
            : "ගැලපෙන දේවල් ගැලපෙන තැනට දාමු, ඇදගෙන ගිහින් තෝරන්න.");

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _targets = const [
          _SortTarget('pencilcase', 'පෙන්සල් පෙට්ටිය', '👝'),
          _SortTarget('bag', 'පොත් බෑගය', '🎒'),
          _SortTarget('board', 'කලු ලෑල්ල', '🏫'),
          _SortTarget('desk', 'මේසය', '🪑'),
        ];
        _items = const [
          _SortItem('pencil', '✏️', 'pencilcase'),
          _SortItem('book', '📚', 'bag'),
          _SortItem('chalk', '🖌️', 'board'),
          _SortItem('student', '🧑‍🎓', 'desk'),
        ];
        _audioPromptPath = 'audio/fairy_sort_school.mp3';
        _nextMissionType = 'listening_game';
        break;

      case 'THEME_MARKET':
        _targets = const [
          _SortTarget('fruit_basket', 'පළතුරු කූඩය', '🧺'),
          _SortTarget('veg_basket', 'එළවළු කූඩය', '🛒'),
        ];
        _items = const [
          _SortItem('apple', '🍎', 'fruit_basket'),
          _SortItem('banana', '🍌', 'fruit_basket'),
          _SortItem('mango', '🥭', 'fruit_basket'),
          _SortItem('carrot', '🥕', 'veg_basket'),
          _SortItem('pumpkin', '🎃', 'veg_basket'),
          _SortItem('cabbage', '🥬', 'veg_basket'),
        ];
        _audioPromptPath = 'audio/fairy_sort_market.mp3';
        _nextMissionType = 'finding_game';
        break;

      case 'THEME_VILLAGE':
        _targets = const [
          _SortTarget('animals', 'සත්තු', '🐾'),
          _SortTarget('nature', 'පරිසරය', '🌿'),
          _SortTarget('home', 'ගෙදර', '🏘️'),
        ];
        _items = const [
          _SortItem('cow', '🐄', 'animals'),
          _SortItem('tree', '🌳', 'nature'),
          _SortItem('house', '🏠', 'home'),
          _SortItem('flower', '🌸', 'nature'),
          _SortItem('chicken', '🐔', 'animals'),
          _SortItem('well', '🪣', 'home'),
        ];
        _audioPromptPath = 'audio/fairy_sort_village.mp3';
        _nextMissionType = 'listening_game';
        break;

      default: // THEME_HOME
        _targets = const [
          _SortTarget('fruitbowl', 'පලතුරු බඳුන', '🥣'),
          _SortTarget('table', 'කෑම මේසය', '🍽️'),
          _SortTarget('bookshelf', 'පොත් රාක්කය', '🗄️'),
          _SortTarget('toybox', 'සෙල්ලම් පෙට්ටිය', '📦'),
        ];
        _items = const [
          _SortItem('apple', '🍎', 'fruitbowl'),
          _SortItem('plate', '🍽️', 'table'),
          _SortItem('book', '📚', 'bookshelf'),
          _SortItem('toy', '🚗', 'toybox'),
        ];
        _audioPromptPath = 'audio/fairy_sort_home.mp3';
        _nextMissionType = 'listening_game';
    }

    _remainingItems = List.from(_items)..shuffle();
    _targetCounts = {};
    _currentPlacements = {};
    for (var target in _targets) {
      _targetCounts[target.id] = _items.where((i) => i.targetId == target.id).length;
      _currentPlacements[target.id] = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = ref.watch(languageControllerProvider).languageCode;
    _initThemeData(langCode);
  }

  @override
  void dispose() {
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _playPrompt() {
    _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath));
  }

  void _onItemDropped(_SortItem item, String targetId) {
    if (item.targetId == targetId) {
      // Correct match
      _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));
      setState(() {
        _remainingItems.remove(item);
        _currentPlacements[targetId] = _currentPlacements[targetId]! + 1;
        _correctPlacements++;
        widget.onProgress(_correctPlacements / _items.length);
      });

      if (_correctPlacements == _items.length) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
          showDialog(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.white.withOpacity(0.4),
            builder: (_) => FeedbackPopup(
              isSuccess: true,
              onAction: () {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_003'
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
        });
      }
    } else {
      // Wrong match
      _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3'));
      widget.onError?.call();
    }
  }

  // ─────────────────────────────────────────────
  // Theme colors (Soft, Cute, Cartoon style)
  // ─────────────────────────────────────────────
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF64B5F6), // Soft Blue
          itemBg: const Color(0xFFE3F2FD),
          itemBorder: const Color(0xFF90CAF9),
          targetBg: const Color(0xFFBBDEFB),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFB74D), // Soft Orange
          itemBg: const Color(0xFFFFF3E0),
          itemBorder: const Color(0xFFFFCC80),
          targetBg: const Color(0xFFFFE0B2),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF81C784), // Soft Green
          itemBg: const Color(0xFFE8F5E9),
          itemBorder: const Color(0xFFA5D6A7),
          targetBg: const Color(0xFFC8E6C9),
        );
      default: // THEME_HOME
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFD54F), // Soft Yellow
          itemBg: const Color(0xFFFFFDF7),
          itemBorder: const Color(0xFFFFE082),
          targetBg: const Color(0xFFFFECB3),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();

    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: _playPrompt,
          ),
          
          const SizedBox(height: 16),

          // Drop Targets Area
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.count(
                crossAxisCount: _targets.length > 2 ? 2 : 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: _targets.length > 2 ? 1.1 : 1.3,
                physics: const NeverScrollableScrollPhysics(),
                children: _targets.map((target) {
                  return DragTarget<_SortItem>(
                    onWillAcceptWithDetails: (_) => true,
                    onAcceptWithDetails: (details) => _onItemDropped(details.data, target.id),
                    builder: (context, candidateData, rejectedData) {
                      final isHovered = candidateData.isNotEmpty;
                      final isComplete = _currentPlacements[target.id] == _targetCounts[target.id];

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isHovered ? c.targetBg.withOpacity(0.8) : c.panelBg,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isHovered ? c.panelBorder : c.itemBorder,
                            width: isHovered ? 6 : 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: c.itemBorder.withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              target.emoji,
                              style: const TextStyle(fontSize: 48),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.targetBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                target.label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87.withOpacity(0.7),
                                ),
                              ),
                            ),
                            if (isComplete)
                              const Padding(
                                padding: EdgeInsets.only(top: 8.0),
                                child: Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
          ),

          // Draggable Items Tray
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              padding: const EdgeInsets.all(20),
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
              child: Center(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: _remainingItems.map((item) {
                      return Draggable<_SortItem>(
                        data: item,
                        feedback: Material(
                          color: Colors.transparent,
                          child: Transform.scale(
                            scale: 1.2,
                            child: _buildDraggableItem(item, c, isDragging: true),
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: _buildDraggableItem(item, c, isDragging: false),
                        ),
                        child: _buildDraggableItem(item, c, isDragging: false),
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

  Widget _buildDraggableItem(_SortItem item, _ThemeColors c, {required bool isDragging}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 76,
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDragging ? c.panelBorder : c.itemBorder,
          width: 4,
        ),
        boxShadow: isDragging
            ? [
                BoxShadow(
                  color: c.panelBorder.withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 4,
                )
              ]
            : [
                BoxShadow(
                  color: c.itemBorder.withOpacity(0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
      ),
      child: FittedBox(
        child: Text(
          item.emoji,
          style: const TextStyle(fontSize: 42),
        ),
      ),
    );
  }
}

class _ThemeColors {
  final Color panelBg;
  final Color panelBorder;
  final Color itemBg;
  final Color itemBorder;
  final Color targetBg;

  const _ThemeColors({
    required this.panelBg,
    required this.panelBorder,
    required this.itemBg,
    required this.itemBorder,
    required this.targetBg,
  });
}
