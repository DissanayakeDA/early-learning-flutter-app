import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/activity_videos.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';

class ActivityVideoPopup extends StatefulWidget {
  const ActivityVideoPopup({super.key, required this.activityId});

  final String activityId;

  @override
  State<ActivityVideoPopup> createState() => _ActivityVideoPopupState();
}

class _ActivityVideoPopupState extends State<ActivityVideoPopup> {
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown || L.isTamil) return;

    final videoAsset = ActivityVideos.byActivityId[widget.activityId];
    if (videoAsset == null) return;

    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openVideo(videoAsset);
    });
  }

  Future<void> _openVideo(String videoAsset) async {
    final controller = VideoPlayerController.asset(videoAsset);

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio == 0 ? 9 / 16 : controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8,
                    top: -8,
                    child: Material(
                      color: const Color(0xFFFF6B6B),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(dialogContext).pop(),
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.close_rounded, color: Colors.white, size: 28),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (_) {
      // If a popup video cannot be loaded, the activity should continue normally.
    } finally {
      await controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
