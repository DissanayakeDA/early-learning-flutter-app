import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../data/good_habits_data.dart';
import '../models/good_habit_model.dart';
import 'good_habit_player_screen.dart';

/// Cute, colorful grid of short "good habit" video lessons for ages 2-5.
class GoodHabitsLibraryScreen extends StatelessWidget {
  const GoodHabitsLibraryScreen({super.key});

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
          Container(color: Colors.white.withValues(alpha: 0.45)),
          Column(
            children: [
              const _HabitsHeader(),
              Expanded(child: _HabitsGrid()),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Header ─────────────────────────────────────────────────────────────────

class _HabitsHeader extends StatelessWidget {
  const _HabitsHeader();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: const Color(0xFF1A1A1A),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8F00),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8F00).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_emotions_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppLocalizations.of(context)!.goodHabitsTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8F00).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                AppLocalizations.of(context)!.lessonsCount(goodHabits.length),
                style: const TextStyle(
                  color: Color(0xFFE65100),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Grid ───────────────────────────────────────────────────────────────────

class _HabitsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 480;
        final crossAxisCount = isWide ? 4 : 2;
        final childAspectRatio = isWide ? 1.05 : 0.92;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: goodHabits.length,
          itemBuilder: (context, i) =>
              _HabitCard(habit: goodHabits[i], index: i),
        );
      },
    );
  }
}

// ─── Habit card ─────────────────────────────────────────────────────────────

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.index});

  final GoodHabitModel habit;
  final int index;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) =>
                GoodHabitPlayerScreen(initialIndex: index),
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.90, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                  ),
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 380),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: habit.colors,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Big friendly emoji
            Align(
              alignment: const Alignment(0, -0.35),
              child: Text(
                habit.emoji,
                style: const TextStyle(fontSize: 46),
              ),
            ),

            // Title
            Positioned(
              left: 10,
              right: 10,
              bottom: 14,
              child: Text(
                habit.title.of(context),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  shadows: [
                    Shadow(
                      color: Color(0x40000000),
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),

            // Play badge
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFFFF7043),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
