import 'package:flutter/material.dart';

import '../widgets/big_action_button.dart';
import '../widgets/kids_gradient_background.dart';
import '../widgets/kids_header.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/progress_badge.dart';
import '../widgets/rounded_learning_card.dart';

/// Shows a short home activity for parents to do with their child after
/// finishing a story, along with a few gentle tips.
class ParentGuideScreen extends StatefulWidget {
  const ParentGuideScreen({super.key});

  @override
  State<ParentGuideScreen> createState() => _ParentGuideScreenState();
}

class _ParentGuideScreenState extends State<ParentGuideScreen> {
  static const _activity =
      'කෑමට පෙර අත් සෝදන පියවර දරුවාගෙන් කියවන්න. පසුව දරුවා සමඟ එකට අත් සෝදන්න.';

  static const _tips = <String>[
    'දරුවාට මෘදු හඬින් කතා කරන්න.',
    'වැරදුණත් ආදරයෙන් නැවත උත්සාහ කරන්න.',
    'දරුවාගේ පිළිතුර ප්‍රශංසා කරන්න.',
  ];

  bool _completed = false;

  void _toggleCompleted() => setState(() => _completed = !_completed);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidsGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                KidsHeader(
                  title: 'දෙමාපිය මාර්ගෝපදේශය',
                  accentColor: const Color(0xFFE65100),
                  trailing: ProgressBadge(
                    label: _completed ? 'සම්පූර්ණයි' : 'කරමු',
                    icon: _completed
                        ? Icons.check_circle_rounded
                        : Icons.flag_rounded,
                    color: _completed
                        ? const Color(0xFF43A047)
                        : const Color(0xFFE65100),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortrait(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ParentChildIllustration(height: 170),
          const SizedBox(height: 18),
          const _SectionTitle(),
          const SizedBox(height: 10),
          const _ActivityCard(text: _activity),
          const SizedBox(height: 14),
          const _TipsCard(tips: _tips),
          const SizedBox(height: 18),
          const MascotBubble(
            imagePath: 'assets/images/animals_and_behaviors/bunny_happy_face.png',
            message: 'ඔයාට පුළුවන්! දරුවා සමඟ එකට කරන්න.',
          ),
          const SizedBox(height: 16),
          BigActionButton(
            label: _completed ? 'හරි! කළා' : 'කළා',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF43A047),
            onTap: _toggleCompleted,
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
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ParentChildIllustration(height: 200),
                SizedBox(height: 14),
                MascotBubble(
                  imagePath: 'assets/images/animals_and_behaviors/bunny_happy_face.png',
                  message: 'ඔයාට පුළුවන්! දරුවා සමඟ එකට කරන්න.',
                  size: 48,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle(),
                const SizedBox(height: 10),
                const _ActivityCard(text: _activity),
                const SizedBox(height: 14),
                const _TipsCard(tips: _tips),
                const SizedBox(height: 16),
                BigActionButton(
                  label: _completed ? 'හරි! කළා' : 'කළා',
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF43A047),
                  onTap: _toggleCompleted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFE65100),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.home_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        const Text(
          'ගෙදරදී කරමු',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFFBF360C),
          ),
        ),
      ],
    );
  }
}

class _ParentChildIllustration extends StatelessWidget {
  const _ParentChildIllustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return RoundedLearningCard(
      borderColor: const Color(0xFFFFB74D),
      color: const Color(0xFFFFF3E0),
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            Positioned(
              top: -16,
              left: -16,
              child: _bgCircle(70, const Color(0xFFFFE0B2)),
            ),
            Positioned(
              bottom: -20,
              right: -10,
              child: _bgCircle(90, const Color(0xFFFFCCBC)),
            ),
            const Positioned(
              top: 14,
              right: 18,
              child: Text('🧼', style: TextStyle(fontSize: 30)),
            ),
            const Positioned(
              bottom: 16,
              left: 22,
              child: Text('💛', style: TextStyle(fontSize: 26)),
            ),
            const Center(
              child: Text('👩‍👧', style: TextStyle(fontSize: 64)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bgCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return RoundedLearningCard(
      borderColor: const Color(0xFF81D4FA),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_rounded, color: Color(0xFF0288D1), size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF37474F),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.tips});

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return RoundedLearningCard(
      borderColor: const Color(0xFFAED581),
      color: const Color(0xFFF1F8E9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_rounded,
                  color: Color(0xFFFFB300), size: 24),
              SizedBox(width: 8),
              Text(
                'උපදෙස්',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF558B2F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.favorite_rounded,
                        color: Color(0xFFEC407A), size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF33691E),
                        height: 1.5,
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
