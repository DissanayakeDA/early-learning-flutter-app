import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';

import '../data/little_explorer_data.dart';
import '../models/explorer_activity.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';

enum _ActivityPhase { videoIntro, videoQuiz, mainActivity }

class ExplorerActivityPlayerScreen extends StatefulWidget {
  const ExplorerActivityPlayerScreen({
    required this.activity,
    required this.color,
    required this.activityIndex,
    required this.totalActivities,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;
  final int activityIndex;
  final int totalActivities;

  @override
  State<ExplorerActivityPlayerScreen> createState() =>
      _ExplorerActivityPlayerScreenState();
}

class _ExplorerActivityPlayerScreenState
    extends State<ExplorerActivityPlayerScreen> {
  bool _completed = false;
  bool _speaking = false;
  late _ActivityPhase _phase;
  late final FlutterTts _tts;

  @override
  void initState() {
    super.initState();
    _phase = widget.activity.videoPath != null
        ? _ActivityPhase.videoIntro
        : _ActivityPhase.mainActivity;
    _tts = FlutterTts();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      final available = await _tts.isLanguageAvailable('si-LK');
      await _tts.setLanguage(available ? 'si-LK' : 'si');
    } catch (_) {
      // Sinhala voice not available on this device — speak() will use
      // whatever the platform default is.
    }
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  Future<void> _toggleSpeak() async {
    if (_speaking) {
      await _tts.stop();
      if (mounted) setState(() => _speaking = false);
    } else {
      setState(() => _speaking = true);
      await _tts.speak(widget.activity.prompt);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _onVideoFinished() {
    final questions = widget.activity.data['videoQuestions'] as List?;
    setState(() {
      _phase = (questions != null && questions.isNotEmpty)
          ? _ActivityPhase.videoQuiz
          : _ActivityPhase.mainActivity;
    });
  }

  void _onQuizDone() => setState(() => _phase = _ActivityPhase.mainActivity);

  @override
  Widget build(BuildContext context) {
    if (_phase == _ActivityPhase.videoIntro) {
      return _VideoIntroScreen(
        videoPath: widget.activity.videoPath!,
        title: widget.activity.title,
        color: widget.color,
        onFinished: _onVideoFinished,
      );
    }

    if (_phase == _ActivityPhase.videoQuiz) {
      return _VideoQuizScreen(
        questions: List<Map<String, dynamic>>.from(
            widget.activity.data['videoQuestions']),
        color: widget.color,
        onDone: _onQuizDone,
      );
    }

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      body: ExplorerBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _ExplorerTopBar(
                    activity: widget.activity,
                    color: widget.color,
                    activityIndex: widget.activityIndex,
                    totalActivities: widget.totalActivities,
                    stars: totalExplorerStars,
                    speaking: _speaking,
                    onBack: () => Navigator.of(context).pop(),
                    onSpeak: _toggleSpeak,
                  ),
                  Expanded(child: _activityBody()),
                  if (!isLandscape)
                    _ExplorerMascotBar(
                      text: widget.activity.prompt,
                      color: widget.color,
                    ),
                ],
              ),
            ),
            if (_completed) _CompletionOverlay(onClose: _finish),
          ],
        ),
      ),
    );
  }

  Widget _activityBody() {
    switch (widget.activity.type) {
      case ExplorerActivityType.predictionExperiment:
        return _PredictionExperiment(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.sorting:
        return _SortingActivity(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.observationJournal:
        return _ObservationJournal(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.communityMatch:
        return _CommunityMatch(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.steamChallenge:
        return _SteamChallenge(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.ecoMission:
        return _EcoMission(
          data: widget.activity.data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
    }
  }

  void _showCompleted() {
    setState(() => _completed = true);
  }

  void _finish() {
    widget.activity.isCompleted = true;
    Navigator.of(context).pop();
  }
}

// ─── Video intro screen ───────────────────────────────────────────────────────

class _VideoIntroScreen extends StatefulWidget {
  const _VideoIntroScreen({
    required this.videoPath,
    required this.title,
    required this.color,
    required this.onFinished,
  });

  final String videoPath;
  final String title;
  final Color color;
  final VoidCallback onFinished;

  @override
  State<_VideoIntroScreen> createState() => _VideoIntroScreenState();
}

class _VideoIntroScreenState extends State<_VideoIntroScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initFuture;
  bool _videoEnded = false;
  bool _showTapIcon = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath);
    _initFuture = _controller.initialize().then((_) {
      _controller.addListener(_onUpdate);
      if (mounted) {
        setState(() {});
        _controller.play();
      }
    });
  }

  void _onUpdate() {
    if (!mounted) return;
    final v = _controller.value;
    if (!_videoEnded &&
        v.duration > Duration.zero &&
        v.position >= v.duration - const Duration(milliseconds: 200)) {
      setState(() => _videoEnded = true);
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    _controller.value.isPlaying ? _controller.pause() : _controller.play();
    setState(() => _showTapIcon = true);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _showTapIcon = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = _controller.value;
    final initialized = v.isInitialized;
    final progress = initialized && v.duration > Duration.zero
        ? (v.position.inMilliseconds / v.duration.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Full-screen video ──────────────────────────────────────────────
          FutureBuilder<void>(
            future: _initFuture,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return Center(
                    child: CircularProgressIndicator(color: widget.color));
              }
              if (snap.hasError || !initialized) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.white54, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'වීඩියෝව load වුණේ නෑ\n${snap.error ?? ''}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }
              return GestureDetector(
                onTap: _videoEnded ? null : _togglePlay,
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: v.size.width,
                      height: v.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                ),
              );
            },
          ),

          // ── Brief tap icon (fade-out) ──────────────────────────────────────
          if (_showTapIcon)
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
            ),

          // ── Thin progress bar at bottom edge ──────────────────────────────
          if (initialized && !_videoEnded)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              ),
            ),

          // ── Small back button – top left ───────────────────────────────────
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
          ),

          // ── Forward button – appears only after video ends ─────────────────
          if (_videoEnded)
            Center(
              child: GestureDetector(
                onTap: widget.onFinished,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.55),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ඉදිරියට යමු',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 26),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Video quiz screen ────────────────────────────────────────────────────────

class _VideoQuizScreen extends StatefulWidget {
  const _VideoQuizScreen({
    required this.questions,
    required this.color,
    required this.onDone,
  });

  final List<Map<String, dynamic>> questions;
  final Color color;
  final VoidCallback onDone;

  @override
  State<_VideoQuizScreen> createState() => _VideoQuizScreenState();
}

class _VideoQuizScreenState extends State<_VideoQuizScreen> {
  int _index = 0;
  bool? _correct;
  bool _advancing = false;

  void _onChoice(bool correct) {
    if (_advancing) return;
    setState(() => _correct = correct);
    if (correct) {
      _advancing = true;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        if (_index < widget.questions.length - 1) {
          setState(() {
            _index++;
            _correct = null;
            _advancing = false;
          });
        } else {
          widget.onDone();
        }
      });
    } else {
      // Wrong: show red feedback briefly, then unlock so kid can retry
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _correct = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_index];
    final options = List<Map<String, dynamic>>.from(q['options'] as List);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: ExplorerTitlePill(
          text: 'වීඩියෝ ප්‍රශ්නය ${_index + 1}/${widget.questions.length}',
          color: widget.color,
          decoration: '🎬',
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
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight - 8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // question bubble
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: widget.color.withValues(alpha: 0.30),
                          width: 2),
                    ),
                    child: Text(
                      q['question'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: widget.color,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // answer buttons
                  Row(
                    children: options.map((opt) {
                      final isCorrect = opt['correct'] as bool;
                      final wasAnswered = _correct != null;
                      Color bg = Colors.white;
                      Color border = Colors.grey.shade300;
                      if (wasAnswered && isCorrect) {
                        bg = Colors.green.shade50;
                        border = Colors.green;
                      } else if (wasAnswered &&
                          !isCorrect &&
                          _correct == false) {
                        bg = Colors.red.shade50;
                        border = Colors.red.shade300;
                      }
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: GestureDetector(
                            onTap:
                                wasAnswered ? null : () => _onChoice(isCorrect),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: border, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(opt['emoji'] as String,
                                      style: const TextStyle(fontSize: 44)),
                                  const SizedBox(height: 8),
                                  Text(
                                    opt['label'] as String,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  // feedback
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _correct == null
                        ? const SizedBox(height: 44, key: ValueKey('empty'))
                        : Container(
                            key: ValueKey(_correct),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: _correct!
                                  ? Colors.green.shade50
                                  : Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _correct!
                                    ? Colors.green
                                    : Colors.orange.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              _correct!
                                  ? '🌟 නියමයි! හරියටම හිතුවා!'
                                  : '🙈 ඕකෙ නෙවෙයි... නැවත උත්සාහ කරමු!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: _correct!
                                    ? Colors.green.shade700
                                    : Colors.orange.shade700,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),
                  // progress dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.questions.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: i == _index ? 22 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color:
                              i <= _index ? widget.color : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Header card: back button, activity title, stars badge, progress pill
/// and an audio button that reads the activity prompt aloud.
class _ExplorerTopBar extends StatelessWidget {
  const _ExplorerTopBar({
    required this.activity,
    required this.color,
    required this.activityIndex,
    required this.totalActivities,
    required this.stars,
    required this.speaking,
    required this.onBack,
    required this.onSpeak,
  });

  final ExplorerActivity activity;
  final Color color;
  final int activityIndex;
  final int totalActivities;
  final int stars;
  final bool speaking;
  final VoidCallback onBack;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              activity.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${activityIndex + 1}/$totalActivities',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSpeak,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: speaking ? const Color(0xFFFF8F00) : color,
                shape: BoxShape.circle,
              ),
              child: Icon(
                speaking ? Icons.pause_rounded : Icons.volume_up_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ExplorerStarsBadge(stars: stars),
        ],
      ),
    );
  }
}

/// Bottom bar: bunny mascot with a speech bubble showing the activity prompt.
class _ExplorerMascotBar extends StatelessWidget {
  const _ExplorerMascotBar({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/math-func/bunny-smile.png',
            width: 50,
            height: 50,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                const Text('🐰', style: TextStyle(fontSize: 40)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF33433C),
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictionExperiment extends StatefulWidget {
  const _PredictionExperiment({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_PredictionExperiment> createState() => _PredictionExperimentState();
}

class _PredictionExperimentState extends State<_PredictionExperiment> {
  int _index = 0;
  String? _prediction;
  String? _observed;
  final List<String> _evidence = [];

  @override
  Widget build(BuildContext context) {
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    final object = objects[_index];
    final done = _evidence.length == objects.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;
        final cardDecoration = BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        );

        final cardChild = compact
            // ── Landscape: emoji+name left | choices right ──────────────────
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: Text(
                            object['emoji'],
                            key: ValueKey(object['name']),
                            style: const TextStyle(fontSize: 52),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          object['name'],
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ChoiceRow(
                          title: widget.data['predictionQuestion'],
                          selected: _prediction,
                          color: widget.color,
                          onSelected: (v) => setState(() => _prediction = v),
                        ),
                        const SizedBox(height: 10),
                        _ChoiceRow(
                          title: widget.data['resultQuestion'],
                          selected: _observed,
                          color: widget.color,
                          onSelected: _prediction == null
                              ? null
                              : (v) => setState(() => _observed = v),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            // ── Portrait: original vertical layout ──────────────────────────
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(object['emoji'], style: const TextStyle(fontSize: 78)),
                  const SizedBox(height: 10),
                  Text(
                    object['name'],
                    style: const TextStyle(
                        fontSize: 25, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 20),
                  _ChoiceRow(
                    title: widget.data['predictionQuestion'],
                    selected: _prediction,
                    color: widget.color,
                    onSelected: (v) => setState(() => _prediction = v),
                  ),
                  const SizedBox(height: 14),
                  _ChoiceRow(
                    title: widget.data['resultQuestion'],
                    selected: _observed,
                    color: widget.color,
                    onSelected: _prediction == null
                        ? null
                        : (v) => setState(() => _observed = v),
                  ),
                ],
              );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    key: ValueKey(object['name']),
                    constraints: const BoxConstraints(maxWidth: 560),
                    padding: EdgeInsets.all(compact ? 14 : 22),
                    decoration: cardDecoration,
                    child: cardChild,
                  ),
                ),
              ),
              _PrimaryButton(
                color: widget.color,
                label: done ? 'සාක්ෂි සුරකින්න' : 'ඊළඟ පරීක්ෂණය',
                enabled: _prediction != null && _observed != null,
                onTap: () {
                  _evidence.add('${object['name']}: $_prediction → $_observed');
                  if (_index == objects.length - 1) {
                    widget.onCompleted();
                  } else {
                    setState(() {
                      _index++;
                      _prediction = null;
                      _observed = null;
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.title,
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final String title;
  final String? selected;
  final Color color;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PillChoice(
                label: 'පාවෙයි',
                emoji: '🛟',
                selected: selected == 'පාවෙයි',
                color: color,
                onTap: onSelected == null ? null : () => onSelected!('පාවෙයි'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PillChoice(
                label: 'ගිලෙයි',
                emoji: '⬇️',
                selected: selected == 'ගිලෙයි',
                color: color,
                onTap: onSelected == null ? null : () => onSelected!('ගිලෙයි'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shown before a drag-and-drop sorting activity starts. Plays a looping
/// animation of one example item being dragged into its matching zone so
/// kids understand what they need to do before they try it themselves.
class _DragDropPracticeDemo extends StatefulWidget {
  const _DragDropPracticeDemo({
    required this.color,
    required this.item,
    required this.category,
    required this.onContinue,
  });

  final Color color;
  final Map<String, dynamic> item;
  final Map<String, dynamic> category;
  final VoidCallback onContinue;

  @override
  State<_DragDropPracticeDemo> createState() => _DragDropPracticeDemoState();
}

class _DragDropPracticeDemoState extends State<_DragDropPracticeDemo>
    with SingleTickerProviderStateMixin {
  static const _start = Alignment(-0.65, 0.4);
  static const _end = Alignment(0.65, -0.35);

  late final AnimationController _controller;
  late final Animation<Alignment> _itemAlign;
  late final Animation<double> _scale;
  late final Animation<double> _zoneHighlight;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _itemAlign = AlignmentTween(begin: _start, end: _end).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeInOut),
      ),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 75),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.0), weight: 25),
    ]).animate(_controller);
    _zoneHighlight = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
    );
    _loop();
  }

  Future<void> _loop() async {
    while (!_disposed) {
      await _controller.forward(from: 0);
      if (_disposed) return;
      await Future.delayed(const Duration(milliseconds: 700));
      if (_disposed) return;
      await _controller.reverse();
      if (_disposed) return;
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: widget.color.withValues(alpha: 0.30), width: 2),
            ),
            child: const Text(
              'මෙන්න මේ විදිහට ඇඟිල්ලෙන් අල්ලගෙන, ඇදගෙන, හරි තැනට දාන්න! 👆',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w900, height: 1.3),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: _end,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            Colors.white,
                            widget.color.withValues(alpha: 0.20),
                            _zoneHighlight.value,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: widget.color, width: 3),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(widget.category['icon'],
                                style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 4),
                            Text(
                              widget.category['name'],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: widget.color,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: _itemAlign.value,
                      child: Transform.scale(
                        scale: _scale.value,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: widget.color.withValues(alpha: 0.25),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.10),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(widget.item['emoji'],
                                      style: const TextStyle(fontSize: 36)),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.item['name'],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: -10,
                              bottom: -10,
                              child: Icon(Icons.touch_app_rounded,
                                  color: widget.color, size: 34),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          _PrimaryButton(
            color: widget.color,
            label: 'තේරුණා! දැන් මං කරන්නම් 🚀',
            enabled: true,
            onTap: widget.onContinue,
          ),
        ],
      ),
    );
  }
}

class _SortingActivity extends StatefulWidget {
  const _SortingActivity({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_SortingActivity> createState() => _SortingActivityState();
}

class _SortingActivityState extends State<_SortingActivity> {
  late final List<Map<String, dynamic>> _items =
      List<Map<String, dynamic>>.from(widget.data['items'])..shuffle();
  late final List<Map<String, dynamic>> _categories =
      List<Map<String, dynamic>>.from(widget.data['categories']);
  final Set<int> _sorted = {};
  String? _feedback;
  bool _showingPractice = true;

  @override
  Widget build(BuildContext context) {
    if (_showingPractice) {
      final demoItem = _items.first;
      final demoCategory = _categories.firstWhere(
        (category) => category['id'] == demoItem['category'],
        orElse: () => _categories.first,
      );
      return _DragDropPracticeDemo(
        color: widget.color,
        item: demoItem,
        category: demoCategory,
        onContinue: () => setState(() => _showingPractice = false),
      );
    }

    final currentIndex =
        List<int>.generate(_items.length, (index) => index).firstWhere(
      (index) => !_sorted.contains(index),
      orElse: () => -1,
    );
    final current = currentIndex == -1 ? null : _items[currentIndex];

    // Builds a single DragTarget zone card (used in both layouts)
    Widget buildZone(Map<String, dynamic> category) {
      return Expanded(
        child: DragTarget<Map<String, dynamic>>(
          onWillAcceptWithDetails: (_) => true,
          onAcceptWithDetails: (details) {
            final item = details.data;
            if (item['category'] == category['id']) {
              setState(() {
                _sorted.add(item['_index'] as int);
                _feedback = 'නියමයි! ${item['name']} හරි තැනට ගියා.';
              });
              if (_sorted.length == _items.length) {
                Future.delayed(
                    const Duration(milliseconds: 600), widget.onCompleted);
              }
            } else {
              setState(() {
                _feedback = 'තව ටිකක් හිතමු. ${item['name']} වෙන තැනකට යයි.';
              });
            }
          },
          builder: (context, candidate, rejected) {
            return Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: candidate.isEmpty
                    ? Colors.white
                    : widget.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color:
                      candidate.isEmpty ? Colors.grey.shade300 : widget.color,
                  width: 3,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(category['icon'], style: const TextStyle(fontSize: 38)),
                  const SizedBox(height: 6),
                  Text(
                    category['name'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: widget.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    final draggableChild = current == null
        ? const Text('සියල්ල වර්ග කර අවසන්! 🌟',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900))
        : Draggable<Map<String, dynamic>>(
            data: {...current, '_index': currentIndex},
            feedback: Material(
              color: Colors.transparent,
              child: _ObjectCard(item: current, color: widget.color),
            ),
            childWhenDragging: Opacity(
              opacity: 0.3,
              child: _ObjectCard(item: current, color: widget.color),
            ),
            child: _ObjectCard(item: current, color: widget.color),
          );

    final instructionBar = Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _feedback ?? widget.data['instruction'],
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;

        if (compact) {
          // ── Landscape: draggable LEFT | drop zones RIGHT (stacked) ────────
          return Column(
            children: [
              instructionBar,
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: Center(child: draggableChild)),
                    Expanded(
                      child: Column(
                        children: _categories.map(buildZone).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        // ── Portrait: original vertical layout ────────────────────────────
        final dropH = (constraints.maxHeight * 0.44).clamp(130.0, 215.0);
        return Column(
          children: [
            instructionBar,
            Expanded(child: Center(child: draggableChild)),
            SizedBox(
              height: dropH,
              child: Row(
                children: _categories.map(buildZone).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ObservationJournal extends StatefulWidget {
  const _ObservationJournal({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_ObservationJournal> createState() => _ObservationJournalState();
}

class _ObservationJournalState extends State<_ObservationJournal> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final options = List<Map<String, dynamic>>.from(widget.data['options']);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.data['question'],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GridView.count(
              crossAxisCount:
                  MediaQuery.of(context).orientation == Orientation.landscape
                      ? 4
                      : 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: options.map((option) {
                final selected = _selected == option['label'];
                return _PillChoice(
                  label: option['label'],
                  emoji: option['emoji'],
                  selected: selected,
                  color: widget.color,
                  onTap: () => setState(() => _selected = option['label']),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'දිනපොත: ${widget.data['reflection']}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            color: widget.color,
            label: 'නිරීක්ෂණය සුරකින්න',
            enabled: _selected != null,
            onTap: widget.onCompleted,
          ),
        ],
      ),
    );
  }
}

class _CommunityMatch extends StatefulWidget {
  const _CommunityMatch({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_CommunityMatch> createState() => _CommunityMatchState();
}

class _CommunityMatchState extends State<_CommunityMatch> {
  int _index = 0;
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final pairs = List<Map<String, dynamic>>.from(widget.data['pairs']);
    final pair = pairs[_index];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: _ObjectCard(
                item: {'emoji': pair['emoji'], 'name': pair['helper']},
                color: widget.color,
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: pairs.map((candidate) {
              return SizedBox(
                width: 170,
                child: _PillChoice(
                  label: candidate['place'],
                  emoji: candidate['placeEmoji'],
                  selected: _selected == candidate['place'],
                  color: widget.color,
                  onTap: () => setState(() => _selected = candidate['place']),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _PrimaryButton(
            color: widget.color,
            label: _index == pairs.length - 1 ? 'සුරකින්න' : 'ඊළඟ',
            enabled: _selected != null,
            onTap: () {
              if (_selected == pair['place']) {
                if (_index == pairs.length - 1) {
                  widget.onCompleted();
                } else {
                  setState(() {
                    _index++;
                    _selected = null;
                  });
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('නැවත උත්සාහ කරමු.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

/// A STEAM challenge walks the kid through it one screen at a time —
/// materials as icon cards, then one big-icon step at a time, then a
/// "share" card — so there's never a wall of text to read.
class _SteamChallenge extends StatefulWidget {
  const _SteamChallenge({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_SteamChallenge> createState() => _SteamChallengeState();
}

class _SteamChallengeState extends State<_SteamChallenge> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final materials =
        List<Map<String, dynamic>>.from(widget.data['materials']);
    final steps = List<Map<String, dynamic>>.from(widget.data['steps']);
    final share = Map<String, dynamic>.from(widget.data['share']);
    final lastPage = steps.length + 1; // 0 = materials, last = share

    Widget body;
    if (_page == 0) {
      body = _MaterialsPage(materials: materials, color: widget.color);
    } else if (_page <= steps.length) {
      body = _StepPage(
        step: steps[_page - 1],
        index: _page,
        total: steps.length,
        color: widget.color,
      );
    } else {
      body = _SharePage(share: share, color: widget.color);
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: KeyedSubtree(key: ValueKey(_page), child: body),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(lastPage + 1, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _page ? 20 : 9,
                height: 9,
                decoration: BoxDecoration(
                  color:
                      i <= _page ? widget.color : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          _PrimaryButton(
            color: widget.color,
            label: _page == lastPage ? 'අභියෝගය සම්පූර්ණයි' : 'ඊළඟ',
            enabled: true,
            onTap: () {
              if (_page == lastPage) {
                widget.onCompleted();
              } else {
                setState(() => _page++);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// "What you need" — a row of big icon cards, one per material.
class _MaterialsPage extends StatelessWidget {
  const _MaterialsPage({required this.materials, required this.color});

  final List<Map<String, dynamic>> materials;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🧰', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 8),
        const Text(
          'අවශ්‍ය දේ',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: materials.map((item) {
            return Container(
              width: 110,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.22), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item['emoji'], style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  Text(
                    item['label'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// One STEAM step at a time: a big emoji, a step counter pill and a
/// short instruction (a few words, not a sentence).
class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.step,
    required this.index,
    required this.total,
    required this.color,
  });

  final Map<String, dynamic> step;
  final int index;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'පියවර $index/$total',
                style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13),
              ),
            ),
            const SizedBox(height: 18),
            Text(step['emoji'], style: const TextStyle(fontSize: 72)),
            const SizedBox(height: 18),
            Text(
              step['text'],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

/// Final "tell someone about it" card.
class _SharePage extends StatelessWidget {
  const _SharePage({required this.share, required this.color});

  final Map<String, dynamic> share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(share['emoji'], style: const TextStyle(fontSize: 72)),
            const SizedBox(height: 18),
            Text(
              share['text'],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

class _EcoMission extends StatefulWidget {
  const _EcoMission({
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_EcoMission> createState() => _EcoMissionState();
}

class _EcoMissionState extends State<_EcoMission> {
  final Set<String> _selectedUnsafe = {};

  @override
  Widget build(BuildContext context) {
    final choices = List<Map<String, dynamic>>.from(widget.data['choices']);
    final unsafeLabels = choices
        .where((choice) => choice['safe'] == false)
        .map<String>((choice) => choice['label'])
        .toSet();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            widget.data['mission'],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount:
                  MediaQuery.of(context).orientation == Orientation.landscape
                      ? 4
                      : 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: choices.map((choice) {
                final selected = _selectedUnsafe.contains(choice['label']);
                return _PillChoice(
                  label: choice['label'],
                  emoji: choice['emoji'],
                  selected: selected,
                  color: widget.color,
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedUnsafe.remove(choice['label']);
                      } else {
                        _selectedUnsafe.add(choice['label']);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          Text(
            'පොරොන්දුව: ${widget.data['promise']}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            color: widget.color,
            label: 'පරිසර මෙහෙයුම සුරකින්න',
            enabled: _selectedUnsafe.containsAll(unsafeLabels),
            onTap: widget.onCompleted,
          ),
        ],
      ),
    );
  }
}

class _ObjectCard extends StatelessWidget {
  const _ObjectCard({required this.item, required this.color});

  final Map<String, dynamic> item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: color.withValues(alpha: 0.22), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item['emoji'], style: const TextStyle(fontSize: 50)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              item['name'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                decoration: TextDecoration.none,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillChoice extends StatelessWidget {
  const _PillChoice({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 3 : 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? color : Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.color,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        child: Text(label),
      ),
    );
  }
}

class _CompletionOverlay extends StatelessWidget {
  const _CompletionOverlay({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.28),
        child: Center(
          child: Container(
            width: 310,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/baby_proud.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Text('🌟', style: TextStyle(fontSize: 70)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'ගවේෂණ සාක්ෂි සුරැකුණා!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                const Text(
                  'නිරීක්ෂණය, අනුමානය සහ ක්‍රියාවලිය ප්‍රගතියට එක් වුණා.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF5D6F68),
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                _PrimaryButton(
                  color: const Color(0xFF1B7F5A),
                  label: 'හරි',
                  enabled: true,
                  onTap: onClose,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
