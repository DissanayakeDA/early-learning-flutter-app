import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

// Reuse the HiddenItem model, but keeping it localized or just duplicate it here for simplicity
class StarHiddenItem {
  final String emoji;
  final String name;
  final Offset position; // 0.0 to 1.0 for x and y
  bool isFound;

  StarHiddenItem({
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class DeepawaliFindingStarGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliFindingStarGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliFindingStarGame> createState() =>
      _DeepawaliFindingStarGameState();
}

class _DeepawaliFindingStarGameState extends State<DeepawaliFindingStarGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<StarHiddenItem> _items = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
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

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Scattered stars
    _items = [
      StarHiddenItem(
          emoji: '✨', name: 'තරුව', position: const Offset(0.1, 0.2)),
      StarHiddenItem(
          emoji: '✨', name: 'තරුව', position: const Offset(0.8, 0.1)),
      StarHiddenItem(
          emoji: '✨', name: 'තරුව', position: const Offset(0.3, 0.7)),
      StarHiddenItem(
          emoji: '✨', name: 'තරුව', position: const Offset(0.9, 0.8)),
      StarHiddenItem(
          emoji: '✨', name: 'තරුව', position: const Offset(0.6, 0.4)),
    ];
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      return 'සුපිරි! ඔයා හැම තරුවක්ම හොයාගත්තා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemTap(StarHiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      TtsHelper.speak('සුපිරි! ඔයා හැම තරුවක්ම හොයාගත්තා.');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      TtsHelper.speak('හරිම හොඳයි! තව $remaining යි.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);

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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF03045E), // Deep Night Blue
              Color(0xFF0077B6), // Ocean Blue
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

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _items.map((item) {
                      return Opacity(
                        opacity: item.isFound ? 1.0 : 0.3,
                        child: Text(item.emoji,
                            style: const TextStyle(fontSize: 40)),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // --- Game Area ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox.expand(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),

                        // Decorative background elements (Moon, Clouds, Fireworks)
                        Positioned(
                          left: 10,
                          top: 20,
                          child: Opacity(
                            opacity: 0.8,
                            child: const Text('🌙',
                                style: TextStyle(fontSize: 100)),
                          ),
                        ),
                        Positioned(
                          right: -10,
                          bottom: 60,
                          child: Opacity(
                            opacity: 0.6,
                            child: const Text('🎆',
                                style: TextStyle(fontSize: 150)),
                          ),
                        ),
                        Positioned(
                          left: 40,
                          bottom: 40,
                          child: Opacity(
                            opacity: 0.5,
                            child: const Text('☁️',
                                style: TextStyle(fontSize: 80)),
                          ),
                        ),

                        // Hidden Items
                        ..._items.map((item) {
                          return Positioned(
                            left: item.position.dx *
                                (size.width - 100), // padding
                            top: item.position.dy *
                                (size.height * 0.45), // safe bounds
                            child: GestureDetector(
                              onTap: () => _onItemTap(item),
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 500),
                                opacity: item.isFound
                                    ? 1.0
                                    : 0.7, // Slightly dim when hidden
                                child: AnimatedScale(
                                  scale: item.isFound ? 1.3 : 1.0,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.elasticOut,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: item.isFound
                                        ? BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.5),
                                            shape: BoxShape.circle,
                                            boxShadow: const [
                                              BoxShadow(
                                                  color: Colors.yellow,
                                                  blurRadius: 20,
                                                  spreadRadius: 5)
                                            ],
                                          )
                                        : null,
                                    child: Text(item.emoji,
                                        style: const TextStyle(fontSize: 50)),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay
                        if (isCompleted)
                          Positioned.fill(
                            child: Center(
                              child: ScaleTransition(
                                scale: _successAnim,
                                child: Container(
                                  padding: const EdgeInsets.all(30),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                        color: const Color(0xFFFFB703),
                                        width: 5),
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
                                      const Text('🎉',
                                          style: TextStyle(fontSize: 80)),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'නියමයි!',
                                        style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0077B6)),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AvuruduCompletionScreen(
                                              completedActivity:
                                                  widget.activity,
                                              module: widget.module,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(Icons.star,
                                            color: Colors.white),
                                        label: const Text('ඉදිරියට',
                                            style: TextStyle(fontSize: 20)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFFB703),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 30, vertical: 15),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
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
