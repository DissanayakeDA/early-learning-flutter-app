import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class EidShadowGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidShadowGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidShadowGame> createState() => _EidShadowGameState();
}

class _EidShadowGameState extends State<EidShadowGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _items = {
    '🕌': 'පල්ලිය',
    '🌙': 'අඩ සඳ',
    '⭐': 'තරුව',
    '🎈': 'බැලුම',
    '🎁': 'තෑග්ග',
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(-0.45, -0.08),
        end: const Alignment(0.45, 0.48),
        targets: const [
          Alignment(-0.45, -0.08),
          Alignment(0.45, 0.48),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_shadow_prompt.mp3');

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
      ThemeSounds.play('audio/themes/eid_shadow_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/eid_shadow_correct.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _matched.values.every((m) => m);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0A2E), // Deep midnight
              Color(0xFF1A0A4E), // Indigo night
              Color(0xFF2D1B69), // Rich purple
              Color(0xFF4A2080), // Violet
              Color(0xFF7B3F20), // Warm dusk horizon
              Color(0xFFB5601A), // Golden horizon
            ],
            stops: [0.0, 0.25, 0.45, 0.60, 0.80, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                            ThemeSounds.play('audio/themes/eid_shadow_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/eid_shadow_prompt.mp3');
                          }
                        },
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F3A60),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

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
                                return const SizedBox(height: 80, width: 80);
                              }
                              return Draggable<String>(
                                data: item,
                                onDraggableCanceled: (_, __) =>
                                    ThemeSounds.playWrongVoice(),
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
                                              color: const Color(0xFFFFD166),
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
              if (isCompleted)
                AutoNavigateOverlay(
                  activity: widget.activity,
                  module: widget.module,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
