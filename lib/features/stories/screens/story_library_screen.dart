import 'package:flutter/material.dart';

import '../data/stories_data.dart';
import '../models/story_model.dart';
import 'story_book_screen.dart';

class StoryLibraryScreen extends StatelessWidget {
  const StoryLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: allStories.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D8B6F),
          foregroundColor: Colors.white,
          title: Text(
            'කතා පොත',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
          ),
          bottom: TabBar(
            isScrollable: allStories.length > 3,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              for (final story in allStories)
                Tab(text: story.title),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final story in allStories)
              _StoryTabPage(story: story),
          ],
        ),
      ),
    );
  }
}

class _StoryTabPage extends StatelessWidget {
  const _StoryTabPage({required this.story});

  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _StoryCoverCard(story: story),
          const SizedBox(height: 20),
          _StoryInfoCard(story: story),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0D8B6F),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _openBook(context),
              icon: const Icon(Icons.menu_book_rounded, size: 28),
              label: Text(
                'කතාව කියවමු',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBook(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryBookScreen(story: story),
        fullscreenDialog: true,
      ),
    );
  }
}

class _StoryCoverCard extends StatelessWidget {
  const _StoryCoverCard({required this.story});

  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Card(
        elevation: 4,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _storyImage(story.coverImagePath),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xDD000000), Colors.transparent],
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D8B6F),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        story.theme,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      story.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${story.scriptPages.length} පිටු',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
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

class _StoryInfoCard extends StatelessWidget {
  const _StoryInfoCard({required this.story});

  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.abc_rounded,
              label: 'නව වචන',
              value: '${story.vocabulary.length} words',
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.quiz_rounded,
              label: 'ප්‍රශ්න',
              value: '${story.questions.length} questions',
            ),
            const Divider(height: 20),
            _InfoRow(
              icon: Icons.record_voice_over_rounded,
              label: 'කතා කරමු',
              value: story.speakAfterMe,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0D8B6F), size: 22),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

Widget _storyImage(String? path) {
  if (path == null) return _placeholderCover();
  return Image.asset(
    path,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => _placeholderCover(),
  );
}

Widget _placeholderCover() {
  return Container(
    color: const Color(0xFFE0F2EE),
    child: const Center(
      child: Icon(Icons.menu_book_rounded, size: 80, color: Color(0xFF0D8B6F)),
    ),
  );
}
