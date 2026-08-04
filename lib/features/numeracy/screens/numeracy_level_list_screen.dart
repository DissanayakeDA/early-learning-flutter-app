import 'dart:async';

import 'package:flutter/material.dart';

import 'flower_count_scene.dart';
import 'bird_feeding_scene.dart';
import 'biscuit_compare_scene.dart';
import 'fruit_vegetable_sort_scene.dart';
import 'big_small_sort_scene.dart';
import 'build_shape_house_scene.dart';
import '../../activity_bank/screens/flower_count_six_scene.dart';

import '../../../core/content/content_flag_service.dart';
import '../../../core/content/content_keys.dart';
import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/math_service.dart';
import '../models/math_level_progress.dart';
import '../models/math_summary.dart';
import '../widgets/bright_steps_level_map.dart';
import '../widgets/math_loading_transition.dart';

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

const List<LocalizedText> _kLevelTitles = [
  LocalizedText('මල් ගණන් කරමු', ta: 'பூக்களை எண்ணுவோம்', en: "Let's count flowers"),
  LocalizedText('කුරුල්ලන්ට කෑම දෙමු', ta: 'பறவைகளுக்கு உணவு கொடுப்போம்', en: "Let's feed the birds"),
  LocalizedText('බිස්කට් සංසන්දනය', ta: 'பிஸ்கட் ஒப்பீடு', en: 'Biscuit comparison'),
  LocalizedText('පළතුරු සහ එළවළු වර්ග කරමු', ta: 'பழங்கள் மற்றும் காய்கறிகளை வகைப்படுத்துவோம்', en: "Let's sort fruits and vegetables"),
  LocalizedText('ලොකු - පොඩි වර්ග කරමු', ta: 'பெரியது - சிறியது வகைப்படுத்துவோம்', en: "Let's sort big and small"),
  LocalizedText('හැඩතල වලින් පූසෙක්', ta: 'வடிவங்களால் பூனை', en: 'Cat from shapes'),
];

const List<String> _kLevelEmojis = ['🌸', '🐦', '🍪', '🍎', '🐘', '🐱'];

const List<String> _kLevelImages = [
  'assets/images/icons/activity/flower-count.png',
  'assets/images/icons/activity/bird.png',
  'assets/images/icons/activity/biscuits.png',
  'assets/images/icons/activity/fruit-veg.png',
  'assets/images/icons/activity/big-small.png',
  'assets/images/icons/activity/cat.png',
];

const List<Color> _kLevelColors = [
  Color(0xFFFF6B6B),
  Color(0xFFFFAA00),
  Color(0xFF26C6DA),
  Color(0xFFAB47BC),
  Color(0xFF4CAF50),
  Color(0xFFFF7043),
];

/// Builds a playable scene, wired with the two callbacks the level list needs:
/// one per wrong answer, one per replay (a replay starts a fresh attempt).
typedef _SceneBuilder = Widget Function(
    VoidCallback? onWrongAttempt, VoidCallback? onReplay);

class NumeracyLevelListScreen extends StatefulWidget {
  const NumeracyLevelListScreen({super.key});

  @override
  State<NumeracyLevelListScreen> createState() =>
      _NumeracyLevelListScreenState();
}

class _NumeracyLevelListScreenState extends State<NumeracyLevelListScreen> {
  final AuthService _authService = AuthService();
  final MathService _mathService = MathService();

  static final List<_SceneBuilder> _sceneBuilders = [
    (onWrong, onReplay) =>
        FlowerCountSixScene(onWrongAttempt: onWrong, onReplay: onReplay),
    (onWrong, _) => BirdFeedingScene(onWrongAttempt: onWrong),
    (onWrong, _) => BiscuitCompareScene(onWrongAttempt: onWrong),
    (onWrong, _) => FruitVegetableSortScene(onWrongAttempt: onWrong),
    (onWrong, _) => BigSmallSortScene(onWrongAttempt: onWrong),
    (onWrong, _) => BuildShapeHouseScene(onWrongAttempt: onWrong),
  ];

  /// Activity-bank alternates, keyed by the backend slug they can stand in
  /// for. Served once the backend says the child has struggled repeatedly, so
  /// they step down to an easier version instead of the one they got stuck on
  /// (6 flowers → 3 flowers).
  static final Map<String, _SceneBuilder> _kBankAlternates = {
    'flower-count': (onWrong, onReplay) =>
        FlowerCountScene(onWrongAttempt: onWrong, onReplay: onReplay),
  };

  String? _childId;
  List<MathLevelProgress> _progress = const [];
  MathSummary? _summary;

  /// Indices into the const level lists that the super admin has left enabled.
  /// Everything the screen renders is driven through this filter so a disabled
  /// level simply disappears (and the next visible one unlocks in its place).
  late final List<int> _shown = [
    for (var i = 0; i < _kLevelSlugs.length; i++)
      if (ContentFlagService.isEnabled(ContentKeys.numeracy34(_kLevelSlugs[i])))
        i,
  ];

  List<String> get _slugs => [for (final i in _shown) _kLevelSlugs[i]];
  List<String> get _titles => [for (final i in _shown) _kLevelTitles[i].current];
  List<String> get _emojis => [for (final i in _shown) _kLevelEmojis[i]];
  List<Color> get _colors => [for (final i in _shown) _kLevelColors[i]];
  List<String> get _images => [for (final i in _shown) _kLevelImages[i]];

  MathLevelProgress? _progressForSlug(String slug) => _progress
      .cast<MathLevelProgress?>()
      .firstWhere((p) => p?.slug == slug, orElse: () => null);

  /// Backend id for a level, falling back to the slug when progress hasn't
  /// loaded (the API accepts either).
  String _activityIdFor(int index) {
    final slug = _slugs[index];
    return _progressForSlug(slug)?.activityId ?? slug;
  }

  /// Picks the activity-bank alternate when the backend says the child has
  /// struggled through enough attempts, otherwise the normal scene.
  Widget _builderAt(
    int i, {
    required bool useAlternate,
    VoidCallback? onWrongAttempt,
    VoidCallback? onReplay,
  }) {
    final slug = _slugs[i];
    final builder = (useAlternate ? _kBankAlternates[slug] : null) ??
        _sceneBuilders[_shown[i]];
    return builder(onWrongAttempt, onReplay);
  }

  /// Builds the callback a scene calls on every wrong answer/drop, reporting
  /// it to the backend so it can count wrong answers within this attempt and
  /// alert the parent when the child is struggling.
  VoidCallback? _onWrongAttemptFor(int index) {
    final childId = _childId;
    if (childId == null) return null;
    final activityId = _activityIdFor(index);
    return () => unawaited(
        _mathService.recordWrongAttempt(childId, activityId).catchError((_) {}));
  }

  /// Builds the callback a scene calls when the child replays it from the
  /// completion popup — that counts as a fresh attempt.
  VoidCallback? _onReplayFor(int index) {
    final childId = _childId;
    if (childId == null) return null;
    final activityId = _activityIdFor(index);
    return () => unawaited(_startAttempt(childId, activityId));
  }

  /// Registers a play of the activity and returns whether to serve the
  /// activity-bank alternate. Best-effort — on failure the caller keeps the
  /// last state it loaded from `GET /math/progress`.
  Future<bool?> _startAttempt(String childId, String activityId) async {
    try {
      final attempt = await _mathService.startAttempt(childId, activityId);
      return attempt.useAlternate;
    } catch (_) {
      return null;
    }
  }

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
        _mathService.fetchProgress(childId),
        _mathService.fetchSummary(childId),
      ]);
      if (!mounted) return;
      setState(() {
        _childId = childId;
        _progress = results[0] as List<MathLevelProgress>;
        _summary = results[1] as MathSummary;
      });
    } catch (_) {
      // Ignore — level map renders with defaults/optimistic state.
    }
  }

  Future<bool> _onLevelTap(int index) async {
    if (index >= _slugs.length) return false;

    // Register the play as an attempt first — the answer decides whether the
    // child has struggled enough to be given the activity-bank alternate.
    final slugForAttempt = _slugs[index];
    var useAlternate = _progressForSlug(slugForAttempt)?.useAlternate ?? false;
    if (_childId != null) {
      final fromServer =
          await _startAttempt(_childId!, _activityIdFor(index));
      if (fromServer != null) useAlternate = fromServer;
      if (!mounted) return false;
    }

    // Time the child spends in the pushed game → reported to the parent
    // progress dashboard when the level is completed.
    final openedAt = DateTime.now();
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MathLoadingTransition(
          child: _builderAt(
            index,
            useAlternate: useAlternate,
            onWrongAttempt: _onWrongAttemptFor(index),
            onReplay: _onReplayFor(index),
          ),
        ),
      ),
    );

    if (completed != true) return false;
    final durationSeconds = DateTime.now().difference(openedAt).inSeconds;

    // Optimistically mark this level (and unlock the next) immediately so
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
      // Fire-and-forget — the optimistic update above already reflects the
      // new state; reconcile with the backend in the background.
      unawaited(_mathService
          .completeActivity(_childId!, actId, durationSeconds: durationSeconds)
          .then((_) {
        if (mounted) _loadProgress();
      }).catchError((_) {
        // Ignore network errors — progress will reconcile on next load.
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
      title: const LocalizedText('පළමු වටය', ta: 'நிலை 1', en: 'Level 1').current,
      levels: levels,
      onLevelTap: _onLevelTap,
      childName: _summary?.childName,
      points: _summary?.points,
      backgroundImageAsset: 'assets/images/math-func/3-4bg.svg',
    );
  }
}