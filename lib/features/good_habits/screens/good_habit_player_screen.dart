import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/services/learning_progress_service.dart';
import '../../../core/localization/localized_text.dart';
import '../../../l10n/app_localizations.dart';
import '../data/good_habits_data.dart';
import '../models/good_habit_model.dart';

/// Which BrightSteps global domain each good habit rolls up into — hygiene/
/// safety habits to Health & Safety, the rest to PSED (values). Mirrors the
/// backend tracked-activity catalog.
const Map<String, String> _habitDomains = {
  'wash_hands_before_eat': LearningDomains.healthSafety,
  'brushing': LearningDomains.healthSafety,
  'use_dustbin': LearningDomains.healthSafety,
  'crossing_road': LearningDomains.healthSafety,
  'sleep_on_time': LearningDomains.healthSafety,
  'arrange_toys': LearningDomains.psed,
  'say_thankyou': LearningDomains.psed,
  'requesting_for_toy': LearningDomains.psed,
  'playing_with_friends': LearningDomains.psed,
  'telling_truth': LearningDomains.psed,
  'donot_waste': LearningDomains.psed,
  'helping_parents': LearningDomains.psed,
};

/// Plays one "good habit" video and follows it with a tiny picture/word
/// quiz, then lets the child move on to the next habit.
class GoodHabitPlayerScreen extends StatefulWidget {
  const GoodHabitPlayerScreen({super.key, required this.initialIndex});

  final int initialIndex;

  @override
  State<GoodHabitPlayerScreen> createState() => _GoodHabitPlayerScreenState();
}

class _GoodHabitPlayerScreenState extends State<GoodHabitPlayerScreen> {
  late int _index;
  VideoPlayerController? _controller;
  int? _selectedOption;
  bool _answeredCorrectly = false;

  /// When the current habit started — reset per habit so the parent progress
  /// dashboard gets per-habit time spent (not the whole-session total).
  late DateTime _habitStartedAt;

  GoodHabitModel get _habit => goodHabits[_index];
  bool get _isLast => _index == goodHabits.length - 1;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _habitStartedAt = DateTime.now();
    _loadVideo();
  }

  void _loadVideo() {
    _controller?.dispose();
    final controller = VideoPlayerController.asset(_habit.videoPath.current);
    _controller = controller;
    controller
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        controller.play();
      })
      ..setLooping(false);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        if (controller.value.position >= controller.value.duration) {
          controller.seekTo(Duration.zero);
        }
        controller.play();
      }
    });
  }

  void _selectOption(int i) {
    if (_answeredCorrectly) return;
    setState(() {
      _selectedOption = i;
      _answeredCorrectly = i == _habit.correctIndex;
    });
    // A correct answer means the child grasped the habit — sync once to the
    // teacher dashboard under the habit's domain.
    if (_answeredCorrectly) {
      recordLearningCompletion(
        source: 'good_habits',
        gameActivityId: _habit.id,
        domainId: _habitDomains[_habit.id] ?? LearningDomains.psed,
        title: _habit.title.of(context),
        durationSeconds: DateTime.now().difference(_habitStartedAt).inSeconds,
      );
    }
  }

  void _goNext() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index += 1;
      _selectedOption = null;
      _answeredCorrectly = false;
    });
    _habitStartedAt = DateTime.now();
    _loadVideo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/background/bg_01.jpg',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.white.withValues(alpha: 0.4)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isLandscape =
                      constraints.maxWidth > constraints.maxHeight;
                  final videoCard = _VideoCard(
                    controller: _controller,
                    onTap: _togglePlay,
                  );
                  final quizCard = _QuizCard(
                    habit: _habit,
                    selectedOption: _selectedOption,
                    answeredCorrectly: _answeredCorrectly,
                    isLast: _isLast,
                    onSelect: _selectOption,
                    onNext: _goNext,
                  );

                  if (isLandscape) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TopBar(habit: _habit, index: _index),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 3, child: videoCard),
                              const SizedBox(width: 14),
                              Expanded(flex: 2, child: quizCard),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(habit: _habit, index: _index),
                      const SizedBox(height: 8),
                      videoCard,
                      const SizedBox(height: 14),
                      Expanded(child: quizCard),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Top bar: page badge + title pill + close button ───────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.habit, required this.index});

  final GoodHabitModel habit;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Page / lesson counter
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFD54F), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded,
                  color: Color(0xFFFFB300), size: 16),
              const SizedBox(width: 4),
              Text(
                '${index + 1} / ${goodHabits.length}',
                style: const TextStyle(
                  color: Color(0xFF5D4037),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),

        // Title pill
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F00),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8F00).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(habit.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habit.title.of(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Close button
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFCCBC), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Color(0xFFFF7043),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Video card ─────────────────────────────────────────────────────────────

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.controller, required this.onTap});

  final VideoPlayerController? controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    final ready = controller != null && controller.value.isInitialized;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: ready ? controller.value.aspectRatio : 16 / 9,
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                if (ready)
                  VideoPlayer(controller)
                else
                  const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFFF8F00),
                    ),
                  ),
                if (ready && !controller.value.isPlaying)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  ),
                if (ready)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: VideoProgressIndicator(
                      controller,
                      allowScrubbing: true,
                      padding: const EdgeInsets.all(6),
                      colors: const VideoProgressColors(
                        playedColor: Color(0xFFFF8F00),
                        bufferedColor: Colors.white38,
                        backgroundColor: Colors.white12,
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
}

// ─── Quiz card ──────────────────────────────────────────────────────────────

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.habit,
    required this.selectedOption,
    required this.answeredCorrectly,
    required this.isLast,
    required this.onSelect,
    required this.onNext,
  });

  final GoodHabitModel habit;
  final int? selectedOption;
  final bool answeredCorrectly;
  final bool isLast;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFE0B2), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              habit.storyIdea.of(context),
              style: const TextStyle(
                color: Color(0xFF6D4C41),
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.help_rounded,
                      color: Color(0xFFFF8F00), size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      habit.question.of(context),
                      style: const TextStyle(
                        color: Color(0xFF5D4037),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...List.generate(habit.options.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OptionButton(
                  text: habit.options[i].of(context),
                  state: _optionState(i),
                  onTap: () => onSelect(i),
                ),
              );
            }),
            if (answeredCorrectly) ...[
              const SizedBox(height: 6),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 26),
                  Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 26),
                  Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 26),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  AppLocalizations.of(context)!.correctAnswer,
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onNext,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D8B6F),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0D8B6F).withValues(alpha: 0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isLast
                            ? AppLocalizations.of(context)!.startOver
                            : AppLocalizations.of(context)!.nextHabit,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _OptionVisualState _optionState(int i) {
    if (selectedOption == null) return _OptionVisualState.idle;
    if (answeredCorrectly) {
      return i == habit.correctIndex
          ? _OptionVisualState.correct
          : _OptionVisualState.idle;
    }
    return i == selectedOption
        ? _OptionVisualState.wrong
        : _OptionVisualState.idle;
  }
}

enum _OptionVisualState { idle, correct, wrong }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _OptionVisualState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;
    IconData? icon;
    switch (state) {
      case _OptionVisualState.correct:
        bg = const Color(0xFFE8F5E9);
        border = const Color(0xFF66BB6A);
        fg = const Color(0xFF2E7D32);
        icon = Icons.check_circle_rounded;
        break;
      case _OptionVisualState.wrong:
        bg = const Color(0xFFFFEBEE);
        border = const Color(0xFFEF9A9A);
        fg = const Color(0xFFC62828);
        icon = Icons.refresh_rounded;
        break;
      case _OptionVisualState.idle:
        bg = const Color(0xFFFAFAFA);
        border = const Color(0xFFE0E0E0);
        fg = const Color(0xFF4E342E);
        icon = null;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            if (icon != null) Icon(icon, color: fg, size: 20),
          ],
        ),
      ),
    );
  }
}
