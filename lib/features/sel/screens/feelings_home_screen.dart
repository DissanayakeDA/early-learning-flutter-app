import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/data/services/auth_service.dart';
import '../data/services/sel_service.dart';
import '../../numeracy/widgets/math_header_bar.dart';
import '../models/sel_summary.dart';
import '../widgets/sel_points_card.dart';
import 'calm_down_video_scene.dart';
import 'help_friend_video_scene.dart';
import 'kind_words_home_scene.dart';
import 'share_toy_story_scene.dart';
import 'sorry_video_scene.dart';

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

  late final List<_ActivityCardData> _activities = [
    _ActivityCardData(
      emoji: '🧸',
      title: 'සෙල්ලම් බඩුව බෙදාගමු',
      colors: const [Color(0xFFFFD54F), Color(0xFFFFB300)],
      shadowColor: Colors.orange,
      onTap: () => _openActivity(const ShareToyStoryScene()),
    ),
    _ActivityCardData(
      emoji: '🤝',
      title: 'උදව් කිරීම',
      colors: const [Color(0xFF81D4FA), Color(0xFF0288D1)],
      shadowColor: Colors.blue,
      onTap: () => _openActivity(const HelpFriendVideoScene()),
    ),
    _ActivityCardData(
      emoji: '🧘',
      title: 'සන්සුන් වෙමු',
      colors: const [Color(0xFFA5D6A7), Color(0xFF43A047)],
      shadowColor: Colors.green,
      onTap: () => _openActivity(const CalmDownVideoScene()),
    ),
    _ActivityCardData(
      emoji: '🙏',
      title: 'සමාව ඉල්ලමු',
      colors: const [Color(0xFFCE93D8), Color(0xFF8E24AA)],
      shadowColor: Colors.purple,
      onTap: () => _openActivity(const SorryVideoScene()),
    ),
    _ActivityCardData(
      emoji: '💬',
      title: 'කරුණාවන්ත වචන',
      colors: const [Color(0xFFFFF59D), Color(0xFFFBC02D)],
      shadowColor: Colors.amber,
      onTap: () => _openActivity(const KindWordsHomeScene()),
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
      final summary = await _selService.fetchSummary(childId);
      if (mounted) setState(() => _summary = summary);
    } catch (_) {
      // Ignore — header simply shows defaults if the request fails.
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openActivity(Widget scene) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => scene),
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
                Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: 260,
                          child: MathHeaderBar(
                            title: 'මගේ හිත',
                            accentColor: const Color(0xFFFF7043),
                            onBack: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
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
                              child: _ActivityCard(data: activity),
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
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.data});

  final _ActivityCardData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(24),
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
          children: [
            Text(
              data.emoji,
              style: const TextStyle(fontSize: 70),
            ),
            const SizedBox(height: 20),
            Text(
              data.title,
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
