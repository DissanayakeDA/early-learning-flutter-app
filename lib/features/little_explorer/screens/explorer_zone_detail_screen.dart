import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/utils/tamil_tts.dart';
import '../data/little_explorer_data.dart';
import '../models/explorer_activity.dart';
import '../models/explorer_zone.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import '../widgets/seed_diary/seed_diary_ui_kit.dart';
import 'explorer_activity_player_screen.dart';
import 'seed_diary/seed_diary_intro_screen.dart';

/// `seed_diary` gets its own multi-screen flow (plant → predict → calendar)
/// instead of the generic activity player — see `SeedDiaryIntroScreen`.
Widget _activityScreenFor(
  ExplorerActivity activity,
  Color color,
  int activityIndex,
  int totalActivities,
) {
  if (activity.id == 'seed_diary') {
    return SeedDiaryIntroScreen(activity: activity, color: color);
  }
  return ExplorerActivityPlayerScreen(
    activity: activity,
    color: color,
    activityIndex: activityIndex,
    totalActivities: totalActivities,
  );
}

/// Route for an activity tile. The seed diary's screens are tagged so its
/// close button can pop the whole flow back to this list in one tap.
MaterialPageRoute<void> _activityRouteFor(
  ExplorerActivity activity,
  Color color,
  int activityIndex,
  int totalActivities,
) {
  return MaterialPageRoute<void>(
    settings: activity.id == 'seed_diary' ? kSeedDiaryRouteSettings : null,
    builder: (_) => _activityScreenFor(
      activity,
      color,
      activityIndex,
      totalActivities,
    ),
  );
}

class ExplorerZoneDetailScreen extends StatefulWidget {
  const ExplorerZoneDetailScreen({required this.zone, super.key});

  final ExplorerZone zone;

  @override
  State<ExplorerZoneDetailScreen> createState() =>
      _ExplorerZoneDetailScreenState();
}

class _ExplorerZoneDetailScreenState extends State<ExplorerZoneDetailScreen> {
  final AudioPlayer _zoneAudioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _lockPortrait();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playZoneIntroAudio());
  }

  @override
  void dispose() {
    _zoneAudioPlayer.stop();
    _zoneAudioPlayer.dispose();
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

  Future<void> _playZoneIntroAudio() async {
    final lang = AppLanguageScope.code;
    if (lang == 'ta') {
      final text = widget.zone.title.ta;
      if (text == null || text.isEmpty) return;
      if (!mounted) return;
      await TamilTts.speak(text);
      return;
    }
    if (lang == 'en') {
      final text = widget.zone.title.en;
      if (text == null || text.isEmpty) return;
      if (!mounted) return;
      await EnglishTts.speak(text);
      return;
    }
    if (lang != 'si') return;
    final paths = widget.zone.siIntroAudioPaths;
    if (paths.isEmpty) return;
    await _playAudioSequence(paths);
  }

  Future<void> _playAudioSequence(List<String> paths) async {
    for (final path in paths) {
      if (!mounted) return;
      try {
        await _zoneAudioPlayer.stop();
        await _zoneAudioPlayer
            .play(AppAssets.audioSource(_toAssetSource(path)));
        await _zoneAudioPlayer.onPlayerComplete.first;
      } catch (_) {}
    }
  }

  String _toAssetSource(String path) =>
      path.startsWith('assets/') ? path.replaceFirst('assets/', '') : path;

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.zone.color);
    final completedCount =
        widget.zone.activities.where((a) => a.isCompleted).length;
    final totalCount = widget.zone.activities.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFFF3D6),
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
                  onActivityOpen: _zoneAudioPlayer.stop,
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

class _ZoneBanner extends StatefulWidget {
  const _ZoneBanner({
    required this.zone,
    required this.completed,
    required this.total,
  });

  final ExplorerZone zone;
  final int completed;
  final int total;

  @override
  State<_ZoneBanner> createState() => _ZoneBannerState();
}

class _ZoneBannerState extends State<_ZoneBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.zone.color);
    final allDone = widget.completed == widget.total && widget.total > 0;
    return AnimatedBuilder(
      animation: _float,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_float.value);
        return Transform.translate(
          offset: Offset(0, -2 * t),
          child: child,
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _lighten(color, 0.08),
              color,
              _darken(color, 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: allDone
                ? const Color(0xFFFFD700).withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.7),
            width: 3.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -4,
              top: -6,
              child: Text(
                allDone ? '🌟' : '🦋',
                style: TextStyle(fontSize: allDone ? 24 : 20),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: widget.zone.imageAsset != null
                      ? ClipOval(
                          child: Image(
                            image: AppAssets.image(widget.zone.imageAsset!),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(widget.zone.icon,
                          style: const TextStyle(fontSize: 36)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.zone.title.of(context),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: widget.total == 0
                                  ? 0
                                  : widget.completed / widget.total,
                              minHeight: 10,
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                allDone
                                    ? const Color(0xFFFFD700)
                                    : Colors.white,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 5,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10)),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.25),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            '${widget.completed} / ${widget.total}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (allDone) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD700)
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '⭐',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Color _lighten(Color color, [double amount = 0.1]) {
  final hsv = HSVColor.fromColor(color);
  return hsv
      .withValue((hsv.value + amount).clamp(0.0, 1.0))
      .withSaturation((hsv.saturation - amount * 0.3).clamp(0.0, 1.0))
      .toColor();
}

// ── Activity list ─────────────────────────────────────────────────────────────

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.zone,
    required this.onActivityOpen,
    required this.onDone,
  });

  final ExplorerZone zone;
  final Future<void> Function() onActivityOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final hasAnimalCards = zone.activities
        .any((a) => a.type == ExplorerActivityType.animalExploration);

    if (hasAnimalCards) {
      return _AnimalActivityGrid(
        zone: zone,
        onActivityOpen: onActivityOpen,
        onDone: onDone,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: zone.activities.length,
      itemBuilder: (context, index) {
        final activity = zone.activities[index];
        return _ActivityCard(
          activity: activity,
          zoneColor: Color(zone.color),
          activityIndex: index,
          totalActivities: zone.activities.length,
          onActivityOpen: onActivityOpen,
          onDone: onDone,
        );
      },
    );
  }
}

// ── Animal activity grid with video thumbnails ───────────────────────────────

class _AnimalActivityGrid extends StatelessWidget {
  const _AnimalActivityGrid({
    required this.zone,
    required this.onActivityOpen,
    required this.onDone,
  });

  final ExplorerZone zone;
  final Future<void> Function() onActivityOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: zone.activities.length,
      itemBuilder: (context, index) {
        final activity = zone.activities[index];
        return _AnimalCard(
          activity: activity,
          zoneColor: Color(zone.color),
          activityIndex: index,
          totalActivities: zone.activities.length,
          onActivityOpen: onActivityOpen,
          onDone: onDone,
        );
      },
    );
  }
}

class _AnimalCard extends StatefulWidget {
  const _AnimalCard({
    required this.activity,
    required this.zoneColor,
    required this.activityIndex,
    required this.totalActivities,
    required this.onActivityOpen,
    required this.onDone,
  });

  final ExplorerActivity activity;
  final Color zoneColor;
  final int activityIndex;
  final int totalActivities;
  final Future<void> Function() onActivityOpen;
  final VoidCallback onDone;

  @override
  State<_AnimalCard> createState() => _AnimalCardState();
}

class _AnimalCardState extends State<_AnimalCard> {
  VideoPlayerController? _thumbController;
  bool _ready = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _initThumb();
  }

  Future<void> _initThumb() async {
    final data = widget.activity.data;
    final videoPath = data['videoPath'] as String?;
    if (videoPath == null) return;
    _thumbController = AppAssets.videoController(videoPath);
    await _thumbController!.initialize();
    await _thumbController!.setLooping(true);
    await _thumbController!.setVolume(0);
    await _thumbController!.play();
    if (mounted) setState(() => _ready = true);
  }

  @override
  void dispose() {
    _thumbController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.zoneColor;
    final completed = widget.activity.isCompleted;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () async {
        await widget.onActivityOpen();
        if (!context.mounted) return;
        await Navigator.of(context).push(
          _activityRouteFor(
            widget.activity,
            color,
            widget.activityIndex,
            widget.totalActivities,
          ),
        );
        widget.onDone();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _lighten(color, 0.06),
                color.withValues(alpha: 0.88),
                _darken(color, 0.18),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: completed
                  ? const Color(0xFFFFD700).withValues(alpha: 0.75)
                  : Colors.white.withValues(alpha: 0.65),
              width: completed ? 3.5 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_ready && _thumbController != null)
                              FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: _thumbController!.value.size.width,
                                  height: _thumbController!.value.size.height,
                                  child: VideoPlayer(_thumbController!),
                                ),
                              )
                            else
                              Container(
                                color: Colors.white.withValues(alpha: 0.14),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            Center(
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.95),
                                      Colors.white.withValues(alpha: 0.85),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: color,
                                  size: 30,
                                ),
                              ),
                            ),
                            if (completed)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFF66BB6A),
                                        Color(0xFF43A047),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.green.withValues(alpha: 0.3),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.check,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.activity.title.of(context),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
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
                          Colors.white.withValues(alpha: 0.25),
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

// ── Activity card (standard) ─────────────────────────────────────────────────

class _ActivityCard extends StatefulWidget {
  const _ActivityCard({
    required this.activity,
    required this.zoneColor,
    required this.activityIndex,
    required this.totalActivities,
    required this.onActivityOpen,
    required this.onDone,
  });

  final ExplorerActivity activity;
  final Color zoneColor;
  final int activityIndex;
  final int totalActivities;
  final Future<void> Function() onActivityOpen;
  final VoidCallback onDone;

  @override
  State<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<_ActivityCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    Future.delayed(Duration(milliseconds: widget.activityIndex * 150), () {
      if (mounted) _enter.forward();
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.activity.isCompleted;
    final color = widget.zoneColor;
    final hasImage = widget.activity.iconAsset != null;
    // The full title is often a whole question/sentence — too much for a
    // small child to read at a glance, so the tile shows a short caption
    // instead (falling back to the title until one has been added).
    final label = widget.activity.tileLabel?.of(context) ??
        widget.activity.title.of(context);

    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final t = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);
        return Opacity(
          opacity: _enter.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 20 * (1.0 - t.value)),
            child: Transform.scale(
              scale: t.value.clamp(0.0, 1.0),
              child: child,
            ),
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () async {
          await widget.onActivityOpen();
          if (!context.mounted) return;
          await Navigator.of(context).push(
            _activityRouteFor(
              widget.activity,
              widget.zoneColor,
              widget.activityIndex,
              widget.totalActivities,
            ),
          );
          widget.onDone();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _lighten(color, 0.06),
                  color.withValues(alpha: 0.88),
                  _darken(color, 0.18),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: completed
                    ? const Color(0xFFFFD700).withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.65),
                width: completed ? 3.5 : 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              hasImage
                                  ? Image(
                                      image: AppAssets.image(
                                          widget.activity.iconAsset!),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _buildFallbackIcon(color, completed),
                                    )
                                  : _buildFallbackIcon(color, completed),
                              Center(
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.95),
                                        Colors.white.withValues(alpha: 0.85),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.18),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.play_arrow_rounded,
                                    color: color,
                                    size: 30,
                                  ),
                                ),
                              ),
                              if (completed)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFF66BB6A),
                                          Color(0xFF43A047),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.green
                                              .withValues(alpha: 0.3),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(Icons.check,
                                        color: Colors.white, size: 16),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          softWrap: false,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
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
                            Colors.white.withValues(alpha: 0.25),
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
      ),
    );
  }

  Widget _buildFallbackIcon(Color color, bool completed) {
    return Center(
      child: Icon(
        completed ? Icons.check_circle_rounded : _iconFor(widget.activity.type),
        color: completed ? Colors.green.shade600 : color,
        size: 40,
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
      case ExplorerActivityType.animalExploration:
        return Icons.pets_rounded;
    }
  }
}

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
