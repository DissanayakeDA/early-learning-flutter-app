import 'package:flutter/material.dart';

import '../../data/themes_data.dart';
import '../../models/theme_module.dart';
import 'theme_detail_screen.dart';
import '../../../../core/models/mission_model.dart';
import '../../../missions/screens/mission_screen.dart';

class ThemeListScreen extends StatelessWidget {
  const ThemeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4E6),
      body: Column(
        children: [
          const _ThemesHeader(),
          Expanded(
            child: _ThemeGrid(),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ThemesHeader extends StatelessWidget {
  const _ThemesHeader();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
        child: Row(
          children: [
            // Back button
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: const Color(0xFF1A1A1A),
              iconSize: 28,
            ),
            const Icon(
              Icons.festival_rounded,
              color: Color(0xFFE85D04),
              size: 32,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'අපේ සංස්කෘතිය',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF370617),
                    ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF48C06).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.apps_rounded,
                      size: 16, color: Color(0xFFDC2F02)),
                  const SizedBox(width: 4),
                  Text(
                    '${themesData.length}',
                    style: const TextStyle(
                      color: Color(0xFFDC2F02),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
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

// ─── Grid ─────────────────────────────────────────────────────────────────────

class _ThemeGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: themesData.length,
      itemBuilder: (context, i) => _ThemeCard(module: themesData[i]),
    );
  }
}

// ─── Theme Card ───────────────────────────────────────────────────────────────

class _ThemeCard extends StatefulWidget {
  const _ThemeCard({required this.module});

  final ThemeModule module;

  @override
  State<_ThemeCard> createState() => _ThemeCardState();
}

class _ThemeCardState extends State<_ThemeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    lowerBound: 0.94,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _anim.reverse();
  void _onTapUp(TapUpDetails details) => _anim.forward();
  void _onTapCancel() => _anim.forward();

  void _openTheme() {
    Navigator.of(context).push(
      PageRouteBuilder(
        settings: const RouteSettings(name: '/map'),
        pageBuilder: (_, __, ___) {
          if (widget.module.activities.isEmpty) {
            return MissionScreen(
              mission: MissionModel()
                ..themeId = widget.module.id
                ..activityType = 'counting_game',
            );
          }
          return ThemeDetailScreen(module: widget.module);
        },
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.90, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: _openTheme,
      child: ScaleTransition(
        scale: _anim,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF48C06).withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover Image (Top half)
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        widget.module.icon,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFFBA08), Color(0xFFDC2F02)],
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.festival_rounded,
                                  size: 48, color: Colors.white),
                            ),
                          );
                        },
                      ),
                      // Play Button overlay
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFFDC2F02),
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Text Content (Bottom half)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.module.sinhalaTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF370617),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.module.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF6A040F),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
