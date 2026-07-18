import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/language_controller.dart';
import '../theme_map/screens/theme_map_screen.dart';
import '../themes/presentation/screens/theme_list_screen.dart';
import '../../core/assets/app_assets.dart';

class AdventureMenuScreen extends ConsumerWidget {
  const AdventureMenuScreen({super.key});

  void _open(BuildContext context, Widget screen, {required bool landscape, String? routeName}) {
    if (routeName == '/themes') {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else if (landscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
    Navigator.of(context).push(
      PageRouteBuilder(
        settings: routeName != null ? RouteSettings(name: routeName) : null,
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    ).then((_) {
      // Restore portrait for this menu screen
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageControllerProvider);
    final isTamil = currentLanguage.languageCode == AppLanguage.tamil.code;
    final isEnglish = currentLanguage.languageCode == AppLanguage.english.code;

    final String appBarTitle = isEnglish
        ? 'Adventure'
        : isTamil
            ? 'சாகசம்'
            : 'වික්‍රමය';

    final String worldTitle = isEnglish
        ? 'World'
        : isTamil
            ? 'உலகம்'
            : 'ලෝකය';

    final String worldSubtitle = isEnglish
        ? 'Environment & Animals'
        : isTamil
            ? 'சுற்றுச்சூழல் & விலங்குகள்'
            : 'පරිසරය සහ සත්තු';

    final String festivalsTitle = isEnglish
        ? 'Festivals'
        : isTamil
            ? 'விழாக்கள்'
            : 'උත්සව';

    final String festivalsSubtitle = isEnglish
        ? 'Culture & Themes'
        : isTamil
            ? 'கலாச்சாரம் & கருப்பொருள்கள்'
            : 'සංස්කෘතිය සහ තේමා';

    final String playNowText = isEnglish
        ? 'Play Now'
        : isTamil
            ? 'விளையாடு'
            : 'සෙල්ලම් කරමු';

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0D5C49), size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          appBarTitle,
          style: const TextStyle(
            color: Color(0xFF0D5C49),
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image(image: AppAssets.image(
              'assets/images/background/main_bg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MenuCard(
                        title: festivalsTitle,
                        subtitle: festivalsSubtitle,
                        playNowText: playNowText,
                        imagePath: 'assets/images/world_icon_2.png',
                        colors: const [Color(0xFFCE93D8), Color(0xFFAB47BC)], // Soft Purple
                        onTap: () => _open(context, const ThemeListScreen(), landscape: true, routeName: '/themes'),
                      ),
                      const SizedBox(height: 32),
                      _MenuCard(
                        title: worldTitle,
                        subtitle: worldSubtitle,
                        playNowText: playNowText,
                        imagePath: 'assets/images/world_icon_1.png',
                        colors: const [Color(0xFFFFAB91), Color(0xFFFF7043)], // Soft Coral
                        onTap: () => _open(context, const ThemeMapScreen(), landscape: false),
                      ),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String playNowText;
  final String imagePath;
  final List<Color> colors;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.playNowText,
    required this.imagePath,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 236,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Opacity(
                opacity: 0.15,
                child: Image(image: AppAssets.image(
                  imagePath),
                  width: 250,
                  height: 250,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                playNowText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colors.last.withOpacity(0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Image(image: AppAssets.image(
                      imagePath),
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
