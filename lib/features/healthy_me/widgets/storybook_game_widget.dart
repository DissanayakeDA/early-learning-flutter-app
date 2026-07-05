import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import '../../../core/utils/tts_helper.dart';
import '../../../core/assets/app_assets.dart';

class StorybookGameWidget extends StatefulWidget {
  final String activityId;
  final Map<String, dynamic> gameData;
  final String languageCode;
  final VoidCallback onCompleted;

  const StorybookGameWidget({
    required this.activityId,
    required this.gameData,
    required this.onCompleted,
    this.languageCode = 'si',
    super.key,
  });

  @override
  State<StorybookGameWidget> createState() => _StorybookGameWidgetState();
}

class _StorybookGameWidgetState extends State<StorybookGameWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _completeSubscription;
  bool _isUsingAudioPlayer = false;
  Duration? _audioDuration;

  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isVideoLoading = false;

  bool get _isCurrentlyPlayingVideo =>
      _videoController != null && _isVideoInitialized;

  int _currentPageIndex = 0;
  bool _isPlayingAudio = false;
  double _audioProgress = 0.0;
  Timer? _idleTimer;
  Timer? _ttsProgressTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playPageAudio(0);
    });

    _durationSubscription = _audioPlayer.onDurationChanged.listen((duration) {
      if (_isUsingAudioPlayer) {
        _audioDuration = duration;
      }
    });
    _positionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      if (mounted && _isUsingAudioPlayer && _audioDuration != null && _audioDuration!.inMilliseconds > 0) {
        setState(() {
          _audioProgress = position.inMilliseconds / _audioDuration!.inMilliseconds;
        });
      }
    });
    _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted && _isUsingAudioPlayer) {
        setState(() {
          _isPlayingAudio = false;
          _audioProgress = 1.0;
        });
        if (_videoController != null && _isVideoInitialized) {
          _videoController!.pause();
        }
        _handleVideoCompleted();
      }
    });
  }

  @override
  void dispose() {
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _completeSubscription?.cancel();
    _ttsProgressTimer?.cancel();
    TtsHelper.stop();
    TtsHelper.onComplete = null;
    _audioPlayer.dispose();
    if (_videoController != null) {
      _videoController!.removeListener(_videoListener);
      _videoController!.dispose();
    }
    _cancelIdleTimer();
    super.dispose();
  }

  String _getVideoAssetPath(int pageIndex) {
    return 'assets/videos/storybook/${widget.activityId}/page_$pageIndex.mp4';
  }

  /// Loads and plays the video at [assetPath]. Returns `true` if the video
  /// initialised and started, `false` if there is no such video (or it failed
  /// to load) so the caller can fall back to plain audio / TTS.
  ///
  /// Media now lives on S3, so we can't consult the local asset manifest to
  /// know what exists — we just try and fall back on failure.
  Future<bool> _initVideo(String assetPath, {String? audioPath, String? ttsText}) async {
    // Release other audio locks/focus
    await _audioPlayer.stop();
    await TtsHelper.stop();

    setState(() {
      _isVideoInitialized = false;
      _isVideoLoading = true;
    });
    if (_videoController != null) {
      _videoController!.removeListener(_videoListener);
      await _videoController!.pause();
      await _videoController!.dispose();
      _videoController = null;
    }

    // When a dub track is provided (e.g. Tamil) we mute the video and play that
    // track over it.
    final bool useAudio = audioPath != null;

    final controller = AppAssets.videoController(assetPath);
    _videoController = controller;
    try {
      await controller.initialize();
      // A missing remote file can resolve without throwing but flag an error.
      if (controller.value.hasError) {
        throw Exception(controller.value.errorDescription ?? 'video error');
      }
    } catch (e) {
      debugPrint("Video unavailable, falling back: $e");
      if (identical(_videoController, controller)) {
        _videoController = null;
      }
      await controller.dispose();
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
          _isVideoLoading = false;
        });
      }
      return false;
    }

    if (!mounted) {
      if (identical(_videoController, controller)) {
        _videoController = null;
      }
      await controller.dispose();
      return false;
    }

    if (useAudio || ttsText != null) {
      await controller.setVolume(0.0);
    } else {
      await controller.setVolume(1.0);
    }
    controller.addListener(_videoListener);
    setState(() {
      _isVideoInitialized = true;
      _isVideoLoading = false;
      _isPlayingAudio = true;
      _audioProgress = 0.0;
      _audioDuration = null;
      _isUsingAudioPlayer = useAudio;
    });
    await controller.play();
    if (useAudio) {
      try {
        await _audioPlayer.play(AppAssets.audioSource(audioPath));
      } catch (e) {
        // Dub track missing — unmute the video so there's still narration.
        debugPrint("Dub audio unavailable, using video audio: $e");
        await controller.setVolume(1.0);
        if (mounted) {
          setState(() {
            _isUsingAudioPlayer = false;
          });
        }
      }
    } else if (ttsText != null) {
      await _playTts(ttsText);
    }
    return true;
  }

  void _videoListener() {
    if (!mounted || _videoController == null) return;
    
    final position = _videoController!.value.position;
    final duration = _videoController!.value.duration;
    
    if (!_isUsingAudioPlayer) {
      if (duration.inMilliseconds > 0) {
        setState(() {
          _audioProgress = position.inMilliseconds / duration.inMilliseconds;
          _isPlayingAudio = _videoController!.value.isPlaying;
        });
      }
      
      if (_videoController!.value.position >= _videoController!.value.duration && !_videoController!.value.isPlaying) {
        setState(() {
          _isPlayingAudio = false;
          _audioProgress = 1.0;
        });
        _handleVideoCompleted();
      }
    }
  }

  bool _isAutoTransitioning = false;

  void _handleVideoCompleted() async {
    if (!mounted || _isAutoTransitioning) return;

    // Main page narration finished playing; every page is plain narration
    // (question/choice pages are disabled), so always advance or finish.
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final isLastPage = _currentPageIndex == pages.length - 1;

    setState(() {
      _isAutoTransitioning = true;
    });

    // Wait a short moment (e.g. 1.8 seconds) so the page transition doesn't feel abrupt
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    if (isLastPage) {
      widget.onCompleted();
    } else {
      _changePage(1);
    }
  }

  String _getCurrentPageText() {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    if (_currentPageIndex >= pages.length) return '';
    final currentPage = pages[_currentPageIndex];
    if (widget.languageCode == 'ta' && widget.gameData['tamil'] != null) {
      final tamilPages = widget.gameData['tamil']['pages'] as List?;
      if (tamilPages != null && _currentPageIndex < tamilPages.length) {
        final tamilPage = tamilPages[_currentPageIndex] as Map<String, dynamic>?;
        if (tamilPage != null && tamilPage['text'] != null) {
          return tamilPage['text'] as String;
        }
      }
    } else if (widget.languageCode == 'en' && widget.gameData['english'] != null) {
      final englishPages = widget.gameData['english']['pages'] as List?;
      if (englishPages != null && _currentPageIndex < englishPages.length) {
        final englishPage = englishPages[_currentPageIndex] as Map<String, dynamic>?;
        if (englishPage != null && englishPage['text'] != null) {
          return englishPage['text'] as String;
        }
      }
    }
    return currentPage['text'] as String? ?? '';
  }

  Future<void> _playPageAudio(int pageIndex) async {
    final videoPath = _getVideoAssetPath(pageIndex);
    final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
    final String audioPath = '$audioPrefix${widget.activityId}_page_$pageIndex.mp3';

    if (widget.languageCode == 'en') {
      final String text = _getCurrentPageText();
      // Try the page video (narrated by TTS); fall back to TTS only.
      final playedVideo = await _initVideo(videoPath, ttsText: text);
      if (!playedVideo) {
        await _playTts(text);
      }
      return;
    }

    // Tamil / Sinhala: try the page video (Tamil gets a dubbed audio track);
    // fall back to the plain audio file.
    final playedVideo = await _initVideo(
      videoPath,
      audioPath: widget.languageCode == 'ta' ? audioPath : null,
    );
    if (!playedVideo) {
      await _playFile(audioPath);
    }
  }

  void _replayCurrentAudio() {
    _playPageAudio(_currentPageIndex);
  }

  Future<void> _playFile(String assetPath) async {
    await _audioPlayer.stop();
    if (_videoController != null && _isVideoInitialized) {
      _videoController!.removeListener(_videoListener);
      await _videoController!.pause();
      await _videoController!.dispose();
      _videoController = null;
      setState(() {
        _isVideoInitialized = false;
      });
    }

    if (!mounted) return;

    // Media is remote on S3, so we can't consult the local asset manifest.
    // Optimistically play; if the file isn't there the player throws and we
    // stop showing playback.
    setState(() {
      _isUsingAudioPlayer = true;
      _isPlayingAudio = true;
      _audioDuration = null;
      _audioProgress = 0.0;
    });
    try {
      await _audioPlayer.play(AppAssets.audioSource(assetPath));
    } catch (e) {
      debugPrint("Error playing audio: $e");
      setState(() {
        _isUsingAudioPlayer = false;
        _isPlayingAudio = false;
        _audioProgress = 0.0;
      });
    }
  }

  void _togglePlayPause() async {
    if (_isPlayingAudio) {
      if (_isUsingAudioPlayer) {
        await _audioPlayer.pause();
      } else if (widget.languageCode == 'en') {
        _ttsProgressTimer?.cancel();
        await TtsHelper.stop();
      }
      if (_videoController != null && _isVideoInitialized) {
        await _videoController!.pause();
      }
      setState(() {
        _isPlayingAudio = false;
      });
    } else {
      if (widget.languageCode == 'en') {
        _replayCurrentAudio();
        if (_videoController != null && _isVideoInitialized) {
          await _videoController!.play();
        }
        return;
      }
      if (_audioProgress >= 1.0) {
        setState(() {
          _audioProgress = 0.0;
        });
        if (_isUsingAudioPlayer) {
          await _audioPlayer.seek(Duration.zero);
        }
        if (_videoController != null && _isVideoInitialized) {
          await _videoController!.seekTo(Duration.zero);
        }
      }
      if (_isUsingAudioPlayer) {
        await _audioPlayer.resume();
      }
      if (_videoController != null && _isVideoInitialized) {
        await _videoController!.play();
      }
      setState(() {
        _isPlayingAudio = true;
      });
    }
  }

  Future<void> _playTts(String text) async {
    _ttsProgressTimer?.cancel();
    await _audioPlayer.stop();
    await TtsHelper.stop();

    if (_videoController != null && _isVideoInitialized) {
      if (!_isCurrentlyPlayingVideo) {
        _videoController!.removeListener(_videoListener);
        await _videoController!.pause();
        await _videoController!.dispose();
        _videoController = null;
        setState(() {
          _isVideoInitialized = false;
        });
      }
    }

    if (!mounted) return;

    setState(() {
      _isUsingAudioPlayer = false;
      _isPlayingAudio = true;
      _audioDuration = null;
      _audioProgress = 0.0;
    });

    final wordCount = text.split(RegExp(r'\s+')).length;
    final estimatedDurationMs = (wordCount * 450) + 1000;
    final startTime = DateTime.now();

    _ttsProgressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || !_isPlayingAudio) {
        timer.cancel();
        return;
      }
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      setState(() {
        _audioProgress = (elapsed / estimatedDurationMs).clamp(0.0, 0.99);
      });
    });

    TtsHelper.onComplete = () {
      _ttsProgressTimer?.cancel();
      if (mounted) {
        setState(() {
          _isPlayingAudio = false;
          _audioProgress = 1.0;
        });
        if (_videoController != null && _isVideoInitialized) {
          _videoController!.pause();
        }
        _handleVideoCompleted();
      }
    };

    await TtsHelper.speak(text, languageCode: 'en-US');
  }

  void _startIdleTimer() {
    _cancelIdleTimer();
    _idleTimer = Timer(const Duration(seconds: 35), () {
      if (mounted) {
        _showHelpDialog();
      }
    });
  }

  void _cancelIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: const BorderSide(color: Color(0xFFB2DFDB), width: 3),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '💡',
                      style: TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.languageCode == 'ta' ? 'உதவி தேவையா?' : 'උදව්වක් අවශ්‍යද?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0D8B6F),
                        fontFamily:
                            Theme.of(context).textTheme.bodyLarge?.fontFamily,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.languageCode == 'ta'
                      ? 'தங்கம், இந்த கேள்விக்கான பதில் உங்களுக்கு மறந்துவிட்டதா? நாம் மீண்டும் கதையைப் படிப்போமா?'
                      : 'පැටියෝ, ඔයාට මේ ප්‍රශ්නයට උත්තරය අමතකද? අපි ආයෙත් මුල් කතාව කියවමුද?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF5D4037),
                    height: 1.4,
                    fontFamily:
                        Theme.of(context).textTheme.bodyLarge?.fontFamily,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    // Card 1: Read Story again (Confused Baby)
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          _goToStartPage();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFF80CBC4), width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF80CBC4)
                                    .withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 90,
                                child: Image(image: AppAssets.image(
                                  'assets/images/baby_scratching_head.png'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.languageCode == 'ta' ? 'ஆம், கதையைப் படிப்போம் 📖' : 'ඔව්, කතාව කියවමු 📖',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF004D40),
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Card 2: Keep answering (Proud Baby)
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          _startIdleTimer();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFF3E0), Color(0xFFFFCC80)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFFFFB74D), width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFB74D)
                                    .withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 90,
                                child: Image(image: AppAssets.image(
                                  'assets/images/baby_proud.png'),
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.languageCode == 'ta' ? 'நான் பதிலளிக்கிறேன் 💪' : 'මම උත්තර දෙන්නම් 💪',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE65100),
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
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
      },
    );
  }

  void _goToStartPage() async {
    _cancelIdleTimer();
    await _audioPlayer.stop();
    if (_videoController != null && _isVideoInitialized) {
      await _videoController!.pause();
    }
    setState(() {
      _currentPageIndex = 0;
      _isPlayingAudio = false;
      _audioProgress = 0.0;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    await _playPageAudio(0);
  }

  void _changePage(int direction) async {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final newIndex = _currentPageIndex + direction;

    if (newIndex >= 0 && newIndex < pages.length) {
      await _audioPlayer.stop();
      if (_videoController != null && _isVideoInitialized) {
        await _videoController!.pause();
      }
      _cancelIdleTimer();
      setState(() {
        _currentPageIndex = newIndex;
        _isAutoTransitioning = false;
        _isPlayingAudio = false;
        _audioProgress = 0.0;
      });

      await Future.delayed(const Duration(milliseconds: 300));
      await _playPageAudio(newIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);

    final isLastPage = _currentPageIndex == pages.length - 1;

    // Every storybook page is narrated (video, audio, or TTS), so the
    // play/scrub control is always available.
    const showAudioController = true;


    // Animated Illustration — show the video region only when a controller is
    // actually live.
    final showVideo = _videoController != null && _isVideoInitialized;
    final illustrationContainer = Container(
      width: double.infinity,
      height: double.infinity,
      decoration: showVideo
          ? null // No border or background when playing video
          : BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF0FFF4), Color(0xFFF9FBE7)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD4E157), width: 2),
            ),
      alignment: Alignment.center,
      child: showVideo
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            )
          : (_isVideoLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF0D8B6F),
                  ),
                )
              : const SizedBox.shrink()),
    );

    // Audio Narration Player
    final audioPlayerContainer = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _togglePlayPause,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFF0D8B6F),
              child: Icon(
                _isPlayingAudio
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF0D8B6F),
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: const Color(0xFF0D8B6F),
              ),
              child: Slider(
                value: _audioProgress,
                onChanged: (val) {
                  setState(() {
                    _audioProgress = val;
                    if (_isUsingAudioPlayer) {
                      if (_audioDuration != null) {
                        final targetMs = (val * _audioDuration!.inMilliseconds).round();
                        _audioPlayer.seek(Duration(milliseconds: targetMs));
                      }
                    } else if (_isCurrentlyPlayingVideo && _videoController != null && _isVideoInitialized) {
                      final duration = _videoController!.value.duration;
                      if (duration.inMilliseconds > 0) {
                        final targetMs = (val * duration.inMilliseconds).round();
                        _videoController!.seekTo(Duration(milliseconds: targetMs));
                      }
                    }
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.volume_up_rounded, color: Colors.grey.shade600, size: 22),
        ],
      ),
    );


    return Stack(
      children: [
        // 1. Full Screen Illustration/Video
        Positioned.fill(
          child: Container(
            color: const Color(0xFF1E1E1E), // Dark background for video
            child: Center(child: illustrationContainer),
          ),
        ),

        // 2. Audio Player (bottom center)
        if (showAudioController)
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: audioPlayerContainer,
              ),
            ),
          ),

        // 3. Previous Button (left side, floating)
        if (_currentPageIndex > 0)
          Positioned(
            left: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: SizedBox(
                width: 64,
                height: 64,
                child: FloatingActionButton(
                  heroTag: 'prevBtn',
                  onPressed: () => _changePage(-1),
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  elevation: 4,
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Color(0xFF0D8B6F), size: 32),
                ),
              ),
            ),
          ),

        // 4. Next / Finish Button (right side, floating)
          Positioned(
            right: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: SizedBox(
                width: 64,
                height: 64,
                child: FloatingActionButton(
                  heroTag: 'nextBtn',
                  onPressed: () {
                    if (isLastPage) {
                      widget.onCompleted();
                    } else {
                      _changePage(1);
                    }
                  },
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  elevation: 4,
                  child: Icon(
                    isLastPage
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    color: const Color(0xFF0D8B6F),
                    size: 32,
                  ),
                ),
              ),
            ),
          ),

      ],
    );
  }
}
