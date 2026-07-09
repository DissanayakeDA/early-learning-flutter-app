import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/presentation/widgets/kid_button.dart';
import '../../core/localization/tr.dart';
import '../../core/assets/app_assets.dart';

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
  List<_OnboardingPage> _getPages(BuildContext context) {
    return [
      _OnboardingPage(
        asset: 'assets/images/icons/on_board/splash screen 01.png',
        title: tr(context, 'BrightSteps වෙත සාදරයෙන් පිළිගනිමු!', ta: 'BrightSteps-க்கு வரவேற்கிறோம்!', en: 'Welcome to BrightSteps!'),
        subtitle: tr(context, 'සෙල්ලම් කරමින්, විනෝද වෙමින් ඉගෙන ගන්න.', ta: 'விளையாடி, மகிழ்ந்து கற்றுக்கொள்ளுங்கள்.', en: 'Play, have fun and learn.'),
        english: tr(context, 'Learning made playful for little ones', ta: 'குழந்தைகளுக்கு விளையாட்டு மூலம் கற்றல்', en: 'Learning made playful for little ones'),
        accent: const Color(0xFF0D8B6F),
        isSvg: false,
        fit: BoxFit.contain,
        artPadding: 12,
      ),
      _OnboardingPage(
        asset: 'assets/images/icons/on_board/splash screen 02.png',
        title: tr(context, 'ගණිතය, අකුරු සහ තවත් බොහෝ දේ', ta: 'கணிதம், எழுத்துக்கள் மற்றும் பல', en: 'Math, letters and much more'),
        subtitle: tr(context, 'වර්ණවත් ක්‍රියාකාරකම් සමඟ දිනපතා දක්ෂ වෙමු.', ta: 'வண்ணமயமான செயல்பாடுகளுடன் தினமும் சிறந்தவராவோம்.', en: 'Get smarter every day with colorful activities.'),
        english: tr(context, 'Numbers, letters, health & little adventures', ta: 'எண்கள், எழுத்துக்கள், சுகாதாரம் & சிறு சாகசங்கள்', en: 'Numbers, letters, health & little adventures'),
        accent: const Color(0xFFFF8F00),
        isSvg: false,
        artPadding: 12,
      ),
      _OnboardingPage(
        asset: 'assets/images/icons/on_board/splash screen 03.png',
        title: tr(context, 'ඔබේ දරුවාගේ ප්‍රගතිය බලන්න', ta: 'உங்கள் குழந்தையின் முன்னேற்றத்தைக் காணுங்கள்', en: 'Track your child\'s progress'),
        subtitle: tr(context, 'තරු එකතු කරමින් ඉදිරියට යමු. අදම ආරම්භ කරමු!', ta: 'நட்சத்திரங்களைச் சேகரித்து முன்னேறுங்கள். இன்றே தொடங்குங்கள்!', en: 'Collect stars and move forward. Start today!'),
        english: tr(context, 'Track every star — start the journey today', ta: 'ஒவ்வொரு நட்சத்திரத்தையும் கண்காணியுங்கள் - இன்றே பயணத்தைத் தொடங்குங்கள்', en: 'Track every star — start the journey today'),
        accent: const Color(0xFF7E57C2),
        isSvg: false,
        artPadding: 12,
      ),
    ];
  }

  bool get _isLast => _page == 3 - 1;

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
    final pages = _getPages(context);
    // Reserve space at the top (clear of the Skip pill) and bottom (clear of
    // the dots + button) so a page's content never collides with the chrome.
    final topReserve = media.padding.top + 48;
    final bottomReserve = media.padding.bottom + 120;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
          children: [
            // Swipeable pages: a framed hero illustration with the copy beneath.
            PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _OnboardingPageView(
                page: pages[i],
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
                      child: Text(
                        tr(context, 'මඟ හරින්න', ta: 'தவிர்', en: 'Skip'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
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
                        count: pages.length,
                        active: _page,
                        activeColor: pages[_page].accent,
                      ),
                      const SizedBox(height: 18),
                      KidButton(
                        label: _isLast
                            ? tr(context, 'අරඹමු', ta: 'தொடங்குவோம்', en: 'Get started')
                            : tr(context, 'ඊළඟට', ta: 'அடுத்தது', en: 'Next'),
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
    this.isSvg = true,
  });

  final String asset;
  final String title;
  final String subtitle;
  final String english;
  final Color accent;
  final bool isSvg;
  final BoxFit fit;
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
      padding: EdgeInsets.fromLTRB(16, topReserve, 16, bottomReserve),
      child: Column(
        children: [
          Expanded(child: _Hero(page: page)),
          const SizedBox(height: 20),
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
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.all(page.artPadding),
        child: page.isSvg
            ? AppAssets.svg(page.asset, fit: page.fit)
            : Image(image: AppAssets.image(page.asset), fit: page.fit),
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
