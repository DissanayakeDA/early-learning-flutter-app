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
  bool _isNarrating = true;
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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final duration = await ThemeSounds.playPrompt('audio/themes/eid_shadow_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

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

  Widget _buildGuideOverlay() {
    if (_matched.values.every((m) => m)) return const SizedBox.shrink();

    final unmatchedItem = _shuffledDraggables.firstWhere((item) => !_matched[item]!);
    final fromIndex = _shuffledDraggables.indexOf(unmatchedItem);
    final toIndex = _shuffledTargets.indexOf(unmatchedItem);

    // Map the full vertical range [-1.0, 1.0] to the board game area [-0.45, 0.85]
    double mapY(double normY) {
      return -0.45 + (normY + 1.0) / 2.0 * 1.30;
    }

    // spaceEvenly distributes 5 items into 6 gaps: 1/6, 2/6, 3/6, 4/6, 5/6
    final startY = mapY(((fromIndex + 1) / 6.0) * 2.0 - 1.0);
    final endY = mapY(((toIndex + 1) / 6.0) * 2.0 - 1.0);

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(unmatchedItem),
        action: AvuruduGuideAction.drag,
        start: Alignment(-0.6, startY),
        end: Alignment(0.6, endY),
        targets: [
          Alignment(-0.6, startY),
          Alignment(0.6, endY),
        ],
      ),
    );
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F2027), // Deep Dark Blue
              Color(0xFF203A43), // Dark Teal
              Color(0xFF2C5364), // Teal Blue
            ],
          ),
        ),
        child: IgnorePointer(
          ignoring: _isNarrating,
          child: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    // --- Instruction Card ---
                    if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFFFFD166), width: 3),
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
                                    ThemeSounds.play(
                                        'audio/themes/eid_shadow_completed.mp3');
                                  } else {
                                    ThemeSounds.play(
                                        'audio/themes/eid_shadow_prompt.mp3');
                                  }
                                },
                                child: Image(
                                    image: AppAssets.image(
                                        'assets/images/items_and_objects/fairy_guide.png'),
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
                        child: Stack(
                          children: [
                            Row(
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
                                    builder: (context, candidateData,
                                        rejectedData) {
                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: isMatched
                                              ? Colors.white
                                              : Colors.black
                                                  .withValues(alpha: 0.4),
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
                                                  style: const TextStyle(
                                                      fontSize: 50))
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
                            if (!isCompleted) _buildGuideOverlay(),
                          ],
                        ),
                      ),
                    ),
                  ],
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
      ),
    );
  }
}
