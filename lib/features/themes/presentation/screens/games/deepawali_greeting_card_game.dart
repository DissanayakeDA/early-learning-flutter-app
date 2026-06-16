import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import 'deepawali_grand_finale_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DeepawaliGreetingCardGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliGreetingCardGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliGreetingCardGame> createState() =>
      _DeepawaliGreetingCardGameState();
}

class _DeepawaliGreetingCardGameState extends State<DeepawaliGreetingCardGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<Map<String, dynamic>> _itemsToShare = [
    {'id': 'sweets', 'emoji': '🥮', 'label': 'රසකැවිලි'},
    {'id': 'gift', 'emoji': '🎁', 'label': 'තෑග්ග'},
    {'id': 'diya', 'emoji': '🪔', 'label': 'පහන'},
  ];

  final Set<String> _sharedItems = {};

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_greeting_card_prompt.mp3');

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
    if (_sharedItems.length == _itemsToShare.length) {
      return 'ගොඩක් හොඳයි! යාළුවන්ට උදව් කරන එක හරිම වටිනවා.';
    }
    return 'දීපාවලි සුබපැතුම් පත යාළුවාගේ අතට දෙමු.';
  }

  void _onItemShared(String id) {
    if (_sharedItems.contains(id)) return;

    setState(() {
      _sharedItems.add(id);
    });

    if (_sharedItems.length == _itemsToShare.length) {
      ThemeSounds.play('audio/themes/deepawali_greeting_card_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _sharedItems.length == _itemsToShare.length;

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
              Color(0xFF3A0CA3), // Deep Purple
              Color(0xFFF72585), // Pink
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
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_greeting_card_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_greeting_card_prompt.mp3');
                          }
                        },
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

              // --- Friend / Sharing Zone ---
              Expanded(
                flex: 3,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('👧💖👦',
                                  style: TextStyle(fontSize: 100)),
                              const SizedBox(height: 20),
                              const Text(
                                'යාළුවොත් එක්ක සතුටින්!',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                        )
                      : DragTarget<String>(
                          onWillAcceptWithDetails: (details) =>
                              !_sharedItems.contains(details.data),
                          onAcceptWithDetails: (details) =>
                              _onItemShared(details.data),
                          builder: (context, candidateData, rejectedData) {
                            final isHovering = candidateData.isNotEmpty;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 250,
                              height: 250,
                              decoration: BoxDecoration(
                                color: isHovering
                                    ? Colors.white54
                                    : Colors.white30,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isHovering
                                      ? const Color(0xFFFFB703)
                                      : Colors.white60,
                                  width: isHovering ? 8 : 4,
                                ),
                                boxShadow: isHovering
                                    ? const [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 20)
                                      ]
                                    : [],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Text('🧒',
                                      style: TextStyle(
                                          fontSize: 120)), // Friend emoji
                                  if (isHovering)
                                    const Positioned(
                                      top: 20,
                                      child: Text('❤️',
                                          style: TextStyle(fontSize: 40)),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),

              // --- Draggables Area ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFFFFB703), width: 3),
                  ),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: _itemsToShare.map((item) {
                                final isShared =
                                    _sharedItems.contains(item['id']);
                                if (isShared) {
                                  return const SizedBox(
                                      width: 100, height: 100);
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Draggable<String>(
                                    data: item['id'] as String,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(item['emoji'] as String,
                                          style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item['emoji'] as String,
                                          style: const TextStyle(fontSize: 70)),
                                    ),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 8,
                                              offset: Offset(0, 4))
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(item['emoji'] as String,
                                            style:
                                                const TextStyle(fontSize: 60)),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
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
