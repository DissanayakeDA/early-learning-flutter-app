import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import 'numeracy_level_list_screen.dart';
import 'age_45_zone_list_screen.dart';
import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../widgets/math_bg_music.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_loading_transition.dart';
import '../widgets/math_theme.dart';
import '../widgets/math_dub.dart';
import '../../../core/utils/title_audio.dart';

const _kHeaderTitle = LocalizedText('මට්ටම තෝරන්න', ta: 'நிலையைத் தேர்ந்தெடுங்கள்', en: 'Choose Your Level');
const _kLevel1Title = LocalizedText('පළමු වටය', ta: 'நிலை 1', en: 'Level 1');
const _kLevel2Title = LocalizedText('දෙවන වටය', ta: 'நிலை 2', en: 'Level 2');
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
  final AudioPlayer _voicePlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  bool _level2Unlocked = false;

  @override
  void initState() {
    super.initState();
    MathBgMusic.start();
    _playSelectAgeVoice();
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

  Future<void> _playSelectAgeVoice() async {
    try {
      await MathDub.welcomeMaths();
    } catch (_) {}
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
    _voicePlayer.dispose();
    MathDub.stop();
    MathBgMusic.stop();
    super.dispose();
  }

  void _navigateToLevel1() {
    MathDub.stop();
    TitleAudio.play('level1-title.mp3', enText: 'Level 1');
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MathLoadingTransition(child: const NumeracyLevelListScreen())),
    ).then((_) => _checkLevel1Completion());
  }

  void _navigateToLevel2() {
    MathDub.stop();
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
    TitleAudio.play('level2-title.mp3', enText: 'Level 2');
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
          Image.asset(
            'assets/images/icons/home_page/background.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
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
        Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: MathHeaderBar(title: _kHeaderTitle.current),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Budget the available height across both cards and the plane
              // animation so everything fits without scrolling on short
              // phone screens, instead of using fixed aspect ratios/heights
              // that can add up to more than the viewport.
              const cardGap = 18.0;
              const planeGap = 8.0;
              final availableHeight = constraints.maxHeight;
              final planeHeight = (availableHeight * 0.16).clamp(70.0, 150.0);
              final remainingForCards =
                  availableHeight - cardGap - planeGap - planeHeight;
              final cardHeight = (remainingForCards / 2).clamp(110.0, 260.0);

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: cardHeight, child: _animatedCard(first: true)),
                    const SizedBox(height: cardGap),
                    SizedBox(height: cardHeight, child: _animatedCard(first: false)),
                    const SizedBox(height: planeGap),
                    SizedBox(
                      height: planeHeight,
                      child: Lottie.asset(
                        'assets/images/math-func/basic/plane.json',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _animatedCard({required bool first}) {
    final card = first
        ? _buildLevelCard(
            title: _kLevel1Title.current,
            primary: const Color(0xFFFF9A3D),
            accent: const Color(0xFFFFC861),
            imageAsset: 'assets/images/icons/age_selection/Level1.png',
            onTap: _navigateToLevel1,
            locked: false,
          )
        : _buildLevelCard(
            title: _kLevel2Title.current,
            primary: const Color(0xFFD0C682),
            accent: const Color(0xFFD0C682),
            imageAsset: 'assets/images/icons/age_selection/Level2.png',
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
    required Color primary,
    required Color accent,
    required String imageAsset,
    required VoidCallback onTap,
    required bool locked,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: locked
                  ? [const Color(0xFF534F34), const Color(0xFF433F2A)]
                  : [accent, primary],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.6),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: (locked ? const Color(0xFF534F34) : primary).withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: locked
                      ? Container(
                          color: const Color(0xFF534F34),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(28.0),
                              child: Image.asset(
                                'assets/images/icons/activity/lock.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        )
                      : Image.asset(imageAsset,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.only(left: 10, right: 10, bottom: 14),
                child: Text(
                  title,
                  style: TextStyle(
                    color: locked ? const Color(0xFFBDB99A) : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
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