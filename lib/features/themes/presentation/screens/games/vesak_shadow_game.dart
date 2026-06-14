import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';

class VesakShadowGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakShadowGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakShadowGame> createState() => _VesakShadowGameState();
}

class _VesakShadowGameState extends State<VesakShadowGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _items = {
    '🏮': 'වෙසක් කූඩුව',
    '🪷': 'නෙළුම් මල',
    '🌕': 'හඳ',
    '☸️': 'ධර්ම චක්‍රය',
    '🚩': 'බෞද්ධ කොඩිය',
  };

  List<String> _shuffledDraggables = [];
  List<String> _shuffledTargets = [];
  final Map<String, bool> _matched = {};

  @override
  void initState() {
    super.initState();
    _shuffledDraggables = _items.keys.toList()..shuffle();
    _shuffledTargets = _items.keys.toList()..shuffle();

    for (var key in _items.keys) {
      _matched[key] = false;
    }

    TtsHelper.speak(_speechText);

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_matched.values.every((m) => m)) {
      return 'සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onMatch(String item) {
    setState(() {
      _matched[item] = true;
    });

    if (_matched.values.every((m) => m)) {
      TtsHelper.speak('සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා.');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      TtsHelper.speak('හරි! ඒක ${_items[item]}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1D3557), // Dark blue night
              Color(0xFF457B9D), // Light blue night
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => TtsHelper.speak(_speechText),
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A1F2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isCompleted)
                Expanded(
                  child: Center(
                    child: ScaleTransition(
                      scale: _successAnim,
                      child: Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: const Color(0xFFFFB703), width: 5),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black26,
                                blurRadius: 20,
                                offset: Offset(0, 10))
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🎉', style: TextStyle(fontSize: 80)),
                            const SizedBox(height: 16),
                            const Text(
                              'නියමයි!',
                              style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF3A0CA3)),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AvuruduCompletionScreen(
                                    completedActivity: widget.activity,
                                    module: widget.module,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.star, color: Colors.white),
                              label: const Text('ඉදිරියට',
                                  style: TextStyle(fontSize: 20)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFD166),
                                foregroundColor: const Color(0xFF1D3557),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 30, vertical: 15),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        // Draggables (Colored items)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _shuffledDraggables.map((item) {
                              if (_matched[item]!) {
                                return const SizedBox(
                                    height: 80,
                                    width: 80); // Empty space if matched
                              }
                              return Draggable<String>(
                                data: item,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Text(item,
                                      style: const TextStyle(fontSize: 80)),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: Text(item,
                                      style: const TextStyle(fontSize: 70)),
                                ),
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 8,
                                          offset: Offset(0, 4))
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(item,
                                        style: const TextStyle(fontSize: 50)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        // DragTargets (Shadows)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _shuffledTargets.map((item) {
                              final isMatched = _matched[item]!;
                              return DragTarget<String>(
                                onWillAcceptWithDetails: (details) =>
                                    details.data == item,
                                onAcceptWithDetails: (details) {
                                  _onMatch(details.data);
                                },
                                builder:
                                    (context, candidateData, rejectedData) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: isMatched
                                          ? Colors.white
                                          : Colors.black.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(16),
                                      border: candidateData.isNotEmpty
                                          ? Border.all(
                                              color: const Color(0xFFFFB703),
                                              width: 4)
                                          : null,
                                      boxShadow: isMatched
                                          ? [
                                              const BoxShadow(
                                                  color: Colors.yellow,
                                                  blurRadius: 10,
                                                  spreadRadius: 2)
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: isMatched
                                          ? Text(item,
                                              style:
                                                  const TextStyle(fontSize: 50))
                                          // Display the shadow by making the text black or using color filter
                                          : ColorFiltered(
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                Colors.black,
                                                BlendMode.srcIn,
                                              ),
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 50)),
                                            ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
