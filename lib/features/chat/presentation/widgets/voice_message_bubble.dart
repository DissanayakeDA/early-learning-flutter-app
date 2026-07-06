import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/chat_message.dart';
import '../widgets/chat_themes.dart';

class VoiceMessageBubble extends StatefulWidget {
  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.theme,
  });

  final ChatMessage message;
  final bool isMe;
  final ChatTheme theme;

  @override
  State<VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<VoiceMessageBubble> {
  late final AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _playbackSpeed = 1.0;
  bool _isLoading = false;

  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _stateSub;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    
    _stateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
          if (state == PlayerState.completed) {
            _position = Duration.zero;
          }
        });
        if (state == PlayerState.completed) {
          _audioPlayer.seek(Duration.zero);
        }
      }
    });

    _durationSub = _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _duration = duration;
        });
      }
    });

    _positionSub = _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    _initAudio();
  }

  Future<void> _initAudio() async {
    final url = widget.message.mediaUrl;
    if (url == null || url.isEmpty) return;
    try {
      await _audioPlayer.setSource(UrlSource(url));
      final d = await _audioPlayer.getDuration();
      if (d != null && mounted) {
        setState(() {
          _duration = d;
        });
      }
    } catch (e) {
      debugPrint("Error pre-loading audio: $e");
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    final url = widget.message.mediaUrl;
    if (url == null || url.isEmpty) return;

    try {
      if (_playerState == PlayerState.playing) {
        await _audioPlayer.pause();
      } else {
        if (_playerState == PlayerState.completed || _position >= _duration) {
          await _audioPlayer.seek(Duration.zero);
        }
        if (_duration == Duration.zero) {
          setState(() => _isLoading = true);
          await _audioPlayer.setSource(UrlSource(url));
          setState(() => _isLoading = false);
        }
        try {
          await _audioPlayer.setPlaybackRate(_playbackSpeed);
        } catch (e) {
          debugPrint("Error setting playback rate: $e");
        }
        await _audioPlayer.resume();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error playing audio: $e")),
        );
      }
    }
  }

  Future<void> _changeSpeed() async {
    double nextSpeed = 1.0;
    if (_playbackSpeed == 1.0) {
      nextSpeed = 1.5;
    } else if (_playbackSpeed == 1.5) {
      nextSpeed = 2.0;
    } else {
      nextSpeed = 1.0;
    }

    setState(() {
      _playbackSpeed = nextSpeed;
    });

    try {
      await _audioPlayer.setPlaybackRate(nextSpeed);
    } catch (e) {
      debugPrint("Error setting playback rate: $e");
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return "${twoDigits(minutes)}:${twoDigits(seconds)}";
  }

  @override
  Widget build(BuildContext context) {
    final bubbleTextColor = widget.isMe ? widget.theme.senderTextColor : widget.theme.textColor;
    final accentColor = widget.theme.quoteAccentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Audio player control bar
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Play/Pause button
            GestureDetector(
              onTap: _isLoading ? null : _togglePlayback,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bubbleTextColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor: AlwaysStoppedAnimation<Color>(bubbleTextColor),
                        ),
                      )
                    : Icon(
                        _playerState == PlayerState.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: bubbleTextColor,
                        size: 24,
                      ),
              ),
            ),
            const SizedBox(width: 8),

            // Waveform Seek Slider
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: bubbleTextColor,
                      inactiveTrackColor: bubbleTextColor.withValues(alpha: 0.2),
                      thumbColor: bubbleTextColor,
                      overlayColor: bubbleTextColor.withValues(alpha: 0.1),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      trackHeight: 3.0,
                    ),
                    child: Slider(
                      min: 0.0,
                      max: _duration.inMilliseconds.toDouble() > 0.0
                          ? _duration.inMilliseconds.toDouble()
                          : 1.0,
                      value: _position.inMilliseconds.toDouble().clamp(
                            0.0,
                            _duration.inMilliseconds.toDouble() > 0.0
                                ? _duration.inMilliseconds.toDouble()
                                : 1.0,
                          ),
                      onChanged: (val) async {
                        final duration = Duration(milliseconds: val.toInt());
                        await _audioPlayer.seek(duration);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(_position),
                          style: TextStyle(
                            color: bubbleTextColor.withValues(alpha: 0.7),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          _duration == Duration.zero ? "00:00" : _formatDuration(_duration),
                          style: TextStyle(
                            color: bubbleTextColor.withValues(alpha: 0.7),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),

            // Speed Control Badge
            GestureDetector(
              onTap: _changeSpeed,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: bubbleTextColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${_playbackSpeed.toStringAsFixed(1).replaceAll('.0', '')}x",
                  style: TextStyle(
                    color: bubbleTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Transcription box
        if (widget.message.transcription != null && widget.message.transcription!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: bubbleTextColor.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.settings_suggest_rounded,
                      color: accentColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "AI Transcription",
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.message.transcription!,
                  style: TextStyle(
                    color: bubbleTextColor.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
