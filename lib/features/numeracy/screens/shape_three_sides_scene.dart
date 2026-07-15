import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFF4DB6AC);

const _kIntroSubtitle = LocalizedText(
  'රවුම් හැඩයේ දේවල් තුනක් හොයාගෙන තට්ටු කරන්න.',
  ta: 'வட்ட வடிவப் பொருட்கள் மூன்றைக் கண்டுபிடித்துத் தட்டுங்கள்.',
  en: 'Find three round things and tap them.',
);
const _kSuccessSubtitle = LocalizedText(
  'හරිම හොඳයි! ඔයා රවුම් හැඩ තුනම හොයාගත්තා!',
  ta: 'மிகவும் நன்று! மூன்று வட்ட வடிவங்களையும் கண்டுபிடித்தீர்கள்!',
  en: 'Very good! You found all three round shapes!',
);
const _kPartialCorrectSubtitle = LocalizedText(
  'සුපිරි! තවත් රවුම් හැඩයක් හොයමු.',
  ta: 'அருமை! இன்னொரு வட்ட வடிவத்தைக் கண்டுபிடிப்போம்.',
  en: 'Great! Find another round shape.',
);
const _kRetrySubtitle = LocalizedText(
  'තව වරක් බලමු. රවුම් හැඩය හොයමු.',
  ta: 'மீண்டும் பாருங்கள். வட்ட வடிவத்தைக் கண்டுபிடிப்போம்.',
  en: "Let's look again. Find the round shape.",
);
const _kHeaderTitle = LocalizedText(
  '⭕ රවුම් හැඩ',
  ta: '⭕ வட்ட வடிவம்',
  en: '⭕ Round Shapes',
);

class _SceneObject {
  final String asset;
  final bool isTarget;
  final double left;
  final double top;

  const _SceneObject({
    required this.asset,
    required this.isTarget,
    required this.left,
    required this.top,
  });
}

const List<_SceneObject> _objects = [
  _SceneObject(
      asset: 'assets/images/math-func/round1.png',
      isTarget: true,
      left: 0.08,
      top: 0.10),
  _SceneObject(
      asset: 'assets/images/math-func/flower.png',
      isTarget: false,
      left: 0.42,
      top: 0.04),
  _SceneObject(
      asset: 'assets/images/math-func/round1.png',
      isTarget: true,
      left: 0.80,
      top: 0.14),
  _SceneObject(
      asset: 'assets/images/math-func/triangle1.png',
      isTarget: false,
      left: 0.30,
      top: 0.36),
  _SceneObject(
      asset: 'assets/images/math-func/square1.png',
      isTarget: false,
      left: 0.62,
      top: 0.40),
  _SceneObject(
      asset: 'assets/images/math-func/round1.png',
      isTarget: true,
      left: 0.16,
      top: 0.62),
  _SceneObject(
      asset: 'assets/images/math-func/leaf.jpg',
      isTarget: false,
      left: 0.48,
      top: 0.68),
  _SceneObject(
      asset: 'assets/images/math-func/square1.png',
      isTarget: false,
      left: 0.78,
      top: 0.60),
];

class ShapeThreeSidesScene extends StatefulWidget {
  const ShapeThreeSidesScene({super.key});

  @override
  State<ShapeThreeSidesScene> createState() => _ShapeThreeSidesSceneState();
}

class _ShapeThreeSidesSceneState extends State<ShapeThreeSidesScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  late final ShapeThreeSidesAttempt _attempt;
  late final AnimationController _successCtrl;

  final Set<int> _foundIndexes = {};
  bool _completed = false;
  
  String _subtitle = _kIntroSubtitle.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = ShapeThreeSidesAttempt(
      activityId: 'NUM_45_SHAPE_THREE_SIDES_001',
      ageBand: '4-5',
      zone: 'shape_house_plus',
      concept: 'shape_properties',
      correctAnswer: 'round',
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.roundShapeQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    super.dispose();
  }

  void _onObjectTapped(int index) {
    if (_completed || _foundIndexes.contains(index)) return;

    final obj = _objects[index];
    if (obj.isTarget) {
      _attempt.recordTap(true);
      GameSounds.correct();
      setState(() {
        _foundIndexes.add(index);
        if (_foundIndexes.length >= 3) {
          _completed = true;
          _subtitle = _kSuccessSubtitle.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        } else {
          _subtitle = _kPartialCorrectSubtitle.current;
        }
      });
      if (_completed) {
        _successCtrl.forward(from: 0);
        MathDub.roundShapeEnd();
        _autoShowCompletion();
      } else {
        MathDub.roundShapeCorrect();
      }
    } else {
      _attempt.recordTap(false);
      GameSounds.wrong();
      setState(() {
        _subtitle = _kRetrySubtitle.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.roundShapeWrong();
    }
  }

  void _showCompletionPopup() {
    
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _foundIndexes.clear();
      _completed = false;
      
      _attempt.attempts = 0;
      _attempt.wrongTaps = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kIntroSubtitle.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
  }

  @override
  
  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _autoShowCompletion() async {
    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg3.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double h = constraints.maxHeight;
                  final double mascotH = (h * 0.18).clamp(80.0, 130.0);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive || _completed,
                          title: _kHeaderTitle.current, accentColor: _kThemeColor),
                      const SizedBox(height: 8),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: mascotH,
                        child: MascotGuide(
                            text: _subtitle, imageAsset: _mascotAsset),
                      ),
                      const SizedBox(height: 16),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: mathGlassCard(
                            borderColor: _kThemeColor,
                            radius: 32,
                            padding: EdgeInsets.zero,
                            onReplayVoice: () => MathDub.roundShapeQuiz(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.55),
                                borderRadius: BorderRadius.circular(32),
                              ),
                              child: LayoutBuilder(
                                builder: (context, areaConstraints) {
                                  final double areaW = areaConstraints.maxWidth;
                                  final double areaH =
                                      areaConstraints.maxHeight;
                                  final double tileSize =
                                      (areaW * 0.16).clamp(64.0, 110.0);

                                  return SizedBox(
                                    width: areaW,
                                    height: areaH,
                                    child: Stack(
                                      children: List.generate(_objects.length,
                                          (index) {
                                        final obj = _objects[index];
                                        return Positioned(
                                          left: obj.left * (areaW - tileSize),
                                          top: obj.top * (areaH - tileSize),
                                          child: _SceneObjectTile(
                                            asset: obj.asset,
                                            found:
                                                _foundIndexes.contains(index),
                                            size: tileSize,
                                            onTap: () => _onObjectTapped(index),
                                            showHint: index == 0 &&
                                                _foundIndexes.isEmpty,
                                          ),
                                        );
                                      }),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                },
              ),
            )),
            if (_completed) _buildSuccessOverlay(),
            
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _successCtrl,
        builder: (context, _) {
          final t = _successCtrl.value;
          final opacity = (t < 0.6 ? t / 0.6 : (1 - t) / 0.4).clamp(0.0, 1.0);
          return Opacity(
            opacity: opacity,
            child: const Stack(children: [
              _Star(top: 0.15, left: 0.1, emoji: '⭐'),
              _Star(top: 0.12, left: 0.8, emoji: '🌟'),
              _Star(top: 0.25, left: 0.5, emoji: '✨'),
              _Star(top: 0.35, left: 0.2, emoji: '⭐'),
              _Star(top: 0.3, left: 0.75, emoji: '🌟'),
            ]),
          );
        },
      ),
    );
  }
}

class _SceneObjectTile extends StatelessWidget {
  const _SceneObjectTile({
    required this.asset,
    required this.found,
    required this.size,
    required this.onTap,
    this.showHint = false,
  });

  final String asset;
  final bool found;
  final double size;
  final VoidCallback onTap;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: found ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: found
                ? [
                    BoxShadow(
                        color: Colors.amber.withOpacity(0.7),
                        blurRadius: 18,
                        spreadRadius: 4)
                  ]
                : const [],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Image(image: AppAssets.image(asset),
                  width: size, height: size, fit: BoxFit.contain),
              if (showHint)
                Positioned(
                  top: -36,
                  child: TapHintArrow(
                    visible: showHint,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.top, required this.left, required this.emoji});
  final double top, left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.of(context).size;
    return Positioned(
      top: s.height * top,
      left: s.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
