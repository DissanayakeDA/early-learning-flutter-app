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

class _CardPair {
  final String emoji;
  final String label;
  const _CardPair(this.emoji, this.label);
}

class MemoryMissionWidget extends ConsumerStatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const MemoryMissionWidget({
    super.key,
    required this.mission,
    required this.onProgress,
    this.onError,
  });

  @override
  ConsumerState<MemoryMissionWidget> createState() => _MemoryMissionWidgetState();
}

class _MemoryMissionWidgetState extends ConsumerState<MemoryMissionWidget>
    with TickerProviderStateMixin {
  late List<_CardPair> _pairs;
  late List<bool> _isFlipped;
  late List<bool> _isMatched;
  late String _instructionText;
  late String _audioPromptPath;

  int? _firstFlippedIndex;
  int? _secondFlippedIndex;
  int _matchedCount = 0;

  late List<AnimationController> _flipControllers;
  late List<Animation<double>> _flipAnims;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = ref.watch(languageControllerProvider).languageCode;
    _initThemeData(langCode);

    // Build card list: each pair appears twice
    final List<_CardPair> cards = [..._pairs, ..._pairs];
    
    bool hasAdjacentMatch = true;
    while (hasAdjacentMatch) {
      cards.shuffle();
      hasAdjacentMatch = false;
      for (int i = 0; i < cards.length; i++) {
        if (i % 3 != 2 && i + 1 < cards.length && cards[i].emoji == cards[i+1].emoji) {
          hasAdjacentMatch = true;
          break;
        }
        if (i + 3 < cards.length && cards[i].emoji == cards[i+3].emoji) {
          hasAdjacentMatch = true;
          break;
        }
      }
    }

    _isFlipped = List.generate(cards.length, (_) => false);
    _isMatched = List.generate(cards.length, (_) => false);
    _pairs = cards;

    _flipControllers = List.generate(
      cards.length,
      (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 300)),
    );
    _flipAnims = _flipControllers.map((ctrl) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: ctrl, curve: Curves.easeInOut));
    }).toList();
  }

  void _initThemeData(String langCode) {
    bool isEn = langCode == 'en';
    bool isTa = langCode == 'ta';

    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _pairs = const [
          _CardPair('✏️', 'පෑන'),
          _CardPair('📏', 'රූල'),
          _CardPair('🎒', 'බෑගය'),
          _CardPair('📚', 'පොත'),
        ];
        _instructionText = isEn
            ? "Let's find the matching school items"
            : (isTa ? "பள்ளியில் உதவும் பொருட்களின் ஒத்த படங்களைக் கண்டுபிடிப்போம்" : 'පාසලේදී උදව් වෙන දේවල් වල සමාන පින්තූර සොයමු');
        break;
      case 'THEME_VILLAGE':
        _pairs = const [
          _CardPair('🏡', 'ගෙදර'),
          _CardPair('🌾', 'වී'),
          _CardPair('🐓', 'කුකුළා'),
          _CardPair('🌴', 'පොල්ගස'),
        ];
        _instructionText = isEn
            ? "Pick the two matching village pictures"
            : (isTa ? "கிராமத்துப் பொருட்களின் ஒத்த இரண்டு படங்களை ஒரே நேரத்தில் தேர்ந்தெடுக்கவும்" : 'ගමේ දේවල් වල සමාන රූප දෙක එකවර තෝරාගන්න');
        break;
      case 'THEME_MARKET':
        _pairs = const [
          _CardPair('🍎', 'ඇපල්'),
          _CardPair('🥕', 'කැරට්'),
          _CardPair('🐟', 'මාළු'),
          _CardPair('🪙', 'කාසිය'),
        ];
        _instructionText = isEn
            ? "Let's match the market items"
            : (isTa ? "சந்தையில் உள்ள பொருட்களின் ஒத்த படங்களைக் கண்டுபிடிப்போம்" : 'කඩේ තියන දේවල් වල සමාන පින්තූර සොයමු');
        break;
      default: // THEME_HOME
        _pairs = const [
          _CardPair('🛋️', 'සෝෆා'),
          _CardPair('🖼️', 'පින්තූරය'),
          _CardPair('🪴', 'පැළය'),
          _CardPair('🕯️', 'පන්දම'),
        ];
        _instructionText = isEn
            ? "Match the pictures and win! Tap the cards"
            : (isTa ? "ஒத்த படங்களைப் பொருத்தி வெற்றிபெறுங்கள், அட்டைகளைத் தட்டவும்" : 'සමාන රූප ගලපමු, දිනමු, කාඩ් ඔබලා තෝරන්න');
    }
    
    _audioPromptPath = 'audio/fairy_lets_play.mp3';
  }

  @override
  void dispose() {
    for (var c in _flipControllers) {
      c.dispose();
    }
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _onCardTap(int index) {
    if (_isFlipped[index] || _isMatched[index]) return;

    if (_firstFlippedIndex != null && _secondFlippedIndex != null) {
      _flipControllers[_firstFlippedIndex!].reverse();
      _flipControllers[_secondFlippedIndex!].reverse();
      _isFlipped[_firstFlippedIndex!] = false;
      _isFlipped[_secondFlippedIndex!] = false;
      _firstFlippedIndex = null;
      _secondFlippedIndex = null;
    }

    _flipControllers[index].forward();
    setState(() {
      _isFlipped[index] = true;
    });
    _sfxPlayer.play(AppAssets.audioSource('audio/pop.mp3'));

    if (_firstFlippedIndex == null) {
      _firstFlippedIndex = index;
    } else {
      final first = _firstFlippedIndex!;
      final second = index;
      _secondFlippedIndex = second;

      if (_pairs[first].emoji == _pairs[second].emoji) {
        _firstFlippedIndex = null;
        _secondFlippedIndex = null;
        
        Future.delayed(const Duration(milliseconds: 400), () {
          if (!mounted) return;
          setState(() {
            _isMatched[first] = true;
            _isMatched[second] = true;
            _matchedCount++;
          });
          _sfxPlayer.play(AppAssets.audioSource('audio/correct.mp3'));
          final progress = _matchedCount / (_pairs.length / 2);
          widget.onProgress(progress);

          if (_matchedCount == _pairs.length ~/ 2) {
            Future.delayed(const Duration(milliseconds: 600), () {
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                barrierColor: Colors.white.withOpacity(0.4),
                builder: (_) => FeedbackPopup(
                  isSuccess: true,
                  onAction: () {
                    final nextMission = MissionModel()
                      ..missionId = 'M_DEMO_007'
                      ..themeId = widget.mission.themeId
                      ..activityType = 'pattern_game';
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
                    );
                  },
                ),
              );
            });
          }
        });
      } else {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          if (_firstFlippedIndex == first && _secondFlippedIndex == second) {
            _flipControllers[first].reverse();
            _flipControllers[second].reverse();
            setState(() {
              _isFlipped[first] = false;
              _isFlipped[second] = false;
              _firstFlippedIndex = null;
              _secondFlippedIndex = null;
            });
            _sfxPlayer.play(AppAssets.audioSource('audio/wrong.mp3'));
            widget.onError?.call();
          }
        });
      }
    }
  }

  // Soft Cute Theme colors
  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          cardBack: const Color(0xFF64B5F6),
          cardBackBorder: const Color(0xFF42A5F5),
          cardFaceBorder: const Color(0xFF90CAF9),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFF90CAF9),
          labelColor: const Color(0xFF1565C0),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          cardBack: const Color(0xFFFFB74D),
          cardBackBorder: const Color(0xFFFFA726),
          cardFaceBorder: const Color(0xFFFFCC80),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFCC80),
          labelColor: const Color(0xFFE65100),
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          cardBack: const Color(0xFF81C784),
          cardBackBorder: const Color(0xFF66BB6A),
          cardFaceBorder: const Color(0xFFA5D6A7),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFA5D6A7),
          labelColor: const Color(0xFF2E7D32),
        );
      default: // HOME
        return _ThemeColors(
          cardBack: const Color(0xFFFFD54F),
          cardBackBorder: const Color(0xFFFFCA28),
          cardFaceBorder: const Color(0xFFFFE082),
          panelBg: Colors.white.withOpacity(0.9),
          panelBorder: const Color(0xFFFFE082),
          labelColor: const Color(0xFFF57F17),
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
            onPlayAudio: () => _sfxPlayer.play(AppAssets.audioSource(_audioPromptPath)),
          ),

          // Progress indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pairs.length ~/ 2, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: AnimatedScale(
                    scale: i < _matchedCount ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      i < _matchedCount ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: i < _matchedCount ? Colors.amber : Colors.white38,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
          ),

          // Card grid
          Expanded(
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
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
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _pairs.length,
                  itemBuilder: (ctx, index) => _buildCard(index, c),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildCard(int index, _ThemeColors c) {
    final isMatched = _isMatched[index];
    final card = _pairs[index];

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedBuilder(
        animation: _flipAnims[index],
        builder: (ctx, _) {
          final angle = _flipAnims[index].value * 3.14159;
          final isFrontVisible = angle > 1.5708;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isMatched ? Colors.white.withOpacity(0.5) : (isFrontVisible ? Colors.white : c.cardBack),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isMatched ? Colors.transparent : (isFrontVisible ? c.cardFaceBorder : c.cardBackBorder),
                  width: 4.0,
                ),
                boxShadow: isMatched ? [] : [
                  BoxShadow(
                    color: (isFrontVisible ? c.cardFaceBorder : c.cardBackBorder).withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: isFrontVisible || isMatched
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform(
                            transform: Matrix4.identity()..rotateY(3.14159),
                            alignment: Alignment.center,
                            child: AnimatedScale(
                              scale: isMatched ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                card.emoji,
                                style: const TextStyle(fontSize: 42),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Transform(
                            transform: Matrix4.identity()..rotateY(3.14159),
                            alignment: Alignment.center,
                            child: Text(
                              card.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: c.labelColor,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Icon(
                        Icons.star_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ThemeColors {
  final Color cardBack;
  final Color cardBackBorder;
  final Color cardFaceBorder;
  final Color panelBg;
  final Color panelBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.cardBack,
    required this.cardBackBorder,
    required this.cardFaceBorder,
    required this.panelBg,
    required this.panelBorder,
    required this.labelColor,
  });
}
