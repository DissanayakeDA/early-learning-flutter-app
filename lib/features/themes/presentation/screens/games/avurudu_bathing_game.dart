import 'package:flutter/material.dart';
import 'dart:math';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

class AvuruduBathingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;
  const AvuruduBathingGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduBathingGame> createState() => _AvuruduBathingGameState();
}

class _AvuruduBathingGameState extends State<AvuruduBathingGame>
    with TickerProviderStateMixin {
  // Phases: 1=Story  2=Bucket Search
  int _phase = 1;

  // Phase 1 Spelling game
  int _nextLetterIndex = 0;
  bool _spelledWord = false;
  final List<String> _targetLetters = ['අ', 'ම්', 'මා'];
  final List<String> _letterPool = ['අ', 'ම', 'ම්', 'ක', 'මා', 'ප'];
  String _hintText = "පළමු අකුර 'අ' සොයන්න! 🔍";
  bool _showErrorHint = false;

  // Petals
  late AnimationController _petalController;
  final List<_Petal> _petals = [];

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(_speechText);

    _petalController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();

    final rng = Random();
    for (int i = 0; i < 10; i++) {
      _petals.add(_Petal(
        x: rng.nextDouble(),
        speed: 0.3 + rng.nextDouble() * 0.4,
        size: 8 + rng.nextDouble() * 12,
        offset: rng.nextDouble(),
        color: [
          const Color(0xFFFF6B9D),
          const Color(0xFFFFB347),
          const Color(0xFFFFF176),
          const Color(0xFFE91E8C),
        ][rng.nextInt(4)],
      ));
    }
  }

  String get _speechText {
    if (_phase == 2) {
      if (_showErrorHint) return 'අයියෝ වැරදියි! වතුර බාල්දිය තෝරන්නකෝ!';
      return 'අම්මාට ළිඳෙන් වතුර අදින්න බාල්දියක් ඕනේ. අපි බාල්දිය හොයමුද බබෝ?';
    } else {
      if (_spelledWord)
        return 'නියමයි! අම්මා කියලා හැදුවා! පරණ අවුරුද්දට ස්නානය කරලා අලුත් අවුරුද්දට ලෑස්ති වෙමු!';
      if (_showErrorHint)
        return 'වැරදියි බබෝ! ඊළඟට ඕනෑ කරන්නේ ${_targetLetters[_nextLetterIndex]} අකුරයි. ඒක තෝරන්න.';
      if (_nextLetterIndex > 0)
        return 'නියමයි! ඊළඟ අකුර ${_targetLetters[_nextLetterIndex]} සොයමු!';
      return 'ළිඳ ළඟ බබා ඉන්නවා. අම්මා නාවන්න ලෑස්ති වෙනවා. අම්මා කියන වචනය හදන්න පළමු අකුර අ යන්න තෝරන්න.';
    }
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _petalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _petalController,
        builder: (context, _) {
          return Stack(
            children: [
              _buildBackground(),
              ..._buildPetals(context),
              SafeArea(
                child: Column(
                  children: [
                    _buildTopBar(context),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: _phase == 1 ? _buildPhase1() : _buildPhase2(),
                      ),
                    ),
                    _buildBrainMascot(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Top bar ───────────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  shape: BoxShape.circle),
              padding: const EdgeInsets.all(8),
              child:
                  const Icon(Icons.arrow_back, color: Colors.brown, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(widget.activity.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                      fontSize: 15)),
            ),
          ),
          // Phase indicator
          const SizedBox(width: 10),
          Row(
            children: List.generate(2, (i) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _phase > i
                      ? Colors.orange
                      : Colors.white.withOpacity(0.5),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Background ────────────────────────────────────────────────────────────
  Widget _buildBackground() {
    return const Positioned.fill(
      child: CustomPaint(
        painter: AvuruduGardenPainter(),
      ),
    );
  }

  Widget _buildTree(double h) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: h * 0.7,
        height: h,
        decoration: const BoxDecoration(
          color: Color(0xFF2E7D32),
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
      ),
      Container(width: 10, height: h * 0.25, color: const Color(0xFF8D6E63)),
    ]);
  }

  // ── Petals ────────────────────────────────────────────────────────────────
  List<Widget> _buildPetals(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return _petals.map((p) {
      final progress = ((_petalController.value + p.offset) * p.speed) % 1.0;
      final y = -p.size + (size.height + p.size * 2) * progress;
      final x = p.x * size.width + sin(progress * pi * 3) * 18;
      return Positioned(
        left: x,
        top: y,
        child: Opacity(
          opacity: 0.65,
          child: Container(
            width: p.size,
            height: p.size,
            decoration: BoxDecoration(
                color: p.color, borderRadius: BorderRadius.circular(p.size)),
          ),
        ),
      );
    }).toList();
  }

  // ── Phase 1: Story ────────────────────────────────────────────────────────
  Widget _buildPhase1() {
    return SingleChildScrollView(
      key: const ValueKey(1),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Well bath scene card
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.35),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              children: [
                // Well bath image replaced by custom vector painter
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12.0),
                      child: AspectRatio(
                        aspectRatio: 1.3,
                        child: CustomPaint(
                          painter: CuteBathChildPainter(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Question / Instruction
                const Text(
                  'ඇයි අපි නාන්නේ? 🤔',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE65100),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  "ළිඳ ළඟ බබා ඉන්නවා. අම්මා නාවන්න ලෑස්ති වෙනවා.\n'අ - ම් - ම්' - 'මා' අකුරු තෝරලා පෙන්වන්න!",
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                      height: 1.3),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Spelled Word Slots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final isRevealed = _nextLetterIndex > index;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isRevealed
                            ? const Color(0xFFFFE082)
                            : Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isRevealed
                              ? const Color(0xFFFFB300)
                              : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isRevealed ? _targetLetters[index] : '?',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isRevealed
                              ? const Color(0xFFE65100)
                              : Colors.grey.shade600,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Feedback/Hint/Explanation Area
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _spelledWord
                ? Container(
                    key: const ValueKey('explanation'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: Colors.green.shade300, width: 2.5),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '🎉 නියමයි! \'අම්මා\' කියලා හැදුවා!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'පරණ අවුරුද්ද සඳහා ස්නානය කිරීම 🚿',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'පසුගිය වසරේ අසුබ දේවල් ඉවත් කර පිරිසිදුව නව වසරට පිවිසීම සඳහා.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : Container(
                    key: const ValueKey('hint'),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _showErrorHint
                          ? Colors.red.shade50
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _showErrorHint
                            ? Colors.red.shade200
                            : Colors.blue.shade200,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      _hintText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _showErrorHint
                            ? Colors.red.shade700
                            : Colors.blue.shade800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
          const SizedBox(height: 16),

          // Letter pool or Next Button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _spelledWord
                ? ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _phase = 2;
                        _showErrorHint = false;
                      });
                    },
                    icon: const Icon(Icons.shower, size: 24),
                    label: const Text(
                      'අපි නාන්නට යමු! 🚿',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      elevation: 5,
                    ),
                  )
                : Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _letterPool.map((letter) {
                      return GestureDetector(
                        onTap: () => _onLetterTap(letter),
                        child: Container(
                          width: 55,
                          height: 55,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color(0xFFFFB74D), width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            letter,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  void _onLetterTap(String letter) {
    if (_spelledWord) return;

    final correctLetter = _targetLetters[_nextLetterIndex];
    if (letter == correctLetter) {
      setState(() {
        _nextLetterIndex++;
        _showErrorHint = false;
        if (_nextLetterIndex == 3) {
          _spelledWord = true;
        } else {
          final next = _targetLetters[_nextLetterIndex];
          _hintText = "නියමයි! 🌟 ඊළඟ අකුර '$next' සොයන්න! 🔍";
        }
      });
    } else {
      setState(() {
        _showErrorHint = true;
        _hintText =
            "අනේ! වැරදියි. ඊළඟට ඕනෑ කරන්නේ '${correctLetter}' අකුරයි! ❌";
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _showErrorHint) {
          setState(() {
            _showErrorHint = false;
            _hintText = "ඊළඟ අකුර '${correctLetter}' සොයන්න! 🔍";
          });
        }
      });
    }
  }

  // ── Phase 2: Selection ────────────────────────────────────────────────────
  Widget _buildPhase2() {
    return SingleChildScrollView(
      key: const ValueKey(2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Well bath scene card (Same as Phase 1)
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.35), // Glassy background
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(12.0),
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: CustomPaint(
                    painter: CuteBathChildPainter(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          _buildBubble(
            'අම්මාට ළිඳෙන් වතුර අදින්න බාල්දියක් ඕනේ.\nඅපි බාල්දිය හොයමුද බබෝ? 🪣',
            const Color(0xFF1565C0),
          ),
          const SizedBox(height: 24),

          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              _buildSelectionItem('🧼', 'සබන්', false),
              _buildSelectionItem('🪣', 'බාල්දිය', true),
              _buildSelectionItem('🥥', 'පොල්', false),
              _buildSelectionItem('🏺', 'කළය', false),
              _buildSelectionItem('🧹', 'කොස්ස', false),
              _buildSelectionItem('🌸', 'මල්', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionItem(String emoji, String name, bool isCorrect) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: () {
        if (isCorrect) {
          setState(() {
            widget.activity.isCompleted = true;
          });
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AvuruduCompletionScreen(
                completedActivity: widget.activity,
                module: widget.module,
              ),
            ),
          );
        } else {
          setState(() {
            _showErrorHint = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('වැරදියි! වතුර බාල්දිය (🪣) හොයන්න!'),
              backgroundColor: Colors.red.shade600,
              duration: const Duration(seconds: 1),
            ),
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) setState(() => _showErrorHint = false);
          });
        }
      },
      child: Container(
        width: size.width * 0.26,
        height: 135,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.blue.shade200,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.shade900.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1565C0),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _buildBubble(String text, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.93),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 3),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1.35),
          textAlign: TextAlign.center),
    );
  }

  Widget _buildBrainMascot() {
    final bool isCompleted = _spelledWord && _phase == 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _showErrorHint
                ? Colors.red.shade400
                : (isCompleted
                    ? Colors.green.shade400
                    : Colors.orange.shade400),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _showErrorHint
                  ? Colors.red.withOpacity(0.2)
                  : (isCompleted
                      ? Colors.green.withOpacity(0.2)
                      : Colors.orange.withOpacity(0.2)),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => TtsHelper.speak(_speechText),
              child: Image.asset('assets/images/fairy_guide.png',
                  height: 65,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Text('🧚', style: TextStyle(fontSize: 42))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: _showErrorHint
                      ? const Color(0xFFFFEBEE)
                      : (isCompleted ? const Color(0xFFE8F5E9) : Colors.white),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                  border: Border.all(
                    color: _showErrorHint
                        ? Colors.red.shade200
                        : (isCompleted
                            ? Colors.green.shade300
                            : Colors.orange.shade200),
                    width: 1.5,
                  ),
                ),
                child: HighlightedTtsText(
                  text: _speechText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _showErrorHint
                        ? Colors.red[800]
                        : (isCompleted
                            ? Colors.green[800]
                            : const Color(0xFFE65100)),
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Petal data ─────────────────────────────────────────────────────────────────
class _Petal {
  final double x, speed, size, offset;
  final Color color;
  const _Petal(
      {required this.x,
      required this.speed,
      required this.size,
      required this.offset,
      required this.color});
}
