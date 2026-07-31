import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/audio/audio_service.dart';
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
      AudioService.instance.say(widget.activity.prompt(language));
    });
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
      onRepeatPrompt: () =>
          AudioService.instance.say(widget.activity.prompt(language)),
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
        ExpansionActivityKind.cutPath => _CutPathBody(
            variant: currentVariant,
            language: language,
            onComplete: () => _finish(),
          ),
        ExpansionActivityKind.memoryCopy => _MemoryCopyBody(
            variant: currentVariant,
            onComplete: () => _finish(),
          ),
      },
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
                      gradient: LinearGradient(
                        colors: [variant.accent, AppColors.grape],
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
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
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
              color: variant.accent,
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
  const _FeedFishBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_FeedFishBody> createState() => _FeedFishBodyState();
}

class _FeedFishBodyState extends State<_FeedFishBody> {
  final Set<int> _fed = <int>{};
  bool _done = false;

  static const _foods = ['🪱', '🦐', '🍃', '🐟'];
  static const _animals = ['🐠', '🐟', '🐢', '🐡', '🐸', '🐧'];

  Future<void> _accept(int index) async {
    if (_fed.contains(index) || _done) return;
    setState(() => _fed.add(index));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.55);
    if (_fed.length == _foods.length) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final animal = _animals[cycle % _animals.length];

    final foodTray = Expanded(
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: List.generate(_foods.length, (index) {
          if (_fed.contains(index)) {
            return const SizedBox(width: 72, height: 72);
          }
          return Draggable<int>(
            data: index,
            feedback: Material(
              color: Colors.transparent,
              child: Text(_foods[index], style: const TextStyle(fontSize: 56)),
            ),
            childWhenDragging: const SizedBox(width: 72, height: 72),
            child: Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.variant.colors[index % widget.variant.colors.length]
                    .withOpacity(0.75),
                shape: BoxShape.circle,
                border: Border.all(color: widget.variant.accent, width: 3),
              ),
              child: Text(_foods[index], style: const TextStyle(fontSize: 42)),
            ),
          );
        }),
      ),
    );

    final target = Expanded(
      child: DragTarget<int>(
        onWillAccept: (data) => data != null && !_fed.contains(data),
        onAccept: _accept,
        builder: (context, candidates, rejected) {
          final active = candidates.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? widget.variant.accent.withOpacity(0.24)
                  : widget.variant.colors.last.withOpacity(0.42),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: widget.variant.accent,
                width: active ? 6 : 3,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: active ? 1.18 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(animal, style: const TextStyle(fontSize: 104)),
                ),
                const SizedBox(height: 8),
                Icon(
                  Icons.arrow_downward_rounded,
                  color: widget.variant.accent,
                  size: 34,
                ),
              ],
            ),
          );
        },
      ),
    );

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _foods.length,
            completed: _fed.length,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              textDirection:
                  widget.variant.reverse ? TextDirection.rtl : TextDirection.ltr,
              children: [
                foodTray,
                const SizedBox(width: 14),
                target,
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
  static const int _total = 12;
  final Set<int> _picked = <int>{};
  bool _done = false;

  static const _items = ['🌰', '🫘', '🌻', '🍓', '⭐', '🍎'];

  Future<void> _pick(int index) async {
    if (_picked.contains(index) || _done) return;
    setState(() => _picked.add(index));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.45);
    if (_picked.length == _total) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final item = _items[cycle % _items.length];
    final columns = widget.variant.layoutStyle.isEven ? 4 : 3;

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🧺', style: TextStyle(fontSize: 54)),
              const SizedBox(width: 10),
              _ProgressDots(
                count: 6,
                completed: (_picked.length / 2).ceil(),
                color: widget.variant.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: _total,
              itemBuilder: (context, index) {
                final picked = _picked.contains(index);
                return GestureDetector(
                  onTap: () => _pick(index),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 250),
                    scale: picked ? 0 : 1,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: widget.variant
                            .colors[index % widget.variant.colors.length]
                            .withOpacity(0.72),
                        borderRadius: BorderRadius.circular(
                          widget.variant.layoutStyle.isEven ? 24 : 12,
                        ),
                        border: Border.all(
                          color: widget.variant.accent,
                          width: 3,
                        ),
                      ),
                      child: Text(item, style: const TextStyle(fontSize: 38)),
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
// Pinch and Grow
// ---------------------------------------------------------------------------

class _PinchGrowBody extends StatefulWidget {
  const _PinchGrowBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_PinchGrowBody> createState() => _PinchGrowBodyState();
}

class _PinchGrowBodyState extends State<_PinchGrowBody> {
  double _scale = 0.42;
  double _startScale = 0.42;
  bool _done = false;

  static const _plants = ['🌻', '🌳', '🌷', '🍄', '🌴', '🌺'];

  Future<void> _checkComplete() async {
    if (_scale < 1.0 || _done) return;
    _done = true;
    SfxPlayer.playOnce('audio/success-sound-effect.mp3', volume: 0.65);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final cycle = ExpansionUnlockService.instance.visualCycle;
    final plant = _plants[cycle % _plants.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: 5,
            completed: ((_scale - 0.4) / 0.12).floor().clamp(0, 5).toInt(),
            color: widget.variant.accent,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (_) => _startScale = _scale,
              onScaleUpdate: (details) {
                if (_done) return;
                setState(() {
                  _scale = (_startScale * details.scale).clamp(0.35, 1.08).toDouble();
                });
                _checkComplete();
              },
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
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
                    ),
                  ),
                  const Positioned(
                    bottom: 22,
                    child: Text('🪴', style: TextStyle(fontSize: 90)),
                  ),
                  Center(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 100),
                      scale: _scale,
                      child: Text(plant, style: const TextStyle(fontSize: 190)),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    child: Row(
                      children: [
                        Icon(
                          Icons.zoom_out_map_rounded,
                          color: widget.variant.accent,
                          size: 34,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '↔',
                          style: TextStyle(
                            color: widget.variant.accent,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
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
  const _ThreadBeadsBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_ThreadBeadsBody> createState() => _ThreadBeadsBodyState();
}

class _ThreadBeadsBodyState extends State<_ThreadBeadsBody> {
  static const int _count = 5;
  final Set<int> _placed = <int>{};
  bool _done = false;

  List<Color> get _colors => const [
        AppColors.berry,
        AppColors.sun,
        AppColors.sky,
        AppColors.mint,
        AppColors.grape,
      ];

  Future<void> _place(int target, int bead) async {
    if (target != bead || _placed.contains(bead) || _done) return;
    setState(() => _placed.add(bead));
    SfxPlayer.playOnce('audio/pop.wav', volume: 0.40);
    if (_placed.length == _count) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vertical = widget.variant.layoutStyle.isOdd;
    final sourceOrder = List<int>.generate(_count, (i) => i);
    final shift = ExpansionUnlockService.instance.visualCycle % _count;
    final rotated = <int>[
      ...sourceOrder.skip(shift),
      ...sourceOrder.take(shift),
    ];
    if (widget.variant.reverse) {
      rotated.setAll(0, rotated.reversed.toList());
    }

    final source = Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: rotated.map((index) {
        if (_placed.contains(index)) {
          return const SizedBox(width: 58, height: 58);
        }
        return Draggable<int>(
          data: index,
          feedback: Material(
            color: Colors.transparent,
            child: _Bead(color: _colors[index], size: 58),
          ),
          childWhenDragging: const SizedBox(width: 58, height: 58),
          child: _Bead(color: _colors[index], size: 58),
        );
      }).toList(),
    );

    final targets = Flex(
      direction: vertical ? Axis.vertical : Axis.horizontal,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_count, (index) {
        final placed = _placed.contains(index);
        return Flexible(
          child: DragTarget<int>(
            onWillAccept: (data) => data == index && !placed,
            onAccept: (data) => _place(index, data),
            builder: (context, candidates, rejected) {
              return Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: placed ? _colors[index] : Colors.white,
                  border: Border.all(
                    color: _colors[index],
                    width: candidates.isNotEmpty ? 7 : 4,
                  ),
                ),
                child: placed
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 34)
                    : Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: _colors[index].withOpacity(0.25),
                          shape: BoxShape.circle,
                        ),
                      ),
              );
            },
          ),
        );
      }),
    );

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: _count,
            completed: _placed.length,
            color: widget.variant.accent,
          ),
          const SizedBox(height: 14),
          if (vertical)
            Expanded(
              child: Row(
                children: [
                  Expanded(child: Center(child: source)),
                  Container(
                    width: 8,
                    margin: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: widget.variant.accent.withOpacity(0.30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: targets),
                ],
              ),
            )
          else ...[
            SizedBox(height: 86, child: Center(child: source)),
            const SizedBox(height: 8),
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: widget.variant.accent.withOpacity(0.30),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: targets),
          ],
        ],
      ),
    );
  }
}

class _Bead extends StatelessWidget {
  const _Bead({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 7, offset: Offset(0, 4)),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.28,
          height: size * 0.28,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.80),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pour to the Line
// ---------------------------------------------------------------------------

class _PourToLineBody extends StatefulWidget {
  const _PourToLineBody({required this.variant, required this.onComplete});

  final ExpansionVisualVariant variant;
  final Future<void> Function() onComplete;

  @override
  State<_PourToLineBody> createState() => _PourToLineBodyState();
}

class _PourToLineBodyState extends State<_PourToLineBody> {
  double _fill = 0;
  double _tilt = 0;
  bool _done = false;

  double get _target {
    final style = widget.variant.layoutStyle % 3;
    return switch (style) {
      0 => 0.62,
      1 => 0.72,
      _ => 0.82,
    };
  }

  Future<void> _pour(DragUpdateDetails details) async {
    if (_done) return;
    final directionalDelta =
        widget.variant.reverse ? -details.delta.dx : details.delta.dx;
    if (directionalDelta <= 0) return;

    setState(() {
      _tilt = (_tilt + directionalDelta / 120).clamp(0, 1).toDouble();
      _fill = (_fill + directionalDelta / 330).clamp(0, _target).toDouble();
    });

    if (_fill >= _target - 0.001) {
      _done = true;
      await Future<void>.delayed(const Duration(milliseconds: 550));
      await widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final direction = widget.variant.reverse ? -1.0 : 1.0;
    final liquidColor = AppColors.playful[
        (ExpansionUnlockService.instance.visualCycle + 2) % AppColors.playful.length];

    return _ActivityPanel(
      variant: widget.variant,
      child: Column(
        children: [
          _ProgressDots(
            count: 5,
            completed: (_fill / _target * 5).floor().clamp(0, 5).toInt(),
            color: widget.variant.accent,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              textDirection:
                  widget.variant.reverse ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: _pour,
                    onHorizontalDragEnd: (_) {
                      if (!_done) setState(() => _tilt = 0);
                    },
                    child: Center(
                      child: Transform.rotate(
                        angle: direction * _tilt * 0.95,
                        child: Container(
                          width: 145,
                          height: 118,
                          decoration: BoxDecoration(
                            color: widget.variant.colors.first,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: widget.variant.accent,
                              width: 5,
                            ),
                          ),
                          child: Icon(
                            Icons.local_drink_rounded,
                            color: widget.variant.accent,
                            size: 70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Icon(
                  widget.variant.reverse
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  color: widget.variant.accent,
                  size: 42,
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 160,
                      height: 265,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.60),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(34),
                          top: Radius.circular(12),
                        ),
                        border: Border.all(
                          color: widget.variant.accent,
                          width: 6,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 120),
                                  width: double.infinity,
                                  height: constraints.maxHeight * _fill,
                                  color: liquidColor.withOpacity(0.76),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: constraints.maxHeight * _target,
                                child: Container(
                                  height: 5,
                                  color: AppColors.berryDeep,
                                ),
                              ),
                              Positioned(
                                right: 6,
                                bottom: constraints.maxHeight * _target + 7,
                                child: const Icon(
                                  Icons.flag_rounded,
                                  color: AppColors.berryDeep,
                                  size: 30,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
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
