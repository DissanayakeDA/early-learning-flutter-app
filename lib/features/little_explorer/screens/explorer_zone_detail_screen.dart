import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) {
    final color = Color(widget.zone.color);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: widget.zone.title,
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
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight),
            child: isLandscape
                ? Row(
                    children: [
                      SizedBox(width: 320, child: _ZoneHero(zone: widget.zone)),
                      Expanded(
                          child: _ActivityList(
                              zone: widget.zone, onDone: _refresh)),
                    ],
                  )
                : Column(
                    children: [
                      _ZoneHero(zone: widget.zone),
                      Expanded(
                          child: _ActivityList(
                              zone: widget.zone, onDone: _refresh)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }
}

class _ZoneHero extends StatelessWidget {
  const _ZoneHero({required this.zone});

  final ExplorerZone zone;

  @override
  Widget build(BuildContext context) {
    final color = Color(zone.color);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 360;
        return Container(
          margin: const EdgeInsets.all(16),
          padding: EdgeInsets.all(compact ? 14 : 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.94),
                _darken(color, 0.12),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: compact ? 58 : 76,
                height: compact ? 58 : 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  zone.icon,
                  style: TextStyle(fontSize: compact ? 34 : 48),
                ),
              ),
              SizedBox(height: compact ? 6 : 10),
              Text(
                zone.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 18 : 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: compact ? 4 : 7),
              Text(
                zone.description,
                textAlign: TextAlign.center,
                maxLines: compact ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 12 : 14,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: compact ? 10 : 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: zone.progress,
                  minHeight: compact ? 8 : 10,
                  backgroundColor: Colors.black.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.zone, required this.onDone});

  final ExplorerZone zone;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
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
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: zoneColor.withValues(alpha: 0.14), width: 2),
        boxShadow: [
          BoxShadow(
            color: zoneColor.withValues(alpha: 0.11),
            blurRadius: 12,
            offset: const Offset(0, 7),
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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: activity.isCompleted
                      ? const Color(0xFFE8F5E9)
                      : zoneColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: activity.isCompleted
                        ? Colors.green.shade200
                        : zoneColor.withValues(alpha: 0.22),
                    width: 2,
                  ),
                ),
                child: Icon(
                  activity.isCompleted
                      ? Icons.check_circle_rounded
                      : _iconFor(activity.type),
                  color:
                      activity.isCompleted ? Colors.green.shade700 : zoneColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        color: Color(0xFF66736F),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _TinyChip(text: activity.subArea, color: zoneColor),
                        if (activity.requiresAdult)
                          const _TinyChip(
                            text: 'ලොකු කෙනෙක් සමඟ',
                            color: Color(0xFFE65100),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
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

class _TinyChip extends StatelessWidget {
  const _TinyChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
