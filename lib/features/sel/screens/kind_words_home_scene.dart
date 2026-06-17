import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import '../models/sel_summary.dart';
import '../widgets/sel_points_card.dart';
import 'video_question_scene.dart';

class KindWordsHomeScene extends StatefulWidget {
  const KindWordsHomeScene({super.key});

  @override
  State<KindWordsHomeScene> createState() => _KindWordsHomeSceneState();
}

class _KindWordsHomeSceneState extends State<KindWordsHomeScene> {
  final SelService _selService = SelService();
  final AuthService _authService = AuthService();
  SelSummary _summary = const SelSummary(childName: '', points: 0);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final childId = await _authService.activeChildId();
    if (childId == null) return;
    try {
      final summary = await _selService.fetchSummary(childId);
      if (mounted) setState(() => _summary = summary);
    } catch (_) {
      // Ignore — header simply shows defaults if the request fails.
    }
  }

  Future<void> _openAskScene() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoQuestionScene(
          activityId: 'kind-words-ask',
          videoAsset: 'assets/images/math-func/videos/asking.mp4',
          questionText: const LocalizedText('ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?', ta: 'உனக்கு நண்பனின் பொருள் தேவைப்பட்டால் நீ என்ன செய்வாய்?').current,
          correctFeedbackText: const LocalizedText('හරිම හොඳයි! යාළුවාගෙන් අහලා ගන්න එක නියමයි.', ta: 'மிகவும் நன்று! நண்பனிடம் கேட்டு வாங்குவது அருமை.').current,
          incorrectFeedbackText: const LocalizedText('තව වරක් බලමු. ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?', ta: 'மீண்டும் பாருங்கள். உனக்கு நண்பனின் பொருள் தேவைப்பட்டால் நீ என்ன செய்வாய்?').current,
          answers: [
            VideoQuestionAnswer(
              key: 'stole',
              imageAsset: 'assets/images/math-func/ask-stole.png',
              label: const LocalizedText('හොරෙන් ගන්නවා', ta: 'திருடுவேன்').current,
              isCorrect: false,
            ),
            VideoQuestionAnswer(
              key: 'ask',
              imageAsset: 'assets/images/math-func/ask-before.png',
              label: const LocalizedText('යාළුවාගෙන් අහලා ගන්නවා', ta: 'நண்பனிடம் கேட்டு வாங்குவேன்').current,
              isCorrect: true,
            ),
          ],
          quizAudio: 'asking-quiz.wav',
          ansLoopAudio: 'asking-answers.wav',
          endAudio: 'asking-end.wav',
        ),
      ),
    );
    _loadSummary();
  }

  Future<void> _openThanksScene() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoQuestionScene(
          activityId: 'kind-words-thanks',
          videoAsset: 'assets/images/math-func/videos/thanks.mp4',
          questionText: const LocalizedText('යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?', ta: 'நண்பன் உனக்கு ஒரு பொருள் கொடுத்தால் என்ன சொல்வாய்?').current,
          correctFeedbackText: const LocalizedText('හරිම හොඳයි! ස්තූතියි කියන එක නියමයි.', ta: 'மிகவும் நன்று! நன்றி சொல்வது அருமை.').current,
          incorrectFeedbackText: const LocalizedText('තව වරක් බලමු. යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?', ta: 'மீண்டும் பாருங்கள். நண்பன் உனக்கு ஒரு பொருள் கொடுத்தால் என்ன சொல்வாய்?').current,
          answers: [
            VideoQuestionAnswer(
              key: 'thanks',
              imageAsset: 'assets/images/math-func/thanks.png',
              label: const LocalizedText('ස්තූතියි', ta: 'நன்றி').current,
              isCorrect: true,
            ),
            VideoQuestionAnswer(
              key: 'reject',
              imageAsset: 'assets/images/math-func/reject.png',
              label: const LocalizedText('මට එපා', ta: 'எனக்கு வேண்டாம்').current,
              isCorrect: false,
            ),
          ],
          quizAudio: 'thanks-quiz.wav',
          ansLoopAudio: 'thanks-ans.wav',
          endAudio: 'thanks-end.wav',
          tamilQuizAudio: 'thanks.mp3',
        ),
      ),
    );
    _loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    iconSize: 32,
                    color: const Color(0xFFE65100),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        const LocalizedText('කරුණාවන්ත වචන', ta: 'அன்பான வார்த்தைகள்').current,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ),
                  ),
                  SelPointsCard(summary: _summary),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _KindWordsCard(
                      emoji: '\u{1F64B}',
                      title: const LocalizedText('අහලා ඉමු', ta: 'கேட்போம்').current,
                      colors: const [Color(0xFFFFAB91), Color(0xFFE64A19)],
                      shadowColor: Colors.deepOrange,
                      onTap: _openAskScene,
                    ),
                    const SizedBox(width: 24),
                    _KindWordsCard(
                      emoji: '🙏',
                      title: const LocalizedText('ස්තූතියි කියමු', ta: 'நன்றி சொல்வோம்').current,
                      colors: const [Color(0xFF80CBC4), Color(0xFF00897B)],
                      shadowColor: Colors.teal,
                      onTap: _openThanksScene,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KindWordsCard extends StatelessWidget {
  const _KindWordsCard({
    required this.emoji,
    required this.title,
    required this.colors,
    required this.shadowColor,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final List<Color> colors;
  final Color shadowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 70),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
