import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/activity_videos.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import '../../../../core/assets/app_assets.dart';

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
    if (_shown) return;

    final videoAsset = ActivityVideos.assetFor(widget.activityId, L.language);
    if (videoAsset == null) return;

    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openVideo(videoAsset);
      }
    });
  }

  Future<void> _openVideo(String videoAsset) async {
    final controller = AppAssets.videoController(videoAsset);

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume((L.isTamil || L.isEnglish) ? 0.0 : 1.0);
      await controller.play();

      if (!mounted) return;

      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.black,
            insetPadding: const EdgeInsets.all(8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AspectRatio(
                  aspectRatio: controller.value.aspectRatio == 0 ? 16 / 9 : controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Material(
                    color: const Color(0xAA000000),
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
          );
        },
      );
    } catch (_) {
      // If a popup video cannot be loaded, the activity should continue normally.
    } finally {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
