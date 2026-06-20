// import 'package:flutter/material.dart';
// import '../../core/audio/audio_service.dart';
// import '../../core/constants/asset_paths.dart';
// import '../../core/theme/app_colors.dart';
// import '../../domain/entities/models.dart';

// /// Shared frame for every activity, styled like the supplied reference mockups
// /// (Sinhala title banner + panda at top, playful body, flower borders feel).
// /// Children get: a back button, a tap-to-repeat spoken prompt, and a gentle
// /// hint button. No timers, no scores shown as numbers (spec section 11).
// class ActivityScaffold extends StatefulWidget {
//   final Activity activity;
//   final Widget body;
//   final String backgroundAsset;
//   final VoidCallback? onHint;

//   const ActivityScaffold({
//     super.key,
//     required this.activity,
//     required this.body,
//     this.backgroundAsset = Assets.meadow1,
//     this.onHint,
//   });

//   @override
//   State<ActivityScaffold> createState() => _ActivityScaffoldState();
// }

// class _ActivityScaffoldState extends State<ActivityScaffold> {
//   @override
//   void initState() {
//     super.initState();
//     // Speak the instruction as soon as the activity opens.
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       AudioService.instance.say(widget.activity.promptSi);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Illustrated background fills the screen — never empty/plain.
//           Positioned.fill(
//             child: Image.asset(widget.backgroundAsset, fit: BoxFit.cover),
//           ),
//           Positioned.fill(
//             child: Container(color: Colors.white.withOpacity(0.10)),
//           ),
//           SafeArea(
//             child: Column(
//               children: [
//                 _TitleBanner(title: widget.activity.titleSi.l10n),
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
//                     child: widget.body,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Back button (top-left, big target)
//           Positioned(
//             top: MediaQuery.of(context).padding.top + 6,
//             left: 10,
//             child: _CircleBtn(
//               icon: Icons.arrow_back_rounded,
//               color: AppColors.berry,
//               onTap: () => Navigator.of(context).maybePop(),
//             ),
//           ),
//           // Repeat-prompt + hint (top-right)
//           Positioned(
//             top: MediaQuery.of(context).padding.top + 6,
//             right: 10,
//             child: Row(
//               children: [
//                 if (widget.onHint != null)
//                   _CircleBtn(
//                     icon: Icons.lightbulb_rounded,
//                     color: AppColors.sun,
//                     onTap: widget.onHint!,
//                   ),
//                 const SizedBox(width: 8),
//                 _CircleBtn(
//                   icon: Icons.volume_up_rounded,
//                   color: AppColors.mint,
//                   onTap: () => AudioService.instance.say(widget.activity.promptSi),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _TitleBanner extends StatelessWidget {
//   final String title;
//   const _TitleBanner({required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(70, 8, 70, 0),
//       child: Container(
//         height: 56,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [AppColors.grape, AppColors.berry],
//           ),
//           borderRadius: BorderRadius.circular(30),
//           border: Border.all(color: Colors.white, width: 3),
//           boxShadow: const [
//             BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
//           ],
//         ),
//         child: Text(
//           title,
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 22,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _CircleBtn extends StatelessWidget {
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   const _CircleBtn({required this.icon, required this.color, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: color,
//       shape: const CircleBorder(),
//       elevation: 4,
//       child: InkWell(
//         customBorder: const CircleBorder(),
//         onTap: onTap,
//         child: SizedBox(
//           width: 52,
//           height: 52,
//           child: Icon(icon, color: Colors.white, size: 28),
//         ),
//       ),
//     );
//   }
// }

// new one

import 'package:flutter/material.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/activity_videos.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/localization/app_localizer.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import 'activity_video_popup.dart';

/// Shared frame for every activity, styled like the supplied reference mockups
/// (Sinhala title banner + panda at top, playful body, flower borders feel).
/// Children get: a back button, a tap-to-repeat spoken prompt, and a gentle
/// hint button. No timers, no scores shown as numbers (spec section 11).
class ActivityScaffold extends StatefulWidget {
  final Activity activity;
  final Widget body;
  final String backgroundAsset;
  final VoidCallback? onHint;

  const ActivityScaffold({
    super.key,
    required this.activity,
    required this.body,
    this.backgroundAsset = Assets.meadow1,
    this.onHint,
  });

  @override
  State<ActivityScaffold> createState() => _ActivityScaffoldState();
}

class _ActivityScaffoldState extends State<ActivityScaffold> {
  late final String? _videoAsset = ActivityVideos.forActivity(
    widget.activity.id,
    tamil: AppLocalizer.currentLanguage == AppLanguage.tamil,
  );

  @override
  void initState() {
    super.initState();
    // Show the "how to play" demo only when the selected language
    // has a mapped video for this activity. Otherwise speak the prompt.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final video = _videoAsset;
      if (video != null) {
        _showHowTo(video);
      } else {
        AudioService.instance.say(widget.activity.promptSi);
      }
    });
  }

  void _showHowTo(String videoAsset) {
    ActivityVideoPopup.show(context, videoAsset: videoAsset).then((_) {
      if (mounted) AudioService.instance.say(widget.activity.promptSi);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Illustrated background fills the screen — never empty/plain.
          Positioned.fill(
            child: Image.asset(widget.backgroundAsset, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.10)),
          ),
          SafeArea(
            child: Column(
              children: [
                _TitleBanner(title: widget.activity.titleSi.l10n),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: widget.body,
                  ),
                ),
              ],
            ),
          ),
          // Back button (top-left, big target)
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            left: 10,
            child: _CircleBtn(
              icon: Icons.arrow_back_rounded,
              color: AppColors.berry,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          // Repeat-prompt + hint + how-to video (top-right)
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            right: 10,
            child: Row(
              children: [
                if (_videoAsset != null)
                  _CircleBtn(
                    icon: Icons.smart_display_rounded,
                    color: AppColors.tangerine,
                    onTap: () => _showHowTo(_videoAsset!),
                  ),
                if (_videoAsset != null) const SizedBox(width: 8),
                if (widget.onHint != null)
                  _CircleBtn(
                    icon: Icons.lightbulb_rounded,
                    color: AppColors.sun,
                    onTap: widget.onHint!,
                  ),
                const SizedBox(width: 8),
                _CircleBtn(
                  icon: Icons.volume_up_rounded,
                  color: AppColors.mint,
                  onTap: () => AudioService.instance.say(widget.activity.promptSi),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBanner extends StatelessWidget {
  final String title;
  const _TitleBanner({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(70, 8, 70, 0),
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.grape, AppColors.berry],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}


