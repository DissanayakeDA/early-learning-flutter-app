import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/audio_playback_service.dart';
import '../screens/fairy_guide.dart';
import 'avurudu_teacher_guide_overlay.dart';

class FairyInstruction extends ConsumerStatefulWidget {
  final String audioPath;
  final bool autoPlay;
  final bool hideButtonWhenNotPlaying;

  const FairyInstruction({
    super.key,
    required this.audioPath,
    this.autoPlay = true,
    this.hideButtonWhenNotPlaying = false,
  });

  @override
  ConsumerState<FairyInstruction> createState() => FairyInstructionState();
}

class FairyInstructionState extends ConsumerState<FairyInstruction> {
  bool _isPlaying = false;
  StreamSubscription? _audioSubscription;

  @override
  void initState() {
    super.initState();
    if (AvuruduTeacherGuideConfig.showLegacySpeechBubble && widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        playInstruction();
      });
    }
  }

  void playInstruction() {
    playCustomAudio(widget.audioPath);
  }

  void playCustomAudio(String path) {
    if (!AvuruduTeacherGuideConfig.showLegacySpeechBubble) return;
    if (_isPlaying) return;
    setState(() => _isPlaying = true);
    
    final audioService = ref.read(audioPlaybackProvider);
    audioService.playAssetAudio(path);
    
    _audioSubscription?.cancel();
    _audioSubscription = audioService.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });

    // Fallback timeout in case audio fails to load or play
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isPlaying) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AvuruduTeacherGuideConfig.showLegacySpeechBubble) {
      return const SizedBox.shrink();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isPlaying
          ? GestureDetector(
              key: const ValueKey('fairy'),
              onTap: () {}, // Do nothing if already playing
              child: const FairyGuide(),
            )
          : (widget.hideButtonWhenNotPlaying
              ? const SizedBox.shrink(key: ValueKey('empty'))
              : GestureDetector(
                  key: const ValueKey('button'),
                  onTap: playInstruction,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pinkAccent.withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                      border: Border.all(color: Colors.pinkAccent.shade100, width: 3),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.pinkAccent,
                      size: 36,
                    ),
                  ),
                )),
    );
  }
}
