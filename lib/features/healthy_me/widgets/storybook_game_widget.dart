import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import '../../../core/utils/tts_helper.dart';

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

class _StorybookGameWidgetState extends State<StorybookGameWidget>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _completeSubscription;
  bool _isUsingAudioPlayer = false;
  Duration? _audioDuration;

  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _pageVideoExists = false;
  bool _pageAudioExists = false;

  bool get _isCurrentlyPlayingVideo =>
      _showingChoiceVideo || (_pageVideoExists && _selectedChoiceIndex == null);

  int _currentPageIndex = 0;
  bool _isPlayingAudio = false;
  double _audioProgress = 0.0;
  Timer? _idleTimer;
  Timer? _ttsProgressTimer;

  // Question/Interaction States
  int? _selectedChoiceIndex;
  bool? _isCorrectChoice;
  String _feedbackText = '';
  bool _showingChoiceVideo = false;

  // Animation controllers
  late AnimationController _bounceController;
  late AnimationController _floatController;
  late AnimationController _correctPulseController;
  late Animation<double> _bounceAnim;
  late Animation<double> _floatAnim;
  late Animation<double> _correctPulseAnim;

  @override
  void initState() {
    super.initState();
    _initAnimations();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _updateMediaExistence(0);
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

  Future<void> _updateMediaExistence(int pageIndex) async {
    final bundle = DefaultAssetBundle.of(context);
    final videoPath = _getVideoAssetPath(pageIndex);
    bool videoExists = false;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      videoExists = manifest.listAssets().contains(videoPath);
    } catch (e) {
      debugPrint("Error checking video asset: $e");
    }

    final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
    final audioPath = '$audioPrefix${widget.activityId}_page_$pageIndex.mp3';
    bool audioExists = false;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      audioExists = manifest.listAssets().contains('assets/$audioPath');
    } catch (e) {
      debugPrint("Error checking audio asset: $e");
    }

    if (mounted) {
      setState(() {
        _pageVideoExists = videoExists;
        _pageAudioExists = audioExists;
      });
    }
  }

  Future<bool> _checkChoiceVideoExists(int choiceIndex) async {
    final videoPath = _getVideoAssetPath(_currentPageIndex, choiceIndex: choiceIndex);
    bool exists = false;
    final bundle = DefaultAssetBundle.of(context);
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      exists = manifest.listAssets().contains(videoPath);
    } catch (e) {
      debugPrint("Error checking choice video: $e");
    }
    return exists;
  }

  void _initAnimations() {
    // Bounce animation for choice images (idle loop)
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Float/wobble animation for story illustration emoji
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Correct answer pulse animation
    _correctPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _correctPulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(
          parent: _correctPulseController, curve: Curves.elasticOut),
    );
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
    _bounceController.dispose();
    _floatController.dispose();
    _correctPulseController.dispose();
    super.dispose();
  }

  String _getVideoAssetPath(int pageIndex, {int? choiceIndex}) {
    final String baseDir = 'assets/videos/storybook/${widget.activityId}';
    if (choiceIndex != null) {
      return '$baseDir/choice_$choiceIndex.mp4';
    }
    return '$baseDir/page_$pageIndex.mp4';
  }

  Future<void> _initVideo(String assetPath, {String? audioPath, String? ttsText}) async {
    final bundle = DefaultAssetBundle.of(context);
    // Release other audio locks/focus
    await _audioPlayer.stop();
    await TtsHelper.stop();

    setState(() {
      _isVideoInitialized = false;
    });
    if (_videoController != null) {
      _videoController!.removeListener(_videoListener);
      await _videoController!.pause();
      await _videoController!.dispose();
      _videoController = null;
    }
    bool useAudio = false;
    if (audioPath != null) {
      try {
        final manifest = await AssetManifest.loadFromAssetBundle(bundle);
        useAudio = manifest.listAssets().contains('assets/$audioPath');
      } catch (e) {
        debugPrint("Error checking Tamil audio existence: $e");
      }
    }

    _videoController = VideoPlayerController.asset(assetPath);
    try {
      await _videoController!.initialize();
      if (useAudio || ttsText != null) {
        await _videoController!.setVolume(0.0);
      } else {
        await _videoController!.setVolume(1.0);
      }
      _videoController!.addListener(_videoListener);
      setState(() {
        _isVideoInitialized = true;
        _isPlayingAudio = true;
        _audioProgress = 0.0;
        _audioDuration = null;
        _isUsingAudioPlayer = useAudio;
      });
      await _videoController!.play();
      if (useAudio) {
        await _audioPlayer.play(AssetSource(audioPath!));
      } else if (ttsText != null) {
        await _playTts(ttsText);
      }
    } catch (e) {
      debugPrint("Error initializing video: $e");
    }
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

  void _handleVideoCompleted() async {
    if (!mounted) return;
    if (_showingChoiceVideo) {
      setState(() {
        _showingChoiceVideo = false;
      });
      
      if (_isCorrectChoice == true) {
        widget.onCompleted();
      } else {
        setState(() {
          _selectedChoiceIndex = null;
          _isCorrectChoice = null;
          _feedbackText = '';
          _audioProgress = 0.0;
        });
        await _playPageAudio(_currentPageIndex);
      }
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

  List<Map<String, dynamic>> _getResolvedChoices(Map<String, dynamic> currentPage, int pageIndex) {
    final originalChoices = currentPage['choices'] != null
        ? List<Map<String, dynamic>>.from(currentPage['choices'])
        : <Map<String, dynamic>>[];
    
    if (widget.languageCode == 'ta' && widget.gameData['tamil'] != null) {
      final tamilPages = widget.gameData['tamil']['pages'] as List?;
      if (tamilPages != null && pageIndex < tamilPages.length) {
        final tamilPage = tamilPages[pageIndex] as Map<String, dynamic>?;
        final tamilChoices = tamilPage?['choices'] as List?;
        if (tamilChoices != null) {
          final resolved = <Map<String, dynamic>>[];
          for (int i = 0; i < originalChoices.length; i++) {
            final orig = originalChoices[i];
            if (i < tamilChoices.length) {
              final tam = tamilChoices[i] as Map<String, dynamic>;
              resolved.add({
                ...orig,
                'text': tam['text'] ?? orig['text'],
                'feedback': tam['feedback'] ?? orig['feedback'],
              });
            } else {
              resolved.add(orig);
            }
          }
          return resolved;
        }
      }
    } else if (widget.languageCode == 'en' && widget.gameData['english'] != null) {
      final englishPages = widget.gameData['english']['pages'] as List?;
      if (englishPages != null && pageIndex < englishPages.length) {
        final englishPage = englishPages[pageIndex] as Map<String, dynamic>?;
        final englishChoices = englishPage?['choices'] as List?;
        if (englishChoices != null) {
          final resolved = <Map<String, dynamic>>[];
          for (int i = 0; i < originalChoices.length; i++) {
            final orig = originalChoices[i];
            if (i < englishChoices.length) {
              final eng = englishChoices[i] as Map<String, dynamic>;
              resolved.add({
                ...orig,
                'text': eng['text'] ?? orig['text'],
                'feedback': eng['feedback'] ?? orig['feedback'],
              });
            } else {
              resolved.add(orig);
            }
          }
          return resolved;
        }
      }
    }
    return originalChoices;
  }

  Future<void> _playPageAudio(int pageIndex) async {
    await _updateMediaExistence(pageIndex);
    if (widget.languageCode == 'en') {
      final String text = _getCurrentPageText();
      if (_pageVideoExists) {
        final videoPath = _getVideoAssetPath(pageIndex);
        await _initVideo(videoPath, ttsText: text);
      } else {
        await _playTts(text);
      }
      return;
    }
    if (_pageVideoExists) {
      final videoPath = _getVideoAssetPath(pageIndex);
      final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
      final String audioPath = '$audioPrefix${widget.activityId}_page_$pageIndex.mp3';
      await _initVideo(videoPath, audioPath: widget.languageCode == 'ta' ? audioPath : null);
      return;
    }

    final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
    final String assetPath = '$audioPrefix${widget.activityId}_page_$pageIndex.mp3';
    await _playFile(assetPath);
  }

  Future<void> _playChoiceAudio(int choiceIndex, String feedbackText) async {
    final hasChoiceVideo = await _checkChoiceVideoExists(choiceIndex);
    if (widget.languageCode == 'en') {
      if (hasChoiceVideo) {
        final videoPath = _getVideoAssetPath(_currentPageIndex, choiceIndex: choiceIndex);
        await _initVideo(videoPath, ttsText: feedbackText);
      } else {
        await _playTts(feedbackText);
      }
      return;
    }
    if (hasChoiceVideo) {
      final videoPath = _getVideoAssetPath(_currentPageIndex, choiceIndex: choiceIndex);
      final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
      final String audioPath = '$audioPrefix${widget.activityId}_choice_$choiceIndex.mp3';
      await _initVideo(videoPath, audioPath: widget.languageCode == 'ta' ? audioPath : null);
      return;
    }

    final String audioPrefix = widget.languageCode == 'ta' ? 'audio/tamil/' : 'audio/';
    final String assetPath = '$audioPrefix${widget.activityId}_choice_$choiceIndex.mp3';
    await _playFile(assetPath);
  }

  void _replayCurrentAudio() {
    if (_selectedChoiceIndex != null) {
      _playChoiceAudio(_selectedChoiceIndex!, _feedbackText);
    } else {
      _playPageAudio(_currentPageIndex);
    }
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

    bool assetExists = false;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(DefaultAssetBundle.of(context));
      assetExists = manifest.listAssets().contains('assets/$assetPath');
    } catch (e) {
      debugPrint("Error checking asset manifest: $e");
    }

    if (assetExists) {
      setState(() {
        _isUsingAudioPlayer = true;
        _isPlayingAudio = true;
        _audioDuration = null;
        _audioProgress = 0.0;
      });
      try {
        await _audioPlayer.play(AssetSource(assetPath));
      } catch (e) {
        debugPrint("Error playing audio: $e");
        setState(() {
          _isPlayingAudio = false;
        });
      }
    } else {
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
                                child: Image.asset(
                                  'assets/images/baby_scratching_head.png',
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
                                child: Image.asset(
                                  'assets/images/baby_proud.png',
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
      _selectedChoiceIndex = null;
      _isCorrectChoice = null;
      _feedbackText = '';
      _showingChoiceVideo = false;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    await _playPageAudio(0);
  }

  void _selectChoice(int index, Map<String, dynamic> choice) async {
    await _audioPlayer.stop();
    if (_videoController != null && _isVideoInitialized) {
      await _videoController!.pause();
    }
    _cancelIdleTimer();
    final isCorrect = choice['isCorrect'] as bool? ?? false;
    final choiceVideoExists = await _checkChoiceVideoExists(index);
    setState(() {
      _selectedChoiceIndex = index;
      _isCorrectChoice = isCorrect;
      _feedbackText = choice['feedback'] as String? ?? '';
      _isPlayingAudio = false;
      _audioProgress = 0.0;
      if (choiceVideoExists) {
        _showingChoiceVideo = true;
      }
    });

    // Play correct pulse animation
    if (isCorrect) {
      _correctPulseController.forward(from: 0.0);
    } else {
      HapticFeedback.vibrate();
      // After 1.2s show correct answer automatically
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {}); // triggers correct card to glow
          _correctPulseController.forward(from: 0.0);
        }
      });
    }

    await Future.delayed(const Duration(milliseconds: 100));
    await _playChoiceAudio(index, _feedbackText);

    if (_isCorrectChoice == false) {
      _startIdleTimer();
    }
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
        _isPlayingAudio = false;
        _audioProgress = 0.0;
        _selectedChoiceIndex = null;
        _isCorrectChoice = null;
        _feedbackText = '';
        _showingChoiceVideo = false;
      });

      final nextPage = pages[newIndex];
      await Future.delayed(const Duration(milliseconds: 300));
      await _playPageAudio(newIndex);
      if (nextPage['choices'] != null) {
        _startIdleTimer();
      }
    }
  }

  // ─── Animated Image Choice Card ───────────────────────────────────────────

  Widget _buildAnimatedImageChoiceCard({
    required int index,
    required Map<String, dynamic> choice,
    required bool isSelected,
    bool isCorrectReveal = false,
  }) {
    final isCorrect = choice['isCorrect'] as bool? ?? false;
    final imagePath = choice['imagePath'] as String?;
    final label = choice['text'] as String? ?? '';

    // Visual state
    Color borderColor = const Color(0xFFB2DFDB);
    Color bgTop = Colors.white;
    Color bgBot = const Color(0xFFF0FFF4);
    Color labelBg = const Color(0xFF0D8B6F);
    double borderWidth = 2.0;

    if (isCorrectReveal) {
      borderColor = Colors.green.shade400;
      bgTop = const Color(0xFFE8F5E9);
      bgBot = const Color(0xFFC8E6C9);
      labelBg = Colors.green.shade600;
      borderWidth = 3.5;
    } else if (isSelected && isCorrect) {
      borderColor = Colors.green.shade500;
      bgTop = const Color(0xFFE8F5E9);
      bgBot = const Color(0xFFC8E6C9);
      labelBg = Colors.green.shade600;
      borderWidth = 3.5;
    } else if (isSelected && !isCorrect) {
      borderColor = Colors.red.shade400;
      bgTop = const Color(0xFFFFEBEE);
      bgBot = const Color(0xFFFFCDD2);
      labelBg = Colors.red.shade500;
      borderWidth = 3.5;
    }

    // Image content
    Widget imageWidget = imagePath != null
        ? Image.asset(imagePath, fit: BoxFit.contain)
        : Text(label,
            style: const TextStyle(fontSize: 52), textAlign: TextAlign.center);

    // Animation
    Widget animatedImage;
    if ((isSelected && isCorrect) || isCorrectReveal) {
      animatedImage =
          ScaleTransition(scale: _correctPulseAnim, child: imageWidget);
    } else if (!isSelected && !isCorrectReveal) {
      animatedImage = AnimatedBuilder(
        animation: _bounceAnim,
        builder: (ctx, child) => Transform.translate(
          offset:
              Offset(0, index.isEven ? _bounceAnim.value : -_bounceAnim.value),
          child: child,
        ),
        child: imageWidget,
      );
    } else {
      animatedImage = imageWidget;
    }

    // Badge icon
    IconData? badgeIcon;
    Color? badgeColor;
    if (isSelected && isCorrect) {
      badgeIcon = Icons.check_rounded;
      badgeColor = Colors.green.shade600;
    } else if (isSelected && !isCorrect) {
      badgeIcon = Icons.close_rounded;
      badgeColor = Colors.red.shade600;
    } else if (isCorrectReveal) {
      badgeIcon = Icons.check_rounded;
      badgeColor = Colors.green.shade600;
    }

    return GestureDetector(
      onTap: (_selectedChoiceIndex == null || _isCorrectChoice == false)
          ? () => _selectChoice(index, choice)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgTop, bgBot],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: [
            BoxShadow(
              color: (isSelected || isCorrectReveal)
                  ? borderColor.withValues(alpha: 0.30)
                  : const Color(0xFF0D8B6F).withValues(alpha: 0.10),
              blurRadius: (isSelected || isCorrectReveal) ? 18 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox.expand(
            child: Stack(
              children: [
                // Image area - top portion
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 38,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: animatedImage,
                  ),
                ),
                // Label bar - fixed 38px at bottom
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 38,
                  child: Container(
                    color: labelBg,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                // Badge top-right
                if (badgeIcon != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: badgeColor,
                      child: Icon(badgeIcon, color: Colors.white, size: 17),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Map<String, dynamic>>.from(widget.gameData['pages']);
    final currentPage = pages[_currentPageIndex];
    final pageEmoji = currentPage['emoji'] as String? ?? '📖';
    final pageText = _selectedChoiceIndex != null
        ? _feedbackText
        : (widget.languageCode == 'ta' || widget.languageCode == 'en' ? _getCurrentPageText() : (currentPage['text'] as String? ?? ''));
    final isLastPage = _currentPageIndex == pages.length - 1;

    final hasChoices = currentPage['choices'] != null;
    final showChoicesLayout = hasChoices && !_showingChoiceVideo;
    final choices = hasChoices
        ? _getResolvedChoices(currentPage, _currentPageIndex)
        : [];
    final canGoNext = !hasChoices || (_isCorrectChoice == true);

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final showAudioController = widget.languageCode == 'en' || _pageVideoExists || _pageAudioExists;
    final showReplayButton = widget.languageCode == 'en' || _pageVideoExists || _pageAudioExists || (_selectedChoiceIndex != null);

    // Animated Illustration
    final showVideo = _pageVideoExists || _showingChoiceVideo;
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
          ? ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: _isVideoInitialized && _videoController != null
                  ? AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: VideoPlayer(_videoController!),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF0D8B6F),
                      ),
                    ),
            )
          : AnimatedBuilder(
              animation: _floatAnim,
              builder: (context, child) => Transform.scale(
                scale: _floatAnim.value,
                child: child,
              ),
              child: Text(
                pageEmoji,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: isLandscape ? 64 : (hasChoices ? 64 : 96)),
              ),
            ),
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

    // Story Text
    final storyTextContainer = SingleChildScrollView(
      child: showReplayButton
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 48),
                Expanded(
                  child: Text(
                    pageText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5D4037),
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.replay_rounded),
                  color: const Color(0xFF0D8B6F),
                  iconSize: 24,
                  onPressed: _replayCurrentAudio,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFE0F2F1),
                    padding: const EdgeInsets.all(6),
                    shape: const CircleBorder(),
                  ),
                  tooltip: widget.languageCode == 'en' ? 'Replay' : (widget.languageCode == 'ta' ? 'மீண்டும் இயக்கு' : 'නැවත අහන්න'),
                ),
              ],
            )
          : Text(
              pageText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5D4037),
                height: 1.5,
              ),
            ),
    );

    // Question Header
    final questionHeader = showReplayButton
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: Text(
                  pageText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D8B6F),
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.replay_rounded),
                color: const Color(0xFF0D8B6F),
                iconSize: 20,
                onPressed: _replayCurrentAudio,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFE0F2F1),
                  padding: const EdgeInsets.all(4),
                  shape: const CircleBorder(),
                ),
                tooltip: widget.languageCode == 'ta' ? 'மீண்டும் இயக்கு' : 'නැවත අහන්න',
              ),
            ],
          )
        : Text(
            pageText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D8B6F),
              height: 1.3,
            ),
          );

    final hasImageChoices =
        choices.isNotEmpty && choices.every((c) => c['imagePath'] != null);

    // Choices Widget
    final choicesWidget = hasImageChoices
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(choices.length, (index) {
              final choice = choices[index];
              final isSelected = _selectedChoiceIndex == index;
              // Reveal correct answer when wrong was selected
              final isCorrectReveal = _selectedChoiceIndex != null &&
                  _isCorrectChoice == false &&
                  (choice['isCorrect'] as bool? ?? false) &&
                  !isSelected;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: AspectRatio(
                    aspectRatio: isLandscape ? 1.2 : 0.85,
                    child: _buildAnimatedImageChoiceCard(
                      index: index,
                      choice: choice,
                      isSelected: isSelected,
                      isCorrectReveal: isCorrectReveal,
                    ),
                  ),
                ),
              );
            }),
          )
        : ListView.builder(
            shrinkWrap: true,
            physics: isLandscape
                ? const ClampingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            itemCount: choices.length,
            itemBuilder: (context, index) {
              final choice = choices[index];
              final isSelected = _selectedChoiceIndex == index;
              Color cardColor = Colors.white;
              Color borderColor = Colors.grey.shade300;
              Widget leadingIcon = Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade400, width: 2),
                ),
              );

              if (isSelected) {
                if (choice['isCorrect'] == true) {
                  cardColor = const Color(0xFFE8F5E9);
                  borderColor = Colors.green.shade600;
                  leadingIcon = Icon(Icons.check_circle_rounded,
                      color: Colors.green.shade700, size: 24);
                } else {
                  cardColor = const Color(0xFFFFEBEE);
                  borderColor = Colors.red.shade600;
                  leadingIcon = Icon(Icons.cancel_rounded,
                      color: Colors.red.shade700, size: 24);
                }
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: borderColor, width: isSelected ? 3 : 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: () => _selectChoice(index, choice),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        leadingIcon,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            choice['text'] as String? ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? (choice['isCorrect'] == true
                                      ? Colors.green.shade800
                                      : Colors.red.shade800)
                                  : const Color(0xFF5D4037),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );

    // Feedback Container
    final feedbackWidget = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isCorrectChoice == true
            ? const Color(0xFFE0F2F1)
            : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isCorrectChoice == true
              ? const Color(0xFF80CBC4)
              : const Color(0xFFFFCC80),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Text(
            _isCorrectChoice == true ? '🎉' : '💡',
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _feedbackText,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: _isCorrectChoice == true
                    ? const Color(0xFF004D40)
                    : const Color(0xFFE65100),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 950),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
          // Storybook Page Card
          Expanded(
            child: Card(
              color: Colors.white,
              elevation: 4,
              shadowColor: const Color(0xFF0D8B6F).withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: Color(0xFFE0F2F1), width: 3),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: showChoicesLayout
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          questionHeader,
                          const SizedBox(height: 16),
                          Expanded(
                            child: hasImageChoices
                                ? Center(child: choicesWidget)
                                : SingleChildScrollView(child: choicesWidget),
                          ),
                          if (_selectedChoiceIndex != null) ...[
                            const SizedBox(height: 12),
                            feedbackWidget,
                          ],
                        ],
                      )
                    : (isLandscape
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 3,
                                child: illustrationContainer,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (showAudioController) ...[
                                      audioPlayerContainer,
                                      const SizedBox(height: 12),
                                    ],
                                    Expanded(child: storyTextContainer),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Expanded(
                                flex: 5,
                                child: illustrationContainer,
                              ),
                              if (showAudioController) ...[
                                const SizedBox(height: 16),
                                audioPlayerContainer,
                              ],
                              const SizedBox(height: 16),
                              Expanded(
                                flex: 2,
                                child: storyTextContainer,
                              ),
                            ],
                          )),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Navigation Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: ElevatedButton(
                  onPressed: (_currentPageIndex > 0 && !_showingChoiceVideo) ? () => _changePage(-1) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0D8B6F),
                    disabledBackgroundColor: Colors.grey.shade200,
                    disabledForegroundColor: Colors.grey.shade400,
                    elevation: 2,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: _currentPageIndex > 0
                            ? const Color(0xFF0D8B6F)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back_rounded, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          widget.languageCode == 'en' ? 'Previous' : (widget.languageCode == 'ta' ? 'முந்தைய' : 'පෙර පිටුව'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: const Color(0xFFB2DFDB), width: 1.5),
                ),
                child: Text(
                  widget.languageCode == 'en'
                      ? 'Page ${_currentPageIndex + 1} / ${pages.length}'
                      : widget.languageCode == 'ta'
                          ? 'பக்கம் ${_currentPageIndex + 1} / ${pages.length}'
                          : 'පිටුව ${_currentPageIndex + 1} / ${pages.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ElevatedButton(
                  onPressed: (canGoNext && !_showingChoiceVideo)
                      ? () {
                          if (isLastPage) {
                            widget.onCompleted();
                          } else {
                            _changePage(1);
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D8B6F),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    disabledForegroundColor: Colors.grey.shade500,
                    elevation: 4,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.languageCode == 'en'
                              ? (isLastPage ? 'Finish' : 'Next')
                              : widget.languageCode == 'ta'
                                  ? (isLastPage ? 'முடிக்கவும்' : 'அடுத்து')
                                  : (isLastPage ? 'අවසන්' : 'මීළඟ පිටුව'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isLastPage
                              ? Icons.check_circle_rounded
                              : Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  ),
);
}
}
