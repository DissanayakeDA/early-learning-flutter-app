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
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final childId = await _authService.activeChildId();
    if (childId == null) return;
    try {
      final summary = await _selService.fetchSummary(childId);
      if (mounted) setState(() => _summary = summary);
    } catch (_) {}
  }

  Future<void> _openAskScene() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoQuestionScene(
          activityId: 'kind-words-ask',
          videoAsset: 'assets/images/math-func/videos/asking.mp4',
          questionText: const LocalizedText(
                  'ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?',
                  ta: 'உனக்கு நண்பனின் பொருள் தேவைப்பட்டால் நீ என்ன செய்வாய்?',
                  en: "If you need your friend's thing, what would you do?")
              .current,
          correctFeedbackText: const LocalizedText(
                  'හරිම හොඳයි! යාළුවාගෙන් අහලා ගන්න එක නියමයි.',
                  ta: 'மிகவும் நன்று! நண்பனிடம் கேட்டு வாங்குவது அருமை.',
                  en: 'Very good! Asking your friend is great.')
              .current,
          incorrectFeedbackText: const LocalizedText(
                  'තව වරක් බලමු. ඔයාට යාළුවෙක්ගේ දෙයක් ඕනේ උනොත් ඔයා මොකද කරන්නේ?',
                  ta: 'மீண்டும் பாருங்கள். உனக்கு நண்பனின் பொருள் தேவைப்பட்டால் நீ என்ன செய்வாய்?',
                  en: "Let's look again. If you need your friend's thing, what would you do?")
              .current,
          answers: [
            VideoQuestionAnswer(
              key: 'stole',
              imageAsset: 'assets/images/math-func/ask-stole.png',
              label: const LocalizedText('හොරෙන් ගන්නවා',
                      ta: 'திருடுவேன்', en: "I'll steal it")
                  .current,
              isCorrect: false,
            ),
            VideoQuestionAnswer(
              key: 'ask',
              imageAsset: 'assets/images/math-func/ask-before.png',
              label: const LocalizedText('යාළුවාගෙන් අහලා ගන්නවා',
                      ta: 'நண்பனிடம் கேட்டு வாங்குவேன்',
                      en: "I'll ask my friend")
                  .current,
              isCorrect: true,
            ),
          ],
          quizAudio: 'asking-quiz.wav',
          ansLoopAudio: 'asking-answers.wav',
          endAudio: 'asking-end.wav',
        ),
      ),
    );
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _loadSummary();
  }

  Future<void> _openThanksScene() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoQuestionScene(
          activityId: 'kind-words-thanks',
          videoAsset: 'assets/images/math-func/videos/thanks.mp4',
          questionText: const LocalizedText(
                  'යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?',
                  ta: 'நண்பன் உனக்கு ஒரு பொருள் கொடுத்தால் என்ன சொல்வாய்?',
                  en: 'If a friend gives you something, what would you say?')
              .current,
          correctFeedbackText: const LocalizedText(
                  'හරිම හොඳයි! ස්තූතියි කියන එක නියමයි.',
                  ta: 'மிகவும் நன்று! நன்றி சொல்வது அருமை.',
                  en: 'Very good! Saying thank you is great.')
              .current,
          incorrectFeedbackText: const LocalizedText(
                  'තව වරක් බලමු. යාළුවෙක් ඔයාට දෙයක් දුන්නොත් මොකද කියන්නේ?',
                  ta: 'மீண்டும் பாருங்கள். நண்பன் உனக்கு ஒரு பொருள் கொடுத்தால் என்ன சொல்வாய்?',
                  en: "Let's look again. If a friend gives you something, what would you say?")
              .current,
          answers: [
            VideoQuestionAnswer(
              key: 'thanks',
              imageAsset: 'assets/images/math-func/thanks.png',
              label: const LocalizedText('ස්තූතියි',
                      ta: 'நன்றி', en: 'Thank you')
                  .current,
              isCorrect: true,
            ),
            VideoQuestionAnswer(
              key: 'reject',
              imageAsset: 'assets/images/math-func/reject.png',
              label: const LocalizedText('මට එපා',
                      ta: 'எனக்கு வேண்டாம்', en: "I don't want it")
                  .current,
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
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _loadSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_rounded),
                    color: const Color(0xFFE65100),
                  ),
                  Expanded(
                    child: Text(
                      const LocalizedText('කරුණාවන්ත වචන',
                              ta: 'அன்பான வார்த்தைகள்', en: 'Kind Words')
                          .current,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4E342E),
                      ),
                    ),
                  ),
                  SelPointsCard(summary: _summary),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Cards ───────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _KindWordsAnimalCard(
                      title: const LocalizedText('අහලා ඉමු',
                              ta: 'கேட்போம்', en: "Let's ask")
                          .current,
                      subtitle: const LocalizedText(
                              'යාළුවාගෙන් කරුණාවෙන් අහමු',
                              ta: 'நண்பனிடம் அன்பாக கேட்போம்',
                              en: "Let's ask our friend kindly")
                          .current,
                      color: const Color(0xFFEF7B45),
                      animalAsset:
                          'assets/images/math-func/animals/animal5.png',
                      onTap: _openAskScene,
                    ),
                    const SizedBox(height: 24),
                    _KindWordsAnimalCard(
                      title: const LocalizedText('ස්තූතියි කියමු',
                              ta: 'நன்றி சொல்வோம்',
                              en: "Let's say thank you")
                          .current,
                      subtitle: const LocalizedText(
                              'ස්තූතියි කියන්න ඉගෙන ගමු',
                              ta: 'நன்றி சொல்ல கற்றுக்கொள்வோம்',
                              en: 'Learn to say thank you')
                          .current,
                      color: const Color(0xFF26A69A),
                      animalAsset:
                          'assets/images/math-func/animals/animal6.png',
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

// ─────────────────────────────────────────────────────────────────────────────

class _KindWordsAnimalCard extends StatefulWidget {
  const _KindWordsAnimalCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.animalAsset,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final String animalAsset;
  final VoidCallback onTap;

  @override
  State<_KindWordsAnimalCard> createState() => _KindWordsAnimalCardState();
}

class _KindWordsAnimalCardState extends State<_KindWordsAnimalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.95,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.reverse(),
      onTapUp: (_) {
        _pressCtrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.forward(),
      child: ScaleTransition(
        scale: _pressCtrl,
        child: SizedBox(
          height: 150,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Card body ─────────────────────────────────────────
              Positioned(
                left: 40,
                right: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.45),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.only(left: 60),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 18, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Animal image ──────────────────────────────────────
              Positioned(
                left: -10,
                top: 0,
                bottom: 0,
                width: 120,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.7),
                        blurRadius: 18,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    widget.animalAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
