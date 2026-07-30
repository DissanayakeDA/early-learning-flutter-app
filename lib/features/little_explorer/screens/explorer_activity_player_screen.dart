import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/services/learning_progress_service.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/utils/tamil_tts.dart';
import '../data/little_explorer_data.dart';
import '../data/seed_diary_api_service.dart';
import '../data/seed_diary_observation_model.dart';
import '../../auth/data/services/auth_service.dart';
import '../models/explorer_activity.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import 'animal_exploration_screen.dart';
import 'seed_diary/seed_diary_calendar_screen.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/audio/media_focus.dart';
import '../../../core/widgets/drag_drop_teaching_demo.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../../../core/widgets/video_controls.dart';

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
  int _videoIndex = 0;
  int _quizInitialIndex = 0;
  bool _videoQuizCompleted = false;
  bool _introAudioPlayed = false;

  /// True while the main-activity intro narration (title + prompt) is still
  /// playing. The activity's interactive content is pointer-locked until
  /// this clears, so impatient taps can't skip past the instructions.
  bool _activityLocked = true;

  /// When the child opened this activity — used to report time spent to the
  /// parent progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();
  late _ActivityPhase _phase;
  final _animalKey = GlobalKey<AnimalExplorationActivityState>();

  void _setLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _setPortrait() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  /// Quiz/main-activity phases already build orientation-aware layouts (see
  /// the `isLandscape` checks throughout this file), so — unlike the
  /// full-bleed intro video, which is locked to landscape — they let the
  /// child rotate the device freely and just respond to whichever way it
  /// ends up.
  void _setFreeRotation() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  @override
  void initState() {
    super.initState();
    _phase = widget.activity.videoPaths.isNotEmpty
        ? _ActivityPhase.videoIntro
        : _ActivityPhase.mainActivity;
    if (_phase == _ActivityPhase.videoIntro) {
      _setLandscape();
    } else {
      _setFreeRotation();
      _scheduleIntroAudio();
    }
  }

  void _scheduleIntroAudio() {
    if (_introAudioPlayed) return;
    _introAudioPlayed = true;
    final lang = AppLanguageScope.code;

    Future<void> playIntro() async {
      if (lang == 'si') {
        final paths = widget.activity.siIntroAudio;
        if (paths.isNotEmpty) {
          await _ExplorerAudio.playSequence(paths);
        }
        return;
      }
      // Tamil/English: TTS only — no recorded voice-over fallback.
      final sentences = lang == 'ta'
          ? [widget.activity.title.ta, widget.activity.prompt.ta]
          : [widget.activity.title.en, widget.activity.prompt.en];
      final texts =
          sentences.whereType<String>().where((s) => s.isNotEmpty).toList();
      if (texts.isEmpty) return;
      if (lang == 'ta') {
        for (final text in texts) {
          await TamilTts.speakAndWait(text);
        }
      } else {
        await _ExplorerAudio.speakEnglishSequence(texts);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // A missing/broken audio asset must never leave the activity locked
      // forever — cap how long we'll wait for the intro narration.
      try {
        await playIntro().timeout(const Duration(seconds: 20));
      } catch (_) {}
      if (mounted) setState(() => _activityLocked = false);
    });
  }

  @override
  void dispose() {
    unawaited(_ExplorerAudio.stopAll());
    // Restore portrait when returning to the (portrait-locked) zone list.
    _setPortrait();
    super.dispose();
  }

  void _onVideoFinished() {
    final videos = widget.activity.videoPaths;
    if (_videoIndex < videos.length - 1) {
      setState(() => _videoIndex++);
      return;
    }
    _setFreeRotation();
    final questions = widget.activity.data['videoQuestions'] as List?;
    final nextPhase = (questions != null && questions.isNotEmpty)
        ? _ActivityPhase.videoQuiz
        : _ActivityPhase.mainActivity;
    setState(() {
      _phase = nextPhase;
      if (nextPhase == _ActivityPhase.videoQuiz) _quizInitialIndex = 0;
    });
    if (nextPhase == _ActivityPhase.mainActivity) _scheduleIntroAudio();
  }

  void _onQuizDone() {
    setState(() => _videoQuizCompleted = true);
  }

  void _continueAfterVideoQuiz() {
    setState(() {
      _videoQuizCompleted = false;
      _phase = _ActivityPhase.mainActivity;
    });
    _scheduleIntroAudio();
  }

  void _handleBack() {
    unawaited(_ExplorerAudio.stopAll());
    final videos = widget.activity.videoPaths;
    if (_phase == _ActivityPhase.videoIntro) {
      if (_videoIndex > 0) {
        setState(() => _videoIndex--);
      } else {
        Navigator.of(context).pop();
      }
      return;
    }

    if (_phase == _ActivityPhase.videoQuiz) {
      _setLandscape();
      setState(() {
        _phase = _ActivityPhase.videoIntro;
        _videoIndex = videos.length - 1;
      });
      return;
    }

    if (videos.isNotEmpty) {
      final questions = widget.activity.data['videoQuestions'] as List?;
      setState(() {
        _phase = questions != null && questions.isNotEmpty
            ? _ActivityPhase.videoQuiz
            : _ActivityPhase.videoIntro;
        _videoIndex = videos.length - 1;
        if (_phase == _ActivityPhase.videoQuiz) {
          _quizInitialIndex = questions!.length - 1;
        }
      });
      if (_phase == _ActivityPhase.videoIntro) _setLandscape();
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = resolveLocalizedData(widget.activity.data, context)
        as Map<String, dynamic>;

    if (_phase == _ActivityPhase.videoIntro) {
      final videos = widget.activity.videoPaths;
      final langCode = AppLanguageScope.code;
      final voiceOvers =
          langCode == 'si' ? null : widget.activity.voiceOverPaths[langCode];
      final voiceOver = (voiceOvers != null && _videoIndex < voiceOvers.length)
          ? voiceOvers[_videoIndex]
          : null;
      final narrations = (langCode == 'ta' || langCode == 'en')
          ? widget.activity.videoNarrationScripts[langCode]
          : null;
      final narrationText =
          (narrations != null && _videoIndex < narrations.length)
              ? narrations[_videoIndex]
              : null;
      return _VideoIntroScreen(
        key: ValueKey(_videoIndex),
        videoPath: videos[_videoIndex],
        voiceOverPath: voiceOver,
        narrationText: narrationText,
        title: widget.activity.title.of(context),
        color: widget.color,
        stepIndex: _videoIndex,
        stepCount: videos.length,
        onFinished: _onVideoFinished,
        onBack: _handleBack,
      );
    }

    if (_phase == _ActivityPhase.videoQuiz) {
      return Stack(
        children: [
          _VideoQuizScreen(
            questions:
                List<Map<String, dynamic>>.from(resolved['videoQuestions']),
            initialIndex: _quizInitialIndex,
            audioPaths: _videoQuestionAudioPaths(widget.activity),
            color: widget.color,
            onDone: _onQuizDone,
            onBack: _handleBack,
          ),
          if (_videoQuizCompleted)
            _VideoQuizCompletionOverlay(
              color: widget.color,
              onContinue: _continueAfterVideoQuiz,
            ),
        ],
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
                    onBack: _handleBack,
                  ),
                  Expanded(
                    // Blocks every tap until the instruction narration
                    // finishes — deliberately no visible overlay (no dimming,
                    // no icon): the screen looks completely normal, it just
                    // doesn't respond to touch yet.
                    child: AbsorbPointer(
                      absorbing: _activityLocked,
                      child: _activityBody(resolved),
                    ),
                  ),
                  if (!isLandscape &&
                      widget.activity.type !=
                          ExplorerActivityType.observationJournal &&
                      widget.activity.type !=
                          ExplorerActivityType.predictionExperiment &&
                      widget.activity.type !=
                          ExplorerActivityType.steamChallenge)
                    _ExplorerMascotBar(
                      text: widget.activity.prompt.of(context),
                      color: widget.color,
                    ),
                ],
              ),
            ),
            if (_completed)
              _CompletionOverlay(
                title: widget.activity.title.of(context),
                color: widget.color,
                onClose: _finish,
              ),
          ],
        ),
      ),
    );
  }

  Widget _activityBody(Map<String, dynamic> data) {
    switch (widget.activity.type) {
      case ExplorerActivityType.predictionExperiment:
        return _PredictionExperiment(
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.sorting:
        return _SortingActivity(
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
          titleText: widget.activity.title.current,
          promptText: widget.activity.prompt.current,
          activityId: widget.activity.id,
        );
      case ExplorerActivityType.observationJournal:
        return _ObservationJournal(
          activity: widget.activity,
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.communityMatch:
        return _CommunityMatch(
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.steamChallenge:
        return _SteamChallenge(
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.ecoMission:
        return _EcoMission(
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
        );
      case ExplorerActivityType.animalExploration:
        return AnimalExplorationActivity(
          key: _animalKey,
          data: data,
          color: widget.color,
          onCompleted: _showCompleted,
          promptText: widget.activity.prompt.current,
        );
    }
  }

  void _showCompleted() {
    setState(() => _completed = true);
    final lang = AppLanguageScope.code;
    if (lang == 'si') {
      _ExplorerAudio.playItemAudio(
        'assets/audio/little_explorer/sinhala/ui_strings/well_done.mp3',
      );
    } else {
      _ExplorerAudio.speak(
          lang == 'ta' ? _Ui.evidenceBody.ta : _Ui.evidenceBody.en);
    }
  }

  List<List<String>> _videoQuestionAudioPaths(ExplorerActivity activity) {
    if (AppLanguageScope.code != 'si') return const [];
    final paths = activity.data['videoQuestionAudioPaths'];
    if (paths is! List) return const [];
    return paths
        .map((entry) {
          if (entry is String) return [entry];
          if (entry is List) {
            return entry.whereType<String>().toList(growable: false);
          }
          return <String>[];
        })
        .where((entry) => entry.isNotEmpty)
        .toList(growable: false);
  }

  void _finish() {
    widget.activity.isCompleted = true;
    saveExplorerProgress();
    // Sub-area "Inquiring Mind" rolls up to Inquiry; everything else to
    // Understanding the World (matches the backend tracked-activity catalog).
    final domainId = widget.activity.subArea == 'Inquiring Mind'
        ? LearningDomains.inquiry
        : LearningDomains.understandingWorld;
    recordLearningCompletion(
      source: 'little_explorer',
      gameActivityId: widget.activity.id,
      domainId: domainId,
      title: widget.activity.title.of(context),
      durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
    );
    Navigator.of(context).pop();
  }
}

// Video intro screen

class _VideoIntroScreen extends StatefulWidget {
  const _VideoIntroScreen({
    required this.videoPath,
    required this.title,
    required this.color,
    required this.stepIndex,
    required this.stepCount,
    required this.onFinished,
    required this.onBack,
    this.voiceOverPath,
    this.narrationText,
    super.key,
  });

  final String videoPath;
  final String? voiceOverPath;

  /// Tamil/English text to read aloud with TTS instead of [voiceOverPath],
  /// used when the video's baked-in (Sinhala) audio is muted and no
  /// recorded narration exists in the active language. Takes priority over
  /// [voiceOverPath] when present.
  final String? narrationText;
  final String title;
  final Color color;

  /// Position of this video within the activity's video sequence (0-based).
  final int stepIndex;

  /// Total number of videos in the activity's video sequence.
  final int stepCount;
  final VoidCallback onFinished;
  final VoidCallback onBack;

  @override
  State<_VideoIntroScreen> createState() => _VideoIntroScreenState();
}

class _VideoIntroScreenState extends State<_VideoIntroScreen>
    with SingleTickerProviderStateMixin {
  late VideoPlayerController _controller;
  late Future<void> _initFuture;
  late final AnimationController _nextBlinkController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..repeat(reverse: true);
  bool _videoEnded = false;
  bool _replayInProgress = false;
  bool _showTapIcon = false;
  bool _leavingVideo = false;
  AudioPlayer? _voiceOverPlayer;

  @override
  void initState() {
    super.initState();
    _controller = AppAssets.videoController(widget.videoPath);
    _initFuture = _controller.initialize().then((_) {
      _controller.addListener(_onUpdate);
      if (AppLanguageScope.code != 'si') {
        _controller.setVolume(0);
      }
      if (mounted) {
        setState(() {});
        _controller.play();
        if (widget.narrationText != null) {
          _playNarration();
        } else {
          _playVoiceOver();
        }
      }
    });
  }

  Future<void> _playNarration() async {
    final text = widget.narrationText;
    if (text == null || text.isEmpty) return;
    switch (AppLanguageScope.code) {
      case 'ta':
        await TamilTts.speak(text);
      case 'en':
        await EnglishTts.speak(text);
    }
  }

  Future<void> _playVoiceOver() async {
    final path = widget.voiceOverPath;
    if (path == null) return;
    _voiceOverPlayer = AudioPlayer();
    // Mute the background music while the explorer narration plays. Uses the
    // player instance as the token (a fresh player is made per activity), and
    // it's released automatically when this player is disposed.
    MediaFocus.bindAudioPlayer(_voiceOverPlayer!);
    try {
      await _voiceOverPlayer!.setAudioContext(AudioContext(
        iOS: AudioContextIOS(
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
        android: const AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      final relativePath =
          path.startsWith('assets/') ? path.replaceFirst('assets/', '') : path;
      await _voiceOverPlayer!.play(AppAssets.audioSource(relativePath));
    } catch (_) {}
  }

  void _onUpdate() {
    if (!mounted) return;
    // Seeking away from the final frame emits intermediate controller updates.
    // Ignore them or they immediately mark the replay as ended again and make
    // the next button flash back onto the screen.
    if (_replayInProgress) return;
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
    _nextBlinkController.dispose();
    _controller.removeListener(_onUpdate);
    _controller.pause();
    _controller.dispose();
    _voiceOverPlayer?.stop();
    _voiceOverPlayer?.dispose();
    if (widget.narrationText != null) {
      TamilTts.stop();
      EnglishTts.stop();
    }
    super.dispose();
  }

  Future<void> _handleBackTap() async {
    if (_leavingVideo) return;
    _leavingVideo = true;
    try {
      await _controller.pause();
      await _controller.setVolume(0);
    } catch (_) {}
    try {
      await _voiceOverPlayer?.stop();
    } catch (_) {}
    TamilTts.stop();
    EnglishTts.stop();
    if (mounted) widget.onBack();
  }

  Future<void> _replay() async {
    if (_replayInProgress) return;
    setState(() {
      _replayInProgress = true;
      _videoEnded = false;
    });
    if (widget.narrationText != null) {
      switch (AppLanguageScope.code) {
        case 'ta':
          TamilTts.stop();
        case 'en':
          EnglishTts.stop();
      }
    }
    _voiceOverPlayer?.stop();
    try {
      await _controller.seekTo(Duration.zero);
      await _controller.play();
    } finally {
      if (mounted) setState(() => _replayInProgress = false);
    }
    if (widget.narrationText != null) {
      _playNarration();
    } else {
      _playVoiceOver();
    }
  }

  void _togglePlay() {
    // Once the clip has ended, tapping the video surface must do nothing.
    // Restarting is intentionally available only through the Replay control.
    if (_videoEnded || _replayInProgress) return;
    if (_controller.value.isPlaying) {
      _controller.pause();
      _voiceOverPlayer?.pause();
      if (widget.narrationText != null) {
        switch (AppLanguageScope.code) {
          case 'ta':
            TamilTts.stop();
          case 'en':
            EnglishTts.stop();
        }
      }
    } else {
      _controller.play();
      _voiceOverPlayer?.resume();
    }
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
          // Full-screen video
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
                        '${_Ui.videoLoadFailed.of(context)}\n${snap.error ?? ''}',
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

          // Brief tap icon (fade-out)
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

          // Small back button — top left
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: _handleBackTap,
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

          // Step badge — top right
          if (widget.stepCount > 1)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${widget.stepIndex + 1}/${widget.stepCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Progress bar at bottom edge
          if (initialized)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              ),
            ),

          // Once the video (and its narration) finishes, a big "next" button
          // appears front-and-centre — an easy target for small fingers,
          // and much harder to miss than a small corner button.
          if (_videoEnded)
            Center(
              child: AnimalTapHint(
                color: widget.color,
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.55, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _nextBlinkController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: widget.onFinished,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: widget.color,
                        size: 44,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Play/pause + replay controls — bottom-right, same look/position
          // as the "Feelings" (SEL) video scenes (see
          // calm_down_video_scene.dart). Also permanently covers the corner
          // where the OS Gemini overlay icon sits.
          Positioned(
            bottom: 8,
            right: 40,
            child: SafeArea(
              child: VideoPlayPauseReplayButtons(
                isPlaying: v.isPlaying,
                showPlayPause: !_videoEnded,
                onTogglePlay: _togglePlay,
                onReplay: _replay,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Video quiz screen

class _VideoQuizScreen extends StatefulWidget {
  const _VideoQuizScreen({
    required this.questions,
    required this.initialIndex,
    required this.audioPaths,
    required this.color,
    required this.onDone,
    required this.onBack,
  });

  final List<Map<String, dynamic>> questions;
  final int initialIndex;
  final List<List<String>> audioPaths;
  final Color color;
  final VoidCallback onDone;
  final VoidCallback onBack;

  @override
  State<_VideoQuizScreen> createState() => _VideoQuizScreenState();
}

class _VideoQuizScreenState extends State<_VideoQuizScreen> {
  int _index = 0;
  bool? _correct;
  bool _advancing = false;
  _OptionShowcase? _showcase;
  int? _showcaseIndex;

  /// True while the current question's audio is still playing — answer
  /// options are locked until it clears so kids hear the question before
  /// they can tap an answer.
  bool _locked = true;

  /// Set once the child taps any answer for the first time — after that we
  /// stop drawing the bouncing tap hint over the option cards since they've
  /// already learned the mechanic.
  bool _hasInteracted = false;
  int? _tapHintIndex;
  int _tapHintRun = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.questions.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _playQuestionAudio());
  }

  @override
  void dispose() {
    _tapHintRun++;
    _showcase?.cancel();
    super.dispose();
  }

  Future<void> _showTapHintsOnce() async {
    if (_hasInteracted) return;
    final run = ++_tapHintRun;
    final optionCount =
        (widget.questions[_index]['options'] as List?)?.length ?? 0;
    for (var i = 0; i < optionCount; i++) {
      if (!mounted || run != _tapHintRun || _hasInteracted) return;
      setState(() => _tapHintIndex = i);
      await Future.delayed(const Duration(milliseconds: 1400));
    }
    if (mounted && run == _tapHintRun) {
      setState(() => _tapHintIndex = null);
    }
  }

  Future<void> _startShowcase() async {
    _showcase?.cancel();
    final itemCount =
        (widget.questions[_index]['options'] as List?)?.length ?? 0;
    if (itemCount == 0) return;
    _showcase = _OptionShowcase(
      itemCount: itemCount,
      onIndexChanged: (i) {
        if (mounted) setState(() => _showcaseIndex = i);
      },
    );
    await _showcase!.play();
  }

  Future<void> _playQuestionAudio() async {
    _tapHintRun++;
    _showcase?.cancel();
    if (mounted) {
      setState(() {
        _locked = true;
        _showcaseIndex = null;
        _tapHintIndex = null;
      });
    }
    final lang = AppLanguageScope.code;
    if (lang == 'si') {
      if (_index < widget.audioPaths.length) {
        final paths = widget.audioPaths[_index];
        if (paths.length == 1) {
          // A single Sinhala clip may contain both the question and answers;
          // in that fallback, spotlight the cards during the combined clip.
          await Future.wait([
            _ExplorerAudio.playItemAudio(paths.first, waitForComplete: true),
            _startShowcase(),
          ]);
        } else if (paths.isNotEmpty) {
          // The first clip is the question. Do not focus answer cards while
          // the child is still hearing the question itself.
          await _ExplorerAudio.playItemAudio(
            paths.first,
            waitForComplete: true,
          );
          if (!mounted) return;

          final optionCount =
              (widget.questions[_index]['options'] as List?)?.length ?? 0;
          if (paths.length == optionCount + 1) {
            // Standalone option recordings: keep each card focused for the
            // exact duration of its own clip, then advance to the next card.
            for (var optionIndex = 0;
                optionIndex < optionCount;
                optionIndex++) {
              if (!mounted) return;
              setState(() => _showcaseIndex = optionIndex);
              await _ExplorerAudio.playItemAudio(
                paths[optionIndex + 1],
                waitForComplete: true,
              );
            }
          } else {
            // Legacy fallback: one combined recording contains every answer.
            final answerAudio =
                _ExplorerAudio.playSequence(paths.skip(1).toList());
            await Future.wait([answerAudio, _startShowcase()]);
          }
        }
      }
      if (mounted) {
        setState(() {
          _showcaseIndex = null;
          _locked = false;
        });
        _showTapHintsOnce();
      }
      return;
    }

    // Tamil/English: speak the question, then read each answer option aloud
    // in turn, highlighting the one currently being spoken so the child
    // knows which voice belongs to which picture.
    final q = widget.questions[_index];
    final question = q['question'] as String?;
    if (question != null && question.isNotEmpty) {
      if (lang == 'ta') {
        await TamilTts.speakAndWait(question);
      } else {
        await EnglishTts.speakAndWait(question);
      }
    }
    if (!mounted) return;
    final options =
        List<Map<String, dynamic>>.from(q['options'] as List? ?? const []);
    for (var i = 0; i < options.length; i++) {
      if (!mounted) return;
      setState(() => _showcaseIndex = i);
      await _ExplorerAudio.speak(options[i]['label'] as String?,
          waitForComplete: true);
    }
    if (!mounted) return;
    setState(() {
      _showcaseIndex = null;
      _locked = false;
    });
    _showTapHintsOnce();
  }

  void _onChoice(bool correct) async {
    if (_advancing) return;
    _tapHintRun++;
    _showcase?.cancel();
    setState(() {
      _hasInteracted = true;
      _correct = correct;
      _showcaseIndex = null;
      _tapHintIndex = null;
    });
    if (correct) {
      _advancing = true;
      await _ExplorerAudio.playCorrectBeep();
      if (!mounted) return;
      if (_index < widget.questions.length - 1) {
        setState(() {
          _index++;
          _correct = null;
          _advancing = false;
          _locked = true;
        });
        _playQuestionAudio();
      } else {
        await _ExplorerAudio.playTaskDone();
        if (mounted) widget.onDone();
      }
    } else {
      await _ExplorerAudio.playWrongBeep();
      if (mounted) setState(() => _correct = null);
    }
  }

  void _handleBack() {
    _tapHintRun++;
    if (_index == 0) {
      widget.onBack();
      return;
    }
    _showcase?.cancel();
    setState(() {
      _index--;
      _correct = null;
      _advancing = false;
      _locked = true;
      _showcaseIndex = null;
      _tapHintIndex = null;
    });
    _playQuestionAudio();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_index];
    final options = List<Map<String, dynamic>>.from(q['options'] as List);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        toolbarHeight: isLandscape ? 48 : kToolbarHeight,
        leading: ExplorerBackButton(color: widget.color, onTap: _handleBack),
        title: ExplorerTitlePill(
          text: _Ui.videoQuestion(_index, widget.questions.length, context),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = isLandscape || constraints.maxHeight < 390;
            final wasAnswered = _correct != null;
            // Only teach the "tap an answer" mechanic once per quiz session —
            // once the child has chosen an option, stop drawing the hint.
            final showAnswerHint = !wasAnswered && !_locked && !_hasInteracted;
            final answerCards = options.asMap().entries.map((entry) {
              final opt = entry.value;
              final isCorrect = opt['correct'] as bool;
              return _ShowcasePop(
                active: _showcaseIndex == entry.key,
                color: widget.color,
                child: _QuizAnswerCard(
                  emoji: (opt['emoji'] ?? '') as String,
                  imageAsset: opt['imageAsset'] as String?,
                  label: opt['label'] as String,
                  color: widget.color,
                  isCorrectAnswer: isCorrect,
                  answeredCorrectly: _correct,
                  showHint: showAnswerHint && _tapHintIndex == entry.key,
                  onTap: (wasAnswered || _locked)
                      ? null
                      : () => _onChoice(isCorrect),
                ),
              );
            }).toList();

            final compactAnswerButtons = options.asMap().entries.map((entry) {
              final opt = entry.value;
              final isCorrect = opt['correct'] as bool;
              return _ShowcasePop(
                active: _showcaseIndex == entry.key,
                color: widget.color,
                child: _QuizCompactAnswerButton(
                  emoji: (opt['emoji'] ?? '') as String,
                  imageAsset: opt['imageAsset'] as String?,
                  label: opt['label'] as String,
                  color: widget.color,
                  isCorrectAnswer: isCorrect,
                  answeredCorrectly: _correct,
                  showHint: showAnswerHint && _tapHintIndex == entry.key,
                  onTap: (wasAnswered || _locked)
                      ? null
                      : () => _onChoice(isCorrect),
                ),
              );
            }).toList();

            final questionImage = q['questionImageAsset'] as String?;
            final questionImageSize = compact
                ? (constraints.maxHeight * 0.52).clamp(110.0, 180.0)
                : 220.0;
            final questionImageWidget = questionImage != null
                ? Image(
                    image: AppAssets.image(questionImage),
                    width: questionImageSize,
                    height: questionImageSize,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      width: 140,
                      height: 140,
                      child: Icon(Icons.image_not_supported_outlined,
                          color: Colors.black26, size: 48),
                    ),
                  )
                : null;
            final replayBtn = _AudioReplayButton(
              color: widget.color,
              onTap: () => _playQuestionAudio(),
            );

            final quizContent = compact
                ? Row(
                    children: [
                      if (questionImageWidget != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              questionImageWidget,
                              const SizedBox(height: 6),
                              replayBtn,
                            ],
                          ),
                        ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: compactAnswerButtons
                              .map(
                                (card) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: card,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      if (questionImageWidget != null)
                        Expanded(
                          flex: 4,
                          child: Align(
                            alignment: const Alignment(0, 0.3),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                questionImageWidget,
                                const SizedBox(height: 8),
                                replayBtn,
                              ],
                            ),
                          ),
                        ),
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: answerCards
                                  .expand(
                                    (card) => [
                                      const SizedBox(width: 6),
                                      Expanded(child: card),
                                      const SizedBox(width: 6),
                                    ],
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );

            final feedback = AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _correct == null
                  ? _QuizProgressTrail(
                      key: const ValueKey('progress'),
                      color: widget.color,
                      index: _index,
                      total: widget.questions.length,
                    )
                  : _QuizFeedbackBubble(
                      key: ValueKey(_correct),
                      correct: _correct!,
                    ),
            );

            return SafeArea(
              child: Padding(
                padding: compact
                    ? const EdgeInsets.fromLTRB(12, 8, 12, 8)
                    : const EdgeInsets.fromLTRB(24, 16, 24, 14),
                child: Column(
                  children: [
                    Expanded(child: quizContent),
                    SizedBox(height: compact ? 6 : 12),
                    feedback,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuizAnswerCard extends StatelessWidget {
  const _QuizAnswerCard({
    required this.emoji,
    required this.label,
    required this.color,
    required this.isCorrectAnswer,
    required this.answeredCorrectly,
    required this.onTap,
    this.imageAsset,
    this.showHint = false,
  });

  final String emoji;
  final String? imageAsset;
  final String label;
  final Color color;
  final bool isCorrectAnswer;
  final bool? answeredCorrectly;
  final VoidCallback? onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final answered = answeredCorrectly != null;
    final showCorrect = answered && isCorrectAnswer;
    final showWrong =
        answered && !isCorrectAnswer && answeredCorrectly == false;
    final borderColor = showCorrect
        ? Colors.green.shade400
        : showWrong
            ? Colors.orange.shade400
            : color.withValues(alpha: 0.18);

    // Pulses (same glow used on Little Explorer's own animal hotspots)
    // until this question is answered.
    return AnimalTapHint(
      active: showHint && !answered,
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: showCorrect ? 1.05 : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  showCorrect
                      ? Colors.green.shade50
                      : showWrong
                          ? Colors.orange.shade50
                          : Colors.white.withValues(alpha: 0.7),
                  showCorrect
                      ? Colors.green.shade50.withValues(alpha: 0.4)
                      : showWrong
                          ? Colors.orange.shade50.withValues(alpha: 0.4)
                          : color.withValues(alpha: 0.06),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 2),
            ),
            clipBehavior: Clip.hardEdge,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                imageAsset != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image(
                          image: AppAssets.image(imageAsset!),
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => SizedBox(
                            width: 120,
                            height: 120,
                            child: Center(
                              child: Text(emoji,
                                  style: const TextStyle(fontSize: 56)),
                            ),
                          ),
                        ),
                      )
                    : Text(emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: showCorrect
                        ? Colors.green.shade700
                        : showWrong
                            ? Colors.orange.shade700
                            : _darken(color, 0.22),
                    fontSize: 15,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (answered)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(
                      showCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: showCorrect
                          ? Colors.green.shade500
                          : Colors.orange.shade400,
                      size: 24,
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

class _QuizCompactAnswerButton extends StatelessWidget {
  const _QuizCompactAnswerButton({
    required this.emoji,
    required this.label,
    required this.color,
    required this.isCorrectAnswer,
    required this.answeredCorrectly,
    required this.onTap,
    this.imageAsset,
    this.showHint = false,
  });

  final String emoji;
  final String? imageAsset;
  final String label;
  final Color color;
  final bool isCorrectAnswer;
  final bool? answeredCorrectly;
  final VoidCallback? onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final answered = answeredCorrectly != null;
    final showCorrect = answered && isCorrectAnswer;
    final showWrong =
        answered && !isCorrectAnswer && answeredCorrectly == false;

    // Pulses (same glow used on Little Explorer's own animal hotspots)
    // until this question is answered.
    return AnimalTapHint(
      active: showHint && !answered,
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            if (imageAsset != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image(
                  image: AppAssets.image(imageAsset!),
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => SizedBox(
                    width: 72,
                    height: 72,
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 40)),
                    ),
                  ),
                ),
              )
            else
              Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: showCorrect
                      ? Colors.green.shade700
                      : showWrong
                          ? Colors.orange.shade700
                          : _darken(color, 0.2),
                  fontSize: 16,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (answered)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                  showCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: showCorrect
                      ? Colors.green.shade500
                      : Colors.orange.shade400,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuizFeedbackBubble extends StatelessWidget {
  const _QuizFeedbackBubble({required this.correct, super.key});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    final color = correct ? Colors.green.shade700 : Colors.orange.shade700;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: correct ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: correct ? Colors.green.shade300 : Colors.orange.shade300,
          width: 2,
        ),
      ),
      child: Text(
        correct ? _Ui.quizCorrect.of(context) : _Ui.quizWrong.of(context),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _QuizProgressTrail extends StatelessWidget {
  const _QuizProgressTrail({
    required this.color,
    required this.index,
    required this.total,
    super.key,
  });

  final Color color;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i <= index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: i == index ? 26 : 12,
          height: 12,
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.24), width: 2),
          ),
          child: active && i == index
              ? const Center(
                  child: Text('✓', style: TextStyle(fontSize: 8)),
                )
              : null,
        );
      }),
    );
  }
}

// Activity widgets

class _ExplorerTopBar extends StatelessWidget {
  const _ExplorerTopBar({
    required this.activity,
    required this.color,
    required this.activityIndex,
    required this.totalActivities,
    required this.stars,
    required this.onBack,
  });

  final ExplorerActivity activity;
  final Color color;
  final int activityIndex;
  final int totalActivities;
  final int stars;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: color.withValues(alpha: 0.16), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_lighten(color, 0.1), color],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              activity.title.of(context),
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
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withValues(alpha: 0.2)),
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
          ExplorerStarsBadge(stars: stars),
        ],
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

class _ExplorerMascotBar extends StatefulWidget {
  const _ExplorerMascotBar({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  State<_ExplorerMascotBar> createState() => _ExplorerMascotBarState();
}

class _ExplorerMascotBarState extends State<_ExplorerMascotBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        margin: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              widget.color.withValues(alpha: 0.06),
              const Color(0xFFFFFBF2),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: widget.color.withValues(alpha: 0.22), width: 2.5),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.color.withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.12),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image(
                  image: AppAssets.image(
                      'assets/images/math-func/bunny-smile.png'),
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Text('🐰', style: TextStyle(fontSize: 40)),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.08),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                      ),
                      border: Border.all(
                        color: widget.color.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      widget.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF33433C),
                        height: 1.5,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: -6,
                    child: Text('💬',
                        style: TextStyle(
                            fontSize: 14,
                            color: widget.color.withValues(alpha: 0.5))),
                  ),
                ],
              ),
            ),
          ],
        ),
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
  String? _observed;
  final List<String> _evidence = [];
  int _lastPlayedIndex = -1;
  bool _validating = false;
  _OptionShowcase? _showcase;
  _OptionShowcase? _tapHintShowcase;
  int? _showcaseIndex;
  int? _tapHintIndex;
  bool _choicesEnabled = false;
  int _guideRun = 0;

  Future<void> _playGuidedChoices() async {
    final run = ++_guideRun;
    _showcase?.cancel();
    _tapHintShowcase?.cancel();
    if (mounted) {
      setState(() {
        _choicesEnabled = false;
        _showcaseIndex = null;
        _tapHintIndex = null;
      });
    }

    await _ExplorerAudio.awaitSequenceComplete();
    if (!mounted || run != _guideRun) return;

    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    final object = objects[_index];
    _lastPlayedIndex = _index;
    await _ExplorerAudio.speak(
      object['name'] as String?,
      siAudioPath: object['siAudioPath'] as String?,
      waitForComplete: true,
    );
    if (!mounted || run != _guideRun) return;

    await _ExplorerAudio.speak(
      widget.data['resultQuestion'] as String?,
      siAudioPath: widget.data['resultQuestionSiAudio'] as String?,
      waitForComplete: true,
    );
    if (!mounted || run != _guideRun) return;

    final labels = [_Ui.floatLabel.of(context), _Ui.sinkLabel.of(context)];
    final audioPaths = [
      widget.data['floatSiAudio'] as String?,
      widget.data['sinkSiAudio'] as String?,
    ];
    for (var i = 0; i < labels.length; i++) {
      if (!mounted || run != _guideRun) return;
      setState(() => _showcaseIndex = i);
      await _ExplorerAudio.speak(
        labels[i],
        siAudioPath: audioPaths[i],
        waitForComplete: true,
      );
    }
    if (!mounted || run != _guideRun) return;
    setState(() {
      _showcaseIndex = null;
      _choicesEnabled = true;
    });

    _tapHintShowcase = _OptionShowcase(
      itemCount: 2,
      onIndexChanged: (i) {
        if (mounted && run == _guideRun) setState(() => _tapHintIndex = i);
      },
    );
    await _tapHintShowcase!.play();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playGuidedChoices());
  }

  void _playObjectAudio(int index) {
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    if (index < 0 || index >= objects.length || index == _lastPlayedIndex) {
      return;
    }
    _lastPlayedIndex = index;
    _ExplorerAudio.speak(objects[index]['name'] as String?,
        siAudioPath: objects[index]['siAudioPath'] as String?);
  }

  Future<void> _onObservedSelected(String value) async {
    if (_validating || _observed != null || !_choicesEnabled) return;
    _guideRun++;
    _showcase?.cancel();
    _tapHintShowcase?.cancel();
    _validating = true;
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    final expected = objects[_index]['result'] as String;
    if (value == expected) {
      await _ExplorerAudio.playCorrectBeep();
      _showcase?.cancel();
      if (mounted) {
        setState(() {
          _observed = value;
          _showcaseIndex = null;
          _tapHintIndex = null;
        });
      }
    } else {
      await _ExplorerAudio.playWrongBeep();
    }
    _validating = false;
  }

  @override
  void dispose() {
    _guideRun++;
    _showcase?.cancel();
    _tapHintShowcase?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    final object = objects[_index];
    final done = _evidence.length == objects.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;
        final useExpandedPortraitCard =
            !compact && constraints.maxHeight >= 420;
        final portraitCardHeight =
            (constraints.maxHeight - 86).clamp(340.0, 460.0);
        final cardDecoration = BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              widget.color.withValues(alpha: 0.06),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: widget.color.withValues(alpha: 0.14)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        );

        final cardChild = compact
            // Landscape: emoji+name left, choices right
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: object['imageAsset'] != null
                              ? Image(
                                  image: AppAssets.image(object['imageAsset']),
                                  key: ValueKey(object['name']),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Text(
                                    object['emoji'] ?? '',
                                    style: const TextStyle(fontSize: 52),
                                  ),
                                )
                              : Text(
                                  object['emoji'] ?? '',
                                  key: ValueKey(object['name']),
                                  style: const TextStyle(fontSize: 52),
                                ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                object['name'],
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _AudioReplayButton(
                              color: widget.color,
                              size: 28,
                              onTap: () {
                                _lastPlayedIndex = -1;
                                _playObjectAudio(_index);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _ChoiceRow(
                      title: widget.data['resultQuestion'],
                      selected: _observed,
                      color: widget.color,
                      floatImageAsset:
                          widget.data['floatImageAsset'] as String?,
                      sinkImageAsset: widget.data['sinkImageAsset'] as String?,
                      onSelected: _choicesEnabled ? _onObservedSelected : null,
                      showcaseIndex: _showcaseIndex,
                      tapHintIndex: _tapHintIndex,
                      showTitle: false,
                    ),
                  ),
                ],
              )
            // Portrait: original vertical layout
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  object['imageAsset'] != null
                      ? Image(
                          image: AppAssets.image(object['imageAsset']),
                          width: 150,
                          height: 150,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Text(
                              object['emoji'] ?? '',
                              style: const TextStyle(fontSize: 78)),
                        )
                      : Text(object['emoji'] ?? '',
                          style: const TextStyle(fontSize: 78)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          object['name'],
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _AudioReplayButton(
                        color: widget.color,
                        onTap: () {
                          _lastPlayedIndex = -1;
                          _playObjectAudio(_index);
                        },
                      ),
                    ],
                  ),
                  _ChoiceRow(
                    title: widget.data['resultQuestion'],
                    selected: _observed,
                    color: widget.color,
                    floatImageAsset: widget.data['floatImageAsset'] as String?,
                    sinkImageAsset: widget.data['sinkImageAsset'] as String?,
                    onSelected: _choicesEnabled ? _onObservedSelected : null,
                    showcaseIndex: _showcaseIndex,
                    tapHintIndex: _tapHintIndex,
                    showTitle: false,
                    imageChoiceHeight: 138,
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
                    height: useExpandedPortraitCard ? portraitCardHeight : null,
                    constraints: BoxConstraints(
                      maxWidth: compact ? 900 : 560,
                      minHeight: compact ? 180 : 0,
                    ),
                    padding: EdgeInsets.all(compact ? 14 : 22),
                    decoration: cardDecoration,
                    child: cardChild,
                  ),
                ),
              ),
              SizedBox(height: compact ? 10 : 18),
              _PrimaryButton(
                color: widget.color,
                label: done
                    ? _Ui.saveEvidence.of(context)
                    : _Ui.nextExperiment.of(context),
                enabled: _observed != null,
                onTap: () async {
                  _evidence.add('${object['name']}: $_observed');
                  if (_index == objects.length - 1) {
                    await _ExplorerAudio.playTaskDone();
                    if (mounted) widget.onCompleted();
                  } else {
                    setState(() {
                      _index++;
                      _observed = null;
                    });
                    _playGuidedChoices();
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
    this.floatImageAsset,
    this.sinkImageAsset,
    this.showcaseIndex,
    this.tapHintIndex,
    this.showTitle = true,
    this.imageChoiceHeight = 80,
  });

  final String title;
  final String? selected;
  final Color color;
  final ValueChanged<String>? onSelected;
  final String? floatImageAsset;
  final String? sinkImageAsset;
  final double imageChoiceHeight;
  final int? tapHintIndex;
  final bool showTitle;

  /// When set, pops the float (0) or sink (1) pill to the front — see the
  /// answer-option showcase in `_PredictionExperimentState`.
  final int? showcaseIndex;

  @override
  Widget build(BuildContext context) {
    final hasImages = floatImageAsset != null || sinkImageAsset != null;
    Widget floatPill = _ShowcasePop(
      active: showcaseIndex == 0,
      color: color,
      child: _PillChoice(
        label: _Ui.floatLabel.of(context),
        emoji: floatImageAsset == null ? '🛟' : null,
        imageAsset: floatImageAsset,
        selected: selected == 'float',
        color: color,
        showHint: tapHintIndex == 0,
        onTap: onSelected == null ? null : () => onSelected!('float'),
      ),
    );
    Widget sinkPill = _ShowcasePop(
      active: showcaseIndex == 1,
      color: color,
      child: _PillChoice(
        label: _Ui.sinkLabel.of(context),
        emoji: sinkImageAsset == null ? '⬇️' : null,
        imageAsset: sinkImageAsset,
        selected: selected == 'sink',
        color: color,
        showHint: tapHintIndex == 1,
        onTap: onSelected == null ? null : () => onSelected!('sink'),
      ),
    );
    if (hasImages) {
      floatPill = SizedBox(height: imageChoiceHeight, child: floatPill);
      sinkPill = SizedBox(height: imageChoiceHeight, child: sinkPill);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTitle) ...[
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(child: floatPill),
            const SizedBox(width: 14),
            Expanded(child: sinkPill),
          ],
        ),
      ],
    );
  }
}

class _SortingActivity extends StatefulWidget {
  const _SortingActivity({
    required this.data,
    required this.color,
    required this.onCompleted,
    required this.activityId,
    this.titleText,
    this.promptText,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;
  final String activityId;

  /// Tamil/English TTS narration equivalent of the si title+category intro
  /// audio (`titleSiAudio`/`categorySiAudio`), sourced from the activity's
  /// own [LocalizedText] title/prompt, already resolved to the active
  /// language.
  final String? titleText;
  final String? promptText;

  @override
  State<_SortingActivity> createState() => _SortingActivityState();
}

class _SortingActivityState extends State<_SortingActivity> {
  late final List<Map<String, dynamic>> _items =
      List<Map<String, dynamic>>.from(widget.data['items'])..shuffle();
  late final List<Map<String, dynamic>> _categories =
      List<Map<String, dynamic>>.from(widget.data['categories']);
  final Set<int> _sorted = {};
  int _lastPlayedIndex = -1;
  bool _playingFeedback = false;
  bool _startupDone = false;
  bool _audioLocked = true;
  _OptionShowcase? _showcase;
  int? _showcaseIndex;
  final GlobalKey _dragItemKey = GlobalKey();
  final GlobalKey _firstBasketKey = GlobalKey();
  late final DragDropTeachingController _teachCtrl;

  @override
  void initState() {
    super.initState();
    _teachCtrl = DragDropTeachingController(activityId: widget.activityId)
      ..init();
    _playStartupAudio();
  }

  @override
  void dispose() {
    _showcase?.cancel();
    _teachCtrl.dispose();
    super.dispose();
  }

  Future<void> _playStartupAudio() async {
    await _ExplorerAudio.awaitSequenceComplete();
    if (!mounted) return;

    final lang = AppLanguageScope.code;

    if (lang == 'si') {
      final titlePath = widget.data['titleSiAudio'] as String?;
      if (titlePath != null) {
        await _ExplorerAudio.playItemAudio(titlePath, waitForComplete: true);
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
      }
      final categoryPath = widget.data['categorySiAudio'] as String?;
      if (categoryPath != null) {
        await _ExplorerAudio.playItemAudio(categoryPath, waitForComplete: true);
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
      }
    } else {
      final sentences = [widget.titleText, widget.promptText]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .toList();
      for (final sentence in sentences) {
        await _ExplorerAudio.speak(sentence, waitForComplete: true);
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
      }
    }

    _lastPlayedIndex = -1;
    _startupDone = true;
    // Show the two category baskets once, in turn, so the child knows where
    // to drag items — these targets never change per item, so this only
    // needs to run once (not on every new item like the tap-to-select
    // activities).
    for (var i = 0; i < _categories.length; i++) {
      if (!mounted) return;
      setState(() => _showcaseIndex = i);
      await _ExplorerAudio.speak(
        _categories[i]['name'] as String?,
        siAudioPath: _categories[i]['siAudioPath'] as String?,
        waitForComplete: true,
      );
    }
    if (mounted) setState(() => _showcaseIndex = null);
    final firstIndex = List<int>.generate(_items.length, (i) => i)
        .firstWhere((i) => !_sorted.contains(i), orElse: () => -1);
    if (firstIndex >= 0) {
      await _playCurrentItemAudio(firstIndex);
    }
  }

  Future<void> _playCurrentItemAudio(int index, {bool force = false}) async {
    if (index < 0 || index >= _items.length || index == _lastPlayedIndex) {
      if (force && index >= 0 && index < _items.length) {
        // Explicit replay is allowed for the same current item.
      } else {
        return;
      }
    }
    if (mounted) setState(() => _audioLocked = true);
    _lastPlayedIndex = index;
    await _ExplorerAudio.speak(
      _items[index]['name'] as String?,
      siAudioPath: _items[index]['siAudioPath'] as String?,
      waitForComplete: true,
    );
    if (mounted) setState(() => _audioLocked = false);
  }

  bool get _canDrag => _startupDone && !_audioLocked && !_playingFeedback;

  void _playCurrentItemAudioIfNeeded(int index) {
    if (!_startupDone || _playingFeedback || _audioLocked) {
      return;
    }
    _playCurrentItemAudio(index);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex =
        List<int>.generate(_items.length, (index) => index).firstWhere(
      (index) => !_sorted.contains(index),
      orElse: () => -1,
    );
    final current = currentIndex == -1 ? null : _items[currentIndex];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_startupDone && !_playingFeedback) {
        _playCurrentItemAudioIfNeeded(currentIndex);
      }
    });

    // Builds a single DragTarget zone card (used in both layouts)
    Widget buildZone(int categoryIndex, Map<String, dynamic> category) {
      final placed = _items
          .asMap()
          .entries
          .where((entry) =>
              _sorted.contains(entry.key) &&
              entry.value['category'] == category['id'])
          .length;
      return Expanded(
        child: KeyedSubtree(
          key: categoryIndex == 0 ? _firstBasketKey : null,
          child: _ShowcasePop(
            active: _showcaseIndex == categoryIndex,
            color: widget.color,
            child: DragTarget<Map<String, dynamic>>(
              onWillAcceptWithDetails: (_) => _canDrag,
              onAcceptWithDetails: (details) async {
                final item = details.data;
                if (item['category'] == category['id']) {
                  _playingFeedback = true;
                  _teachCtrl.recordAttempt(correct: true);
                  setState(() {
                    _sorted.add(item['_index'] as int);
                  });
                  await _ExplorerAudio.playCorrectBeep();
                  if (!mounted) return;
                  if (_sorted.length == _items.length) {
                    await _ExplorerAudio.playTaskDone();
                    if (mounted) widget.onCompleted();
                  } else {
                    _playingFeedback = false;
                    _lastPlayedIndex = -1;
                    final nextIndex =
                        List<int>.generate(_items.length, (i) => i).firstWhere(
                            (i) => !_sorted.contains(i),
                            orElse: () => -1);
                    _playCurrentItemAudio(nextIndex);
                  }
                } else {
                  _playingFeedback = true;
                  _teachCtrl.recordAttempt(correct: false);
                  await _ExplorerAudio.playWrongBeep();
                  if (mounted) _playingFeedback = false;
                }
              },
              builder: (context, candidate, rejected) {
                final active = candidate.isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.all(8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: active
                        ? widget.color.withValues(alpha: 0.10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: active
                          ? widget.color.withValues(alpha: 0.40)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: category['iconAsset'] != null
                            ? Image(
                                image: AppAssets.image(category['iconAsset']),
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Text(
                                    category['icon'] ?? '',
                                    style: const TextStyle(fontSize: 50)),
                              )
                            : Text(category['icon'] ?? '',
                                style: const TextStyle(fontSize: 50)),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          category['name'],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.color,
                            fontSize: 13,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (placed > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: widget.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$placed',
                            style: TextStyle(
                              color: widget.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    void replayCurrent() {
      if (current != null) {
        _playCurrentItemAudio(currentIndex, force: true);
      }
    }

    final draggableChild = KeyedSubtree(
      key: _dragItemKey,
      child: current == null
          // Sorting just finished — the completion popup is about to appear
          // (triggered by widget.onCompleted() once the correct-beep/
          // task-done audio finishes), so there's nothing to show here.
          ? const SizedBox.shrink()
          : !_canDrag
              ? _ObjectCard(
                  item: current,
                  color: widget.color,
                  onReplay: replayCurrent,
                )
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
                  child: _ObjectCard(
                    item: current,
                    color: widget.color,
                    onReplay: replayCurrent,
                  ),
                ),
    );

    final teachingDemo = current == null || !_canDrag
        ? const SizedBox.shrink()
        : DragDropTeachingDemo(
            controller: _teachCtrl,
            fromKey: _dragItemKey,
            toKey: _firstBasketKey,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;

        if (compact) {
          return Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: Center(child: draggableChild)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: _categories
                          .asMap()
                          .entries
                          .map((e) => buildZone(e.key, e.value))
                          .toList(),
                    ),
                  ),
                ],
              ),
              teachingDemo,
            ],
          );
        }

        final dropH = (constraints.maxHeight * 0.36).clamp(140.0, 190.0);
        return Stack(
          children: [
            Column(
              children: [
                Expanded(child: Center(child: draggableChild)),
                SizedBox(
                  height: dropH,
                  child: Row(
                    children: _categories
                        .asMap()
                        .entries
                        .map((e) => buildZone(e.key, e.value))
                        .toList(),
                  ),
                ),
              ],
            ),
            teachingDemo,
          ],
        );
      },
    );
  }
}

class _ObservationJournal extends StatefulWidget {
  const _ObservationJournal({
    required this.activity,
    required this.data,
    required this.color,
    required this.onCompleted,
  });

  final ExplorerActivity activity;
  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_ObservationJournal> createState() => _ObservationJournalState();
}

class _ObservationJournalState extends State<_ObservationJournal> {
  String? _selected;
  _OptionShowcase? _showcase;
  int? _showcaseIndex;
  bool _choicesEnabled = false;
  int _guidedAudioRun = 0;

  @override
  void initState() {
    super.initState();
    _playQuestionAndOptionsAfterIntro();
  }

  @override
  void dispose() {
    _guidedAudioRun++;
    _showcase?.cancel();
    super.dispose();
  }

  Future<void> _playQuestionAndOptionsAfterIntro() async {
    final run = ++_guidedAudioRun;
    await _ExplorerAudio.awaitSequenceComplete();
    if (!mounted || run != _guidedAudioRun) return;
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || run != _guidedAudioRun) return;
    setState(() {
      _choicesEnabled = false;
      _showcaseIndex = null;
    });
    await _ExplorerAudio.speak(
      widget.data['question'] as String?,
      siAudioPath: widget.data['questionSiAudio'] as String?,
      waitForComplete: true,
    );
    if (!mounted || run != _guidedAudioRun) return;
    final options =
        List<Map<String, dynamic>>.from(widget.data['options'] as List);
    for (var i = 0; i < options.length; i++) {
      if (!mounted || run != _guidedAudioRun) return;
      setState(() => _showcaseIndex = i);
      await _ExplorerAudio.speak(
        options[i]['label'] as String?,
        siAudioPath: options[i]['siAudioPath'] as String?,
        waitForComplete: true,
      );
    }
    if (mounted && run == _guidedAudioRun) {
      setState(() {
        _showcaseIndex = null;
        _choicesEnabled = true;
      });
    }
  }

  Future<void> _onSaveTapped() async {
    if (widget.activity.id == 'today_weather') {
      final saved = await _saveWeatherObservation();
      if (!saved || !mounted) return;
    }
    final reflection = widget.data['reflection'] as String;
    final reflectionImage = widget.data['reflectionImageAsset'] as String?;
    final nav = Navigator.of(context);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: child,
      ),
      pageBuilder: (dialogCtx, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (reflectionImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image(
                      image: AppAssets.image(reflectionImage),
                      width: 140,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  '${_Ui.diaryPrefix.of(dialogCtx)} $reflection',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final lang = AppLanguageScope.code;
    final refSi = widget.data['reflectionSiAudio'] as String?;
    if (lang == 'si' && refSi != null) {
      await _ExplorerAudio.playItemAudio(refSi, waitForComplete: true);
    } else if ((lang == 'ta' || lang == 'en') && reflection.isNotEmpty) {
      await _ExplorerAudio.speak(reflection, waitForComplete: true);
    } else {
      await Future.delayed(const Duration(seconds: 2));
    }
    if (!mounted) return;

    nav.pop();
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    if (widget.activity.id == 'today_weather') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SeedDiaryCalendarScreen(
            activity: widget.activity,
            color: widget.color,
            weatherMode: true,
          ),
        ),
      );
      if (!mounted) return;
    }

    widget.onCompleted();
  }

  Future<bool> _saveWeatherObservation() async {
    try {
      final childId = await AuthService().activeChildId();
      if (childId == null) return false;
      final options = List<Map<String, dynamic>>.from(widget.data['options']);
      final option = options.firstWhere((o) => o['label'] == _selected);
      final rawOptions =
          List<Map<String, dynamic>>.from(widget.activity.data['options']);
      final rawOption = rawOptions.firstWhere((o) => o['key'] == option['key']);
      final label = rawOption['label'] as LocalizedText;
      final now = DateTime.now();
      await SeedDiaryApiService().saveObservation(
        SeedDiaryObservation(
          childId: childId,
          activityId: widget.activity.id,
          observationDate: DateTime(now.year, now.month, now.day),
          selectedOptionKey: option['key'] as String,
          selectedLabelSi: label.si,
          selectedLabelTa: label.ta ?? label.si,
          selectedLabelEn: label.en ?? label.si,
          selectedImageAsset: option['imageAsset'] as String,
        ),
      );
      return true;
    } on SeedDiaryException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = List<Map<String, dynamic>>.from(widget.data['options']);
    final questionImage = widget.data['questionImageAsset'] as String?;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final crossCount = isLandscape ? options.length : 2;

    void playQuestion() {
      _playQuestionAndOptionsAfterIntro();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Column(
        children: [
          if (questionImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image(
                image: AppAssets.image(questionImage),
                height: isLandscape ? 100 : 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (questionImage != null) const SizedBox(height: 10),
          GestureDetector(
            onTap: playQuestion,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.color.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.data['question'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: _darken(widget.color, 0.2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _AudioReplayButton(
                    color: widget.color,
                    size: 32,
                    onTap: playQuestion,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.count(
              crossAxisCount: crossCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: crossCount >= 3 ? 0.72 : 0.85,
              children: options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                final selected = _selected == option['label'];
                return _ShowcasePop(
                  active: _showcaseIndex == index,
                  color: widget.color,
                  child: _PillChoice(
                    label: option['label'],
                    imageAsset: option['imageAsset'] as String?,
                    emoji: option['emoji'] as String?,
                    selected: selected,
                    color: widget.color,
                    showHint: false,
                    onTap: !_choicesEnabled
                        ? null
                        : () {
                            _guidedAudioRun++;
                            _ExplorerAudio.speak(
                              option['label'] as String?,
                              siAudioPath: option['siAudioPath'] as String?,
                            );
                            _showcase?.cancel();
                            setState(() {
                              _selected = option['label'];
                              _showcaseIndex = null;
                            });
                          },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          _PrimaryButton(
            color: widget.color,
            label: _Ui.saveObservation.of(context),
            enabled: _selected != null,
            onTap: _onSaveTapped,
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
  int _lastPlayedHelper = -1;
  _OptionShowcase? _showcase;
  int? _showcaseIndex;

  @override
  void initState() {
    super.initState();
    _startShowcase();
  }

  @override
  void dispose() {
    _showcase?.cancel();
    super.dispose();
  }

  void _startShowcase() {
    _showcase?.cancel();
    final itemCount = (widget.data['pairs'] as List?)?.length ?? 0;
    if (itemCount == 0) return;
    _showcase = _OptionShowcase(
      itemCount: itemCount,
      onIndexChanged: (i) {
        if (mounted) setState(() => _showcaseIndex = i);
      },
    )..play();
  }

  void _playHelperAudio(int index) {
    final pairs = List<Map<String, dynamic>>.from(widget.data['pairs']);
    if (index < 0 || index >= pairs.length || index == _lastPlayedHelper) {
      return;
    }
    _lastPlayedHelper = index;
    _ExplorerAudio.speak(pairs[index]['helper'] as String?,
        siAudioPath: pairs[index]['helperSiAudio'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    final pairs = List<Map<String, dynamic>>.from(widget.data['pairs']);
    final pair = pairs[_index];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playHelperAudio(_index);
    });

    final objectCard = FittedBox(
      fit: BoxFit.scaleDown,
      child: _ObjectCard(
        item: {
          'emoji': pair['emoji'],
          'imageAsset': pair['imageAsset'],
          'name': pair['helper']
        },
        color: widget.color,
        onReplay: () => _playHelperAudio(_index),
      ),
    );

    final choices = Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: pairs.asMap().entries.map((entry) {
        final candidate = entry.value;
        final hasImage = candidate['placeImageAsset'] != null;
        return SizedBox(
          width: 160,
          height: hasImage ? 120 : null,
          child: _ShowcasePop(
            active: _showcaseIndex == entry.key,
            color: widget.color,
            child: _PillChoice(
              label: candidate['place'],
              emoji: candidate['placeEmoji'],
              imageAsset: candidate['placeImageAsset'] as String?,
              selected: _selected == candidate['place'],
              color: widget.color,
              onTap: () {
                _ExplorerAudio.speak(candidate['place'] as String?,
                    siAudioPath: candidate['placeSiAudio'] as String?);
                _showcase?.cancel();
                setState(() {
                  _selected = candidate['place'];
                  _showcaseIndex = null;
                });
              },
            ),
          ),
        );
      }).toList(),
    );

    final saveButton = _PrimaryButton(
      color: widget.color,
      label: _index == pairs.length - 1
          ? _Ui.save.of(context)
          : _Ui.next.of(context),
      enabled: _selected != null,
      onTap: () async {
        if (_selected == pair['place']) {
          await _ExplorerAudio.playCorrectBeep();
          if (!mounted) return;
          if (_index == pairs.length - 1) {
            await _ExplorerAudio.playTaskDone();
            if (mounted) widget.onCompleted();
          } else {
            setState(() {
              _index++;
              _selected = null;
            });
            _startShowcase();
          }
        } else {
          await _ExplorerAudio.playWrongBeep();
        }
      },
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Short landscape heights can't fit the image above the choice
          // pills and button stacked vertically — lay them out side by side
          // instead, with the pills scrollable so they never overflow.
          final compact = constraints.maxHeight < 400;
          if (compact) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 2, child: Center(child: objectCard)),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Expanded(child: SingleChildScrollView(child: choices)),
                      const SizedBox(height: 12),
                      saveButton,
                    ],
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: Center(child: objectCard)),
              choices,
              const SizedBox(height: 18),
              saveButton,
            ],
          );
        },
      ),
    );
  }
}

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
  int _pageIndex = 0;
  late final List<_SteamPage> _pages;

  /// Indices of puppet cards the child has already opened, so they keep a ⭐.
  final Set<int> _seenPuppets = <int>{};

  @override
  void initState() {
    super.initState();
    _pages = _buildPages();
    _playCurrentPageAudio();
  }

  List<_SteamPage> _buildPages() {
    final pages = <_SteamPage>[];
    final materials = List<Map<String, dynamic>>.from(widget.data['materials']);
    pages.add(_SteamPage(
      type: 'materials',
      title: _Ui.materialsTitle,
      icon: '🧰',
      items: materials,
    ));
    final steps = List<Map<String, dynamic>>.from(widget.data['steps']);
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      pages.add(_SteamPage(
        type: 'step',
        stepNumber: i + 1,
        totalSteps: steps.length,
        text: (step['text'] is String
            ? step['text']
            : (step['text'] as dynamic).current) as String,
        imageAsset: step['imageAsset'] as String?,
        siAudioPath: step['siAudioPath'] as String?,
      ));
    }
    // Optional gallery of hand-shadow puppets to copy (shadow puppet activity).
    final puppets = widget.data['puppets'];
    if (puppets is List && puppets.isNotEmpty) {
      pages.add(_SteamPage(
        type: 'puppets',
        title: _Ui.puppetsTitle,
        icon: '🖐️',
        items: List<Map<String, dynamic>>.from(puppets),
        siAudioPath: widget.data['puppetsSiAudio'] as String?,
      ));
    }
    final share = widget.data['share'];
    pages.add(_SteamPage(
      type: 'share',
      text: (share is Map
          ? (share['text'] is String
              ? share['text']
              : (share['text'] as dynamic).current)
          : share) as String,
      imageAsset: share is Map ? share['imageAsset'] as String? : null,
      siAudioPath: share is Map ? share['siAudioPath'] as String? : null,
    ));
    return pages;
  }

  void _playCurrentPageAudio() {
    final page = _pages[_pageIndex];
    if (page.type == 'materials') {
      _playMaterialsSequence(page);
      return;
    }
    if (page.type == 'puppets') {
      _ExplorerAudio.speak(_Ui.puppetsHint.current,
          siAudioPath: page.siAudioPath);
      return;
    }
    _ExplorerAudio.speak(page.text, siAudioPath: page.siAudioPath);
  }

  Future<void> _playMaterialsSequence(_SteamPage page) async {
    final lang = AppLanguageScope.code;
    if (lang == 'ta' || lang == 'en') {
      final heading = lang == 'ta'
          ? (_Ui.materialsTitle.ta ?? 'தேவையானவை')
          : (_Ui.materialsTitle.en ?? 'Materials needed');
      final sentences = <String>[heading];
      for (final item in page.items ?? <Map<String, dynamic>>[]) {
        final text = item['text'];
        if (text is String && text.isNotEmpty) sentences.add(text);
      }
      if (lang == 'ta') {
        for (final sentence in sentences) {
          await TamilTts.speakAndWait(sentence);
        }
      } else {
        await _ExplorerAudio.speakEnglishSequence(sentences);
      }
      return;
    }
    final paths = <String>[];
    final title = widget.data['titleSiAudio'] as String?;
    final prompt = widget.data['promptSiAudio'] as String?;
    if (title != null) paths.add(title);
    if (prompt != null) paths.add(prompt);
    paths.add('assets/audio/little_explorer/sinhala/ui_strings/materials.mp3');
    for (final item in page.items ?? <Map<String, dynamic>>[]) {
      final p = item['siAudioPath'] as String?;
      if (p != null) paths.add(p);
    }
    if (paths.isNotEmpty) _ExplorerAudio.playSequence(paths);
  }

  void _next() {
    if (_pageIndex < _pages.length - 1) {
      setState(() => _pageIndex++);
      _playCurrentPageAudio();
    }
  }

  void _prev() {
    if (_pageIndex > 0) {
      setState(() => _pageIndex--);
      _playCurrentPageAudio();
    }
  }

  Future<void> _complete() async {
    final lang = AppLanguageScope.code;
    final siCompletion = widget.data['completionSiAudio'] as String?;
    if (lang == 'si' && siCompletion != null) {
      await _ExplorerAudio.playItemAudio(siCompletion, waitForComplete: true);
    } else if (lang == 'ta') {
      await TamilTts.speakAndWait(_Ui.challengeDone.ta ?? 'சவால் முடிந்தது');
    } else if (lang == 'en') {
      await EnglishTts.speakAndWait(
          _Ui.challengeDone.en ?? 'Challenge complete');
    } else {
      await _ExplorerAudio.playTaskDone();
    }
    if (mounted) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_pageIndex];
    final isLast = _pageIndex == _pages.length - 1;
    final isFirst = _pageIndex == 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Progress dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (i) {
              final active = i == _pageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 24 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: active
                      ? widget.color
                      : widget.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          // Page content
          Expanded(child: _buildPageContent(page)),
          const SizedBox(height: 14),
          // Navigation buttons
          Row(
            children: [
              if (!isFirst)
                Expanded(
                  child: GestureDetector(
                    onTap: _prev,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: widget.color,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            color: _darken(widget.color, 0.12),
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _Ui.prev.of(context),
                            style: TextStyle(
                              color: _darken(widget.color, 0.18),
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (!isFirst) const SizedBox(width: 12),
              Expanded(
                child: _PrimaryButton(
                  color: widget.color,
                  label: isLast
                      ? _Ui.challengeDone.of(context)
                      : _Ui.next.of(context),
                  enabled: true,
                  onTap: isLast ? _complete : _next,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(_SteamPage page) {
    switch (page.type) {
      case 'materials':
        return _buildMaterialsPage(page);
      case 'step':
        return _buildStepPage(page);
      case 'puppets':
        return _buildPuppetsPage(page);
      case 'share':
        return _buildSharePage(page);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMaterialsPage(_SteamPage page) {
    final items = page.items!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final columns = isWide ? items.length.clamp(2, 4) : 2;
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, widget.color.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: widget.color.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '${page.icon ?? '🧰'} ${_Ui.materialsTitle.of(context)}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.05 : 0.82,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final text = (item['text'] is String
                        ? item['text']
                        : (item['text'] as dynamic).current) as String;
                    final image = item['imageAsset'] as String?;
                    return GestureDetector(
                      onTap: () {
                        _ExplorerAudio.speak(
                          text,
                          siAudioPath: item['siAudioPath'] as String?,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: widget.color.withValues(alpha: 0.2),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.color.withValues(alpha: 0.09),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: image == null
                                  ? Icon(Icons.inventory_2_rounded,
                                      color: widget.color, size: 54)
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image(
                                        image: AppAssets.image(image),
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    text,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.volume_up_rounded,
                                  color: widget.color.withValues(alpha: 0.55),
                                  size: 20,
                                ),
                              ],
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
      },
    );
  }

  Widget _buildStepPage(_SteamPage page) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, widget.color.withValues(alpha: 0.06)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: widget.color.withValues(alpha: 0.15)),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _Ui.stepLabel(page.stepNumber!, page.totalSteps!, context),
                style: TextStyle(
                  color: widget.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (page.imageAsset != null)
              Flexible(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image(
                    image: AppAssets.image(page.imageAsset!),
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            if (page.imageAsset != null) const SizedBox(height: 16),
            Text(
              page.text!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hand-shadow puppet gallery ─────────────────────────────────────────────
  // A grid of "here's the hand shape, here's the shadow it makes" cards. Tapping
  // one opens it big with the how-to line read aloud; cards already opened keep
  // a ⭐ so a child can see which ones they've tried.

  Widget _buildPuppetsPage(_SteamPage page) {
    final items = page.items!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, widget.color.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: widget.color.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '${page.icon ?? '🖐️'} ${_Ui.puppetsTitle.of(context)}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                _Ui.puppetsHint.of(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _darken(widget.color, 0.15),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 3 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.15 : 1.0,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _PuppetCard(
                      name: _asText(item['name']),
                      animalAsset: item['animalAsset'] as String?,
                      imageAsset: item['imageAsset'] as String?,
                      color: widget.color,
                      seen: _seenPuppets.contains(index),
                      onTap: () => _openPuppet(index, item),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPuppet(int index, Map<String, dynamic> item) async {
    setState(() => _seenPuppets.add(index));
    final name = _asText(item['name']);
    final tip = _asText(item['tip']);
    _ExplorerAudio.speak(
      [name, tip].where((t) => t.isNotEmpty).join('. '),
      siAudioPath: item['siAudioPath'] as String?,
    );
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (_) => _PuppetHowToDialog(
        name: name,
        tip: tip,
        animalAsset: item['animalAsset'] as String?,
        imageAsset: item['imageAsset'] as String?,
        color: widget.color,
        onReplay: () => _ExplorerAudio.speak(
          [name, tip].where((t) => t.isNotEmpty).join('. '),
          siAudioPath: item['siAudioPath'] as String?,
        ),
      ),
    );
    await _ExplorerAudio.stopAll();
  }

  String _asText(dynamic value) =>
      value == null ? '' : (value is String ? value : value.current as String);

  Widget _buildSharePage(_SteamPage page) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, widget.color.withValues(alpha: 0.06)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: widget.color.withValues(alpha: 0.15)),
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
            if (page.imageAsset != null)
              Flexible(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image(
                    image: AppAssets.image(page.imageAsset!),
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),
              )
            else
              const Text('🎤', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 18),
            Text(
              page.text!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SteamPage {
  const _SteamPage({
    required this.type,
    this.title,
    this.icon,
    this.items,
    this.stepNumber,
    this.totalSteps,
    this.text,
    this.imageAsset,
    this.siAudioPath,
  });

  final String type;
  final LocalizedText? title;
  final String? icon;
  final List<Map<String, dynamic>>? items;
  final int? stepNumber;
  final int? totalSteps;
  final String? text;
  final String? imageAsset;
  final String? siAudioPath;
}

/// One hand-shadow puppet in the gallery grid: the photo of the hands and the
/// shadow they cast, with the animal's name underneath.
class _PuppetCard extends StatelessWidget {
  const _PuppetCard({
    required this.name,
    required this.animalAsset,
    required this.imageAsset,
    required this.color,
    required this.seen,
    required this.onTap,
  });

  final String name;

  /// Small picture of the animal itself (not the shadow), shown beside the
  /// name so a child knows what the shadow is meant to be.
  final String? animalAsset;
  final String? imageAsset;
  final Color color;
  final bool seen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: seen ? color : color.withValues(alpha: 0.22),
            width: seen ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.12),
              blurRadius: 9,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: imageAsset == null
                          ? Container(
                              color: color.withValues(alpha: 0.1),
                              child: Icon(Icons.back_hand_rounded,
                                  color: color, size: 44),
                            )
                          : Image(
                              image: AppAssets.image(imageAsset!),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  if (seen)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('⭐',
                            style: TextStyle(fontSize: 14, height: 1)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (animalAsset != null)
                  Image(
                    image: AppAssets.image(animalAsset!),
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                if (animalAsset != null) const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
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

/// Full-size view of one puppet: the hand photo big enough to copy, plus the
/// one-line how-to (also read aloud) and a replay button.
class _PuppetHowToDialog extends StatelessWidget {
  const _PuppetHowToDialog({
    required this.name,
    required this.tip,
    required this.animalAsset,
    required this.imageAsset,
    required this.color,
    required this.onReplay,
  });

  final String name;
  final String tip;
  final String? animalAsset;
  final String? imageAsset;
  final Color color;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, color.withValues(alpha: 0.1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: imageAsset == null
                        ? Container(
                            height: 160,
                            color: color.withValues(alpha: 0.1),
                            child: Icon(Icons.back_hand_rounded,
                                color: color, size: 64),
                          )
                        : Image(
                            image: AppAssets.image(imageAsset!),
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onReplay,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.volume_up_rounded,
                            color: color, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (animalAsset != null)
                    Image(
                      image: AppAssets.image(animalAsset!),
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                    ),
                  if (animalAsset != null) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tip,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              _PrimaryButton(
                color: color,
                label: _Ui.ok.of(context),
                enabled: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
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
  bool _showPromise = false;
  _OptionShowcase? _showcase;
  int? _showcaseIndex;

  @override
  void initState() {
    super.initState();
    final itemCount = (widget.data['choices'] as List?)?.length ?? 0;
    if (itemCount > 0) {
      _showcase = _OptionShowcase(
        itemCount: itemCount,
        onIndexChanged: (i) {
          if (mounted) setState(() => _showcaseIndex = i);
        },
      )..play();
    }
    final lang = AppLanguageScope.code;
    final mission = widget.data['mission'] as String?;
    final missionSiAudio = widget.data['missionSiAudio'] as String?;
    if ((lang == 'si' && missionSiAudio != null) ||
        ((lang == 'ta' || lang == 'en') &&
            mission != null &&
            mission.isNotEmpty)) {
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted) {
          _ExplorerAudio.speak(mission, siAudioPath: missionSiAudio);
        }
      });
    }
  }

  @override
  void dispose() {
    _showcase?.cancel();
    super.dispose();
  }

  void _goToPromise() {
    setState(() => _showPromise = true);
    _ExplorerAudio.speak(widget.data['promise'] as String?,
        siAudioPath: widget.data['promiseSiAudio'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    if (_showPromise) return _buildPromiseScreen(context);
    return _buildMissionScreen(context);
  }

  Widget _buildMissionScreen(BuildContext context) {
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
              children: choices.asMap().entries.map((entry) {
                final choice = entry.value;
                final selected = _selectedUnsafe.contains(choice['label']);
                return _ShowcasePop(
                  active: _showcaseIndex == entry.key,
                  color: widget.color,
                  child: _PillChoice(
                    label: choice['label'],
                    emoji: choice['emoji'],
                    imageAsset: choice['imageAsset'] as String?,
                    selected: selected,
                    color: widget.color,
                    onTap: () {
                      final isSafe = choice['safe'] == true;
                      if (isSafe) {
                        _ExplorerAudio.playWrongSound();
                        return;
                      }
                      _ExplorerAudio.speak(choice['label'] as String?,
                          siAudioPath: choice['siAudioPath'] as String?);
                      _showcase?.cancel();
                      setState(() {
                        _showcaseIndex = null;
                        if (selected) {
                          _selectedUnsafe.remove(choice['label']);
                        } else {
                          _selectedUnsafe.add(choice['label']);
                        }
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            color: widget.color,
            label: _Ui.next.of(context),
            enabled: _selectedUnsafe.isNotEmpty,
            onTap: () async {
              final isCorrect = _selectedUnsafe.containsAll(unsafeLabels) &&
                  _selectedUnsafe.length == unsafeLabels.length;
              if (isCorrect) {
                await _ExplorerAudio.playCorrectBeep();
                if (mounted) _goToPromise();
              } else {
                await _ExplorerAudio.playWrongBeep();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPromiseScreen(BuildContext context) {
    final promiseImageAsset = widget.data['promiseImageAsset'] as String?;

    // Scrollable + centered rather than Spacer-based: the fixed 200x200
    // image plus text card doesn't fit the shorter available height in
    // landscape, so this scrolls instead of overflowing there while still
    // centering nicely whenever it does fit (tall portrait phones/tablets).
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: _buildPromiseContent(context, promiseImageAsset),
          ),
        );
      },
    );
  }

  Widget _buildPromiseContent(BuildContext context, String? promiseImageAsset) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (promiseImageAsset != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image(
              image: AppAssets.image(promiseImageAsset),
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
          ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                widget.color.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.25),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                _Ui.promisePrefix.of(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: widget.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.data['promise'],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _PrimaryButton(
          color: widget.color,
          label: _Ui.saveEcoMission.of(context),
          enabled: true,
          onTap: () async {
            await _ExplorerAudio.playTaskDone();
            if (mounted) widget.onCompleted();
          },
        ),
      ],
    );
  }
}

class _AudioReplayButton extends StatelessWidget {
  const _AudioReplayButton({
    required this.color,
    required this.onTap,
    this.size = 36,
  });

  final Color color;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
        ),
        child: Icon(Icons.volume_up_rounded, color: color, size: size * 0.55),
      ),
    );
  }
}

class _ObjectCard extends StatelessWidget {
  const _ObjectCard({
    required this.item,
    required this.color,
    this.onReplay,
  });

  final Map<String, dynamic> item;
  final Color color;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          item['imageAsset'] != null
              ? Image(
                  image: AppAssets.image(item['imageAsset']),
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text(item['emoji'] ?? '',
                      style: const TextStyle(fontSize: 80)),
                )
              : Text(item['emoji'] ?? '', style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    item['name'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      decoration: TextDecoration.none,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              if (onReplay != null) ...[
                const SizedBox(width: 4),
                _AudioReplayButton(
                  color: color,
                  onTap: onReplay!,
                  size: 28,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PillChoice extends StatelessWidget {
  const _PillChoice({
    required this.label,
    this.emoji,
    this.imageAsset,
    required this.selected,
    required this.color,
    required this.onTap,
    this.showHint = false,
  });

  final String label;
  final String? emoji;
  final String? imageAsset;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final card = imageAsset != null ? _buildImageCard() : _buildEmojiCard();
    // Pulses (same glow used on Little Explorer's own animal hotspots)
    // until this answer is chosen.
    return AnimalTapHint(
      active: showHint && !selected && onTap != null,
      color: color,
      borderRadius: BorderRadius.circular(imageAsset != null ? 20 : 22),
      child: card,
    );
  }

  Widget _buildImageCard() {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: 0.6),
            width: selected ? 3.5 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? color.withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.1),
              blurRadius: selected ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(image: AppAssets.image(imageAsset!), fit: BoxFit.cover),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 28, 8, 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (selected)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiCard() {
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
          boxShadow: [
            BoxShadow(
              color: selected
                  ? color.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: selected ? 12 : 8,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 38)),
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

class _PrimaryButton extends StatefulWidget {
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
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = widget.enabled ? widget.color : Colors.grey.shade400;
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel:
          widget.enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _lighten(effectiveColor, 0.08),
                effectiveColor,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: effectiveColor.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoQuizCompletionOverlay extends StatefulWidget {
  const _VideoQuizCompletionOverlay({
    required this.color,
    required this.onContinue,
  });

  final Color color;
  final VoidCallback onContinue;

  @override
  State<_VideoQuizCompletionOverlay> createState() =>
      _VideoQuizCompletionOverlayState();
}

class _VideoQuizCompletionOverlayState
    extends State<_VideoQuizCompletionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.55),
        child: Center(
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: _controller,
              curve: Curves.elasticOut,
            ),
            child: Container(
              width: 330,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFEF5), Colors.white],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFFFD54F), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: const Color(0xFFFFD700), width: 4),
                    ),
                    child: const Icon(
                      Icons.quiz_rounded,
                      color: Color(0xFFFFB300),
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _Ui.videoQuestionsDone.of(context),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _darken(widget.color, 0.16),
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _Ui.videoQuestionsDoneBody.of(context),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  AnimalTapHint(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.onContinue,
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.color,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          _Ui.nextActivity.of(context),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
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
      ),
    );
  }
}

class _CompletionOverlay extends StatefulWidget {
  const _CompletionOverlay({
    required this.title,
    required this.color,
    required this.onClose,
  });

  final String title;
  final Color color;
  final VoidCallback onClose;

  @override
  State<_CompletionOverlay> createState() => _CompletionOverlayState();
}

class _CompletionOverlayState extends State<_CompletionOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _scale;
  late final AnimationController _particles;
  late final AnimationController _starBounce;
  late final Animation<double> _scaleAnim;
  late final List<_CelebrationParticle> _celebrationParticles;

  @override
  void initState() {
    super.initState();
    _scale = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = CurvedAnimation(parent: _scale, curve: Curves.elasticOut);

    _particles = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _starBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    final rng = math.Random();
    _celebrationParticles = List.generate(
      35,
      (i) => _CelebrationParticle(
        angle: rng.nextDouble() * 2 * math.pi,
        speed: rng.nextDouble() * 160 + 60,
        radius: rng.nextDouble() * 7 + 3,
        color: _celebrationColors[i % _celebrationColors.length],
      ),
    );

    _scale.forward();
    _particles.forward();
  }

  static const _celebrationColors = [
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
    Color(0xFF6BCB77),
    Color(0xFF4D96FF),
    Color(0xFFFF6B9D),
    Color(0xFFC084FC),
    Color(0xFFFFA94D),
    Color(0xFF38D9A9),
  ];

  @override
  void dispose() {
    _scale.dispose();
    _particles.dispose();
    _starBounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _particles,
              builder: (context, _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _CelebrationPainter(
                    _celebrationParticles,
                    _particles.value,
                  ),
                );
              },
            ),
            Center(
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 340,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFEF5), Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(
                      color: const Color(0xFFFFD54F),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 32,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _starBounce,
                        builder: (context, child) {
                          final t =
                              Curves.easeInOut.transform(_starBounce.value);
                          return Transform.scale(
                            scale: 1.0 + 0.04 * t,
                            child: child,
                          );
                        },
                        child: Container(
                          width: 126,
                          height: 126,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFFF3CD),
                            border: Border.all(
                              color: const Color(0xFFFFD700),
                              width: 5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x88FFD700),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Image(
                            image:
                                AppAssets.image('assets/images/baby_proud.png'),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.stars_rounded,
                              size: 76,
                              color: Color(0xFFFFD700),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _Ui.evidenceSaved.of(context),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1B7F5A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _darken(widget.color, 0.16),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _Ui.evidenceBody.of(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3CD),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFFFFD54F),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFB300),
                              size: 24,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              _Ui.explorerStar.of(context),
                              style: const TextStyle(
                                color: Color(0xFF8D5A00),
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _lighten(widget.color, 0.08),
                                widget.color,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: widget.color.withValues(alpha: 0.38),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: widget.onClose,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_Ui.ok.of(context)),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CelebrationParticle {
  const _CelebrationParticle({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.color,
  });

  final double angle;
  final double speed;
  final double radius;
  final Color color;
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter(this.particles, this.progress);

  final List<_CelebrationParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final distance = p.speed * progress;
      final x = center.dx + math.cos(p.angle) * distance;
      final y = center.dy + math.sin(p.angle) * distance;
      final alpha = (1.0 - progress).clamp(0.0, 1.0);

      paint.color = p.color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), p.radius, paint);

      paint.color = p.color.withValues(alpha: alpha * 0.3);
      canvas.drawCircle(Offset(x, y), p.radius * 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter old) => true;
}

// ── Translated UI strings ─────────────────────────────────────────────────────

class _Ui {
  _Ui._();
  static const quizCorrect = LocalizedText(
    '🌟 නියමයි! හරියටම හිතුවා!',
    ta: '🌟 அருமை! சரியாக யோசித்தீர்கள்!',
    en: '🌟 Great! You got it right!',
  );
  static const quizWrong = LocalizedText(
    '💛 තව ටිකක් හිතමු. නැවත උත්සාහ කරමු!',
    ta: '💛 இன்னும் யோசிப்போம். மீண்டும் முயற்சிப்போம்!',
    en: '💛 Let\'s think more. Try again!',
  );
  static const saveEvidence = LocalizedText('සාක්ෂි සුරකින්න',
      ta: 'சான்றுகளை சேமி', en: 'Save evidence');
  static const nextExperiment = LocalizedText('ඊළඟ පරීක්ෂණය',
      ta: 'அடுத்த பரிசோதனை', en: 'Next experiment');
  static const saveObservation = LocalizedText('නිරීක්ෂණය සුරකින්න',
      ta: 'அவதானிப்பை சேமி', en: 'Save observation');
  static const save = LocalizedText('සුරකින්න', ta: 'சேமி', en: 'Save');
  static const next = LocalizedText('ඊළඟ', ta: 'அடுத்தது', en: 'Next');
  static const challengeDone = LocalizedText('අභියෝගය සම්පූර්ණයි',
      ta: 'சவால் முடிந்தது', en: 'Challenge complete');
  static const saveEcoMission = LocalizedText('පරිසර මෙහෙයුම සුරකින්න',
      ta: 'சுற்றுச்சூழல் பணியை சேமி', en: 'Save eco mission');
  static const evidenceSaved =
      LocalizedText('නියමයි!', ta: 'அருமை!', en: 'Great job!');
  static const evidenceBody = LocalizedText(
    'හොඳට කළා! ⭐',
    ta: 'நன்றாக செய்தீர்கள்! ⭐',
    en: 'Well done! ⭐',
  );
  static const explorerStar = LocalizedText(
    'අලුත් ගවේෂක තරුවක්!',
    ta: 'புதிய ஆய்வாளர் நட்சத்திரம்!',
    en: 'New Explorer Star!',
  );
  static const videoQuestionsDone = LocalizedText(
    'ප්‍රශ්න අවසන්!',
    ta: 'கேள்விகள் முடிந்தன!',
    en: 'Questions Complete!',
  );
  static const videoQuestionsDoneBody = LocalizedText(
    'නියමයි! දැන් ඊළඟ ක්‍රියාකාරකම කරමු.',
    ta: 'அருமை! இப்போது அடுத்த செயல்பாட்டைச் செய்வோம்.',
    en: 'Great work! Now let\'s continue to the next activity.',
  );
  static const nextActivity = LocalizedText(
    'ඊළඟ ක්‍රියාකාරකම',
    ta: 'அடுத்த செயல்பாடு',
    en: 'Next Activity',
  );
  static const ok = LocalizedText('හරි', ta: 'சரி', en: 'OK');
  static const videoLoadFailed = LocalizedText('වීඩියෝව load වුණේ නැහැ',
      ta: 'வீடியோ ஏற்றப்படவில்லை', en: 'Video failed to load');
  static const diaryPrefix =
      LocalizedText('දිනපොත:', ta: 'நாட்குறிப்பு:', en: 'Diary:');
  static const promisePrefix =
      LocalizedText('පොරොන්දුව:', ta: 'உறுதிமொழி:', en: 'Promise:');
  static const materialsTitle =
      LocalizedText('අවශ්‍ය දේ', ta: 'தேவையானவை', en: 'Materials needed');
  static const floatLabel =
      LocalizedText('පාවෙයි', ta: 'மிதக்கும்', en: 'Floats');
  static const sinkLabel = LocalizedText('ගිලෙයි', ta: 'மூழ்கும்', en: 'Sinks');
  static const prev = LocalizedText('ආපසු', ta: 'பின்', en: 'Back');
  static const puppetsTitle = LocalizedText('සෙවන රූකඩ හදමු',
      ta: 'நிழல் பொம்மைகள் செய்வோம்', en: 'Let\'s make shadow puppets');
  static const puppetsHint = LocalizedText(
    'රූකඩයක් තට්ටු කරලා හදන හැටි බලමු!',
    ta: 'ஒரு பொம்மையை தட்டி எப்படி செய்வது என்று பார்ப்போம்!',
    en: 'Tap a puppet to see how to make it!',
  );

  static String stepLabel(int step, int total, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'படி $step/$total',
      'en' => 'Step $step/$total',
      _ => 'පියවර $step/$total',
    };
  }

  static String videoQuestion(int index, int total, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'வீடியோ கேள்வி ${index + 1}/$total',
      'en' => 'Video question ${index + 1}/$total',
      _ => 'වීඩියෝ ප්‍රශ්නය ${index + 1}/$total',
    };
  }
}

// ── Answer-option showcase ────────────────────────────────────────────────────
// Kids kept tapping several answer options at once instead of looking at one
// at a time, so every activity with a grid of answer-image cards runs this
// once (and again whenever a new question/object/round appears): each option
// pops to the front in turn, then settles back, before the child is expected
// to choose.

/// Drives a one-time sequence over [itemCount] positions, calling
/// [onIndexChanged] with 0, 1, 2, ... in turn (holding each for
/// [stepDuration]) and finally `null`. Call [cancel] to stop early — e.g. once
/// the child has already picked an answer, so the spotlight doesn't keep
/// cycling after that.
class _OptionShowcase {
  _OptionShowcase({
    required this.itemCount,
    required this.onIndexChanged,
  });

  final int itemCount;
  final ValueChanged<int?> onIndexChanged;
  static const stepDuration = Duration(milliseconds: 650);
  bool _cancelled = false;

  Future<void> play() async {
    for (var i = 0; i < itemCount && !_cancelled; i++) {
      onIndexChanged(i);
      await Future.delayed(stepDuration);
    }
    if (!_cancelled) onIndexChanged(null);
  }

  void cancel() => _cancelled = true;
}

/// Wraps an already-built answer-option card so it can pop to the front —
/// purely visual, never intercepts taps, so it can wrap any card unchanged.
class _ShowcasePop extends StatelessWidget {
  const _ShowcasePop({
    required this.active,
    required this.color,
    required this.child,
  });

  final bool active;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.16 : 1.0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.55),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ]
              : const [],
        ),
        child: child,
      ),
    );
  }
}

// ── Explorer Audio Helper ─────────────────────────────────────────────────────

class _ExplorerAudio {
  static final _player = AudioPlayer();
  static Completer<void>? _playbackCancelled;

  /// Speak a sequence of English sentences one after another, awaiting each
  /// one so they don't overlap — mirrors [playSequence] for si/ta.
  static Future<void> speakEnglishSequence(List<String> texts) async {
    for (final text in texts) {
      if (text.isEmpty) continue;
      await EnglishTts.speakAndWait(text);
    }
  }

  static Completer<void>? _sequenceCompleter;
  static bool _sequenceCancelled = false;

  static Future<void> awaitSequenceComplete() async {
    final c = _sequenceCompleter;
    if (c != null && !c.isCompleted) await c.future;
  }

  /// Narrates [text] via TTS for Tamil/English, or plays [siAudioPath] for
  /// Sinhala — the single entry point for item names, labels, questions,
  /// instructions, etc. [text] should already be resolved for the active
  /// locale (e.g. via `resolveLocalizedData`, which every activity's `data`
  /// map has already been through by the time these widgets see it), so the
  /// same expression used to read the label/name also gives the right TTS
  /// text with no extra per-language field needed.
  static Future<void> speak(String? text,
      {String? siAudioPath, bool waitForComplete = false}) async {
    final lang = AppLanguageScope.code;
    if (lang == 'en') {
      if (text == null || text.isEmpty) return;
      _sequenceCancelled = true;
      if (waitForComplete) {
        await EnglishTts.speakAndWait(text);
      } else {
        EnglishTts.speak(text);
      }
      return;
    }
    if (lang == 'ta') {
      if (text == null || text.isEmpty) return;
      _sequenceCancelled = true;
      if (waitForComplete) {
        await TamilTts.speakAndWait(text);
      } else {
        await TamilTts.speak(text);
      }
      return;
    }
    await playItemAudio(siAudioPath, waitForComplete: waitForComplete);
  }

  /// Plays a recorded Sinhala clip — the only language that still uses
  /// recorded voice-overs here; Tamil/English go through [speak] instead.
  static Future<void> playItemAudio(String? siAudioPath,
      {bool waitForComplete = false}) async {
    _sequenceCancelled = true;
    if (AppLanguageScope.code != 'si' || siAudioPath == null) return;
    final rel = siAudioPath.startsWith('assets/')
        ? siAudioPath.replaceFirst('assets/', '')
        : siAudioPath;
    try {
      _cancelPlaybackWait();
      await _player.stop();
      final cancellation = Completer<void>();
      _playbackCancelled = cancellation;
      await _player.play(AppAssets.audioSource(rel));
      if (waitForComplete) {
        await _awaitPlayback(cancellation.future);
      }
      if (identical(_playbackCancelled, cancellation)) {
        _playbackCancelled = null;
      }
    } catch (_) {}
  }

  static Future<void> stopAll() async {
    _sequenceCancelled = true;
    _cancelPlaybackWait();
    await Future.wait([
      _player.stop(),
      EnglishTts.stop(),
      TamilTts.stop(),
    ]);
  }

  static Future<void> playCorrectBeep() async {
    await _play('audio/correct.mp3', waitForComplete: true);
  }

  static Future<void> playWrongBeep() async {
    final lang = AppLanguageScope.code;
    if (lang == 'si') {
      await _play(
        'assets/audio/little_explorer/sinhala/ui_strings/think_more_try_again.mp3',
        waitForComplete: true,
      );
    } else if (lang == 'ta') {
      await TamilTts.speakAndWait('மீண்டும் யோசி!');
    } else {
      await _play('audio/wrong.mp3', waitForComplete: true);
    }
  }

  static Future<void> playWrongSound() async {
    await _play('audio/wrong.mp3', waitForComplete: true);
  }

  static Future<void> playTaskDone() async {
    final lang = AppLanguageScope.code;
    if (lang == 'si') {
      await _play(
        'assets/audio/little_explorer/sinhala/ui_strings/great_you_got_it_right.mp3',
        waitForComplete: true,
      );
    } else if (lang == 'ta') {
      await TamilTts.speakAndWait('அருமை! சரியாகச் செய்தாய்!');
    } else {
      await _play('audio/correct.mp3', waitForComplete: true);
    }
  }

  static Future<void> playSequence(List<String> assetPaths) async {
    _sequenceCancelled = false;
    _sequenceCompleter = Completer<void>();
    try {
      for (final assetPath in assetPaths) {
        if (_sequenceCancelled) break;
        await _play(assetPath, waitForComplete: true);
      }
    } finally {
      if (_sequenceCompleter != null && !_sequenceCompleter!.isCompleted) {
        _sequenceCompleter!.complete();
      }
      _sequenceCompleter = null;
    }
  }

  static Future<void> _awaitPlayback(Future<void> cancellation) async {
    try {
      // A missing/unreachable asset can leave both streams silent forever
      // (no error event fires) — cap the wait so callers relying on this to
      // gate the UI (e.g. unlocking an activity) can never hang.
      // Do not treat `stopped` as completion: every new clip deliberately
      // stops the previous source first, and that stale event can otherwise
      // make a question return immediately and get interrupted by option 1.
      await Future.any([
        _player.onPlayerComplete.first,
        cancellation,
      ]).timeout(const Duration(seconds: 15));
    } catch (_) {}
  }

  static void _cancelPlaybackWait() {
    final cancellation = _playbackCancelled;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
    _playbackCancelled = null;
  }

  static Future<void> _play(
    String assetPath, {
    bool waitForComplete = false,
  }) async {
    try {
      _cancelPlaybackWait();
      await _player.stop();
      final cancellation = Completer<void>();
      _playbackCancelled = cancellation;
      final relativePath = assetPath.startsWith('assets/')
          ? assetPath.replaceFirst('assets/', '')
          : assetPath;
      await _player.play(AppAssets.audioSource(relativePath));
      if (waitForComplete) {
        await _awaitPlayback(cancellation.future);
      }
      if (identical(_playbackCancelled, cancellation)) {
        _playbackCancelled = null;
      }
    } catch (_) {}
  }
}

// ─────────────────────────────────────────────────────────────────────────────

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
