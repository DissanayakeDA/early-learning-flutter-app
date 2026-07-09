import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/language_controller.dart';
import 'package:early_learning_flutter_app/core/localization/tr.dart';
import 'package:flutter/services.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_game_resolver.dart';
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

    // Auto-navigate to the next activity or finale screen after 12 seconds
    Future.delayed(const Duration(seconds: 12), () {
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
      Navigator.of(context).popUntil((route) => route.settings.name == '/themes');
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

                        Color btnColor;
                        if (widget.module.id == 'eid') {
                          btnColor = const Color(0xFF673AB7); // Deep Purple
                        } else if (widget.module.id == 'vesak') {
                          btnColor = const Color(0xFFFF9800); // Vesak Orange
                        } else if (widget.module.id == 'christmas') {
                          btnColor = const Color(0xFFD32F2F); // Christmas Red
                        } else if (widget.module.id == 'deepawali') {
                          btnColor = const Color(0xFFE91E63); // Deepawali Pink
                        } else {
                          btnColor = const Color(0xFF2E7D32); // Avurudu Green
                        }

                        if (!hasNext) {
                          final allDone = widget.module.activities
                              .every((a) => a.isCompleted);
                          if (allDone) {
                            return SizedBox(
                              width: double.infinity,
                              child: CuteNextButton(
                                label: widget.module.id == 'eid'
                                    ? tr(context, 'ජය! 7ම ඉවරයි! 🏆', ta: 'வெற்றி! 7 முடிந்தது! 🏆', en: 'Victory! 7 Completed! 🏆')
                                    : widget.module.id == 'vesak'
                                        ? tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆')
                                        : widget.module.id == 'christmas'
                                            ? tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆')
                                            : widget.module.id == 'deepawali'
                                                ? tr(context, 'ජය! 15ම ඉවරයි! 🏆', ta: 'வெற்றி! 15 முடிந்தது! 🏆', en: 'Victory! 15 Completed! 🏆')
                                                : tr(context, 'ජය! 10ම ඉවරයි! 🏆', ta: 'வெற்றி! 10 முடிந்தது! 🏆', en: 'Victory! 10 Completed! 🏆'),
                                onPressed: _navigateNext,
                                color: const Color(0xFFFFD54F),
                                textColor: const Color(0xFF5D4037),
                                prefixEmoji: '🎆',
                                showPointingHand: true,
                              ),
                            );
                          }
                        }

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: CuteNextButton(
                                label: hasNext
                                    ? tr(context, 'ඊළඟ ක්‍රියාකාරකමට යමු! 🚀', ta: 'அடுத்த செயல்பாட்டிற்குச் செல்வோம்! 🚀', en: 'Let\'s go to next activity! 🚀')
                                    : tr(context, 'වෙනත් තේමාවන් බලන්න! 🎆', ta: 'பிற தீம்களைப் பாருங்கள்! 🎆', en: 'See other themes! 🎆'),
                                onPressed: _navigateNext,
                                color: btnColor,
                                textColor: Colors.white,
                                showPointingHand: true,
                              ),
                            ),
                            const SizedBox(height: 14),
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
    return Container(
      width: size.width * 0.78,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.amber.shade200, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.05),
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
                          color: Colors.black.withValues(alpha: 0.55),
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
          const SizedBox(height: 14),
          Text(
            tr(context, 'නියමයි! ඔබ ජයග්‍රහණය කළා! 🌟', ta: 'அருமை! நீங்கள் வென்றீர்கள்! 🌟', en: 'Awesome! You Won! 🌟'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE65100),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class CuteNextButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool showPointingHand;
  final String? prefixEmoji;

  const CuteNextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = const Color(0xFF4CAF50),
    this.textColor = Colors.white,
    this.showPointingHand = true,
    this.prefixEmoji,
  });

  @override
  State<CuteNextButton> createState() => _CuteNextButtonState();
}

class _CuteNextButtonState extends State<CuteNextButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Bouncy, pulse shadow layer
          Positioned(
            child: AnimatedBuilder(
              animation: _animCtrl,
              builder: (context, _) {
                return Container(
                  height: 62,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.35 * (1.0 - _animCtrl.value)),
                        blurRadius: 15 + 12 * _animCtrl.value,
                        spreadRadius: 2 + 5 * _animCtrl.value,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.color,
              foregroundColor: widget.textColor,
              elevation: 4,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
                side: const BorderSide(color: Colors.white, width: 3.5),
              ),
              shadowColor: Colors.black12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.prefixEmoji != null) ...[
                  Text(
                    widget.prefixEmoji!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 10),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, size: 24),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          if (widget.showPointingHand)
            Positioned(
              right: -24,
              top: -24,
              child: AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(-8 * _animCtrl.value, 4 * _animCtrl.value),
                    child: Transform.rotate(
                      angle: -0.2 + 0.15 * _animCtrl.value,
                      child: child,
                    ),
                  );
                },
                child: const Text(
                  '👈',
                  style: TextStyle(
                    fontSize: 48,
                    shadows: [
                      Shadow(
                        color: Colors.black38,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

