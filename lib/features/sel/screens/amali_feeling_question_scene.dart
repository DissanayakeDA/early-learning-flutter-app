import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import 'kavi_choice_question_scene.dart';

class AmaliFeelingQuestionScene extends StatefulWidget {
  const AmaliFeelingQuestionScene({super.key, required this.attempt});

  final SelAttempt attempt;

  @override
  State<AmaliFeelingQuestionScene> createState() => _AmaliFeelingQuestionSceneState();
}

class _AmaliFeelingQuestionSceneState extends State<AmaliFeelingQuestionScene> with TickerProviderStateMixin {
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = 'අමාලිට කොහොම දැනෙනවාද?';
  late final AnimationController _sparkleCtrl;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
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
      if (answer == 'දුකයි') {
        _isCorrect = true;
        _guideText = 'හරිම හොඳයි! අමාලිට දුකයි.';
        widget.attempt.recordEmotionAttempt('sad', true);
        _sparkleCtrl.forward(from: 0);
      } else {
        _guideText = 'තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.';
        widget.attempt.recordEmotionAttempt(answer == 'සතුටුයි' ? 'happy' : 'angry', false);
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
                                      child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80),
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
