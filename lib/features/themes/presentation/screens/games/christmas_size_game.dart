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
import '../../widgets/christmas_decorations.dart';

class ChristmasSizeGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasSizeGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasSizeGame> createState() => _ChristmasSizeGameState();
}

class _ChristmasSizeGameState extends State<ChristmasSizeGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // The 3 sizes of the item (small to big)
  final List<double> _sizes = [50.0, 90.0, 140.0];

  // The shuffled draggables we still need to place
  List<double> _itemsToPlace = [];

  // The currently placed items in order (0=small, 1=medium, 2=big)
  final List<double?> _placedItems = [null, null, null];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _itemsToPlace = List.from(_sizes)..shuffle();
    
    ThemeSounds.play('audio/themes/christmas_size_prompt.mp3');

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
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_placedItems.every((item) => item != null)) {
      return 'හරිම ලස්සනයි! ඔයා තෑගි පිළිවෙළට හැදුවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemDropped(double sizeData, int targetIndex) {
    if (_sizes[targetIndex] == sizeData) {
      setState(() {
        _itemsToPlace.remove(sizeData);
        _placedItems[targetIndex] = sizeData;
      });

      if (_placedItems.every((item) => item != null)) {
        ThemeSounds.play('audio/themes/christmas_size_completed.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        ThemeSounds.playCorrectVoice();
      }
    } else {
      ThemeSounds.playWrongVoice();
    }
  }

  Widget _buildDropZone(int index) {
    final placedSize = _placedItems[index];

    return DragTarget<double>(
      onWillAcceptWithDetails: (details) => placedSize == null,
      onAcceptWithDetails: (details) => _onItemDropped(details.data, index),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final accentColor = isHovering ? const Color(0xFF2EC4B6) : const Color(0xFF4361EE); // Snowy Teal vs Snowy Blue

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 110, // max width to accommodate the biggest gift nicely
          height: 180,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: isHovering ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor,
              width: isHovering ? 5.0 : 3.0,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.35),
                offset: const Offset(0, 4),
                blurRadius: 0,
              )
            ],
          ),
          child: placedSize != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Text('🎁', style: TextStyle(fontSize: placedSize * 0.7)),
                )
              : Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Icon(Icons.arrow_downward,
                      color: accentColor,
                      size: 34),
                ),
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
        themeColor: const Color(0xFF2F9E44), // Forest Green
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_size_prompt.mp3'),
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
                        crossAxisAlignment: CrossAxisAlignment.end,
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
                            child: const Text('✨', style: TextStyle(fontSize: 150)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // --- Draggables Area ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity,
                          module: widget.module,
                        )
                      : Display3DContainer(
                          borderAccent: const Color(0xFF2F9E44), // Forest Green
                          backgroundColor: Colors.white.withOpacity(0.9),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Center(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: _itemsToPlace.map((sizeData) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: Draggable<double>(
                                      data: sizeData,
                                      feedback: Material(
                                        color: Colors.transparent,
                                        child: Text('🎁', style: TextStyle(fontSize: sizeData * 0.9)),
                                      ),
                                      childWhenDragging: Opacity(
                                        opacity: 0.3,
                                        child: Text('🎁', style: TextStyle(fontSize: sizeData * 0.7)),
                                      ),
                                      child: Option3DCard(
                                        borderAccent: const Color(0xFFE53935), // Berry Red
                                        borderRadius: 20,
                                        width: 80,
                                        height: 80,
                                        child: Center(
                                          child: Text('🎁', style: TextStyle(fontSize: sizeData * 0.7)),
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
              ),
            ],
          ),
        ),
      )),
    );
  }
}

class Display3DContainer extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;

  const Display3DContainer({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width,
    this.height,
    this.borderRadius = 28,
    this.backgroundColor = Colors.white,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: (padding as EdgeInsets?) ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class Option3DCard extends StatelessWidget {
  final Widget child;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;

  const Option3DCard({
    super.key,
    required this.child,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeCard(
        accentColor: borderAccent,
        borderRadius: BorderRadius.circular(borderRadius),
        padding: EdgeInsets.zero,
        child: child,
      ),
    );
  }
}
