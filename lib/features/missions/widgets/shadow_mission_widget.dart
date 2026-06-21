import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';

// ─────────────────────────────────────────────────────────────
// Shadow Item Data
// ─────────────────────────────────────────────────────────────
class _ShadowItem {
  final String emoji;
  final String label;
  const _ShadowItem(this.emoji, this.label);
}

class ShadowMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const ShadowMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<ShadowMissionWidget> createState() => _ShadowMissionWidgetState();
}

class _ShadowMissionWidgetState extends State<ShadowMissionWidget>
    with TickerProviderStateMixin {
  late List<_ShadowItem> _items;
  late List<_ShadowItem> _shuffledDraggables;
  late List<_ShadowItem> _shuffledTargets;
  late Map<String, bool> _matched;
  late String _instructionText;
  late String _audioPromptPath;

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initThemeData();

    _shuffledDraggables = [..._items]..shuffle();
    _shuffledTargets = [..._items]..shuffle();
    _matched = {for (var item in _items) item.emoji: false};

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
          _ShadowItem('📚', 'පොත'),
          _ShadowItem('✏️', 'පෑන'),
          _ShadowItem('📐', 'ත්‍රිකෝණය'),
          _ShadowItem('🎒', 'ගෙදර'),
        ];
        break;
      case 'THEME_VILLAGE':
        _items = const [
          _ShadowItem('🏡', 'ගෙදර'),
          _ShadowItem('🌴', 'පොල්ගස'),
          _ShadowItem('🐓', 'කුකුළා'),
          _ShadowItem('🪣', 'බාල්දිය'),
        ];
        break;
      case 'THEME_MARKET':
        _items = const [
          _ShadowItem('🍎', 'ඇපල්'),
          _ShadowItem('🐟', 'මාළු'),
          _ShadowItem('⚖️', 'කිරිල්ල'),
          _ShadowItem('🛒', 'කූඩය'),
        ];
        break;
      default: // THEME_HOME
        _items = const [
          _ShadowItem('🛋️', 'සෝෆා'),
          _ShadowItem('🪑', 'පුටුව'),
          _ShadowItem('🛏️', 'ඇඳ'),
          _ShadowItem('🪴', 'පැළය'),
        ];
    }
    _instructionText = 'හරිම සෙවණැල්ල හොයාගමු. ඇදගෙන ගිහින් හරියට ගලපමු';
    _audioPromptPath = 'audio/fairy_lets_play.mp3';
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _onMatch(String emoji) {
    setState(() {
      _matched[emoji] = true;
    });
    _sfxPlayer.play(AssetSource('audio/correct.mp3'));

    final matchedCount = _matched.values.where((v) => v).length;
    widget.onProgress(matchedCount / _items.length);

    if (_matched.values.every((v) => v)) {
      _successCtrl.forward();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () {
              final nextMission = MissionModel()
                ..missionId = 'M_DEMO_008'
                ..themeId = widget.mission.themeId
                ..activityType = 'size_game'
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
  }

  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1A237E), const Color(0xFF0288D1)],
          draggableBg: Colors.white,
          draggableBorder: Colors.cyanAccent,
          targetBorder: Colors.white38,
          targetMatchedBorder: Colors.cyanAccent,
          matchedGlow: Colors.cyanAccent,
          labelColor: Colors.white,
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgGradient: [const Color(0xFFBF360C), const Color(0xFFFF8F00)],
          draggableBg: const Color(0xFFFFF8F0),
          draggableBorder: Colors.orange,
          targetBorder: Colors.white30,
          targetMatchedBorder: Colors.orange,
          matchedGlow: Colors.orange,
          labelColor: Colors.white,
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1B5E20), const Color(0xFF388E3C)],
          draggableBg: Colors.white,
          draggableBorder: Colors.greenAccent,
          targetBorder: Colors.white30,
          targetMatchedBorder: Colors.greenAccent,
          matchedGlow: Colors.greenAccent,
          labelColor: Colors.white,
        );
      default:
        return _ThemeColors(
          bgGradient: [const Color(0xFFFFF8DC), const Color(0xFFFFCC02)],
          draggableBg: Colors.white,
          draggableBorder: const Color(0xFFFFB300),
          targetBorder: Colors.black26,
          targetMatchedBorder: const Color(0xFFFFB300),
          matchedGlow: const Color(0xFFFFB300),
          labelColor: const Color(0xFF5D4037),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final isCompleted = _matched.values.every((v) => v);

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
                  child: const Text('🎉',
                      style: TextStyle(fontSize: 120)),
                ),
              ),
            )
          else
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -70),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.all(12.0),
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
                    children: [
                      // ── LEFT: Draggable colored items
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              'රූපය',
                              style: TextStyle(
                                color: c.labelColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            ..._shuffledDraggables.map((item) {
                              if (_matched[item.emoji]!) {
                                return SizedBox(
                                    height: 72,
                                    width: 72,
                                    child: Center(
                                      child: Icon(Icons.check_circle_rounded,
                                          color: Colors.green.withValues(alpha: 0.6),
                                          size: 40),
                                    ));
                              }
                              return Draggable<String>(
                                data: item.emoji,
                                onDraggableCanceled: (_, __) =>
                                    _sfxPlayer.play(AssetSource('audio/wrong.mp3')),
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
                                          fontSize: 60, fontFamily: 'Roboto')),
                                ),
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: c.draggableBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: c.draggableBorder, width: 3.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: c.draggableBorder
                                            .withValues(alpha: 0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(item.emoji,
                                        style: const TextStyle(
                                            fontSize: 38, fontFamily: 'Roboto')),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      // ── MIDDLE: Arrow hint
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_forward_rounded,
                                color: c.draggableBorder.withValues(alpha: 0.8),
                                size: 36),
                          ],
                        ),
                      ),

                      // ── RIGHT: Shadow targets
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              'සෙවණැල්ල',
                              style: TextStyle(
                                color: c.labelColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            ..._shuffledTargets.map((item) {
                              final isMatched = _matched[item.emoji]!;
                              return DragTarget<String>(
                                onWillAcceptWithDetails: (details) =>
                                    details.data == item.emoji,
                                onAcceptWithDetails: (details) =>
                                    _onMatch(details.data),
                                builder: (ctx, candidateData, rejectedData) {
                                  final isHovered = candidateData.isNotEmpty;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: isMatched
                                          ? c.draggableBg
                                          : c.draggableBorder.withValues(alpha: isHovered ? 0.3 : 0.1),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isMatched
                                            ? c.targetMatchedBorder
                                            : (isHovered
                                                ? c.targetMatchedBorder
                                                : c.targetBorder),
                                        width:
                                            isMatched || isHovered ? 4.0 : 2.0,
                                      ),
                                      boxShadow: isMatched
                                          ? [
                                              BoxShadow(
                                                color: c.matchedGlow
                                                    .withValues(alpha: 0.5),
                                                blurRadius: 14,
                                                spreadRadius: 3,
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: isMatched
                                          ? Text(item.emoji,
                                              style: const TextStyle(
                                                  fontSize: 38,
                                                  fontFamily: 'Roboto'))
                                          : ColorFiltered(
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                Colors.black54,
                                                BlendMode.srcIn,
                                              ),
                                              child: Opacity(
                                                opacity: isHovered ? 0.7 : 1.0,
                                                child: Text(item.emoji,
                                                    style: const TextStyle(
                                                        fontSize: 38,
                                                        fontFamily: 'Roboto')),
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              );
                            }),
                          ],
                        ),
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
}

class _ThemeColors {
  final List<Color> bgGradient;
  final Color draggableBg;
  final Color draggableBorder;
  final Color targetBorder;
  final Color targetMatchedBorder;
  final Color matchedGlow;
  final Color labelColor;

  const _ThemeColors({
    required this.bgGradient,
    required this.draggableBg,
    required this.draggableBorder,
    required this.targetBorder,
    required this.targetMatchedBorder,
    required this.matchedGlow,
    required this.labelColor,
  });
}
