import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import 'share_toy_video_scene.dart';
import '../../../core/assets/app_assets.dart';

class ShareToyHappyEndingScene extends StatefulWidget {
  const ShareToyHappyEndingScene({super.key, required this.attempt});

  final SelAttempt attempt;

  @override
  State<ShareToyHappyEndingScene> createState() =>
      _ShareToyHappyEndingSceneState();
}

class _ShareToyHappyEndingSceneState extends State<ShareToyHappyEndingScene>
    with WidgetsBindingObserver {
  bool _showReward = false;

  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations(_landscape);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _showReward = true;
        });
        widget.attempt.recordCompletion();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Some Android devices fire inactive/resumed transitions during this
    // scene (e.g. surface/audio focus changes). Re-assert landscape so a
    // stray resume event elsewhere in the app can't flip us back to
    // portrait while this screen is still the one on screen.
    if (state == AppLifecycleState.resumed &&
        mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      SystemChrome.setPreferredOrientations(_landscape);
    }
  }

  @override
  void dispose() {
    // No portrait reset here: this scene is only ever reached via
    // pushReplacement from another landscape-locked SEL scene, and only
    // ever exits via pushReplacement into ShareToyVideoScene (also
    // landscape) — resetting to portrait on dispose would just cause a
    // visible portrait flash between the two landscape screens.
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ShareToyVideoScene()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Full Screen Background
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1.0, end: 1.15),
              duration: const Duration(seconds: 4),
              curve: Curves.easeOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: AppAssets.svg(
                'assets/images/math-func/scene3.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Dark Scrim at top
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.4],
                ),
              ),
            ),
          ),

          // 3. Small finish button
          if (_showReward)
            Positioned(
              bottom: 24,
              right: 24,
              child: SharedNextButton(
                onPressed: _finish,
              ),
            ),
        ],
      ),
    );
  }
}
