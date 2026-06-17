import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'feedback_popup.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';

// ─────────────────────────────────────────────────────────────
// Card Pair Data
// ─────────────────────────────────────────────────────────────
class _CardPair {
  final String emoji;
  final String label;
  const _CardPair(this.emoji, this.label);
}

class MemoryMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final VoidCallback? onError;

  const MemoryMissionWidget(
      {super.key,
      required this.mission,
      required this.onProgress,
      this.onError});

  @override
  State<MemoryMissionWidget> createState() => _MemoryMissionWidgetState();
}

class _MemoryMissionWidgetState extends State<MemoryMissionWidget>
    with TickerProviderStateMixin {
  late List<_CardPair> _pairs;
  late List<bool> _isFlipped;
  late List<bool> _isMatched;
  late String _instructionText;
  late String _audioPromptPath;

  int? _firstFlippedIndex;
  bool _checking = false;
  int _matchedCount = 0;

  late List<AnimationController> _flipControllers;
  late List<Animation<double>> _flipAnims;

  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initThemeData();

    // Build card list: each pair appears twice
    final List<_CardPair> cards = [..._pairs, ..._pairs];
    cards.shuffle();
    _isFlipped = List.generate(cards.length, (_) => false);
    _isMatched = List.generate(cards.length, (_) => false);

    // Store shuffled cards
    _pairs = cards; // reuse _pairs as the display list

    _flipControllers = List.generate(
      cards.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );
    _flipAnims = _flipControllers.map((ctrl) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
      );
    }).toList();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sfxPlayer.play(AssetSource(_audioPromptPath));
    });
  }

  void _initThemeData() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        _pairs = const [
          _CardPair('✏️', 'පෑන'),
          _CardPair('📏', 'රූල'),
          _CardPair('📐', 'ත්‍රිකෝණය'),
          _CardPair('📚', 'පොත'),
        ];
        _instructionText = 'පාසල් බඩු දෙකෙක් දෙකෙක් ගලපමු 🏫\nපින්තූර ඔබලා යාලූ කරන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_VILLAGE':
        _pairs = const [
          _CardPair('🏡', 'ගෙදර'),
          _CardPair('🌾', 'කෙහෙල්'),
          _CardPair('🐓', 'කුකුළා'),
          _CardPair('🌴', 'පොල්ගස'),
        ];
        _instructionText = 'ගමේ දේවල් දෙකෙක් දෙකෙක් ගලපමු 🌳\nකාඩ් ඔබලා ගලපන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      case 'THEME_MARKET':
        _pairs = const [
          _CardPair('🍎', 'ඇපල්'),
          _CardPair('🥕', 'කැරට්'),
          _CardPair('🐟', 'මාළු'),
          _CardPair('🪙', 'කාසිය'),
        ];
        _instructionText = 'ගොවිපොළේ දේවල් ගලපමු 🏪\nකාඩ් ඔබලා ගලපන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
        break;
      default: // THEME_HOME
        _pairs = const [
          _CardPair('🛋️', 'සෝෆා'),
          _CardPair('🖼️', 'ළිත්ත'),
          _CardPair('🪴', 'පැළය'),
          _CardPair('🕯️', 'පන්දම'),
        ];
        _instructionText = 'ගෙදර දේවල් දෙකෙක් දෙකෙක් ගලපමු 🏠\nකාඩ් ඔබලා ගලපන්න!';
        _audioPromptPath = 'audio/fairy_lets_play.mp3';
    }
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
    if (_checking || _isFlipped[index] || _isMatched[index]) return;

    _flipControllers[index].forward();
    setState(() {
      _isFlipped[index] = true;
    });
    _sfxPlayer.play(AssetSource('audio/tap.mp3'));

    if (_firstFlippedIndex == null) {
      _firstFlippedIndex = index;
    } else {
      final first = _firstFlippedIndex!;
      _firstFlippedIndex = null;
      _checking = true;

      // Check if same emoji
      if (_pairs[first].emoji == _pairs[index].emoji) {
        // Match!
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          setState(() {
            _isMatched[first] = true;
            _isMatched[index] = true;
            _matchedCount++;
            _checking = false;
          });
          _sfxPlayer.play(AssetSource('audio/correct.mp3'));
          final progress = _matchedCount / (_pairs.length / 2);
          widget.onProgress(progress);

          if (_matchedCount == _pairs.length ~/ 2) {
            Future.delayed(const Duration(milliseconds: 400), () {
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => FeedbackPopup(
                  isSuccess: true,
                  onAction: () {
                    final nextMission = MissionModel()
                      ..missionId = 'M_DEMO_006'
                      ..themeId = widget.mission.themeId
                      ..activityType = 'pattern_game'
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
        });
      } else {
        // No match — flip back
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          _flipControllers[first].reverse();
          _flipControllers[index].reverse();
          setState(() {
            _isFlipped[first] = false;
            _isFlipped[index] = false;
            _checking = false;
          });
          _sfxPlayer.play(AssetSource('audio/wrong.mp3'));
          widget.onError?.call();
        });
      }
    }
  }

  _ThemeColors _colors() {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return _ThemeColors(
          bgStart: const Color(0xFF1A237E),
          bgEnd: const Color(0xFF0288D1),
          cardBack: const Color(0xFF0D47A1),
          cardBackBorder: Colors.cyanAccent,
          cardFace: Colors.white,
          cardFaceBorder: Colors.cyanAccent,
          matchedBg: Colors.yellowAccent,
          matchedBorder: Colors.amber,
          panelBg: const Color(0xFF1A237E).withValues(alpha: 0.85),
          panelBorder: Colors.cyanAccent,
          labelColor: const Color(0xFF0D47A1),
        );
      case 'THEME_MARKET':
        return _ThemeColors(
          bgStart: const Color(0xFFBF360C),
          bgEnd: const Color(0xFFFF8F00),
          cardBack: const Color(0xFFE65100),
          cardBackBorder: Colors.orangeAccent,
          cardFace: const Color(0xFFFFF8F0),
          cardFaceBorder: Colors.orange,
          matchedBg: Colors.greenAccent.shade400,
          matchedBorder: Colors.green,
          panelBg: Colors.black.withValues(alpha: 0.6),
          panelBorder: Colors.orangeAccent,
          labelColor: Colors.deepOrange.shade700,
        );
      case 'THEME_VILLAGE':
        return _ThemeColors(
          bgStart: const Color(0xFF1B5E20),
          bgEnd: const Color(0xFF388E3C),
          cardBack: Colors.teal.shade800,
          cardBackBorder: Colors.greenAccent,
          cardFace: Colors.white,
          cardFaceBorder: Colors.greenAccent,
          matchedBg: Colors.greenAccent.shade400,
          matchedBorder: Colors.white,
          panelBg: Colors.black.withValues(alpha: 0.7),
          panelBorder: Colors.greenAccent,
          labelColor: Colors.teal.shade900,
        );
      default:
        return _ThemeColors(
          bgStart: const Color(0xFFFFF8DC),
          bgEnd: const Color(0xFFFFE082),
          cardBack: const Color(0xFFFFB300),
          cardBackBorder: Colors.orange,
          cardFace: Colors.white,
          cardFaceBorder: const Color(0xFFFFB300),
          matchedBg: Colors.greenAccent.shade400,
          matchedBorder: Colors.green,
          panelBg: Colors.white.withValues(alpha: 0.88),
          panelBorder: const Color(0xFFFFB300),
          labelColor: const Color(0xFF5D4037),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.bgStart, c.bgEnd],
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

          // Progress indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pairs.length ~/ 2, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    i < _matchedCount
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: i < _matchedCount ? Colors.amber : Colors.white38,
                    size: 32,
                  ),
                );
              }),
            ),
          ),

          // Card grid
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _pairs.length,
                  itemBuilder: (ctx, index) =>
                      _buildCard(index, c),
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
                color: isMatched
                    ? c.matchedBg
                    : (isFrontVisible ? c.cardFace : c.cardBack),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isMatched
                      ? c.matchedBorder
                      : (isFrontVisible ? c.cardFaceBorder : c.cardBackBorder),
                  width: isMatched ? 3.0 : 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMatched
                        ? c.matchedBg.withValues(alpha: 0.5)
                        : Colors.black.withValues(alpha: 0.2),
                    blurRadius: isMatched ? 14 : 6,
                    offset: const Offset(0, 3),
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
                            child: Text(
                              card.emoji,
                              style: const TextStyle(fontSize: 36),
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
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: c.labelColor,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white.withValues(alpha: 0.6),
                        size: 28,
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
  final Color bgStart;
  final Color bgEnd;
  final Color cardBack;
  final Color cardBackBorder;
  final Color cardFace;
  final Color cardFaceBorder;
  final Color matchedBg;
  final Color matchedBorder;
  final Color panelBg;
  final Color panelBorder;
  final Color labelColor;

  const _ThemeColors({
    required this.bgStart,
    required this.bgEnd,
    required this.cardBack,
    required this.cardBackBorder,
    required this.cardFace,
    required this.cardFaceBorder,
    required this.matchedBg,
    required this.matchedBorder,
    required this.panelBg,
    required this.panelBorder,
    required this.labelColor,
  });
}
