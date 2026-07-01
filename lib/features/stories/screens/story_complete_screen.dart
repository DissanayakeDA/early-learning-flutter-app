import 'package:flutter/material.dart';

import '../widgets/big_action_button.dart';
import '../widgets/kids_gradient_background.dart';
import '../widgets/rounded_learning_card.dart';
import '../../../core/assets/app_assets.dart';

/// Celebration screen shown after the child finishes all the story
/// activities — a happy panda mascot, stars, a short summary of what
/// they did, and buttons to keep learning.
class StoryCompleteScreen extends StatelessWidget {
  const StoryCompleteScreen({super.key});

  static const _summaryItems = <_SummaryItem>[
    _SummaryItem(
      icon: Icons.headphones_rounded,
      label: 'කතාව ඇසුවා',
      color: Color(0xFF42A5F5),
    ),
    _SummaryItem(
      icon: Icons.abc_rounded,
      label: 'වචන ඉගෙනගත්තා',
      color: Color(0xFF43A047),
    ),
    _SummaryItem(
      icon: Icons.quiz_rounded,
      label: 'ප්‍රශ්න වලට පිළිතුරු දුන්නා',
      color: Color(0xFFFF8F00),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidsGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;
                return isLandscape
                    ? _buildLandscape(context)
                    : _buildPortrait(context);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortrait(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 8),
          _CelebrationTitle(fontSize: isTablet ? 38 : 28),
          const SizedBox(height: 18),
          const _CelebrationMascot(size: 140),
          const SizedBox(height: 16),
          const _StarRow(size: 44),
          const SizedBox(height: 22),
          for (final item in _summaryItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SummaryCard(item: item),
            ),
          const SizedBox(height: 10),
          BigActionButton(
            label: 'නැවත කියවමු',
            icon: Icons.replay_rounded,
            color: const Color(0xFF42A5F5),
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: 12),
          BigActionButton(
            label: 'තවත් කතාවක්',
            icon: Icons.auto_stories_rounded,
            color: const Color(0xFF43A047),
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: 12),
          BigActionButton(
            label: 'ගෙදර කාර්යය',
            icon: Icons.home_rounded,
            color: const Color(0xFFFF7043),
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLandscape(BuildContext context) {
    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(
            flex: 5,
            child: Column(
              children: [
                SizedBox(height: 8),
                _CelebrationTitle(fontSize: 26),
                SizedBox(height: 14),
                _CelebrationMascot(size: 130),
                SizedBox(height: 14),
                _StarRow(size: 40),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in _summaryItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SummaryCard(item: item),
                  ),
                const SizedBox(height: 6),
                BigActionButton(
                  label: 'නැවත කියවමු',
                  icon: Icons.replay_rounded,
                  color: const Color(0xFF42A5F5),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: BigActionButton(
                        label: 'තවත් කතාවක්',
                        icon: Icons.auto_stories_rounded,
                        color: const Color(0xFF43A047),
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BigActionButton(
                        label: 'ගෙදර කාර්යය',
                        icon: Icons.home_rounded,
                        color: const Color(0xFFFF7043),
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationTitle extends StatelessWidget {
  const _CelebrationTitle({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 28)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'ඔයා කතාව නිමා කළා!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF2E7D32),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text('🎉', style: TextStyle(fontSize: 28)),
      ],
    );
  }
}

class _CelebrationMascot extends StatelessWidget {
  const _CelebrationMascot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 60,
      height: size + 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
              top: 0, left: 0, child: Text('✨', style: TextStyle(fontSize: 28))),
          const Positioned(
              top: 6, right: 4, child: Text('🎊', style: TextStyle(fontSize: 30))),
          const Positioned(
              bottom: 6, left: 12, child: Text('⭐', style: TextStyle(fontSize: 24))),
          const Positioned(
              bottom: 0, right: 14, child: Text('🌟', style: TextStyle(fontSize: 26))),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE8F5E9),
              border: Border.all(color: const Color(0xFFFFD54F), width: 5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipOval(
              child: Image(image: AppAssets.image(
                'assets/images/animals_and_behaviors/bunny_happy_face.png'),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text('🐼', style: TextStyle(fontSize: size * 0.55)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            Icons.star_rounded,
            color: const Color(0xFFFFD54F),
            size: i == 1 ? size * 1.2 : size,
          ),
        );
      }),
    );
  }
}

class _SummaryItem {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.item});

  final _SummaryItem item;

  @override
  Widget build(BuildContext context) {
    return RoundedLearningCard(
      borderColor: item.color,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              item.label,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4E342E),
              ),
            ),
          ),
          Icon(Icons.check_circle_rounded, color: item.color, size: 26),
        ],
      ),
    );
  }
}
