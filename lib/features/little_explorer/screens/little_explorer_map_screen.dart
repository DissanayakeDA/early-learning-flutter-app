import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/utils/tamil_tts.dart';
import '../data/little_explorer_data.dart';
import '../models/explorer_zone.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import 'explorer_zone_detail_screen.dart';
import '../../../core/assets/app_assets.dart';

const _kMapTitle = LocalizedText(
  'පුංචි ගවේෂකයා',
  ta: 'சிறிய ஆய்வாளர்',
  en: 'Little Explorer',
);

/// Zones that are visible as coming-soon content but cannot be opened yet —
/// they show a padlock and ignore taps. Every zone is playable right now, so
/// this is empty; add an id back here to hold a zone back again. Keeping the
/// lock keyed by id makes it independent of tile position, so reordering the
/// map can never accidentally unlock one of them.
const _kLockedZoneIds = <String>{};

/// Child-facing map order. Keep the source data order untouched because
/// progress is keyed by stable zone/activity ids, not by tile position.
List<ExplorerZone> _orderedExplorerZones() {
  const firstZoneIds = ['plant_lab', 'water_explorer'];
  final byId = {for (final zone in littleExplorerZones) zone.id: zone};
  return [
    for (final id in firstZoneIds)
      if (byId[id] case final zone?) zone,
    for (final zone in littleExplorerZones)
      if (!firstZoneIds.contains(zone.id)) zone,
  ];
}

class LittleExplorerMapScreen extends StatefulWidget {
  const LittleExplorerMapScreen({super.key});

  @override
  State<LittleExplorerMapScreen> createState() =>
      _LittleExplorerMapScreenState();
}

class _LittleExplorerMapScreenState extends State<LittleExplorerMapScreen>
    with SingleTickerProviderStateMixin {
  final List<ExplorerZone> _zones = _orderedExplorerZones();

  @override
  void initState() {
    super.initState();
    loadExplorerProgress().then((_) {
      if (mounted) setState(() {});
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceTitle());
  }

  Future<void> _announceTitle() async {
    if (!mounted) return;
    switch (AppLanguageScope.code) {
      case 'ta':
        final text = _kMapTitle.ta;
        if (text != null && text.isNotEmpty) await TamilTts.speak(text);
      case 'en':
        final text = _kMapTitle.en;
        if (text != null && text.isNotEmpty) await EnglishTts.speak(text);
    }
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
          text: _kMapTitle.of(context),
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
        final tileHeight = tileWidth / 0.78;
        final rows = <Widget>[];

        for (int i = 0; i < zones.length; i += 2) {
          final firstLocked = _kLockedZoneIds.contains(zones[i].id);
          final first = _ZoneTile(
            zone: zones[i],
            phase: i * 0.45,
            delayMs: i * 120,
            locked: firstLocked,
            onTap: firstLocked ? null : () => _openZone(context, zones[i]),
          );

          if (i + 1 < zones.length) {
            final secondLocked = _kLockedZoneIds.contains(zones[i + 1].id);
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
                      delayMs: (i + 1) * 120,
                      locked: secondLocked,
                      onTap: secondLocked
                          ? null
                          : () => _openZone(context, zones[i + 1]),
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
    required this.locked,
    required this.onTap,
  });

  final ExplorerZone zone;
  final double phase;
  final int delayMs;
  final bool locked;
  final VoidCallback? onTap;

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
    duration: const Duration(milliseconds: 600),
  );

  late final AnimationController _pulseGlow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _enter.forward();
    });
    final completedCount =
        widget.zone.activities.where((a) => a.isCompleted).length;
    if (!widget.locked && completedCount < widget.zone.activities.length) {
      _pulseGlow.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _enter.dispose();
    _pulseGlow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.zone.color);
    final completedCount =
        widget.zone.activities.where((a) => a.isCompleted).length;
    final totalCount = widget.zone.activities.length;
    final allDone = completedCount == totalCount;
    final enter = CurvedAnimation(parent: _enter, curve: Curves.elasticOut);

    return AnimatedBuilder(
      animation: Listenable.merge([_float, _enter, _pulseGlow]),
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_float.value);
        final dy = math.sin((t + widget.phase) * math.pi * 2) * 4;
        final scale = (_pressed ? 0.92 : 1.0) * enter.value.clamp(0.0, 1.0);
        final glowT = _pulseGlow.value;
        return Opacity(
          opacity: _enter.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: Container(
                decoration: allDone
                    ? null
                    : BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.15 + 0.15 * glowT),
                            blurRadius: 12 + 8 * glowT,
                            spreadRadius: 2 * glowT,
                          ),
                        ],
                      ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: GestureDetector(
        onTapDown:
            widget.locked ? null : (_) => setState(() => _pressed = true),
        onTapUp: widget.locked ? null : (_) => setState(() => _pressed = false),
        onTapCancel:
            widget.locked ? null : () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, _darken(color, 0.15)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.6),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: _darken(color, 0.15).withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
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
                                ? Image(
                                    image: AppAssets.image(
                                        widget.zone.imageAsset!),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(
                                        widget.zone.icon,
                                        style: const TextStyle(fontSize: 48),
                                      ),
                                    ),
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
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: allDone
                                    ? Colors.green.shade50
                                        .withValues(alpha: 0.95)
                                    : Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: allDone
                                      ? Colors.green.shade300
                                      : Colors.white.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    allDone
                                        ? Icons.check_circle_rounded
                                        : Icons.play_circle_outline_rounded,
                                    size: 14,
                                    color: allDone
                                        ? Colors.green.shade600
                                        : _darken(color, 0.12),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$completedCount/$totalCount',
                                    style: TextStyle(
                                      color: allDone
                                          ? Colors.green.shade700
                                          : _darken(color, 0.12),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (allDone)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700),
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFD700)
                                          .withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.star_rounded,
                                    color: Colors.white, size: 16),
                              ),
                            ),
                          if (widget.locked)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.38),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.22),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.lock_rounded,
                                    color: _darken(color, 0.15),
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.zone.title.of(context),
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: totalCount == 0
                                ? 0
                                : completedCount / totalCount,
                            minHeight: 5,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.25),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              allDone
                                  ? const Color(0xFFFFD700)
                                  : Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 14,
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.28),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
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
