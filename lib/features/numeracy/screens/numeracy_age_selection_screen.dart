import 'package:flutter/material.dart';

import 'numeracy_level_list_screen.dart';
import 'age_45_zone_list_screen.dart';

class NumeracyAgeSelectionScreen extends StatelessWidget {
  const NumeracyAgeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FD),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildTitle(),
              const SizedBox(height: 28),
              Expanded(
                child: OrientationBuilder(
                  builder: (context, orientation) {
                    final cards = [
                      _buildAgeCard(
                        context: context,
                        title: 'අවුරුදු 3-4',
                        subtitle: 'පුංචි ඉගෙනුම් ක්‍රීඩා',
                        color: const Color(0xFF8E24AA),
                        icon: Icons.child_care_rounded,
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => const NumeracyLevelListScreen()),
                        ),
                      ),
                      _buildAgeCard(
                        context: context,
                        title: 'අවුරුදු 4-5',
                        subtitle: 'තවත් අභියෝගාත්මක ක්‍රීඩා',
                        color: const Color(0xFF6A1B9A),
                        icon: Icons.emoji_events_rounded,
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => const Age45ZoneListScreen()),
                        ),
                      ),
                    ];

                    if (orientation == Orientation.portrait) {
                      return Column(
                        children: [
                          Expanded(child: cards[0]),
                          const SizedBox(height: 20),
                          Expanded(child: cards[1]),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 20),
                        Expanded(child: cards[1]),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'වයස තෝරන්න',
      style: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w900,
        color: Colors.black,
      ),
    );
  }

  Widget _buildAgeCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
