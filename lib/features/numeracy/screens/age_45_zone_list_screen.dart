import 'package:flutter/material.dart';

import 'count_mango_scene.dart';
import 'sort_by_color_scene.dart';
import 'shape_three_sides_scene.dart';
import 'pattern_continue_scene.dart';
import 'position_under_table_scene.dart';

import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../models/math_level_progress.dart';
import '../models/math_summary.dart';
import '../widgets/bright_steps_level_map.dart';
import '../widgets/journey_celebration_dialog.dart';

const String _kTrack = 'age_4_5';

const List<String> _kZoneSlugs = [
  'count-mango',
  'sort-by-color',
  'shape-three-sides',
  'pattern-continue',
  'position-under-table',
];

const List<String> _kZoneTitles = [
  'ගණන් කිරීමේ උයන',
  'වර්ග කිරීමේ පොළ',
  'හැඩ ගෙදර',
  'රටා මාවත',
  'තැන සහ දිශාව',
];

const List<String> _kZoneEmojis = ['🥭', '🎨', '🏠', '🧩', '🧭'];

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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _loading = true);
    try {
      final user = await _authService.me();
      final childId = await _authService.activeChildId(user);
      if (childId == null) {
        setState(() {
          _childId = null;
          _progress = const [];
          _loading = false;
        });
        return;
      }
      final progress =
          await _mathService.fetchProgress(childId, track: _kTrack);
      final summary = await _mathService.fetchSummary(childId);
      debugPrint(
          '[Age45] childId=$childId progress=${progress.map((p) => '${p.slug}:unlocked=${p.unlocked},completed=${p.completed}').toList()}');
      if (!mounted) return;
      setState(() {
        _childId = childId;
        _progress = progress;
        _summary = summary;
        _loading = false;
      });
    } catch (e, st) {
      debugPrint('[Age45] _loadProgress failed: $e\n$st');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<bool> _onZoneTap(int index) async {
    if (_loading) return false;
    if (index >= _kZoneSlugs.length) return false;

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _sceneBuilders[index]()),
    );

    if (completed != true) return false;

    if (_childId != null) {
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
            (prog) => prog?.slug == _kZoneSlugs[index],
            orElse: () => null,
          );
      final actId = p?.activityId ?? _kZoneSlugs[index];
      debugPrint(
          '[Age45] scene $index (${_kZoneSlugs[index]}) completed, calling completeActivity(childId=$_childId, activityId=$actId)');
      try {
        await _mathService.completeActivity(_childId!, actId);
        debugPrint('[Age45] completeActivity succeeded for $actId');
      } catch (e, st) {
        debugPrint('[Age45] completeActivity FAILED for $actId: $e\n$st');
      }
      await _loadProgress();
    }

    final allCompleted = _kZoneSlugs.every((slug) {
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
            (prog) => prog?.slug == slug,
            orElse: () => null,
          );
      return p?.completed ?? false;
    });

    if (allCompleted && mounted) {
      await _showJourneyComplete();
    }
    return true;
  }

  Future<void> _showJourneyComplete() async {
    await JourneyCelebrationDialog.showOnce(
      context,
      prefsKey: 'numeracy_age45_journey_complete_shown',
      title: 'ඔබ සියලු ක්‍රීඩා නිම කළා!',
      subtitle: 'සුපිරි! ඔබ වයස 4-5 ක්‍රීඩා මාවත සම්පූර්ණ කළා.',
      points: _summary?.points,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _progress.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF5BA3D9),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text('මදක් රැඳී සිටින්න...',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    final levels = List.generate(_kZoneSlugs.length, (i) {
      final slug = _kZoneSlugs[i];
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
            (prog) => prog?.slug == slug,
            orElse: () => null,
          );

      bool prevCompleted = false;
      if (i > 0) {
        final prevSlug = _kZoneSlugs[i - 1];
        final prevP = _progress.cast<MathLevelProgress?>().firstWhere(
              (prog) => prog?.slug == prevSlug,
              orElse: () => null,
            );
        prevCompleted = prevP?.completed ?? false;
      }

      final isUnlocked = p?.unlocked == true || i == 0 || prevCompleted;

      return BrightStepsNodeData(
        id: i + 1,
        title: p?.title.isNotEmpty == true ? p!.title : _kZoneTitles[i],
        emoji: _kZoneEmojis[i],
        color: _kZoneColors[i],
        completed: p?.completed ?? false,
        unlocked: isUnlocked,
      );
    });

    return BrightStepsLevelMap(
      title: 'වයස 4-5 ක්‍රීඩා මාවත',
      levels: levels,
      onLevelTap: _onZoneTap,
      childName: _summary?.childName,
      points: _summary?.points,
      backgroundImageAsset: 'assets/images/math-func/4-5bg.svg',
    );
  }
}
