import 'dart:async';

import 'package:flutter/material.dart';
import '../models/story_model.dart';

class StoryBookScreen extends StatefulWidget {
  const StoryBookScreen({super.key, required this.story});

  final StoryModel story;

  @override
  State<StoryBookScreen> createState() => _StoryBookScreenState();
}

class _StoryBookScreenState extends State<StoryBookScreen> {
  int _currentPage = 0;
  bool _goingForward = true;
  bool _audioPlaying = false;
  bool _audioFinished = false;
  Timer? _audioTimer;

  late final List<_BookPage> _pages = _buildPages();

  @override
  void dispose() {
    _audioTimer?.cancel();
    super.dispose();
  }

  List<_BookPage> _buildPages() {
    final pages = <_BookPage>[];
    pages.add(const _BookPage(type: _PageType.cover));
    for (int i = 0; i < widget.story.scriptPages.length; i++) {
      pages.add(_BookPage(type: _PageType.story, index: i));
    }
    pages.add(const _BookPage(type: _PageType.vocabulary));
    for (int i = 0; i < widget.story.vocabulary.length; i++) {
      pages.add(_BookPage(type: _PageType.vocabWord, index: i));
    }
    for (int i = 0; i < widget.story.questions.length; i++) {
      pages.add(_BookPage(type: _PageType.question, index: i));
    }
    pages.add(const _BookPage(type: _PageType.speakAfterMe));
    pages.add(const _BookPage(type: _PageType.parentActivity));
    return pages;
  }

  void _startAudio() {
    if (_audioPlaying) {
      _audioTimer?.cancel();
      setState(() => _audioPlaying = false);
      return;
    }
    final page = _pages[_currentPage];
    final text = page.type == _PageType.story
        ? widget.story.scriptPages[page.index].text
        : '';
    final duration = Duration(seconds: (text.length / 10).ceil().clamp(3, 15));
    setState(() {
      _audioPlaying = true;
      _audioFinished = false;
    });
    _audioTimer = Timer(duration, () {
      if (mounted)
        setState(() {
          _audioPlaying = false;
          _audioFinished = true;
        });
    });
  }

  void _goToPage(int index, {bool forward = true}) {
    if (index < 0 || index >= _pages.length) return;
    _audioTimer?.cancel();
    setState(() {
      _goingForward = forward;
      _currentPage = index;
      _audioPlaying = false;
      _audioFinished = false;
    });
    // Auto-play audio when landing on a story page
    if (_pages[index].type == _PageType.story) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _currentPage == index) _startAudio();
      });
    }
  }

  void _handleTapRight() {
    final page = _pages[_currentPage];
    if (page.type == _PageType.story && !_audioFinished) {
      // Start audio so the child can listen before advancing
      if (!_audioPlaying) _startAudio();
      return;
    }
    if (_currentPage < _pages.length - 1) _goToPage(_currentPage + 1);
  }

  void _handleTapLeft() {
    if (_currentPage > 0) _goToPage(_currentPage - 1, forward: false);
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    final isStory = page.type == _PageType.story;
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      body: SafeArea(
        child: Column(
          children: [
            _BookTopBar(
              title: widget.story.title,
              currentPage: _currentPage,
              totalPages: _pages.length,
              onClose: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Stack(
                  children: [
                    // ── Animated page spread ──────────────────────────────
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 380),
                      transitionBuilder: (child, animation) {
                        final isIncoming =
                            (child.key as ValueKey<int>).value == _currentPage;
                        final Offset begin;
                        if (_goingForward) {
                          begin = isIncoming
                              ? const Offset(1.0, 0)
                              : const Offset(-1.0, 0);
                        } else {
                          begin = isIncoming
                              ? const Offset(-1.0, 0)
                              : const Offset(1.0, 0);
                        }
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: begin,
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: FadeTransition(
                            opacity: Tween<double>(begin: 0.6, end: 1.0)
                                .animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_currentPage),
                        child: _buildBookSpread(context, page),
                      ),
                    ),

                    // ── Left tap zone ─────────────────────────────────────
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 64,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _handleTapLeft,
                        child: AnimatedOpacity(
                          opacity: _currentPage > 0 ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Center(
                            child: Container(
                              width: 32,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.black38,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                color: Colors.white70,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ── Right tap zone ────────────────────────────────────
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: 64,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _handleTapRight,
                        child: AnimatedOpacity(
                          opacity: isLast ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Center(
                            child: Container(
                              width: 32,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.black38,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isStory && !_audioFinished
                                    ? Icons.volume_up_rounded
                                    : Icons.chevron_right_rounded,
                                color: isStory && !_audioFinished
                                    ? const Color(0xFFFFD54F)
                                    : Colors.white70,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildBookSpread(BuildContext context, _BookPage page) {
    // Story pages use full-width image with subtitle overlay
    if (page.type == _PageType.story) {
      return _buildStorySpread(page);
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Expanded(child: _buildLeftPage(context, page)),
            Container(
              width: 6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF8B6914),
                    Color(0xFFD4A843),
                    Color(0xFF8B6914),
                  ],
                ),
              ),
            ),
            Expanded(child: _buildRightPage(context, page)),
          ],
        ),
      ),
    );
  }

  // Story pages: full-width illustration with subtitle bar at the bottom
  Widget _buildStorySpread(_BookPage page) {
    final sp = widget.story.scriptPages[page.index];
    final totalStoryPages = widget.story.scriptPages.length;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Full-width story illustration ──────────────────────
            sp.imagePath != null
                ? Image.asset(
                    sp.imagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _storyPlaceholder(),
                  )
                : _storyPlaceholder(),

            // ── Bottom gradient fade behind subtitle ───────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.82),
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle text
                    Text(
                      sp.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.65,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 6,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Controls row
                    Row(
                      children: [
                        // Audio button
                        GestureDetector(
                          onTap: _startAudio,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _audioPlaying
                                  ? const Color(0xFFFF8F00)
                                  : const Color(0xFF0D8B6F),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _audioPlaying
                                      ? Icons.pause_rounded
                                      : Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _audioPlaying ? 'නතර කරන්න' : 'සවන් දෙමු',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Listened confirmation
                        if (_audioFinished)
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  color: Color(0xFF81C784), size: 20),
                              SizedBox(width: 5),
                              Text(
                                'ඉදිරියට යන්න!',
                                style: TextStyle(
                                  color: Color(0xFF81C784),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(width: 12),

                        // Page counter
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'පිටුව ${page.index + 1} / $totalStoryPages',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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

  Widget _storyPlaceholder() {
    return Container(
      color: const Color(0xFFE8F5E9),
      child: const Center(
        child: Icon(Icons.image_rounded, size: 80, color: Color(0xFF81C784)),
      ),
    );
  }

  Widget _buildLeftPage(BuildContext context, _BookPage page) {
    switch (page.type) {
      case _PageType.cover:
        return _CoverLeftPage(story: widget.story);
      case _PageType.story:
        final sp = widget.story.scriptPages[page.index];
        return _ImagePage(imagePath: sp.imagePath, pageNumber: page.index + 1);
      case _PageType.vocabulary:
        return const _SectionIconPage(
          icon: Icons.abc_rounded,
          label: 'නව වචන',
          subtitle: 'අලුත් වචන ඉගෙනගනිමු',
          color: Color(0xFF1565C0),
        );
      case _PageType.vocabWord:
        final w = widget.story.vocabulary[page.index];
        return _VocabWordImagePage(
          word: w,
          index: page.index,
          total: widget.story.vocabulary.length,
        );
      case _PageType.question:
        final q = widget.story.questions[page.index];
        return _ImagePage(
          imagePath: q.imagePath,
          pageNumber: null,
          label: 'ප්‍රශ්නය ${page.index + 1}',
        );
      case _PageType.speakAfterMe:
        return const _SectionIconPage(
          icon: Icons.record_voice_over_rounded,
          label: 'මා පසුපස කියමු',
          subtitle: 'ශබ්දය අහලා නැවත කියන්න',
          color: Color(0xFF6A1B9A),
        );
      case _PageType.parentActivity:
        return const _SectionIconPage(
          icon: Icons.home_rounded,
          label: 'ගෙදර කාර්යය',
          subtitle: 'දෙමාපියන් සමඟ කරමු',
          color: Color(0xFFE65100),
        );
    }
  }

  Widget _buildRightPage(BuildContext context, _BookPage page) {
    switch (page.type) {
      case _PageType.cover:
        return _CoverRightPage(story: widget.story);
      case _PageType.story:
        final sp = widget.story.scriptPages[page.index];
        return _StoryTextPage(
          text: sp.text,
          pageNumber: page.index + 1,
          totalPages: widget.story.scriptPages.length,
          audioPlaying: _audioPlaying,
          audioFinished: _audioFinished,
          onPlay: _startAudio,
        );
      case _PageType.vocabulary:
        return _VocabIntroPage(count: widget.story.vocabulary.length);
      case _PageType.vocabWord:
        return _VocabWordTextPage(word: widget.story.vocabulary[page.index]);
      case _PageType.question:
        return _QuestionPage(
          question: widget.story.questions[page.index],
          questionNumber: page.index + 1,
          total: widget.story.questions.length,
        );
      case _PageType.speakAfterMe:
        return _SpeakAfterMePage(sentence: widget.story.speakAfterMe);
      case _PageType.parentActivity:
        return _ParentActivityPage(activity: widget.story.parentActivity);
    }
  }
}

// ─── Page type model ──────────────────────────────────────────────────────────

enum _PageType {
  cover,
  story,
  vocabulary,
  vocabWord,
  question,
  speakAfterMe,
  parentActivity
}

class _BookPage {
  const _BookPage({required this.type, this.index = 0});
  final _PageType type;
  final int index;
}

// ─── Top bar ──────────────────────────────────────────────────────────────────

class _BookTopBar extends StatelessWidget {
  const _BookTopBar({
    required this.title,
    required this.currentPage,
    required this.totalPages,
    required this.onClose,
  });

  final String title;
  final int currentPage;
  final int totalPages;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            tooltip: 'වසන්න',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${currentPage + 1} / $totalPages',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Page widgets ─────────────────────────────────────────────────────────────

class _CoverLeftPage extends StatelessWidget {
  const _CoverLeftPage({required this.story});
  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9C4), Color(0xFFE8F5E9)],
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: story.coverImagePath != null
            ? Image.asset(
                story.coverImagePath!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _coverPlaceholder(),
              )
            : _coverPlaceholder(),
      ),
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB2DFDB), Color(0xFF80CBC4)],
        ),
      ),
      child: const Center(
        child:
            Icon(Icons.menu_book_rounded, size: 100, color: Color(0xFF00695C)),
      ),
    );
  }
}

class _CoverRightPage extends StatelessWidget {
  const _CoverRightPage({required this.story});
  final StoryModel story;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFDE7), Color(0xFFF0FFF4)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative background circles
          const Positioned(
              top: -24,
              right: -24,
              child: _BgCircle(80, Color(0xFFFFEB3B), 0.28)),
          const Positioned(
              bottom: -18,
              left: -18,
              child: _BgCircle(64, Color(0xFF0D8B6F), 0.16)),
          const Positioned(
              top: 44,
              left: -14,
              child: _BgCircle(38, Color(0xFFFF7043), 0.20)),
          const Positioned(
              bottom: 44,
              right: 24,
              child: _BgCircle(22, Color(0xFF1565C0), 0.18)),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Theme chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D8B6F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_library_rounded,
                          size: 12, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        story.theme,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Title
                Text(
                  story.title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A1A1A),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 16),

                // Stats row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _CoverStatBadge(
                      value: '${story.scriptPages.length}',
                      label: 'පිටු',
                      icon: Icons.auto_stories_rounded,
                      color: const Color(0xFF0D8B6F),
                    ),
                    _CoverStatBadge(
                      value: '${story.vocabulary.length}',
                      label: 'වචන',
                      icon: Icons.abc_rounded,
                      color: const Color(0xFF1565C0),
                    ),
                    _CoverStatBadge(
                      value: '${story.questions.length}',
                      label: 'ප්‍රශ්න',
                      icon: Icons.quiz_rounded,
                      color: const Color(0xFFE65100),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Branding
                Row(
                  children: [
                    Icon(Icons.auto_stories_rounded,
                        size: 13, color: Colors.grey[400]),
                    const SizedBox(width: 5),
                    Text(
                      'Early Learning App',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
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

// ─── Shared decorative helpers ────────────────────────────────────────────────

class _BgCircle extends StatelessWidget {
  const _BgCircle(this.size, this.color, this.opacity);
  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _CoverStatBadge extends StatelessWidget {
  const _CoverStatBadge({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterBubble extends StatelessWidget {
  const _LetterBubble(this.letter, this.color);
  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _ImagePage extends StatelessWidget {
  const _ImagePage({this.imagePath, this.pageNumber, this.label});
  final String? imagePath;
  final int? pageNumber;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F0E8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imagePath != null)
            Image.asset(
              imagePath!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          else
            _placeholder(),
          if (pageNumber != null || label != null)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label ?? 'පිටුව $pageNumber',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE8F5E9),
      child: const Center(
        child: Icon(Icons.image_rounded, size: 64, color: Color(0xFF81C784)),
      ),
    );
  }
}

class _StoryTextPage extends StatelessWidget {
  const _StoryTextPage({
    required this.text,
    required this.pageNumber,
    required this.totalPages,
    required this.audioPlaying,
    required this.audioFinished,
    required this.onPlay,
  });

  final String text;
  final int pageNumber;
  final int totalPages;
  final bool audioPlaying;
  final bool audioFinished;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFFDE7),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'පිටුව $pageNumber / $totalPages',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 20,
                  height: 1.9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              GestureDetector(
                onTap: onPlay,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: audioPlaying
                        ? const Color(0xFFFF8F00)
                        : const Color(0xFF0D8B6F),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        audioPlaying
                            ? Icons.pause_rounded
                            : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        audioPlaying ? 'නතර කරන්න' : 'සවන් දෙමු',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (audioFinished)
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: Color(0xFF43A047), size: 20),
                    const SizedBox(width: 4),
                    Text(
                      'ඉදිරියට යන්නත් දැන් පුළුවන්!',
                      style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                )
              else if (!audioPlaying)
                Text(
                  'ඇසීම් කිරීමෙන් ඉදිරියට යන්න',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionIconPage extends StatelessWidget {
  const _SectionIconPage({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mid = Color.lerp(color, Colors.black, 0.20)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.25)!, mid],
        ),
      ),
      child: Stack(
        children: [
          // Background decoration circles
          const Positioned(
              top: -32, right: -32, child: _BgCircle(130, Colors.white, 0.10)),
          const Positioned(
              bottom: -22,
              left: -22,
              child: _BgCircle(100, Colors.white, 0.08)),
          const Positioned(
              top: 22, left: 16, child: _BgCircle(32, Colors.white, 0.13)),
          const Positioned(
              bottom: 28, right: 28, child: _BgCircle(20, Colors.white, 0.16)),

          // Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon in white circle
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.50),
                        width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 46, color: Colors.white),
                ),
                const SizedBox(height: 18),

                // Label
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    shadows: [
                      Shadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Subtitle pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.40),
                        width: 1.5),
                  ),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.95),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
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

class _VocabIntroPage extends StatelessWidget {
  const _VocabIntroPage({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFE8EAF6), Color(0xFFEDE7F6)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative letter bubbles
          const Positioned(
              top: 12, right: 14, child: _LetterBubble('A', Color(0xFF1565C0))),
          const Positioned(
              top: 52, right: 60, child: _LetterBubble('ක', Color(0xFF0D8B6F))),
          const Positioned(
              bottom: 16,
              right: 18,
              child: _LetterBubble('B', Color(0xFFE65100))),
          const Positioned(
              bottom: 52,
              left: 14,
              child: _LetterBubble('ම', Color(0xFF6A1B9A))),
          const Positioned(
              top: 16, left: 48, child: _LetterBubble('C', Color(0xFF00838F))),

          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Count badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1565C0).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    'වචන $count ක්',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'ඉගෙනගනිමු!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1565C0),
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.70),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFF1565C0).withValues(alpha: 0.22)),
                  ),
                  child: const Text(
                    'පින්තූරය බලා\nවචනය කියන්න',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF283593),
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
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

class _VocabWordImagePage extends StatelessWidget {
  const _VocabWordImagePage({
    required this.word,
    required this.index,
    required this.total,
  });
  final StoryVocabWord word;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FF),
      child: Stack(
        children: [
          // Full illustration — BoxFit.contain so nothing is cropped
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 44, 16, 72),
              child: word.imagePath != null
                  ? Image.asset(
                      word.imagePath!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),

          // Word number badge — small, top-left, unobtrusive
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${index + 1} / $total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          // Sinhala word banner at the bottom of the image page
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                word.word,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFBBDEFB),
      ),
      child: const Center(
        child: Icon(Icons.image_rounded, size: 72, color: Color(0xFF1565C0)),
      ),
    );
  }
}

class _VocabWordTextPage extends StatelessWidget {
  const _VocabWordTextPage({required this.word});
  final StoryVocabWord word;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
              top: -28, right: -28, child: _BgCircle(110, Colors.white, 0.08)),
          const Positioned(
              bottom: -32,
              left: -32,
              child: _BgCircle(130, Colors.white, 0.06)),
          const Positioned(
              top: 30, left: 12, child: _BgCircle(28, Colors.white, 0.12)),
          const Positioned(
              bottom: 36, right: 18, child: _BgCircle(20, Colors.white, 0.10)),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // "say it" prompt
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.30)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.volume_up_rounded,
                            size: 14, color: Colors.white70),
                        SizedBox(width: 6),
                        Text(
                          'නිවැරදිව කියවන්න',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Huge Sinhala word
                  Text(
                    word.word,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      shadows: [
                        Shadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 3)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),

                  if (word.meaning != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5),
                      ),
                      child: Text(
                        word.meaning!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  // Star row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (_) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.star_rounded,
                            color: Color(0xFFFFD54F), size: 24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionPage extends StatefulWidget {
  const _QuestionPage({
    required this.question,
    required this.questionNumber,
    required this.total,
  });

  final StoryPictureQuestion question;
  final int questionNumber;
  final int total;

  @override
  State<_QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<_QuestionPage> {
  bool _answered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF3E0),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ප්‍රශ්නය ${widget.questionNumber} / ${widget.total}',
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Text(
                widget.question.question,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.6,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_answered)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE65100),
                ),
                onPressed: () => setState(() => _answered = true),
                icon: const Icon(Icons.lightbulb_rounded),
                label: const Text('පිළිතුර'),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF43A047)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'චිත්‍රය දෙස බලලා ඔයාගේ පිළිතුර කියන්න!',
                      style: TextStyle(
                          color: Colors.grey[700], fontWeight: FontWeight.w600),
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

class _SpeakAfterMePage extends StatefulWidget {
  const _SpeakAfterMePage({required this.sentence});
  final String sentence;

  @override
  State<_SpeakAfterMePage> createState() => _SpeakAfterMePageState();
}

class _SpeakAfterMePageState extends State<_SpeakAfterMePage> {
  bool _playing = false;
  bool _recorded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E5F5), Color(0xFFEDE7F6)],
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Compact header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF6A1B9A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.record_voice_over_rounded,
                    size: 18, color: Colors.white),
              ),
              const SizedBox(width: 8),
              const Text(
                'මා පසුපස කියමු',
                style: TextStyle(
                  color: Color(0xFF6A1B9A),
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Sentence box — fills all remaining space
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF6A1B9A).withValues(alpha: 0.30),
                    width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6A1B9A).withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.sentence,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A1A1A),
                    fontSize: 20,
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Buttons row — full width, compact height
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => setState(() => _playing = !_playing),
                  icon: Icon(
                      _playing ? Icons.pause_rounded : Icons.volume_up_rounded,
                      size: 18),
                  label: Text(_playing ? 'නතර' : 'ඇසෙමු',
                      style: const TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _recorded ? const Color(0xFF43A047) : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => setState(() => _recorded = !_recorded),
                  icon: Icon(
                      _recorded ? Icons.check_rounded : Icons.mic_rounded,
                      size: 18),
                  label: Text(_recorded ? 'හොඳයි!' : 'කියන්න',
                      style: const TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParentActivityPage extends StatelessWidget {
  const _ParentActivityPage({required this.activity});
  final String activity;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF8F0), Color(0xFFFFF3E0)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
              top: -20,
              right: -20,
              child: _BgCircle(90, Color(0xFFE65100), 0.07)),
          const Positioned(
              bottom: -24,
              left: -24,
              child: _BgCircle(110, Color(0xFFFF8F00), 0.07)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE65100),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.home_rounded,
                          size: 22, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ගෙදර කාර්යය',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFBF360C),
                          ),
                        ),
                        Text(
                          'දෙමාපියන් සමඟ කරන ක්‍රියාකාරකම',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Activity text box ──────────────────────────────
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color:
                              const Color(0xFFE65100).withValues(alpha: 0.25),
                          width: 2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFFE65100).withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        activity,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 2.1,
                          color: Color(0xFF2D2D2D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ── Completion badge ───────────────────────────────
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8F00).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: const Color(0xFFFF8F00).withValues(alpha: 0.30)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded,
                          color: Color(0xFFFF8F00), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'ඉතා හොඳ! ඔබ කතාව නිමා කළා.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ],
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
