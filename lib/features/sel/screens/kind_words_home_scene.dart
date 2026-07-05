import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import '../models/sel_summary.dart';
import 'video_question_scene.dart';
import '../../../core/assets/app_assets.dart';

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
          tamilQuizAudio: 'asking.mp3',
          tamilAnsDelayMs: 5000,
          answerZoomMs: 2000,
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
          tamilAnsDelayMs: 7000,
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
    final cards = [
      _KindWordsCardData(
        title: const LocalizedText('අහලා ඉමු',
                ta: 'கேட்போம்', en: "Let's ask")
            .current,
        color: const Color(0xFF26A69A),
        onTap: _openAskScene,
        imageAsset: 'assets/images/icons/feelings/asking.png',
      ),
      _KindWordsCardData(
        title: const LocalizedText('ස්තූතියි කියමු',
                ta: 'நன்றி சொல்வோம்',
                en: "Let's say thank you")
            .current,
        color: const Color(0xFFEF7B45),
        onTap: _openThanksScene,
        imageAsset: 'assets/images/icons/feelings/thanku.png',
      ),
    ];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: AppAssets.image(
            'assets/images/icons/home_page/background.jpeg'),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8A735),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE8A735)
                              .withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      splashRadius: 22,
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8A735),
                          // A capsule radius (999) looks broken once the
                          // title wraps to a second line (longer Tamil
                          // text) — a softer rounded-rect radius reads
                          // fine for both 1 and 2 lines.
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE8A735)
                                  .withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text('💛',
                                style: TextStyle(fontSize: 15)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                const LocalizedText('කරුණාවන්ත වචන',
                                        ta: 'அன்பான வார்த்தைகள்',
                                        en: 'Kind Words')
                                    .current,
                                maxLines: 2,
                                overflow: TextOverflow.visible,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  height: 1.15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text('💛',
                                style: TextStyle(fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 42 + 4),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Cards grid ──────────────────────────────────────────
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tileWidth = (constraints.maxWidth - 16) / 2;
                    final tileHeight = tileWidth / 0.85;
                    final List<Widget> rows = [];
                    for (int i = 0; i < cards.length; i += 2) {
                      if (i + 1 < cards.length) {
                        rows.add(Row(
                          children: [
                            SizedBox(
                              width: tileWidth,
                              height: tileHeight,
                              child: _KindWordsCard(data: cards[i]),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: tileWidth,
                              height: tileHeight,
                              child: _KindWordsCard(data: cards[i + 1]),
                            ),
                          ],
                        ));
                      } else {
                        rows.add(Center(
                          child: SizedBox(
                            width: tileWidth,
                            height: tileHeight,
                            child: _KindWordsCard(data: cards[i]),
                          ),
                        ));
                      }
                      if (i + 2 < cards.length || i + 1 == cards.length) {
                        rows.add(const SizedBox(height: 16));
                      }
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: rows,
                    );
                  },
                ),
              ),
              ),
            ),
          ],
        ),
        ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _KindWordsCardData {
  _KindWordsCardData({
    required this.title,
    required this.color,
    required this.onTap,
    this.imageAsset,
  });

  final String title;
  final Color color;
  final VoidCallback onTap;
  final String? imageAsset;
}

class _KindWordsCard extends StatefulWidget {
  const _KindWordsCard({required this.data});

  final _KindWordsCardData data;

  @override
  State<_KindWordsCard> createState() => _KindWordsCardState();
}

class _KindWordsCardState extends State<_KindWordsCard>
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
    final d = widget.data;
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.reverse(),
      onTapUp: (_) {
        _pressCtrl.forward();
        d.onTap();
      },
      onTapCancel: () => _pressCtrl.forward(),
      child: ScaleTransition(
        scale: _pressCtrl,
        child: Container(
          decoration: BoxDecoration(
            color: d.color,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.6), width: 3),
            boxShadow: [
              BoxShadow(
                color: d.color.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: d.imageAsset != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image(image: AppAssets.image(
                            d.imageAsset!),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        )
                      : null,
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.only(left: 10, right: 10, bottom: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    d.title,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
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
