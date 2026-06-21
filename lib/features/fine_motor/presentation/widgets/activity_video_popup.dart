import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_strings_si.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';

/// A friendly modal that plays a short "how to play" demo clip before a
/// child starts an activity.
///
/// Designed to fail safe: if the bundled clip can't be loaded for any
/// reason, the popup quietly closes itself instead of blocking the child
/// from reaching the activity.
class ActivityVideoPopup extends StatefulWidget {
  final String videoAsset;
  final String titleSi;

  const ActivityVideoPopup({
    super.key,
    required this.videoAsset,
    required this.titleSi,
  });

  /// Shows the popup. Resolves once the child dismisses it (or it
  /// auto-closes because the clip failed to load).
  static Future<void> show(
    BuildContext context, {
    required String videoAsset,
    String titleSi = Str.howToPlay,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (_) => ActivityVideoPopup(videoAsset: videoAsset, titleSi: titleSi),
    );
  }

  @override
  State<ActivityVideoPopup> createState() => _ActivityVideoPopupState();
}

class _ActivityVideoPopupState extends State<ActivityVideoPopup> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final controller = VideoPlayerController.asset(widget.videoAsset);
    _controller = controller;
    controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      controller
        ..setLooping(true)
        ..play();
    }).catchError((_) {
      if (!mounted) return;
      setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      // Never block the child on a missing/broken clip — close right away.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }

    final controller = _controller;
    final aspect = (_ready && controller != null && controller.value.aspectRatio > 0)
        ? controller.value.aspectRatio
        : 16 / 9;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.grape, AppColors.berry]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                widget.titleSi.l10n,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: aspect,
                child: _ready && controller != null
                    ? VideoPlayer(controller)
                    : Container(
                        color: Colors.black12,
                        child: const Center(
                          child: CircularProgressIndicator(color: AppColors.berry),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: AppColors.achieved,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => Navigator.of(context).maybePop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                      const SizedBox(width: 6),
                      Text(
                        Str.letsStart.l10n,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


