import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../avurudu_node_painters.dart';

// 🙏 Elders Blessing Game — Respect elders, identify grandfather, choose word 'රට', color and offer betel leaf
class AvuruduEldersGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduEldersGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduEldersGame> createState() => _AvuruduEldersGameState();
}

class _AvuruduEldersGameState extends State<AvuruduEldersGame>
    with TickerProviderStateMixin {
  int _currentStep = 1; // 1: Identify Grandfather, 2: Select 'රට' word, 3: Color betel leaf
  bool _showError = false;
  String _errorMsg = '';
  bool _roundSuccess = false;

  // Step 1: Identify Grandfather
  final List<Map<String, dynamic>> _familyMembers = [
    {'id': 'mother', 'label': 'අම්මා', 'image': 'assets/images/mother.png', 'isCorrect': false},
    {'id': 'father', 'label': 'තාත්තා', 'image': 'assets/images/father.png', 'isCorrect': false},
    {'id': 'grandfather', 'label': 'සීයා', 'image': 'assets/images/grandfather.png', 'isCorrect': true},
    {'id': 'sister', 'label': 'අක්කා', 'image': 'assets/images/sister.png', 'isCorrect': false},
  ];

  // Step 2: Select word 'රට'
  final List<Map<String, dynamic>> _words = [
    {'text': 'කට', 'isCorrect': false},
    {'text': 'රට', 'isCorrect': true},
    {'text': 'බට', 'isCorrect': false},
  ];

  // Step 3: Color Betel Leaf
  Color _leafColor = Colors.white;
  Color _veinColor = const Color(0xFFEEEEEE);
  String _selectedPart = 'leaf'; // 'leaf' or 'vein'
  bool _round3Completed = false;

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _walkCtrl;
  
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;

  double get _babyProgress => _walkCtrl.value;

  @override
  void initState() {
    super.initState();
    TtsHelper.speak('වැඩිහිටියන් අතරින් සීයාව හඳුනාගෙන තෝරන්න.');
    _familyMembers.shuffle();
    _words.shuffle();

    _brainCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7)
        .animate(CurvedAnimation(parent: _brainCtrl, curve: Curves.easeInOut));

    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _walkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..addListener(() {
        setState(() {});
      });
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    _walkCtrl.dispose();
    super.dispose();
  }

  void _onFamilyMemberTap(Map<String, dynamic> member) {
    if (_roundSuccess || _currentStep != 1) return;

    if (member['isCorrect'] as bool) {
      setState(() {
        _roundSuccess = true;
        _showError = false;
      });
      TtsHelper.speak('විශිෂ්ටයි! ඔයා සීයාව හඳුනාගත්තා! ඊළඟ පියවරට යමු!');
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (!mounted) return;
        setState(() {
          _currentStep = 2;
          _roundSuccess = false;
        });
        TtsHelper.speak('බබාට සීයා ළඟට යන්න රට කියන වචනය නිවැරදිව තෝරන්න.');
      });
    } else {
      setState(() {
        _showError = true;
        _errorMsg = '❌ අයියෝ! එයා සීයා නෙවෙයි. සීයා කවුද කියලා ආයෙත් බලන්නකෝ!';
      });
      _shakeCtrl.forward(from: 0);
      TtsHelper.speak('අයියෝ! එයා සීයා නෙවෙයි. සුදු රැවුල තියෙන සීයාව තෝරන්න.');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _showError = false);
        }
      });
    }
  }

  void _onWordTap(Map<String, dynamic> word) {
    if (_roundSuccess || _currentStep != 2) return;

    if (word['isCorrect'] as bool) {
      setState(() {
        _roundSuccess = true;
        _showError = false;
      });
      TtsHelper.speak('හරිම දක්ෂයි! ඔයා රට වචනය තෝරාගත්තා! දැන් බබා සීයා ළඟට ආවා!');
      _walkCtrl.forward(from: 0.0);
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (!mounted) return;
        setState(() {
          _currentStep = 3;
          _roundSuccess = false;
        });
        _walkCtrl.reset();
        TtsHelper.speak('සීයාට දෙන්න බුලත් අත ලස්සනට පාට කරමු! නියැදියේ පෙනෙන පරිදි කොළය තද කොළ සහ නාරටිය ළා කොළ පාට කරන්න.');
      });
    } else {
      setState(() {
        _showError = true;
        _errorMsg = '❌ අයියෝ! "${word['text']}" නෙවෙයි. "රට" කියන වචනය නිවැරදිව තෝරන්නකෝ!';
      });
      _shakeCtrl.forward(from: 0);
      TtsHelper.speak('අයියෝ! ඒක නෙවෙයි. රට කියන වචනය තෝරන්න.');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _showError = false);
        }
      });
    }
  }

  void _submitColoring() {
    if (_currentStep != 3 || _round3Completed) return;

    // Correct colors:
    // Leaf body: Deep Green (Color(0xFF2E7D32))
    // Vein: Light Green (Color(0xFFC5E1A5))
    final bool isLeafCorrect = _leafColor == const Color(0xFF2E7D32);
    final bool isVeinCorrect = _veinColor == const Color(0xFFC5E1A5);

    if (isLeafCorrect && isVeinCorrect) {
      setState(() {
        _round3Completed = true;
        _showError = false;
        widget.activity.isCompleted = true;
      });
      _successCtrl.forward();
      TtsHelper.speak('නියමයි! ඔයා බුලත් අත ලස්සනට පාට කරලා සීයාට දුන්නා! දීර්ඝායුෂ ලැබේවා!');
    } else {
      setState(() {
        _showError = true;
        _errorMsg = '❌ වර්ණ වැරදියි! නියැදියේ පෙනෙන පරිදි නිවැරදි වර්ණ තෝරන්න!';
      });
      _shakeCtrl.forward(from: 0);
      TtsHelper.speak('වර්ණ වැරදියි! නියැදියේ පෙනෙන විදියට කොළයට තද කොළ පාටත් නාරටියට ළා කොළ පාටත් තෝරන්න.');
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) {
          setState(() => _showError = false);
        }
      });
    }
  }

  String get _speechText {
    if (_showError) {
      return _errorMsg;
    }
    if (_roundSuccess) {
      if (_currentStep == 1) {
        return '🌟 විශිෂ්ටයි! ඔයා සීයාව නිවැරදිව හඳුනාගත්තා! ඊළඟ පියවරට යමු!';
      } else if (_currentStep == 2) {
        return '🌟 හරිම දක්ෂයි! ඔයා "රට" වචනය නිවැරදිව තෝරාගත්තා! දැන් බබා සීයා ළඟට ආවා!';
      }
    }

    switch (_currentStep) {
      case 1:
        return '👵👴 වැඩිහිටියන් අතරින් සීයාව හඳුනාගෙන තෝරන්නකෝ!';
      case 2:
        return '🚶 බබාට සීයා සහ ආච්චි ළඟට යන්න "රට" කියන වචනය නිවැරදිව තෝරන්නකෝ!';
      case 3:
        if (_round3Completed) {
          return '✨ නියමයි! ඔයා බුලත් අත ලස්සනට පාට කරලා සීයාට දුන්නා! දීර්ඝායුෂ ලැබේවා! 🙏👵👴';
        }
        return '🎨 සීයාට දෙන්න බුලත් අත ලස්සනට පාට කරමු! නියැදියේ පෙනෙන පරිදි කොළය (තද කොළ) සහ නාරටිය (ළා කොළ) පාට කරන්නකෝ!';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF5D4037), // Cute deep brown title
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(skyTopColor: Color(0xFFFFD54F), skyMidColor: Color(0xFFFFF9C4), skyBotColor: Color(0xFFFFFFFF), backHillTopColor: Color(0xFFC5E1A5), foreHillTopColor: Color(0xFFD4E157)),
            ),
          ),
          SafeArea(
              child: Column(
                children: [
                  // ── Top Progress Dots ─────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (idx) {
                        final isCurrent = idx == _currentStep - 1;
                        final isPassed = idx < _currentStep - 1;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: isCurrent ? 24 : 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isPassed
                                ? Colors.green.shade400
                                : isCurrent
                                    ? Colors.brown.shade400
                                    : Colors.brown.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ),

                  // ── Central Scene (Changes per Step) ──────────────────
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: _buildCentralScene(size),
                    ),
                  ),

                  // ── Brain Speech Bubble ───────────────────────────────
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                        offset: Offset(0, _brainAnim.value), child: child),
                    child: AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(
                          offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                          child: child),
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.brown.shade200, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GestureDetector(onTap: () => TtsHelper.speak(_speechText), child: Image.asset('assets/images/brain_guide.png', height: 62,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧠',
                                    style: TextStyle(fontSize: 40)))),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: _showError
                                      ? const Color(0xFFFFEBEE)
                                      : _roundSuccess || _round3Completed
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: _showError
                                        ? Colors.red.shade200
                                        : _roundSuccess || _round3Completed
                                            ? Colors.green.shade300
                                            : Colors.brown.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  _speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _roundSuccess || _round3Completed
                                            ? Colors.green[800]
                                            : const Color(0xFF3E2723),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),

                  // ── Interaction Panels ────────────────────────────────
                  Expanded(
                    flex: 3,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: _buildInteractionPanel(size),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildCentralScene(Size size) {
    if (_currentStep == 1) {
      return AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amberAccent.withValues(
                          alpha: 0.1 + _glowAnim.value * 0.2),
                      blurRadius: 40 + _glowAnim.value * 20,
                      spreadRadius: 8,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.5),
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(65),
                        child: Image.asset(
                          'assets/images/grandfather.png',
                          width: 110,
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'සීයා (Grandfather) 👴',
                    style: TextStyle(
                      color: Color(0xFF3E2723),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    } else if (_currentStep == 2) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final startX = 20.0;
          final endX = width - 80.0;
          final pathWidth = endX - startX;
          
          final currentX = startX + _babyProgress * pathWidth;
          final currentY = -sin(_babyProgress * pi * 5).abs() * 12.0;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: WalkwayPainter(
                    startX: startX,
                    endX: endX,
                    stoneCount: 6,
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 35,
                child: const Text(
                  '👵👴',
                  style: TextStyle(fontSize: 52),
                ),
              ),
              Positioned(
                left: currentX,
                top: 40 + currentY,
                child: const Text(
                  '👶',
                  style: TextStyle(fontSize: 46),
                ),
              ),
              if (_roundSuccess)
                Positioned(
                  bottom: 5,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade300, width: 1),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_walk_rounded, color: Colors.green, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'මග විවෘතයි! 🚶✨',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    } else {
      // Step 3: Coloring Canvas
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Left side: Reference Image (Easel framed)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'නියැදිය (Reference)',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown),
              ),
              const SizedBox(height: 6),
              Container(
                width: 110,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7CCC8), // Wooden easel background
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF5D4037), // Dark wood frame
                      width: 5.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/betel_leaf.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Right side: Interactive Painting (Easel framed)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'ඔයාගේ කොළය (Your Leaf)',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown),
              ),
              const SizedBox(height: 6),
              Container(
                width: 110,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7CCC8), // Wooden easel background
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF5D4037), // Dark wood frame
                      width: 5.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomPaint(
                    painter: BetelLeafPainter(
                      leafColor: _leafColor,
                      veinColor: _veinColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildInteractionPanel(Size size) {
    if (_currentStep == 1) {
      return Column(
        children: [
          const Text('👵 වැඩිහිටියන් අතරින් සීයා තෝරන්න:',
              style: TextStyle(
                  color: Color(0xFF3E2723),
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _familyMembers.map((member) {
                return _buildFamilyMemberCard(member, size);
              }).toList(),
            ),
          ),
        ],
      );
    } else if (_currentStep == 2) {
      return Column(
        children: [
          const Text('📖 "රට" වචනය තෝරන්න:',
              style: TextStyle(
                  color: Color(0xFF3E2723),
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _words.map((word) {
                return GestureDetector(
                  onTap: () => _onTapWord(word),
                  child: Container(
                    width: size.width * 0.24,
                    height: size.width * 0.24,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, Colors.orange.shade50],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.orange.shade300,
                        width: 4.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.shade900.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.orange.shade100,
                          width: 2.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          word['text'] as String,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    } else {
      // Step 3
      if (_round3Completed) {
        return Center(
          child: ScaleTransition(
            scale: _successAnim,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                      completedActivity: widget.activity,
                      module: widget.module,
                    ),
                  ),
                ),
                icon: const Icon(Icons.star_rounded, size: 22),
                label: const Text('නියමයි! ඊළඟට යමු 🎉',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[500],
                  foregroundColor: const Color(0xFF3E2723),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          // Part selectors
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedPart = 'leaf'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _selectedPart == 'leaf'
                        ? const Color(0xFF5D4037)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'කොළය (Leaf)',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _selectedPart == 'leaf' ? Colors.white : const Color(0xFF5D4037)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _leafColor,
                          border: Border.all(color: Colors.grey, width: 0.5),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _selectedPart = 'vein'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _selectedPart == 'vein'
                        ? const Color(0xFF5D4037)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'නාරටිය (Vein)',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _selectedPart == 'vein' ? Colors.white : const Color(0xFF5D4037)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _veinColor,
                          border: Border.all(color: Colors.grey, width: 0.5),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Palette (Wooden Palette theme)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5D6A7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD7CCC8), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: _selectedPart == 'leaf'
                  ? [
                      _colorCircle(const Color(0xFF2E7D32)),
                      _colorCircle(const Color(0xFFD32F2F)),
                      _colorCircle(const Color(0xFF1976D2)),
                      _colorCircle(const Color(0xFFE65100)),
                    ]
                  : [
                      _colorCircle(const Color(0xFFC5E1A5)),
                      _colorCircle(const Color(0xFFFBC02D)),
                      _colorCircle(const Color(0xFF7B1FA2)),
                      _colorCircle(const Color(0xFF5D4037)),
                    ],
            ),
          ),
          const SizedBox(height: 8),

          // Submit button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitColoring,
              icon: const Icon(Icons.check_circle_outline, size: 20),
              label: const Text('සීයාට දෙමු 🎉',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      );
    }
  }

  void _onTapWord(Map<String, dynamic> word) {
    _onWordTap(word);
  }

  Widget _colorCircle(Color color) {
    final bool isSelected = _selectedPart == 'leaf'
        ? _leafColor == color
        : _veinColor == color;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_selectedPart == 'leaf') {
            _leafColor = color;
          } else {
            _veinColor = color;
          }
          _showError = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
              color: isSelected ? Colors.black : Colors.transparent,
              width: isSelected ? 3.0 : 0),
        ),
      ),
    );
  }

  Widget _buildFamilyMemberCard(Map<String, dynamic> member, Size size) {
    return GestureDetector(
      onTap: () => _onFamilyMemberTap(member),
      child: Container(
        width: size.width * 0.21,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.amber.shade100,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(4),
                child: Image.asset(
                  member['image'] as String,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              member['label'] as String,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Color(0xFF5D4037),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Betel Leaf Painter (බුලත් කොළය) ────────────────────────────────────────────────
class BetelLeafPainter extends CustomPainter {
  final Color leafColor;
  final Color veinColor;

  BetelLeafPainter({required this.leafColor, required this.veinColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw shadow
    final shadowPaint = Paint()
      ..color = Colors.black12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final shadowPath = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..cubicTo(w * 0.85, h * 0.1, w * 0.95, h * 0.5, w * 0.5, h * 0.9)
      ..cubicTo(w * 0.05, h * 0.5, w * 0.15, h * 0.1, w * 0.5, h * 0.1)
      ..close();
    canvas.drawPath(shadowPath.shift(const Offset(0, 3)), shadowPaint);

    // Draw leaf body
    final leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(shadowPath, leafPaint);

    // Draw leaf outline
    final borderPaint = Paint()
      ..color = Colors.green.shade800.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(shadowPath, borderPaint);

    // Draw veins
    final veinPaint = Paint()
      ..color = veinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Main center vein (නාරටිය)
    canvas.drawLine(
        Offset(w * 0.5, h * 0.15), Offset(w * 0.5, h * 0.82), veinPaint);

    // Branch veins
    canvas.drawLine(
        Offset(w * 0.5, h * 0.35), Offset(w * 0.72, h * 0.45), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.35), Offset(w * 0.28, h * 0.45), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.52), Offset(w * 0.76, h * 0.62), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.52), Offset(w * 0.24, h * 0.62), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.68), Offset(w * 0.68, h * 0.75), veinPaint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.68), Offset(w * 0.32, h * 0.75), veinPaint);
  }

  @override
  bool shouldRepaint(covariant BetelLeafPainter oldDelegate) {
    return oldDelegate.leafColor != leafColor ||
        oldDelegate.veinColor != veinColor;
  }
}

class WalkwayPainter extends CustomPainter {
  final double startX;
  final double endX;
  final int stoneCount;

  WalkwayPainter({
    required this.startX,
    required this.endX,
    required this.stoneCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.55;
    
    final pathPaint = Paint()
      ..color = const Color(0xFFD7CCC8).withValues(alpha: 0.7)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(Offset(startX + 20, y), Offset(endX - 20, y), pathPaint);

    final stonePaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..style = PaintingStyle.fill;
      
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15);

    final stepSize = (endX - startX) / (stoneCount - 1);
    for (int i = 0; i < stoneCount; i++) {
      final cx = startX + i * stepSize + 15;
      final cy = y + (i % 2 == 0 ? -4.0 : 4.0);
      
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 3), width: 34, height: 18),
        shadowPaint,
      );
      
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 32, height: 16),
        stonePaint,
      );

      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 24, height: 10),
        Paint()
          ..color = const Color(0xFFCFD8DC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
