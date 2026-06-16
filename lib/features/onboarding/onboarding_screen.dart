import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/presentation/widgets/kid_button.dart';

/// First-run intro for BrightSteps. Three playful, Sinhala-first pages, each a
/// framed hero illustration on a soft gradient backdrop with the Sinhala copy
/// beneath it and a primary call-to-action pinned to the bottom.
/// Shown only once — completion (or skip) is remembered in [SharedPreferences]
/// under [seenKey], so [hasSeen] gates it on later launches.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  /// Stored flag so the intro only appears on the very first launch.
  static const seenKey = 'onboarding.seen';

  /// Whether the intro has already been completed/skipped on this device.
  static Future<bool> hasSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(seenKey) ?? false;
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenKey, true);
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  // Sinhala-first copy with a small English support line, matching the tone of
  // the auth screens. Each pairs with its illustration in assets/images/, and
  // carries the base tone of that artwork so the scrim blends seamlessly.
  static const _pages = <_OnboardingPage>[
    _OnboardingPage(
      asset: 'assets/images/onboarding1.svg',
      title: 'BrightSteps වෙත සාදරයෙන් පිළිගනිමු!',
      subtitle: 'සෙල්ලම් කරමින්, විනෝද වෙමින් ඉගෙන ගන්න.',
      english: 'Learning made playful for little ones',
      accent: Color(0xFF0D8B6F),
      // Full-scene artwork — let it fill the whole frame so it reads big.
      fit: BoxFit.cover,
      artPadding: 0,
    ),
    _OnboardingPage(
      asset: 'assets/images/onboarding2.svg',
      title: 'ගණිතය, අකුරු සහ තවත් බොහෝ දේ',
      subtitle: 'වර්ණවත් ක්‍රියාකාරකම් සමඟ දිනපතා දක්ෂ වෙමු.',
      english: 'Numbers, letters, health & little adventures',
      accent: Color(0xFFFF8F00),
    ),
    _OnboardingPage(
      asset: 'assets/images/onboarding3.svg',
      title: 'ඔබේ දරුවාගේ ප්‍රගතිය බලන්න',
      subtitle: 'තරු එකතු කරමින් ඉදිරියට යමු. අදම ආරම්භ කරමු!',
      english: 'Track every star — start the journey today',
      accent: Color(0xFF7E57C2),
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await OnboardingScreen.markSeen();
    if (mounted) Navigator.of(context).pop();
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Reserve space at the top (clear of the Skip pill) and bottom (clear of
    // the dots + button) so a page's content never collides with the chrome.
    final topReserve = media.padding.top + 60;
    final bottomReserve = media.padding.bottom + 132;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF7E8), Color(0xFFFFFDF9)],
          ),
        ),
        child: Stack(
          children: [
            // Swipeable pages: a framed hero illustration with the copy beneath.
            PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _OnboardingPageView(
                page: _pages[i],
                topReserve: topReserve,
                bottomReserve: bottomReserve,
              ),
            ),

            // Skip — a soft pill, fading away on the final page.
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4),
                  child: AnimatedOpacity(
                    opacity: _isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: _isLast ? null : _finish,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.7),
                        foregroundColor: Colors.black.withValues(alpha: 0.6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'මඟ හරින්න  •  Skip',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom chrome: animated dots + primary button (kept out of the
            // PageView so it doesn't slide with the pages).
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Dots(
                        count: _pages.length,
                        active: _page,
                        activeColor: _pages[_page].accent,
                      ),
                      const SizedBox(height: 18),
                      KidButton(
                        label: _isLast
                            ? 'අරඹමු  •  Get started'
                            : 'ඊළඟට  •  Next',
                        icon: _isLast
                            ? Icons.rocket_launch_rounded
                            : Icons.arrow_forward_rounded,
                        onPressed: _next,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static content for a single intro page.
class _OnboardingPage {
  const _OnboardingPage({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.english,
    required this.accent,
    this.fit = BoxFit.contain,
    this.artPadding = 22,
  });

  final String asset;
  final String title;
  final String subtitle;
  final String english;
  final Color accent;

  /// How the artwork fills its frame. `contain` mats the art (no cropping);
  /// `cover` makes it fill the whole frame (larger, cropped at the edges).
  final BoxFit fit;

  /// Inset between the artwork and the frame edge — smaller means a bigger
  /// illustration.
  final double artPadding;
}

/// One page: a framed hero illustration filling the available space, with the
/// Sinhala-first copy directly beneath it.
class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({
    required this.page,
    required this.topReserve,
    required this.bottomReserve,
  });

  final _OnboardingPage page;
  final double topReserve;
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, topReserve, 24, bottomReserve),
      child: Column(
        children: [
          Expanded(child: _Hero(page: page)),
          const SizedBox(height: 26),
          _Copy(page: page),
        ],
      ),
    );
  }
}

/// The illustration matted inside a soft, accent-tinted rounded card so every
/// page reads as a polished, consistent frame whatever the artwork's size — no
/// cropping, no dead space.
class _Hero extends StatelessWidget {
  const _Hero({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            page.accent.withValues(alpha: 0.12),
          ],
        ),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: [
          BoxShadow(
            color: page.accent.withValues(alpha: 0.20),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      // Clip so a `cover` illustration stays within the rounded frame (35 =
      // outer radius 40 − the 5px white border).
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Padding(
          padding: EdgeInsets.all(page.artPadding),
          child: SizedBox.expand(
            child: SvgPicture.asset(
              page.asset,
              fit: page.fit,
            ),
          ),
        ),
      ),
    );
  }
}

/// Title, supporting line, and a small English chip — clean centered copy that
/// picks up the page's accent colour.
class _Copy extends StatelessWidget {
  const _Copy({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          page.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: page.accent,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          page.subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A4A4A),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: page.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            page.english,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: page.accent.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );
  }
}

/// Animated page indicator — the active dot stretches into a pill.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.active,
    required this.activeColor,
  });

  final int count;
  final int active;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == active;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 9,
          width: isActive ? 26 : 9,
          decoration: BoxDecoration(
            color: isActive
                ? activeColor
                : Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}
