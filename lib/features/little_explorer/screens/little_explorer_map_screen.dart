import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../../../core/localization/localized_text.dart';

import '../data/little_explorer_data.dart';
import '../models/explorer_zone.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import 'explorer_zone_detail_screen.dart';

class LittleExplorerMapScreen extends StatefulWidget {
  const LittleExplorerMapScreen({super.key});

  @override
  State<LittleExplorerMapScreen> createState() =>
      _LittleExplorerMapScreenState();
}

class _LittleExplorerMapScreenState extends State<LittleExplorerMapScreen>
    with SingleTickerProviderStateMixin {
  final List<ExplorerZone> _zones = littleExplorerZones;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    // Restore all orientations when leaving so the OS auto-rotate setting takes effect.
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = _zones.fold<int>(
      0,
      (sum, zone) =>
          sum + zone.activities.where((a) => a.isCompleted).length,
    );
    final total =
        _zones.fold<int>(0, (sum, zone) => sum + zone.activities.length);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF0FBF4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const ExplorerBackButton(color: Color(0xFF1B7F5A)),
        title: ExplorerTitlePill(
          text: const LocalizedText(
            'පුංචි ගවේෂකයා',
            ta: 'சிறிய ஆய்வாளர்',
            en: 'Little Explorer',
          ).of(context),
          color: const Color(0xFF1B7F5A),
          decoration: '🍃',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: ExplorerStarsBadge(stars: totalExplorerStars)),
          ),
        ],
      ),
      body: ExplorerBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: kToolbarHeight),
              _BunnyBanner(
                completed: completed,
                total: total,
                floatAnim: _floatController,
              ),
              const SizedBox(height: 4),
              Expanded(
                child: _AdventureZoneList(
                  zones: _zones,
                  onChanged: _refresh,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }
}

// ── Bunny Banner ──────────────────────────────────────────────────────────────

class _BunnyBanner extends StatelessWidget {
  const _BunnyBanner({
    required this.completed,
    required this.total,
    required this.floatAnim,
  });

  final int completed;
  final int total;
  final Animation<double> floatAnim;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF56C170), Color(0xFF1B7F5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B7F5A).withValues(alpha: 0.38),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: CustomPaint(painter: _BannerDotsPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: floatAnim,
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, -6 * floatAnim.value),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image.asset(
                          'assets/images/animals_and_behaviors/bunny_happy_face.png',
                          width: 68,
                          height: 68,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Text(
                            '🐰',
                            style: TextStyle(fontSize: 54),
                          ),
                        ),
                        const Positioned(
                          right: -6,
                          bottom: -4,
                          child: Text('🔎', style: TextStyle(fontSize: 20)),
                        ),
                        const Positioned(
                          left: -6,
                          top: -4,
                          child: Text('✨', style: TextStyle(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        const LocalizedText(
                          'අපි අද වටපිටාව නිරීක්ෂණය කරමු!',
                          ta: 'இன்று நாம் சுற்றுப்புறத்தை கவனிப்போம்!',
                          en: 'Let\'s explore the world around us today!',
                        ).of(context),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.28),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${const LocalizedText('කළ වැඩ:', ta: 'முடிந்தவை:', en: 'Done:').of(context)} $completed / $total  ⭐',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    final rand = math.Random(42);
    for (int i = 0; i < 18; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = 6.0 + rand.nextDouble() * 18;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_BannerDotsPainter _) => false;
}

// ── Adventure Zone List ───────────────────────────────────────────────────────

class _AdventureZoneList extends StatelessWidget {
  const _AdventureZoneList({required this.zones, required this.onChanged});

  final List<ExplorerZone> zones;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      physics: const BouncingScrollPhysics(),
      itemCount: zones.length,
      separatorBuilder: (_, __) => const _PathDivider(),
      itemBuilder: (context, index) {
        final zone = zones[index];
        return _ZoneCard(
          zone: zone,
          alignLeft: index.isEven,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ExplorerZoneDetailScreen(zone: zone),
              ),
            );
            onChanged();
          },
        );
      },
    );
  }
}

// ── Path Divider ──────────────────────────────────────────────────────────────

class _PathDivider extends StatelessWidget {
  const _PathDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26,
      child: Center(
        child: CustomPaint(
          size: const Size(6, 26),
          painter: _DashedLinePainter(),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF88C9A2)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    const dashH = 6.0;
    const gap = 5.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + dashH, size.height)),
        paint,
      );
      y += dashH + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter _) => false;
}

// ── Zone Card ─────────────────────────────────────────────────────────────────

class _ZoneCard extends StatelessWidget {
  const _ZoneCard({
    required this.zone,
    required this.alignLeft,
    required this.onTap,
  });

  final ExplorerZone zone;
  final bool alignLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(zone.color);
    final completedCount =
        zone.activities.where((a) => a.isCompleted).length;
    final totalCount = zone.activities.length;
    final lang = Localizations.localeOf(context).languageCode;
    final title = zone.title.of(context);
    final description = zone.description.of(context);
    final showSubtitle = lang != 'en';

    return Align(
      alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.87,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border:
                  Border.all(color: color.withValues(alpha: 0.38), width: 3),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Colored header strip ──────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.11),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(23)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withValues(alpha: 0.4),
                            width: 3,
                          ),
                        ),
                        child: Text(
                          zone.icon,
                          style: const TextStyle(fontSize: 34),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: _darken(color, 0.2),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            if (showSubtitle) ...[
                              const SizedBox(height: 3),
                              Text(
                                zone.englishTitle,
                                style: TextStyle(
                                  color: _darken(color, 0.08)
                                      .withValues(alpha: 0.65),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Circular donut progress
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: zone.progress,
                              strokeWidth: 5.5,
                              backgroundColor: color.withValues(alpha: 0.15),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(color),
                            ),
                            Text(
                              '${(zone.progress * 100).round()}%',
                              style: TextStyle(
                                color: _darken(color, 0.15),
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Description + activity count ──────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 11, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF607D6B),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: color.withValues(alpha: 0.28),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_outline_rounded,
                                size: 13, color: _darken(color, 0.1)),
                            const SizedBox(width: 4),
                            Text(
                              '$completedCount / $totalCount',
                              style: TextStyle(
                                color: _darken(color, 0.1),
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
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
    );
  }
}

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
