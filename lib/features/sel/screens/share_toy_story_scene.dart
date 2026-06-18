import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_dub.dart';
import 'kavi_choice_question_scene.dart';

class ShareToyStoryScene extends StatefulWidget {
  const ShareToyStoryScene({super.key});

  @override
  State<ShareToyStoryScene> createState() => _ShareToyStorySceneState();
}

class _ShareToyStorySceneState extends State<ShareToyStoryScene>
    with TickerProviderStateMixin {
  late final SelAttempt _attempt;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText =
      'කවි රතු කාර් එකෙන් සෙල්ලම් කරනවා. අමාලිටත් ඒකෙන් සෙල්ලම් කරන්න ඕනේ.';
  late final AnimationController _sparkleCtrl;
  int _phase = 0; // 0: scene1, 1: zoom scene1, 2: question1, 3: reveal UI

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _attempt = SelAttempt(
      activityId: 'SEL_SHARE_TOY_001',
      ageBand: '3-5',
      concepts: ['emotion_recognition', 'sharing', 'turn_taking'],
    );
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _runSequence();
  }

  Future<void> _runSequence() async {
    // Phase 0 -> 1: Wait for the scene narration to finish, then start zooming
    await SelDub.playFileAndWait('feelings.mp3');
    if (!mounted) return;
    setState(() => _phase = 1);

    // Phase 1 -> 2: Wait for zoom to finish, then crossfade to question1
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    setState(() {
      _phase = 2;
      _guideText = 'අමාලිට කොහොම දැනෙනවාද?'; // Change text to the question
    });
    SelDub.playFile('feelings-quiz1.mp3');

    // Phase 2 -> 3: Wait for crossfade, then reveal UI
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _phase = 3);
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect || _phase < 3) return;

    setState(() {
      _selectedAnswer = answer;
      if (answer == 'දුකයි') {
        _isCorrect = true;
        _guideText = 'හරිම හොඳයි! අමාලිට දුකයි.';
        _attempt.recordEmotionAttempt('sad', true);
        _sparkleCtrl.forward(from: 0);
        SelDub.playFile('feelings-q1ans.mp3');
      } else {
        _guideText = 'තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.';
        _attempt.recordEmotionAttempt(
            answer == 'සතුටුයි' ? 'happy' : 'angry', false);
        SelDub.oneMoreTime();
      }
    });
  }

  void _goToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => KaviChoiceQuestionScene(attempt: _attempt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      body: Stack(
        children: [
          // 1. Full screen background scene (scene1)
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1.0, end: _phase == 0 ? 1.0 : 1.5),
              duration: const Duration(milliseconds: 2500),
              curve: Curves.easeInOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  alignment:
                      const Alignment(0.6, 0.0), // Zoom slightly towards Amali
                  child: child,
                );
              },
              child: SvgPicture.asset(
                'assets/images/math-func/scene1.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Dark Scrim when question appears
          AnimatedOpacity(
            opacity: _phase >= 2 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 500),
            child: Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      Colors.black.withValues(alpha: 0.9),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. UI Layer
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                // Top guide
                Row(
                  children: [
                    const SizedBox(width: 16),
                    AnimatedOpacity(
                      // Only hide if _phase is exactly 2, so it fades out old text and fades in new text smoothly
                      opacity: _phase == 2 ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 400),
                      child: MascotGuide(
                        text: _guideText,
                        imageAsset: null, // No bunny
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),

                const SizedBox(height: 16),

                // Perfectly resized center animated image (question1) without border
                Expanded(
                  flex: 3,
                  child: AnimatedOpacity(
                    opacity: _phase >= 2 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 16 / 9, // Wider, larger aspect ratio
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SvgPicture.asset(
                            'assets/images/math-func/question1.svg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Bottom answer cards
                Expanded(
                  flex: 2,
                  child: AnimatedOpacity(
                    opacity: _phase == 3 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PhotoAnswerCard(
                            imageAsset: null,
                            label: 'සතුටුයි 😄',
                            isSelected: _selectedAnswer == 'සතුටුයි',
                            onTap: () => _onAnswerSelected('සතුටුයි'),
                          ),
                          const SizedBox(width: 24),
                          Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              PhotoAnswerCard(
                                imageAsset: null,
                                label: 'දුකයි 😢',
                                isSelected: _selectedAnswer == 'දුකයි',
                                onTap: () => _onAnswerSelected('දුකයි'),
                              ),
                              if (_isCorrect)
                                AnimatedBuilder(
                                  animation: _sparkleCtrl,
                                  builder: (context, child) {
                                    return Positioned(
                                      top: -40 * (1 - _sparkleCtrl.value),
                                      child: Opacity(
                                        opacity: 1 - _sparkleCtrl.value,
                                        child: const Icon(Icons.star_rounded,
                                            color: Colors.amber, size: 80),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(width: 24),
                          PhotoAnswerCard(
                            imageAsset: null,
                            label: 'තරහයි 😠',
                            isSelected: _selectedAnswer == 'තරහයි',
                            onTap: () => _onAnswerSelected('තරහයි'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Next Button
          if (_isCorrect)
            Positioned(
              bottom: 24,
              right: 24,
              child: SharedNextButton(onPressed: _goToNext),
            ),
        ],
      ),
    );
  }
}
