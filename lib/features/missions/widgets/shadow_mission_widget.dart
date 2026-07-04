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

class _ShadowItem {
  final String emoji;
  final String label;
  const _ShadowItem(this.emoji, this.label);
}

class ShadowMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const ShadowMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<ShadowMissionWidget> createState() => _ShadowMissionWidgetState();
}

class _ShadowMissionWidgetState extends ConsumerState<ShadowMissionWidget>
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

    _shuffledDraggables = [..._items]..shuffle();
    _shuffledTargets = [..._items]..shuffle();
    _matched = {for (var item in _items) item.emoji: false};
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _items = const [
          _ShadowItem('📚', 'පොත'),
          _ShadowItem('✏️', 'පෑන'),
          _ShadowItem('📐', 'ත්‍රිකෝණය'),
          _ShadowItem('🎒', 'බෑගය'),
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
          _ShadowItem('🥕', 'කැරට්'),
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
    _instructionText = isEn
        ? "Find the shadow and drag to match 👤"
        : (isTa
            ? "நிழலைக் கண்டுபிடித்து பொருத்தவும் 👤"
            : "හරිම සෙවණැල්ල හොයාගමු. ඇදගෙන ගිහින් හරියට ගලපමු 👤");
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
    _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));

    final matchedCount = _matched.values.where((v) => v).length;
    widget.onProgress(matchedCount / _items.length);

    if (_matched.values.every((v) => v)) {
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
                ..missionId = 'M_DEMO_009'
                ..themeId = widget.mission.themeId
                ..activityType = 'size_game';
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
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF90CAF9),
          draggableBg: const Color(0xFFE3F2FD),
          draggableBorder: const Color(0xFF90CAF9),
          targetBg: const Color(0xFFBBDEFB),
          targetBorder: const Color(0xFF64B5F6),
          labelColor: const Color(0xFF1565C0),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFCC80),
          draggableBg: const Color(0xFFFFF3E0),
          draggableBorder: const Color(0xFFFFCC80),
          targetBg: const Color(0xFFFFE0B2),
          targetBorder: const Color(0xFFFFB74D),
          labelColor: const Color(0xFFE65100),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFA5D6A7),
          draggableBg: const Color(0xFFE8F5E9),
          draggableBorder: const Color(0xFFA5D6A7),
          targetBg: const Color(0xFFC8E6C9),
          targetBorder: const Color(0xFF81C784),
          labelColor: const Color(0xFF2E7D32),
        );
      default: // HOME
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFE082),
          draggableBg: const Color(0xFFFFFDF7),
          draggableBorder: const Color(0xFFFFE082),
          targetBg: const Color(0xFFFFECB3),
          targetBorder: const Color(0xFFFFD54F),
          labelColor: const Color(0xFFF57F17),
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
          else
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
                  children: [
                    // ── LEFT: Draggable colored items
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ..._shuffledDraggables.map((item) {
                            if (_matched[item.emoji]!) {
                              return SizedBox(
                                height: 80,
                                width: 80,
                                child: Center(
                                  child: Icon(Icons.check_circle_rounded,
                                      color: Colors.green.withOpacity(0.6), size: 50),
                                ),
                              );
                            }
                            return Draggable<String>(
                              data: item.emoji,
                              onDraggableCanceled: (_, __) =>
                                  _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3')),
                              feedback: Material(
                                color: Colors.transparent,
                                child: Text(item.emoji, style: const TextStyle(fontSize: 80)),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: c.draggableBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(item.emoji, style: const TextStyle(fontSize: 40)),
                                  ),
                                ),
                              ),
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: c.draggableBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: c.draggableBorder, width: 4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: c.draggableBorder.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(item.emoji, style: const TextStyle(fontSize: 42)),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    // ── MIDDLE: Arrow hint
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_forward_rounded, color: c.draggableBorder, size: 40),
                      ],
                    ),

                    // ── RIGHT: Shadow targets
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ..._shuffledTargets.map((item) {
                            final isMatched = _matched[item.emoji]!;
                            return DragTarget<String>(
                              onWillAcceptWithDetails: (details) => details.data == item.emoji,
                              onAcceptWithDetails: (details) => _onMatch(details.data),
                              builder: (ctx, candidateData, rejectedData) {
                                final isHovered = candidateData.isNotEmpty;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: isHovered ? 90 : 80,
                                  height: isHovered ? 90 : 80,
                                  decoration: BoxDecoration(
                                    color: isMatched ? c.draggableBg : c.targetBg.withOpacity(isHovered ? 0.8 : 0.5),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isMatched ? c.draggableBorder : c.targetBorder,
                                      width: isMatched || isHovered ? 5.0 : 3.0,
                                    ),
                                    boxShadow: isMatched
                                        ? [
                                            BoxShadow(
                                              color: c.draggableBorder.withOpacity(0.5),
                                              blurRadius: 10,
                                            )
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: isMatched
                                        ? AnimatedScale(
                                            scale: 1.2,
                                            duration: const Duration(milliseconds: 300),
                                            child: Text(item.emoji, style: const TextStyle(fontSize: 42)),
                                          )
                                        : ColorFiltered(
                                            colorFilter: const ColorFilter.mode(
                                              Colors.black54,
                                              BlendMode.srcIn,
                                            ),
                                            child: Opacity(
                                              opacity: isHovered ? 0.9 : 0.6,
                                              child: Text(item.emoji, style: const TextStyle(fontSize: 42)),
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
        ],
      ),
    );
  }
}

class _ThemeColors {
  final Color panelBg;
  final Color panelBorder;
  final Color draggableBg;
  final Color draggableBorder;
  final Color targetBg;
  final Color targetBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.panelBg,
    required this.panelBorder,
    required this.draggableBg,
    required this.draggableBorder,
    required this.targetBg,
    required this.targetBorder,
    required this.labelColor,
  });
}
