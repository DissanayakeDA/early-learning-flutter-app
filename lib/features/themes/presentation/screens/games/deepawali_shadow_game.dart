import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
import '../../../../../core/localization/localized_text.dart';

class DeepawaliShadowGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliShadowGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliShadowGame> createState() => _DeepawaliShadowGameState();
}

class _DeepawaliShadowGameState extends State<DeepawaliShadowGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final Map<String, String> _items = {
    '🪔': 'පහන',
    '🌺': 'මල',
    '✨': 'තරුව',
    '🥮': 'රසකැවිලි',
    '🥻': 'සාරිය',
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

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.hand,
        start: const Alignment(-0.55, -0.20),
        end: const Alignment(0.55, 0.20),
        targets: const [
          Alignment(-0.55, -0.20),
          Alignment(0.55, 0.20),
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_shadow_prompt.mp3');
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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_matched.values.every((m) => m)) {
      return 'සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා.';
    }
    return 'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.';
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onMatch(String item) {
    setState(() {
      _matched[item] = true;
    });

    if (_matched.values.every((m) => m)) {
      _playFeedbackAndLock(true, 'audio/themes/deepawali_shadow_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playFeedbackAndLock(true, 'audio/themes/vesak_sorting_correct.mp3');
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
      body: IgnorePointer(ignoring: _isNarrating, child: DeepawaliBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_shadow_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_shadow_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });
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

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _ThreeDContainer(
                    backgroundColor: Colors.white.withValues(alpha: 0.9),
                    borderColor: const Color(0xFFFFB703),
                    shadowColor: const Color(0xFF7209B7),
                    borderRadius: 28,
                    borderWidth: 5.0,
                    shadowOffset: 5.0,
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
                                return const SizedBox(
                                    height: 76,
                                    width: 76); // Empty space if matched
                              }
                              return Draggable<String>(
                                data: item,
                                 onDraggableCanceled: (_, __) {
                                   final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
                                   _playFeedbackAndLock(false, isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
                                 },
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Container(
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFFB703),
                                        width: 4.0,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0xFFE85D04),
                                          offset: Offset(0, 4),
                                          blurRadius: 0,
                                        )
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 40, fontFamily: 'Roboto')),
                                    ),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: Container(
                                    width: 76,
                                    height: 76,
                                    decoration: const BoxDecoration(
                                      color: Colors.transparent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(item,
                                          style: const TextStyle(fontSize: 40, fontFamily: 'Roboto')),
                                    ),
                                  ),
                                ),
                                child: Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFFFB703),
                                      width: 4.0,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0xFFE85D04),
                                        offset: Offset(0, 4),
                                        blurRadius: 0,
                                      )
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(item,
                                        style: const TextStyle(fontSize: 40, fontFamily: 'Roboto')),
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
                                  final isHovering = candidateData.isNotEmpty;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      color: isMatched
                                          ? Colors.white
                                          : Colors.black.withValues(alpha: 0.8),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isMatched
                                            ? const Color(0xFFFFB703)
                                            : (isHovering
                                                ? const Color(0xFFFFB703)
                                                : Colors.white30),
                                        width: isMatched || isHovering ? 4.0 : 2.0,
                                      ),
                                      boxShadow: isMatched
                                          ? const [
                                              BoxShadow(
                                                color: Color(0xFF7209B7),
                                                offset: Offset(0, 4),
                                                blurRadius: 0,
                                              )
                                            ]
                                          : [],
                                    ),
                                    child: Center(
                                      child: isMatched
                                          ? Text(item,
                                              style:
                                                  const TextStyle(fontSize: 40, fontFamily: 'Roboto'))
                                          // Display the shadow by making the text black or using color filter
                                          : ColorFiltered(
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                Colors.black38,
                                                BlendMode.srcIn,
                                              ),
                                              child: Text(item,
                                                  style: const TextStyle(
                                                      fontSize: 40, fontFamily: 'Roboto')),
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
          ),
          if (isCompleted)
            AutoNavigateOverlay(
              activity: widget.activity,
              module: widget.module,
            ),
        ],
      ),
    ),
  )),
);
}
}

// ═══════════════════════════════════════════════════════════
//  KIDS-FRIENDLY 3D UI WIDGETS
// ═══════════════════════════════════════════════════════════

class _ThreeDContainer extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;
  final double borderRadius;
  final double borderWidth;
  final double shadowOffset;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  const _ThreeDContainer({
    required this.child,
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFFFB703),
    this.shadowColor = const Color(0xFFE85D04),
    this.borderRadius = 24.0,
    this.borderWidth = 5.0,
    this.shadowOffset = 5.0,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: GlossyThemeCard(
        accentColor: borderColor,
        borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        borderWidth: borderWidth,
        child: child,
      ),
    );
  }
}