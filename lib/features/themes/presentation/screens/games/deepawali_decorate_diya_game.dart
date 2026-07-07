import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';

class PlacedDecoration {
  final String emoji;
  final Offset position;

  PlacedDecoration({required this.emoji, required this.position});
}

class DeepawaliDecorateDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliDecorateDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliDecorateDiyaGame> createState() =>
      _DeepawaliDecorateDiyaGameState();
}

class _DeepawaliDecorateDiyaGameState extends State<DeepawaliDecorateDiyaGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<String> _decorations = ['✨', '🌺', '🎨', '🌟', '🏵️'];
  final List<PlacedDecoration> _placedItems = [];
  final GlobalKey _targetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.05),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.05),
        ],
      );
    });
    ThemeSounds.play('audio/themes/deepawali_decorate_diya_prompt.mp3');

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
    if (_placedItems.length >= 5) {
      return 'හරිම ලස්සනයි! ඔයාගේ පහන නියමයි.';
    }
    return 'ඔයාගේ පහන ලස්සනට සරසමු.';
  }

  void _onAcceptDecoration(String emoji, Offset localPosition) {
    setState(() {
      _placedItems.add(PlacedDecoration(emoji: emoji, position: localPosition));
    });

    if (_placedItems.length == 5) {
      ThemeSounds.playCorrectVoice();
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.length >= 5;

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
                  if (_placedItems.length >= 5) {
                    ThemeSounds.playCorrectVoice();
                  } else {
                    ThemeSounds.play('audio/themes/deepawali_decorate_diya_prompt.mp3');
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

              // --- Main Game Area (The Diya) ---
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DragTarget<String>(
                    key: _targetKey,
                    onWillAcceptWithDetails: (details) => !isCompleted,
                    onAcceptWithDetails: (details) {
                      final RenderBox? targetBox = _targetKey.currentContext?.findRenderObject() as RenderBox?;
                      if (targetBox != null) {
                        final localPos = targetBox.globalToLocal(details.offset);
                        // Center the emoji (roughly subtracting 25px)
                        _onAcceptDecoration(details.data, Offset(localPos.dx - 25, localPos.dy - 25));
                      }
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Base Diya Emoji (huge)
                          Container(
                            decoration: BoxDecoration(
                              color: candidateData.isNotEmpty
                                  ? Colors.white24
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🪔',
                                style: TextStyle(fontSize: 250, fontFamily: 'Roboto')),
                          ),

                          // Placed Decorations
                          ..._placedItems.map((item) {
                            return Positioned(
                              left: item.position.dx,
                              top: item.position.dy,
                              child: Text(item.emoji,
                                  style: const TextStyle(fontSize: 40, fontFamily: 'Roboto')),
                            );
                          }),

                          // Success Overlay
                          if (isCompleted)
                            AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // --- Draggable Decorations Area ---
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
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _decorations.map((emoji) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Draggable<String>(
                              data: emoji,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 60, fontFamily: 'Roboto')),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Text(emoji,
                                    style: const TextStyle(fontSize: 50, fontFamily: 'Roboto')),
                              ),
                              child: Container(
                                width: 76,
                                height: 76,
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
                                  child: Text(emoji,
                                      style: const TextStyle(fontSize: 40, fontFamily: 'Roboto')),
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
