import 'package:flutter/material.dart';

import 'flower_count_scene.dart';
import 'bird_feeding_scene.dart';
import 'biscuit_compare_scene.dart';
import 'fruit_vegetable_sort_scene.dart';
import 'big_small_sort_scene.dart';
import 'build_shape_house_scene.dart';

import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../models/activity_attempt.dart';
import '../models/math_level_progress.dart';
import '../models/math_summary.dart';
import '../widgets/bright_steps_level_map.dart';

/// Maps each playable scene to its backend `MathActivity.slug`, in the same
/// order as the seeded `order` field (0-based).
const List<String> _kLevelSlugs = [
  'flower-count',
  'bird-feeding',
  'biscuit-compare',
  'fruit-vegetable-sort',
  'big-small-sort',
  'build-shape-house',
];

const List<String> _kLevelTitles = [
  'මල් ගණන් කරමු',
  'කුරුල්ලන්ට කෑම දෙමු',
  'බිස්කට් සංසන්දනය',
  'පළතුරු සහ එළවළු වර්ග කරමු',
  'ලොකු - පොඩි වර්ග කරමු',
  'හැඩතල වලින් ගෙයක්',
];

const List<String> _kLevelEmojis = ['🌸', '🐦', '🍪', '🍎', '🐘', '🏠'];

const List<Color> _kLevelColors = [
  Color(0xFFFF6B6B),
  Color(0xFFFFAA00),
  Color(0xFF26C6DA),
  Color(0xFFAB47BC),
  Color(0xFF4CAF50),
  Color(0xFFFF7043),
];

class NumeracyLevelListScreen extends StatefulWidget {
  const NumeracyLevelListScreen({super.key});

  @override
  State<NumeracyLevelListScreen> createState() => _NumeracyLevelListScreenState();
}

class _NumeracyLevelListScreenState extends State<NumeracyLevelListScreen> {
  final AuthService _authService = AuthService();
  final MathService _mathService = MathService();

  static final List<Widget Function()> _sceneBuilders = [
    () => const FlowerCountScene(),
    () => const BirdFeedingScene(),
    () => const BiscuitCompareScene(),
    () => const FruitVegetableSortScene(),
    () => const BigSmallSortScene(),
    () => const BuildShapeHouseScene(),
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
      final progress = await _mathService.fetchProgress(childId);
      final summary = await _mathService.fetchSummary(childId);
      if (!mounted) return;
      setState(() {
        _childId = childId;
        _progress = progress;
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<bool> _onLevelTap(int index) async {
    if (_loading) return false;
    if (index >= _kLevelSlugs.length) return false;

    // Scenes wired for analytics return a [MathActivityResult]; the others
    // still return a bare `true` until they're migrated.
    final result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(builder: (_) => _sceneBuilders[index]()),
    );

    final attempt = result is MathActivityResult ? result : null;
    final completed = attempt != null || result == true;
    if (!completed) return false;

    if (_childId != null) {
      try {
        final p = _progress.cast<MathLevelProgress?>().firstWhere(
          (prog) => prog?.slug == _kLevelSlugs[index],
          orElse: () => null,
        );
        final actId = p?.activityId ?? _kLevelSlugs[index];
        await _mathService.completeActivity(
          _childId!,
          actId,
          tries: attempt?.tries ?? 1,
          fails: attempt?.fails ?? 0,
          durationSeconds: attempt?.durationSeconds ?? 0,
        );
      } catch (_) {
        // Ignore network errors — progress will reconcile on next load.
      }
      await _loadProgress();
    }

    if (index == _kLevelSlugs.length - 1 && mounted) {
      await _showJourneyComplete();
    }
    return true;
  }

  Future<void> _showJourneyComplete() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 20, offset: Offset(0, 10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              const Text(
                'ඔබ සියලු ක්‍රීඩා නිම කළා!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF6A1B9A)),
              ),
              const SizedBox(height: 8),
              Text(
                'සමුච්චිත ලකුණු: ${_summary?.points ?? 0} ⭐',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFE65100)),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8E24AA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).pop();
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('ඊළඟට', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded),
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
              Text('මදක් රැඳී සිටින්න...', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    final levels = List.generate(_kLevelSlugs.length, (i) {
      final slug = _kLevelSlugs[i];
      final p = _progress.cast<MathLevelProgress?>().firstWhere(
        (prog) => prog?.slug == slug,
        orElse: () => null,
      );

      bool prevCompleted = false;
      if (i > 0) {
        final prevSlug = _kLevelSlugs[i - 1];
        final prevP = _progress.cast<MathLevelProgress?>().firstWhere(
          (prog) => prog?.slug == prevSlug,
          orElse: () => null,
        );
        prevCompleted = prevP?.completed ?? false;
      }

      final isUnlocked = p?.unlocked == true || i == 0 || prevCompleted;

      return BrightStepsNodeData(
        id: i + 1,
        title: p?.title.isNotEmpty == true ? p!.title : _kLevelTitles[i],
        emoji: _kLevelEmojis[i],
        color: _kLevelColors[i],
        completed: p?.completed ?? false,
        unlocked: isUnlocked,
      );
    });

    return BrightStepsLevelMap(
      title: 'අංක සෙල්ලම් පිටිය',
      levels: levels,
      onLevelTap: _onLevelTap,
      childName: _summary?.childName,
      points: _summary?.points,
    );
  }
}
