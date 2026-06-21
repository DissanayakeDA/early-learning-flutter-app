import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../../theme_map/screens/theme_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';

// ─────────────────────────────────────────────────────────────
// Sharing item data
// ─────────────────────────────────────────────────────────────
class _ShareItem {
  final String emoji;
  final String label;
  const _ShareItem(this.emoji, this.label);
}

class SharingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SharingMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<SharingMissionWidget> createState() => _SharingMissionWidgetState();
}

class _SharingMissionWidgetState extends State<SharingMissionWidget>
    with TickerProviderStateMixin {
  late List<_ShareItem> _items;
  late String _recipientEmoji;
  late String _recipientLabel;
  late String _instructionText;
  late String _audioPromptPath;

  final Set<String> _sharedItems = {};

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
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sfxPlayer.play(AssetSource(_audioPromptPath));
    });
  }

  void _initThemeData() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _items = const [
          _ShareItem('✏️', 'පැන්සල'),
          _ShareItem('📏', 'රූල'),
          _ShareItem('🖊️', 'පෑන'),
        ];
        _recipientEmoji = '👧';
        _recipientLabel = 'යාළුවා';
        _instructionText = 'යාළුවාට ඉගෙනගන්න ඕනේ දේවල් තෑගි දෙමු';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_VILLAGE':
        _items = const [
          _ShareItem('🌾', 'වී'),
          _ShareItem('🥥', 'පොල්'),
          _ShareItem('🍌', 'කෙසෙල්'),
        ];
        _recipientEmoji = '👵';
        _recipientLabel = 'ආච්චි අම්මා';
        _instructionText = 'ආච්චි අම්මාට අස්වැන්න දෙමු. ඇදගෙන ගිහිල්ලා දෙන්න';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_MARKET':
        _items = const [
          _ShareItem('🍎', 'ඇපල්'),
          _ShareItem('🥕', 'කැරට්'),
          _ShareItem('🐟', 'මාළු'),
        ];
        _recipientEmoji = '🧑';
        _recipientLabel = 'ගනුදෙනුකරු';
        _instructionText = 'ගනුදෙනුකරුට භාණ්ඩ දෙමු 🏪\nඇදගෙන ගිහිල්ලා දෙන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      default: // HOME
        _items = const [
          _ShareItem('🍚', 'බත'),
          _ShareItem('🍎', 'ඇපල්'),
          _ShareItem('🍰', 'කේක්'),
        ];
        _recipientEmoji = '👨‍👩‍👧';
        _recipientLabel = 'පවුල';
        _instructionText = 'පවුලට කෑම බෙදාදෙමු 🏠\nඇදගෙන ගිහිල්ලා දෙන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
    }
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _onItemShared(String emoji) {
    setState(() {
      _sharedItems.add(emoji);
    });
    _sfxPlayer.play(AssetSource('audio/correct.mp3'));

    final progress = _sharedItems.length / _items.length;
    widget.onProgress(progress);

    if (_sharedItems.length == _items.length) {
      _successCtrl.forward();
      Future.delayed(const Duration(milliseconds: 600), () async {
        if (!mounted) return;
        // Unlock next theme on drawing_game completion (since sharing is last)
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () async {
              // Complete the world — unlock next
              final prefs = await SharedPreferences.getInstance();
              int currentUnlocked = prefs.getInt('unlockedThemeCount') ?? 1;
              int completedThemeIndex = 0;
              if (widget.mission.themeId == 'THEME_HOME') {
                completedThemeIndex = 0;
              } else if (widget.mission.themeId == 'THEME_SCHOOL') {
                completedThemeIndex = 1;
              } else if (widget.mission.themeId == 'THEME_VILLAGE') {
                completedThemeIndex = 2;
              } else if (widget.mission.themeId == 'THEME_MARKET') {
                completedThemeIndex = 3;
              }
              if (completedThemeIndex == currentUnlocked - 1) {
                await prefs.setInt(
                    'unlockedThemeCount', currentUnlocked + 1);
              }
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ThemeMapScreen()),
                (route) => route.isFirst,
              );
            },
          ),
        );
      });
    }
  }

  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1A237E), const Color(0xFF0288D1)],
          targetBg: const Color(0xFF0D47A1),
          targetBorder: Colors.cyanAccent,
          targetGlow: Colors.cyanAccent,
          draggableBg: Colors.white,
          draggableBorder: Colors.cyanAccent,
          draggableShadow: Colors.cyanAccent,
          sharedBorder: Colors.yellowAccent,
          labelColor: Colors.white,
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgGradient: [const Color(0xFFBF360C), const Color(0xFFFF8F00)],
          targetBg: const Color(0xFFE65100),
          targetBorder: Colors.orangeAccent,
          targetGlow: Colors.orange,
          draggableBg: const Color(0xFFFFF8F0),
          draggableBorder: Colors.orange,
          draggableShadow: Colors.orange,
          sharedBorder: Colors.greenAccent,
          labelColor: Colors.white,
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1B5E20), const Color(0xFF388E3C)],
          targetBg: Colors.teal.shade800,
          targetBorder: Colors.greenAccent,
          targetGlow: Colors.greenAccent,
          draggableBg: Colors.white,
          draggableBorder: Colors.greenAccent,
          draggableShadow: Colors.greenAccent,
          sharedBorder: Colors.white,
          labelColor: Colors.white,
        );
      default:
        return _ThemeColors(
          bgGradient: [const Color(0xFFFFF8DC), const Color(0xFFFFE082)],
          targetBg: const Color(0xFFFFB300),
          targetBorder: Colors.orange,
          targetGlow: const Color(0xFFFFB300),
          draggableBg: Colors.white,
          draggableBorder: const Color(0xFFFFB300),
          draggableShadow: const Color(0xFFFFB300),
          sharedBorder: Colors.greenAccent,
          labelColor: const Color(0xFF5D4037),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final isCompleted = _sharedItems.length == _items.length;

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

          if (isCompleted)
            Expanded(
              child: Center(
                child: ScaleTransition(
                  scale: _successAnim,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🎉',
                          style: TextStyle(fontSize: 80)),
                      const SizedBox(height: 12),
                      Text(
                        'ඉතා හොඳයි!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 6)
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            // ── Recipient drop zone (center)
            Expanded(
              flex: 3,
              child: Transform.translate(
                offset: const Offset(0, -50),
                child: Center(
                  child: DragTarget<String>(
                    onWillAcceptWithDetails: (d) =>
                        !_sharedItems.contains(d.data),
                    onAcceptWithDetails: (d) => _onItemShared(d.data),
                    builder: (ctx, candidateData, rejectedData) {
                      final isHovered = candidateData.isNotEmpty;
                      return AnimatedScale(
                        scale: isHovered ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: isHovered
                                ? Colors.white.withValues(alpha: 0.9)
                                : c.draggableBg.withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: c.targetBorder,
                              width: isHovered ? 6.0 : 4.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: c.targetBorder.withValues(alpha: 0.5),
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: c.targetGlow.withValues(
                                    alpha: isHovered ? 0.7 : 0.35),
                                blurRadius: isHovered ? 30 : 16,
                                spreadRadius: isHovered ? 8 : 4,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _recipientEmoji,
                                style: const TextStyle(fontSize: 56),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _recipientLabel,
                                style: TextStyle(
                                  color: c.labelColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              // Received items
                              if (_sharedItems.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: _sharedItems.map((e) {
                                      return Text(e,
                                          style: const TextStyle(fontSize: 18));
                                    }).toList(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // ── Draggable items row
            Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: c.draggableBorder,
                    width: 6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.draggableBorder.withValues(alpha: 0.5),
                      offset: const Offset(0, 8),
                    ),
                    const BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _items.map((item) {
                    final isShared = _sharedItems.contains(item.emoji);
                    if (isShared) {
                      return SizedBox(
                        width: 88,
                        height: 100,
                        child: Center(
                          child: Icon(Icons.check_circle_rounded,
                              color: Colors.green.withValues(alpha: 0.6),
                              size: 48),
                        ),
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Draggable<String>(
                          data: item.emoji,
                          onDraggableCanceled: (_, __) =>
                              _sfxPlayer.play(AssetSource('audio/tap.mp3')),
                          feedback: Material(
                            color: Colors.transparent,
                            child: Text(item.emoji,
                                style: const TextStyle(
                                    fontSize: 72, fontFamily: 'Roboto')),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: Text(item.emoji,
                                style: const TextStyle(
                                    fontSize: 56, fontFamily: 'Roboto')),
                          ),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: c.draggableBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: c.draggableBorder, width: 4.0),
                              boxShadow: [
                                BoxShadow(
                                  color: c.draggableShadow
                                      .withValues(alpha: 0.5),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 4),
                                ),
                                const BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3)),
                              ],
                            ),
                            child: Center(
                              child: Text(item.emoji,
                                  style: const TextStyle(
                                      fontSize: 44, fontFamily: 'Roboto')),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: c.labelColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ThemeColors {
  final List<Color> bgGradient;
  final Color targetBg;
  final Color targetBorder;
  final Color targetGlow;
  final Color draggableBg;
  final Color draggableBorder;
  final Color draggableShadow;
  final Color sharedBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.bgGradient,
    required this.targetBg,
    required this.targetBorder,
    required this.targetGlow,
    required this.draggableBg,
    required this.draggableBorder,
    required this.draggableShadow,
    required this.sharedBorder,
    required this.labelColor,
  });
}
