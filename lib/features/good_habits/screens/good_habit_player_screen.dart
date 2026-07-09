import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/services/learning_progress_service.dart';
import '../../../core/localization/localized_text.dart';
import '../../../l10n/app_localizations.dart';
import '../data/good_habits_data.dart';
import '../models/good_habit_model.dart';
import '../../../core/assets/app_assets.dart';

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
    final controller = AppAssets.videoController(_habit.videoPath.current);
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
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller != null && _controller!.value.isInitialized)
            GestureDetector(
              onTap: _togglePlay,
              child: Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
          
          if (_controller != null && !_controller!.value.isPlaying)
            Center(
              child: GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 64,
                  ),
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

