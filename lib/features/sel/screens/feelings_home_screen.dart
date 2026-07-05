import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import '../models/sel_progress.dart';
import '../models/sel_summary.dart';
import '../widgets/sel_points_card.dart';
import 'calm_down_video_scene.dart';
import 'help_friend_video_scene.dart';
import 'kind_words_home_scene.dart';
import 'share_toy_story_scene.dart';
import 'sorry_video_scene.dart';
import 'video_question_scene.dart';
import '../../../core/assets/app_assets.dart';

class FeelingsHomeScreen extends StatefulWidget {
  const FeelingsHomeScreen({super.key});

  @override
  State<FeelingsHomeScreen> createState() => _FeelingsHomeScreenState();
}

class _FeelingsHomeScreenState extends State<FeelingsHomeScreen> {
  final SelService _selService = SelService();
  final AuthService _authService = AuthService();
  SelSummary _summary = const SelSummary(childName: '', points: 0);
  Set<String> _completedSlugs = {};

  late final List<_ActivityCardData> _activities = [
    _ActivityCardData(
      slug: 'share-toy',
      title: const LocalizedText('බෙදාගමු',
              ta: 'பொம்மையைப் பகிர்வோம்', en: "Let's share toys")
          .current,
      subtitle: const LocalizedText(
              'යාළුවන්ට සෙල්ලම් බඩු බෙදාගන්න ඉගෙන ගමු',
              ta: 'நண்பர்களுடன் பொம்மைகளைப் பகிர்ந்து கொள்வோம்',
              en: 'Learn to share toys with friends')
          .current,
      color: const Color(0xFFF5A623),
      animalAsset: 'assets/images/math-func/animals/animal1.png',
      imageAsset: 'assets/images/icons/feelings/share.png',
      onTap: () {
        _openActivity(const ShareToyStoryScene());
      },
    ),
    _ActivityCardData(
      slug: 'help-friend',
      title: const LocalizedText('උදව් කිරීම',
              ta: 'உதவி செய்தல்', en: 'Helping')
          .current,
      subtitle: const LocalizedText(
              'අපි යාළුවන්ට උදව් කරමු',
              ta: 'நண்பர்களுக்கு உதவி செய்வோம்',
              en: "Let's help our friends")
          .current,
      color: const Color(0xFF7B68AE),
      animalAsset: 'assets/images/math-func/animals/animal2.png',
      imageAsset: 'assets/images/icons/feelings/help.png',
      onTap: () {

        _openActivity(const HelpFriendVideoScene());
      },
    ),
    _ActivityCardData(
      slug: 'calm-down',
      title: const LocalizedText('සන්සුන් වෙමු',
              ta: 'அமைதியாவோம்', en: "Let's calm down")
          .current,
      subtitle: const LocalizedText(
              'තරහ ආවම සන්සුන් වෙන්නේ කොහොමද?',
              ta: 'கோபம் வரும்போது அமைதியாவது எப்படி?',
              en: 'How to calm down when angry?')
          .current,
      color: const Color(0xFF4DB6AC),
      animalAsset: 'assets/images/math-func/animals/animal3.png',
      imageAsset: 'assets/images/icons/feelings/breathing.png',
      onTap: () {

        _openActivity(const CalmDownVideoScene());
      },
    ),
    _ActivityCardData(
      slug: 'say-sorry',
      title: const LocalizedText('සමාව ඉල්ලමු',
              ta: 'மன்னிப்பு கேட்போம்', en: "Let's say sorry")
          .current,
      subtitle: const LocalizedText(
              'වැරදුනාම සමාව ඉල්ලන්න ඉගෙන ගමු',
              ta: 'தவறு செய்யும்போது மன்னிப்பு கேட்போம்',
              en: 'Learn to say sorry when wrong')
          .current,
      color: const Color(0xFFAB7EC6),
      animalAsset: 'assets/images/math-func/animals/animal4.png',
      imageAsset: 'assets/images/icons/feelings/sorry.png',
      onTap: () {

        _openActivity(const SorryVideoScene());
      },
    ),
    _ActivityCardData(
      slug: 'kind-words-ask',
      title: const LocalizedText('කරුණාවන්ත වචන',
              ta: 'அன்பான வார்த்தைகள்', en: 'Kind words')
          .current,
      subtitle: const LocalizedText(
              'කරුණාවෙන් කතා කරන්න ඉගෙන ගමු',
              ta: 'அன்பாகப் பேசுவது கற்றுக்கொள்வோம்',
              en: 'Learn to speak kindly')
          .current,
      color: const Color(0xFFE8A735),
      animalAsset: 'assets/images/math-func/animals/animal5.png',
      imageAsset: 'assets/images/icons/feelings/good-words.png',
      onTap: () {

        _openActivity(const KindWordsHomeScene(),
            routeName: '/kind-words-home');
      },
    ),
    _ActivityCardData(
      slug: 'garu-karamu',
      title: const LocalizedText('ගරු කරමු',
              ta: 'மரியாதை செய்வோம்', en: "Let's respect")
          .current,
      subtitle: const LocalizedText(
              'අනුන්ට ගරු කරමු, ආදරෙන් හිටිමු',
              ta: 'பிறரை மதிப்போம், அன்பாக இருப்போம்',
              en: "Let's respect others and be kind")
          .current,
      color: const Color(0xFF26A69A),
      animalAsset: 'assets/images/math-func/animals/animal6.png',
      imageAsset: 'assets/images/icons/feelings/respect.png',
      onTap: () {
        _openActivity(VideoQuestionScene(
        activityId: 'garu-karamu',
        videoAsset: 'assets/images/math-func/videos/culture.mp4',
        questionText: const LocalizedText(
                'යාළුවා කෑම ආඩුවෙන් ගෙනල්ල නැත්තම් ඔයා මොකද කරන්නේ?',
                ta: 'நண்பன் உணவு கொண்டு வரவில்லை என்றால் நீ என்ன செய்வாய்?',
                en: "If your friend didn't bring food, what would you do?")
            .current,
        correctFeedbackText: const LocalizedText(
                'හරිම හොඳයි! යාළුවත් එක්ක කෑම බෙදාගන්න එක නියමයි.',
                ta: 'மிகவும் நன்று! நண்பனுடன் உணவைப் பகிர்வது அருமை.',
                en: 'Very good! Sharing food with your friend is great.')
            .current,
        incorrectFeedbackText: const LocalizedText(
                'තව වරක් බලමු. යාළුවා කෑම ආඩුවෙන් ගෙනල්ල නැත්තම් ඔයා මොකද කරන්නේ?',
                ta: 'மீண்டும் பாருங்கள். நண்பன் உணவு கொண்டு வரவில்லை என்றால் நீ என்ன செய்வாய்?',
                en: "Let's look again. If your friend didn't bring food, what would you do?")
            .current,
        answers: [
          VideoQuestionAnswer(
            key: 'share',
            imageAsset: 'assets/images/math-func/food-share.png',
            label: const LocalizedText(
                    'යාළුවත් එක්ක කෑම එක බෙදාගන්නවා',
                    ta: 'நண்பனுடன் உணவைப் பகிர்வேன்',
                    en: "I'll share food with my friend")
                .current,
            isCorrect: true,
          ),
          VideoQuestionAnswer(
            key: 'laugh',
            imageAsset: 'assets/images/math-func/food-laugh.png',
            label: const LocalizedText(
                    'යාළුවට කෑම දෙන් නැතුව හිනා වෙනවා',
                    ta: 'நண்பனுக்கு உணவு கொடுக்காமல் சிரிப்பேன்',
                    en: "I'll laugh without giving food to my friend")
                .current,
            isCorrect: false,
          ),
        ],
        quizAudio: 'culture-quiz.wav',
        ansLoopAudio: 'culture-ans.wav',
        endAudio: 'culture-end.wav',
        tamilQuizAudio: 'respect.mp3',
        tamilAnsDelayMs: 5000,
      ));
      },
    ),
    _ActivityCardData(
      slug: 'mata-puluwan',
      title: const LocalizedText('මට පුළුවන්',
              ta: 'என்னால் முடியும்', en: 'I can do it')
          .current,
      subtitle: const LocalizedText(
              'අපිට පුළුවන් කියලා විශ්වාස කරමු',
              ta: 'நம்மால் முடியும் என்று நம்புவோம்',
              en: "Let's believe we can do it")
          .current,
      color: const Color(0xFFEF7B45),
      animalAsset: 'assets/images/math-func/animals/animal7.png',
      imageAsset: 'assets/images/icons/feelings/i-can.png',
      onTap: () {
        _openActivity(VideoQuestionScene(
        activityId: 'mata-puluwan',
        videoAsset: 'assets/images/math-func/videos/i-can.mp4',
        questionText: const LocalizedText(
                'එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?',
                ta: 'ஒருமுறை உனக்கு ஒரு வேலை தவறாகப் போனால் நீ என்ன செய்ய வேண்டும்?',
                en: 'If something goes wrong, what should you do?')
            .current,
        correctFeedbackText: const LocalizedText(
                'හරිම හොඳයි! ආයෙත් උත්සහ කරන එක නියමයි.',
                ta: 'மிகவும் நன்று! மீண்டும் முயற்சிப்பது அருமை.',
                en: 'Very good! Trying again is great.')
            .current,
        incorrectFeedbackText: const LocalizedText(
                'තව වරක් බලමු. එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?',
                ta: 'மீண்டும் பாருங்கள். ஒருமுறை உனக்கு ஒரு வேலை தவறாகப் போனால் நீ என்ன செய்ய வேண்டும்?',
                en: "Let's look again. If something goes wrong, what should you do?")
            .current,
        answers: [
          VideoQuestionAnswer(
            key: 'try-again',
            imageAsset: 'assets/images/onboarding_and_general/try-again.png',
            label: const LocalizedText('ආයෙත් කරලා බලනවා',
                    ta: 'மீண்டும் செய்து பார்ப்பேன்', en: "I'll try again")
                .current,
            isCorrect: true,
          ),
          VideoQuestionAnswer(
            key: 'not-try',
            imageAsset: 'assets/images/onboarding_and_general/not-try.png',
            label: const LocalizedText('වැඩේ අත අරලා දානවා',
                    ta: 'வேலையை விட்டுவிடுவேன்', en: "I'll give up")
                .current,
            isCorrect: false,
          ),
        ],
        quizAudio: 'i-can-quiz.wav',
        ansLoopAudio: 'i-can-ans.wav',
        endAudio: 'i-can-end.wav',
        tamilQuizAudio: 'i can do it.mp3',
        tamilAnsDelayMs: 7000,
      ));
      },
    ),
    _ActivityCardData(
      slug: 'yaluwant-hirihara-nokaramu',
      title: const LocalizedText('හිරිහැර නොකරමු',
              ta: 'நண்பர்களை கேலி செய்யாதீர்கள்',
              en: "Don't tease friends")
          .current,
      subtitle: const LocalizedText(
              'යාළුවන්ට හිරිහැර නොකර ආදරෙන් හිටිමු',
              ta: 'நண்பர்களை கேலி செய்யாமல் அன்பாக இருப்போம்',
              en: "Let's not tease friends and be kind")
          .current,
      color: const Color(0xFF7E57C2),
      animalAsset: 'assets/images/math-func/animals/animal8.png',
      imageAsset: 'assets/images/icons/feelings/not-hurt.png',
      onTap: () {
        _openActivity(VideoQuestionScene(
        activityId: 'yaluwant-hirihara-nokaramu',
        videoAsset: 'assets/images/math-func/videos/good-words.mp4',
        questionText: const LocalizedText(
                'යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?',
                ta: 'நண்பன் தன் ஓவியத்தை உனக்குக் காட்டினால் நீ என்ன செய்ய வேண்டும்?',
                en: "If your friend shows you their drawing, what should you do?")
            .current,
        correctFeedbackText: const LocalizedText(
                'හරිම හොඳයි! යාළුවාගේ චිත්‍රයට ලස්සනයි කියන එක නියමයි.',
                ta: 'மிகவும் நன்று! நண்பனின் ஓவியத்திற்கு அழகு என்று சொல்வது அருமை.',
                en: "Very good! Saying your friend's drawing is beautiful is great.")
            .current,
        incorrectFeedbackText: const LocalizedText(
                'තව වරක් බලමු. යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?',
                ta: 'மீண்டும் பாருங்கள். நண்பன் தன் ஓவியத்தை உனக்குக் காட்டினால் நீ என்ன செய்ய வேண்டும்?',
                en: "Let's look again. If your friend shows you their drawing, what should you do?")
            .current,
        answers: [
          VideoQuestionAnswer(
            key: 'laugh',
            imageAsset: 'assets/images/math-func/laugh-friend.png',
            label: const LocalizedText(
                    'යාළුවාගේ චිත්‍රයට හිනා වෙනවා',
                    ta: 'நண்பனின் ஓவியத்தைப் பார்த்து சிரிப்பேன்',
                    en: "I'll laugh at my friend's drawing")
                .current,
            isCorrect: false,
          ),
          VideoQuestionAnswer(
            key: 'support',
            imageAsset: 'assets/images/math-func/support-friend.png',
            label: const LocalizedText(
                    'යාළුවාගේ චිත්‍රයට ලස්සනයි කියනවා',
                    ta: 'நண்பனின் ஓவியத்திற்கு அழகு என்று சொல்வேன்',
                    en: "I'll say my friend's drawing is beautiful")
                .current,
            isCorrect: true,
          ),
        ],
        quizAudio: 'good-words-quiz.wav',
        ansLoopAudio: 'good-words-ans.wav',
        endAudio: 'good-words-end.wav',
        tamilQuizAudio: 'friends-art/friends-art1.mp3',
        tamilQuizAudio2: 'friends-art/friends-art2.mp3',
        tamilAnsDelayMs: 7000,
      ));
      },
    ),
  ];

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
      final results = await Future.wait([
        _selService.fetchSummary(childId),
        _selService.fetchProgress(childId),
      ]);
      final summary = results[0] as SelSummary;
      final progress = results[1] as List<SelActivityProgress>;
      if (mounted) {
        setState(() {
          _summary = summary;
          _completedSlugs =
              progress.where((p) => p.completed).map((p) => p.slug).toSet();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _openActivity(Widget scene, {String? routeName}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => scene,
        settings: RouteSettings(name: routeName),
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
                  // Back button
                  Container(
                    width: 42,
                    height: 42,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE65100),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE65100).withValues(alpha: 0.35),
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
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title pill
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE65100),
                          // A capsule radius (999) looks broken once the
                          // title wraps to a second line (longer Tamil
                          // text) — a softer rounded-rect radius reads
                          // fine for both 1 and 2 lines.
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE65100)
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
                            const Text('🤗',
                                style: TextStyle(fontSize: 15)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                const LocalizedText('මගේ හිත',
                                        ta: 'என் உணர்வுகள்',
                                        en: 'My Feelings')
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
                            const Text('🤗',
                                style: TextStyle(fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Points badge
                  SelPointsCard(summary: _summary),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Scrollable card grid ────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                physics: const BouncingScrollPhysics(),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tileWidth = (constraints.maxWidth - 16) / 2;
                    final tileHeight = tileWidth / 0.85;
                    final List<Widget> rows = [];
                    for (int i = 0; i < _activities.length; i += 2) {
                      final a1 = _activities[i];
                      final card1 = _FeelingsCard(
                        data: a1,
                        completed: _completedSlugs.contains(a1.slug),
                      );
                      if (i + 1 < _activities.length) {
                        final a2 = _activities[i + 1];
                        final card2 = _FeelingsCard(
                          data: a2,
                          completed: _completedSlugs.contains(a2.slug),
                        );
                        rows.add(Row(
                          children: [
                            SizedBox(
                                width: tileWidth,
                                height: tileHeight,
                                child: card1),
                            const SizedBox(width: 16),
                            SizedBox(
                                width: tileWidth,
                                height: tileHeight,
                                child: card2),
                          ],
                        ));
                      } else {
                        rows.add(Center(
                          child: SizedBox(
                              width: tileWidth,
                              height: tileHeight,
                              child: card1),
                        ));
                      }
                      if (i + 2 < _activities.length ||
                          i + 1 == _activities.length) {
                        rows.add(const SizedBox(height: 16));
                      }
                    }
                    return Column(children: rows);
                  },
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

class _ActivityCardData {
  _ActivityCardData({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.animalAsset,
    required this.onTap,
    this.imageAsset,
  });

  final String slug;
  final String title;
  final String subtitle;
  final Color color;
  final String animalAsset;
  final VoidCallback onTap;
  final String? imageAsset;
}

// ─────────────────────────────────────────────────────────────────────────────

class _FeelingsCard extends StatefulWidget {
  const _FeelingsCard({required this.data, required this.completed});

  final _ActivityCardData data;
  final bool completed;

  @override
  State<_FeelingsCard> createState() => _FeelingsCardState();
}

class _FeelingsCardState extends State<_FeelingsCard>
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
          clipBehavior: Clip.none,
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
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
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
                    padding: const EdgeInsets.only(
                        left: 10, right: 10, bottom: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        d.title,
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.completed)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Color(0xFFE53935),
                      size: 20,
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