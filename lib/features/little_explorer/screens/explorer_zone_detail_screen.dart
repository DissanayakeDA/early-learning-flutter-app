import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../data/little_explorer_data.dart';
import '../models/explorer_activity.dart';
import '../models/explorer_zone.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import 'explorer_activity_player_screen.dart';

class ExplorerZoneDetailScreen extends StatefulWidget {
  const ExplorerZoneDetailScreen({required this.zone, super.key});

  final ExplorerZone zone;

  @override
  State<ExplorerZoneDetailScreen> createState() =>
      _ExplorerZoneDetailScreenState();
}

class _ExplorerZoneDetailScreenState extends State<ExplorerZoneDetailScreen> {
  @override
  void initState() {
    super.initState();
    _lockPortrait();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _lockPortrait() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  void _refresh() {
    _lockPortrait();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.zone.color);
    final completedCount =
        widget.zone.activities.where((a) => a.isCompleted).length;
    final totalCount = widget.zone.activities.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: widget.zone.title.of(context),
          color: color,
          decoration: widget.zone.icon,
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
              // ── Zone banner ──────────────────────────────────────
              _ZoneBanner(
                zone: widget.zone,
                completed: completedCount,
                total: totalCount,
              ),
              // ── Activity list ────────────────────────────────────
              Expanded(
                child: _ActivityList(
                  zone: widget.zone,
                  onDone: _refresh,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Zone Banner ───────────────────────────────────────────────────────────────

class _ZoneBanner extends StatelessWidget {
  const _ZoneBanner({
    required this.zone,
    required this.completed,
    required this.total,
  });

  final ExplorerZone zone;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = Color(zone.color);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, _darken(color, 0.15)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Text(zone.icon, style: const TextStyle(fontSize: 36)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  zone.title.of(context),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  zone.description.of(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : completed / total,
                    minHeight: 8,
                    backgroundColor: Colors.black.withValues(alpha: 0.16),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$completed / $total',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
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

// ── Activity list ─────────────────────────────────────────────────────────────

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.zone, required this.onDone});

  final ExplorerZone zone;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: zone.activities.length,
      itemBuilder: (context, index) {
        final activity = zone.activities[index];
        return _ActivityCard(
          activity: activity,
          zoneColor: Color(zone.color),
          activityIndex: index,
          totalActivities: zone.activities.length,
          onDone: onDone,
        );
      },
    );
  }
}

// ── Activity card ─────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.zoneColor,
    required this.activityIndex,
    required this.totalActivities,
    required this.onDone,
  });

  final ExplorerActivity activity;
  final Color zoneColor;
  final int activityIndex;
  final int totalActivities;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: zoneColor.withValues(alpha: 0.18), width: 2),
        boxShadow: [
          BoxShadow(
            color: zoneColor.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ExplorerActivityPlayerScreen(
                activity: activity,
                color: zoneColor,
                activityIndex: activityIndex,
                totalActivities: totalActivities,
              ),
            ),
          );
          onDone();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Icon / completed check
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: activity.isCompleted
                      ? const Color(0xFFE8F5E9)
                      : zoneColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: activity.isCompleted
                        ? Colors.green.shade300
                        : zoneColor.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: Icon(
                  activity.isCompleted
                      ? Icons.check_circle_rounded
                      : _iconFor(activity.type),
                  color:
                      activity.isCompleted ? Colors.green.shade700 : zoneColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              // Title + description + chips
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title.of(context),
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      activity.description.of(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: Color(0xFF66736F),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _TinyChip(text: activity.subArea, color: zoneColor),
                        if (activity.requiresAdult)
                          _TinyChip(
                            text: _requiresAdultLabel(context),
                            color: const Color(0xFFE65100),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded,
                  color: zoneColor.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(ExplorerActivityType type) {
    switch (type) {
      case ExplorerActivityType.predictionExperiment:
        return Icons.science_rounded;
      case ExplorerActivityType.sorting:
        return Icons.category_rounded;
      case ExplorerActivityType.observationJournal:
        return Icons.visibility_rounded;
      case ExplorerActivityType.communityMatch:
        return Icons.people_alt_rounded;
      case ExplorerActivityType.steamChallenge:
        return Icons.construction_rounded;
      case ExplorerActivityType.ecoMission:
        return Icons.recycling_rounded;
    }
  }
}

// ── Tiny chip ─────────────────────────────────────────────────────────────────

class _TinyChip extends StatelessWidget {
  const _TinyChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: _darken(color, 0.18),
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

const _requiresAdult = LocalizedText(
  'ලොකු කෙනෙක් සමඟ',
  ta: 'பெரியவருடன்',
  en: 'With an adult',
);

String _requiresAdultLabel(BuildContext context) => _requiresAdult.of(context);

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
