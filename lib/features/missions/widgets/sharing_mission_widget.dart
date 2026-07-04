import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../../theme_map/screens/theme_map_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';
import '../../../core/localization/language_controller.dart';
import '../../../core/assets/app_assets.dart';

class _ShareItem {
  final String emoji;
  final String label;
  const _ShareItem(this.emoji, this.label);
}

class SharingMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const SharingMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<SharingMissionWidget> createState() => _SharingMissionWidgetState();
}

class _SharingMissionWidgetState extends ConsumerState<SharingMissionWidget>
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
        _items = const [
          _ShareItem('✏️', 'පැන්සල'),
          _ShareItem('📏', 'රූල'),
          _ShareItem('🖊️', 'පෑන'),
        ];
        _recipientEmoji = '👧';
        _recipientLabel = isEn ? 'Friend' : (isTa ? 'நண்பர்' : 'යාළුවා');
        _instructionText = isEn
            ? "Let's share school items with your friend"
            : (isTa ? "நண்பருக்கு பள்ளிப் பொருட்களைப் பகிர்வோம்" : 'යාළුවාට ඉගෙනගන්න ඕනේ දේවල් තෑගි දෙමු');
        break;
      case 'THEME_VILLAGE':
        _items = const [
          _ShareItem('🌾', 'වී'),
          _ShareItem('🥥', 'පොල්'),
          _ShareItem('🍌', 'කෙසෙල්'),
        ];
        _recipientEmoji = '👵';
        _recipientLabel = isEn ? 'Grandma' : (isTa ? 'பாட்டி' : 'ආච්චි අම්මා');
        _instructionText = isEn
            ? "Let's share the harvest with Grandma"
            : (isTa ? "பாட்டிக்கு அறுவடையைப் பகிர்வோம்" : 'ආච්චි අම්මාට අස්වැන්න දෙමු. ඇදගෙන ගිහිල්ලා දෙන්න');
        break;
      case 'THEME_MARKET':
        _items = const [
          _ShareItem('🍎', 'ඇපල්'),
          _ShareItem('🥕', 'කැරට්'),
          _ShareItem('🐟', 'මාළු'),
        ];
        _recipientEmoji = '🧑';
        _recipientLabel = isEn ? 'Customer' : (isTa ? 'வாடிக்கையாளர்' : 'ගනුදෙනුකරු');
        _instructionText = isEn
            ? "Let's give items to the customer"
            : (isTa ? "வாடிக்கையாளருக்குப் பொருட்களை வழங்குவோம்" : 'ගනුදෙනුකරුට භාණ්ඩ දෙමු 🏪 ඇදගෙන ගිහිල්ලා දෙන්න!');
        break;
      default: // HOME
        _items = const [
          _ShareItem('🍚', 'බත'),
          _ShareItem('🍎', 'ඇපල්'),
          _ShareItem('🍰', 'කේක්'),
        ];
        _recipientEmoji = '👨‍👩‍👧';
        _recipientLabel = isEn ? 'Family' : (isTa ? 'குடும்பம்' : 'පවුල');
        _instructionText = isEn
            ? "Let's share food with the family"
            : (isTa ? "குடும்பத்திற்கு உணவைப் பகிர்வோம்" : 'පවුලට කෑම බෙදාදෙමු 🏠 ඇදගෙන ගිහිල්ලා දෙන්න!');
    }
    _audioPromptPath = 'audio/fairy_lets_play.mp3';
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
    _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));

    final progress = _sharedItems.length / _items.length;
    widget.onProgress(progress);

    if (_sharedItems.length == _items.length) {
      _successCtrl.forward();
      _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
      Future.delayed(const Duration(milliseconds: 1500), () async {
        if (!mounted) return;
        
        showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.white.withOpacity(0.4),
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () async {
              // Unlock next theme on completion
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
                await prefs.setInt('unlockedThemeCount', currentUnlocked + 1);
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

  // Soft Cute colors
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF90CAF9),
          targetBg: const Color(0xFFE3F2FD),
          targetBorder: const Color(0xFF42A5F5),
          draggableBg: const Color(0xFFBBDEFB),
          draggableBorder: const Color(0xFF64B5F6),
          labelColor: const Color(0xFF1565C0),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFCC80),
          targetBg: const Color(0xFFFFF3E0),
          targetBorder: const Color(0xFFFFA726),
          draggableBg: const Color(0xFFFFE0B2),
          draggableBorder: const Color(0xFFFFB74D),
          labelColor: const Color(0xFFE65100),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFA5D6A7),
          targetBg: const Color(0xFFE8F5E9),
          targetBorder: const Color(0xFF66BB6A),
          draggableBg: const Color(0xFFC8E6C9),
          draggableBorder: const Color(0xFF81C784),
          labelColor: const Color(0xFF2E7D32),
        );
      default: // HOME
        return _ThemeColors(
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFE082),
          targetBg: const Color(0xFFFFFDF7),
          targetBorder: const Color(0xFFFFCA28),
          draggableBg: const Color(0xFFFFECB3),
          draggableBorder: const Color(0xFFFFD54F),
          labelColor: const Color(0xFFF57F17),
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
            // ── Recipient drop zone (center)
            Expanded(
              flex: 3,
              child: Center(
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (d) => !_sharedItems.contains(d.data),
                  onAcceptWithDetails: (d) => _onItemShared(d.data),
                  builder: (ctx, candidateData, rejectedData) {
                    final isHovered = candidateData.isNotEmpty;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isHovered ? 200 : 180,
                      height: isHovered ? 200 : 180,
                      decoration: BoxDecoration(
                        color: isHovered ? Colors.white : c.targetBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: c.targetBorder,
                          width: isHovered ? 6.0 : 4.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: c.targetBorder.withOpacity(isHovered ? 0.6 : 0.3),
                            blurRadius: isHovered ? 24 : 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: isHovered ? 1.2 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _recipientEmoji,
                              style: const TextStyle(fontSize: 64),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: c.targetBorder, width: 2),
                            ),
                            child: Text(
                              _recipientLabel,
                              style: TextStyle(
                                color: c.labelColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (_sharedItems.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: _sharedItems.map((e) {
                                  return AnimatedScale(
                                    scale: 1.0,
                                    duration: const Duration(milliseconds: 300),
                                    child: Text(e, style: const TextStyle(fontSize: 24)),
                                  );
                                }).toList(),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // ── Draggable items row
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _items.map((item) {
                    final isShared = _sharedItems.contains(item.emoji);
                    if (isShared) {
                      return SizedBox(
                        width: 80,
                        height: 80,
                        child: Center(
                          child: Icon(Icons.favorite_rounded,
                              color: Colors.redAccent.withOpacity(0.6), size: 56),
                        ),
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Draggable<String>(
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
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.draggableBorder, width: 4),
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
                              border: Border.all(color: c.draggableBorder, width: 4.0),
                              boxShadow: [
                                BoxShadow(
                                  color: c.draggableBorder.withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(item.emoji, style: const TextStyle(fontSize: 42)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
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
  final Color panelBg;
  final Color panelBorder;
  final Color targetBg;
  final Color targetBorder;
  final Color draggableBg;
  final Color draggableBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.panelBg,
    required this.panelBorder,
    required this.targetBg,
    required this.targetBorder,
    required this.draggableBg,
    required this.draggableBorder,
    required this.labelColor,
  });
}
