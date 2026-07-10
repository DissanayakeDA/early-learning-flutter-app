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
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

class HiddenItem {
  final String emoji;
  final String name;
  final Offset position; // 0.0 to 1.0 for x and y
  bool isFound;

  HiddenItem({
    required this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class ChristmasFindingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasFindingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasFindingGame> createState() => _ChristmasFindingGameState();
}

class _ChristmasFindingGameState extends State<ChristmasFindingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<HiddenItem> _items = [];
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
        guideType: TeacherGuideType.magnifyingGlass,
        start: const Alignment(-0.50, -0.22),
        end: const Alignment(0.55, 0.42),
        targets: const [
          Alignment(-0.50, -0.22),
          Alignment(0.35, -0.02),
          Alignment(-0.15, 0.35),
          Alignment(0.55, 0.42),
        ],
      );
    });
    ThemeSounds.play('audio/themes/christmas_finding_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Hardcode scattered positions
    _items = [
      HiddenItem(emoji: '🎁', name: 'තෑග්ග', position: const Offset(0.2, 0.45)),
      HiddenItem(emoji: '⭐', name: 'තරුව', position: const Offset(0.78, 0.22)),
      HiddenItem(emoji: '🔔', name: 'සීනුව', position: const Offset(0.35, 0.72)),
      HiddenItem(emoji: '🧦', name: 'මේස්', position: const Offset(0.72, 0.62)),
    ];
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

  String get _speechText {
    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      return 'සුපිරි! ඔයා හැම දෙයක්ම හොයාගත්තා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      ThemeSounds.play('audio/themes/christmas_finding_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.playCorrectVoice();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _initPositions(size);
    final isCompleted = _items.every((i) => i.isFound);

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
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_finding_prompt.mp3'),
                child: Text(
                  _speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Display3DContainer(
                  borderAccent: const Color(0xFF2F9E44), // Forest Green
                  backgroundColor: Colors.white.withOpacity(0.9),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _items.map((item) {
                      return AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: item.isFound ? 1.0 : 0.25,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: item.isFound ? const Color(0xFFE8F5E9) : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.isFound ? const Color(0xFF2F9E44) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(item.emoji, style: const TextStyle(fontSize: 38)),
                        ),
                      );
                    }).toList(),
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
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withOpacity(0.15), width: 2),
                            ),
                          ),
                        ),

                        // Draw decorative background elements
                        Positioned(
                          left: -10,
                          bottom: 20,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🛋️', style: TextStyle(fontSize: 120)),
                          ),
                        ),
                        Positioned(
                          right: -10,
                          bottom: 80,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🎄', style: TextStyle(fontSize: 150)),
                          ),
                        ),
                        Positioned(
                          left: 50,
                          top: 20,
                          child: Opacity(
                            opacity: 0.35,
                            child: const Text('🖼️', style: TextStyle(fontSize: 80)),
                          ),
                        ),

                        // Hidden Items
                        ..._items.map((item) {
                          return Positioned(
                            left: item.position.dx * (size.width - 100),
                            top: item.position.dy * (size.height * 0.5),
                            child: Pressable3DCard(
                              onTap: () => _onItemTap(item),
                              borderAccent: item.isFound ? const Color(0xFF2F9E44) : Colors.transparent, // green border when found
                              borderRadius: 40,
                              width: 80,
                              height: 80,
                              backgroundColor: item.isFound ? const Color(0xFFE8F5E9) : Colors.transparent,
                              scale: item.isFound ? 1.3 : 1.0,
                              child: Center(
                                child: Text(item.emoji, style: const TextStyle(fontSize: 48)),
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


