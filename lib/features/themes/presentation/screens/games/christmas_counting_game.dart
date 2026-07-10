import 'dart:ui';
import '../../widgets/reusable_theme_widgets.dart';
import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

class ChristmasCountingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasCountingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasCountingGame> createState() => _ChristmasCountingGameState();
}

class _ChristmasCountingGameState extends State<ChristmasCountingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  final int targetCount = 6;
  final Set<int> _countedGifts = {};

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  // To store random positions for gifts
  final List<Offset> _giftPositions = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) setState(() => _isNarrating = false);
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.pointer,
        start: const Alignment(-0.45, -0.12),
        end: const Alignment(0.45, 0.32),
        targets: const [
          Alignment(-0.45, -0.12),
          Alignment(0.0, 0.10),
          Alignment(0.45, 0.32),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_counting_prompt.mp3');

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
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _successCtrl.dispose();
    super.dispose();
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Hand-picked non-overlapping positions to distribute the 6 gifts nicely
    _giftPositions.addAll(const [
      Offset(0.12, 0.15),
      Offset(0.68, 0.15),
      Offset(0.40, 0.30),
      Offset(0.12, 0.50),
      Offset(0.68, 0.50),
      Offset(0.40, 0.65),
    ]);
  }

  String get _speechText {
    if (_countedGifts.length == targetCount) {
      return 'සුපිරි! තෑගි ඔක්කොම ගණන් කළා.';
    }
    return widget.activity.voicePrompt;
  }

  void _tapGift(int index) {
    if (_countedGifts.contains(index)) return;
    if (_countedGifts.length >= targetCount) return;

    setState(() {
      _countedGifts.add(index);
    });

    if (_countedGifts.length == targetCount) {
      ThemeSounds.play('audio/themes/christmas_counting_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/christmas_counting_correct.mp3');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _countedGifts.length == targetCount;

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
              // --- Top Progress Bar ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Display3DContainer(
                      borderAccent: const Color(0xFF2F9E44), // Forest Green
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: List.generate(targetCount, (index) {
                          bool filled = index < _countedGifts.length;
                          return Icon(
                            filled ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: filled ? const Color(0xFFFFD166) : Colors.grey.shade300,
                            size: 34,
                          );
                        }),
                      ),
                    ),
                    Display3DContainer(
                      borderAccent: const Color(0xFFE53935), // Berry Red
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Text(
                        '🎁 ${_countedGifts.length} / $targetCount',
                        style: const TextStyle(
                          color: Color(0xFFE53935), // Berry Red
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_counting_prompt.mp3'),
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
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
                        Positioned.fill(child: const SizedBox()),

                        // Gifts
                        ...List.generate(_giftPositions.length, (index) {
                          final pos = _giftPositions[index];
                          final isCounted = _countedGifts.contains(index);

                          return Positioned(
                            left: pos.dx * (size.width - 100),
                            top: pos.dy * (size.height * 0.5),
                            child: Pressable3DCard(
                              onTap: () => _tapGift(index),
                              borderAccent: isCounted ? const Color(0xFF2F9E44) : const Color(0xFFE53935), // Green when counted, Red when not
                              borderRadius: 40, // Round circle shape
                              width: 80,
                              height: 80,
                              backgroundColor: isCounted ? const Color(0xFFE8F5E9) : Colors.white,
                              scale: isCounted ? 1.25 : 1.0,
                              child: Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Opacity(
                                      opacity: isCounted ? 0.4 : 1.0,
                                      child: const Text('🎁', style: TextStyle(fontSize: 46)),
                                    ),
                                    if (isCounted)
                                      Positioned(
                                        top: -12,
                                        right: -12,
                                        child: Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFD166),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2),
                                            boxShadow: const [
                                              BoxShadow(color: Colors.black26, blurRadius: 4)
                                            ],
                                          ),
                                          child: Text(
                                            '${_countedGifts.toList().indexOf(index) + 1}',
                                            style: const TextStyle(
                                              color: Color(0xFF49111C),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay
                        if (isCompleted)
                          ScaleTransition(
                            scale: _successAnim,
                            child: AutoNavigateOverlay(
                              activity: widget.activity,
                              module: widget.module,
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

class Pressable3DCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color borderAccent;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;
  final double scale;

  const Pressable3DCard({
    super.key,
    required this.child,
    required this.onTap,
    required this.borderAccent,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 20,
    this.backgroundColor = Colors.white,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: GlossyThemeOptionCard(
        accentColor: borderAccent,
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Center(child: child),
      ),
    );
  }
}


