import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/deepawali_decorations.dart';
import '../../../../../core/localization/localized_text.dart';

class DeepawaliSweetTrayGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSweetTrayGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSweetTrayGame> createState() => _DeepawaliSweetTrayGameState();
}

class _DeepawaliSweetTrayGameState extends State<DeepawaliSweetTrayGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final int _totalItems = 3;
  int _droppedCount = 0;

  final List<String> _items = ['🥮', '🍡', '🥟'];
  final List<bool> _isDropped = [false, false, false];

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.hand,
        start: const Alignment(-0.55, 0.55),
        end: const Alignment(0.0, -0.05),
        targets: const [
          Alignment(-0.55, 0.55),
          Alignment(0.0, -0.05),
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_sweet_tray_prompt.mp3');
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
    if (_droppedCount == _totalItems) {
      return 'නියමයි! ඔයා දීපාවලි රසකැවිලි තැටිය සාර්ථකව සූදානම් කළා.';
    }
    return 'දීපාවලි මේසයට ලඩ්ඩු සහ රසකැවිලි එකතු කරලා තැටිය සම්පූර්ණ කරමු.';
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onItemDropped(int index) {
    if (!_isDropped[index]) {
      setState(() {
        _isDropped[index] = true;
        _droppedCount++;
      });

      if (_droppedCount == _totalItems) {
        _playFeedbackAndLock(true, 'audio/themes/deepawali_sweet_tray_completed.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        _playFeedbackAndLock(true, 'audio/themes/vesak_sorting_correct.mp3');
      }
    }
  }

    Widget _buildGuideOverlay() {
    if (_droppedCount == _totalItems) return const SizedBox.shrink();

    int fromIndex = -1;
    for (int i = 0; i < _totalItems; i++) {
      if (!_isDropped[i]) {
        fromIndex = i;
        break;
      }
    }

    if (fromIndex == -1) return const SizedBox.shrink();

    final startX = (fromIndex - (_totalItems - 1) / 2.0) * 0.6;

    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(fromIndex),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.72),
        end: const Alignment(0.0, -0.10),
        targets: [
          Alignment(startX, 0.72),
          const Alignment(0.0, -0.10),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _droppedCount == _totalItems;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: DeepawaliBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) DeepawaliInstructionCard(
                onPlayPrompt: () {
                  if (isCompleted) {
                    ThemeSounds.play('audio/themes/deepawali_sweet_tray_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_sweet_tray_prompt.mp3');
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

              // --- Main Game Area (Target) ---
              Expanded(
                flex: 3,
                child: Center(
                  child: DragTarget<int>(
                    onWillAcceptWithDetails: (details) => !_isDropped[details.data],
                    onAcceptWithDetails: (details) {
                      _onItemDropped(details.data);
                    },
                    builder: (context, candidateData, rejectedData) {
                      final isHovering = candidateData.isNotEmpty;
                      return _ThreeDContainer(
                        width: 260,
                        height: 260,
                        shape: BoxShape.circle,
                        backgroundColor: isHovering
                            ? const Color(0xFFFFF3CD)
                            : const Color(0xFFFFFDF0),
                        borderColor: isHovering
                            ? const Color(0xFFFB5607)
                            : const Color(0xFFFFB703),
                        shadowColor: const Color(0xFF7209B7),
                        borderWidth: isHovering ? 7 : 5,
                        shadowOffset: 5.0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_droppedCount == 0)
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '🏵️',
                                      style: TextStyle(
                                        fontSize: 80,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'රසකැවිලි තැටිය',
                                      style: TextStyle(
                                        color: const Color(0xFF7A1F2B).withValues(alpha: 0.7),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Show items in the tray
                            if (_droppedCount > 0)
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                alignment: WrapAlignment.center,
                                children: List.generate(_items.length, (index) {
                                  if (_isDropped[index]) {
                                    return Container(
                                      width: 70,
                                      height: 70,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFFFB703),
                                          width: 3,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFF7209B7),
                                            offset: Offset(0, 3),
                                            blurRadius: 0,
                                          )
                                        ],
                                      ),
                                      child: Text(
                                        _items[index],
                                        style: const TextStyle(
                                          fontSize: 42,
                                          fontFamily: 'Roboto',
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox(width: 70, height: 70);
                                }),
                              ),

                            if (isCompleted)
                              ScaleTransition(
                                scale: _successAnim,
                                child: const Center(
                                  child: Text(
                                    '✨',
                                    style: TextStyle(
                                      fontSize: 150,
                                      fontFamily: 'Roboto',
                                    ),
                                  ),
                                ),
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
                child: _ThreeDContainer(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  borderColor: const Color(0xFFFFB703),
                  shadowColor: const Color(0xFF7209B7),
                  borderRadius: 24,
                  borderWidth: 5.0,
                  shadowOffset: 5.0,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity,
                          module: widget.module,
                        )
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_items.length, (index) {
                                if (_isDropped[index]) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                                      child: SizedBox(width: 80, height: 80),
                                    );
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: Draggable<int>(
                                      data: index,
                                      feedback: Material(
                                        color: Colors.transparent,
                                        child: Container(
                                          width: 80,
                                          height: 80,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFFFFB703),
                                              width: 4,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0xFF7209B7),
                                                offset: Offset(0, 4),
                                                blurRadius: 0,
                                              )
                                            ],
                                          ),
                                          child: Text(
                                            _items[index],
                                            style: const TextStyle(
                                              fontSize: 50,
                                              fontFamily: 'Roboto',
                                            ),
                                          ),
                                        ),
                                      ),
                                      childWhenDragging: Opacity(
                                        opacity: 0.3,
                                        child: Container(
                                          width: 85,
                                          height: 85,
                                          alignment: Alignment.center,
                                          decoration: const BoxDecoration(
                                            color: Colors.transparent,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            _items[index],
                                            style: const TextStyle(
                                              fontSize: 50,
                                              fontFamily: 'Roboto',
                                            ),
                                          ),
                                        ),
                                      ),
                                      child: Container(
                                        width: 85,
                                        height: 85,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFFFB703),
                                            width: 4,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0xFF7209B7),
                                              offset: Offset(0, 4),
                                              blurRadius: 0,
                                            )
                                          ],
                                        ),
                                        child: Text(
                                          _items[index],
                                          style: const TextStyle(
                                            fontSize: 50,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                  ),
                ),
                ],
              ),
              _buildGuideOverlay(),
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