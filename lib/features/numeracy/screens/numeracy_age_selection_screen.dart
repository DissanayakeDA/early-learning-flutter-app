import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'numeracy_level_list_screen.dart';
import 'age_45_zone_list_screen.dart';
import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../widgets/math_bg_music.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_loading_transition.dart';
import '../widgets/math_theme.dart';

const _kHeaderTitle = LocalizedText('🌼  මට්ටම තෝරන්න  🌼', ta: '🌼  நிலையைத் தேர்ந்தெடுங்கள்  🌼', en: '🌼  Choose Your Level  🌼');
const _kLevel1Title = LocalizedText('පළමු වටය', ta: 'நிலை 1', en: 'Level 1');
const _kLevel1Subtitle = LocalizedText('පුංචි ඉගෙනුම් ක්‍රීඩා', ta: 'சிறிய கற்றல் விளையாட்டுகள்', en: 'Little learning games');
const _kLevel2Title = LocalizedText('දෙවන වටය', ta: 'நிலை 2', en: 'Level 2');
const _kLevel2Subtitle = LocalizedText('තවත් අභියෝගාත්මක ක්‍රීඩා', ta: 'மேலும் சவாலான விளையாட்டுகள்', en: 'More challenging games');
const _kStartButton = LocalizedText('ආරම්භ කරමු', ta: 'தொடங்குவோம்', en: "Let's start");
const _kLockedText = LocalizedText(
  'පළමු වටය සම්පූර්ණ කර දෙවන වටය අගුළු හරින්න! 🔒',
  ta: 'நிலை 1 முடித்து நிலை 2 திறக்கவும்! 🔒',
  en: 'Complete Level 1 to unlock Level 2! 🔒',
);
const _kWelcomeText = LocalizedText(
  'ආයුබෝවන්! අපි එකට ගණිත චාරිකාවක් යමුද? 🎉',
  ta: 'வணக்கம்! நாம் ஒன்றாக கணித பயணம் செல்லலாமா? 🎉',
  en: 'Hello! Shall we go on a math adventure together? 🎉',
);

class NumeracyAgeSelectionScreen extends StatefulWidget {
  const NumeracyAgeSelectionScreen({super.key});

  @override
  State<NumeracyAgeSelectionScreen> createState() =>
      _NumeracyAgeSelectionScreenState();
}

class _NumeracyAgeSelectionScreenState extends State<NumeracyAgeSelectionScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late final AnimationController _floatCtrl;

  bool _level2Unlocked = false;

  @override
  void initState() {
    super.initState();
    MathBgMusic.start();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _checkLevel1Completion();
  }

  Future<void> _checkLevel1Completion() async {
    try {
      final authService = AuthService();
      final mathService = MathService();
      final user = await authService.me();
      final childId = await authService.activeChildId(user);
      if (childId == null) return;
      final progress = await mathService.fetchProgress(childId, track: 'age_3_4');
      final allCompleted = progress.isNotEmpty &&
          progress.every((p) => p.completed);
      if (mounted) {
        setState(() => _level2Unlocked = allCompleted);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    MathBgMusic.stop();
    super.dispose();
  }

  void _navigateToLevel1() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MathLoadingTransition(child: const NumeracyLevelListScreen())),
    ).then((_) => _checkLevel1Completion());
  }

  void _navigateToLevel2() {
    if (!_level2Unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_kLockedText.current),
          backgroundColor: const Color(0xFFE65100),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MathLoadingTransition(child: const Age45ZoneListScreen())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8FD0F0),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/images/math-func/agesel-bg.svg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            placeholderBuilder: (_) =>
                const ColoredBox(color: Color(0xFF8FD0F0)),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.06),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.10),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          ..._buildFloatingDecorations(),
          SafeArea(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        const SizedBox(height: 8),
        MathHeaderBar(title: _kHeaderTitle.current),
        const SizedBox(height: 18),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                Expanded(child: _animatedCard(first: true)),
                const SizedBox(height: 18),
                Expanded(child: _animatedCard(first: false)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildMascotWelcome(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _animatedCard({required bool first}) {
    final card = first
        ? _buildLevelCard(
            title: _kLevel1Title.current,
            subtitle: _kLevel1Subtitle.current,
            emoji: '🧒',
            primary: const Color(0xFFFF9A3D),
            accent: const Color(0xFFFFC861),
            decorEmojis: const ['🌸', '🦋', '🌈'],
            onTap: _navigateToLevel1,
            locked: false,
          )
        : _buildLevelCard(
            title: _kLevel2Title.current,
            subtitle: _kLevel2Subtitle.current,
            emoji: '🏆',
            primary: const Color(0xFF7C6FE8),
            accent: const Color(0xFF67B0EC),
            decorEmojis: const ['⭐', '🚀', '🎯'],
            onTap: _navigateToLevel2,
            locked: !_level2Unlocked,
          );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset(first ? -1 : 1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _entranceCtrl,
        curve: Interval(first ? 0.2 : 0.35, first ? 0.7 : 0.85,
            curve: Curves.easeOutBack),
      )),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _entranceCtrl,
          curve: Interval(first ? 0.2 : 0.35, first ? 0.6 : 0.7),
        ),
        child: card,
      ),
    );
  }

  Widget _buildLevelCard({
    required String title,
    required String subtitle,
    required String emoji,
    required Color primary,
    required Color accent,
    required List<String> decorEmojis,
    required VoidCallback onTap,
    required bool locked,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: locked ? const Color(0xFFE0E0E0) : kMathCream,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: locked ? const Color(0xFFBDBDBD) : kMathPinkBorder,
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: (locked ? Colors.grey : primary).withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (locked ? Colors.grey : accent)
                          .withValues(alpha: 0.18),
                    ),
                  ),
                ),
                if (!locked)
                  ...decorEmojis.asMap().entries.map((entry) {
                    final i = entry.key;
                    final e = entry.value;
                    return Positioned(
                      right: 14 + (i * 34).toDouble(),
                      top: 10 + (i * 16).toDouble(),
                      child: AnimatedBuilder(
                        animation: _floatCtrl,
                        builder: (context, child) {
                          final offset = math.sin(
                                  _floatCtrl.value * math.pi * 2 + i * 1.5) *
                              6;
                          return Transform.translate(
                            offset: Offset(0, offset),
                            child: child,
                          );
                        },
                        child: Text(e,
                            style: TextStyle(
                                fontSize: 24 - (i * 3).toDouble(),
                                color: primary.withValues(alpha: 0.5))),
                      ),
                    );
                  }),
                Positioned.fill(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: locked
                                    ? [Colors.grey.shade400, Colors.grey.shade600]
                                    : [accent, primary],
                              ),
                              border:
                                  Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: (locked ? Colors.grey : primary)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: locked
                                  ? const Icon(Icons.lock_rounded,
                                      color: Colors.white, size: 36)
                                  : Text(emoji,
                                      style: const TextStyle(fontSize: 38)),
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: locked
                                        ? Colors.grey.shade600
                                        : primary,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: locked
                                        ? Colors.grey.shade500
                                        : const Color(0xFF6D6D6D),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 9),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: locked
                                          ? [
                                              Colors.grey.shade400,
                                              Colors.grey.shade500
                                            ]
                                          : [accent, primary],
                                    ),
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (locked
                                                ? Colors.grey
                                                : primary)
                                            .withValues(alpha: 0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        locked
                                            ? '🔒'
                                            : _kStartButton.current,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      if (!locked) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 17,
                                            color: Colors.white),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }

  Widget _buildMascotWelcome() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, child) {
              final offset = math.sin(_floatCtrl.value * math.pi * 2) * 5;
              return Transform.translate(
                offset: Offset(0, offset),
                child: child,
              );
            },
            child: SizedBox(
              width: 88,
              height: 96,
              child: Image.asset(
                'assets/images/math-func/bunny-smile.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                    child: Text('🧸', style: TextStyle(fontSize: 56))),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: kMathCream,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(color: kMathPinkBorder, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                _level2Unlocked
                    ? _kWelcomeText.current
                    : _kLockedText.current,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: kMathBrownText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingDecorations() {
    final decorations = <Widget>[];
    const items = [
      (0.10, 0.08, '✨', 20.0),
      (0.16, 0.86, '⭐', 18.0),
      (0.30, 0.06, '🌟', 20.0),
      (0.40, 0.90, '💫', 16.0),
      (0.58, 0.07, '🎀', 18.0),
    ];

    for (int i = 0; i < items.length; i++) {
      final (top, left, emoji, size) = items[i];
      decorations.add(
        Positioned(
          top: MediaQuery.of(context).size.height * top,
          left: MediaQuery.of(context).size.width * left,
          child: AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, child) {
              final offset =
                  math.sin(_floatCtrl.value * math.pi * 2 + i * 0.8) * 10;
              final rotation =
                  math.sin(_floatCtrl.value * math.pi * 2 + i * 1.2) * 0.15;
              return Transform.translate(
                offset: Offset(0, offset),
                child: Transform.rotate(
                  angle: rotation,
                  child: child,
                ),
              );
            },
            child: Text(emoji,
                style: TextStyle(
                    fontSize: size,
                    color: Colors.white.withValues(alpha: 0.7))),
          ),
        ),
      );
    }
    return decorations;
  }
}
