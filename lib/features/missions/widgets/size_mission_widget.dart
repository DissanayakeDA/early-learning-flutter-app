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

class _SizeItem {
  final String emoji;
  final String sizeLabel; // 'small', 'medium', 'big'
  final double fontSize;
  const _SizeItem(this.emoji, this.sizeLabel, this.fontSize);
}

class SizeMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SizeMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<SizeMissionWidget> createState() => _SizeMissionWidgetState();
}

class _SizeMissionWidgetState extends ConsumerState<SizeMissionWidget>
    with TickerProviderStateMixin {
  late String _baseEmoji;
  late String _instructionText;
  late String _audioPromptPath;

  late List<_SizeItem> _draggableItems;
  final Map<String, String?> _dropZones = {
    'small': null,
    'medium': null,
    'big': null,
  };
  late List<String> _remainingDraggables;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  late Map<String, String> _localizedSizes;

  @override
  void initState() {
    super.initState();
    _remainingDraggables = ['small', 'medium', 'big']..shuffle();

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

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _baseEmoji = '🎒';
        break;
      case 'THEME_VILLAGE':
        _baseEmoji = '🪣';
        break;
      case 'THEME_MARKET':
        _baseEmoji = '🎃';
        break;
      default: // HOME
        _baseEmoji = '🧸';
    }

    _instructionText = isEn
        ? "Sort the items by size 📏"
        : (isTa
            ? "பொருட்களை அளவு அடிப்படையில் வரிசைப்படுத்தவும் 📏"
            : "හරියටම ප්‍රමාණය හඳුනාගෙන හරිම තැනට ඇදගෙන ගිහින් දාන්න 📏");
    _audioPromptPath = 'audio/fairy_lets_play.mp3';

    _localizedSizes = {
      'small': isEn ? 'Small' : (isTa ? 'சிறிய' : 'කුඩා'),
      'medium': isEn ? 'Medium' : (isTa ? 'நடுத்தர' : 'මධ්‍යම'),
      'big': isEn ? 'Big' : (isTa ? 'பெரிய' : 'ලොකු'),
    };

    _draggableItems = [
      _SizeItem(_baseEmoji, 'small', 42),
      _SizeItem(_baseEmoji, 'medium', 64),
      _SizeItem(_baseEmoji, 'big', 90),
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
      setState(() {
        _dropZones[dropZone] = sizeLabel;
        _remainingDraggables.remove(sizeLabel);
      });
      _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));

      final placedCount = _dropZones.values.where((v) => v != null).length;
      widget.onProgress(placedCount / 3);

      if (placedCount == 3) {
        _successCtrl.forward();
        _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (!mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.white.withOpacity(0.4),
            builder: (_) => FeedbackPopup(
              isSuccess: true,
              onAction: () {
                final nextMission = MissionModel()
                  ..missionId = 'M_DEMO_010'
                  ..themeId = widget.mission.themeId
                  ..activityType = 'sharing_game';
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                );
              },
            ),
          );
        });
      }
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
          zoneBg: const Color(0xFFE3F2FD),
          zoneBorder: const Color(0xFF90CAF9),
          zoneFilledBg: const Color(0xFFBBDEFB),
          zoneFilledBorder: const Color(0xFF42A5F5),
          labelColor: const Color(0xFF1565C0),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFCC80),
          zoneBg: const Color(0xFFFFF3E0),
          zoneBorder: const Color(0xFFFFCC80),
          zoneFilledBg: const Color(0xFFFFE0B2),
          zoneFilledBorder: const Color(0xFFFFA726),
          labelColor: const Color(0xFFE65100),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFA5D6A7),
          zoneBg: const Color(0xFFE8F5E9),
          zoneBorder: const Color(0xFFA5D6A7),
          zoneFilledBg: const Color(0xFFC8E6C9),
          zoneFilledBorder: const Color(0xFF66BB6A),
          labelColor: const Color(0xFF2E7D32),
        );
      default: // HOME
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFE082),
          zoneBg: const Color(0xFFFFFDF7),
          zoneBorder: const Color(0xFFFFE082),
          zoneFilledBg: const Color(0xFFFFECB3),
          zoneFilledBorder: const Color(0xFFFFCA28),
          labelColor: const Color(0xFFF57F17),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    final isCompleted = _dropZones.values.every((v) => v != null);

    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Column(
        children: [
          MissionInstructionCard(
            themeId: widget.mission.themeId,
            text: _instructionText,
            onPlayAudio: () => _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath)),
          ),

          if (isCompleted)
            Expanded(
              child: Center(
                child: ScaleTransition(
                  scale: _successAnim,
                  child: const Text('🎉', style: TextStyle(fontSize: 120)),
                ),
              ),
            )
          else ...[
            // ── Drop zones (top section)
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                padding: const EdgeInsets.all(16),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['small', 'medium', 'big'].map((sizeKey) {
                    final placed = _dropZones[sizeKey];
                    final emojiSize = sizeKey == 'small'
                        ? 42.0
                        : sizeKey == 'medium'
                            ? 64.0
                            : 90.0;
                    final zoneHeight = sizeKey == 'small'
                        ? 100.0
                        : sizeKey == 'medium'
                            ? 140.0
                            : 180.0;

                    return DragTarget<String>(
                      onWillAcceptWithDetails: (d) => true,
                      onAcceptWithDetails: (d) => _onDropped(d.data, sizeKey),
                      builder: (ctx, candidateData, rejectedData) {
                        final isHovered = candidateData.isNotEmpty;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 100,
                              height: zoneHeight,
                              decoration: BoxDecoration(
                                color: placed != null
                                    ? c.zoneFilledBg
                                    : (isHovered ? c.zoneBorder.withOpacity(0.4) : c.zoneBg),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: placed != null ? c.zoneFilledBorder : c.zoneBorder,
                                  width: placed != null || isHovered ? 5.0 : 3.0,
                                ),
                                boxShadow: placed != null
                                    ? [
                                        BoxShadow(
                                          color: c.zoneFilledBorder.withOpacity(0.4),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: placed != null
                                    ? AnimatedScale(
                                        scale: 1.1,
                                        duration: const Duration(milliseconds: 300),
                                        child: Text(_baseEmoji, style: TextStyle(fontSize: emojiSize)),
                                      )
                                    : Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: c.zoneBorder,
                                        size: 40,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: placed != null ? c.zoneFilledBg : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: placed != null ? c.zoneFilledBorder : c.zoneBorder,
                                  width: 3.0,
                                ),
                              ),
                              child: Text(
                                _localizedSizes[sizeKey]!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: placed != null ? c.labelColor : Colors.black54,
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

            // ── Draggable items (bottom section)
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _remainingDraggables.map((sizeKey) {
                      final item = _draggableItems.firstWhere((i) => i.sizeLabel == sizeKey);
                      return Draggable<String>(
                        data: sizeKey,
                        onDraggableCanceled: (_, __) =>
                            _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3')),
                        feedback: Material(
                          color: Colors.transparent,
                          child: Text(item.emoji, style: TextStyle(fontSize: item.fontSize + 20)),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.zoneBorder, width: 4.0),
                            ),
                            child: Text(item.emoji, style: TextStyle(fontSize: item.fontSize)),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.zoneBorder, width: 4.0),
                            boxShadow: [
                              BoxShadow(
                                color: c.zoneBorder.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(item.emoji, style: TextStyle(fontSize: item.fontSize)),
                        ),
                      );
                    }).toList(),
                  ),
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
  final Color panelBg;
  final Color panelBorder;
  final Color zoneBg;
  final Color zoneBorder;
  final Color zoneFilledBg;
  final Color zoneFilledBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.panelBg,
    required this.panelBorder,
    required this.zoneBg,
    required this.zoneBorder,
    required this.zoneFilledBg,
    required this.zoneFilledBorder,
    required this.labelColor,
  });
}
