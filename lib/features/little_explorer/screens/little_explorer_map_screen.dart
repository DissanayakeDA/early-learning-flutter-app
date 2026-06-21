import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFFF3D6),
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
              Expanded(
                child: _ExplorerZoneGrid(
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

class _ExplorerZoneGrid extends StatelessWidget {
  const _ExplorerZoneGrid({required this.zones, required this.onChanged});

  final List<ExplorerZone> zones;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 56) / 2;
        final tileHeight = tileWidth / 0.84;
        final rows = <Widget>[];

        for (int i = 0; i < zones.length; i += 2) {
          final first = _ZoneTile(
            zone: zones[i],
            phase: i * 0.45,
            delayMs: i * 90,
            onTap: () => _openZone(context, zones[i]),
          );

          if (i + 1 < zones.length) {
            rows.add(
              Row(
                children: [
                  SizedBox(width: tileWidth, height: tileHeight, child: first),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: tileWidth,
                    height: tileHeight,
                    child: _ZoneTile(
                      zone: zones[i + 1],
                      phase: (i + 1) * 0.45,
                      delayMs: (i + 1) * 90,
                      onTap: () => _openZone(context, zones[i + 1]),
                    ),
                  ),
                ],
              ),
            );
          } else {
            rows.add(
              Center(
                child: SizedBox(
                  width: tileWidth,
                  height: tileHeight,
                  child: first,
                ),
              ),
            );
          }

          if (i + 2 < zones.length || i + 1 == zones.length) {
            rows.add(const SizedBox(height: 16));
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          physics: const BouncingScrollPhysics(),
          child: Column(children: rows),
        );
      },
    );
  }

  Future<void> _openZone(BuildContext context, ExplorerZone zone) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExplorerZoneDetailScreen(zone: zone)),
    );
    onChanged();
  }
}

class _ZoneTile extends StatefulWidget {
  const _ZoneTile({
    required this.zone,
    required this.phase,
    required this.delayMs,
    required this.onTap,
  });

  final ExplorerZone zone;
  final double phase;
  final int delayMs;
  final VoidCallback onTap;

  @override
  State<_ZoneTile> createState() => _ZoneTileState();
}

class _ZoneTileState extends State<_ZoneTile> with TickerProviderStateMixin {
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
    final color = Color(widget.zone.color);
    final completedCount =
        widget.zone.activities.where((a) => a.isCompleted).length;
    final totalCount = widget.zone.activities.length;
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
              colors: [color.withValues(alpha: 0.84), _darken(color, 0.18)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.65),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: _darken(color, 0.12).withValues(alpha: 0.42),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: widget.zone.imageAsset != null
                            ? Image.asset(
                                widget.zone.imageAsset!,
                                fit: BoxFit.cover,
                              )
                            : Center(
                                child: Text(
                                  widget.zone.icon,
                                  style: const TextStyle(fontSize: 48),
                                ),
                              ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_circle_outline_rounded,
                                size: 13,
                                color: _darken(color, 0.12),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '$completedCount/$totalCount',
                                style: TextStyle(
                                  color: _darken(color, 0.12),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.zone.title.of(context),
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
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

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
