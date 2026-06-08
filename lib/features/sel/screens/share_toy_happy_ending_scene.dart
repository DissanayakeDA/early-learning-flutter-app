import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import 'share_toy_video_scene.dart';

class ShareToyHappyEndingScene extends StatefulWidget {
  const ShareToyHappyEndingScene({super.key, required this.attempt});

  final SelAttempt attempt;

  @override
  State<ShareToyHappyEndingScene> createState() => _ShareToyHappyEndingSceneState();
}

class _ShareToyHappyEndingSceneState extends State<ShareToyHappyEndingScene> {
  bool _showReward = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showReward = true;
        });
        widget.attempt.recordCompletion();
      }
    });
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const ShareToyVideoScene(),
      ),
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
              child: SvgPicture.asset(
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

          // 3. UI Layer
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 16),
                    const MascotGuide(
                      text: 'මෙන්න මෙහෙමයි යාළුවෝ දෙන්නා සමගියෙන් සෙල්ලම් කළේ',
                      imageAsset: null, // No bunny
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ],
            ),
          ),
          
          // 4. Small finish button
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
