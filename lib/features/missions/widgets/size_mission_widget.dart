import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

// ─────────────────────────────────────────────────────────────
// Size item data
// ─────────────────────────────────────────────────────────────
class _SizeItem {
  final String emoji;
  final String sizeLabel; // 'small', 'medium', 'big'
  final double fontSize;
  const _SizeItem(this.emoji, this.sizeLabel, this.fontSize);
}

class SizeMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SizeMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<SizeMissionWidget> createState() => _SizeMissionWidgetState();
}

class _SizeMissionWidgetState extends State<SizeMissionWidget>
    with TickerProviderStateMixin {
  late String _baseEmoji;
  late String _instructionText;
  late String _audioPromptPath;

  // The 3 items: small / medium / big
  late List<_SizeItem> _draggableItems;
  // Drop zone state: which label has been placed
  final Map<String, String?> _dropZones = {
    'small': null,
    'medium': null,
    'big': null,
  };
  late List<String> _remainingDraggables; // ['small', 'medium', 'big'] remaining

  final AudioPlayer _sfxPlayer = AudioPlayer();

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  static const Map<String, String> _sinhalaSize = {
    'small': 'කුඩා',
    'medium': 'මධ්‍යම',
    'big': 'ලොකු',
  };

  @override
  void initState() {
    super.initState();
    _initThemeData();
    _remainingDraggables = ['small', 'medium', 'big']..shuffle();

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
        _baseEmoji = '📚';
        _instructionText = 'පොත් ප්‍රමාණය අනුව ගලපමු 🏫\nකුඩා, මධ්‍යම, ලොකු ලෙස!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_VILLAGE':
        _baseEmoji = '🌴';
        _instructionText = 'ගස් ප්‍රමාණය අනුව ගලපමු 🌳\nකුඩා, මධ්‍යම, ලොකු ලෙස!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_MARKET':
        _baseEmoji = '🎃';
        _instructionText = 'කිබෙල් ප්‍රමාණය අනුව ගලපමු 🏪\nකුඩා, මධ්‍යම, ලොකු ලෙස!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      default: // HOME
        _baseEmoji = '🛋️';
        _instructionText = 'කොට්ට ප්‍රමාණය අනුව ගලපමු 🏠\nකුඩා, මධ්‍යම, ලොකු ලෙස!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
    }

    _draggableItems = [
      _SizeItem(_baseEmoji, 'small', 36),
      _SizeItem(_baseEmoji, 'medium', 54),
      _SizeItem(_baseEmoji, 'big', 76),
    ];
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _onDropped(String sizeLabel, String dropZone) {
    if (sizeLabel == dropZone) {
      // Correct!
      setState(() {
        _dropZones[dropZone] = sizeLabel;
        _remainingDraggables.remove(sizeLabel);
      });
      _sfxPlayer.play(AssetSource('audio/correct.mp3'));

      final placedCount = _dropZones.values.where((v) => v != null).length;
      widget.onProgress(placedCount / 3);

      if (placedCount == 3) {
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
                  ..missionId = 'M_DEMO_009'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'sharing_game'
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
    } else {
      // Wrong
      _sfxPlayer.play(AssetSource('audio/wrong.mp3'));
      widget.onError?.call();
    }
  }

  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1A237E), const Color(0xFF0288D1)],
          zoneBg: const Color(0xFF0D47A1).withValues(alpha: 0.6),
          zoneBorder: Colors.cyanAccent,
          zoneFilledBg: Colors.yellowAccent,
          zoneFilledBorder: Colors.amber,
          draggableBg: Colors.white,
          draggableBorder: Colors.cyanAccent,
          draggableShadow: Colors.cyanAccent,
          labelColor: Colors.white,
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgGradient: [const Color(0xFFBF360C), const Color(0xFFFF8F00)],
          zoneBg: Colors.orange.withValues(alpha: 0.2),
          zoneBorder: Colors.orangeAccent,
          zoneFilledBg: Colors.greenAccent.shade400,
          zoneFilledBorder: Colors.green,
          draggableBg: const Color(0xFFFFF8F0),
          draggableBorder: Colors.orange,
          draggableShadow: Colors.orange,
          labelColor: Colors.white,
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgGradient: [const Color(0xFF1B5E20), const Color(0xFF388E3C)],
          zoneBg: Colors.teal.shade800.withValues(alpha: 0.5),
          zoneBorder: Colors.greenAccent,
          zoneFilledBg: Colors.greenAccent.shade400,
          zoneFilledBorder: Colors.white,
          draggableBg: Colors.white,
          draggableBorder: Colors.greenAccent,
          draggableShadow: Colors.greenAccent,
          labelColor: Colors.white,
        );
      default:
        return _ThemeColors(
          bgGradient: [const Color(0xFFFFF8DC), const Color(0xFFFFE082)],
          zoneBg: Colors.amber.withValues(alpha: 0.15),
          zoneBorder: const Color(0xFFFFB300),
          zoneFilledBg: Colors.greenAccent.shade400,
          zoneFilledBorder: Colors.green,
          draggableBg: Colors.white,
          draggableBorder: const Color(0xFFFFB300),
          draggableShadow: const Color(0xFFFFB300),
          labelColor: const Color(0xFF5D4037),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final isCompleted = _dropZones.values.every((v) => v != null);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: c.bgGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: () => _sfxPlayer.play(AssetSource(_audioPromptPath)),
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
          else ...[
            // ── Drop zones (top section)
            Expanded(
              flex: 3,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['small', 'medium', 'big'].map((sizeKey) {
                    final placed = _dropZones[sizeKey];
                    final emojiSize = sizeKey == 'small'
                        ? 36.0
                        : sizeKey == 'medium'
                            ? 54.0
                            : 76.0;
                    final zoneHeight = sizeKey == 'small'
                        ? 90.0
                        : sizeKey == 'medium'
                            ? 120.0
                            : 160.0;

                    return DragTarget<String>(
                      onWillAcceptWithDetails: (d) => true,
                      onAcceptWithDetails: (d) =>
                          _onDropped(d.data, sizeKey),
                      builder: (ctx, candidateData, rejectedData) {
                        final isHovered = candidateData.isNotEmpty;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 88,
                              height: zoneHeight,
                              decoration: BoxDecoration(
                                color: placed != null
                                    ? c.zoneFilledBg
                                    : (isHovered
                                        ? c.zoneBorder
                                            .withValues(alpha: 0.2)
                                        : c.zoneBg),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: placed != null
                                      ? c.zoneFilledBorder
                                      : c.zoneBorder,
                                  width: placed != null || isHovered
                                      ? 3.5
                                      : 2.0,
                                ),
                                boxShadow: placed != null
                                    ? [
                                        BoxShadow(
                                          color: c.zoneFilledBg
                                              .withValues(alpha: 0.5),
                                          blurRadius: 14,
                                          spreadRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: placed != null
                                    ? Text(_baseEmoji,
                                        style:
                                            TextStyle(fontSize: emojiSize, fontFamily: 'Roboto'))
                                    : Icon(
                                        Icons.arrow_downward_rounded,
                                        color: c.zoneBorder
                                            .withValues(alpha: 0.5),
                                        size: 28,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: placed != null
                                    ? c.zoneFilledBg
                                    : Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: placed != null
                                      ? c.zoneFilledBorder
                                      : Colors.white30,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                _sinhalaSize[sizeKey]!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: placed != null
                                      ? Colors.black87
                                      : c.labelColor,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ),

            // ── Divider
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.4),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),

            // ── Draggable items (bottom section)
            Expanded(
              flex: 2,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _remainingDraggables.map((sizeKey) {
                    final item = _draggableItems
                        .firstWhere((i) => i.sizeLabel == sizeKey);
                    return Draggable<String>(
                      data: sizeKey,
                      onDraggableCanceled: (_, __) =>
                          _sfxPlayer.play(AssetSource('audio/wrong.mp3')),
                      feedback: Material(
                        color: Colors.transparent,
                        child: Text(item.emoji,
                            style: TextStyle(
                                fontSize: item.fontSize + 16,
                                fontFamily: 'Roboto')),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.3,
                        child: Text(item.emoji,
                            style: TextStyle(
                                fontSize: item.fontSize,
                                fontFamily: 'Roboto')),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.draggableBg,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: c.draggableBorder, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: c.draggableShadow
                                  .withValues(alpha: 0.35),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                            const BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3)),
                          ],
                        ),
                        child: Text(item.emoji,
                            style: TextStyle(
                                fontSize: item.fontSize,
                                fontFamily: 'Roboto')),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _ThemeColors {
  final List<Color> bgGradient;
  final Color zoneBg;
  final Color zoneBorder;
  final Color zoneFilledBg;
  final Color zoneFilledBorder;
  final Color draggableBg;
  final Color draggableBorder;
  final Color draggableShadow;
  final Color labelColor;

  const _ThemeColors({
    required this.bgGradient,
    required this.zoneBg,
    required this.zoneBorder,
    required this.zoneFilledBg,
    required this.zoneFilledBorder,
    required this.draggableBg,
    required this.draggableBorder,
    required this.draggableShadow,
    required this.labelColor,
  });
}
