import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../../core/assets/app_assets.dart';

String _toAssetSource(String path) {
  if (path.startsWith('assets/')) return path.substring(7);
  return path;
}

class AnimalExplorationActivity extends StatefulWidget {
  const AnimalExplorationActivity({
    required this.data,
    required this.color,
    required this.onCompleted,
    this.promptText,
    super.key,
  });

  final Map<String, dynamic> data;
  final Color color;
  final VoidCallback onCompleted;
  final String? promptText;

  @override
  State<AnimalExplorationActivity> createState() =>
      AnimalExplorationActivityState();
}

class AnimalExplorationActivityState extends State<AnimalExplorationActivity>
    with TickerProviderStateMixin {
  VideoPlayerController? _videoController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  late AnimationController _pulseController;
  late AnimationController _demoController;
  late Animation<double> _demoProgress;
  bool _videoReady = false;
  bool _introAudioDone = false;
  bool _showDemo = false;
  bool _playingAudio = false;
  bool _isTamil = false;
  bool _isEnglish = false;
  final Set<String> _tappedHotspots = {};
  StreamSubscription? _completeSubscription;

  List<Map<String, dynamic>> get _hotspots =>
      List<Map<String, dynamic>>.from(widget.data['hotspots'] ?? []);

  @override
  void initState() {
    super.initState();
    final lang = AppLanguageScope.code;
    _isTamil = lang == 'ta';
    _isEnglish = lang == 'en';
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _demoProgress = CurvedAnimation(
      parent: _demoController,
      curve: Curves.easeInOut,
    );
    _demoController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() { _showDemo = false; });
        });
      }
    });
    _audioPlayer.setVolume(1.0);
    _initTts();
    _initVideo();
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
  }

  Future<void> _initVideo() async {
    final videoPath = widget.data['videoPath'] as String?;
    if (videoPath == null) return;

    _videoController = AppAssets.videoController(videoPath);
    await _videoController!.initialize();
    await _videoController!.setLooping(true);
    await _videoController!.setVolume(0.15);
    if (!mounted) return;
    setState(() => _videoReady = true);
    await _videoController!.play();
    await _playIntroAudio();
  }

  String? _resolveIntroPath() {
    if (_isEnglish) return widget.data['introAudioPathEn'] as String? ?? widget.data['introAudioPath'] as String?;
    if (_isTamil) return widget.data['introAudioPathTa'] as String? ?? widget.data['introAudioPath'] as String?;
    return widget.data['introAudioPath'] as String?;
  }

  String? _resolveHotspotAudio(Map<String, dynamic> hotspot) {
    if (_isEnglish) return hotspot['audioPathEn'] as String? ?? hotspot['audioPath'] as String?;
    if (_isTamil) return hotspot['audioPathTa'] as String? ?? hotspot['audioPath'] as String?;
    return hotspot['audioPath'] as String?;
  }

  String? _resolveCompletionPath() {
    if (_isEnglish) return widget.data['completionAudioPathEn'] as String? ?? widget.data['completionAudioPath'] as String?;
    if (_isTamil) return widget.data['completionAudioPathTa'] as String? ?? widget.data['completionAudioPath'] as String?;
    return widget.data['completionAudioPath'] as String?;
  }

  Future<void> _speakTts(String text) async {
    final completer = Completer<void>();
    _tts.setCompletionHandler(() {
      if (!completer.isCompleted) completer.complete();
    });
    await _tts.speak(text);
    await completer.future;
  }

  Future<void> _playIntroAudio() async {
    final introPath = _resolveIntroPath();
    if (introPath != null) {
      try { await _playAudioFile(introPath); } catch (_) {}
    } else if (widget.promptText != null && widget.promptText!.isNotEmpty) {
      try { await _speakTts(widget.promptText!); } catch (_) {}
    }
    if (mounted) {
      setState(() {
        _introAudioDone = true;
        _showDemo = true;
      });
      _demoController.forward();
    }
  }

  /// Called by the parent's repeat/speaker button.
  Future<void> replayIntroAudio() async {
    if (_playingAudio) return;
    setState(() => _playingAudio = true);

    final introPath = _resolveIntroPath();
    if (introPath != null) {
      try { await _playAudioFile(introPath); } catch (_) {}
    } else if (widget.promptText != null && widget.promptText!.isNotEmpty) {
      try { await _speakTts(widget.promptText!); } catch (_) {}
    }

    if (mounted) setState(() => _playingAudio = false);
  }

  Future<void> _playAudioFile(String path, {int trimEndMs = 0}) async {
    final completer = Completer<void>();
    _completeSubscription?.cancel();

    if (trimEndMs > 0) {
      late StreamSubscription<Duration> posSub;
      Duration? totalDuration;

      _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) completer.complete();
      });

      _audioPlayer.onDurationChanged.first.then((d) {
        totalDuration = d;
      });

      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play(AppAssets.audioSource(_toAssetSource(path)));

      posSub = _audioPlayer.onPositionChanged.listen((pos) {
        if (totalDuration != null) {
          final cutoff = totalDuration! - Duration(milliseconds: trimEndMs);
          if (pos >= cutoff) {
            _audioPlayer.stop();
            posSub.cancel();
            if (!completer.isCompleted) completer.complete();
          }
        }
      });

      await completer.future;
      posSub.cancel();
    } else {
      _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) completer.complete();
      });
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play(AppAssets.audioSource(_toAssetSource(path)));
      await completer.future;
    }

    _completeSubscription?.cancel();
    _completeSubscription = null;
  }

  void _playSfx(String assetPath) {
    try {
      _sfxPlayer.stop();
      _sfxPlayer.play(AppAssets.audioSource(assetPath));
    } catch (_) {}
  }

  Future<void> _onHotspotTap(Map<String, dynamic> hotspot) async {
    if (_playingAudio) return;
    final id = hotspot['id'] as String;
    if (_tappedHotspots.contains(id)) return;

    _playSfx('audio/correct.mp3');

    setState(() {
      _playingAudio = true;
      _tappedHotspots.add(id);
    });

    final trimEndMs = (hotspot['trimEndMs'] as num?)?.toInt() ?? 0;

    try {
      final singlePath = _resolveHotspotAudio(hotspot);
      final audioPaths = hotspot['audioPaths'] as List?;

      if (singlePath != null) {
        await _playAudioFile(singlePath, trimEndMs: trimEndMs);
      } else if (audioPaths != null && audioPaths.isNotEmpty) {
        for (final path in audioPaths) {
          if (!mounted) return;
          await _playAudioFile(path as String);
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _playingAudio = false);

    if (_tappedHotspots.length == _hotspots.length) {
      _playSfx('audio/correct.mp3');
      final completionAudio = _resolveCompletionPath();
      if (completionAudio != null) {
        setState(() => _playingAudio = true);
        try {
          await _playAudioFile(completionAudio);
        } catch (_) {}
        if (!mounted) return;
        setState(() => _playingAudio = false);
      }
      if (mounted) widget.onCompleted();
    }
  }

  @override
  void dispose() {
    _completeSubscription?.cancel();
    _videoController?.dispose();
    _audioPlayer.dispose();
    _sfxPlayer.dispose();
    _tts.stop();
    _pulseController.dispose();
    _demoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_videoReady) {
      return Center(
        child: CircularProgressIndicator(color: widget.color),
      );
    }

    final videoAspect = _videoController!.value.aspectRatio;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AspectRatio(
                aspectRatio: videoAspect,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return Stack(
                        children: [
                          SizedBox.expand(
                            child: VideoPlayer(_videoController!),
                          ),
                          if (_introAudioDone)
                            ..._hotspots.map((hotspot) {
                              final id = hotspot['id'] as String;
                              final x = (hotspot['x'] as num).toDouble();
                              final y = (hotspot['y'] as num).toDouble();
                              final tapped = _tappedHotspots.contains(id);

                              return Positioned(
                                left: x * w - 22,
                                top: y * h - 22,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _onHotspotTap(hotspot),
                                  child: AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, _) {
                                      final t = _pulseController.value;
                                      final scale =
                                          tapped ? 1.0 : 1.0 + 0.3 * t;
                                      final glow =
                                          tapped ? 0.4 : 0.6 + 0.4 * t;
                                      return Transform.scale(
                                        scale: scale,
                                        child: _HotspotDot(
                                          color: tapped
                                              ? Colors.green
                                              : widget.color,
                                          glow: glow,
                                          tapped: tapped,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }),
                          if (_showDemo && _hotspots.isNotEmpty)
                            AnimatedBuilder(
                              animation: _demoProgress,
                              builder: (context, _) {
                                final t = _demoProgress.value;
                                final firstHot = _hotspots.first;
                                final targetX =
                                    (firstHot['x'] as num).toDouble() * w;
                                final targetY =
                                    (firstHot['y'] as num).toDouble() * h;
                                final startX = w * 0.5;
                                final startY = h * 0.85;

                                final moveT = (t * 1.6).clamp(0.0, 1.0);
                                final tapT =
                                    ((t - 0.625) * 4.0).clamp(0.0, 1.0);

                                final cx = startX + (targetX - startX) * moveT;
                                final cy = startY + (targetY - startY) * moveT;

                                final tapScale = tapT < 0.5
                                    ? 1.0 - 0.2 * (tapT * 2)
                                    : 0.8 + 0.2 * ((tapT - 0.5) * 2);

                                return Positioned(
                                  left: cx - 20,
                                  top: cy - 6,
                                  child: IgnorePointer(
                                    child: Transform.scale(
                                      scale: tapScale,
                                      child: Icon(
                                        Icons.touch_app_rounded,
                                        size: 40,
                                        color: Colors.white.withValues(
                                            alpha: 0.9),
                                        shadows: const [
                                          Shadow(
                                            blurRadius: 12,
                                            color: Colors.black54,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (!_introAudioDone)
                            Positioned(
                              bottom: 12,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.volume_up_rounded,
                                          color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        const LocalizedText(
                                          'සවන් දෙන්න...',
                                          ta: 'கவனியுங்கள்...',
                                          en: 'Listen...',
                                        ).of(context),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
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
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: _hotspots.map((h) {
              final tapped = _tappedHotspots.contains(h['id']);
              final labelObj = h['label'];
              final label = labelObj is LocalizedText
                  ? labelObj.of(context)
                  : labelObj.toString();
              return Chip(
                avatar: Icon(
                  tapped ? Icons.check_circle : Icons.circle_outlined,
                  color: tapped ? Colors.green : Colors.grey,
                  size: 18,
                ),
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: tapped
                        ? Colors.green.shade800
                        : Colors.grey.shade700,
                  ),
                ),
                backgroundColor:
                    tapped ? Colors.green.shade50 : Colors.grey.shade100,
                side: BorderSide(
                  color:
                      tapped ? Colors.green.shade300 : Colors.grey.shade300,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _HotspotDot extends StatelessWidget {
  const _HotspotDot({
    required this.color,
    required this.glow,
    required this.tapped,
  });

  final Color color;
  final double glow;
  final bool tapped;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: glow * 0.25),
          border: Border.all(
            color: color.withValues(alpha: glow),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: glow * 0.5),
              blurRadius: 14,
              spreadRadius: 3,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tapped ? Colors.green : Colors.white,
            ),
            child: tapped
                ? const Icon(Icons.check, size: 10, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}