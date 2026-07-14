// import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';
// import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/constants/activity_videos.dart';
// import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
// import 'package:sinhala_pre_reading_app/core/audio/instruction_voice_service.dart';
// import 'package:sinhala_pre_reading_app/core/audio/instruction_voice_service.dart';

// /// Plays only the recorded instruction voice for the activity when it opens.
// ///
// /// The popup video visuals are intentionally hidden; the clip is used as an
// /// audio-only instruction so the activity screen remains visible.
// class ActivityVideoPopup extends StatefulWidget {
//   const ActivityVideoPopup({
//     super.key,
//     required this.activityId,
//     this.onPlayingChanged,
//     this.onVisualDemoShown,
//     this.onComplete,
//   });

//   final String activityId;
//   final ValueChanged<bool>? onPlayingChanged;

//   /// Called with `true` while the video itself is visibly on screen, and
//   /// `false` once it is hidden again. Lets the parent avoid drawing anything
//   /// on top of the demo video while it is showing.
//   final ValueChanged<bool>? onVisualDemoShown;
//   final VoidCallback? onComplete;

//   @override
//   State<ActivityVideoPopup> createState() => _ActivityVideoPopupState();
// }

// class _ActivityVideoPopupState extends State<ActivityVideoPopup> {
//   VideoPlayerController? _controller;
//   bool _played = false;
//   bool _disposed = false;
//   bool _showVideo = false;

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     if (_played) return;
//     _played = true;

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) _playInstruction();
//     });
//   }

//   void _setShowVideo(bool value) {
//     if (_disposed || !mounted) return;
//     setState(() => _showVideo = value);
//     widget.onVisualDemoShown?.call(value);
//   }

//   Future<void> _playInstruction() async {
//     final videoAsset = ActivityVideos.assetFor(widget.activityId, L.language);
//     if (videoAsset == null) {
//       widget.onComplete?.call();
//       return;
//     }

//     final controller = AppAssets.videoController(videoAsset);
//     _controller = controller;
//     widget.onPlayingChanged?.call(true);

//     try {
//       await controller.initialize();
//       await controller.setLooping(false);
//       await controller.setVolume(1.0);
//       if (_controller == controller) _setShowVideo(false);
//       await controller.play();
//       final duration = controller.value.duration;
//       if (duration > Duration.zero) {
//         await Future<void>.delayed(duration + const Duration(milliseconds: 250));
//       } else {
//         await Future<void>.delayed(const Duration(milliseconds: 1200));
//       }
//     } catch (_) {
//       // If the demo clip cannot be loaded, the activity must still open.
//     } finally {
//       _setShowVideo(false);
//       widget.onPlayingChanged?.call(false);
//       widget.onComplete?.call();
//       if (!_disposed) {
//         if (_controller == controller) _controller = null;
//         await controller.dispose();
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _disposed = true;
//     final controller = _controller;
//     _controller = null;
//     controller?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return const SizedBox.shrink();
//   }
// }

// class ActivityInstructionAudio {
//   ActivityInstructionAudio._();

//   static Future<void> play(String activityId) async {
//     final videoAsset = ActivityVideos.assetFor(activityId, L.language);
//     if (videoAsset == null) return;

//     final controller = AppAssets.videoController(videoAsset);
//     try {
//       await controller.initialize();
//       await controller.setLooping(false);
//       await controller.setVolume(1.0);
//       await controller.play();
//       final duration = controller.value.duration;
//       if (duration > Duration.zero) {
//         await Future<void>.delayed(duration + const Duration(milliseconds: 250));
//       }
//     } catch (_) {
//       // Instruction replay is optional; ignore decoding errors.
//     } finally {
//       await controller.dispose();
//     }
//   }
// }







import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/instruction_voice_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/activity_videos.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';

/// Plays the instruction voice for the selected activity.
///
/// Sinhala keeps the existing recorded MP4 voice. Tamil uses the supplied OGG
/// recordings without playing the MP4 audio. English uses Flutter TTS.
class ActivityVideoPopup extends StatefulWidget {
  const ActivityVideoPopup({
    super.key,
    required this.activityId,
    this.onPlayingChanged,
    this.onVisualDemoShown,
    this.onComplete,
  });

  final String activityId;
  final ValueChanged<bool>? onPlayingChanged;

  /// Called with `true` while a visual demo is shown. The current instruction
  /// implementation is audio-only, so this remains `false`.
  final ValueChanged<bool>? onVisualDemoShown;
  final VoidCallback? onComplete;

  @override
  State<ActivityVideoPopup> createState() => _ActivityVideoPopupState();
}

class _ActivityVideoPopupState extends State<ActivityVideoPopup> {
  VideoPlayerController? _controller;
  bool _played = false;
  bool _disposed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_played) return;
    _played = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playInstruction();
    });
  }

  void _setShowVideo(bool value) {
    if (_disposed || !mounted) return;
    widget.onVisualDemoShown?.call(value);
  }

  Future<void> _playInstruction() async {
    final language = L.language;

    if (language != AppLanguage.sinhala) {
      widget.onPlayingChanged?.call(true);
      try {
        await InstructionVoiceService.instance.play(widget.activityId, language);
      } finally {
        if (!_disposed) {
          widget.onPlayingChanged?.call(false);
          widget.onComplete?.call();
        }
      }
      return;
    }

    final videoAsset = ActivityVideos.assetFor(widget.activityId, language);
    if (videoAsset == null) {
      widget.onComplete?.call();
      return;
    }

    await InstructionVoiceService.instance.stop();
    final controller = AppAssets.videoController(videoAsset);
    _controller = controller;
    widget.onPlayingChanged?.call(true);

    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(1.0);
      if (_controller == controller) _setShowVideo(false);
      await controller.play();
      final duration = controller.value.duration;
      if (duration > Duration.zero) {
        await Future<void>.delayed(duration + const Duration(milliseconds: 250));
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      }
    } catch (_) {
      // If the instruction clip cannot be loaded, the activity still opens.
    } finally {
      _setShowVideo(false);
      if (!_disposed) {
        widget.onPlayingChanged?.call(false);
        widget.onComplete?.call();
      }
      if (!_disposed) {
        if (_controller == controller) _controller = null;
        await controller.dispose();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    InstructionVoiceService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class ActivityInstructionAudio {
  ActivityInstructionAudio._();

  static Future<void> play(String activityId) async {
    final language = L.language;

    if (language != AppLanguage.sinhala) {
      await InstructionVoiceService.instance.play(activityId, language);
      return;
    }

    final videoAsset = ActivityVideos.assetFor(activityId, language);
    if (videoAsset == null) return;

    await InstructionVoiceService.instance.stop();
    final controller = AppAssets.videoController(videoAsset);
    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(1.0);
      await controller.play();
      final duration = controller.value.duration;
      if (duration > Duration.zero) {
        await Future<void>.delayed(duration + const Duration(milliseconds: 250));
      }
    } catch (_) {
      // Instruction replay is optional; ignore decoding errors.
    } finally {
      await controller.dispose();
    }
  }
}
