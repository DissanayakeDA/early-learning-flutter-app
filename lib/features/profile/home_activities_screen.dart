import 'package:flutter/material.dart';

import '../../core/localization/tr.dart';
import '../stories/data/stories_data.dart';
import '../stories/data/stories_progress.dart';
import '../stories/models/story_model.dart';

/// Design tokens shared with [ParentDashboardScreen] so this reads as part of
/// the same dashboard, not a bolted-on screen.
class _T {
  static const primary = Color(0xFFE65100);
  static const primaryDark = Color(0xFFBF360C);
  static const bg = Color(0xFFF3F6F5);
  static const surface = Colors.white;
  static const ink = Color(0xFF18302A);
  static const inkSoft = Color(0xFF6B7C77);
  static const line = Color(0xFFE6ECEA);
}

/// Every story's "ගෙදර වැඩ" (home activity) suggestion, gathered in one place
/// for the parent — this used to be a page the child tapped through at the
/// end of each story; it now lives here instead, so a parent can read it
/// ahead of time and actually guide the activity with their child, rather
/// than the child skimming past it alone.
class HomeActivitiesScreen extends StatefulWidget {
  const HomeActivitiesScreen({super.key});

  @override
  State<HomeActivitiesScreen> createState() => _HomeActivitiesScreenState();
}

class _HomeActivitiesScreenState extends State<HomeActivitiesScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // Needed so each card can show whether the active child has actually
    // read that story yet (see `isStoryCompleted`).
    loadStoriesProgress().then((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: _T.surface,
        foregroundColor: _T.ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: _T.surface,
        title: Text(
          tr(context, 'ගෙදර වැඩ', ta: 'வீட்டுப் பணிகள்', en: 'Home Activities'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_T.primary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _IntroCard(),
                const SizedBox(height: 18),
                for (final story in allStories) ...[
                  _HomeActivityCard(story: story),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.home_rounded, color: _T.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tr(
                context,
                'සෑම කතාවකටම දෙමාපියන් සමඟ කරන්න පුළුවන් කුඩා ගෙදර වැඩක් තියෙනවා. කතාව අවසන් වූ පසු ඔබේ දරුවා සමඟ මේවා කරන්න.',
                ta: 'ஒவ்வொரு கதைக்கும் பெற்றோருடன் செய்யக்கூடிய ஒரு சிறிய வீட்டுப் பணி உள்ளது. கதை முடிந்த பிறகு உங்கள் குழந்தையுடன் இவற்றைச் செய்யுங்கள்.',
                en: 'Every story has a small home activity you can do together. After your child finishes a story, try it out with them.',
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _T.ink,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeActivityCard extends StatelessWidget {
  const _HomeActivityCard({required this.story});

  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    final read = isStoryCompleted(story.id);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _T.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  story.title.of(context),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: _T.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: read
                      ? const Color(0xFFDDF3EC)
                      : _T.inkSoft.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  read
                      ? tr(context, 'කියවා ඇත', ta: 'படிக்கப்பட்டது', en: 'Read')
                      : tr(context, 'තවම කියවා නැත',
                          ta: 'இன்னும் படிக்கவில்லை', en: 'Not read yet'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: read ? const Color(0xFF0A6E58) : _T.inkSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _T.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _T.primary.withValues(alpha: 0.18)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_rounded,
                    color: _T.primaryDark, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    story.parentActivity.of(context),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _T.ink,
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
