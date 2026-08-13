import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_dub.dart';
import 'share_toy_happy_ending_scene.dart';

class KaviChoiceQuestionScene extends StatefulWidget {
  const KaviChoiceQuestionScene({super.key, required this.attempt});

  final SelAttempt attempt;

  @override
  State<KaviChoiceQuestionScene> createState() =>
      _KaviChoiceQuestionSceneState();
}

class _KaviChoiceQuestionSceneState extends State<KaviChoiceQuestionScene>
    with TickerProviderStateMixin {
  static const _hideCar = LocalizedText('කාර් එක සඟවන්න', ta: 'காரை மறைப்பது', en: 'Hide the car');
  static const _playTogether = LocalizedText('සමගියෙන් සෙල්ලම් කරන්න', ta: 'ஒற்றுமையாக விளையாடுவது', en: 'Play together peacefully');
  static const _shoutAmali = LocalizedText('අමාලිට කෑ ගහන්න', ta: 'அமாலியிடம் கத்துவது', en: 'Shout at Amali');

  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = const LocalizedText('කවි මොකක් කරන්න හොඳද?', ta: 'கவி என்ன செய்ய வேண்டும்?', en: 'What should Kavi do?').current;
  late final AnimationController _sparkleCtrl;
  int _phase = 0; // 0: scene2, 1: zoom scene2, 2: question2, 3: reveal UI

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _runSequence();
  }

  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _phase = 1);

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _phase = 2);

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _phase = 3);

    if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/what_should_kavi_do.mp3');
      if (!mounted) return;
      await SelDub.playTamilFeelingAndWait('feelings/hide_car.mp3');
      if (!mounted) return;
      SelDub.playTamilFeeling('feelings/play_peace.mp3');
    } else if (_isEnglish) {
      await SelDub.englishSpeakAndWait('What should Kavi do?');
      if (!mounted) return;
      await SelDub.englishSpeakAndWait('Hide the car');
      if (!mounted) return;
      SelDub.englishSpeak('Play together peacefully');
    } else {
      await SelDub.playFileAndWait('feelings-quiz2.mp3');
      if (!mounted) return;
      SelDub.playFile('feelings-ans.mp3');
    }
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
      if (answer == _playTogether.current) {
        _isCorrect = true;
        _guideText = const LocalizedText('නියමයි! යාළුවන්ට සමගියෙන් සෙල්ලම් කරන්න පුළුවන්.', ta: 'அருமை! நண்பர்களுடன் ஒற்றுமையாக விளையாடலாம்.', en: 'Great! Friends can play together peacefully.').current;
        widget.attempt.recordChoiceAttempt('share', true);
        _sparkleCtrl.forward(from: 0);
        if (_isEnglish) {
          SelDub.englishSpeak('Great! Friends can play together peacefully.');
        } else if (_isTamil) {
          SelDub.tamilVeryGood();
        } else {
          SelDub.playFile('feelings-end.mp3');
        }
      } else {
        _guideText = const LocalizedText('තව වරක් හිතමු. යාළුවාට කරුණාවෙන් උදව් කරමු.', ta: 'மீண்டும் யோசிப்போம். நண்பனுக்கு அன்பாக உதவுவோம்.', en: "Let's think again. Let's help our friend kindly.").current;
        widget.attempt.recordChoiceAttempt(
            answer == _hideCar.current ? 'hide' : 'shout', false);
        if (_isEnglish) {
          SelDub.englishSpeak("Let's think again. Let's help our friend kindly.");
        } else {
          SelDub.oneMoreTime();
        }
      }
    });
  }

  void _goToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ShareToyHappyEndingScene(attempt: widget.attempt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      body: Stack(
        children: [
          // 1. Full screen background scene (scene2)
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1.0, end: _phase == 0 ? 1.0 : 1.5),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeInOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  alignment: const Alignment(
                      -0.3, 0.0), // Zoom slightly left towards Kavi
                  child: child,
                );
              },
              child: SvgPicture.asset(
                'assets/images/math-func/scene2.svg',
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
                      opacity: _phase == 3 ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 500),
                      child: MascotGuide(
                        text: _guideText,
                        imageAsset: null, // No bunny
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),

                const SizedBox(height: 16),

                // Perfectly resized center animated image (question2) without border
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
                            'assets/images/math-func/question2.svg',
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
                            imageAsset: 'assets/images/math-func/answer1.svg',
                            label: _hideCar.current,
                            isSelected: _selectedAnswer == _hideCar.current,
                            onTap: () => _onAnswerSelected(_hideCar.current),
                          ),
                          const SizedBox(width: 24),
                          Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              PhotoAnswerCard(
                                imageAsset:
                                    'assets/images/math-func/answer2.svg',
                                label: _playTogether.current,
                                isSelected:
                                    _selectedAnswer == _playTogether.current,
                                onTap: () =>
                                    _onAnswerSelected(_playTogether.current),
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
                          if (!_isTamil) ...[
                            const SizedBox(width: 24),
                            PhotoAnswerCard(
                              imageAsset: 'assets/images/math-func/answer3.svg',
                              label: _shoutAmali.current,
                              isSelected: _selectedAnswer == _shoutAmali.current,
                              onTap: () => _onAnswerSelected(_shoutAmali.current),
                            ),
                          ],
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
