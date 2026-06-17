import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

// ─────────────────────────────────────────────
// Theme-specific item data
// ─────────────────────────────────────────────
class _CountItem {
  final String emoji;
  final String label;
  const _CountItem(this.emoji, this.label);
}

class CountingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const CountingMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<CountingMissionWidget> createState() => _CountingMissionWidgetState();
}

class _CountingMissionWidgetState extends State<CountingMissionWidget>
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

  final Map<int, String> _sinhalaNumbers = {
    1: 'එකයි',
    2: 'දෙකයි',
    3: 'තුනයි',
    4: 'හතරයි',
    5: 'පහයි',
    6: 'හයයි',
    7: 'හතයි',
    8: 'අටයි',
    9: 'නවයි',
    10: 'දහයයි',
  };

  @override
  void initState() {
    super.initState();
    _initThemeData();
    _selectedItems = List.generate(_totalItems, (_) => false);
    _bounceControllers = List.generate(
      _totalItems,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );
    _bounceAnims = _bounceControllers.map((ctrl) {
      return Tween<double>(begin: 1.0, end: 1.25).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.elasticOut),
      );
    }).toList();

    // Auto-play voice prompt after short delay
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _playPrompt();
    });
  }

  void _initThemeData() {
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
        _instructionText = 'පන්තියේ ළමයි ගණන් කරමු 🏫\nළමයි ඔබලා ගණන් කරන්න!';
        _nextMissionType = 'sorting_game';
        break;
      case 'THEME_MARKET':
        _targetCount = 4;
        _totalItems = 5;
        _items = const [
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
          _CountItem('🍎', 'ඇපල්'),
        ];
        _audioPromptPath = 'audio/fairy_count_market.mp3';
        _instructionText = 'ගොවිපොළේ ඇපල් ගණන් කරමු 🏪\nඇපල් ඔබලා ගණන් කරන්න!';
        _nextMissionType = 'sorting_game';
        break;
      case 'THEME_VILLAGE':
        _targetCount = 4;
        _totalItems = 5;
        _items = const [
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
          _CountItem('🏡', 'ගෙවල්'),
        ];
        _audioPromptPath = 'audio/fairy_count_village.mp3';
        _instructionText = 'ගමේ ගෙවල් ගණන් කරමු 🌳\nගෙවල් ඔබලා ගණන් කරන්න!';
        _nextMissionType = 'sorting_game';
        break;
      default: // THEME_HOME
        _targetCount = 3;
        _totalItems = 4;
        _items = const [
          _CountItem('🖼️', 'පින්තූර'),
          _CountItem('🖼️', 'පින්තූර'),
          _CountItem('🖼️', 'පින්තූර'),
          _CountItem('🖼️', 'පින්තූර'),
        ];
        _audioPromptPath = 'audio/fairy_count_mission.mp3';
        _instructionText = 'ගෙදර පින්තූර ගණන් කරමු 🏠\nපින්තූර ඔබලා ගණන් කරන්න!';
        _nextMissionType = 'sorting_game';
    }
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
    _sfxPlayer.play(AssetSource(_audioPromptPath));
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
    _sfxPlayer.play(AssetSource('audio/tap.mp3'));

    double currentProgress = (selectedCount / _targetCount).clamp(0.0, 1.0);
    widget.onProgress(currentProgress);

    // Auto-submit when the target count is reached
    if (selectedCount == _targetCount) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          _checkAnswer();
        }
      });
    }
  }

  void _checkAnswer() {
    final selectedCount = _selectedItems.where((s) => s).length;

    if (selectedCount == _targetCount) {
      _sfxPlayer.play(AssetSource('audio/correct.mp3'));
      widget.onProgress(1.0);

      showDialog(
        context: context,
        barrierDismissible: false,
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
      _sfxPlayer.play(AssetSource('audio/wrong.mp3'));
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
  // Theme colors & BG
  // ─────────────────────────────────────────────
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgStart: const Color(0xFF1A237E),
          bgEnd: const Color(0xFF0288D1),
          panelBg: const Color(0xFF263238).withValues(alpha: 0.88),
          panelBorder: const Color(0xFF00BCD4),
          itemBg: const Color(0xFF0D47A1),
          itemBorder: Colors.cyanAccent,
          itemSelectedBg: Colors.yellowAccent,
          itemSelectedBorder: Colors.amberAccent,
          itemLabelColor: Colors.white,
          itemSelectedLabelColor: const Color(0xFF0D47A1),
          confirmGradient: [Colors.cyan, Colors.blue.shade700],
          confirmShadow: Colors.blue.shade700,
          bgImagePath: 'assets/images/school_count_kids_4.png',
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgStart: const Color(0xFFE65100),
          bgEnd: const Color(0xFFFF8F00),
          panelBg: const Color(0xFFFFF3E0).withValues(alpha: 0.95),
          panelBorder: Colors.orangeAccent,
          itemBg: const Color(0xFFFFE0B2),
          itemBorder: Colors.deepOrange,
          itemSelectedBg: Colors.deepOrangeAccent,
          itemSelectedBorder: Colors.orange,
          itemLabelColor: Colors.deepOrange.shade700,
          itemSelectedLabelColor: Colors.white,
          confirmGradient: [Colors.orange, Colors.deepOrange],
          confirmShadow: Colors.deepOrange,
          bgImagePath: 'assets/images/market_count_fruits_4.png',
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgStart: const Color(0xFF1B5E20),
          bgEnd: const Color(0xFF388E3C),
          panelBg: Colors.black.withValues(alpha: 0.75),
          panelBorder: Colors.greenAccent,
          itemBg: Colors.teal.shade800,
          itemBorder: Colors.greenAccent.shade700,
          itemSelectedBg: Colors.greenAccent.shade400,
          itemSelectedBorder: Colors.white,
          itemLabelColor: Colors.greenAccent.shade100,
          itemSelectedLabelColor: Colors.black87,
          confirmGradient: [Colors.greenAccent, Colors.teal.shade700],
          confirmShadow: Colors.teal.shade700,
          bgImagePath: 'assets/images/village_counting_bg.png',
        );
      default: // THEME_HOME
        return _ThemeColors(
          bgStart: const Color(0xFFFFF8DC),
          bgEnd: const Color(0xFFFFE082),
          panelBg: Colors.white.withValues(alpha: 0.88),
          panelBorder: const Color(0xFFFFB300),
          itemBg: Colors.amber.shade50,
          itemBorder: const Color(0xFF8D6E63),
          itemSelectedBg: const Color(0xFFFFB300),
          itemSelectedBorder: Colors.white,
          itemLabelColor: const Color(0xFF5D4037),
          itemSelectedLabelColor: Colors.white,
          confirmGradient: [const Color(0xFFFFB74D), const Color(0xFFE65100)],
          confirmShadow: const Color(0xFFE65100),
          bgImagePath: 'assets/images/playroom_4_paintings.png',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final selectedCount = _selectedItems.where((s) => s).length;
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    final isDark = isSchool || isVillage;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(c.bgImagePath),
          fit: BoxFit.cover,
          alignment: isMarket ? const Alignment(0, 0.4) : Alignment.center,
        ),
      ),
      child: Column(
        children: [
          // ── Gradient overlay at top (for readability)
          Container(
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [c.bgStart.withValues(alpha: 0.6), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ── INSTRUCTION CARD
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: _playPrompt,
          ),

          const Spacer(),

          // ── COUNTING ITEMS PANEL (frosted glass bottom panel)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(
                  color: c.panelBg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(40)),
                  border: Border(
                    top: BorderSide(color: c.panelBorder, width: 2.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.panelBorder.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Count progress indicator
                    _buildCountProgress(selectedCount, isDark, c),
                    const SizedBox(height: 12),

                    // Item grid
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: List.generate(_totalItems, (index) {
                        return _buildItemTile(index, c, isDark);
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountProgress(int count, bool isDark, _ThemeColors c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...List.generate(_targetCount, (i) {
          final filled = i < count;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: filled ? 44 : 36,
            height: filled ? 44 : 36,
            decoration: BoxDecoration(
              color: filled ? c.itemSelectedBg : c.itemBg.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: filled ? c.itemSelectedBorder : c.itemBorder.withValues(alpha: 0.5),
                width: filled ? 3 : 1.5,
              ),
              boxShadow: filled
                  ? [
                      BoxShadow(
                        color: c.itemSelectedBg.withValues(alpha: 0.5),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                filled ? '${i + 1}' : '',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: filled ? c.itemSelectedLabelColor : Colors.transparent,
                ),
              ),
            ),
          );
        }),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: c.itemBg.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.panelBorder.withValues(alpha: 0.6), width: 1.5),
          ),
          child: Text(
            _sinhalaNumbers[count] ?? '$count',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : c.itemBorder,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemTile(int index, _ThemeColors c, bool isDark) {
    final isSelected = _selectedItems[index];
    final item = _items[index];

    return GestureDetector(
      onTap: () => _toggleItem(index),
      child: AnimatedBuilder(
        animation: _bounceAnims[index],
        builder: (context, child) {
          return Transform.scale(
            scale: isSelected ? _bounceAnims[index].value : 1.0,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: isSelected ? c.itemSelectedBg : c.itemBg,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? c.itemSelectedBorder : c.itemBorder,
              width: isSelected ? 4.0 : 3.0,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: c.itemSelectedBg.withValues(alpha: 0.6),
                  blurRadius: 16,
                  spreadRadius: 4,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Center(
            child: isSelected
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: c.itemSelectedLabelColor,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Icon(Icons.star_rounded,
                          color: Colors.white, size: 24),
                    ],
                  )
                : Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 54),
                  ),
          ),
        ),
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
  final List<Color> confirmGradient;
  final Color confirmShadow;
  final String bgImagePath;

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
    required this.confirmGradient,
    required this.confirmShadow,
    required this.bgImagePath,
  });
}
