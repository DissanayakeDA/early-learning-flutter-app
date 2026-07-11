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

class DeepawaliSizeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSizeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSizeGame> createState() => _DeepawaliSizeGameState();
}

class _DeepawaliSizeGameState extends State<DeepawaliSizeGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The 3 sizes of the item (small to big)
  final List<double> _sizes = [50.0, 90.0, 140.0];

  // Labels for the sizes to help children
  final List<String> _sizeLabels = ['පොඩි', 'මැද', 'ලොකු'];

  // The shuffled draggables we still need to place
  List<double> _itemsToPlace = [];

  // The currently placed items in order (0=small, 1=medium, 2=big)
  List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    
    _itemsToPlace = List.from(_sizes)..shuffle();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.hand,
        start: const Alignment(-0.45, 0.40),
        end: const Alignment(-0.50, -0.10),
        targets: const [
          Alignment(-0.45, 0.40),
          Alignment(-0.50, -0.10),
        ],
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_size_prompt.mp3');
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
    if (_placedItems.every((item) => item != null)) {
      return 'සුපිරි! ඔයා ප්‍රමාණය අනුව පිළිවෙළට තැබීම සාර්ථකව නිම කළා.';
    }
    return 'දීපාවලි පහන් කුඩාම එකේ සිට විශාලම එක දක්වා පිළිවෙළට තබන්න!';
  }

  Future<void> _playFeedbackAndLock(bool isCorrect, String path) async {
    setState(() => _isNarrating = true);
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });

      if (_placedItems.every((item) => item != null)) {
        _playFeedbackAndLock(true, 'audio/themes/deepawali_size_completed.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        _playFeedbackAndLock(true, 'audio/themes/vesak_sorting_correct.mp3');
      }
    } else {
      final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
      _playFeedbackAndLock(false, isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    }
  }

  Widget _buildDropZone(int index) {
    final placedSize = _placedItems[index];
    // Scale container size proportionally for visual cue
    final double zoneSize = 100.0 + (index * 30.0);

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) => _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: zoneSize,
              height: zoneSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isHovering
                    ? const Color(0xFFFFB703).withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isHovering
                      ? const Color(0xFFFB5607)
                      : (placedSize != null ? const Color(0xFFFFB703) : const Color(0xFFFFB703).withValues(alpha: 0.6)),
                  width: isHovering || placedSize != null ? 4 : 2,
                  style: BorderStyle.solid,
                ),
                boxShadow: isHovering || placedSize != null
                    ? [
                        BoxShadow(
                          color: const Color(0xFF7209B7).withValues(alpha: 0.3),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        )
                      ]
                    : [],
              ),
              child: placedSize != null
                  ? Center(
                      child: Text(
                        '🪔',
                        style: TextStyle(
                          fontSize: placedSize * 0.9,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 24 + (index * 6),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7209B7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFB703),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFE85D04),
                    offset: Offset(0, 3),
                    blurRadius: 0,
                  )
                ],
              ),
              child: Text(
                _sizeLabels[index],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

    Widget _buildGuideOverlay() {
    if (_placedItems.every((item) => item != null)) return const SizedBox.shrink();
    
    double targetSize = 0;
    int targetIndex = -1;
    for (int i=0; i<3; i++) {
       if (_placedItems[i] == null) {
          targetSize = _sizes[i];
          targetIndex = i;
          break;
       }
    }
    
    if (targetIndex == -1) return const SizedBox.shrink();
    
    final fromIndex = _itemsToPlace.indexOf(targetSize);
    final startX = (fromIndex - (_itemsToPlace.length - 1)/2.0) * 0.6; 
    final endX = (targetIndex - 1.0) * 0.45;
    
    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetSize),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.70),
        end: Alignment(endX, -0.12),
        targets: [
          Alignment(startX, 0.70),
          Alignment(endX, -0.12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _placedItems.every((item) => item != null);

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
                    ThemeSounds.play('audio/themes/deepawali_size_completed.mp3');
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_size_prompt.mp3');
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

              // --- Drop Zones ---
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildDropZone(0), // Small
                          _buildDropZone(1), // Medium
                          _buildDropZone(2), // Big
                        ],
                      ),
                      if (isCompleted)
                        Center(
                          child: ScaleTransition(
                            scale: _successAnim,
                            child: const Text(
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
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: _itemsToPlace.map((sizeData) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                  ),
                                  child: Draggable<double>(
                                    data: sizeData,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Container(
                                        width: sizeData + 20,
                                        height: sizeData + 20,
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
                                          '🪔',
                                          style: TextStyle(
                                            fontSize: sizeData * 0.8,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Container(
                                        width: sizeData + 20,
                                        height: sizeData + 20,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          color: Colors.transparent,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '🪔',
                                          style: TextStyle(
                                            fontSize: sizeData * 0.8,
                                            fontFamily: 'Roboto',
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: Container(
                                      width: sizeData + 20,
                                      height: sizeData + 20,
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
                                        '🪔',
                                        style: TextStyle(
                                          fontSize: sizeData * 0.8,
                                          fontFamily: 'Roboto',
                                        ),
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