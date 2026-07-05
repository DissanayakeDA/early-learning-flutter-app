import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/language_controller.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';
import 'package:flutter/services.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_game_resolver.dart';
import 'avurudu_grand_finale_screen.dart';
import 'eid_grand_finale_screen.dart';
import 'vesak_grand_finale_screen.dart';
import 'christmas_grand_finale_screen.dart';
import 'deepawali_grand_finale_screen.dart';
import '../../../../../core/assets/app_assets.dart';

class AvuruduCompletionScreen extends StatefulWidget {
  final ThemeActivity completedActivity;
  final ThemeModule module;
  final Set<String>? builtSkyItems;

  const AvuruduCompletionScreen({
    super.key,
    required this.completedActivity,
    required this.module,
    this.builtSkyItems,
  });

  @override
  State<AvuruduCompletionScreen> createState() =>
      _AvuruduCompletionScreenState();
}

class _AvuruduCompletionScreenState extends State<AvuruduCompletionScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _floatController;
  late Animation<double> _photoEntry;
  late Animation<double> _textEntry;
  late Animation<double> _floatAnim;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    // Floating drift for confetti
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _photoEntry = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
    );

    _textEntry = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    // Auto-navigate to the next activity or finale screen after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _navigateNext();
      }
    });
  }

  void _navigateNext() {
    if (!mounted || _isNavigating) return;
    setState(() {
      _isNavigating = true;
    });

    final activities = widget.module.activities;
    final currentIndex = activities.indexWhere(
        (a) => a.id == widget.completedActivity.id);
    final hasNext = currentIndex != -1 &&
        currentIndex < activities.length - 1;
    final nextActivity = hasNext
        ? activities[currentIndex + 1].copyWithLocalizedStrings(
            AppLanguage.fromCode(Localizations.localeOf(context).languageCode))
        : null;

    if (hasNext && nextActivity != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => getGameScreen(nextActivity, widget.module),
        ),
      );
    } else {
      final allDone = widget.module.activities
          .every((a) => a.isCompleted);
      if (allDone) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, a, __) {
              if (widget.module.id == 'eid') {
                return const EidGrandFinaleScreen();
              } else if (widget.module.id == 'vesak') {
                return VesakGrandFinaleScreen(module: widget.module);
              } else if (widget.module.id == 'christmas') {
                return ChristmasGrandFinaleScreen(module: widget.module);
              } else if (widget.module.id == 'deepawali') {
                return DeepawaliGrandFinaleScreen(module: widget.module);
              } else {
                return const AvuruduGrandFinaleScreen();
              }
            },
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              );
            },
          ),
        );
      } else {
        Navigator.of(context).popUntil((route) =>
            route.settings.name == '/themes');
      }
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _floatController.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Unified Background matching the whole theme
          Positioned.fill(
            child: Image(image: AppAssets.image(
              widget.module.id == 'eid'
                  ? 'assets/images/background/ramadan_background.png'
                  : widget.module.id == 'vesak'
                      ? 'assets/images/background/vesak_background.png'
                      : widget.module.id == 'christmas'
                          ? 'assets/images/covers_and_bgs/christmas_map_bg.png'
                          : widget.module.id == 'deepawali'
                              ? 'assets/images/covers_and_bgs/deepawali_map_bg.png'
                              : 'assets/images/avurudu_map_bg.jpg'),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return CustomPaint(
                  painter: AvuruduGardenPainter(
                    showSun: widget.module.id != 'vesak',
                    showMoon: widget.module.id == 'vesak',
                    showStars: widget.module.id == 'vesak',
                    skyTopColor: widget.module.id == 'vesak'
                        ? const Color(0xFF1D3557)
                        : const Color(0xFFB3E5FC),
                    skyMidColor: widget.module.id == 'vesak'
                        ? const Color(0xFF457B9D)
                        : const Color(0xFFE1F5FE),
                    skyBotColor: widget.module.id == 'vesak'
                        ? const Color(0xFFA8DADC)
                        : const Color(0xFFFFF9C4),
                    backHillTopColor: widget.module.id == 'vesak'
                        ? const Color(0xFF2E4C33)
                        : const Color(0xFFAED581),
                    foreHillTopColor: widget.module.id == 'vesak'
                        ? const Color(0xFF4C7B45)
                        : const Color(0xFFC5E1A5),
                  ),
                );
              },
            ),
          ),

          // 2. Soft, floating success emojis in background
          ...List.generate(10, (i) {
            final xPosPct = [
              0.1,
              0.85,
              0.08,
              0.9,
              0.15,
              0.8,
              0.25,
              0.72,
              0.35,
              0.62
            ];
            final yPosPct = [
              0.12,
              0.15,
              0.45,
              0.38,
              0.75,
              0.68,
              0.88,
              0.82,
              0.05,
              0.92
            ];
            final emojis = ['⭐', '🎉', '✨', '🎈', '🌟'];
            final scale = [1.0, 1.3, 0.8, 1.2, 0.9, 1.1, 1.2, 0.8, 1.0, 1.1];

            return Positioned(
              left: size.width * xPosPct[i],
              top: size.height * yPosPct[i],
              child: AnimatedBuilder(
                animation: _floatAnim,
                builder: (ctx, _) => Transform.translate(
                  offset: Offset(
                    _floatAnim.value * (i.isEven ? 0.5 : -0.5) * scale[i],
                    _floatAnim.value * (i.isOdd ? 0.7 : -0.7) * scale[i],
                  ),
                  child: Opacity(
                    opacity: 0.25,
                    child: Text(
                      emojis[i % emojis.length],
                      style: TextStyle(fontSize: 24.0 * scale[i]),
                    ),
                  ),
                ),
              ),
            );
          }),

          // 3. Main content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 25),

                // Success Polaroid Card
                Expanded(
                  child: Center(
                    child: ScaleTransition(
                      scale: _photoEntry,
                      child: _buildSuccessCard(size),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Success Text
                FadeTransition(
                  opacity: _textEntry,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      tr(context, 'ඔයා හරිම දක්ෂයි! 🌟', ta: 'நீங்கள் மிகவும் சமத்து! 🌟', en: 'You are very smart! 🌟'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF5D4037), // Cute deep brown
                        shadows: [
                          Shadow(
                            color: Colors.white70,
                            blurRadius: 4,
                            offset: Offset(0, 1.5),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Button options
                FadeTransition(
                  opacity: _textEntry,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(40, 0, 40, 20),
                    child: Builder(
                      builder: (context) {
                        final activities = widget.module.activities;
                        final currentIndex = activities.indexWhere(
                            (a) => a.id == widget.completedActivity.id);
                        final hasNext = currentIndex != -1 &&
                            currentIndex < activities.length - 1;

                        if (!hasNext) {
                          final allDone = widget.module.activities
                              .every((a) => a.isCompleted);
                          if (allDone) {
                            return SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _navigateNext,
                                icon: const Text('🎆 ',
                                    style: TextStyle(fontSize: 24)),
                                label: Text(
                                  widget.module.id == 'eid'
                                      ? tr(context, 'ජය! 7ම ඉවරයි! 🏆', ta: 'வெற்றி! 7 முடிந்தது! 🏆', en: 'Victory! 7 Completed! 🏆')
                                      : widget.module.id == 'vesak'
                                          ? tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆')
                                          : widget.module.id == 'christmas'
                                              ? tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆')
                                              : widget.module.id == 'deepawali'
                                                  ? tr(context, 'ජය! 15ම ඉවරයි! 🏆', ta: 'வெற்றி! 15 முடிந்தது! 🏆', en: 'Victory! 15 Completed! 🏆')
                                                  : tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆'),
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFD54F),
                                  foregroundColor: const Color(0xFF5D4037),
                                  elevation: 8,
                                  shadowColor: Colors.amber.withOpacity(0.5),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                              ),
                            );
                          }
                        }

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _navigateNext,
                                icon: Icon(
                                  hasNext
                                      ? Icons.arrow_forward_rounded
                                      : Icons.celebration_rounded,
                                  size: 24,
                                ),
                                label: Text(
                                  hasNext
                                      ? tr(context, 'ඊළඟ ක්‍රියාකාරකමට යමු! 🚀', ta: 'அடுத்த செயல்பாட்டிற்குச் செல்வோம்! 🚀', en: 'Let\'s go to next activity! 🚀')
                                      : tr(context, 'වෙනත් තේමාවන් බලන්න! 🎆', ta: 'பிற தீம்களைப் பாருங்கள்! 🎆', en: 'See other themes! 🎆'),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(
                                      0xFF2E7D32), // Unified soft success green
                                  foregroundColor: Colors.white,
                                  elevation: 6,
                                  shadowColor: Colors.green.withOpacity(0.3),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                _isNavigating = true;
                                Navigator.of(context).popUntil(
                                    (route) => route.settings.name == '/map');
                              },
                              child: Text(
                                tr(context, 'ආපසු සිතියමට (Map)', ta: 'வரைபடத்திற்குத் திரும்பு', en: 'Back to Map'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5D4037),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard(Size size) {
    final cleanTitle =
        widget.completedActivity.title.replaceAll(RegExp(r'^\d+\.\s*'), '');

    return Container(
      width: size.width * 0.78,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.amber.shade200, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.orange.withOpacity(0.05),
            blurRadius: 25,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Polaroid Photo Card
          AspectRatio(
            aspectRatio: 1.15,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFFF1F8E9),
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  // Shared Success Illustration (Cute Happy Panda)
                  Positioned.fill(
                    child: Image(image: AppAssets.image(
                      'assets/images/onboarding_and_general/happy_cartoon_success.png'),
                      fit: BoxFit.cover,
                    ),
                  ),

                  // "YOU WIN!" cute badge
                  Positioned(
                    top: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'YOU WIN!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [
                                  Color(0xFFFFD54F),
                                  Color(0xFFFF8F00),
                                  Color(0xFFFFD54F)
                                ],
                              ).createShader(
                                  const Rect.fromLTWH(0, 0, 150, 25)),
                            shadows: const [
                              Shadow(
                                color: Colors.black38,
                                blurRadius: 4,
                                offset: Offset(0, 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Confetti sparkles
                  ...List.generate(6, (i) {
                    final topPct = [0.25, 0.4, 0.18, 0.7, 0.65, 0.8];
                    final leftPct = [0.12, 0.85, 0.5, 0.1, 0.8, 0.3];
                    final colors = [
                      Colors.amber,
                      Colors.pinkAccent,
                      Colors.cyanAccent,
                      Colors.greenAccent,
                      Colors.orangeAccent,
                      Colors.purpleAccent,
                    ];
                    return Positioned(
                      left: size.width * 0.7 * leftPct[i],
                      top: size.width * 0.7 * topPct[i],
                      child: AnimatedBuilder(
                        animation: _floatAnim,
                        builder: (ctx, _) => Transform.translate(
                          offset: Offset(
                            _floatAnim.value * (i.isEven ? 0.35 : -0.35),
                            _floatAnim.value * (i.isOdd ? 0.35 : -0.35),
                          ),
                          child: Icon(
                            Icons.star_rounded,
                            size: 13 + (i % 3) * 3.5,
                            color: colors[i % colors.length],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Completed Activity Badge Title
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.shade100, width: 1.5),
            ),
            child: Text(
              cleanTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF5D4037),
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
