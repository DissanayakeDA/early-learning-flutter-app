import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/tappable_shape_object.dart';
import 'shape_house_level_list_screen.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_dub.dart';
import '../widgets/math_theme.dart';
import '../../../core/widgets/tap_hint_arrow.dart';

const Color _kThemeColor = Color(0xFFEF7B45);

const _kInstructionText = LocalizedText(
  'පින්තූරයේ රවුම් 3ක් හොයා තෝරන්න.',
  ta: 'படத்தில் 3 வட்டங்களைக் கண்டுபிடித்துத் தேர்ந்தெடுங்கள்.',
  en: 'Find and select 3 circles in the picture.',
);
const _kCorrectText = LocalizedText(
  'හොඳයි! දිගටම හොයමු.',
  ta: 'நன்று! தொடர்ந்து கண்டுபிடிப்போம்.',
  en: 'Good! Keep searching.',
);
const _kCompletedText = LocalizedText(
  'හරිම හොඳයි! ඔයා රවුම් තුනම හොයාගත්තා.',
  ta: 'மிகவும் நன்று! மூன்று வட்டங்களையும் கண்டுபிடித்தீர்கள்.',
  en: 'Very good! You found all three circles.',
);
const _kWrongText = LocalizedText(
  'තව වරක් බලමු. රවුම් හැඩය හොයමු.',
  ta: 'மீண்டும் பாருங்கள். வட்ட வடிவத்தைக் கண்டுபிடிப்போம்.',
  en: "Let's look again. Find the round shape.",
);
const _kHeaderTitle = LocalizedText(
  '🔍 රවුම් හොයමු',
  ta: '🔍 வட்டங்களைக் கண்டுபிடிப்போம்',
  en: '🔍 Find Circles',
);

class _HuntObject {
  const _HuntObject(
      {required this.id,
      required this.emoji,
      required this.isCircle,
      required this.top,
      required this.left});
  final String id;
  final String emoji;
  final bool isCircle;
  final double top;
  final double left;
}

const List<_HuntObject> _objects = [
  _HuntObject(id: 'ball', emoji: '⚽', isCircle: true, top: 0.10, left: 0.12),
  _HuntObject(id: 'clock', emoji: '🕐', isCircle: true, top: 0.10, left: 0.62),
  _HuntObject(id: 'plate', emoji: '🍽️', isCircle: true, top: 0.42, left: 0.36),
  _HuntObject(
      id: 'window', emoji: '🪟', isCircle: false, top: 0.42, left: 0.08),
  _HuntObject(id: 'door', emoji: '🚪', isCircle: false, top: 0.62, left: 0.66),
  _HuntObject(id: 'flag', emoji: '🚩', isCircle: false, top: 0.66, left: 0.40),
  _HuntObject(id: 'book', emoji: '📕', isCircle: false, top: 0.20, left: 0.40),
];

const int _kTargetCount = 3;

class ShapeHuntScene extends StatefulWidget {
  const ShapeHuntScene({super.key});

  @override
  State<ShapeHuntScene> createState() => _ShapeHuntSceneState();
}

class _ShapeHuntSceneState extends State<ShapeHuntScene> {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final Set<String> _selected = {};
  late final ShapeHuntAttempt _attempt;

  bool _completed = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = ShapeHuntAttempt(
      activityId: 'NUM_45_SHAPE_HUNT_001',
      ageBand: '4-5',
      zone: 'shape_house_plus',
      concept: 'shape_identification',
      targetShape: 'circle',
      targetCount: _kTargetCount,
    );
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    super.dispose();
  }

  void _onObjectTapped(_HuntObject obj) {
    if (_completed || _selected.contains(obj.id)) return;

    if (obj.isCircle) {
      _attempt.recordTap(true);
      GameSounds.correct();
      setState(() {
        _selected.add(obj.id);
        _subtitle = _kCorrectText.current;
      });
      if (_selected.length == _kTargetCount) {
        setState(() {
          _completed = true;
          _subtitle = _kCompletedText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _showRewardPopup();
      }
    } else {
      _attempt.recordTap(false);
      GameSounds.wrong();
      setState(() {
        _subtitle = _kWrongText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
    }
  }

  void _showRewardPopup() {
    _autoShowCompletion();
  }

  void _showCompletionPopup() {
    
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ShapeHouseLevelListScreen()),
        );
      },
    );
  }

  void _onReplay() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _selected.clear();
      _completed = false;
      
      _attempt.attempts = 0;
      _attempt.correctTaps = 0;
      _attempt.wrongTaps = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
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
        asset: 'assets/images/math-func/bg1.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double mascotH =
                      (constraints.maxHeight * 0.16).clamp(72.0, 110.0);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive || _completed,
                        title: _kHeaderTitle.current,
                        accentColor: _kThemeColor,
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: mascotH,
                        child: MascotGuide(
                            text: _subtitle, imageAsset: _mascotAsset),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: mathGlassCard(
                            borderColor: _kThemeColor,
                            padding: const EdgeInsets.symmetric(
                                vertical: 20, horizontal: 12),
                            onReplayVoice: () => MathDub.roundShapeQuiz(),
                            child: LayoutBuilder(
                              builder: (context, sceneConstraints) {
                                final double w = sceneConstraints.maxWidth;
                                final double h = sceneConstraints.maxHeight;
                                return Stack(
                                  children: [
                                    ..._objects.map((obj) {
                                      final child = TappableShapeObject(
                                        emoji: obj.emoji,
                                        isCircle: obj.isCircle,
                                        isSelected: _selected.contains(obj.id),
                                        onTap: () => _onObjectTapped(obj),
                                      );
                                      return Positioned(
                                        top: h * obj.top,
                                        left: w * obj.left,
                                        child: obj.id == 'ball'
                                            ? Stack(
                                                clipBehavior: Clip.none,
                                                children: [
                                                  child,
                                                  Positioned(
                                                    top: -36,
                                                    child: TapHintArrow(
                                                        color: Colors.white,
                                                        visible:
                                                            _selected.isEmpty),
                                                  ),
                                                ],
                                              )
                                            : child,
                                      );
                                    }),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )),
            
          ],
        ),
      ),
    );
  }
}
