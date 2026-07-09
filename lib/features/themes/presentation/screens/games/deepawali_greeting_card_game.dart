import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.08),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.08),
        ],
      );
    });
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
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_greeting_card_completed.mp3');
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_greeting_card_prompt.mp3');
                  }
                },
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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
                                  style: TextStyle(fontSize: 100, fontFamily: 'Roboto')),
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
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                color: isHovering
                                    ? Colors.white.withValues(alpha: 0.35)
                                    : Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isHovering
                                      ? const Color(0xFFFFB703)
                                      : Colors.white60,
                                  width: isHovering ? 6 : 3.5,
                                ),
                                boxShadow: isHovering
                                    ? [
                                        BoxShadow(
                                            color: const Color(0xFFFFB703).withValues(alpha: 0.4),
                                            blurRadius: 24)
                                      ]
                                    : [],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Text('🧒',
                                      style: TextStyle(
                                          fontSize: 120, fontFamily: 'Roboto')),
                                  if (isHovering)
                                    const Positioned(
                                      top: 20,
                                      child: Text('❤️',
                                          style: TextStyle(fontSize: 40, fontFamily: 'Roboto')),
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
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFFB703).withValues(alpha: 0.7),
                      width: 3.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB703).withValues(alpha: 0.15),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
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
                                          style: const TextStyle(fontSize: 80, fontFamily: 'Roboto')),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item['emoji'] as String,
                                          style: const TextStyle(fontSize: 70, fontFamily: 'Roboto')),
                                    ),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFFFB703).withValues(alpha: 0.4),
                                          width: 1.5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 6,
                                              offset: Offset(0, 3))
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(item['emoji'] as String,
                                            style:
                                                const TextStyle(fontSize: 44, fontFamily: 'Roboto')),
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
