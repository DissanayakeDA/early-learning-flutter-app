import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../core/audio/sfx_player.dart';
import '../core/constants/asset_paths.dart';
import '../core/theme/app_colors.dart';
import '../data/repositories/progress_repository.dart';
import '../domain/entities/enums.dart';
import '../presentation/widgets/blinking_button.dart';
import '../presentation/widgets/celebration_overlay.dart';
import 'expansion_activity.dart';
import 'expansion_unlock_service.dart';
import 'expansion_visual_variant.dart';
import 'expansion_voice_guide.dart';

class ExpansionActivityScreen extends StatefulWidget {
  const ExpansionActivityScreen({
    super.key,
    required this.activity,
    this.next,
  });

  final ExpansionActivity activity;
  final ExpansionActivity? next;

  @override
  State<ExpansionActivityScreen> createState() => _ExpansionActivityScreenState();
}

class _ExpansionActivityScreenState extends State<ExpansionActivityScreen> {
  bool _finishing = false;

  AppLanguage get language =>
      ProgressRepository.instance.selectedLanguage ?? AppLanguage.sinhala;

  ExpansionVisualVariant get variant => ExpansionVisualVariant.forCycle(
        ExpansionUnlockService.instance.visualCycle,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showHowToGuide();
    });
  }

  Future<void> _showHowToGuide() async {
    if (!mounted) return;

    final prompt = widget.activity.prompt(language);
    ExpansionVoiceGuide.instance.speak(prompt, language);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      builder: (dialogContext) => _ExpansionHowToDialog(
        activity: widget.activity,
        language: language,
        variant: variant,
        onSpeak: () => ExpansionVoiceGuide.instance.speak(prompt, language),
        onStart: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  @override
  void dispose() {
    ExpansionVoiceGuide.instance.stop();
    super.dispose();
  }

  Future<void> _finish({int stars = 3}) async {
    if (_finishing) return;
    _finishing = true;

    await ProgressRepository.instance.recordCompletion(
      activityId: widget.activity.id,
      titleSi: widget.activity.title(language),
      skill: widget.activity.skill,
      stars: stars,
    );
    await SfxPlayer.playOnce('audio/success-sound-effect.mp3');
    if (!mounted) return;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      pageBuilder: (dialogContext, _, __) => CelebrationOverlay(
        stars: stars,
        hasNext: widget.next != null,
        onHome: () {
          Navigator.of(dialogContext).pop();
          Navigator.of(context).pop();
        },
        onNext: () {
          Navigator.of(dialogContext).pop();
          final next = widget.next;
          if (next == null) {
            Navigator.of(context).pop();
            return;
          }
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ExpansionActivityScreen(activity: next),
            ),
          );
        },
      ),
    );

    if (mounted) _finishing = false;
  }

  @override
  Widget build(BuildContext context) {
    final currentVariant = variant;
    return _ExpansionScaffold(
      activity: widget.activity,
      language: language,
      variant: currentVariant,
      onRepeatPrompt: () => ExpansionVoiceGuide.instance.speak(
        widget.activity.prompt(language),
        language,
      ),
      child: switch (widget.activity.kind) {
        ExpansionActivityKind.feedFish => _FeedFishBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.pickSeeds => _PickSeedsBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.pinchGrow => _PinchGrowBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.tapRhythm => _RhythmBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.digitalDough => _DoughBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.threadBeads => _ThreadBeadsBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.pourToLine => _PourToLineBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.spoonTransfer => _SpoonTransferBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.cutPath => _CutPathBody(
            variant: currentVariant,
            language: language,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.gluePaste => _GluePasteBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.memoryCopy => _MemoryCopyBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.shadowMatch => _ShadowMatchBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.cleanPath => _CleanPathBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.openCloseContainers => _OpenCloseContainersBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.drawAndTell => _DrawAndTellBody(
            variant: currentVariant,
            language: language,
            onComplete: () => _finish(),
          ),
      },
    );
  }
}

class _ExpansionHowToDialog extends StatelessWidget {
  const _ExpansionHowToDialog({
    required this.activity,
    required this.language,
    required this.variant,
    required this.onSpeak,
    required this.onStart,
  });

  final ExpansionActivity activity;
  final AppLanguage language;
  final ExpansionVisualVariant variant;
  final VoidCallback onSpeak;
  final VoidCallback onStart;

  String get startLabel => switch (language) {
        AppLanguage.sinhala => 'පටන් ගමු',
        AppLanguage.tamil => 'தொடங்கலாம்',
        AppLanguage.english => 'Let’s Start',
      };

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.grape, width: 4),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(Assets.pandaWave, height: 76),
                const SizedBox(width: 12),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: variant.colors.first.withOpacity(0.45),
                    shape: BoxShape.circle,
                    border: Border.all(color: variant.accent, width: 3),
                  ),
                  child: Icon(activity.icon, color: variant.accent, size: 42),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              activity.title(language),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              activity.prompt(language),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                BlinkingButton(
                  child: Material(
                    color: AppColors.sky,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onSpeak,
                      child: const SizedBox(
                        width: 54,
                        height: 54,
                        child: Icon(
                          Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 29,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BlinkingButton(
                    child: ElevatedButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: Text(
                        startLabel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.berry,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                    ),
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

class _ExpansionScaffold extends StatelessWidget {
  const _ExpansionScaffold({
    required this.activity,
    required this.language,
    required this.variant,
    required this.onRepeatPrompt,
    required this.child,
  });

  final ExpansionActivity activity;
  final AppLanguage language;
  final ExpansionVisualVariant variant;
  final VoidCallback onRepeatPrompt;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(Assets.uiBackground, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: variant.reverse
                      ? Alignment.bottomRight
                      : Alignment.topLeft,
                  end: variant.reverse
                      ? Alignment.topLeft
                      : Alignment.bottomRight,
                  colors: [
                    variant.colors.first.withOpacity(0.40),
                    variant.colors.last.withOpacity(0.22),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(70, 8, 70, 4),
                  child: Container(
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.grape, AppColors.berry],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      activity.title(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            left: 10,
            child: _RoundButton(
              icon: Icons.arrow_back_rounded,
              color: AppColors.berry,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            right: 10,
            child: _RoundButton(
              icon: Icons.volume_up_rounded,
              color: AppColors.sky,
              onTap: onRepeatPrompt,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

class _ActivityPanel extends StatelessWidget {
  const _ActivityPanel({
    required this.variant,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final ExpansionVisualVariant variant;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 760),
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.94),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: variant.accent, width: 4),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({
    required this.count,
    required this.completed,
    required this.color,
  });

  final int count;
  final int completed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < completed ? color : color.withOpacity(0.15),
            border: Border.all(color: color, width: 2),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feed the Fish
// ---------------------------------------------------------------------------

class _FeedFishBody extends StatefulWidget {
  const _FeedFishBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_FeedFishBody> createState() => _FeedFishBodyState();
}

class _FeedFishBodyState extends State<_FeedFishBody> {
  final Set<int> _usedFoods = <int>{};

  final List<int> _fishFeeds = [0, 0, 0];

  bool _done = false;

  static const int _maxFeedsPerFish = 3;
  static const int _totalFoods = 9;

  static const List<String> _foods = [
    '🪱',
    '🦐',
    '🪱',
    '🦐',
    '🪱',
    '🦐',
    '🪱',
    '🦐',
    '🪱',
  ];

  static const List<String> _fish = [
    '🐠',
    '🐟',
    '🐡',
  ];

  int get _totalFed =>
      _fishFeeds.fold<int>(0, (sum, value) => sum + value);

  Future<void> _feedFish(int fishIndex, int foodIndex) async {
    if (_done) return;

    if (_usedFoods.contains(foodIndex)) return;

    if (_fishFeeds[fishIndex] >= _maxFeedsPerFish) return;

    setState(() {
      _usedFoods.add(foodIndex);
      _fishFeeds[fishIndex]++;
    });

    SfxPlayer.playOnce(
      'audio/pop.wav',
      volume: 0.55,
    );

    if (_fishFeeds.every((count) => count == _maxFeedsPerFish)) {
      _done = true;

      await Future<void>.delayed(
        const Duration(milliseconds: 500),
      );

      await widget.onComplete();
    }
  }

  Widget _buildFood(int index) {
    if (_usedFoods.contains(index)) {
      return const SizedBox(
        width: 54,
        height: 54,
      );
    }

    final foodColor =
        widget.variant.colors[index % widget.variant.colors.length];

    return Draggable<int>(
      data: index,

      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: foodColor.withOpacity(0.95),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.variant.accent,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 7,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            _foods[index],
            style: const TextStyle(
              fontSize: 36,
            ),
          ),
        ),
      ),

      childWhenDragging: const SizedBox(
        width: 54,
        height: 54,
      ),

      child: Container(
        width: 54,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: foodColor.withOpacity(0.75),
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.variant.accent,
            width: 2.5,
          ),
        ),
        child: Text(
          _foods[index],
          style: const TextStyle(
            fontSize: 30,
          ),
        ),
      ),
    );
  }

  Widget _buildFish(int fishIndex) {
    final feedCount = _fishFeeds[fishIndex];

    final bool full = feedCount >= _maxFeedsPerFish;

    // Fish becomes bigger after every feeding.
    final double fishSize = 62 + (feedCount * 16);

    return Expanded(
      child: DragTarget<int>(
        onWillAccept: (foodIndex) {
          return foodIndex != null &&
              !_usedFoods.contains(foodIndex) &&
              !full &&
              !_done;
        },

        onAccept: (foodIndex) {
          _feedFish(
            fishIndex,
            foodIndex,
          );
        },

        builder: (
          context,
          candidateData,
          rejectedData,
        ) {
          final bool active = candidateData.isNotEmpty;

          return AnimatedContainer(
            duration: const Duration(
              milliseconds: 220,
            ),
            margin: const EdgeInsets.symmetric(
              horizontal: 5,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: active
                  ? widget.variant.accent.withOpacity(0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedScale(
                      duration: const Duration(
                        milliseconds: 350,
                      ),
                      curve: Curves.easeOutBack,
                      scale: active ? 1.10 : 1.0,
                      child: AnimatedContainer(
                        duration: const Duration(
                          milliseconds: 350,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _fish[fishIndex],
                          style: TextStyle(
                            fontSize: fishSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: List.generate(
                    _maxFeedsPerFish,
                    (index) {
                      final bool completed =
                          index < feedCount;

                      return AnimatedContainer(
                        duration: const Duration(
                          milliseconds: 250,
                        ),
                        margin:
                            const EdgeInsets.symmetric(
                          horizontal: 3,
                        ),
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: completed
                              ? widget.variant.accent
                              : Colors.white,
                          border: Border.all(
                            color: widget.variant.accent,
                            width: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _totalFoods,
            completed: _totalFed,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 12),

          // -------------------------------------------------
          // FOOD CONTAINER - TOP
          // -------------------------------------------------

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: widget.variant.colors.first
                  .withOpacity(0.20),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: widget.variant.accent,
                width: 3,
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                _totalFoods,
                (index) => _buildFood(index),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // -------------------------------------------------
          // THREE FISH - BOTTOM
          // -------------------------------------------------

          Expanded(
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                _buildFish(0),
                _buildFish(1),
                _buildFish(2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pick the Seeds
// ---------------------------------------------------------------------------

class _PickSeedsBody extends StatefulWidget {
  const _PickSeedsBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_PickSeedsBody> createState() => _PickSeedsBodyState();
}

class _PickSeedsBodyState extends State<_PickSeedsBody> {
  final Set<int> _picked = <int>{};
  bool _done = false;

  late final int _total;
  late final int _layoutShift;

  static const _items = ['🌰', '🫘', '🌻', '🍓', '⭐', '🍎'];

  static const List<Offset> _seedPositions = [
    Offset(0.05, 0.06),
    Offset(0.39, 0.02),
    Offset(0.73, 0.08),
    Offset(0.18, 0.25),
    Offset(0.57, 0.22),
    Offset(0.82, 0.35),
    Offset(0.03, 0.48),
    Offset(0.38, 0.45),
    Offset(0.68, 0.53),
    Offset(0.16, 0.68),
    Offset(0.50, 0.70),
    Offset(0.80, 0.76),
  ];

  @override
  void initState() {
    super.initState();

    final sessionSeed = DateTime.now().millisecondsSinceEpoch;

    // Change the number of seeds each time the activity is opened.
    // Possible counts: 6, 7, 8, 9, or 10.
    _total = 10 + (sessionSeed % 6);

    // Start from a different position pattern each time.
    _layoutShift =
        (sessionSeed ~/ 1000) % _seedPositions.length;
  }

  Future<void> _collectSeed(int index) async {
    if (_picked.contains(index) || _done) return;

    setState(() => _picked.add(index));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);

    if (_picked.length == _total) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await widget.onComplete();
    }
  }

  Widget _buildSeed({
    required int index,
    required String item,
  }) {
    if (_picked.contains(index)) {
      return const SizedBox(width: 64, height: 64);
    }

    final seedColor =
        widget.variant.colors[index % widget.variant.colors.length];

    return Draggable<int>(
      data: index,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: seedColor.withOpacity(0.95),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.variant.accent,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Text(item, style: const TextStyle(fontSize: 34)),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.15,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: seedColor.withOpacity(0.35),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.variant.accent.withOpacity(0.35),
              width: 2,
            ),
          ),
        ),
      ),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: seedColor.withOpacity(0.78),
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.variant.accent,
            width: 3,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Text(item, style: const TextStyle(fontSize: 34)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final item = _items[cycle % _items.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _total,
            completed: _picked.length,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const seedSize = 64.0;
                final availableWidth = math.max(
                  0.0,
                  constraints.maxWidth - seedSize,
                );
                final availableHeight = math.max(
                  0.0,
                  constraints.maxHeight - seedSize,
                );

                return Stack(
                  children: List.generate(_total, (index) {
                    final positionIndex =
                        (index + _layoutShift) % _seedPositions.length;
                    final position = _seedPositions[positionIndex];

                    return Positioned(
                      left: position.dx * availableWidth,
                      top: position.dy * availableHeight,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 220),
                        scale: _picked.contains(index) ? 0 : 1,
                        child: _buildSeed(
                          index: index,
                          item: item,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          DragTarget<int>(
            onWillAccept: (data) =>
                data != null && !_picked.contains(data) && !_done,
            onAccept: _collectSeed,
            builder: (context, candidateData, rejectedData) {
              final active = candidateData.isNotEmpty;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? widget.variant.accent.withOpacity(0.20)
                      : widget.variant.colors.first.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: widget.variant.accent,
                    width: active ? 5 : 3,
                  ),
                ),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: active ? 1.18 : 1.0,
                  child: const Text(
                    '🧺',
                    style: TextStyle(fontSize: 72),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pinch and Grow
// ---------------------------------------------------------------------------

class _PinchGrowBody extends StatefulWidget {
  const _PinchGrowBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_PinchGrowBody> createState() => _PinchGrowBodyState();
}

class _PinchGrowBodyState extends State<_PinchGrowBody> {
  static const int _maxWaterings = 4;

  int _waterCount = 0;
  bool _done = false;
  bool _watering = false;

  static const List<String> _plantStages = [
    'assets/images/plant_1.png',
    'assets/images/plant_2.png',
    'assets/images/plant_3.png',
    'assets/images/plant_4.png',
    'assets/images/plant_5.png',
    'assets/images/plant_6.png',
  ];

  Future<void> _waterPlant() async {
    if (_done || _waterCount >= _maxWaterings || _watering) return;

    setState(() {
      _watering = true;
    });

    SfxPlayer.playOnce(
      'audio/pop.wav',
      volume: 0.45,
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    if (!mounted) return;

    setState(() {
      _waterCount++;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 450),
    );

    if (!mounted) return;

    setState(() {
      _watering = false;
    });

    if (_waterCount >= _maxWaterings) {
      _done = true;

      SfxPlayer.playOnce(
        'audio/success-sound-effect.mp3',
        volume: 0.65,
      );

      await Future<void>.delayed(
        const Duration(milliseconds: 650),
      );

      if (mounted) {
        await widget.onComplete();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _maxWaterings,
            completed: _waterCount,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 12),

          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.variant.colors.first.withOpacity(0.35),
                    widget.variant.colors.last.withOpacity(0.78),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // -------------------------------------------------
                  // WATER DROP
                  // -------------------------------------------------
                  Positioned(
                    top: 24,
                    child: Draggable<int>(
                      data: 1,
                      maxSimultaneousDrags: _done || _watering ? 0 : 1,
                      feedback: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: 82,
                          height: 82,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF81D4FA)
                                .withOpacity(0.25),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF039BE5),
                              width: 4,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: Color(0xFF039BE5),
                            size: 56,
                          ),
                        ),
                      ),
                      childWhenDragging: Container(
                        width: 76,
                        height: 76,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF81D4FA).withOpacity(0.10),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                const Color(0xFF039BE5).withOpacity(0.30),
                            width: 3,
                          ),
                        ),
                      ),
                      child: Container(
                        width: 76,
                        height: 76,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF81D4FA).withOpacity(0.20),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF039BE5),
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: Color(0xFF039BE5),
                          size: 52,
                        ),
                      ),
                    ),
                  ),

                  const Positioned(
                    top: 106,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF039BE5),
                      size: 42,
                    ),
                  ),

                  // -------------------------------------------------
                  // PLANT
                  // -------------------------------------------------
                  Positioned(
                    left: 15,
                    right: 15,
                    top: 145,
                    bottom: 15,
                    child: DragTarget<int>(
                      onWillAcceptWithDetails: (_) {
                        return !_done &&
                            !_watering &&
                            _waterCount < _maxWaterings;
                      },
                      onAcceptWithDetails: (_) {
                        _waterPlant();
                      },
                      builder: (
                        context,
                        candidates,
                        rejected,
                      ) {
                        final bool active = candidates.isNotEmpty;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFF81D4FA)
                                    .withOpacity(0.13)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(28),
                            border: active
                                ? Border.all(
                                    color: const Color(0xFF039BE5),
                                    width: 4,
                                  )
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // -------------------------------------
                              // WATER DROPS ANIMATION
                              // -------------------------------------
                              if (_watering)
                                Positioned(
                                  top: 20,
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.water_drop_rounded,
                                        color: Color(0xFF039BE5),
                                        size: 30,
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: const [
                                          Icon(
                                            Icons.water_drop_rounded,
                                            color: Color(0xFF29B6F6),
                                            size: 21,
                                          ),
                                          SizedBox(width: 18),
                                          Icon(
                                            Icons.water_drop_rounded,
                                            color: Color(0xFF29B6F6),
                                            size: 25,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                              // -------------------------------------
                              // GROWING PLANT IMAGES
                              // -------------------------------------
                              Positioned(
                                left: 10,
                                right: 10,
                                top: 45,
                                bottom: 5,
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 650),
                                    switchInCurve: Curves.easeOutBack,
                                    switchOutCurve: Curves.easeIn,
                                    transitionBuilder:
                                        (Widget child,
                                            Animation<double> animation) {
                                      return ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.72,
                                          end: 1.0,
                                        ).animate(
                                          CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutBack,
                                          ),
                                        ),
                                        child: FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Image.asset(
                                      _plantStages[_waterCount],
                                      key: ValueKey<int>(_waterCount),
                                      fit: BoxFit.contain,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tap the Rhythm
// ---------------------------------------------------------------------------

class _RhythmBody extends StatefulWidget {
  const _RhythmBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_RhythmBody> createState() => _RhythmBodyState();
}

class _RhythmBodyState extends State<_RhythmBody> {
  static const int _beats = 7;
  int _count = 0;
  bool _pressed = false;
  bool _done = false;

  static const _instruments = ['🥁', '🪘', '🔔', '👏', '🎵', '🎶'];

  Future<void> _tap() async {
    if (_done) return;
    setState(() {
      _pressed = true;
      _count += 1;
    });
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.35);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (mounted) setState(() => _pressed = false);
    if (_count >= _beats) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final instrument = _instruments[cycle % _instruments.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _beats,
            completed: _count,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _tap,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_count),
                  tween: Tween<double>(begin: 0.92, end: 1.05),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeInOut,
                  builder: (context, pulse, child) => Transform.scale(
                    scale: _pressed ? 0.88 : pulse,
                    child: child,
                  ),
                  child: Container(
                    width: 230,
                    height: 230,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: widget.variant.colors),
                      border: Border.all(
                        color: widget.variant.accent,
                        width: 8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.variant.accent.withOpacity(0.32),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(instrument, style: const TextStyle(fontSize: 122)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Digital Dough Studio
// ---------------------------------------------------------------------------

class _DoughBody extends StatefulWidget {
  const _DoughBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_DoughBody> createState() => _DoughBodyState();
}

class _DoughBodyState extends State<_DoughBody> {
  int _tapCount = 0;
  double _dragDistance = 0;
  bool _longPressed = false;
  bool _done = false;

  bool get _pressed => _tapCount >= 3;
  bool get _rolled => _dragDistance >= 130;
  int get _steps => (_pressed ? 1 : 0) + (_rolled ? 1 : 0) + (_longPressed ? 1 : 0);

  Future<void> _check() async {
    if (_steps < 3 || _done) return;
    _done = true;
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final shapes = <IconData>[
      Icons.circle,
      Icons.favorite_rounded,
      Icons.star_rounded,
      Icons.local_florist_rounded,
      Icons.wb_sunny_rounded,
      Icons.circle,
    ];
    final targetIcon = shapes[cycle % shapes.length];
    final width = _rolled ? 280.0 : 190.0;
    final height = _longPressed ? 92.0 : 170.0;

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: 3,
            completed: _steps,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              _InstructionChip(
                icon: Icons.touch_app_rounded,
                complete: _pressed,
                color: widget.variant.accent,
              ),
              _InstructionChip(
                icon: Icons.swap_horiz_rounded,
                complete: _rolled,
                color: widget.variant.accent,
              ),
              _InstructionChip(
                icon: Icons.pan_tool_alt_rounded,
                complete: _longPressed,
                color: widget.variant.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: () {
                  if (_done) return;
                  setState(() => _tapCount = (_tapCount + 1).clamp(0, 3).toInt());
                  SfxPlayer.playOnce('audio/pop.wav', volume: 0.35);
                  _check();
                },
                onHorizontalDragUpdate: (details) {
                  if (_done) return;
                  setState(() {
                    _dragDistance = (_dragDistance + details.delta.dx.abs())
                        .clamp(0, 180)
                        .toDouble();
                  });
                  _check();
                },
                onLongPress: () {
                  if (_done) return;
                  setState(() => _longPressed = true);
                  _check();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  width: width,
                  height: height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.playful[
                        (cycle + widget.variant.layoutStyle) % AppColors.playful.length],
                    borderRadius: BorderRadius.circular(_rolled ? 46 : 90),
                    border: Border.all(color: widget.variant.accent, width: 6),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 18,
                        offset: Offset(0, 9),
                      ),
                    ],
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: _steps == 3 ? 1 : 0.35,
                    child: Icon(targetIcon, color: Colors.white, size: 76),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InstructionChip extends StatelessWidget {
  const _InstructionChip({
    required this.icon,
    required this.complete,
    required this.color,
  });

  final IconData icon;
  final bool complete;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 62,
      height: 48,
      decoration: BoxDecoration(
        color: complete ? color : color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 3),
      ),
      child: Icon(
        complete ? Icons.check_rounded : icon,
        color: complete ? Colors.white : color,
        size: 30,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Thread the Beads
// ---------------------------------------------------------------------------

class _ThreadBeadsBody extends StatefulWidget {
  const _ThreadBeadsBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_ThreadBeadsBody> createState() => _ThreadBeadsBodyState();
}

class _ThreadBeadsBodyState extends State<_ThreadBeadsBody> {
  // Changed from 5 to 7
  static const int _count = 7;

  final Set<int> _placed = <int>{};

  bool _done = false;

  // 7 different colours
  List<Color> get _colors => const [
        AppColors.berry,
        AppColors.sun,
        AppColors.sky,
        AppColors.mint,
        AppColors.grape,
        AppColors.tangerine,
        AppColors.meadow,
      ];

  Future<void> _place(
    int target,
    int bead,
  ) async {
    if (target != bead ||
        _placed.contains(bead) ||
        _done) {
      return;
    }

    setState(() {
      _placed.add(bead);
    });

    SfxPlayer.playOnce(
      'audio/pop.wav',
      volume: 0.40,
    );

    if (_placed.length == _count) {
      _done = true;

      await Future<void>.delayed(
        const Duration(milliseconds: 400),
      );

      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sourceOrder =
        List<int>.generate(_count, (i) => i);

    final shift =
        ExpansionUnlockService.instance.visualCycle %
            _count;

    final rotated = <int>[
      ...sourceOrder.skip(shift),
      ...sourceOrder.take(shift),
    ];

    if (widget.variant.reverse) {
      rotated.setAll(
        0,
        rotated.reversed.toList(),
      );
    }

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          // -------------------------------------------------
          // PROGRESS
          // -------------------------------------------------
          _ProgressDots(
            count: _count,
            completed: _placed.length,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 16),

          // -------------------------------------------------
          // TOP BEADS AREA
          // -------------------------------------------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: widget.variant.accent.withOpacity(0.06),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color:
                    widget.variant.accent.withOpacity(0.18),
                width: 2,
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: rotated.map(
                (index) {
                  if (_placed.contains(index)) {
                    return const SizedBox(
                      width: 68,
                      height: 68,
                    );
                  }

                  return Draggable<int>(
                    data: index,

                    feedback: Material(
                      color: Colors.transparent,
                      child: _Bead(
                        color: _colors[index],
                        size: 68,
                        dragging: true,
                      ),
                    ),

                    childWhenDragging: Opacity(
                      opacity: 0.15,
                      child: _Bead(
                        color: _colors[index],
                        size: 68,
                      ),
                    ),

                    child: _Bead(
                      color: _colors[index],
                      size: 68,
                    ),
                  );
                },
              ).toList(),
            ),
          ),

          const SizedBox(height: 18),

          // -------------------------------------------------
          // DECORATIVE STRING
          // -------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: widget.variant.accent,
                    shape: BoxShape.circle,
                  ),
                ),

                Expanded(
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: widget.variant.accent
                          .withOpacity(0.30),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                  ),
                ),

                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: widget.variant.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // -------------------------------------------------
          // TARGET AREA
          // -------------------------------------------------
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.45),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 22,
                  children: List.generate(
                    _count,
                    (index) {
                      final placed =
                          _placed.contains(index);

                      return DragTarget<int>(
                        onWillAccept: (data) {
                          return data == index &&
                              !placed &&
                              !_done;
                        },

                        onAccept: (data) {
                          _place(index, data);
                        },

                        builder: (
                          context,
                          candidates,
                          rejected,
                        ) {
                          final active =
                              candidates.isNotEmpty;

                          return AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 180,
                            ),

                            // Increased size
                            width: active ? 82 : 76,
                            height: active ? 82 : 76,

                            alignment: Alignment.center,

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,

                              color: placed
                                  ? _colors[index]
                                  : _colors[index]
                                      .withOpacity(0.05),

                              border: Border.all(
                                color: _colors[index],
                                width: active ? 6 : 4,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: _colors[index]
                                      .withOpacity(
                                    active ? 0.28 : 0.12,
                                  ),
                                  blurRadius:
                                      active ? 14 : 7,
                                  spreadRadius:
                                      active ? 3 : 1,
                                  offset:
                                      const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: placed

                                // Successfully placed bead
                                ? Container(
                                    width: 32,
                                    height: 32,
                                    decoration:
                                        BoxDecoration(
                                      color: Colors.white
                                          .withOpacity(
                                        0.90,
                                      ),
                                      shape:
                                          BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons
                                          .check_rounded,
                                      color:
                                          _colors[index],
                                      size: 25,
                                    ),
                                  )

                                // Empty target
                                : AnimatedContainer(
                                    duration:
                                        const Duration(
                                      milliseconds:
                                          180,
                                    ),
                                    width:
                                        active ? 28 : 22,
                                    height:
                                        active ? 28 : 22,
                                    decoration:
                                        BoxDecoration(
                                      color: _colors[index]
                                          .withOpacity(
                                        active
                                            ? 0.45
                                            : 0.22,
                                      ),
                                      shape:
                                          BoxShape.circle,
                                    ),
                                  ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bead Widget
// ---------------------------------------------------------------------------

class _Bead extends StatelessWidget {
  const _Bead({
    required this.color,
    required this.size,
    this.dragging = false,
  });

  final Color color;
  final double size;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(
        milliseconds: 180,
      ),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,

        border: Border.all(
          color: Colors.white,
          width: 5,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              dragging ? 0.25 : 0.16,
            ),
            blurRadius: dragging ? 14 : 8,
            spreadRadius: dragging ? 2 : 0,
            offset: Offset(
              0,
              dragging ? 7 : 4,
            ),
          ),
        ],
      ),

      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main bead hole
          Container(
            width: size * 0.30,
            height: size * 0.30,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              shape: BoxShape.circle,
            ),
          ),

          // Small shine
          Positioned(
            top: size * 0.18,
            left: size * 0.22,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pour to the Line
// ---------------------------------------------------------------------------

class _PourToLineBody extends StatefulWidget {
  const _PourToLineBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_PourToLineBody> createState() => _PourToLineBodyState();
}

class _PourToLineBodyState extends State<_PourToLineBody> {
  double _fill = 0;
  double _tilt = 0;

  bool _done = false;
  bool _isPouring = false;
  bool _fastMode = false;

  Timer? _pourTimer;

  double get _target {
    final style = widget.variant.layoutStyle % 3;

    return switch (style) {
      0 => 0.62,
      1 => 0.72,
      _ => 0.82,
    };
  }

  @override
  void dispose() {
    _pourTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------
  // START POURING
  // ---------------------------------------------------------
  void _startPour({
    required bool fast,
  }) {
    if (_done) return;

    _pourTimer?.cancel();

    setState(() {
      _isPouring = true;
      _fastMode = fast;

      // Cup tilt
      _tilt = fast ? 0.36 : 0.22;
    });

    // Slow / Fast speed
    final interval = fast
        ? const Duration(milliseconds: 70)
        : const Duration(milliseconds: 120);

    final amount = fast ? 0.022 : 0.010;

    _pourTimer = Timer.periodic(
      interval,
      (timer) async {
        if (!mounted || _done || !_isPouring) {
          timer.cancel();
          return;
        }

        final nextFill =
            (_fill + amount).clamp(0.0, _target).toDouble();

        setState(() {
          _fill = nextFill;
        });

        // Target reached
        if (_fill >= _target - 0.001) {
          timer.cancel();

          setState(() {
            _fill = _target;
            _isPouring = false;
            _tilt = 0;
            _done = true;
          });

          await SfxPlayer.playOnce(
            'audio/success-sound-effect.mp3',
            volume: 0.65,
          );

          await Future<void>.delayed(
            const Duration(milliseconds: 500),
          );

          if (mounted) {
            await widget.onComplete();
          }
        }
      },
    );
  }

  // ---------------------------------------------------------
  // STOP POURING WHEN FINGER IS RELEASED
  // ---------------------------------------------------------
  void _stopPour() {
    if (_done) return;

    _pourTimer?.cancel();
    _pourTimer = null;

    if (!mounted) return;

    setState(() {
      _isPouring = false;
      _tilt = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final liquidColor = AppColors.playful[
        (ExpansionUnlockService.instance.visualCycle + 2) %
            AppColors.playful.length];

    final direction = widget.variant.reverse ? -1.0 : 1.0;

    final completedDots =
        (_fill / _target * 5).floor().clamp(0, 5).toInt();

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          // -------------------------------------------------
          // PROGRESS DOTS
          // -------------------------------------------------
          _ProgressDots(
            count: 5,
            completed: completedDots,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 12),

          // -------------------------------------------------
          // MAIN ACTIVITY AREA
          // -------------------------------------------------
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFEAF9FF),
                    Colors.white,
                    widget.variant.colors.last.withOpacity(0.15),
                  ],
                ),
              ),
              child: Row(
                textDirection: widget.variant.reverse
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // =========================================
                  // WATER CUP
                  // =========================================
                  Expanded(
                    child: Center(
                      child: AnimatedRotation(
                        duration: const Duration(
                          milliseconds: 220,
                        ),
                        turns: direction * (_tilt / 6.28),
                        child: AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 220,
                          ),
                          width: 125,
                          height: 115,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFFB6E9FF),
                                const Color(0xFF7DD8FF),
                                widget.variant.colors.first,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: widget.variant.accent,
                              width: 5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.variant.accent
                                    .withOpacity(0.20),
                                blurRadius: 14,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 10,
                                left: 12,
                                child: Container(
                                  width: 17,
                                  height: 17,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.55),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),

                              Positioned(
                                top: 29,
                                left: 25,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.45),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),

                              Icon(
                                Icons.local_drink_rounded,
                                color: widget.variant.accent,
                                size: 72,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // =========================================
                  // ARROW BUTTONS
                  // =========================================
                  SizedBox(
                    width: 76,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // -----------------------------------
                        // SLOW BUTTON
                        // -----------------------------------
                        GestureDetector(
                          onTapDown: _done
                              ? null
                              : (_) {
                                  _startPour(
                                    fast: false,
                                  );
                                },
                          onTapUp: _done
                              ? null
                              : (_) {
                                  _stopPour();
                                },
                          onTapCancel: _done
                              ? null
                              : () {
                                  _stopPour();
                                },
                          child: AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 150,
                            ),
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF49D9CA),
                                  Color(0xFF13B7A8),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 9,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 39,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        const Text(
                          '🐢',
                          style: TextStyle(
                            fontSize: 24,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // -----------------------------------
                        // FAST BUTTON
                        // -----------------------------------
                        GestureDetector(
                          onTapDown: _done
                              ? null
                              : (_) {
                                  _startPour(
                                    fast: true,
                                  );
                                },
                          onTapUp: _done
                              ? null
                              : (_) {
                                  _stopPour();
                                },
                          onTapCancel: _done
                              ? null
                              : () {
                                  _stopPour();
                                },
                          child: AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 150,
                            ),
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF8AA8),
                                  Color(0xFFFF4F7B),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 9,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.double_arrow_rounded,
                              color: Colors.white,
                              size: 37,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        const Text(
                          '🐇',
                          style: TextStyle(
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // =========================================
                  // WATER CONTAINER
                  // =========================================
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 145,
                        height: 300,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: widget.variant.accent
                                  .withOpacity(0.18),
                              blurRadius: 15,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: LayoutBuilder(
                            builder: (
                              context,
                              constraints,
                            ) {
                              final height = constraints.maxHeight;

                              final targetPosition =
                                  height * _target;

                              final fillHeight =
                                  height * _fill;

                              return Stack(
                                children: [
                                  // Background
                                  Positioned.fill(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFF9FDFF),
                                            Color(0xFFEAF8FF),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // --------------------------------
                                  // WATER
                                  // --------------------------------
                                  AnimatedPositioned(
                                    duration: const Duration(
                                      milliseconds: 80,
                                    ),
                                    curve: Curves.linear,
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: fillHeight,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            liquidColor.withOpacity(0.65),
                                            liquidColor,
                                          ],
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            top: 10,
                                            left: 20,
                                            child: Container(
                                              width: 11,
                                              height: 11,
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.55),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 34,
                                            right: 22,
                                            child: Container(
                                              width: 16,
                                              height: 16,
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.40),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // --------------------------------
                                  // TARGET LINE
                                  // --------------------------------
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: targetPosition - 3,
                                    child: Container(
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFFF5C8A),
                                            Color(0xFFFFA24B),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // --------------------------------
                                  // FLAG
                                  // --------------------------------
                                  Positioned(
                                    right: 10,
                                    bottom: targetPosition + 7,
                                    child: Container(
                                      width: 39,
                                      height: 39,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF1F5),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFFF5C8A),
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.flag_rounded,
                                        color: Color(0xFFFF4F7B),
                                        size: 25,
                                      ),
                                    ),
                                  ),

                                  // --------------------------------
                                  // BORDER
                                  // --------------------------------
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                          border: Border.all(
                                            color: widget.variant.accent,
                                            width: 5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cut the Path
// ---------------------------------------------------------------------------

class _CutPathBody extends StatefulWidget {
  const _CutPathBody({
    required this.variant,
    required this.language,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final AppLanguage language;
  final Future<void> Function() onComplete;

  @override
  State<_CutPathBody> createState() => _CutPathBodyState();
}

class _CutPathBodyState extends State<_CutPathBody> {
  int _nextPoint = 0;
  Offset? _scissors;
  bool _done = false;

  String get _safetyText => switch (widget.language) {
        AppLanguage.sinhala => 'සැබෑ කතුරු භාවිතයේදී වැඩිහිටි අධීක්ෂණය අවශ්‍යයි.',
        AppLanguage.tamil => 'உண்மையான கத்தரியை பயன்படுத்த பெரியவர் கண்காணிப்பு அவசியம்.',
        AppLanguage.english => 'Adult supervision is required for real scissors.',
      };

  List<Offset> _points(Size size) {
    const count = 18;
    final style = widget.variant.layoutStyle % 3;
    return List<Offset>.generate(count, (index) {
      final t = index / (count - 1);
      final x = widget.variant.reverse
          ? size.width - 36 - t * (size.width - 72)
          : 36 + t * (size.width - 72);
      final centerY = size.height * 0.50;
      final y = switch (style) {
        0 => centerY,
        1 => centerY + math.sin(t * math.pi * 3) * size.height * 0.22,
        _ => centerY + ((index % 4 < 2) ? -1 : 1) * size.height * 0.18,
      };
      return Offset(x, y);
    });
  }

  Future<void> _move(Offset local, List<Offset> points) async {
    if (_done) return;
    setState(() => _scissors = local);

    if (_nextPoint >= points.length) return;
    if ((local - points[_nextPoint]).distance > 48) return;

    setState(() => _nextPoint += 1);
    if (_nextPoint >= points.length) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ActivityPanel(
      variant: widget.variant,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Column(
        children: [
          _ProgressDots(
            count: 6,
            completed: ((_nextPoint / 18) * 6).ceil().clamp(0, 6).toInt(),
            color: widget.variant.accent,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                final points = _points(size);
                final scissors = _scissors ?? points.first;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (details) => _move(details.localPosition, points),
                  onPanUpdate: (details) => _move(details.localPosition, points),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CutPathPainter(
                            points: points,
                            completed: _nextPoint,
                            color: widget.variant.accent,
                            paperColor: widget.variant.colors.last,
                          ),
                        ),
                      ),
                      Positioned(
                        left: (scissors.dx - 30).clamp(0, size.width - 60).toDouble(),
                        top: (scissors.dy - 30).clamp(0, size.height - 60).toDouble(),
                        child: Transform.rotate(
                          angle: widget.variant.reverse ? math.pi : 0,
                          child: const Text('✂️', style: TextStyle(fontSize: 52)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.sun.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.sunDeep, width: 2),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.sunDeep,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _safetyText,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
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

class _CutPathPainter extends CustomPainter {
  const _CutPathPainter({
    required this.points,
    required this.completed,
    required this.color,
    required this.paperColor,
  });

  final List<Offset> points;
  final int completed;
  final Color color;
  final Color paperColor;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = paperColor.withOpacity(0.44);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      background,
    );

    final guide = Paint()
      ..color = color.withOpacity(0.42)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < points.length; i += 2) {
      if (i + 1 < points.length) canvas.drawLine(points[i], points[i + 1], guide);
    }

    if (completed > 1) {
      final progress = Paint()
        ..color = color
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < completed.clamp(1, points.length).toInt(); i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, progress);
    }

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        points[i],
        i < completed ? 7 : 5,
        Paint()..color = i < completed ? color : Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CutPathPainter oldDelegate) =>
      completed != oldDelegate.completed ||
      color != oldDelegate.color ||
      paperColor != oldDelegate.paperColor;
}

// ---------------------------------------------------------------------------
// Look and Remember
// ---------------------------------------------------------------------------

class _MemoryCopyBody extends StatefulWidget {
  const _MemoryCopyBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_MemoryCopyBody> createState() => _MemoryCopyBodyState();
}

class _MemoryCopyBodyState extends State<_MemoryCopyBody> {
  Timer? _timer;
  bool _showTargets = true;
  bool _done = false;
  final Set<int> _selected = <int>{};
  late final Set<int> _targets;

  @override
  void initState() {
    super.initState();
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final starts = [0, 1, 2, 3, 4, 5];
    final shift = cycle % starts.length;
    _targets = <int>{
      starts[shift],
      starts[(shift + 2) % starts.length],
      starts[(shift + 4) % starts.length],
    };
    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showTargets = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _tap(int index) async {
    if (_showTargets || _done || !_targets.contains(index)) return;
    setState(() => _selected.add(index));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.35);
    if (_selected.length == _targets.length) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final icons = <IconData>[
      Icons.circle,
      Icons.star_rounded,
      Icons.favorite_rounded,
      Icons.change_history_rounded,
      Icons.crop_square_rounded,
      Icons.stop_rounded,
    ];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _showTargets ? Icons.visibility_rounded : Icons.psychology_rounded,
                color: widget.variant.accent,
                size: 34,
              ),
              const SizedBox(width: 10),
              _ProgressDots(
                count: _targets.length,
                completed: _selected.length,
                color: widget.variant.accent,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                final target = _targets.contains(index);
                final selected = _selected.contains(index);
                final visible = (_showTargets && target) || selected;
                final accent = AppColors.playful[(index + cycle) % AppColors.playful.length];

                return GestureDetector(
                  onTap: () => _tap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    decoration: BoxDecoration(
                      color: visible ? accent.withOpacity(0.25) : Colors.white,
                      borderRadius: BorderRadius.circular(
                        widget.variant.layoutStyle.isEven ? 24 : 12,
                      ),
                      border: Border.all(
                        color: visible ? accent : widget.variant.accent.withOpacity(0.30),
                        width: visible ? 5 : 3,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: visible
                          ? Icon(
                              icons[index],
                              key: ValueKey<String>('shape_$index'),
                              color: accent,
                              size: 58,
                            )
                          : Icon(
                              Icons.help_outline_rounded,
                              key: ValueKey<String>('hidden_$index'),
                              color: widget.variant.accent.withOpacity(0.25),
                              size: 42,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Spoon Transfer - Fruit Sorting
// ---------------------------------------------------------------------------

class _SpoonTransferBody extends StatefulWidget {
  const _SpoonTransferBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_SpoonTransferBody> createState() =>
      _SpoonTransferBodyState();
}

class _SpoonTransferBodyState extends State<_SpoonTransferBody> {
  static const int _fruitTypeCount = 4;

  // 4 fruit types
  static const List<String> _fruitIcons = [
    '🍎',
    '🍌',
    '🍇',
    '🍊',
  ];

  static const List<String> _fruitNames = [
    'Apple',
    'Banana',
    'Grapes',
    'Orange',
  ];

  // 3 fruits from each type = 12 fruits total
  static const int _itemsPerFruit = 3;

  late List<int> _fruits;

  final Set<int> _sortedItems = <int>{};

  bool _done = false;

  int get _totalItems =>
      _fruitTypeCount * _itemsPerFruit;

  @override
  void initState() {
    super.initState();

    // Creates:
    // Apple x3
    // Banana x3
    // Grapes x3
    // Orange x3
    _fruits = <int>[
      0,
      0,
      0,
      1,
      1,
      1,
      2,
      2,
      2,
      3,
      3,
      3,
    ];

    // Different order each time activity opens
    _fruits.shuffle();
  }

  // -------------------------------------------------------------------------
  // Correctly place fruit into its bowl
  // -------------------------------------------------------------------------
  Future<void> _placeFruit({
    required int itemIndex,
    required int bowlIndex,
  }) async {
    if (_done || _sortedItems.contains(itemIndex)) {
      return;
    }

    final fruitType = _fruits[itemIndex];

    // Wrong bowl
    if (fruitType != bowlIndex) {
      return;
    }

    setState(() {
      _sortedItems.add(itemIndex);
    });

    SfxPlayer.playOnce(
      'audio/pop.wav',
      volume: 0.45,
    );

    // Completed
    if (_sortedItems.length == _totalItems) {
      _done = true;

      await Future<void>.delayed(
        const Duration(milliseconds: 400),
      );

      await SfxPlayer.playOnce(
        'audio/success-sound-effect.mp3',
        volume: 0.65,
      );

      await Future<void>.delayed(
        const Duration(milliseconds: 450),
      );

      if (mounted) {
        await widget.onComplete();
      }
    }
  }

  // -------------------------------------------------------------------------
  // Fruit draggable widget
  // -------------------------------------------------------------------------
  Widget _buildFruit(
    int itemIndex,
  ) {
    final fruitType = _fruits[itemIndex];

    if (_sortedItems.contains(itemIndex)) {
      return const SizedBox(
        width: 60,
        height: 60,
      );
    }

    return Draggable<int>(
      data: itemIndex,

      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 66,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.variant.accent,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            _fruitIcons[fruitType],
            style: const TextStyle(
              fontSize: 40,
            ),
          ),
        ),
      ),

      childWhenDragging: Opacity(
        opacity: 0.15,
        child: _fruitCircle(
          fruitType,
        ),
      ),

      child: _fruitCircle(
        fruitType,
      ),
    );
  }

  Widget _fruitCircle(
    int fruitType,
  ) {
    final colors = <Color>[
      const Color(0xFFFF6B81),
      const Color(0xFFFFC94A),
      const Color(0xFFA66CFF),
      const Color(0xFFFF9C43),
    ];

    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors[fruitType].withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: colors[fruitType],
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: colors[fruitType].withOpacity(0.18),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        _fruitIcons[fruitType],
        style: const TextStyle(
          fontSize: 34,
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Small target bowl
  // -------------------------------------------------------------------------
  Widget _buildTargetBowl(
    int bowlIndex,
  ) {
    final bowlColors = <Color>[
      const Color(0xFFFF6B81),
      const Color(0xFFFFC94A),
      const Color(0xFFA66CFF),
      const Color(0xFFFF9C43),
    ];

    final placedCount = _sortedItems.where(
      (itemIndex) {
        return _fruits[itemIndex] == bowlIndex;
      },
    ).length;

    return DragTarget<int>(
      onWillAccept: (itemIndex) {
        if (itemIndex == null || _done) {
          return false;
        }

        if (_sortedItems.contains(itemIndex)) {
          return false;
        }

        return _fruits[itemIndex] == bowlIndex;
      },

      onAccept: (itemIndex) {
        _placeFruit(
          itemIndex: itemIndex,
          bowlIndex: bowlIndex,
        );
      },

      builder: (
        context,
        candidateData,
        rejectedData,
      ) {
        final active =
            candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(
            milliseconds: 180,
          ),
          width: 128,
          height: 125,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: active
                ? bowlColors[bowlIndex]
                    .withOpacity(0.25)
                : bowlColors[bowlIndex]
                    .withOpacity(0.10),
            borderRadius: BorderRadius.circular(
              26,
            ),
            border: Border.all(
              color: bowlColors[bowlIndex],
              width: active ? 5 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: bowlColors[bowlIndex]
                    .withOpacity(
                  active ? 0.30 : 0.15,
                ),
                blurRadius: active ? 14 : 7,
                offset: const Offset(
                  0,
                  4,
                ),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Text(
                _fruitIcons[bowlIndex],
                style: const TextStyle(
                  fontSize: 35,
                ),
              ),

              const SizedBox(height: 2),

              // Bowl
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.soup_kitchen_rounded,
                    size: 57,
                    color: bowlColors[bowlIndex],
                  ),

                  if (placedCount > 0)
                    Positioned(
                      top: 3,
                      child: Text(
                        '$placedCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final completedDots =
        (_sortedItems.length /
                _totalItems *
                5)
            .floor()
            .clamp(0, 5)
            .toInt();

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          // ---------------------------------------------------------------
          // Progress
          // ---------------------------------------------------------------
          _ProgressDots(
            count: 5,
            completed: completedDots,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 12),

          // ---------------------------------------------------------------
          // BIG FRUIT BOWL
          // ---------------------------------------------------------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              14,
              12,
              14,
              16,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(
                    0xFFFFF7DC,
                  ),
                  const Color(
                    0xFFFFEAB6,
                  ),
                  widget.variant.colors.first
                      .withOpacity(0.15),
                ],
              ),
              borderRadius:
                  BorderRadius.circular(28),
              border: Border.all(
                color: const Color(
                  0xFFFFB43B,
                ),
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 9,
                  offset: Offset(
                    0,
                    4,
                  ),
                ),
              ],
            ),
            child: Column(
              children: [
                // Big bowl icon
                Container(
                  width: 85,
                  height: 55,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFFFC857,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      50,
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: 4,
                    ),
                  ),
                  child: const Icon(
                    Icons
                        .soup_kitchen_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),

                const SizedBox(height: 10),

                // Fruits inside large bowl
                Wrap(
                  alignment:
                      WrapAlignment.center,
                  runAlignment:
                      WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(
                    _fruits.length,
                    (index) {
                      return _buildFruit(
                        index,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Icon(
            Icons
                .keyboard_double_arrow_down_rounded,
            size: 42,
            color: widget.variant.accent,
          ),

          const SizedBox(height: 10),

          // ---------------------------------------------------------------
          // 4 SMALL BOWLS
          // ---------------------------------------------------------------
          Expanded(
            child: Center(
              child: Wrap(
                alignment:
                    WrapAlignment.center,
                runAlignment:
                    WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: List.generate(
                  _fruitTypeCount,
                  (index) {
                    return _buildTargetBowl(
                      index,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Glue and Paste Picture
// ---------------------------------------------------------------------------

class _GluePasteBody extends StatefulWidget {
  const _GluePasteBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_GluePasteBody> createState() => _GluePasteBodyState();
}

class _GluePasteBodyState extends State<_GluePasteBody> {
  final Set<int> _placed = <int>{};
  bool _done = false;

  static const List<List<IconData>> _pictureSets = [
    [Icons.wb_sunny_rounded, Icons.roofing_rounded, Icons.home_rounded, Icons.park_rounded],
    [Icons.cloud_rounded, Icons.umbrella_rounded, Icons.water_drop_rounded, Icons.grass_rounded],
    [Icons.star_rounded, Icons.rocket_launch_rounded, Icons.public_rounded, Icons.nights_stay_rounded],
    [Icons.local_florist_rounded, Icons.bug_report_rounded, Icons.eco_rounded, Icons.wb_sunny_rounded],
    [Icons.directions_car_rounded, Icons.traffic_rounded, Icons.route_rounded, Icons.home_rounded],
    [Icons.cake_rounded, Icons.celebration_rounded, Icons.card_giftcard_rounded, Icons.favorite_rounded],
  ];

  Future<void> _place(int expected, int received) async {
    if (_done || expected != received || _placed.contains(expected)) return;
    setState(() => _placed.add(expected));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);

    if (_placed.length == 4) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final icons = _pictureSets[(cycle - 1) % _pictureSets.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.auto_fix_high_rounded,
                color: widget.variant.accent,
                size: 32,
              ),
              const SizedBox(width: 10),
              _ProgressDots(
                count: 4,
                completed: _placed.length,
                color: widget.variant.accent,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            flex: 3,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: 4,
              itemBuilder: (context, index) {
                final placed = _placed.contains(index);
                final accent = AppColors.playful[(index + cycle) % AppColors.playful.length];
                return DragTarget<int>(
                  onWillAcceptWithDetails: (_) => !placed,
                  onAcceptWithDetails: (details) => _place(index, details.data),
                  builder: (context, candidates, rejects) {
                    final active = candidates.isNotEmpty;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      decoration: BoxDecoration(
                        color: placed
                            ? accent.withOpacity(0.20)
                            : active
                                ? widget.variant.accent.withOpacity(0.14)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: placed
                              ? accent
                              : active
                                  ? AppColors.achieved
                                  : Colors.black26,
                          width: placed || active ? 4 : 3,
                        ),
                      ),
                      child: Icon(
                        icons[index],
                        color: placed ? accent : Colors.black.withOpacity(0.18),
                        size: 66,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: widget.variant.colors.first.withOpacity(0.32),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: widget.variant.accent, width: 3),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                textDirection:
                    widget.variant.reverse ? TextDirection.rtl : TextDirection.ltr,
                children: List.generate(4, (index) {
                  if (_placed.contains(index)) return const SizedBox(width: 58);
                  final accent =
                      AppColors.playful[(index + cycle) % AppColors.playful.length];
                  return Draggable<int>(
                    data: index,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Icon(icons[index], color: accent, size: 64),
                    ),
                    childWhenDragging: const SizedBox(width: 58),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: accent, width: 3),
                      ),
                      child: Icon(icons[index], color: accent, size: 36),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shadow Match
// ---------------------------------------------------------------------------

class _ShadowMatchBody extends StatefulWidget {
  const _ShadowMatchBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_ShadowMatchBody> createState() => _ShadowMatchBodyState();
}

class _ShadowMatchBodyState extends State<_ShadowMatchBody> {
  final Set<int> _matched = <int>{};
  bool _done = false;
  late final List<int> _rightOrder;

  static const List<List<IconData>> _sets = [
    [
      Icons.pets_rounded,
      Icons.cruelty_free_rounded,
      Icons.bug_report_rounded,
      Icons.flutter_dash_rounded,
    ],
    [
      Icons.apple_rounded,
      Icons.eco_rounded,
      Icons.local_florist_rounded,
      Icons.park_rounded,
    ],
    [
      Icons.directions_car_rounded,
      Icons.two_wheeler_rounded,
      Icons.airplanemode_active_rounded,
      Icons.sailing_rounded,
    ],
    [
      Icons.brush_rounded,
      Icons.key_rounded,
      Icons.watch_rounded,
      Icons.lightbulb_rounded,
    ],
    [
      Icons.sports_soccer_rounded,
      Icons.sports_basketball_rounded,
      Icons.sports_tennis_rounded,
      Icons.sports_baseball_rounded,
    ],
    [
      Icons.star_rounded,
      Icons.favorite_rounded,
      Icons.change_history_rounded,
      Icons.circle,
    ],
  ];

  static const List<List<int>> _shadowOrders = [
    [1, 0, 3, 2],
    [2, 3, 0, 1],
    [3, 1, 2, 0],
    [1, 3, 0, 2],
    [2, 0, 3, 1],
    [3, 2, 1, 0],
  ];

  @override
  void initState() {
    super.initState();
    final cycle = ExpansionUnlockService.instance.visualCycle;
    _rightOrder = _shadowOrders[(cycle - 1) % _shadowOrders.length];
  }

  Future<void> _match(int expected, int received) async {
    if (_done || expected != received || _matched.contains(expected)) return;

    setState(() => _matched.add(expected));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);

    if (_matched.length == 4) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 420));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final icons = _sets[(cycle - 1) % _sets.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: 4,
            completed: _matched.length,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              textDirection:
                  widget.variant.reverse ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(4, (index) {
                      if (_matched.contains(index)) {
                        return const SizedBox(height: 84);
                      }

                      final accent = AppColors
                          .playful[(index + cycle) % AppColors.playful.length];

                      return Draggable<int>(
                        data: index,
                        feedback: Material(
                          color: Colors.transparent,
                          child: Container(
                            width: 94,
                            height: 84,
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: accent, width: 3.2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(icons[index], color: accent, size: 56),
                          ),
                        ),
                        childWhenDragging: const SizedBox(height: 84),
                        child: Container(
                          width: 94,
                          height: 84,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: accent, width: 3.2),
                          ),
                          child: Icon(icons[index], color: accent, size: 56),
                        ),
                      );
                    }),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.compare_arrows_rounded,
                    color: AppColors.grape,
                    size: 42,
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(4, (slot) {
                      final actualIndex = _rightOrder[slot];
                      final matched = _matched.contains(actualIndex);
                      final accent = AppColors.playful[
                          (actualIndex + cycle) % AppColors.playful.length];

                      return DragTarget<int>(
                        onWillAcceptWithDetails: (_) => !matched,
                        onAcceptWithDetails: (details) =>
                            _match(actualIndex, details.data),
                        builder: (context, candidates, rejects) {
                          final active = candidates.isNotEmpty;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 98,
                            height: 84,
                            decoration: BoxDecoration(
                              color: matched
                                  ? accent.withOpacity(0.18)
                                  : active
                                      ? widget.variant.accent.withOpacity(0.14)
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: matched
                                    ? accent
                                    : active
                                        ? AppColors.achieved
                                        : Colors.black26,
                                width: matched || active ? 4 : 3,
                              ),
                            ),
                            child: Icon(
                              icons[actualIndex],
                              color: matched ? accent : Colors.black26,
                              size: 58,
                            ),
                          );
                        },
                      );
                    }),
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

// ---------------------------------------------------------------------------
// Clean the Path
// ---------------------------------------------------------------------------

class _CleanPathBody extends StatefulWidget {
  const _CleanPathBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_CleanPathBody> createState() => _CleanPathBodyState();
}

class _CleanPathBodyState extends State<_CleanPathBody> {
  double _progress = 0;
  bool _done = false;

  Offset _pointFor(double t, Size size) {
    final style = widget.variant.layoutStyle % 3;
    final x = t * size.width;
    final y = switch (style) {
      0 => size.height * (0.50 + 0.22 * math.sin(t * math.pi * 2)),
      1 => size.height * (0.72 - 0.45 * (4 * t * (1 - t))),
      _ => size.height * (0.25 + 0.50 * t),
    };
    return Offset(x, y);
  }

  Future<void> _update(Offset position, Size size) async {
    if (_done || size.width <= 0 || size.height <= 0) return;

    final physicalT =
        (position.dx / size.width).clamp(0.0, 1.0).toDouble();
    final progressT = widget.variant.reverse ? 1 - physicalT : physicalT;
    final expected = _pointFor(physicalT, size);
    final closeEnough = (position.dy - expected.dy).abs() < 90;
    if (!closeEnough) return;

    if (progressT > _progress) {
      setState(() => _progress = progressT);
    }

    if (_progress >= 0.97) {
      _done = true;
      SfxPlayer.playOnce('audio/success-sound-effect.mp3', volume: 0.7);
      await Future<void>.delayed(const Duration(milliseconds: 380));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ActivityPanel(
      variant: widget.variant,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: _progress,
            minHeight: 14,
            borderRadius: BorderRadius.circular(10),
            color: AppColors.achieved,
            backgroundColor: widget.variant.accent.withOpacity(0.15),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                final visualT = widget.variant.reverse ? 1 - _progress : _progress;
                final spongePoint = _pointFor(visualT, size);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (details) => _update(details.localPosition, size),
                  onPanUpdate: (details) => _update(details.localPosition, size),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CleanPathPainter(
                            progress: _progress,
                            reverse: widget.variant.reverse,
                            style: widget.variant.layoutStyle % 3,
                            accent: widget.variant.accent,
                          ),
                        ),
                      ),
                      Positioned(
                        left: (spongePoint.dx - 31)
                            .clamp(0.0, math.max(0.0, size.width - 62))
                            .toDouble(),
                        top: (spongePoint.dy - 31)
                            .clamp(0.0, math.max(0.0, size.height - 62))
                            .toDouble(),
                        child: Container(
                          width: 62,
                          height: 62,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF176),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.berry, width: 3),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 8),
                            ],
                          ),
                          child: const Text('🧽', style: TextStyle(fontSize: 38)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CleanPathPainter extends CustomPainter {
  const _CleanPathPainter({
    required this.progress,
    required this.reverse,
    required this.style,
    required this.accent,
  });

  final double progress;
  final bool reverse;
  final int style;
  final Color accent;

  Offset _point(double t, Size size) {
    final x = t * size.width;
    final y = switch (style) {
      0 => size.height * (0.50 + 0.22 * math.sin(t * math.pi * 2)),
      1 => size.height * (0.72 - 0.45 * (4 * t * (1 - t))),
      _ => size.height * (0.25 + 0.50 * t),
    };
    return Offset(x, y);
  }

  Path _path(Size size, double from, double to) {
    final path = Path();
    const steps = 70;
    for (var i = 0; i <= steps; i++) {
      final t = from + (to - from) * (i / steps);
      final p = _point(t, size);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final dirtyPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 52
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final cleanPaint = Paint()
      ..color = accent.withOpacity(0.75)
      ..strokeWidth = 42
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final guidePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final fullPath = _path(size, 0, 1);
    canvas.drawPath(fullPath, dirtyPaint);
    canvas.drawPath(fullPath, guidePaint);

    final end = progress.clamp(0.0, 1.0).toDouble();
    final cleanPath = reverse ? _path(size, 1, 1 - end) : _path(size, 0, end);
    canvas.drawPath(cleanPath, cleanPaint);

    final mudPaint = Paint()..color = const Color(0xFF5D4037).withOpacity(0.55);
    for (var i = 0; i < 12; i++) {
      final t = (i + 0.5) / 12;
      final cleaned = reverse ? t >= 1 - end : t <= end;
      if (cleaned) continue;
      final p = _point(t, size);
      canvas.drawCircle(p.translate(0, i.isEven ? -11 : 11), 6, mudPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CleanPathPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.reverse != reverse ||
        oldDelegate.style != style ||
        oldDelegate.accent != accent;
  }
}

// ---------------------------------------------------------------------------
// Open and Close Containers
// ---------------------------------------------------------------------------

class _OpenCloseContainersBody extends StatefulWidget {
  const _OpenCloseContainersBody({
    required this.variant,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_OpenCloseContainersBody> createState() =>
      _OpenCloseContainersBodyState();
}

class _OpenCloseContainersBodyState
    extends State<_OpenCloseContainersBody> {
  final List<double> _progress = List<double>.filled(4, 0);
  final List<int> _phase = List<int>.filled(4, 0);
  bool _done = false;

  static const _containers = ['🍯', '🥫', '🧃', '🎁', '🫙', '🍱'];

  Future<void> _move(int index, double delta) async {
    if (_done || _phase[index] >= 2) return;

    final next = (_progress[index] + delta / 90).clamp(0.0, 1.0).toDouble();
    setState(() => _progress[index] = next);

    if (_phase[index] == 0 && next >= 0.95) {
      setState(() => _phase[index] = 1);
      SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);
    } else if (_phase[index] == 1 && next <= 0.05) {
      setState(() => _phase[index] = 2);
      SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);
    }

    if (_phase.every((value) => value == 2)) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 420));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: 4,
            completed: _phase.where((value) => value == 2).length,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.1,
              ),
              itemCount: 4,
              itemBuilder: (context, index) {
                final vertical = index.isOdd;
                final progress = _progress[index];
                final phase = _phase[index];
                final accent = AppColors
                    .playful[(index + cycle) % AppColors.playful.length];
                final container = _containers[(index + cycle) % _containers.length];

                return GestureDetector(
                  onHorizontalDragUpdate: vertical
                      ? null
                      : (details) => _move(index, details.delta.dx),
                  onVerticalDragUpdate: vertical
                      ? (details) => _move(index, -details.delta.dy)
                      : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: phase == 2
                          ? AppColors.achieved.withOpacity(0.14)
                          : accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: phase == 2 ? AppColors.achieved : accent,
                        width: 4,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          bottom: 14,
                          child: Text(container, style: const TextStyle(fontSize: 76)),
                        ),
                        Transform.translate(
                          offset: vertical
                              ? Offset(0, -50 * progress)
                              : Offset(50 * progress, 0),
                          child: Transform.rotate(
                            angle: vertical ? 0 : progress * 0.55,
                            child: Container(
                              width: 72,
                              height: 22,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Icon(
                            phase == 0
                                ? (vertical
                                    ? Icons.arrow_upward_rounded
                                    : Icons.arrow_forward_rounded)
                                : phase == 1
                                    ? (vertical
                                        ? Icons.arrow_downward_rounded
                                        : Icons.arrow_back_rounded)
                                    : Icons.check_circle_rounded,
                            color: phase == 2 ? AppColors.achieved : accent,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Draw and Tell
// ---------------------------------------------------------------------------

class _DrawAndTellBody extends StatefulWidget {
  const _DrawAndTellBody({
    required this.variant,
    required this.language,
    required this.onComplete,
  });

  final ExpansionVisualVariant variant;
  final AppLanguage language;
  final Future<void> Function() onComplete;

  @override
  State<_DrawAndTellBody> createState() => _DrawAndTellBodyState();
}

class _DrawAndTellBodyState extends State<_DrawAndTellBody> {
  final List<_DrawStrokePoint?> _points = <_DrawStrokePoint?>[];
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  Color _brushColor = AppColors.berry;
  double _brushWidth = 6;
  bool _recording = false;
  bool _saving = false;
  bool _done = false;
  String? _recordingPath;

  String get _recordLabel => switch (widget.language) {
        AppLanguage.sinhala => _recording ? 'නවත්වන්න' : 'හඬ පටිගත කරමු',
        AppLanguage.tamil => _recording ? 'நிறுத்து' : 'குரல் பதிவு செய்வோம்',
        AppLanguage.english => _recording ? 'Stop Recording' : 'Record Voice',
      };

  String get _finishLabel => switch (widget.language) {
        AppLanguage.sinhala => 'සම්පූර්ණයි',
        AppLanguage.tamil => 'முடிந்தது',
        AppLanguage.english => 'Finished',
      };

  String get _micError => switch (widget.language) {
        AppLanguage.sinhala => 'හඬ පටිගත කිරීමට microphone අවසරය ලබා දෙන්න.',
        AppLanguage.tamil => 'குரல் பதிவுக்கு மைக்ரோஃபோன் அனுமதி வழங்கவும்.',
        AppLanguage.english => 'Please allow microphone access to record a voice story.',
      };

  Future<void> _toggleRecording() async {
    if (_saving) return;

    if (_recording) {
      setState(() => _saving = true);
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        _saving = false;
        _recordingPath = path;
      });
      return;
    }

    final allowed = await _recorder.hasPermission();
    if (!allowed) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_micError)),
      );
      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/draw_tell_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );

    if (!mounted) return;
    setState(() {
      _recording = true;
      _recordingPath = null;
    });
  }

  Future<void> _playRecording() async {
    final path = _recordingPath;
    if (path == null) return;
    await _player.stop();
    await _player.play(DeviceFileSource(path));
  }

  Future<void> _complete() async {
    if (_done || _points.whereType<_DrawStrokePoint>().length < 6) return;
    if (_recording) {
      await _toggleRecording();
    }
    if (_recordingPath == null) return;
    _done = true;
    await widget.onComplete();
  }

  @override
  void dispose() {
    if (_recording) {
      _recorder.stop();
    }
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canFinish =
        _points.whereType<_DrawStrokePoint>().length >= 6 &&
            _recordingPath != null &&
            !_recording;

    return _ActivityPanel(
      variant: widget.variant,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final color in [
                      AppColors.berry,
                      AppColors.sky,
                      AppColors.achieved,
                      const Color(0xFFFFA726),
                      AppColors.grape,
                    ])
                      GestureDetector(
                        onTap: () => setState(() => _brushColor = color),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _brushColor == color
                                  ? Colors.black87
                                  : Colors.white,
                              width: _brushColor == color ? 4 : 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton.filled(
                onPressed: () => setState(() => _points.clear()),
                style: IconButton.styleFrom(backgroundColor: AppColors.berry),
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<double>(
                initialValue: _brushWidth,
                onSelected: (value) => setState(() => _brushWidth = value),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 4, child: Text('Small Brush')),
                  PopupMenuItem(value: 7, child: Text('Medium Brush')),
                  PopupMenuItem(value: 11, child: Text('Big Brush')),
                ],
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.variant.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.brush_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  setState(() {
                    _points.add(_DrawStrokePoint(
                      point: details.localPosition,
                      color: _brushColor,
                      width: _brushWidth,
                    ));
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    _points.add(_DrawStrokePoint(
                      point: details.localPosition,
                      color: _brushColor,
                      width: _brushWidth,
                    ));
                  });
                },
                onPanEnd: (_) => setState(() => _points.add(null)),
                child: CustomPaint(
                  painter: _DrawingPaperPainter(
                    style: widget.variant.layoutStyle % 4,
                    accent: widget.variant.accent,
                  ),
                  foregroundPainter: _FreeDrawingPainter(points: _points),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _toggleRecording,
                  icon: Icon(
                    _recording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                  ),
                  label: Text(
                    _recordLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _recording ? AppColors.berry : widget.variant.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                ),
              ),
              if (_recordingPath != null) ...[
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _playRecording,
                  style: IconButton.styleFrom(backgroundColor: AppColors.sky),
                  icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                ),
              ],
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: canFinish ? _complete : null,
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(_finishLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.achieved,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(122, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DrawStrokePoint {
  const _DrawStrokePoint({
    required this.point,
    required this.color,
    required this.width,
  });

  final Offset point;
  final Color color;
  final double width;
}

class _DrawingPaperPainter extends CustomPainter {
  const _DrawingPaperPainter({required this.style, required this.accent});

  final int style;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, background);

    final guide = Paint()
      ..color = accent.withOpacity(0.15)
      ..strokeWidth = 1.5;

    if (style == 1 || style == 3) {
      for (double y = 34; y < size.height; y += 34) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
      }
    }
    if (style == 2) {
      for (double y = 24; y < size.height; y += 28) {
        for (double x = 24; x < size.width; x += 28) {
          canvas.drawCircle(Offset(x, y), 2.2, guide);
        }
      }
    }
    if (style == 3) {
      for (double x = 34; x < size.width; x += 34) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), guide);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPaperPainter oldDelegate) {
    return oldDelegate.style != style || oldDelegate.accent != accent;
  }
}

class _FreeDrawingPainter extends CustomPainter {
  const _FreeDrawingPainter({required this.points});

  final List<_DrawStrokePoint?> points;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      if (current == null) continue;

      final paint = Paint()
        ..color = current.color
        ..strokeWidth = current.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (next == null) {
        canvas.drawCircle(current.point, current.width / 2, paint);
      } else {
        canvas.drawLine(current.point, next.point, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FreeDrawingPainter oldDelegate) => true;
}
