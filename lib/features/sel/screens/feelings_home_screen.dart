import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import '../../numeracy/widgets/math_header_bar.dart';
import '../models/sel_progress.dart';
import '../models/sel_summary.dart';
import '../widgets/sel_points_card.dart';
import 'calm_down_video_scene.dart';
import 'help_friend_video_scene.dart';
import 'kind_words_home_scene.dart';
import 'share_toy_story_scene.dart';
import 'sorry_video_scene.dart';
import 'video_question_scene.dart';

class FeelingsHomeScreen extends StatefulWidget {
  const FeelingsHomeScreen({super.key});

  @override
  State<FeelingsHomeScreen> createState() => _FeelingsHomeScreenState();
}

class _FeelingsHomeScreenState extends State<FeelingsHomeScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.6);
  int _currentPage = 0;
  final SelService _selService = SelService();
  final AuthService _authService = AuthService();
  SelSummary _summary = const SelSummary(childName: '', points: 0);
  Set<String> _completedSlugs = {};

  late final List<_ActivityCardData> _activities = [
    _ActivityCardData(
      slug: 'share-toy',
      emoji: '🧸',
      title: const LocalizedText('සෙල්ලම් බඩුව බෙදාගමු', ta: 'பொம்மையைப் பகிர்வோம்', en: "Let's share toys").current,
      colors: const [Color(0xFFFFD54F), Color(0xFFFFB300)],
      shadowColor: Colors.orange,
      onTap: () => _openActivity(const ShareToyStoryScene()),
    ),
    _ActivityCardData(
      slug: 'help-friend',
      emoji: '🤝',
      title: const LocalizedText('උදව් කිරීම', ta: 'உதவி செய்தல்', en: 'Helping').current,
      colors: const [Color(0xFF81D4FA), Color(0xFF0288D1)],
      shadowColor: Colors.blue,
      onTap: () => _openActivity(const HelpFriendVideoScene()),
    ),
    _ActivityCardData(
      slug: 'calm-down',
      emoji: '🧘',
      title: const LocalizedText('සන්සුන් වෙමු', ta: 'அமைதியாவோம்', en: "Let's calm down").current,
      colors: const [Color(0xFFA5D6A7), Color(0xFF43A047)],
      shadowColor: Colors.green,
      onTap: () => _openActivity(const CalmDownVideoScene()),
    ),
    _ActivityCardData(
      slug: 'say-sorry',
      emoji: '🙏',
      title: const LocalizedText('සමාව ඉල්ලමු', ta: 'மன்னிப்பு கேட்போம்', en: "Let's say sorry").current,
      colors: const [Color(0xFFCE93D8), Color(0xFF8E24AA)],
      shadowColor: Colors.purple,
      onTap: () => _openActivity(const SorryVideoScene()),
    ),
    _ActivityCardData(
      slug: 'kind-words-ask',
      emoji: '💬',
      title: const LocalizedText('කරුණාවන්ත වචන', ta: 'அன்பான வார்த்தைகள்', en: 'Kind words').current,
      colors: const [Color(0xFFFFF59D), Color(0xFFFBC02D)],
      shadowColor: Colors.amber,
      onTap: () => _openActivity(const KindWordsHomeScene(),
          routeName: '/kind-words-home'),
    ),
    _ActivityCardData(
      slug: 'garu-karamu',
      emoji: '🙇',
      title: const LocalizedText('ගරු කරමු', ta: 'மரியாதை செய்வோம்', en: "Let's respect").current,
      colors: const [Color(0xFF80CBC4), Color(0xFF00796B)],
      shadowColor: Colors.teal,
      onTap: () => _openActivity(VideoQuestionScene(
        activityId: 'garu-karamu',
        videoAsset: 'assets/images/math-func/videos/culture.mp4',
        questionText: const LocalizedText('යාළුවා කෑම ආඩුවෙන් ගෙනල්ල තිබ්බොත් ඔයා මොකද කරන්නේ?', ta: 'நண்பன் உணவைக் கொண்டு வந்தால் நீ என்ன செய்வாய்?', en: 'If your friend brought food, what would you do?').current,
        correctFeedbackText: const LocalizedText('හරිම හොඳයි! යාළුවත් එක්ක කෑම බෙදාගන්න එක නියමයි.', ta: 'மிகவும் நன்று! நண்பனுடன் உணவைப் பகிர்வது அருமை.', en: 'Very good! Sharing food with your friend is great.').current,
        incorrectFeedbackText: const LocalizedText('තව වරක් බලමු. යාළුවා කෑම ආඩුවෙන් ගෙනල්ල තිබ්බොත් ඔයා මොකද කරන්නේ?', ta: 'மீண்டும் பாருங்கள். நண்பன் உணவைக் கொண்டு வந்தால் நீ என்ன செய்வாய்?', en: "Let's look again. If your friend brought food, what would you do?").current,
        answers: [
          VideoQuestionAnswer(
            key: 'share',
            imageAsset: 'assets/images/math-func/food-share.png',
            label: const LocalizedText('යාළුවත් එක්ක කෑම එක බෙදාගන්නවා', ta: 'நண்பனுடன் உணவைப் பகிர்வேன்', en: "I'll share food with my friend").current,
            isCorrect: true,
          ),
          VideoQuestionAnswer(
            key: 'laugh',
            imageAsset: 'assets/images/math-func/food-laugh.png',
            label: const LocalizedText('යාළුවට කෑම දෙන් නැතුව හිනා වෙනවා', ta: 'நண்பனுக்கு உணவு கொடுக்காமல் சிரிப்பேன்', en: "I'll laugh without giving food to my friend").current,
            isCorrect: false,
          ),
        ],
        quizAudio: 'culture-quiz.wav',
        ansLoopAudio: 'culture-ans.wav',
        endAudio: 'culture-end.wav',
        tamilQuizAudio: 'respect.mp3',
      )),
    ),
    _ActivityCardData(
      slug: 'mata-puluwan',
      emoji: '💪',
      title: const LocalizedText('මට පුළුවන්', ta: 'என்னால் முடியும்', en: 'I can do it').current,
      colors: const [Color(0xFFFFAB91), Color(0xFFD84315)],
      shadowColor: Colors.deepOrange,
      onTap: () => _openActivity(VideoQuestionScene(
        activityId: 'mata-puluwan',
        videoAsset: 'assets/images/math-func/videos/i-can.mp4',
        questionText: const LocalizedText('එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?', ta: 'ஒருமுறை உனக்கு ஒரு வேலை தவறாகப் போனால் நீ என்ன செய்ய வேண்டும்?', en: 'If something goes wrong, what should you do?').current,
        correctFeedbackText: const LocalizedText('හරිම හොඳයි! ආයෙත් උත්සහ කරන එක නියමයි.', ta: 'மிகவும் நன்று! மீண்டும் முயற்சிப்பது அருமை.', en: 'Very good! Trying again is great.').current,
        incorrectFeedbackText: const LocalizedText('තව වරක් බලමු. එක පාරක් ඔයාට වැඩක් වැරදුනොත් ඔයා මොකක්ද කරන්න ඕන?', ta: 'மீண்டும் பாருங்கள். ஒருமுறை உனக்கு ஒரு வேலை தவறாகப் போனால் நீ என்ன செய்ய வேண்டும்?', en: "Let's look again. If something goes wrong, what should you do?").current,
        answers: [
          VideoQuestionAnswer(
            key: 'try-again',
            imageAsset: 'assets/images/try-again.png',
            label: const LocalizedText('ආයෙත් කරලා බලනවා', ta: 'மீண்டும் செய்து பார்ப்பேன்', en: "I'll try again").current,
            isCorrect: true,
          ),
          VideoQuestionAnswer(
            key: 'not-try',
            imageAsset: 'assets/images/not-try.png',
            label: const LocalizedText('වැඩේ අත අරලා දානවා', ta: 'வேலையை விட்டுவிடுவேன்', en: "I'll give up").current,
            isCorrect: false,
          ),
        ],
        quizAudio: 'i-can-quiz.wav',
        ansLoopAudio: 'i-can-ans.wav',
        endAudio: 'i-can-end.wav',
        tamilQuizAudio: 'i can do it.mp3',
      )),
    ),
    _ActivityCardData(
      slug: 'yaluwant-hirihara-nokaramu',
      emoji: '🎨',
      title: const LocalizedText('යාළුවන්ට හිරිහැර නොකරමු', ta: 'நண்பர்களை கேலி செய்யாதீர்கள்', en: "Don't tease friends").current,
      colors: const [Color(0xFFB39DDB), Color(0xFF5E35B1)],
      shadowColor: Colors.deepPurple,
      onTap: () => _openActivity(VideoQuestionScene(
        activityId: 'yaluwant-hirihara-nokaramu',
        videoAsset: 'assets/images/math-func/videos/good-words.mp4',
        questionText: const LocalizedText('යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?', ta: 'நண்பன் தன் ஓவியத்தை உனக்குக் காட்டினால் நீ என்ன செய்ய வேண்டும்?', en: "If your friend shows you their drawing, what should you do?").current,
        correctFeedbackText: const LocalizedText('හරිම හොඳයි! යාළුවාගේ චිත්‍රයට ලස්සනයි කියන එක නියමයි.', ta: 'மிகவும் நன்று! நண்பனின் ஓவியத்திற்கு அழகு என்று சொல்வது அருமை.', en: "Very good! Saying your friend's drawing is beautiful is great.").current,
        incorrectFeedbackText: const LocalizedText('තව වරක් බලමු. යාළුවා එයාගේ චිත්‍රයක් ඔයාට පෙන්නුවොත් ඔයා මොකද කරන්න ඕන?', ta: 'மீண்டும் பாருங்கள். நண்பன் தன் ஓவியத்தை உனக்குக் காட்டினால் நீ என்ன செய்ய வேண்டும்?', en: "Let's look again. If your friend shows you their drawing, what should you do?").current,
        answers: [
          VideoQuestionAnswer(
            key: 'laugh',
            imageAsset: 'assets/images/math-func/laugh-friend.png',
            label: const LocalizedText('යාළුවාගේ චිත්‍රයට හිනා වෙනවා', ta: 'நண்பனின் ஓவியத்தைப் பார்த்து சிரிப்பேன்', en: "I'll laugh at my friend's drawing").current,
            isCorrect: false,
          ),
          VideoQuestionAnswer(
            key: 'support',
            imageAsset: 'assets/images/math-func/support-friend.png',
            label: const LocalizedText('යාළුවාගේ චිත්‍රයට ලස්සනයි කියනවා', ta: 'நண்பனின் ஓவியத்திற்கு அழகு என்று சொல்வேன்', en: "I'll say my friend's drawing is beautiful").current,
            isCorrect: true,
          ),
        ],
        quizAudio: 'good-words-quiz.wav',
        ansLoopAudio: 'good-words-ans.wav',
        endAudio: 'good-words-end.wav',
        tamilQuizAudio: 'friends-art/friends-art1.mp3',
        tamilQuizAudio2: 'friends-art/friends-art2.mp3',
      )),
    ),
  ];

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
    } catch (_) {
      // Ignore — header simply shows defaults if the request fails.
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openActivity(Widget scene, {String? routeName}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => scene,
        settings: RouteSettings(name: routeName),
      ),
    );
    _loadSummary();
  }

  void _goToNextCard() {
    if (_currentPage < _activities.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousCard() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/background/bg_01.jpg',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 520,
                        child: MathHeaderBar(
                          title: const LocalizedText('මගේ හිත', ta: 'என் உணர்வுகள்', en: 'My Feelings').current,
                          accentColor: const Color(0xFFFF7043),
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      child: SelPointsCard(summary: _summary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Row(
                    children: [
                      // Left arrow
                      IconButton(
                        onPressed: _currentPage > 0 ? _goToPreviousCard : null,
                        icon: const Icon(Icons.arrow_back_ios_rounded),
                        iconSize: 36,
                        color: const Color(0xFFE65100),
                      ),

                      // Vertical activity cards, navigated horizontally
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _activities.length,
                          onPageChanged: (index) =>
                              setState(() => _currentPage = index),
                          itemBuilder: (context, index) {
                            final activity = _activities[index];
                            return Center(
                              child: _ActivityCard(
                                data: activity,
                                completed:
                                    _completedSlugs.contains(activity.slug),
                              ),
                            );
                          },
                        ),
                      ),

                      // Right arrow
                      IconButton(
                        onPressed: _currentPage < _activities.length - 1
                            ? _goToNextCard
                            : null,
                        icon: const Icon(Icons.arrow_forward_ios_rounded),
                        iconSize: 36,
                        color: const Color(0xFFE65100),
                      ),
                    ],
                  ),
                ),

                // Page indicator dots
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_activities.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 16 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFE65100)
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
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

class _ActivityCardData {
  _ActivityCardData({
    required this.slug,
    required this.emoji,
    required this.title,
    required this.colors,
    required this.shadowColor,
    required this.onTap,
  });

  final String slug;
  final String emoji;
  final String title;
  final List<Color> colors;
  final Color shadowColor;
  final VoidCallback onTap;
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.data, required this.completed});

  final _ActivityCardData data;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 340,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: data.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: data.shadowColor.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.emoji,
                  style: const TextStyle(fontSize: 60),
                ),
                const SizedBox(height: 12),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          if (completed)
            Positioned(
              top: -10,
              right: -10,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 6,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Color(0xFFE53935),
                  size: 26,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
