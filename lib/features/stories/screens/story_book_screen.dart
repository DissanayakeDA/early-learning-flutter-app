import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart' show AudioPlayer, DeviceFileSource;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/localization/tr.dart';
import '../../../core/services/audio_playback_service.dart';
import '../../../core/utils/english_tts.dart';
import '../../../core/utils/tamil_tts.dart';
import '../../../core/services/learning_progress_service.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../../numeracy/widgets/math_bg_music.dart';
import '../models/story_model.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/audio/media_focus.dart';

/// Languages with translated record-instructions / question-intro / vocab
/// videos available under assets/videos/stories/.
const _kStoryVideoLangs = {'si', 'en', 'ta'};

/// Reserved key in [_StoryBookScreenState._wordRecordings] for the child's
/// speak-after-me voice memo, kept out of the way of real vocab word indices
/// (which start at 0).
const _kSpeakAfterMeRecordingIndex = -1;

/// Slight slow-down applied only to Sinhala narration recordings (1.0 =
/// normal speed) so young children have more time to follow along.
const _kSinhalaNarrationRate = 0.85;

class StoryBookScreen extends StatefulWidget {
  const StoryBookScreen({super.key, required this.story});

  final StoryModel story;

  @override
  State<StoryBookScreen> createState() => _StoryBookScreenState();
}

class _StoryBookScreenState extends State<StoryBookScreen>
    with SingleTickerProviderStateMixin {
  /// Persists how many times the child has successfully used the "next"
  /// button/tap-zone across all stories. Below [_nextTapLearnThreshold] the
  /// ghost-hand hint keeps reappearing on every page as the enabled "next"
  /// button appears, teaching the gesture until it's clearly learned.
  static const _nextTapLearnedCountKey = 'story_book.next_tap_learned_count';
  static const _nextTapLearnThreshold = 3;

  int _currentPage = 0;
  bool _goingForward = true;
  bool _audioPlaying = false;
  bool _audioFinished = false;
  /// Mirrors [_audioFinished] but for full-bleed video pages: true once the
  /// clip on the current page has played through to the end at least once.
  bool _videoFinished = false;
  Timer? _audioTimer;
  final AudioPlaybackService _audioService = AudioPlaybackService();
  StreamSubscription<void>? _audioCompleteSub;
  bool _completionSynced = false;

  /// Drives the "next" button pulse and the tap-hint ripple.
  late final AnimationController _pulseController;

  /// Shown next to the "next" button/tap-zone, each time it becomes enabled
  /// on a page, while the child hasn't yet learned the gesture.
  bool _showTapHint = false;
  Timer? _tapHintTimer;
  int _nextTapLearnedCount = 0;
  bool _nextHintReady = false;

  /// Voice memos the child records on the vocabulary word-card pages, keyed
  /// by word index. These live only on-device for the duration of this
  /// reading session — never uploaded or persisted — and are deleted once
  /// the story is finished (or the screen is closed early).
  final Map<int, String> _wordRecordings = {};

  /// When the child opened this story — used to report reading time to the
  /// parent progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Stories are landscape-only — Home already flips to landscape before
    // opening the library, keep that lock through the actual reading view too.
    SystemChrome.setPreferredOrientations(
      [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _audioCompleteSub = _audioService.onPlayerComplete.listen((_) {
      if (mounted) {
        _audioTimer?.cancel();
        setState(() {
          _audioPlaying = false;
          _audioFinished = true;
        });
        // Narration finishing is exactly when "next" becomes enabled on a
        // story page — that's the moment to teach the gesture, if needed.
        _maybeShowTapHint();
      }
    });
    _loadNextTapLearnedCount();
    // The cover/title page is shown first without going through _goToPage
    // (which is what normally schedules narration on arrival), so kick off
    // the title voice-over explicitly once the first frame has the locale
    // available via context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _currentPage == 0) _startAudio();
      _maybeShowTapHint();
    });
  }

  Future<void> _loadNextTapLearnedCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _nextTapLearnedCount = prefs.getInt(_nextTapLearnedCountKey) ?? 0;
    _nextHintReady = true;
    _maybeShowTapHint();
  }

  /// Full-bleed "watch then continue" video pages — advancing is gated on
  /// having played the clip through to the end at least once, the same way
  /// narrated story pages gate on [_audioFinished].
  static const _videoGatedTypes = {
    _PageType.vocabularyVideo,
    _PageType.vocabIntroVideo,
    _PageType.recordInstructions,
    _PageType.questionIntroVideo,
  };

  /// True when tapping the right zone / "next" button will actually turn the
  /// page for [page] right now, given the current audio/video state.
  bool _canAdvanceOn(_BookPage page, {required bool isLast}) {
    if (isLast) return false;
    if (page.type == _PageType.story && _hasAudioOrTts && !_audioFinished) {
      return false;
    }
    if (_videoGatedTypes.contains(page.type) && !_videoFinished) return false;
    return true;
  }

  /// Shows the ghost-hand hint next to the "next" button/tap-zone whenever
  /// it's actually enabled on the current page — on every story page, not
  /// just once — until the child has used it [_nextTapLearnThreshold] times.
  void _maybeShowTapHint() {
    if (!_nextHintReady || !mounted || _pagesCache == null) return;
    if (_nextTapLearnedCount >= _nextTapLearnThreshold) return;
    if (_showTapHint) return;
    final page = _pages[_currentPage];
    final isLast = _currentPage == _pages.length - 1;
    final canAdvance = _canAdvanceOn(page, isLast: isLast);
    if (!canAdvance) return;
    setState(() => _showTapHint = true);
    _tapHintTimer?.cancel();
    _tapHintTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _showTapHint = false);
    });
  }

  Future<void> _recordNextTapLearned() async {
    if (_nextTapLearnedCount >= _nextTapLearnThreshold) return;
    _nextTapLearnedCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_nextTapLearnedCountKey, _nextTapLearnedCount);
  }

  void _dismissTapHint() {
    if (!_showTapHint) return;
    _tapHintTimer?.cancel();
    setState(() => _showTapHint = false);
  }

  @override
  void dispose() {
    // Deliberately NOT restoring portrait here: closing a story pops back to
    // the Story Library, which is landscape-only too (Home flips to
    // landscape before opening it and only flips back to portrait once the
    // library itself is closed). Forcing portrait on this dispose used to
    // yank the library into a cramped portrait layout for a moment — visible
    // as a "RenderFlex overflowed" pixel glitch on its title bar — before
    // nothing ever put it back into landscape.
    _audioTimer?.cancel();
    _audioCompleteSub?.cancel();
    _audioService.dispose();
    _pulseController.dispose();
    _tapHintTimer?.cancel();
    EnglishTts.stop();
    TamilTts.stop();
    _clearWordRecordings();
    super.dispose();
  }

  /// Deletes every voice memo the child has recorded so far and forgets its
  /// path. Called once the story is finished, and again (best-effort) if the
  /// screen is closed early — recordings never outlive a single read-through.
  void _clearWordRecordings() {
    if (_wordRecordings.isEmpty) return;
    final paths = _wordRecordings.values.toList();
    _wordRecordings.clear();
    for (final path in paths) {
      unawaited(File(path).delete().catchError((_) => File(path)));
    }
  }

  /// Page list is built once on the first frame (needs locale from context).
  List<_BookPage>? _pagesCache;
  List<_BookPage> get _pages => _pagesCache!;

  List<_BookPage> _buildPages(String langCode) {
    final pages = <_BookPage>[];
    pages.add(const _BookPage(type: _PageType.cover));
    for (int i = 0; i < widget.story.scriptPages.length; i++) {
      pages.add(_BookPage(type: _PageType.story, index: i));
    }
    // Vocabulary section: orientation-adaptive intro video replaces the old
    // SectionIconPage title card for all languages.
    pages.add(const _BookPage(type: _PageType.vocabIntroVideo));
    // The vocabulary word-list video's own narration is Sinhala-only, so for
    // Tamil/English it just plays muted with no translated benefit — skipped
    // for now until a dubbed/subtitled version exists for those languages.
    if (widget.story.vocabularyVideoPath != null && langCode == 'si') {
      pages.add(const _BookPage(type: _PageType.vocabularyVideo));
    }
    // Recording-instructions video plays AFTER the vocabulary video and
    // BEFORE the word cards, so the child knows how to record.
    if (_kStoryVideoLangs.contains(langCode)) {
      pages.add(const _BookPage(type: _PageType.recordInstructions));
    }
    for (int i = 0; i < widget.story.vocabulary.length; i++) {
      pages.add(_BookPage(type: _PageType.vocabWord, index: i));
    }
    // Question intro video: only when a translated video is available.
    if (_kStoryVideoLangs.contains(langCode)) {
      pages.add(const _BookPage(type: _PageType.questionIntroVideo));
    }
    for (int i = 0; i < widget.story.questions.length; i++) {
      pages.add(_BookPage(type: _PageType.question, index: i));
    }
    pages.add(const _BookPage(type: _PageType.speakAfterMe));
    if (widget.story.speakAfterMeVideoPath != null) {
      pages.add(const _BookPage(type: _PageType.speakAfterMeVideo));
    }
    pages.add(const _BookPage(type: _PageType.parentActivity));
    return pages;
  }

  /// Returns the audio asset path and text length used to size the
  /// read-along timer for the current page, if it has narration.
  ({String? audioPath, int textLength})? _narrationForCurrentPage() {
    final page = _pages[_currentPage];
    if (page.type == _PageType.cover) {
      return (
        audioPath: _localizedAudioPath(widget.story.titleAudioPath),
        textLength: widget.story.title.of(context).length,
      );
    }
    if (page.type == _PageType.story) {
      final sp = widget.story.scriptPages[page.index];
      return (
        audioPath: _localizedAudioPath(sp.audioPath),
        textLength: sp.text.of(context).length,
      );
    }
    if (page.type == _PageType.vocabularyVideo) {
      return (
        audioPath: _localizedAudioPath(widget.story.vocabularyAudioPath),
        textLength: widget.story.vocabulary
            .map((word) => word.word.of(context).length)
            .fold<int>(0, (sum, length) => sum + length),
      );
    }
    if (page.type == _PageType.question) {
      final q = widget.story.questions[page.index];
      return (
        audioPath: _localizedAudioPath(q.audioPath),
        textLength: q.question.of(context).length,
      );
    }
    if (page.type == _PageType.speakAfterMeVideo) {
      return (
        audioPath: _localizedAudioPath(widget.story.speakAfterMeAudioPath),
        textLength: widget.story.speakAfterMe.of(context).length,
      );
    }
    if (page.type == _PageType.parentActivity) {
      return (
        audioPath: _localizedAudioPath(widget.story.parentActivityAudioPath),
        textLength: widget.story.parentActivity.of(context).length,
      );
    }
    return null;
  }

  String? _localizedAudioPath(LocalizedText? audioPath) {
    if (audioPath == null) return null;
    String? path;
    switch (Localizations.localeOf(context).languageCode) {
      case 'si':
        path = audioPath.si;
        break;
      case 'ta':
        path = audioPath.ta;
        break;
      case 'en':
        path = audioPath.en;
        break;
      default:
        return null;
    }
    return path == null || path.isEmpty ? null : path;
  }

  String? _textForCurrentPage() {
    final page = _pages[_currentPage];
    switch (page.type) {
      case _PageType.cover:
        return widget.story.title.of(context);
      case _PageType.vocabWord:
        return widget.story.vocabulary[page.index].word.of(context);
      case _PageType.story:
        return widget.story.scriptPages[page.index].text.of(context);
      case _PageType.question:
        return widget.story.questions[page.index].question.of(context);
      case _PageType.vocabularyVideo:
        return widget.story.vocabulary
            .map((word) => word.word.of(context))
            .join(', ');
      case _PageType.speakAfterMeVideo:
        return widget.story.speakAfterMe.of(context);
      case _PageType.parentActivity:
        return widget.story.parentActivity.of(context);
      default:
        return null;
    }
  }

  bool _usingTts = false;

  bool _voiceoverStarted = false;

  /// Stops whichever on-device TTS engine might currently be speaking.
  /// Harmless to call both unconditionally — stopping an idle engine is a
  /// no-op in each helper.
  void _stopTts() {
    EnglishTts.stop();
    TamilTts.stop();
  }

  void _onVideoPlayStateChanged(bool playing) {
    if (playing) {
      if (!_voiceoverStarted) {
        _voiceoverStarted = true;
        _startAudio();
      } else if (!_audioPlaying) {
        if (_usingTts) return;
        _audioService.resume();
        setState(() => _audioPlaying = true);
      }
    } else {
      if (_audioPlaying) {
        _audioTimer?.cancel();
        _audioService.pause();
        if (_usingTts) _stopTts();
        setState(() => _audioPlaying = false);
      }
    }
  }

  /// Marks the current page's video as watched, letting "next" become
  /// enabled. Safe to call more than once (e.g. a language fallback with no
  /// actual video calling it immediately) — a no-op once already true.
  void _onVideoEnd() {
    if (mounted && !_videoFinished) setState(() => _videoFinished = true);
  }

  void _startAudio() {
    if (_audioPlaying) {
      _audioTimer?.cancel();
      _audioService.stop();
      if (_usingTts) _stopTts();
      _usingTts = false;
      setState(() => _audioPlaying = false);
      return;
    }
    final narration = _narrationForCurrentPage();
    if (narration?.audioPath == null) {
      final langCode = Localizations.localeOf(context).languageCode;
      final page = _pages[_currentPage];
      // English falls back to TTS everywhere a recorded voice-over is
      // missing. Tamil only does this on the cover/title page and the
      // vocabulary word cards — every other page relies on its recorded
      // Tamil dub, so a missing file there should stay silent rather than
      // surprise everyone with robotic TTS.
      final useEnglishTts = langCode == 'en';
      final useTamilTts = langCode == 'ta' &&
          (page.type == _PageType.cover || page.type == _PageType.vocabWord);
      if (useEnglishTts || useTamilTts) {
        final text = _textForCurrentPage();
        if (text != null && text.isNotEmpty) {
          _usingTts = true;
          setState(() {
            _audioPlaying = true;
            _audioFinished = false;
          });
          if (useTamilTts) {
            TamilTts.speak(text);
          } else {
            EnglishTts.speak(text, rate: EnglishTts.slowRate);
          }
          final duration = Duration(
              seconds: (text.length / 6).ceil().clamp(3, 30));
          _audioTimer = Timer(duration, () {
            if (mounted) {
              _usingTts = false;
              setState(() {
                _audioPlaying = false;
                _audioFinished = true;
              });
            }
          });
          return;
        }
      }
      setState(() {
        _audioPlaying = false;
        _audioFinished = true;
      });
      return;
    }
    _usingTts = false;
    final duration = Duration(
        seconds: ((narration?.textLength ?? 0) / 10).ceil().clamp(3, 15));
    setState(() {
      _audioPlaying = true;
      _audioFinished = false;
    });
    // Sinhala recordings play a touch slower so little ones can follow along
    // — other languages' voice-overs are untouched (normal speed).
    final langCode = Localizations.localeOf(context).languageCode;
    _playNarration(narration!.audioPath!, langCode);
    _audioTimer = Timer(duration, () {
      if (mounted) {
        setState(() {
          _audioPlaying = false;
          _audioFinished = true;
        });
      }
    });
  }

  /// Plays a recorded voice-over asset, applying the Sinhala slow-down rate
  /// only after playback has actually started — some platforms ignore a
  /// playback-rate change made before a source is loaded.
  Future<void> _playNarration(String assetPath, String langCode) async {
    await _audioService.playAssetAudio(assetPath);
    await _audioService.setPlaybackRate(
        langCode == 'si' ? _kSinhalaNarrationRate : 1.0);
  }

  void _goToPage(int index, {bool forward = true}) {
    if (index < 0 || index >= _pages.length) return;
    _audioTimer?.cancel();
    _audioService.stop();
    if (_usingTts) _stopTts();
    _usingTts = false;
    setState(() {
      _goingForward = forward;
      _currentPage = index;
      _audioPlaying = false;
      _audioFinished = false;
      _videoFinished = false;
      _voiceoverStarted = false;
    });
    // Auto-play audio when landing on pages with localized narration. The
    // cover page and vocab word cards only have narration via TTS (English
    // always, Tamil on those two only) — _startAudio() itself is a no-op
    // when neither applies (e.g. Sinhala on these two).
    final type = _pages[index].type;
    if (type == _PageType.cover ||
        type == _PageType.vocabWord ||
        type == _PageType.story ||
        type == _PageType.question ||
        type == _PageType.parentActivity) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _currentPage == index) _startAudio();
      });
    }
    // Reaching the final page means the child finished the story — sync once
    // to the teacher dashboard (Communication & Language).
    if (index == _pages.length - 1 && !_completionSynced) {
      _completionSynced = true;
      recordLearningCompletion(
        source: 'stories',
        gameActivityId: widget.story.id,
        domainId: LearningDomains.communicationLanguage,
        title: widget.story.title.of(context),
        durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
      );
      _clearWordRecordings();
    }
    // Pages without narration gating (e.g. vocab words, questions) can
    // advance immediately — check right away whether to teach the gesture
    // on this new page too. Narrated story pages are handled separately,
    // once their narration actually finishes (see _audioCompleteSub).
    _maybeShowTapHint();
  }

  bool get _hasAudioOrTts {
    if (_narrationForCurrentPage()?.audioPath != null) return true;
    if (Localizations.localeOf(context).languageCode == 'en') {
      final text = _textForCurrentPage();
      return text != null && text.isNotEmpty;
    }
    return false;
  }

  void _handleTapRight() {
    _dismissTapHint();
    final page = _pages[_currentPage];
    if (page.type == _PageType.story && _hasAudioOrTts && !_audioFinished) {
      if (!_audioPlaying) _startAudio();
      return;
    }
    if (_currentPage < _pages.length - 1) {
      _recordNextTapLearned();
      _goToPage(_currentPage + 1);
    }
  }

  void _handleTapLeft() {
    _dismissTapHint();
    if (_currentPage > 0) _goToPage(_currentPage - 1, forward: false);
  }

  @override
  Widget build(BuildContext context) {
    // Build the page list once, now that locale is available via context.
    _pagesCache ??=
        _buildPages(Localizations.localeOf(context).languageCode);

    final page = _pages[_currentPage];
    final isLast = _currentPage == _pages.length - 1;
    // True when tapping the right zone will actually turn the page (as
    // opposed to just starting narration audio first, or a video/narration
    // clip that hasn't finished playing yet).
    final canAdvance = _canAdvanceOn(page, isLast: isLast);
    final safePadding = MediaQuery.paddingOf(context);
    final floatingTop = safePadding.top + 10;
    final floatingLeft = safePadding.left + 10;
    final floatingRight = safePadding.right + 10;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Cute illustrated background ─────────────────────────
          Image(image: AppAssets.image(
            'assets/images/background/bg_01.jpg'),
            fit: BoxFit.cover,
          ),
          Padding(
            padding: EdgeInsets.zero,
            child: Stack(
              children: [
                // ── Animated page spread (book-style page turn) ───────
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 750),
                    // Both the outgoing and incoming pages swing around a
                    // shared vertical hinge, just like a real storybook
                    // page being turned in 3D.
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (child, animation) {
                      final isIncoming =
                          (child.key as ValueKey<int>).value == _currentPage;

                      // Forward turns flip toward the left (hinge on the
                      // left edge); backward turns flip toward the right.
                      final pivot = _goingForward
                          ? Alignment.centerLeft
                          : Alignment.centerRight;

                      return AnimatedBuilder(
                        animation: animation,
                        child: child,
                        builder: (context, builtChild) {
                          final value = animation.value;
                          double angle;
                          if (isIncoming) {
                            // Swings in from edge-on (hidden behind the
                            // hinge) to flat and facing the viewer.
                            final start =
                                _goingForward ? math.pi / 2 : -math.pi / 2;
                            angle = start * (1 - value);
                          } else {
                            // Swings away from flat, folding edge-on
                            // behind the hinge.
                            final end =
                                _goingForward ? -math.pi / 2 : math.pi / 2;
                            angle = end * (1 - value);
                          }
                          // Avoid an exactly edge-on (degenerate) matrix.
                          angle = angle.clamp(
                            -math.pi / 2 + 0.001,
                            math.pi / 2 - 0.001,
                          );

                          final transform = Matrix4.identity()
                            ..setEntry(3, 2, 0.0015)
                            ..rotateY(angle);

                          // Soft shadow on the folding edge, deepening the
                          // further the page rotates from flat.
                          final shadowOpacity =
                              (angle.abs() / (math.pi / 2)).clamp(0.0, 1.0) *
                                  0.45;
                          final freeEdge = pivot == Alignment.centerLeft
                              ? Alignment.centerRight
                              : Alignment.centerLeft;

                          return Transform(
                            alignment: pivot,
                            transform: transform,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                builtChild!,
                                IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.zero,
                                      gradient: LinearGradient(
                                        begin: freeEdge,
                                        end: pivot,
                                        stops: const [0.0, 0.65],
                                        colors: [
                                          Colors.black
                                              .withValues(alpha: shadowOpacity),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_currentPage),
                      child: _buildBookSpread(context, page),
                    ),
                  ),
                ),

                // ── Left tap zone ─────────────────────────────────────
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 64,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _handleTapLeft,
                    child: AnimatedOpacity(
                      opacity: _currentPage > 0 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Center(
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Color(0xFF0D8B6F),
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Right tap zone ────────────────────────────────────
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 64,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _handleTapRight,
                    child: AnimatedOpacity(
                      opacity: isLast ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Align(
                        alignment: Alignment.center,
                        child: Transform.translate(
                          offset: const Offset(-24, 2),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            switchInCurve: Curves.elasticOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(
                              scale: animation,
                              child: FadeTransition(
                                  opacity: animation, child: child),
                            ),
                            child: canAdvance
                                ? _NextPageButton(
                                    key: const ValueKey('next'),
                                    pulse: _pulseController,
                                    label: tr(context, 'ඊළඟට',
                                        ta: 'அடுத்து', en: 'Next'),
                                  )
                                : Container(
                                    key: const ValueKey('listening'),
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.15),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.volume_up_rounded,
                                      color: Color(0xFFFF8F00),
                                      size: 26,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── First-time "tap here" hand hint ───────────────────
                if (_showTapHint)
                  Positioned(
                    right: 4,
                    top: 0,
                    bottom: 0,
                    width: 110,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _showTapHint ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: const Align(
                          alignment: Alignment.center,
                          child: _TapHandHint(),
                        ),
                      ),
                    ),
                  ),

                // ── Floating close button (top-right) ─────────────────
                Positioned(
                  top: floatingTop,
                  right: floatingRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFFFCCBC), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFFFF7043),
                        size: 22,
                      ),
                    ),
                  ),
                ),

                // ── Floating page counter (top-left) ──────────────────
                Positioned(
                  top: floatingTop,
                  left: floatingLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border:
                          Border.all(color: const Color(0xFFFFD54F), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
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
                          '${_currentPage + 1} / ${_pages.length}',
                          style: const TextStyle(
                            color: Color(0xFF5D4037),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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

  Widget _buildBookSpread(BuildContext context, _BookPage page) {
    // Cover page uses a full-screen image with a title overlay (no split halves)
    if (page.type == _PageType.cover) {
      return _buildCoverSpread();
    }

    // Story pages use full-width image with subtitle overlay
    if (page.type == _PageType.story) {
      return _buildStorySpread(page);
    }

    // Vocabulary word pages use a responsive image+word card layout
    if (page.type == _PageType.vocabWord) {
      final word = widget.story.vocabulary[page.index];
      return _VocabWordSpread(
        word: word,
        index: page.index,
        total: widget.story.vocabulary.length,
        storyId: widget.story.id,
        canSpeakWord: Localizations.localeOf(context).languageCode != 'si',
        audioPlaying: _audioPlaying,
        onPlay: _startAudio,
        recordingPath: _wordRecordings[page.index],
        onRecordingChanged: (path) {
          setState(() {
            if (path == null) {
              _wordRecordings.remove(page.index);
            } else {
              _wordRecordings[page.index] = path;
            }
          });
        },
      );
    }

    // Vocab intro video: orientation-adaptive, replaces old SectionIconPage title.
    if (page.type == _PageType.vocabIntroVideo) {
      return _VocabIntroVideoSpread(
        langCode: Localizations.localeOf(context).languageCode,
        onVideoEnd: _onVideoEnd,
      );
    }

    // Vocabulary video page: full-width video player
    if (page.type == _PageType.vocabularyVideo) {
      final isMuted = Localizations.localeOf(context).languageCode != 'si';
      return _StoryVideoSpread(
        videoPath: widget.story.vocabularyVideoPath!,
        color: const Color(0xFF43A047),
        muted: isMuted,
        onPlayStateChanged: isMuted ? _onVideoPlayStateChanged : null,
        onVideoEnd: _onVideoEnd,
      );
    }

    // Record-instructions video: shown after vocab word cards.
    if (page.type == _PageType.recordInstructions) {
      const videosByLang = {
        'si': 'assets/videos/stories/record_instructions_sinhala_lanscape.mp4',
        'en': 'assets/videos/stories/record_instructions_english_landscape.mp4',
        'ta': 'assets/videos/stories/record_instructions_tamil_landscape.mp4',
      };
      final langCode = Localizations.localeOf(context).languageCode;
      return _SharedVideoPage(
        videoPath: videosByLang[langCode]!,
        onVideoEnd: _onVideoEnd,
      );
    }

    // Question intro video: shown before the question pages.
    if (page.type == _PageType.questionIntroVideo) {
      const videosByLang = {
        'si': 'assets/videos/stories/question_page_sinhala_landscape.mp4',
        'en': 'assets/videos/stories/question_page_english_landscape.mp4',
        'ta': 'assets/videos/stories/question_page_tamil_landscape.mp4',
      };
      final langCode = Localizations.localeOf(context).languageCode;
      return _SharedVideoPage(
        videoPath: videosByLang[langCode]!,
        onVideoEnd: _onVideoEnd,
      );
    }

    // Speak-after-me intro/title page: English and Tamil now have their own
    // narrated title video, replacing the generic bunny title card. Sinhala
    // keeps the original card (with its own intro audio) until a Sinhala
    // video is provided.
    if (page.type == _PageType.speakAfterMe) {
      const videosByLang = {
        'en': 'assets/videos/stories/english_speak_after_me.mp4',
        'ta': 'assets/videos/stories/tamil_speak_after_me.mp4',
      };
      final langCode = Localizations.localeOf(context).languageCode;
      final videoPath = videosByLang[langCode];
      if (videoPath != null) {
        return _SharedVideoPage(key: ValueKey(videoPath), videoPath: videoPath);
      }
      return _SpeakAfterMeIntroSpread(
        audioService: _audioService,
      );
    }

    // Speak-after-me video page: video + sentence side by side. The clip's
    // own narration is Sinhala-only, so it's muted for other languages and
    // replaced with the localized speakAfterMeAudioPath (Tamil voice-over, or
    // English TTS via _startAudio's fallback).
    if (page.type == _PageType.speakAfterMeVideo) {
      final isMuted = Localizations.localeOf(context).languageCode != 'si';
      return _SpeakAfterMeVideoSpread(
        videoPath: widget.story.speakAfterMeVideoPath!,
        muted: isMuted,
        onPlayStateChanged: isMuted ? _onVideoPlayStateChanged : null,
        storyId: widget.story.id,
        recordingPath: _wordRecordings[_kSpeakAfterMeRecordingIndex],
        onRecordingChanged: (path) {
          setState(() {
            if (path == null) {
              _wordRecordings.remove(_kSpeakAfterMeRecordingIndex);
            } else {
              _wordRecordings[_kSpeakAfterMeRecordingIndex] = path;
            }
          });
        },
      );
    }

    // Home-activity page: full-bleed spread matching the other enhanced
    // section pages, instead of the old split icon-card + text-card layout.
    if (page.type == _PageType.parentActivity) {
      return _ParentActivitySpread(
        activity: widget.story.parentActivity.of(context),
      );
    }

    // Question pages (the only ones reaching this fallback): image card and
    // text card split side-by-side in landscape, but stacked image-on-top /
    // text-below in portrait — there's not enough width to keep them side by
    // side once the phone is upright.
    final imageCard = _buildLeftPage(context, page);
    final textCard = _buildRightPage(context, page);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final divider = Container(
          width: isLandscape ? 6 : null,
          height: isLandscape ? null : 6,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isLandscape ? Alignment.topCenter : Alignment.centerLeft,
              end: isLandscape ? Alignment.bottomCenter : Alignment.centerRight,
              colors: const [
                Color(0xFFFFD54F),
                Color(0xFF81D4FA),
                Color(0xFFFFD54F),
              ],
            ),
          ),
        );
        if (isLandscape) {
          return Row(
            children: [
              Expanded(child: imageCard),
              divider,
              Expanded(child: textCard),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: imageCard),
            divider,
            Expanded(child: textCard),
          ],
        );
      },
    );
  }

  // Cover page: full-bleed illustration with title overlay at the bottom —
  // mirrors _buildStorySpread so the title image is never cropped to a half.
  Widget _buildCoverSpread() {
    final story = widget.story;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final langCode = Localizations.localeOf(context).languageCode;
    // English (always) and Tamil (title only) fall back to on-device TTS when
    // no recorded voice-over exists; Sinhala has a real recorded title
    // voice-over (story.titleAudioPath) instead of TTS.
    final canSpeakTitle = langCode == 'en' ||
        langCode == 'ta' ||
        _localizedAudioPath(story.titleAudioPath) != null;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Full-screen cover illustration ─────────────────────
          story.coverImagePath != null
              ? _FullBleedImage(
                  imagePath: story.coverImagePath!,
                  errorBuilder: (_, __, ___) => _storyPlaceholder(),
                )
              : _storyPlaceholder(),

          // ── Bottom gradient fade behind title ──────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 48, 20, 16 + bottomPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    story.title.of(context),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.25,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),

                  // Listen control — reads the title aloud via TTS. Only
                  // shown for languages that can actually speak it.
                  if (canSpeakTitle) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _startAudio,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: _audioPlaying
                              ? const Color(0xFFFF8F00)
                              : const Color(0xFF0D8B6F),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _audioPlaying
                                  ? Icons.pause_rounded
                                  : Icons.volume_up_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _audioPlaying
                                  ? tr(context, 'නතර කරන්න', ta: 'நிறுத்து', en: 'Stop')
                                  : tr(context, 'සවන් දෙමු', ta: 'கேளுங்கள்', en: 'Listen'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Story pages: full-width illustration with subtitle bar at the bottom
  Widget _buildStorySpread(_BookPage page) {
    final sp = widget.story.scriptPages[page.index];
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Full-width story illustration ──────────────────────
          sp.imagePath != null
              ? _FullBleedImage(
                  imagePath: sp.imagePath!,
                  errorBuilder: (_, __, ___) => _storyPlaceholder(),
                )
              : _storyPlaceholder(),

          // ── Bottom gradient fade behind subtitle ───────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 28, 20, 14 + bottomPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subtitle text
                  Text(
                    sp.text.of(context),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.55,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 6,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Controls row — audio button docked to the right corner.
                  Align(
                    alignment: Alignment.centerRight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        GestureDetector(
                          onTap: _startAudio,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _audioPlaying
                                  ? const Color(0xFFFF8F00)
                                  : const Color(0xFF0D8B6F),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _audioPlaying
                                      ? Icons.pause_rounded
                                      : Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _audioPlaying
                                      ? tr(context, 'නතර කරන්න', ta: 'நிறுத்து', en: 'Stop')
                                      : tr(context, 'සවන් දෙමු', ta: 'கேளுங்கள்', en: 'Listen'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Bounces above the button until the child taps it
                        // for the first time on this page.
                        Positioned(
                          top: -30,
                          child: TapHintArrow(
                            visible: !_audioPlaying && !_audioFinished,
                            color: const Color(0xFF0D8B6F),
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

  Widget _storyPlaceholder() {
    return Container(
      color: const Color(0xFFE8F5E9),
      child: const Center(
        child: Icon(Icons.image_rounded, size: 80, color: Color(0xFF81C784)),
      ),
    );
  }

  Widget _buildLeftPage(BuildContext context, _BookPage page) {
    switch (page.type) {
      case _PageType.cover:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.story:
        final sp = widget.story.scriptPages[page.index];
        return _ImagePage(imagePath: sp.imagePath, pageNumber: page.index + 1);
      case _PageType.vocabIntroVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.vocabWord:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.vocabularyVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.recordInstructions:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.questionIntroVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.question:
        final q = widget.story.questions[page.index];
        return _ImagePage(
          imagePath: q.imagePath,
          pageNumber: null,
        );
      case _PageType.speakAfterMe:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.speakAfterMeVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.parentActivity:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
    }
  }

  Widget _buildRightPage(BuildContext context, _BookPage page) {
    switch (page.type) {
      case _PageType.cover:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.story:
        final sp = widget.story.scriptPages[page.index];
        return _StoryTextPage(
          text: sp.text.of(context),
          audioPlaying: _audioPlaying,
          audioFinished: _audioFinished,
          onPlay: _startAudio,
        );
      case _PageType.vocabIntroVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.vocabWord:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.vocabularyVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.recordInstructions:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.questionIntroVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.question:
        final q = widget.story.questions[page.index];
        return _QuestionPage(
          question: q.question.of(context),
          answer: q.answer?.of(context),
          answerAudioPath: _localizedAudioPath(q.answerAudioPath),
          questionNumber: page.index + 1,
          total: widget.story.questions.length,
          audioPlaying: _audioPlaying,
          onPlay: _startAudio,
        );
      case _PageType.speakAfterMe:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.speakAfterMeVideo:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
      case _PageType.parentActivity:
        // Rendered as a full spread by _buildBookSpread.
        return const SizedBox.shrink();
    }
  }
}

// ─── First-run "tap to go forward" teaching hint ──────────────────────────────
// A bouncing hand with an expanding ripple, paired with a speech bubble, shown
// once over the right tap zone so the child learns the tap-to-advance gesture.

class _TapHandHint extends StatefulWidget {
  const _TapHandHint();

  @override
  State<_TapHandHint> createState() => _TapHandHintState();
}

class _TapHandHintState extends State<_TapHandHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 76,
          height: 76,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              // Hand taps down during the first half of the cycle, then
              // lifts back up; the ripple grows and fades across the whole
              // cycle so it reads as the result of the tap.
              final tapT =
                  t < 0.5 ? Curves.easeOut.transform(t / 0.5) : 1 - (t - 0.5) / 0.5;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 36 + 30 * t,
                    height: 36 + 30 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: (1 - t) * 0.55),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, tapT * 10),
                    child: const Text('👆', style: TextStyle(fontSize: 36)),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Attractive "Next" button ─────────────────────────────────────────────────
// Swapped in (via AnimatedSwitcher) once it's actually OK to turn the page —
// i.e. the moment the page's voice-over finishes — replacing the subtle
// speaker icon shown while narration is still playing. Bigger, gradient-
// filled, and labelled so it reads as a clear call to action rather than a
// generic nav chevron.
class _NextPageButton extends StatelessWidget {
  const _NextPageButton({super.key, required this.pulse, required this.label});

  final Animation<double> pulse;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Pulsing ring — draws the eye to the button now that tapping it
            // will actually turn the page.
            AnimatedBuilder(
              animation: pulse,
              builder: (context, child) {
                final t = pulse.value;
                return Container(
                  width: 54 + 30 * t,
                  height: 54 + 30 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFF59D)
                        .withValues(alpha: (1 - t) * 0.55),
                  ),
                );
              },
            ),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF26C281), Color(0xFF0D8B6F)],
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D8B6F).withValues(alpha: 0.45),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF0D8B6F),
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Page type model ──────────────────────────────────────────────────────────

enum _PageType {
  cover,
  story,
  vocabIntroVideo,     // orientation-adaptive vocab intro video (replaces old SectionIconPage)
  vocabularyVideo,
  vocabWord,
  recordInstructions,  // record-practice instruction video, shown after vocab word cards
  questionIntroVideo,  // question-section intro video
  question,
  speakAfterMe,
  speakAfterMeVideo,
  parentActivity
}

class _BookPage {
  const _BookPage({required this.type, this.index = 0});
  final _PageType type;
  final int index;
}

// ─── Page widgets ─────────────────────────────────────────────────────────────

// ─── Shared decorative helpers ────────────────────────────────────────────────

/// Fills the available space without ever cropping the source image: a
/// blurred, dimmed copy of the same image covers the full area as a
/// backdrop, and the untouched image sits on top at its natural (contained)
/// size. Reads as full-screen with no lost edges and no flat black bars.
class _FullBleedImage extends StatelessWidget {
  const _FullBleedImage({required this.imagePath, this.errorBuilder});

  final String imagePath;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final image = AppAssets.image(imagePath);
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: 30,
            sigmaY: 30,
            tileMode: TileMode.decal,
          ),
          child: Image(image: image, fit: BoxFit.cover, errorBuilder: errorBuilder),
        ),
        Container(color: Colors.black.withValues(alpha: 0.30)),
        Image(image: image, fit: BoxFit.contain, errorBuilder: errorBuilder),
      ],
    );
  }
}

class _BgCircle extends StatelessWidget {
  const _BgCircle(this.size, this.color, this.opacity);
  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ImagePage extends StatelessWidget {
  const _ImagePage({this.imagePath, this.pageNumber});
  final String? imagePath;
  final int? pageNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F0E8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imagePath != null)
            _FullBleedImage(
              imagePath: imagePath!,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          else
            _placeholder(),
          if (pageNumber != null)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${tr(context, 'පිටුව', ta: 'பக்கம்', en: 'Page')} $pageNumber',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE8F5E9),
      child: const Center(
        child: Icon(Icons.image_rounded, size: 64, color: Color(0xFF81C784)),
      ),
    );
  }
}

class _StoryTextPage extends StatelessWidget {
  const _StoryTextPage({
    required this.text,
    required this.audioPlaying,
    required this.audioFinished,
    required this.onPlay,
  });

  final String text;
  final bool audioPlaying;
  final bool audioFinished;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFFDE7),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                GestureDetector(
                  onTap: onPlay,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: audioPlaying
                          ? const Color(0xFFFF8F00)
                          : const Color(0xFF0D8B6F),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          audioPlaying
                              ? Icons.pause_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          audioPlaying
                              ? tr(context, 'නතර කරන්න',
                                  ta: 'நிறுத்து', en: 'Stop')
                              : tr(context, 'සවන් දෙමු',
                                  ta: 'கேளுங்கள்', en: 'Listen'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                // Bounces above the button until the child taps it for the
                // first time on this page.
                Positioned(
                  top: -30,
                  child: TapHintArrow(
                    visible: !audioPlaying && !audioFinished,
                    color: const Color(0xFF0D8B6F),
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

class _SectionIconPage extends StatelessWidget {
  const _SectionIconPage({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mid = Color.lerp(color, Colors.black, 0.20)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.25)!, mid],
        ),
      ),
      child: Stack(
        children: [
          // Background decoration circles
          const Positioned(
              top: -32, right: -32, child: _BgCircle(130, Colors.white, 0.10)),
          const Positioned(
              bottom: -22,
              left: -22,
              child: _BgCircle(100, Colors.white, 0.08)),
          const Positioned(
              top: 22, left: 16, child: _BgCircle(32, Colors.white, 0.13)),
          const Positioned(
              bottom: 28, right: 28, child: _BgCircle(20, Colors.white, 0.16)),

          // Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon in white circle
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.50),
                        width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 46, color: Colors.white),
                ),
                const SizedBox(height: 18),

                // Label
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    shadows: [
                      Shadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Subtitle pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.40),
                        width: 1.5),
                  ),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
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

// ─── Vocabulary word spread: garden-themed image + word card ─────────────────

class _VocabWordSpread extends StatelessWidget {
  const _VocabWordSpread({
    required this.word,
    required this.index,
    required this.total,
    required this.storyId,
    required this.canSpeakWord,
    required this.audioPlaying,
    required this.onPlay,
    required this.recordingPath,
    required this.onRecordingChanged,
  });

  final StoryVocabWord word;
  final int index;
  final int total;
  final String storyId;
  final bool canSpeakWord;
  final bool audioPlaying;
  final VoidCallback onPlay;
  final String? recordingPath;
  final ValueChanged<String?> onRecordingChanged;

  static const _accents = [
    Color(0xFFFFB300), // sunny yellow
    Color(0xFFEC407A), // flower pink
    Color(0xFF42A5F5), // sky blue
    Color(0xFF66BB6A), // leaf green
  ];

  @override
  Widget build(BuildContext context) {
    final accent = _accents[index % _accents.length];

    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: AppAssets.image(
          'assets/images/background/bg_01.jpg'),
          fit: BoxFit.cover,
        ),
        Container(color: Colors.white.withValues(alpha: 0.55)),
        Padding(
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = constraints.maxWidth > constraints.maxHeight;
              final imageCard = _VocabImageCard(word: word, accent: accent);
              final wordCard = _VocabWordCard(
                word: word,
                accent: accent,
                index: index,
                total: total,
                storyId: storyId,
                canSpeakWord: canSpeakWord,
                audioPlaying: audioPlaying,
                onPlay: onPlay,
                recordingPath: recordingPath,
                onRecordingChanged: onRecordingChanged,
              );

              if (isLandscape) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 5, child: imageCard),
                    const SizedBox(width: 14),
                    Expanded(flex: 4, child: wordCard),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: imageCard),
                  const SizedBox(height: 14),
                  Expanded(flex: 4, child: wordCard),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _VocabImageCard extends StatelessWidget {
  const _VocabImageCard({required this.word, required this.accent});

  final StoryVocabWord word;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent, width: 3),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
          child: Center(
            child: word.imagePath != null
                ? Image(image: AppAssets.image(
                    word.imagePath!),
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
        ),
        const Positioned(
            top: -4,
            right: 14,
            child: Text('🌸', style: TextStyle(fontSize: 28))),
        const Positioned(
            bottom: 6,
            left: 16,
            child: Text('🍃', style: TextStyle(fontSize: 24))),
        Positioned(
          top: -16,
          left: -8,
          child: Image(image: AppAssets.image(
            'assets/images/animals_and_behaviors/bunny_happy_face.png'),
            width: 52,
            height: 52,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return const Icon(Icons.image_rounded, size: 64, color: Color(0xFFBDBDBD));
  }
}

class _VocabWordCard extends StatelessWidget {
  const _VocabWordCard({
    required this.word,
    required this.accent,
    required this.index,
    required this.total,
    required this.storyId,
    required this.canSpeakWord,
    required this.audioPlaying,
    required this.onPlay,
    required this.recordingPath,
    required this.onRecordingChanged,
  });

  final StoryVocabWord word;
  final Color accent;
  final int index;
  final int total;
  final String storyId;
  final bool canSpeakWord;
  final bool audioPlaying;
  final VoidCallback onPlay;
  final String? recordingPath;
  final ValueChanged<String?> onRecordingChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent, width: 3),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: accent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '${tr(context, 'වචනය', ta: 'சொல்', en: 'Word')} ${index + 1} / $total',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canSpeakWord) ...[
                  const Spacer(),
                  // Listen button — reads the word aloud via TTS (English
                  // always, Tamil for the word itself since no recorded
                  // per-word dub exists in either language).
                  GestureDetector(
                    onTap: onPlay,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: audioPlaying ? const Color(0xFFFF8F00) : accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        audioPlaying
                            ? Icons.pause_rounded
                            : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: _RecordWordButton(
                key: ValueKey('record_${storyId}_$index'),
                storyId: storyId,
                wordIndex: index,
                initialPath: recordingPath,
                accent: accent,
                onRecordingChanged: onRecordingChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Record-and-listen-back control for vocabulary word cards ─────────────────
// Lets the child record themselves saying the word, then play it back. The
// memo is written to the OS temp directory and is never uploaded — the
// parent StoryBookScreen deletes every recording once the story is finished
// or the screen is closed.

class _RecordWordButton extends StatefulWidget {
  const _RecordWordButton({
    super.key,
    required this.storyId,
    required this.wordIndex,
    required this.initialPath,
    required this.accent,
    required this.onRecordingChanged,
  });

  final String storyId;
  final int wordIndex;
  final String? initialPath;
  final Color accent;
  final ValueChanged<String?> onRecordingChanged;

  @override
  State<_RecordWordButton> createState() => _RecordWordButtonState();
}

class _RecordWordButtonState extends State<_RecordWordButton> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _playerCompleteSub;
  String? _path;
  bool _recording = false;
  bool _playing = false;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _path = widget.initialPath;
    _playerCompleteSub = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    // Safety net: if the child navigates away mid-recording, make sure the
    // background music we stopped for it actually comes back.
    if (_recording) unawaited(MathBgMusic.start());
    _playerCompleteSub?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (_recording) {
      final path = await _recorder.stop();
      // Resume the app's background music now that the mic is free again —
      // it was stopped (not just ducked) below so it wouldn't bleed into the
      // recording.
      unawaited(MathBgMusic.start());
      if (!mounted) return;
      setState(() {
        _recording = false;
        _path = path ?? _path;
      });
      widget.onRecordingChanged(_path);
      return;
    }
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
    }
    final hasPermission = await _recorder.hasPermission();
    if (!mounted) return;
    if (!hasPermission) {
      setState(() => _permissionDenied = true);
      return;
    }
    // Stop (rather than duck) the background music so it doesn't get picked
    // up by the mic while the child is recording.
    await MathBgMusic.stop();
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/word_take_${widget.storyId}_${widget.wordIndex}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    if (!mounted) return;
    setState(() {
      _recording = true;
      _permissionDenied = false;
    });
  }

  Future<void> _togglePlay() async {
    final path = _path;
    if (path == null) return;
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    await _player.play(DeviceFileSource(path));
    if (mounted) setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Row 1: speak (record) button.
        GestureDetector(
          onTap: _toggleRecord,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
            decoration: BoxDecoration(
              color: _recording ? const Color(0xFFE53935) : widget.accent,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: (_recording ? const Color(0xFFE53935) : widget.accent)
                      .withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _recording ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  _recording
                      ? tr(context, 'නවත්වන්න', ta: 'நிறுத்து', en: 'Stop')
                      : tr(context, 'කියමු', ta: 'சொல்லுவோம்', en: "Let's say it"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Row 2, below it: listen-back (play) button.
        GestureDetector(
          onTap: _path == null ? null : _togglePlay,
          child: Opacity(
            opacity: _path == null ? 0.35 : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: widget.accent, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: widget.accent.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: widget.accent,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    tr(context, 'අහමු', ta: 'கேட்போம்', en: "Let's listen"),
                    style: TextStyle(
                      color: widget.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_permissionDenied) ...[
          const SizedBox(height: 6),
          Text(
            tr(context, 'මයික්‍රෆෝන් අවසරය අවශ්‍යයි', ta: 'மைக்ரோஃபோன் அனுமதி தேவை', en: 'Microphone permission needed'),
            style: const TextStyle(
              color: Color(0xFFE53935),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _QuestionPage extends StatefulWidget {
  const _QuestionPage({
    required this.question,
    required this.questionNumber,
    required this.total,
    required this.audioPlaying,
    required this.onPlay,
    this.answer,
    this.answerAudioPath,
  });

  final String question;
  final String? answer;
  final String? answerAudioPath;
  final int questionNumber;
  final int total;
  final bool audioPlaying;
  final VoidCallback onPlay;

  @override
  State<_QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<_QuestionPage>
    with SingleTickerProviderStateMixin {
  bool _answered = false;
  bool _answerAudioPlaying = false;

  /// Own player for the "answer" clip - kept separate from the parent's
  /// narration player/timer so answering never disturbs the question-audio
  /// playback state (and vice versa).
  final AudioPlayer _answerPlayer = AudioPlayer();
  StreamSubscription<void>? _answerCompleteSub;

  /// Drives the pulsing ring around the Answer button - active once the
  /// question narration is done playing, inviting the child to tap it.
  late final AnimationController _answerPulse;

  @override
  void initState() {
    super.initState();
    _answerPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _answerCompleteSub = _answerPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _answerAudioPlaying = false);
    });
    // Mute the background music while the answer voice-over plays.
    MediaFocus.bindAudioPlayer(_answerPlayer, tag: this);
  }

  @override
  void dispose() {
    _answerPulse.dispose();
    _answerCompleteSub?.cancel();
    _answerPlayer.dispose();
    super.dispose();
  }

  Future<void> _revealAnswer() async {
    setState(() => _answered = true);
    await _playAnswerAudio();
  }

  Future<void> _playAnswerAudio() async {
    final path = widget.answerAudioPath;
    if (path == null || path.isEmpty) return;
    try {
      await _answerPlayer.stop();
      setState(() => _answerAudioPlaying = true);
      await _answerPlayer.play(AppAssets.audioSource(path));
    } catch (_) {
      if (mounted) setState(() => _answerAudioPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF3E0),
      // Extra right inset (vs. the other three sides) keeps wrapped question
      // text clear of the right-edge page-turn tap zone/button that floats
      // over every page — that 54px button can sit as far left as
      // screenWidth-83, so 90 comfortably clears it.
      padding: const EdgeInsets.fromLTRB(28, 28, 90, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row: page counter + listen/replay button ──────
          Row(
            children: [
              Expanded(
                child: Text(
                  '${tr(context, 'ප්‍රශ්නය', ta: 'கேள்வி', en: 'Question')} ${widget.questionNumber} / ${widget.total}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ),
              // Listen / Replay toggle — always visible so the child can
              // re-hear the question at any time, even after the answer
              // is shown.
              GestureDetector(
                onTap: widget.onPlay,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: widget.audioPlaying
                        ? const Color(0xFFFF8F00)
                        : const Color(0xFFE65100),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.audioPlaying
                            ? Icons.pause_rounded
                            : _answered
                                ? Icons.replay_rounded
                                : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.audioPlaying
                            ? tr(context, 'නතර කරන්න',
                                ta: 'நிறுத்து', en: 'Stop')
                            : _answered
                                ? tr(context, 'නැවත අහමු',
                                    ta: 'மீண்டும் கேளுங்கள்',
                                    en: 'Listen again')
                                : tr(context, 'සවන් දෙමු',
                                    ta: 'கேளுங்கள்', en: 'Listen'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Question text ─────────────────────────────────────────
          Expanded(
            child: Center(
              child: Text(
                widget.question,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.6,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Answer button / revealed answer ───────────────────
          // Pulses once the question narration finishes playing, inviting
          // the child to tap it and hear the recorded answer.
          if (!_answered)
            AnimatedBuilder(
              animation: _answerPulse,
              builder: (context, child) {
                final pulseActive = !widget.audioPlaying;
                final t = pulseActive ? _answerPulse.value : 0.0;
                return Transform.scale(
                  scale: 1.0 + (pulseActive ? 0.04 : 0.0) * (1 - (t - 0.5).abs() * 2),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: pulseActive
                          ? [
                              BoxShadow(
                                color: const Color(0xFFE65100)
                                    .withValues(alpha: (1 - t) * 0.5),
                                blurRadius: 14 + 10 * t,
                                spreadRadius: 2 + 4 * t,
                              ),
                            ]
                          : null,
                    ),
                    child: child,
                  ),
                );
              },
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE65100),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _revealAnswer,
                  icon: const Icon(Icons.lightbulb_rounded),
                  label: Text(
                    tr(context, 'පිළිතුර', ta: 'பதில்', en: 'Answer'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF43A047).withValues(alpha: 0.30),
                  width: 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_rounded,
                        color: Color(0xFF43A047), size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      // Show the real correct answer if it exists; fall
                      // back to the generic "look at picture" prompt only
                      // if none was provided for this question.
                      widget.answer ??
                          tr(context,
                              'චිත්‍රය දෙස බලලා ඔයාගේ පිළිතුර කියන්න!',
                              ta: 'படத்தைப் பார்த்து உன் பதிலைச் சொல்!',
                              en: 'Look at the picture and say your answer!'),
                      style: const TextStyle(
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                  // Replay the recorded answer clip, if one exists.
                  if (widget.answerAudioPath != null)
                    GestureDetector(
                      onTap: _playAnswerAudio,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8, top: 2),
                        child: Icon(
                          _answerAudioPlaying
                              ? Icons.pause_circle_rounded
                              : Icons.volume_up_rounded,
                          color: const Color(0xFF43A047),
                          size: 22,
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

// ─── Speak-after-me intro spread: cute title + intro audio ────────────────────

class _SpeakAfterMeIntroSpread extends StatefulWidget {
  const _SpeakAfterMeIntroSpread({required this.audioService});

  final AudioPlaybackService audioService;

  @override
  State<_SpeakAfterMeIntroSpread> createState() =>
      _SpeakAfterMeIntroSpreadState();
}

class _SpeakAfterMeIntroSpreadState extends State<_SpeakAfterMeIntroSpread>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  StreamSubscription<void>? _completeSub;
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _completeSub = widget.audioService.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _playAudio();
    });
  }

  @override
  void dispose() {
    _bounce.dispose();
    _completeSub?.cancel();
    widget.audioService.stop();
    super.dispose();
  }

  void _playAudio() {
    if (_playing) {
      widget.audioService.stop();
      setState(() => _playing = false);
      return;
    }
    widget.audioService.playAssetAudio('assets/audio/speak_after_me 1.mp3');
    setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: AppAssets.image('assets/images/background/bg_01.jpg'), fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFF3E5F5).withValues(alpha: 0.85),
                const Color(0xFFE1BEE7).withValues(alpha: 0.75),
                const Color(0xFFFFF8E1).withValues(alpha: 0.80),
              ],
            ),
          ),
        ),

        // Floating decorations
        const Positioned(top: 30, left: 20, child: Text('🎵', style: TextStyle(fontSize: 28))),
        const Positioned(top: 60, right: 30, child: Text('🌟', style: TextStyle(fontSize: 32))),
        const Positioned(bottom: 80, left: 30, child: Text('🎶', style: TextStyle(fontSize: 26))),
        const Positioned(bottom: 40, right: 40, child: Text('🌸', style: TextStyle(fontSize: 30))),
        const Positioned(top: 100, left: 60, child: Text('✨', style: TextStyle(fontSize: 22))),
        const Positioned(bottom: 120, right: 20, child: Text('🦋', style: TextStyle(fontSize: 26))),

        // Main content
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bouncing bunny mascot
              AnimatedBuilder(
                animation: _bounce,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, -8 * _bounce.value),
                    child: child,
                  );
                },
                child: Image(image: AppAssets.image(
                  'assets/images/animals_and_behaviors/bunny_happy_face.png'),
                  width: 110,
                  height: 110,
                  errorBuilder: (_, __, ___) => const Text('🐰',
                      style: TextStyle(fontSize: 70)),
                ),
              ),
              const SizedBox(height: 16),

              // Speech bubble with title
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFFCE93D8),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6A1B9A).withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      tr(context, 'මා පසුපස කියමු', ta: 'என்னைப் பின்பற்றிச் சொல்', en: 'Speak after me'),
                      style: const TextStyle(
                        color: Color(0xFF6A1B9A),
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr(context, 'ශබ්දය අහලා නැවත කියන්න', ta: 'குரலைக் கேட்டு மீண்டும் சொல்லுங்கள்', en: 'Listen and repeat'),
                      style: TextStyle(
                        color: const Color(0xFF6A1B9A).withValues(alpha: 0.60),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Cute play button
              GestureDetector(
                onTap: _playAudio,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6A1B9A).withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (_) => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(Icons.star_rounded,
                        color: Color(0xFFFFD54F), size: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Speak-after-me video spread: video + sentence with bunny ─────────────────

class _SpeakAfterMeVideoSpread extends StatefulWidget {
  const _SpeakAfterMeVideoSpread({
    required this.videoPath,
    required this.muted,
    required this.storyId,
    required this.recordingPath,
    required this.onRecordingChanged,
    this.onPlayStateChanged,
  });

  final String videoPath;
  final bool muted;
  final String storyId;
  final String? recordingPath;
  final ValueChanged<String?> onRecordingChanged;
  final ValueChanged<bool>? onPlayStateChanged;

  @override
  State<_SpeakAfterMeVideoSpread> createState() =>
      _SpeakAfterMeVideoSpreadState();
}

class _SpeakAfterMeVideoSpreadState extends State<_SpeakAfterMeVideoSpread> {
  late final VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppAssets.videoController(widget.videoPath)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.setVolume(widget.muted ? 0 : 1);
        _controller.play();
        widget.onPlayStateChanged?.call(true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
      widget.onPlayStateChanged?.call(false);
    } else {
      if (_controller.value.position >= _controller.value.duration) {
        _controller.seekTo(Duration.zero);
      }
      _controller.play();
      widget.onPlayStateChanged?.call(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: AppAssets.image('assets/images/background/bg_01.jpg'), fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFF3E5F5).withValues(alpha: 0.80),
                const Color(0xFFFFF8E1).withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;

                final videoCard = _buildVideoCard();
                final sentenceCard = _buildSentenceCard(context);

                if (isLandscape) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: videoCard),
                      const SizedBox(width: 14),
                      Expanded(flex: 2, child: sentenceCard),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    videoCard,
                    const SizedBox(height: 14),
                    Expanded(child: sentenceCard),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoCard() {
    final ready = _controller.value.isInitialized;
    return GestureDetector(
      onTap: _togglePlay,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFCE93D8), width: 4),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6A1B9A).withValues(alpha: 0.20),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: ready ? _controller.value.aspectRatio : 16 / 9,
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                if (ready)
                  VideoPlayer(_controller)
                else
                  const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF6A1B9A),
                    ),
                  ),
                if (ready && !_controller.value.isPlaying)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 56,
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

  Widget _buildSentenceCard(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFCE93D8),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6A1B9A).withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Label badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF9C27B0).withValues(alpha: 0.15),
                      const Color(0xFFE1BEE7).withValues(alpha: 0.30),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🗣️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      tr(context, 'මා පසුපස කියමු', ta: 'என்னைப் பின்பற்றிச் சொல்', en: 'Speak after me'),
                      style: const TextStyle(
                        color: Color(0xFF6A1B9A),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // Record-and-listen-back, same control as the vocab word cards.
              Expanded(
                child: Center(
                  child: _RecordWordButton(
                    key: ValueKey('record_speak_after_me_${widget.storyId}'),
                    storyId: widget.storyId,
                    wordIndex: _kSpeakAfterMeRecordingIndex,
                    initialPath: widget.recordingPath,
                    accent: const Color(0xFF6A1B9A),
                    onRecordingChanged: widget.onRecordingChanged,
                  ),
                ),
              ),

              // Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('🌟', style: TextStyle(fontSize: 18)),
                  SizedBox(width: 4),
                  Text('⭐', style: TextStyle(fontSize: 18)),
                  SizedBox(width: 4),
                  Text('🌟', style: TextStyle(fontSize: 18)),
                ],
              ),
            ],
          ),
        ),

        // Bunny peeking from top-right
        Positioned(
          top: -20,
          right: 8,
          child: Image(image: AppAssets.image(
            'assets/images/animals_and_behaviors/bunny_happy_face.png'),
            width: 48,
            height: 48,
            errorBuilder: (_, __, ___) => const Text('🐰',
                style: TextStyle(fontSize: 28)),
          ),
        ),

        // Flower decoration bottom-left
        const Positioned(
          bottom: 4,
          left: 8,
          child: Text('🌸', style: TextStyle(fontSize: 20)),
        ),
      ],
    );
  }
}

// ─── Home-activity spread: cute full-bleed card matching the other enhanced
// section pages (background illustration + floating decorations + white
// content card), instead of the old split icon-card + text-card layout.

class _ParentActivitySpread extends StatelessWidget {
  const _ParentActivitySpread({required this.activity});

  final String activity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: AppAssets.image('assets/images/background/bg_01.jpg'), fit: BoxFit.cover),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xE6FFF3E0),
                Color(0xE6FFE0B2),
                Color(0xCCFFF8E1),
              ],
            ),
          ),
        ),

        // Floating decorations
        const Positioned(top: 26, left: 22, child: Text('🏡', style: TextStyle(fontSize: 28))),
        const Positioned(top: 64, right: 26, child: Text('✏️', style: TextStyle(fontSize: 26))),
        const Positioned(bottom: 90, left: 28, child: Text('📚', style: TextStyle(fontSize: 26))),
        const Positioned(bottom: 36, right: 34, child: Text('🌟', style: TextStyle(fontSize: 28))),

        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFF8F00), Color(0xFFE65100)],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE65100)
                                .withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.home_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(context, 'ගෙදර වැඩ', ta: 'வீட்டுப் பணி', en: 'Home activity'),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFBF360C),
                            ),
                          ),
                          Text(
                            tr(context, 'දෙමාපියන් සමඟ කරමු', ta: 'பெற்றோருடன் செய்வோம்', en: 'Do with parents'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8D6E63),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // ── Activity card ──────────────────────────────────
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: const Color(0xFFFFCC80), width: 3),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFFE65100).withValues(alpha: 0.15),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        activity,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 2.0,
                          color: Color(0xFF4E342E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ── Completion badge ───────────────────────────────
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8F00).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: const Color(0xFFFF8F00).withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFFF8F00), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        tr(context, 'ඉතා හොඳ! ඔබ කතාව නිමා කළා.', ta: 'மிக நல்லது! நீ கதையை முடித்தாய்.', en: 'Very good! You finished the story.'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE65100),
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
    );
  }
}

// ─── Story video spread: full-width video player with controls ──────────────

class _StoryVideoSpread extends StatefulWidget {
  const _StoryVideoSpread({
    required this.videoPath,
    required this.color,
    required this.muted,
    this.onPlayStateChanged,
    this.onVideoEnd,
  });

  final String videoPath;
  final Color color;
  final bool muted;
  final ValueChanged<bool>? onPlayStateChanged;

  /// Called once, the first time the clip reaches its end — lets the parent
  /// gate the "next" button on having actually watched the video.
  final VoidCallback? onVideoEnd;

  @override
  State<_StoryVideoSpread> createState() => _StoryVideoSpreadState();
}

class _StoryVideoSpreadState extends State<_StoryVideoSpread> {
  late final VideoPlayerController _controller;
  bool _endReported = false;

  @override
  void initState() {
    super.initState();
    _controller = AppAssets.videoController(widget.videoPath)
      ..addListener(_checkForEnd)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.setVolume(widget.muted ? 0 : 1);
        _controller.play();
        widget.onPlayStateChanged?.call(true);
      });
  }

  void _checkForEnd() {
    final value = _controller.value;
    if (!_endReported &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _endReported = true;
      widget.onVideoEnd?.call();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_checkForEnd);
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller.seekTo(Duration.zero);
    _controller.play();
    widget.onPlayStateChanged?.call(true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              if (!value.isInitialized) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }
              return FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: value.size.width,
                  height: value.size.height,
                  child: VideoPlayer(_controller),
                ),
              );
            },
          ),

          // Replay control — bottom-right corner, clear of the right-edge
          // page-advance tap zone so it doesn't also turn the page. Always
          // visible once the player is ready (also keeps that corner
          // covered while the clip is still playing); disabled/dimmed
          // until it ends.
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              if (!value.isInitialized) return const SizedBox.shrink();
              final ended =
                  value.duration > Duration.zero && value.position >= value.duration;
              return Positioned(
                bottom: 36,
                right: 68,
                child: GestureDetector(
                  onTap: ended ? _replay : null,
                  child: AnimatedOpacity(
                    opacity: ended ? 1.0 : 0.35,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.replay_rounded,
                        color: widget.color,
                        size: 26,
                      ),
                    ),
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

// ─── Shared full-screen video page ────────────────────────────────────────────
// Reused for the record-instructions and question-intro videos. Auto-plays on
// mount; tap anywhere to pause/resume. No looping — stays on last frame when
// finished so the child can tap "next" at their own pace.

class _SharedVideoPage extends StatefulWidget {
  const _SharedVideoPage({super.key, required this.videoPath, this.onVideoEnd});

  final String videoPath;

  /// Called once, the first time the clip reaches its end — lets the parent
  /// gate the "next" button on having actually watched the video.
  final VoidCallback? onVideoEnd;

  @override
  State<_SharedVideoPage> createState() => _SharedVideoPageState();
}

class _SharedVideoPageState extends State<_SharedVideoPage> {
  late final VideoPlayerController _controller;
  bool _endReported = false;

  @override
  void initState() {
    super.initState();
    _controller = AppAssets.videoController(widget.videoPath)
      ..addListener(_checkForEnd)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.play();
      });
  }

  void _checkForEnd() {
    final value = _controller.value;
    if (!_endReported &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _endReported = true;
      widget.onVideoEnd?.call();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_checkForEnd);
    _controller.dispose();
    super.dispose();
  }

  void _replay() {
    _controller.seekTo(Duration.zero);
    _controller.play();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller.value.isInitialized;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video scaled to fill the full screen (cover), matching the
          // device orientation. FittedBox clips any overflow so there are
          // no black bars regardless of the video's native aspect ratio.
          if (ready)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // Replay control — bottom-right corner, clear of the right-edge
          // page-advance tap zone so it doesn't also turn the page. Always
          // visible once the player is ready (also keeps that corner
          // covered while the clip is still playing); disabled/dimmed
          // until it ends. Wrapped in its own ValueListenableBuilder since
          // this widget's build() doesn't otherwise rebuild as playback
          // position changes.
          if (ready)
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller,
              builder: (context, value, child) {
                final ended = value.duration > Duration.zero &&
                    value.position >= value.duration;
                return Positioned(
                  bottom: 36,
                  right: 68,
                  child: GestureDetector(
                    onTap: ended ? _replay : null,
                    child: AnimatedOpacity(
                      opacity: ended ? 1.0 : 0.35,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.replay_rounded,
                          color: Color(0xFF0D8B6F),
                          size: 26,
                        ),
                      ),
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

// ─── Orientation-adaptive vocabulary intro video ──────────────────────────────
// Replaces the old "වචන සෙල්ලම" SectionIconPage title card.
// • Sinhala  → plays the portrait video in portrait, landscape video in
//              landscape. Keyed on the video path so the player is fully
//              recreated (and the correct clip starts from scratch) whenever
//              the device rotates.
// • Tamil / English → falls back to the coloured section-title card until
//                     the language-specific videos are uploaded.

class _VocabIntroVideoSpread extends StatelessWidget {
  const _VocabIntroVideoSpread({required this.langCode, this.onVideoEnd});

  final String langCode;

  /// Called once the clip reaches its end — or immediately, deferred to the
  /// next frame, when falling back to the non-video title card so "next"
  /// isn't stuck waiting for a video that will never play.
  final VoidCallback? onVideoEnd;

  // Portrait variants only exist for Sinhala today, so English/Tamil reuse
  // their landscape video regardless of device orientation.
  static const _portraitVideosByLang = {
    'si': 'assets/videos/stories/vocabulary_portrait_sinhala.mp4',
    'en': 'assets/videos/stories/vocabulary_english_lanscape.mp4',
    'ta': 'assets/videos/stories/vocabulary_tamil_landscape.mp4',
  };
  static const _landscapeVideosByLang = {
    'si': 'assets/videos/stories/vocabulary_landscape_sinhala.mp4',
    'en': 'assets/videos/stories/vocabulary_english_lanscape.mp4',
    'ta': 'assets/videos/stories/vocabulary_tamil_landscape.mp4',
  };

  @override
  Widget build(BuildContext context) {
    if (!_kStoryVideoLangs.contains(langCode)) {
      // Fallback: keep the coloured section-title card for languages without
      // a translated video yet (e.g. Indonesian). There's no video to watch
      // here, so "next" shouldn't wait on one.
      WidgetsBinding.instance.addPostFrameCallback((_) => onVideoEnd?.call());
      return _SectionIconPage(
        icon: Icons.local_florist_rounded,
        label:
            tr(context, 'වචන සෙල්ලම', ta: 'சொல் விளையாட்டு', en: 'Word Play'),
        subtitle: tr(context, 'අලුත් වචන ඉගෙනගනිමු',
            ta: 'புதிய சொற்களைக் கற்றுக்கொள்வோம்',
            en: 'Let\'s learn new words'),
        color: const Color(0xFF43A047),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final videoPath = isLandscape
            ? _landscapeVideosByLang[langCode]!
            : _portraitVideosByLang[langCode]!;
        // ValueKey forces a full widget rebuild — and thus a fresh
        // VideoPlayerController — whenever the orientation changes.
        return _SharedVideoPage(
          key: ValueKey(videoPath),
          videoPath: videoPath,
          onVideoEnd: onVideoEnd,
        );
      },
    );
  }
}