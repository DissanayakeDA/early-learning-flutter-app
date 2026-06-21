import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import 'kavi_choice_question_scene.dart';

class AmaliFeelingQuestionScene extends StatefulWidget {
  const AmaliFeelingQuestionScene({super.key, required this.attempt});

  final SelAttempt attempt;

  @override
  State<AmaliFeelingQuestionScene> createState() =>
      _AmaliFeelingQuestionSceneState();
}

class _AmaliFeelingQuestionSceneState extends State<AmaliFeelingQuestionScene>
    with TickerProviderStateMixin {
  static const _happy = LocalizedText('සතුටුයි', ta: 'மகிழ்ச்சி', en: 'Happy');
  static const _sad = LocalizedText('දුකයි', ta: 'வருத்தம்', en: 'Sad');
  static const _angry = LocalizedText('තරහයි', ta: 'கோபம்', en: 'Angry');

  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = const LocalizedText('අමාලිට කොහොම දැනෙනවාද?', ta: 'அமாலிக்கு எப்படி உணர்கிறாள்?', en: 'How does Amali feel?').current;
  late final AnimationController _sparkleCtrl;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
  }

  @override
  void dispose() {
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect) return;

    setState(() {
      _selectedAnswer = answer;
      if (answer == _sad.current) {
        _isCorrect = true;
        _guideText = const LocalizedText('හරිම හොඳයි! අමාලිට දුකයි.', ta: 'மிகவும் நன்று! அமாலிக்கு வருத்தம்.', en: 'Very good! Amali is sad.').current;
        widget.attempt.recordEmotionAttempt('sad', true);
        _sparkleCtrl.forward(from: 0);
      } else {
        _guideText = const LocalizedText('තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.', ta: 'மீண்டும் பாருங்கள். அமாலியின் முகத்தைப் பாருங்கள்.', en: "Let's look again. Look at Amali's face.").current;
        widget.attempt.recordEmotionAttempt(
            answer == _happy.current ? 'happy' : 'angry', false);
      }
    });
  }

  void _goToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => KaviChoiceQuestionScene(attempt: widget.attempt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE1F5FE), // Soft blue background
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                // Top guide
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    MascotGuide(
                      text: _guideText,
                      imageAsset: null, // No bunny
                    ),
                    const SizedBox(width: 16),
                  ],
                ),

                const SizedBox(height: 16),

                // Perfectly resized center image, bigger and without white border
                Expanded(
                  flex: 3,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 16 / 9, // Wider, larger aspect ratio
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          // No border, no background shadow needed as requested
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

                const SizedBox(height: 16),

                // Bottom answer cards
                Expanded(
                  flex: 2,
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
