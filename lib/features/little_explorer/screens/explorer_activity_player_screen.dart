import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/services/learning_progress_service.dart';
import '../data/little_explorer_data.dart';
import '../models/explorer_activity.dart';
import '../widgets/explorer_background.dart';
import '../widgets/explorer_stars_badge.dart';
import '../widgets/explorer_title_bar.dart';
import 'animal_exploration_screen.dart';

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
  int _videoIndex = 0;
  bool _introAudioPlayed = false;

  /// When the child opened this activity — used to report time spent to the
  /// parent progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();
  late _ActivityPhase _phase;
  late final FlutterTts _tts;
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

  @override
  void initState() {
    super.initState();
    _phase = widget.activity.videoPaths.isNotEmpty
        ? _ActivityPhase.videoIntro
        : _ActivityPhase.mainActivity;
    if (_phase == _ActivityPhase.videoIntro) {
      _setLandscape();
    } else {
      _setPortrait();
      _scheduleIntroAudio();
    }
    _tts = FlutterTts();
    _initTts();
  }

  void _scheduleIntroAudio() {
    if (_introAudioPlayed) return;
    _introAudioPlayed = true;
    if (AppLanguageScope.code != 'si') return;
    final paths = widget.activity.siIntroAudio;
    if (paths.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ExplorerAudio.playSequence(paths);
    });
  }

  Future<void> _initTts() async {
    final lang = AppLanguageScope.code;
    final ttsLang = switch (lang) {
      'ta' => 'ta-IN',
      'en' => 'en-US',
      _ => 'si-LK',
    };
    try {
      final available = await _tts.isLanguageAvailable(ttsLang);
      await _tts.setLanguage(available ? ttsLang : lang);
    } catch (_) {}
    await _tts.setSpeechRate(lang == 'si' ? 0.42 : 0.35);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  Future<void> _toggleSpeak() async {
    if (_speaking) {
      await _tts.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }

    if (widget.activity.type == ExplorerActivityType.animalExploration) {
      setState(() => _speaking = true);
      await _animalKey.currentState?.replayIntroAudio();
      if (mounted) setState(() => _speaking = false);
      return;
    }

    setState(() => _speaking = true);
    await _tts.speak(widget.activity.prompt.current);
  }

  @override
  void dispose() {
    _tts.stop();
    // Restore portrait when returning to the zone list screen.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _onVideoFinished() {
    final videos = widget.activity.videoPaths;
    if (_videoIndex < videos.length - 1) {
      setState(() => _videoIndex++);
      return;
    }
    _setPortrait();
    final questions = widget.activity.data['videoQuestions'] as List?;
    final nextPhase = (questions != null && questions.isNotEmpty)
        ? _ActivityPhase.videoQuiz
        : _ActivityPhase.mainActivity;
    setState(() => _phase = nextPhase);
    if (nextPhase == _ActivityPhase.mainActivity) _scheduleIntroAudio();
  }

  void _onQuizDone() {
    setState(() => _phase = _ActivityPhase.mainActivity);
    _scheduleIntroAudio();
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
      return _VideoIntroScreen(
        key: ValueKey(_videoIndex),
        videoPath: videos[_videoIndex],
        voiceOverPath: voiceOver,
        title: widget.activity.title.of(context),
        color: widget.color,
        stepIndex: _videoIndex,
        stepCount: videos.length,
        onFinished: _onVideoFinished,
      );
    }

    if (_phase == _ActivityPhase.videoQuiz) {
      return _VideoQuizScreen(
        questions: List<Map<String, dynamic>>.from(resolved['videoQuestions']),
        audioPaths: _videoQuestionAudioPaths(widget.activity),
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
                  Expanded(child: _activityBody(resolved)),
                  if (!isLandscape)
                    _ExplorerMascotBar(
                      text: widget.activity.prompt.of(context),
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
        );
      case ExplorerActivityType.observationJournal:
        return _ObservationJournal(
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
    _ExplorerAudio.playActivityDone();
    setState(() => _completed = true);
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
    this.voiceOverPath,
    super.key,
  });

  final String videoPath;
  final String? voiceOverPath;
  final String title;
  final Color color;

  /// Position of this video within the activity's video sequence (0-based).
  final int stepIndex;

  /// Total number of videos in the activity's video sequence.
  final int stepCount;
  final VoidCallback onFinished;

  @override
  State<_VideoIntroScreen> createState() => _VideoIntroScreenState();
}

class _VideoIntroScreenState extends State<_VideoIntroScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initFuture;
  bool _videoEnded = false;
  bool _showTapIcon = false;
  AudioPlayer? _voiceOverPlayer;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath);
    _initFuture = _controller.initialize().then((_) {
      _controller.addListener(_onUpdate);
      if (AppLanguageScope.code != 'si') {
        _controller.setVolume(0);
      }
      if (mounted) {
        setState(() {});
        _controller.play();
        _playVoiceOver();
      }
    });
  }

  Future<void> _playVoiceOver() async {
    final path = widget.voiceOverPath;
    if (path == null) return;
    _voiceOverPlayer = AudioPlayer();
    try {
      await _voiceOverPlayer!.setAudioContext(AudioContext(
        iOS: AudioContextIOS(
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
        android: AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
        ),
      ));
      final relativePath =
          path.startsWith('assets/') ? path.replaceFirst('assets/', '') : path;
      await _voiceOverPlayer!.play(AssetSource(relativePath));
    } catch (_) {}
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
    _voiceOverPlayer?.stop();
    _voiceOverPlayer?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
      _voiceOverPlayer?.pause();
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
                onTap: _togglePlay,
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

          // Circular next button — bottom left (covers Gemini overlay)
          Positioned(
            bottom: 2,
            right: 52,
            child: SafeArea(
              child: GestureDetector(
                onTap: widget.onFinished,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: widget.color,
                    size: 28,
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

// Video quiz screen

class _VideoQuizScreen extends StatefulWidget {
  const _VideoQuizScreen({
    required this.questions,
    required this.audioPaths,
    required this.color,
    required this.onDone,
  });

  final List<Map<String, dynamic>> questions;
  final List<List<String>> audioPaths;
  final Color color;
  final VoidCallback onDone;

  @override
  State<_VideoQuizScreen> createState() => _VideoQuizScreenState();
}

class _VideoQuizScreenState extends State<_VideoQuizScreen> {
  int _index = 0;
  bool? _correct;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playQuestionAudio());
  }

  Future<void> _playQuestionAudio() async {
    if (_index >= widget.audioPaths.length) return;
    await _ExplorerAudio.playSequence(widget.audioPaths[_index]);
  }

  void _onChoice(bool correct) {
    if (_advancing) return;
    setState(() => _correct = correct);
    if (correct) {
      _ExplorerAudio.playCorrectBeep();
      _advancing = true;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        if (_index < widget.questions.length - 1) {
          setState(() {
            _index++;
            _correct = null;
            _advancing = false;
          });
          _playQuestionAudio();
        } else {
          _ExplorerAudio.playTaskDone();
          widget.onDone();
        }
      });
    } else {
      _ExplorerAudio.playWrongBeep();
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _correct = null);
      });
    }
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
            final answerCards = options.map((opt) {
              final isCorrect = opt['correct'] as bool;
              return _QuizAnswerCard(
                emoji: opt['emoji'] as String,
                label: opt['label'] as String,
                color: widget.color,
                isCorrectAnswer: isCorrect,
                answeredCorrectly: _correct,
                onTap: wasAnswered
                    ? null
                    : () {
                        _ExplorerAudio.playItemAudio(
                            opt['siAudioPath'] as String?);
                        _onChoice(isCorrect);
                      },
              );
            }).toList();

            final compactAnswerButtons = options.map((opt) {
              final isCorrect = opt['correct'] as bool;
              return _QuizCompactAnswerButton(
                emoji: opt['emoji'] as String,
                label: opt['label'] as String,
                color: widget.color,
                isCorrectAnswer: isCorrect,
                answeredCorrectly: _correct,
                onTap: wasAnswered
                    ? null
                    : () {
                        _ExplorerAudio.playItemAudio(
                            opt['siAudioPath'] as String?);
                        _onChoice(isCorrect);
                      },
              );
            }).toList();

            final quizContent = compact
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _QuizQuestionGarden(
                          question: q['question'] as String,
                          color: widget.color,
                          index: _index,
                          total: widget.questions.length,
                          compact: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: compactAnswerButtons
                              .map(
                                (card) => Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: card,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _QuizQuestionGarden(
                        question: q['question'] as String,
                        color: widget.color,
                        index: _index,
                        total: widget.questions.length,
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Row(
                          children: answerCards
                              .map(
                                (card) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7),
                                    child: card,
                                  ),
                                ),
                              )
                              .toList(),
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

class _QuizQuestionGarden extends StatelessWidget {
  const _QuizQuestionGarden({
    required this.question,
    required this.color,
    required this.index,
    required this.total,
    this.compact = false,
  });

  final String question;
  final Color color;
  final int index;
  final int total;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 0 : 170),
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.08),
            const Color(0xFFFFF7EA),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withValues(alpha: 0.24), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.13),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: compact ? -4 : 2,
            top: compact ? -8 : -10,
            child: Text('🦋', style: TextStyle(fontSize: compact ? 24 : 30)),
          ),
          Positioned(
            left: compact ? -2 : 4,
            bottom: compact ? -5 : -2,
            child: Text('🌸', style: TextStyle(fontSize: compact ? 20 : 26)),
          ),
          Row(
            children: [
              Image.asset(
                'assets/images/bunny_happy_face.png',
                width: compact ? 60 : 72,
                height: compact ? 60 : 72,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    Text('🐰', style: TextStyle(fontSize: compact ? 46 : 56)),
              ),
              SizedBox(width: compact ? 12 : 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _Ui.questionBadge(index, total, context),
                          style: TextStyle(
                            color: color,
                            fontSize: compact ? 11 : 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    Text(
                      question,
                      textAlign: TextAlign.center,
                      maxLines: compact ? 3 : 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _darken(color, 0.18),
                        fontSize: compact ? 17 : 22,
                        height: compact ? 1.15 : 1.22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
  });

  final String emoji;
  final String label;
  final Color color;
  final bool isCorrectAnswer;
  final bool? answeredCorrectly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final answered = answeredCorrectly != null;
    final showCorrect = answered && isCorrectAnswer;
    final showWrong =
        answered && !isCorrectAnswer && answeredCorrectly == false;
    final borderColor = showCorrect
        ? Colors.green.shade500
        : showWrong
            ? Colors.orange.shade400
            : color.withValues(alpha: 0.26);
    final cardTint = showCorrect
        ? Colors.green.shade50
        : showWrong
            ? Colors.orange.shade50
            : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: showCorrect ? 1.04 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cardTint,
                color.withValues(alpha: showCorrect ? 0.14 : 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: borderColor, width: showCorrect ? 4 : 3),
            boxShadow: [
              BoxShadow(
                color: borderColor.withValues(alpha: 0.20),
                blurRadius: showCorrect ? 18 : 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 4,
                top: 2,
                child: Text(
                  showCorrect
                      ? '🌟'
                      : showWrong
                          ? '💭'
                          : '🍃',
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 54)),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: showCorrect
                            ? Colors.green.shade700
                            : _darken(color, 0.22),
                        fontSize: 17,
                        height: 1.18,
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
  });

  final String emoji;
  final String label;
  final Color color;
  final bool isCorrectAnswer;
  final bool? answeredCorrectly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final answered = answeredCorrectly != null;
    final showCorrect = answered && isCorrectAnswer;
    final showWrong =
        answered && !isCorrectAnswer && answeredCorrectly == false;
    final borderColor = showCorrect
        ? Colors.green.shade500
        : showWrong
            ? Colors.orange.shade400
            : color.withValues(alpha: 0.34);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: showCorrect
              ? Colors.green.shade50
              : showWrong
                  ? Colors.orange.shade50
                  : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: showCorrect ? 3 : 2),
          boxShadow: [
            BoxShadow(
              color: borderColor.withValues(alpha: 0.16),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: 0,
              top: -2,
              child: Text(
                showCorrect
                    ? '🌟'
                    : showWrong
                        ? '💭'
                        : '🍃',
                style: const TextStyle(fontSize: 16),
              ),
            ),
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: showCorrect
                          ? Colors.green.shade700
                          : _darken(color, 0.2),
                      fontSize: 16,
                      height: 1.15,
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
        border: Border.all(color: color.withValues(alpha: 0.12), width: 2),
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
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
  int _lastPlayedIndex = -1;

  @override
  void initState() {
    super.initState();
    final audioPath = widget.data['predictionQuestionSiAudio'] as String?;
    if (audioPath != null && AppLanguageScope.code == 'si') {
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted) _ExplorerAudio.playItemAudio(audioPath);
      });
    }
  }

  void _playObjectAudio(int index) {
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    if (index < 0 || index >= objects.length || index == _lastPlayedIndex) return;
    _lastPlayedIndex = index;
    _ExplorerAudio.playItemAudio(objects[index]['siAudioPath'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    final objects = List<Map<String, dynamic>>.from(widget.data['objects']);
    final object = objects[_index];
    final done = _evidence.length == objects.length;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playObjectAudio(_index);
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;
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
            // Portrait: original vertical layout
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
                label: done
                    ? _Ui.saveEvidence.of(context)
                    : _Ui.nextExperiment.of(context),
                enabled: _prediction != null && _observed != null,
                onTap: () {
                  _evidence.add('${object['name']}: $_prediction → $_observed');
                  if (_index == objects.length - 1) {
                    _ExplorerAudio.playTaskDone();
                    Future.delayed(
                        const Duration(milliseconds: 1300), widget.onCompleted);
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
                label: _Ui.floatLabel.of(context),
                emoji: '🛟',
                selected: selected == 'float',
                color: color,
                onTap: onSelected == null ? null : () => onSelected!('float'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PillChoice(
                label: _Ui.sinkLabel.of(context),
                emoji: '⬇️',
                selected: selected == 'sink',
                color: color,
                onTap: onSelected == null ? null : () => onSelected!('sink'),
              ),
            ),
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
  int _lastPlayedIndex = -1;

  @override
  void initState() {
    super.initState();
    final audioPath = widget.data['instructionSiAudio'] as String?;
    if (audioPath != null && AppLanguageScope.code == 'si') {
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted) _ExplorerAudio.playItemAudio(audioPath);
      });
    }
  }

  void _playCurrentItemAudio(int index) {
    if (index < 0 || index >= _items.length || index == _lastPlayedIndex) return;
    _lastPlayedIndex = index;
    _ExplorerAudio.playItemAudio(_items[index]['siAudioPath'] as String?);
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
      _playCurrentItemAudio(currentIndex);
    });

    // Builds a single DragTarget zone card (used in both layouts)
    Widget buildZone(Map<String, dynamic> category) {
      final placed = _items
          .asMap()
          .entries
          .where((entry) =>
              _sorted.contains(entry.key) &&
              entry.value['category'] == category['id'])
          .length;
      return Expanded(
        child: DragTarget<Map<String, dynamic>>(
          onWillAcceptWithDetails: (_) => true,
          onAcceptWithDetails: (details) {
            final item = details.data;
            if (item['category'] == category['id']) {
              _ExplorerAudio.playCorrectBeep();
              setState(() {
                _sorted.add(item['_index'] as int);
                _feedback = _Ui.sortCorrect(item['name'], context);
              });
              if (_sorted.length == _items.length) {
                Future.delayed(const Duration(milliseconds: 500), () {
                  _ExplorerAudio.playTaskDone();
                });
                Future.delayed(
                    const Duration(milliseconds: 1800), widget.onCompleted);
              }
            } else {
              _ExplorerAudio.playWrongBeep();
              setState(() {
                _feedback = _Ui.sortWrong(item['name'], context);
              });
            }
          },
          builder: (context, candidate, rejected) {
            final active = candidate.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: active
                      ? [
                          widget.color.withValues(alpha: 0.22),
                          Colors.white,
                        ]
                      : [
                          Colors.white,
                          widget.color.withValues(alpha: 0.06),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: active
                      ? widget.color
                      : widget.color.withValues(alpha: 0.26),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: active ? 0.22 : 0.08),
                    blurRadius: active ? 16 : 8,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(category['icon'], style: const TextStyle(fontSize: 36)),
                  const SizedBox(height: 6),
                  Text(
                    category['name'],
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: widget.color,
                      fontSize: 13,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (placed > 0) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.82),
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
                ],
              ),
            );
          },
        ),
      );
    }

    final draggableChild = current == null
        ? Text(_Ui.allSorted.of(context),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: widget.color.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _feedback == null ? '👀' : '✨',
            style: const TextStyle(fontSize: 19),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              _feedback ?? widget.data['instruction'],
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 320;

        if (compact) {
          // Landscape: draggable left, drop zones right
          return Column(
            children: [
              instructionBar,
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _DragPracticeHint(
                            color: widget.color,
                            compact: true,
                            label: _Ui.dragDrop.of(context),
                          ),
                          const SizedBox(height: 8),
                          Flexible(child: Center(child: draggableChild)),
                        ],
                      ),
                    ),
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

        // Portrait: original vertical layout
        final dropH = (constraints.maxHeight * 0.44).clamp(130.0, 215.0);
        return Column(
          children: [
            instructionBar,
            _DragPracticeHint(
              color: widget.color,
              compact: constraints.maxHeight < 520,
              label: _Ui.dragHint.of(context),
            ),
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

class _DragPracticeHint extends StatefulWidget {
  const _DragPracticeHint({
    required this.color,
    required this.label,
    this.compact = false,
  });

  final Color color;
  final String label;
  final bool compact;

  @override
  State<_DragPracticeHint> createState() => _DragPracticeHintState();
}

class _DragPracticeHintState extends State<_DragPracticeHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.compact ? 54.0 : 70.0;
    return Container(
      height: height,
      margin: EdgeInsets.symmetric(
        horizontal: widget.compact ? 8 : 16,
        vertical: widget.compact ? 2 : 4,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 10 : 14,
        vertical: widget.compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withValues(alpha: 0.18)),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Row(
            children: [
              _MiniItem(color: widget.color),
              Expanded(
                child: SizedBox(
                  height: widget.compact ? 28 : 38,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _DottedLinePainter(widget.color),
                        ),
                      ),
                      Align(
                        alignment: Alignment(-0.82 + (1.64 * t), 0.1),
                        child: Transform.rotate(
                          angle: -0.18 + (0.12 * t),
                          child: Text(
                            '👆',
                            style:
                                TextStyle(fontSize: widget.compact ? 24 : 30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _MiniBasket(color: widget.color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _darken(widget.color, 0.16),
                    fontSize: widget.compact ? 11 : 12,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniItem extends StatelessWidget {
  const _MiniItem({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withValues(alpha: 0.28), width: 2),
      ),
      child: const Text('🌸', style: TextStyle(fontSize: 22)),
    );
  }
}

class _MiniBasket extends StatelessWidget {
  const _MiniBasket({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
      ),
      child: const Text('🧺', style: TextStyle(fontSize: 22)),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    const dotCount = 9;
    for (var i = 0; i < dotCount; i++) {
      final x = size.width * (i + 1) / (dotCount + 1);
      final y = size.height / 2;
      canvas.drawCircle(Offset(x, y), 3.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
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
  void initState() {
    super.initState();
    final audioPath = widget.data['questionSiAudio'] as String?;
    if (audioPath != null && AppLanguageScope.code == 'si') {
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted) _ExplorerAudio.playItemAudio(audioPath);
      });
    }
  }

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
                  onTap: () {
                    _ExplorerAudio.playItemAudio(option['siAudioPath'] as String?);
                    setState(() => _selected = option['label']);
                  },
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
              '${_Ui.diaryPrefix.of(context)} ${widget.data['reflection']}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            color: widget.color,
            label: _Ui.saveObservation.of(context),
            enabled: _selected != null,
            onTap: () {
              _ExplorerAudio.playTaskDone();
              Future.delayed(
                  const Duration(milliseconds: 1300), widget.onCompleted);
            },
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

  void _playHelperAudio(int index) {
    final pairs = List<Map<String, dynamic>>.from(widget.data['pairs']);
    if (index < 0 || index >= pairs.length || index == _lastPlayedHelper) return;
    _lastPlayedHelper = index;
    _ExplorerAudio.playItemAudio(pairs[index]['helperSiAudio'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    final pairs = List<Map<String, dynamic>>.from(widget.data['pairs']);
    final pair = pairs[_index];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playHelperAudio(_index);
    });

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
                  onTap: () {
                    _ExplorerAudio.playItemAudio(candidate['placeSiAudio'] as String?);
                    setState(() => _selected = candidate['place']);
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          _PrimaryButton(
            color: widget.color,
            label: _index == pairs.length - 1
                ? _Ui.save.of(context)
                : _Ui.next.of(context),
            enabled: _selected != null,
            onTap: () {
              if (_selected == pair['place']) {
                _ExplorerAudio.playCorrectBeep();
                if (_index == pairs.length - 1) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    _ExplorerAudio.playTaskDone();
                  });
                  Future.delayed(
                      const Duration(milliseconds: 1800), widget.onCompleted);
                } else {
                  setState(() {
                    _index++;
                    _selected = null;
                  });
                }
              } else {
                _ExplorerAudio.playWrongBeep();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_Ui.tryAgain.of(context))),
                );
              }
            },
          ),
        ],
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
  @override
  void initState() {
    super.initState();
    if (AppLanguageScope.code == 'si') {
      final allPaths = <String>[];
      for (final m in List.from(widget.data['materials'])) {
        final p = (m is Map ? m['siAudioPath'] : null) as String?;
        if (p != null) allPaths.add(p);
      }
      if (allPaths.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 3500), () {
          if (mounted) _ExplorerAudio.playSequence(allPaths);
        });
      }
    }
  }

  List<String> _extractTexts(List<dynamic> items) =>
      items.map((e) => (e is Map ? e['text'] : e).toString()).toList();

  @override
  Widget build(BuildContext context) {
    final materials = _extractTexts(List.from(widget.data['materials']));
    final steps = _extractTexts(List.from(widget.data['steps']));
    final share = widget.data['share'];
    final shareText = (share is Map ? share['text'] : share).toString();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: _Ui.materialsTitle.of(context),
          icon: '🧰',
          children: materials.map((item) => '• $item').toList(),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Ask - Imagine - Make - Observe - Improve',
          icon: '🧪',
          children: steps,
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Share',
          icon: '🎤',
          children: [shareText],
        ),
        const SizedBox(height: 18),
        _PrimaryButton(
          color: widget.color,
          label: _Ui.challengeDone.of(context),
          enabled: true,
          onTap: () {
            _ExplorerAudio.playTaskDone();
            Future.delayed(
                const Duration(milliseconds: 1300), widget.onCompleted);
          },
        ),
      ],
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
  void initState() {
    super.initState();
    final audioPath = widget.data['missionSiAudio'] as String?;
    if (audioPath != null && AppLanguageScope.code == 'si') {
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (mounted) _ExplorerAudio.playItemAudio(audioPath);
      });
    }
  }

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
                    _ExplorerAudio.playItemAudio(choice['siAudioPath'] as String?);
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
            '${_Ui.promisePrefix.of(context)} ${widget.data['promise']}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          _PrimaryButton(
            color: widget.color,
            label: _Ui.saveEcoMission.of(context),
            enabled: _selectedUnsafe.containsAll(unsafeLabels),
            onTap: () {
              _ExplorerAudio.playTaskDone();
              Future.delayed(
                  const Duration(milliseconds: 1300), widget.onCompleted);
            },
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final String icon;
  final List<String> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Colors.white,
            Color(0xFFFFFBF2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFECB3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$icon $title',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          ...children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                child,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
                  'assets/images/THEME/baby_proud.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Text('🌟', style: TextStyle(fontSize: 70)),
                ),
                const SizedBox(height: 10),
                Text(
                  _Ui.evidenceSaved.of(context),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  _Ui.evidenceBody.of(context),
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
                  label: _Ui.ok.of(context),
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
  static const allSorted = LocalizedText('සියල්ල වර්ග කර අවසන්! 🌟',
      ta: 'எல்லாம் வகைப்படுத்தப்பட்டது! 🌟', en: 'All sorted! 🌟');
  static const dragDrop =
      LocalizedText('ඇදලා දමමු', ta: 'இழுத்து போடு', en: 'Drag & drop');
  static const dragHint = LocalizedText('කාඩ් එක අල්ලා කූඩයට ඇදන්න',
      ta: 'கார்டைப் பிடித்து கூடையில் இழுங்கள்',
      en: 'Hold the card and drag to the basket');
  static const saveObservation = LocalizedText('නිරීක්ෂණය සුරකින්න',
      ta: 'அவதானிப்பை சேமி', en: 'Save observation');
  static const save = LocalizedText('සුරකින්න', ta: 'சேமி', en: 'Save');
  static const next = LocalizedText('ඊළඟ', ta: 'அடுத்தது', en: 'Next');
  static const tryAgain = LocalizedText('නැවත උත්සාහ කරමු.',
      ta: 'மீண்டும் முயற்சிப்போம்.', en: 'Let\'s try again.');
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

  static String videoQuestion(int index, int total, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'வீடியோ கேள்வி ${index + 1}/$total',
      'en' => 'Video question ${index + 1}/$total',
      _ => 'වීඩියෝ ප්‍රශ්නය ${index + 1}/$total',
    };
  }

  static String questionBadge(int index, int total, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'கேள்வி ${index + 1}/$total',
      'en' => 'Question ${index + 1}/$total',
      _ => 'ප්‍රශ්නය ${index + 1}/$total',
    };
  }

  static String sortCorrect(String name, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'அருமை! $name சரியான இடத்திற்கு சென்றது.',
      'en' => 'Great! $name went to the right place.',
      _ => 'නියමයි! $name හරි තැනට ගියා.',
    };
  }

  static String sortWrong(String name, BuildContext ctx) {
    final lang = Localizations.localeOf(ctx).languageCode;
    return switch (lang) {
      'ta' => 'இன்னும் யோசிப்போம். $name வேறு இடத்திற்கு செல்லும்.',
      'en' => 'Let\'s think more. $name goes somewhere else.',
      _ => 'තව ටිකක් හිතමු. $name වෙන තැනකට යයි.',
    };
  }
}

// ── Explorer Audio Helper ─────────────────────────────────────────────────────

class _ExplorerAudio {
  static final _player = AudioPlayer();
  static final _itemPlayer = AudioPlayer();

  static Future<void> playItemAudio(String? siAudioPath) async {
    if (siAudioPath == null || AppLanguageScope.code != 'si') return;
    try {
      await _itemPlayer.stop();
      final rel = siAudioPath.startsWith('assets/')
          ? siAudioPath.replaceFirst('assets/', '')
          : siAudioPath;
      await _itemPlayer.play(AssetSource(rel));
    } catch (_) {}
  }



  // Tier 1 — quick beep for individual question right/wrong
  static void playCorrectBeep() {
    if (AppLanguageScope.code == 'si') {
      _play(
        'assets/audio/little_explorer/sinhala/ui_strings/great_you_got_it_right.mp3',
      );
      return;
    }
    _play('audio/correct.mp3');
  }

  static void playWrongBeep() {
    if (AppLanguageScope.code == 'si') {
      _play(
        'assets/audio/little_explorer/sinhala/ui_strings/think_more_try_again.mp3',
      );
      return;
    }
    _play('audio/wrong.mp3');
  }

  // Tier 2 — celebratory voice when a full task is completed
  static void playTaskDone() {
    if (AppLanguageScope.code == 'si') {
      _play('assets/audio/little_explorer/sinhala/ui_strings/well_done.mp3');
    } else {
      _play('audio/correct.mp3');
    }
  }

  // Tier 3 — big celebration when the whole activity is finished
  static void playActivityDone() {
    if (AppLanguageScope.code == 'si') {
      _play('assets/audio/little_explorer/sinhala/ui_strings/great_job.mp3');
    } else {
      _play('audio/explorer_happy_feed.mp3');
    }
  }

  static Future<void> playSequence(List<String> assetPaths) async {
    for (final assetPath in assetPaths) {
      await _play(assetPath, waitForComplete: true);
    }
  }

  static Future<void> _play(
    String assetPath, {
    bool waitForComplete = false,
  }) async {
    try {
      await _player.stop();
      final relativePath = assetPath.startsWith('assets/')
          ? assetPath.replaceFirst('assets/', '')
          : assetPath;
      if (waitForComplete) {
        await _player.play(AssetSource(relativePath));
        await _player.onPlayerComplete.first;
      } else {
        await _player.play(AssetSource(relativePath));
      }
    } catch (_) {}
  }
}

// ─────────────────────────────────────────────────────────────────────────────

Color _darken(Color color, [double amount = 0.2]) {
  final hsv = HSVColor.fromColor(color);
  return hsv.withValue((hsv.value - amount).clamp(0.0, 1.0)).toColor();
}
