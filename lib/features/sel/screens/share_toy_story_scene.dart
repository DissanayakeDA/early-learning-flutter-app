import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/localization/localized_text.dart';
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
  static const _happy = LocalizedText('සතුටුයි', ta: 'மகிழ்ச்சி', en: 'Happy');
  static const _sad = LocalizedText('දුකයි', ta: 'வருத்தம்', en: 'Sad');
  static const _angry = LocalizedText('තරහයි', ta: 'கோபம்', en: 'Angry');

  late final SelAttempt _attempt;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText =
      const LocalizedText('කවි රතු කාර් එකෙන් සෙල්ලම් කරනවා. අමාලිටත් ඒකෙන් සෙල්ලම් කරන්න ඕනේ.', ta: 'கவி சிவப்பு காரில் விளையாடுகிறான். அமாலிக்கும் அதில் விளையாட வேண்டும்.', en: 'Kavi is playing with the red car. Amali also wants to play with it.').current;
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

  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';

  Future<void> _runSequence() async {
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('Kavi is playing with the red car. Amali also wants to play with it.');
    } else if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/initial.mp3');
    } else {
      await SelDub.playFileAndWait('feelings.mp3');
    }
    if (!mounted) return;
    setState(() => _phase = 1);

    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    setState(() {
      _phase = 2;
      _guideText = const LocalizedText('අමාලිට කොහොම දැනෙනවාද?', ta: 'அமாலிக்கு எப்படி உணர்கிறாள்?', en: 'How does Amali feel?').current;
    });
    if (_isEnglish) {
      SelDub.englishSpeak('How does Amali feel?');
    } else if (_isTamil) {
      SelDub.playTamilFeeling('feelings/how_amali_feels.mp3');
    } else {
      SelDub.playFile('feelings-quiz1.mp3');
    }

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
      if (answer == _sad.current) {
        _isCorrect = true;
        _guideText = const LocalizedText('හරිම හොඳයි! අමාලිට දුකයි.', ta: 'மிகவும் நன்று! அமாலிக்கு வருத்தம்.', en: 'Very good! Amali is sad.').current;
        _attempt.recordEmotionAttempt('sad', true);
        _sparkleCtrl.forward(from: 0);
        if (_isEnglish) {
          SelDub.englishSpeak('Very good! Amali is sad.');
        } else if (_isTamil) {
          SelDub.tamilVeryGood();
        } else {
          SelDub.playFile('feelings-q1ans.mp3');
        }
      } else {
        _guideText = const LocalizedText('තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.', ta: 'மீண்டும் பாருங்கள். அமாலியின் முகத்தைப் பாருங்கள்.', en: "Let's look again. Look at Amali's face.").current;
        _attempt.recordEmotionAttempt(
            answer == _happy.current ? 'happy' : 'angry', false);
        if (_isEnglish) {
          SelDub.englishSpeak("Let's look again. Look at Amali's face.");
        } else {
          SelDub.oneMoreTime();
        }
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
                  flex: 2,
                  child: AnimatedOpacity(
                    opacity: _phase >= 2 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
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
                  flex: 3,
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
                            label: '${_happy.current} \u{1F604}',
                            isSelected: _selectedAnswer == _happy.current,
                            onTap: () => _onAnswerSelected(_happy.current),
                          ),
                          const SizedBox(width: 24),
                          Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              PhotoAnswerCard(
                                imageAsset: null,
                                label: '${_sad.current} \u{1F622}',
                                isSelected: _selectedAnswer == _sad.current,
                                onTap: () => _onAnswerSelected(_sad.current),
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
                            label: '${_angry.current} \u{1F620}',
                            isSelected: _selectedAnswer == _angry.current,
                            onTap: () => _onAnswerSelected(_angry.current),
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
