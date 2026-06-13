import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../avurudu_node_painters.dart';

// 🙏 Elders Blessing Game — Color betel leaf, offer to grandparents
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
  int _currentStep = 1; // 1: Color betel leaf, 2: Offer to grandparents
  bool _isCompleted = false;

  // Step 1: Color Betel Leaf
  Color _leafColor = Colors.white;
  Color _veinColor = const Color(0xFFEEEEEE);
  bool _isColored = false;

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(_speechText);

    _brainCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7)
        .animate(CurvedAnimation(parent: _brainCtrl, curve: Curves.easeInOut));

    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _brainCtrl.dispose();
    _successCtrl.dispose();
    super.dispose();
  }

  void _colorLeaf() {
    if (_isColored || _currentStep != 1) return;
    
    setState(() {
      _leafColor = const Color(0xFF2E7D32);
      _veinColor = const Color(0xFFC5E1A5);
      _isColored = true;
    });
    
    _successCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _currentStep = 2;
        });
        TtsHelper.speak(_speechText);
      }
    });
  }

  void _offerLeaf() {
    if (_currentStep != 2) return;
    
    setState(() {
      _isCompleted = true;
    });
    
    TtsHelper.speak(_speechText);
    _successCtrl.forward(from: 0);
    
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => AvuruduCompletionScreen(
                  completedActivity: widget.activity, module: widget.module)));
    });
  }

  String get _speechText {
    if (_isCompleted) {
      return '✨ සුබ අලුත් අවුරුද්දක් වේවා! බුදු සරණයි! 🙏';
    }
    if (_currentStep == 1) {
      return '🎨 වැඩිහිටියන්ට දෙන්න බුලත් අත ලස්සනට පාට කරමු!';
    } else {
      return '🙏 පාට කළ බුලත් අත ආච්චිටයි සීයාටයි දීලා වඳින්න!';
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
        foregroundColor: const Color(0xFF5D4037),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(
                  skyTopColor: Color(0xFFFFD54F),
                  skyMidColor: Color(0xFFFFF9C4),
                  skyBotColor: Color(0xFFFFFFFF),
                  backHillTopColor: Color(0xFFC5E1A5),
                  foreHillTopColor: Color(0xFFD4E157)),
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
                    children: List.generate(2, (idx) {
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

                // ── Central Scene ─────────────────────────────────────
                Expanded(
                  flex: 5,
                  child: Center(
                    child: _currentStep == 1 ? _buildColoringStage() : _buildOfferingStage(),
                  ),
                ),

                // ── Brain Speech Bubble ───────────────────────────────
                AnimatedBuilder(
                  animation: _brainAnim,
                  builder: (_, child) => Transform.translate(
                      offset: Offset(0, _brainAnim.value), child: child),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.brown.shade200, width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(children: [
                        GestureDetector(
                            onTap: () => TtsHelper.speak(_speechText),
                            child: Image.asset('assets/images/brain_guide.png',
                                height: 62,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧠',
                                    style: TextStyle(fontSize: 40)))),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: _isCompleted ? const Color(0xFFE8F5E9) : Colors.white,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                              border: Border.all(
                                color: _isCompleted ? Colors.green.shade300 : Colors.brown.shade200,
                                width: 1.5,
                              ),
                            ),
                            child: HighlightedTtsText(
                              text: _speechText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _isCompleted ? Colors.green[800] : const Color(0xFF3E2723),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),

                // ── Interaction Panel ─────────────────────────────────
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8), width: 1.5),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: _currentStep == 1 ? _buildColoringTools() : _buildOfferingTools(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColoringStage() {
    return GestureDetector(
      onTap: _colorLeaf,
      child: Container(
        width: 200,
        height: 250,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.brown.shade200, width: 2),
        ),
        padding: const EdgeInsets.all(16),
        child: CustomPaint(
          painter: BetelLeafPainter(
            leafColor: _leafColor,
            veinColor: _veinColor,
          ),
        ),
      ),
    );
  }

  Widget _buildOfferingStage() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGrandparent('mother.png', 'ආච්චි'),
                _buildGrandparent('grandfather.png', 'සීයා'),
              ],
            ),
            const SizedBox(height: 20),
            if (_isCompleted)
              ScaleTransition(
                scale: _successAnim,
                child: const Text('🙏', style: TextStyle(fontSize: 80)),
              )
            else
              DragTarget<String>(
                onAcceptWithDetails: (details) {
                  if (details.data == 'leaf') {
                    _offerLeaf();
                  }
                },
                builder: (context, candidateData, rejectedData) {
                  return Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: candidateData.isNotEmpty
                          ? Colors.green.shade50
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: candidateData.isNotEmpty
                            ? Colors.green
                            : Colors.brown.shade200,
                        width: 2,
                        style: candidateData.isNotEmpty
                            ? BorderStyle.solid
                            : BorderStyle.solid, // Using solid, could be dashed but keeping it simple
                      ),
                    ),
                    alignment: Alignment.center,
                    child: candidateData.isNotEmpty
                        ? const Text('👇', style: TextStyle(fontSize: 40))
                        : const Text('මෙතැනට දෙන්න',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.brown)),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildGrandparent(String asset, String label) {
    return Column(
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.8),
            border: Border.all(color: Colors.brown.shade300, width: 3),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 3)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(55),
            child: Image.asset(
              'assets/images/$asset',
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF3E2723),
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildColoringTools() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'ඔබන්න (Tap to Color)',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown),
        ),
        const SizedBox(height: 15),
        GestureDetector(
          onTap: _colorLeaf,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: const Icon(Icons.format_paint_rounded, color: Colors.white, size: 40),
          ),
        ),
      ],
    );
  }

  Widget _buildOfferingTools() {
    if (_isCompleted) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                        completedActivity: widget.activity,
                        module: widget.module)));
          },
          icon: const Icon(Icons.star_rounded, size: 22),
          label: const Text('නියමයි! ඊළඟට යමු 🎉',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber[500],
            foregroundColor: const Color(0xFF4A148C),
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 30),
            elevation: 8,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      );
    }

    return Center(
      child: Draggable<String>(
        data: 'leaf',
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 120,
            height: 150,
            child: CustomPaint(
              painter: BetelLeafPainter(
                leafColor: const Color(0xFF2E7D32),
                veinColor: const Color(0xFFC5E1A5),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: SizedBox(
            width: 100,
            height: 120,
            child: CustomPaint(
              painter: BetelLeafPainter(
                leafColor: const Color(0xFF2E7D32),
                veinColor: const Color(0xFFC5E1A5),
              ),
            ),
          ),
        ),
        child: SizedBox(
          width: 100,
          height: 120,
          child: CustomPaint(
            painter: BetelLeafPainter(
              leafColor: const Color(0xFF2E7D32),
              veinColor: const Color(0xFFC5E1A5),
            ),
          ),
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
