import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/data/models/auth_models.dart';
import '../../core/content/content_flag_service.dart';
import '../../core/content/content_keys.dart';
import '../../l10n/app_localizations.dart';
import '../admin/content_admin_screen.dart';

import '../auth/data/services/auth_service.dart';
import '../auth/presentation/widgets/bouncing_mascot.dart';
import '../chat/presentation/screens/chat_list_screen.dart';
import '../fine_motor/presentation/screens/letter_practice_entry_screen.dart';
import '../little_explorer/screens/little_explorer_map_screen.dart';
import '../pre_reading/presentation/screens/pre_reading_entry_screen.dart';
import '../fine_motor/presentation/screens/fine_motor_entry_screen.dart';
import '../numeracy/screens/numeracy_age_selection_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../stories/screens/story_library_screen.dart';
import '../ar_zoo/ar_zoo_screen.dart';
import '../sel/screens/feelings_home_screen.dart';
import 'adventure_menu_screen.dart';
import '../../app/router/activity_router_screen.dart';
import '../../shared/models/activity_runtime_type.dart';
import '../../core/utils/title_audio.dart';
import '../../core/assets/app_assets.dart';
import '../../core/platform/unity_launcher.dart';


/// The child's launch pad. Unlike the rest of the app (which is landscape), the
/// home screen is portrait so it reads like a friendly storybook cover: a full
/// illustrated background, a bouncing mascot and big, colourful activity tiles
/// that gently float and squish when tapped.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.childName = '', this.authService});

  /// The signed-in child's name, used as the initial greeting before the active
  /// child is resolved. Empty when unknown, in which case no name is shown.
  final String childName;

  /// Injectable for tests; defaults to a fresh [AuthService] in app usage.
  final AuthService? authService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final AuthService _authService = widget.authService ?? AuthService();

  /// Whether the top-corner menu is expanded to show Profile / Settings.
  bool _menuOpen = false;

  /// The active child's greeting name. Seeded from the widget, then refreshed
  /// from the active child so switching accounts updates the greeting.
  late String _childName = widget.childName;

  /// The currently signed-in user, resolved on start to pass roles and details dynamically.
  AuthUser? _currentUser;

  /// Whether the signed-in account is a super admin (gates the admin menu).
  bool _isAdmin = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setPortrait();
    _loadAccount();
    // Pick up any content the super admin toggled since the last launch.
    ContentFlagService().refresh();
  }

  /// Resolves the active child's greeting name and the account's admin status
  /// in a single `/auth/me` round-trip.
  Future<void> _loadAccount() async {
    final user = await _authService.me();
    if (!mounted) return;
    final child = await _authService.activeChild(user);
    if (!mounted) return;
    final nickname = child?.nickname?.trim() ?? '';
    setState(() {
      _childName = nickname.isNotEmpty
          ? nickname
          : (child?.name.trim() ?? _childName);
      _isAdmin = user?.isSuperAdmin ?? false;
    });
  }

  Future<void> _loadGreeting() async {
    final user = await _authService.me();
    final child = await _authService.activeChild(user);
    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _isAdmin = user?.isSuperAdmin ?? false;
      if (child != null) {
        final nickname = child.nickname?.trim() ?? '';
        _childName = nickname.isNotEmpty ? nickname : child.name.trim();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-assert portrait when the app comes back to the foreground — but
    // only if this screen is still the visible route. HomeScreen stays
    // mounted under everything pushed on top of it, so without this guard
    // a resume event fired while a landscape-locked video/activity screen
    // is on top (video_player can trigger inactive/resumed transitions on
    // its own) would yank the orientation back to portrait mid-playback.
    if (state == AppLifecycleState.resumed &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      _setPortrait();
    }
  }

  void _setPortrait() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  Future<void> _setLandscape() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  /// Opens [screen]. Stories are designed for landscape, so we flip there and
  /// back; everything returns to portrait once we're home again.
  Future<void> _open(Widget screen, {required bool landscape, String? routeName}) async {
    if (landscape) {
      // Wait for the platform to actually finish rotating before pushing the
      // new route. Without this pause the page transition starts while the
      // surface is still mid-rotation, so the first frame or two paints the
      // old portrait content stretched into the new landscape framebuffer —
      // a garbled flash across the destination screen's title bar.
      await _setLandscape();
      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
    }
    await Navigator.of(context).push(
      PageRouteBuilder(
        settings: routeName != null ? RouteSettings(name: routeName) : null,
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, anim, __, child) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOut);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
    if (!mounted) return;
    // The popped screen may restore landscape in its own dispose(), which runs
    // around the same time this future resolves. Re-assert portrait on the next
    // frame so we always win the race back home.
    _setPortrait();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _setPortrait();
    });
  }

  /// Opens the embedded Unity 3D "Toys Land" game. It runs as a full-screen
  /// native activity (Android only), so there is no Flutter route to push —
  /// the child comes back here with the system back button.
  Future<void> _openToysLand() async {
    final launched = await UnityLauncher.launchToysLand();
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.toysLandUnavailable),
        ),
      );
    }
  }

  /// Opens one of the web-based AR/art experiences in the device browser.
  /// WebAR needs full camera access, so the external browser is used rather
  /// than an embedded WebView.
  Future<void> _openWebExperience(String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.webExperienceUnavailable),
        ),
      );
    }
  }

  void _toggleMenu() {
    HapticFeedback.selectionClick();
    setState(() => _menuOpen = !_menuOpen);
  }

  /// Closes the menu, then opens [screen] (both destinations stay portrait).
  /// The active child may change while in the Profile screen, so refresh the
  /// greeting once we return.
  Future<void> _openFromMenu(Widget screen) async {
    setState(() => _menuOpen = false);
    await _open(screen, landscape: false);
    await _loadGreeting();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3D6),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Illustrated background ──────────────────────────────────────
       Image(image: AppAssets.image(
  'assets/images/background/main_bg.jpg'),
  fit: BoxFit.cover,
  alignment: Alignment.topCenter,
),


          // Soft scrim so the tiles and text stay readable over the artwork.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.28),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          // ── Foreground content ──────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _Header(childName: _childName),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: _ActivityGrid(
                        onStories: () =>
                            _open(const StoryLibraryScreen(), landscape: true),
                        onLetters: () => _open(
                          LetterPracticeEntryScreen(
                            languageCode:
                                Localizations.localeOf(context).languageCode,
                          ),
                          landscape: false,
                        ),
                        onMaths: () => _open(
                          // Assets are downloaded up front after registration
                          // (see InitialAssetDownloadScreen), so features open
                          // directly with no per-feature download gate.
                          const NumeracyAgeSelectionScreen(),
                          landscape: false,
                        ),
                        onHealthyHabits: () => _open(
                          const ActivityRouterScreen(
                            activityRuntimeType:
                                ActivityRuntimeType.healthyMeQuest,
                          ),
                          landscape: false,
                        ),
                        onFeelings: () => _open(
                          const FeelingsHomeScreen(),
                          landscape: false,
                          routeName: '/feelings-home',
                        ),
                        onAdventure: () => _open(
                          const AdventureMenuScreen(),
                          landscape: false,
                        ),
                        onLittleExplorer: () => _open(
                          const LittleExplorerMapScreen(),
                          landscape: false,
                        ),
                        onPreReading: () => _open(
                          PreReadingEntryScreen(
                            languageCode:
                                Localizations.localeOf(context).languageCode,
                          ),
                          landscape: false,
                        ),
                        onFineMotor: () => _open(
                          FineMotorEntryScreen(
                            languageCode:
                                Localizations.localeOf(context).languageCode,
                          ),
                          landscape: false,
                        ),
                        onToysLand: _openToysLand,
                        onArtWorld: () => _openWebExperience(
                            'https://melodious-melomakarona-7bf99d.netlify.app/'),
                        onArZoo: () => _open(
                          const ArZooScreen(),
                          landscape: false,
                        ),
                        onFestive: () => _openWebExperience(
                            'https://smartbuds-poson.netlify.app/lantern2'),
                        onArStory: () => _openWebExperience(
                            'https://elliejourney.netlify.app/'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Top-corner menu (profile + settings) ────────────────────────
          // A transparent scrim closes the menu when tapping anywhere else.
          if (_menuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleMenu,
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Align(
                alignment: Alignment.topRight,
                child: _CornerMenu(
                  open: _menuOpen,
                  isAdmin: _isAdmin,
                  onToggle: _toggleMenu,
                  onProfile: () => _openFromMenu(const ProfileScreen()),
                  onSettings: () => _openFromMenu(const SettingsScreen()),
                  onAdmin: () => _openFromMenu(const ContentAdminScreen()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Top-corner toggle menu ─────────────────────────────────────────────────────

/// A single round toggle button that expands to reveal Profile and Settings
/// actions. The button rotates between a menu and close icon so it reads as one
/// thing that opens and shuts.
class _CornerMenu extends StatelessWidget {
  const _CornerMenu({
    required this.open,
    required this.isAdmin,
    required this.onToggle,
    required this.onProfile,
    required this.onSettings,
    required this.onAdmin,
  });

  final bool open;
  final bool isAdmin;
  final VoidCallback onToggle;
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onAdmin;


  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The toggle itself.
        GestureDetector(
          onTap: onToggle,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                open ? Icons.close_rounded : Icons.menu_rounded,
                key: ValueKey(open),
                color: const Color(0xFF0D5C49),
                size: 26,
              ),
            ),
          ),
        ),

        // The expanding actions. AnimatedSize gives a smooth open/close.
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topRight,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MenuAction(
                        icon: Icons.person_rounded,
                        label: l.menuAccount,
                        colors: const [Color(0xFF12B886), Color(0xFF0D8B6F)],
                        onTap: onProfile,
                      ),
                      const SizedBox(height: 10),
                      _MenuAction(
                        icon: Icons.settings_rounded,
                        label: l.settingsTitle,
                        colors: const [Color(0xFF4DABF7), Color(0xFF1565C0)],
                        onTap: onSettings,
                      ),
                      if (isAdmin) ...[
                        const SizedBox(height: 10),
                        _MenuAction(
                          icon: Icons.tune_rounded,
                          label: l.menuContentControl,
                          colors: const [Color(0xFF845EF7), Color(0xFF5F3DC4)],
                          onTap: onAdmin,
                        ),
                      ],
                    ],
                  ),
                )
              : const SizedBox(width: 0, height: 0),
        ),
      ],
    );
  }
}

/// A labelled pill used inside the expanded [_CornerMenu].
class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header (mascot + title) ───────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.childName});

  final String childName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final name = childName.trim();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child:
            Transform.translate(offset: Offset(0, (1 - t) * -24), child: child),
      ),
      child: Column(
        children: [
          // Bunny mascot with a little speech bubble greeting the child.
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const BouncingMascot(emoji: '🐰', size: 58),
              if (name.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: _SpeechBubble(text: l.homeGreeting(name)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ─── Speech bubble ─────────────────────────────────────────────────────────────

/// A small rounded chat bubble with a tail pointing left toward the mascot.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Tail pointing back toward the bunny.
        CustomPaint(
          size: const Size(9, 16),
          painter: _BubbleTailPainter(),
        ),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D5C49),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Draws the little triangular tail on the left edge of [_SpeechBubble].
class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final path = Path()
      ..moveTo(size.width, size.height * 0.2)
      ..lineTo(0, size.height * 0.5)
      ..lineTo(size.width, size.height * 0.8)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Activity grid ─────────────────────────────────────────────────────────────

class _ActivityGrid extends StatelessWidget {
  const _ActivityGrid({
    required this.onStories,
    required this.onLetters,
    required this.onMaths,
    required this.onHealthyHabits,
    required this.onFeelings,
    required this.onAdventure,
    required this.onLittleExplorer,
    required this.onPreReading,
    required this.onFineMotor,
    required this.onToysLand,
    required this.onArtWorld,
    required this.onArZoo,
    required this.onFestive,
    required this.onArStory,
  });

  final VoidCallback onStories;
  final VoidCallback onLetters;
  final VoidCallback onMaths;
  final VoidCallback onHealthyHabits;
  final VoidCallback onFeelings;
  final VoidCallback onAdventure;
  final VoidCallback onLittleExplorer;
  final VoidCallback onPreReading;
  final VoidCallback onFineMotor;
  final VoidCallback onToysLand;
  final VoidCallback onArtWorld;
  final VoidCallback onArZoo;
  final VoidCallback onFestive;
  final VoidCallback onArStory;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // Each tile is shown only when its category is enabled by the super admin.
    final tiles = <Widget>[
      if (ContentFlagService.isEnabled(ContentKeys.categoryStories))
        _ActivityTile(
          emoji: '📖',
          title: l.tileStoriesTitle,
          subtitle: l.tileStoriesSubtitle,
          colors: const [Color(0xFF12B886), Color(0xFF0D8B6F)],
          phase: 0.0,
          delayMs: 0,
          onTap: onStories,
          imageAsset: 'assets/images/icons/home_page/Icon1.png',
        ),
      // Letter-writing card hidden for now.
      // if (ContentFlagService.isEnabled(ContentKeys.categoryLetters))
      //   _ActivityTile(
      //     emoji: '✏️',
      //     title: l.tileLettersTitle,
      //     subtitle: l.tileLettersSubtitle,
      //     colors: const [Color(0xFF4DABF7), Color(0xFF1565C0)],
      //     phase: 0.5,
      //     delayMs: 120,
      //     onTap: onLetters,
      //     imageAsset: 'assets/images/icons/home_page/Icon2.png',
      //   ),
      if (ContentFlagService.isEnabled(ContentKeys.categoryNumeracy))
        _ActivityTile(
          emoji: '🔢',
          title: l.tileMathsTitle,
          subtitle: l.tileMathsSubtitle,
          colors: const [Color(0xFFB197FC), Color(0xFF6A1B9A)],
          phase: 1.0,
          delayMs: 240,
          onTap: onMaths,
          imageAsset: 'assets/images/icons/home_page/Icon3.png',
        ),
      if (ContentFlagService.isEnabled(ContentKeys.categoryHealthyMe))
        _ActivityTile(
          emoji: '🥗',
          title: l.tileHealthyTitle,
          subtitle: l.tileHealthySubtitle,
          colors: const [Color(0xFF69DB7C), Color(0xFF2F9E44)],
          phase: 1.5,
          delayMs: 360,
          onTap: onHealthyHabits,
          imageAsset: 'assets/images/icons/home_page/Icon4.png',
        ),
      if (ContentFlagService.isEnabled(ContentKeys.categoryFeelings))
        _ActivityTile(
          emoji: '🤗',
          title: l.tileFeelingsTitle,
          subtitle: '',
          colors: const [Color(0xFFFFB300), Color(0xFFE65100)],
          phase: 2.5,
          delayMs: 600,
          onTap: onFeelings,
          imageAsset: 'assets/images/icons/home_page/Icon5.png',
        ),
      if (ContentFlagService.isEnabled(ContentKeys.categoryAdventure))
        _ActivityTile(
          emoji: '🗺️',
          title: l.tileAdventureTitle,
          subtitle: l.tileAdventureSubtitle,
          colors: const [Color(0xFFFF8787), Color(0xFFE03131)],
          phase: 3.0,
          delayMs: 720,
          onTap: onAdventure,
          imageAsset: 'assets/images/icons/home_page/Icon6.png',
        ),
      if (ContentFlagService.isEnabled(ContentKeys.categoryLittleExplorer))
        _ActivityTile(
          emoji: '🔎',
          title: l.tileExplorerTitle,
          subtitle: l.tileExplorerSubtitle,
          colors: const [Color(0xFF26A69A), Color(0xFF00695C)],
          phase: 3.5,
          delayMs: 840,
          onTap: onLittleExplorer,
          imageAsset: 'assets/images/icons/home_page/Icon7.png',
        ),
      // ── Merged BrightSteps modules ──────────────────────────────────────
      _ActivityTile(
        emoji: '📚',
        title: l.tilePreReadingTitle,
        subtitle: l.tilePreReadingSubtitle,
        colors: const [Color(0xFF4DABF7), Color(0xFF1565C0)],
        phase: 4.0,
        delayMs: 960,
        onTap: onPreReading,
        imageAsset: 'assets/images/icons/home_page/Icon8.png',
      ),
      _ActivityTile(
        emoji: '✋',
        title: l.tileFineMotorTitle,
        subtitle: l.tileFineMotorSubtitle,
        colors: const [Color(0xFFB197FC), Color(0xFF6A1B9A)],
        phase: 4.5,
        delayMs: 1080,
        onTap: onFineMotor,
        imageAsset: 'assets/images/icons/home_page/Icon9.png',
      ),
      // Unity 3D game — opens as a full-screen native activity (Android only).
      _ActivityTile(
        emoji: '🧸',
        title: l.tileToysLandTitle,
        subtitle: '',
        colors: const [Color(0xFFFFC078), Color(0xFFE8590C)],
        phase: 5.0,
        delayMs: 1200,
        onTap: onToysLand,
        imageAsset: 'assets/images/3D Game.png',
      ),
      // Web-based AR/art experiences — open in the device browser.
      _ActivityTile(
        emoji: '🎨',
        title: l.tileArtWorldTitle,
        subtitle: '',
        colors: const [Color(0xFFF783AC), Color(0xFFC2255C)],
        phase: 5.5,
        delayMs: 1320,
        onTap: onArtWorld,
        imageAsset: 'assets/images/art-world.jpeg',
      ),
      _ActivityTile(
        emoji: '🦁',
        title: l.tileArZooTitle,
        subtitle: '',
        colors: const [Color(0xFF69DB7C), Color(0xFF2B8A3E)],
        phase: 6.0,
        delayMs: 1440,
        onTap: onArZoo,
        imageAsset: 'assets/images/AR Safari.png',
      ),
      _ActivityTile(
        emoji: '🏮',
        title: l.tileFestiveTitle,
        subtitle: '',
        colors: const [Color(0xFFFFD43B), Color(0xFFF08C00)],
        phase: 6.5,
        delayMs: 1560,
        onTap: onFestive,
        imageAsset: 'assets/images/Lantern.png',
      ),
      _ActivityTile(
        emoji: '🐘',
        title: l.tileArStoryTitle,
        subtitle: '',
        colors: const [Color(0xFF63E6BE), Color(0xFF0B7285)],
        phase: 7.0,
        delayMs: 1680,
        onTap: onArStory,
        imageAsset: 'assets/images/ar-stroy-crd.jpeg',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 16) / 2;
        final tileHeight = tileWidth / 0.85;
        final List<Widget> rows = [];
        for (int i = 0; i < tiles.length; i += 2) {
          if (i + 1 < tiles.length) {
            rows.add(Row(
              children: [
                SizedBox(width: tileWidth, height: tileHeight, child: tiles[i]),
                const SizedBox(width: 16),
                SizedBox(
                    width: tileWidth,
                    height: tileHeight,
                    child: tiles[i + 1]),
              ],
            ));
          } else {
            rows.add(Center(
              child: SizedBox(
                  width: tileWidth, height: tileHeight, child: tiles[i]),
            ));
          }
          if (i + 2 < tiles.length || i + 1 == tiles.length) {
            rows.add(const SizedBox(height: 16));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

// ─── Activity tile ─────────────────────────────────────────────────────────────

/// A chunky, colourful tile that floats gently forever, scales in on first
/// appearance and squishes when a small finger presses it.
class _ActivityTile extends StatefulWidget {
  const _ActivityTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.phase,
    required this.delayMs,
    required this.onTap,
    this.imageAsset,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final String? imageAsset;

  /// Phase offset (in radians-ish units) so tiles don't all bob in unison.
  final double phase;

  /// Entrance stagger so tiles pop in one after another.
  final int delayMs;

  final VoidCallback onTap;

  @override
  State<_ActivityTile> createState() => _ActivityTileState();
}

class _ActivityTileState extends State<_ActivityTile>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _enter.forward();
    });
  }

  @override
  void dispose() {
    _float.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enter = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);

    return AnimatedBuilder(
      animation: Listenable.merge([_float, _enter]),
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_float.value);
        final dy = math.sin((t + widget.phase) * math.pi * 2) * 4;
        final scale = (_pressed ? 0.93 : 1.0) * enter.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: _enter.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.6), width: 3),
            boxShadow: [
              BoxShadow(
                color: widget.colors.last.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: widget.imageAsset != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image(image: AppAssets.image(
                            widget.imageAsset!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        )
                      : Center(
                          child: Text(widget.emoji,
                              style: const TextStyle(fontSize: 48)),
                        ),
                ),
              ),
              // Title text below the image area.
              Padding(
                padding:
                    const EdgeInsets.only(left: 10, right: 10, bottom: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}