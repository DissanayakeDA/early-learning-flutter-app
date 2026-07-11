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

class DeepawaliFindingDiyaGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliFindingDiyaGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliFindingDiyaGame> createState() =>
      _DeepawaliFindingDiyaGameState();
}

class _DeepawaliFindingDiyaGameState extends State<DeepawaliFindingDiyaGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  List<HiddenItem> _items = [];
  bool _positionsInitialized = false;

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = MediaQuery.of(context).size;
      _initPositions(size);

      List<Alignment> alignments = [];
      for (var item in _items) {
        double px = item.position.dx * (size.width - 120) + 72;
        double py = item.position.dy * (size.height * 0.4) + 292;
        double ax = (px - (size.width / 2)) / (size.width / 2);
        double ay = (py - (size.height / 2)) / (size.height / 2);
        alignments.add(Alignment(ax, ay));
      }

      showAvuruduTeacherGuide(
        context,
        guideType: TeacherGuideType.magnifyingGlass,
        start: alignments.isNotEmpty ? alignments[0] : Alignment.center,
        end: alignments.isNotEmpty ? alignments.last : Alignment.center,
        targets: alignments,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_finding_diya_prompt.mp3');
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

  void _initPositions(Size size) {
    if (_positionsInitialized) return;
    _positionsInitialized = true;

    // Scattered diyas
    _items = [
      HiddenItem(emoji: '🪔', name: 'පහන', position: const Offset(0.2, 0.3)),
      HiddenItem(emoji: '🪔', name: 'පහන', position: const Offset(0.8, 0.2)),
      HiddenItem(emoji: '🪔', name: 'පහන', position: const Offset(0.4, 0.8)),
      HiddenItem(emoji: '🪔', name: 'පහන', position: const Offset(0.7, 0.6)),
      HiddenItem(emoji: '🪔', name: 'පහන', position: const Offset(0.5, 0.45)),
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
      return 'සුපිරි! ඔයා හැම පහනක්ම හොයාගත්තා.';
    }
    return 'දීපාවලි රාත්‍රියේ හැංගිලා තියෙන පහන් 5ක් සොයා ගන්න.';
  }

  Future<void> _playFeedbackAndLock(bool isCorrect) async {
    setState(() => _isNarrating = true);
    final isSinhala = AppLanguageScope.code != 'en' && AppLanguageScope.code != 'ta';
    final path = isCorrect
        ? 'audio/themes/vesak_sorting_correct.mp3'
        : (isSinhala ? 'audio/wrong.mp3' : 'audio/themes/avurudu_work_wrong.mp3');
    final duration = await ThemeSounds.playPrompt(path);
    Future.delayed(duration, () {
      if (mounted) setState(() => _isNarrating = false);
    });
  }

  void _onItemTap(HiddenItem item) {
    if (item.isFound) return;

    setState(() {
      item.isFound = true;
    });

    final remaining = _items.where((i) => !i.isFound).length;
    if (remaining == 0) {
      _playFeedbackAndLock(true);
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      _playFeedbackAndLock(true);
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
                    ThemeSounds.playCorrectVoice();
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/deepawali_finding_diya_prompt.mp3');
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

              // --- Progress indicator / Target items ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _ThreeDContainer(
                  backgroundColor: const Color(0xFF7209B7),
                  borderColor: const Color(0xFFFFB703),
                  shadowColor: const Color(0xFFE85D04),
                  borderRadius: 24,
                  borderWidth: 5.0,
                  shadowOffset: 5.0,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      const Text(
                        'සොයන්න: ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      ..._items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: item.isFound ? 0.3 : 1.0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: item.isFound ? Colors.transparent : Colors.white24,
                                shape: BoxShape.circle,
                                border: item.isFound ? null : Border.all(color: const Color(0xFFFFB703), width: 1.5),
                              ),
                              child: Text(item.emoji,
                                  style: const TextStyle(fontSize: 28, fontFamily: 'Roboto')),
                            ),
                          ),
                        );
                      }),
                    ],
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
                          child: GestureDetector(
                            onTap: () {
                              if (!isCompleted) {
                                _playFeedbackAndLock(false);
                              }
                            },
                            child: _ThreeDContainer(
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              borderColor: const Color(0xFFFFB703),
                              shadowColor: const Color(0xFF7209B7),
                              borderRadius: 28,
                              borderWidth: 5.0,
                              shadowOffset: 5.0,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),

                        // Decorative background elements (Temple, Rangoli, etc.)
                        Positioned(
                          left: 10,
                          bottom: 20,
                          child: Opacity(
                            opacity: 0.4,
                            child: const Text('🛕',
                                style: TextStyle(fontSize: 100, fontFamily: 'Roboto')),
                          ),
                        ),
                        Positioned(
                          right: -10,
                          bottom: 60,
                          child: Opacity(
                            opacity: 0.4,
                            child: const Text('🌺',
                                style: TextStyle(fontSize: 120, fontFamily: 'Roboto')),
                          ),
                        ),
                        Positioned(
                          left: 80,
                          top: 40,
                          child: Opacity(
                            opacity: 0.4,
                            child: const Text('🏵️',
                                style: TextStyle(fontSize: 80, fontFamily: 'Roboto')),
                          ),
                        ),

                        // Hidden Items
                        ..._items.map((item) {
                          return Positioned(
                            left: item.position.dx * (size.width - 120) + 10,
                            top: item.position.dy * (size.height * 0.4) + 10,
                            child: GestureDetector(
                              onTap: () => _onItemTap(item),
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 500),
                                opacity: item.isFound ? 1.0 : 0.75,
                                child: AnimatedScale(
                                  scale: item.isFound ? 1.3 : 1.0,
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.elasticOut,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: item.isFound
                                          ? const Color(0xFFFFB703)
                                          : Colors.white.withValues(alpha: 0.05),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: item.isFound
                                            ? const Color(0xFFE85D04)
                                            : Colors.white24,
                                        width: item.isFound ? 4.0 : 1.5,
                                      ),
                                      boxShadow: item.isFound
                                          ? [
                                              const BoxShadow(
                                                  color: Color(0xFF7209B7),
                                                  offset: Offset(0, 4),
                                                  blurRadius: 0)
                                            ]
                                          : [],
                                    ),
                                    child: Text(item.emoji,
                                        style: const TextStyle(fontSize: 44, fontFamily: 'Roboto')),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),

                        // Success Overlay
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