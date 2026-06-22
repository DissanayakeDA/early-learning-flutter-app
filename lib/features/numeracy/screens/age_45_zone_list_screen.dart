import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import 'count_mango_scene.dart';
import 'sort_by_color_scene.dart';
import 'shape_three_sides_scene.dart';
import 'pattern_continue_scene.dart';
import 'position_under_table_scene.dart';

import '../../../core/content/content_flag_service.dart';
import '../../../core/content/content_keys.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../models/math_level_progress.dart';
import '../models/math_summary.dart';
import '../widgets/bright_steps_level_map.dart';
import '../widgets/math_loading_transition.dart';

const String _kTrack = 'age_4_5';

const List<String> _kZoneSlugs = [
  'count-mango',
  'sort-by-color',
  'shape-three-sides',
  'pattern-continue',
  'position-under-table',
];

const List<LocalizedText> _kZoneTitles = [
  LocalizedText('ගණන් කිරීමේ උයන', ta: 'எண்ணும் தோட்டம்', en: 'Counting Garden'),
  LocalizedText('වර්ග කිරීමේ පොළ', ta: 'வகைப்படுத்தும் சந்தை', en: 'Sorting Market'),
  LocalizedText('හැඩ ගෙදර', ta: 'வடிவ வீடு', en: 'Shape House'),
  LocalizedText('රටා මාවත', ta: 'வடிவமைப்பு பாதை', en: 'Pattern Path'),
  LocalizedText('තැන සහ දිශාව', ta: 'இடம் மற்றும் திசை', en: 'Place and Direction'),
];

const List<String> _kZoneEmojis = ['🥭', '🎨', '🏠', '🧩', '🧭'];

const List<String> _kZoneImages = [
  'assets/images/icons/activity/mango-count.png',
  'assets/images/icons/activity/color-sort.png',
  'assets/images/icons/activity/shapes.png',
  'assets/images/icons/activity/pattern.png',
  'assets/images/icons/activity/cat-under.png',
];

const List<Color> _kZoneColors = [
  Color(0xFF7551C7),
  Color(0xFF26A69A),
  Color(0xFFFF8A65),
  Color(0xFFEC5990),
  Color(0xFF42A5F5),
];

class Age45ZoneListScreen extends StatefulWidget {
  const Age45ZoneListScreen({super.key});

  @override
  State<Age45ZoneListScreen> createState() => _Age45ZoneListScreenState();
}

class _Age45ZoneListScreenState extends State<Age45ZoneListScreen> {
  final AuthService _authService = AuthService();
  final MathService _mathService = MathService();

  static final List<Widget Function()> _sceneBuilders = [
    () => const CountMangoScene(),
    () => const SortByColorScene(),
    () => const ShapeThreeSidesScene(),
    () => const PatternContinueScene(),
    () => const PositionUnderTableScene(),
  ];

  String? _childId;
  List<MathLevelProgress> _progress = const [];
  MathSummary? _summary;

  /// Indices into the const zone lists the super admin has left enabled. The
  /// whole screen renders through this filter so a disabled zone disappears and
  /// the next visible one unlocks in its place.
  late final List<int> _shown = [
    for (var i = 0; i < _kZoneSlugs.length; i++)
      if (ContentFlagService.isEnabled(ContentKeys.numeracy45(_kZoneSlugs[i])))
        i,
  ];

  List<String> get _slugs => [for (final i in _shown) _kZoneSlugs[i]];
  List<String> get _titles => [for (final i in _shown) _kZoneTitles[i].current];
  List<String> get _emojis => [for (final i in _shown) _kZoneEmojis[i]];
  List<Color> get _colors => [for (final i in _shown) _kZoneColors[i]];
  List<String> get _images => [for (final i in _shown) _kZoneImages[i]];
  Widget Function() _builderAt(int i) => _sceneBuilders[_shown[i]];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final user = await _authService.me();
      final childId = await _authService.activeChildId(user);
      if (childId == null) {
        if (!mounted) return;
        setState(() {
          _childId = null;
          _progress = const [];
        });
        return;
      }
      final results = await Future.wait([
        _mathService.fetchProgress(childId, track: _kTrack),
        _mathService.fetchSummary(childId),
      ]);
      if (!mounted) return;
      setState(() {
        _childId = childId;
        _progress = results[0] as List<MathLevelProgress>;
        _summary = results[1] as MathSummary;
      });
    } catch (e, st) {
      debugPrint('[Age45] _loadProgress failed: $e\n$st');
    }
  }

  Future<bool> _onZoneTap(int index) async {
    if (index >= _slugs.length) return false;

    // Time the child spends in the pushed game → reported to the parent
    // progress dashboard when the zone is completed.
    final openedAt = DateTime.now();
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MathLoadingTransition(child: _builderAt(index)()),
      ),
    );

    if (completed != true) return false;
    final durationSeconds = DateTime.now().difference(openedAt).inSeconds;

    // Optimistically mark this zone (and unlock the next) immediately so
    // the level map updates without waiting on the network.
    final slug = _slugs[index];
    setState(() {
      _progress = _progress.map((p) {
        if (p.slug == slug) {
          return MathLevelProgress(
            activityId: p.activityId,
            slug: p.slug,
            title: p.title,
            order: p.order,
            completed: true,
            unlocked: true,
            stars: p.stars,
          );
        }
        if (index + 1 < _slugs.length && p.slug == _slugs[index + 1]) {
          return MathLevelProgress(
            activityId: p.activityId,
            slug: p.slug,
            title: p.title,
            order: p.order,
            completed: p.completed,
            unlocked: true,
            stars: p.stars,
          );
        }
        return p;
      }).toList();
    });

    if (_childId != null) {
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
            (prog) => prog?.slug == slug,
            orElse: () => null,
          );
      final actId = p?.activityId ?? slug;
      unawaited(_mathService
          .completeActivity(_childId!, actId, durationSeconds: durationSeconds)
          .then((_) {
        if (mounted) _loadProgress();
      }).catchError((e, st) {
        debugPrint('[Age45] completeActivity FAILED for $actId: $e\n$st');
      }));
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final slugs = _slugs;
    final titles = _titles;
    final emojis = _emojis;
    final colors = _colors;
    final images = _images;
    final levels = List.generate(slugs.length, (i) {
      final slug = slugs[i];
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
            (prog) => prog?.slug == slug,
            orElse: () => null,
          );

      bool prevCompleted = false;
      if (i > 0) {
        final prevSlug = slugs[i - 1];
        final prevP = _progress.cast<MathLevelProgress?>().firstWhere(
              (prog) => prog?.slug == prevSlug,
              orElse: () => null,
            );
        prevCompleted = prevP?.completed ?? false;
      }

      final isUnlocked = p?.unlocked == true || i == 0 || prevCompleted;

      return BrightStepsNodeData(
        id: i + 1,
        title: titles[i],
        emoji: emojis[i],
        imageAsset: images[i],
        color: colors[i],
        completed: p?.completed ?? false,
        unlocked: isUnlocked,
      );
    });

    return BrightStepsLevelMap(
      title: const LocalizedText('දෙවන වටය', ta: 'நிலை 2', en: 'Level 2').current,
      levels: levels,
      onLevelTap: _onZoneTap,
      childName: _summary?.childName,
      points: _summary?.points,
      backgroundImageAsset: 'assets/images/math-func/4-5bg.svg',
    );
  }
}
