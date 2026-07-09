import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vibration/vibration.dart';
import '../widgets/chat_themes.dart';

class VoiceRecorderButton extends StatefulWidget {
  const VoiceRecorderButton({
    super.key,
    required this.onRecordingStart,
    required this.onRecordingComplete,
    required this.onRecordingCancel,
    this.onDurationChanged,
    this.onPauseStateChanged,
    required this.theme,
  });

  final VoidCallback onRecordingStart;
  final Function(String path, Duration duration) onRecordingComplete;
  final VoidCallback onRecordingCancel;
  final ValueChanged<Duration>? onDurationChanged;
  final ValueChanged<bool>? onPauseStateChanged;
  final ChatTheme theme;

  @override
  State<VoiceRecorderButton> createState() => VoiceRecorderButtonState();
}

class VoiceRecorderButtonState extends State<VoiceRecorderButton> {
  final _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isPaused = false;
  Timer? _timer;
  Duration _recordDuration = Duration.zero;
  double _dragOffset = 0.0;
  final double _cancelThreshold = -80.0; // swipe 80px left to cancel
  String? _currentFilePath;

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        // Haptic feedback
        if ((await Vibration.hasVibrator()) == true) {
          Vibration.vibrate(duration: 50);
        }

        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/voice_note_${DateTime.now().millisecondsSinceEpoch}.m4a';
        _currentFilePath = path;

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );

        setState(() {
          _isRecording = true;
          _isPaused = false;
          _recordDuration = Duration.zero;
          _dragOffset = 0.0;
        });

        widget.onRecordingStart();
        widget.onDurationChanged?.call(Duration.zero);
        widget.onPauseStateChanged?.call(false);

        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted && _isRecording && !_isPaused) {
            setState(() {
              _recordDuration += const Duration(seconds: 1);
            });
            widget.onDurationChanged?.call(_recordDuration);
          }
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Microphone permission is required to record voice messages.")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error starting record: $e");
    }
  }

  Future<void> togglePauseResume() async {
    if (!_isRecording) return;

    try {
      if (_isPaused) {
        await _audioRecorder.resume();
        setState(() {
          _isPaused = false;
        });
      } else {
        await _audioRecorder.pause();
        setState(() {
          _isPaused = true;
        });
      }
      widget.onPauseStateChanged?.call(_isPaused);
    } catch (e) {
      debugPrint("Error pausing/resuming recording: $e");
    }
  }

  Future<void> stopAndSend() async {
    if (!_isRecording) return;

    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _isPaused = false;
    });
    widget.onPauseStateChanged?.call(false);

    final path = await _audioRecorder.stop();

    if (path != null && _currentFilePath != null) {
      final file = File(_currentFilePath!);
      if (await file.exists()) {
        final bytes = await file.length();
        debugPrint("[VoiceRecorder] Recording completed: $path, size: $bytes bytes, duration: $_recordDuration");
        widget.onRecordingComplete(_currentFilePath!, _recordDuration);
      }
    }
  }

  Future<void> cancelRecording() async {
    if (!_isRecording) return;

    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _dragOffset = 0.0;
    });
    widget.onPauseStateChanged?.call(false);

    await _audioRecorder.stop();

    if (_currentFilePath != null) {
      final file = File(_currentFilePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    widget.onRecordingCancel();
  }

  void _onLongPressStart(LongPressStartDetails details) {
    _startRecording();
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (_dragOffset <= _cancelThreshold) {
      cancelRecording();
    } else {
      stopAndSend();
    }
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isRecording) return;
    setState(() {
      // Track horizontal drag offset from origin
      _dragOffset = details.localOffsetFromOrigin.dx;
    });

    if (_dragOffset <= _cancelThreshold) {
      cancelRecording();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.theme.id == 'plain_white' ? Colors.black : widget.theme.quoteAccentColor;

    return GestureDetector(
      onTap: () {
        if (_isRecording) {
          stopAndSend();
        } else {
          _startRecording();
        }
      },
      onLongPressStart: _onLongPressStart,
      onLongPressEnd: _onLongPressEnd,
      onLongPressMoveUpdate: _onLongPressMoveUpdate,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.all(_isRecording ? 12 : 8),
        decoration: BoxDecoration(
          color: _isRecording ? Colors.green : activeColor,
          shape: BoxShape.circle,
          boxShadow: [
            if (_isRecording)
              BoxShadow(
                color: Colors.green.withValues(alpha: 0.3),
                blurRadius: 12,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: activeColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Icon(
          _isRecording ? Icons.send_rounded : Icons.mic_none_rounded,
          color: Colors.white,
          size: _isRecording ? 22 : 20,
        ),
      ),
    );
  }
}
