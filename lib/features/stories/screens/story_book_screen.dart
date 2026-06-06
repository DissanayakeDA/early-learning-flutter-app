import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _audioTimer?.cancel();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  List<_BookPage> _buildPages() {
    final pages = <_BookPage>[];
    pages.add(const _BookPage(type: _PageType.cover));
    for (int i = 0; i < widget.story.scriptPages.length; i++) {
      pages.add(_BookPage(type: _PageType.story, index: i));
    }
    pages.add(const _BookPage(type: _PageType.vocabulary));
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
      if (mounted) setState(() { _audioPlaying = false; _audioFinished = true; });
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

  bool get _canGoNext {
    final page = _pages[_currentPage];
    if (page.type == _PageType.story) return _audioFinished;
    return _currentPage < _pages.length - 1;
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
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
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

            // ── Bottom bar ────────────────────────────────────────────────
            _BookNavBar(
              currentPage: _currentPage,
              totalPages: _pages.length,
              canGoBack: _currentPage > 0,
              canGoNext: _canGoNext,
              isLastPage: isLast,
              isStoryPage: isStory,
              audioPlaying: _audioPlaying,
              audioFinished: _audioFinished,
              onPrevious: () => _goToPage(_currentPage - 1, forward: false),
              onNext: () => _goToPage(_currentPage + 1),
              onPlay: _startAudio,
              onClose: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookSpread(BuildContext context, _BookPage page) {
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
        return _VocabPage(words: widget.story.vocabulary);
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

enum _PageType { cover, story, vocabulary, question, speakAfterMe, parentActivity }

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

// ─── Bottom nav bar ───────────────────────────────────────────────────────────

class _BookNavBar extends StatelessWidget {
  const _BookNavBar({
    required this.currentPage,
    required this.totalPages,
    required this.canGoBack,
    required this.canGoNext,
    required this.isLastPage,
    required this.isStoryPage,
    required this.audioPlaying,
    required this.audioFinished,
    required this.onPrevious,
    required this.onNext,
    required this.onPlay,
    required this.onClose,
  });

  final int currentPage;
  final int totalPages;
  final bool canGoBack;
  final bool canGoNext;
  final bool isLastPage;
  final bool isStoryPage;
  final bool audioPlaying;
  final bool audioFinished;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlay;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Back button
          _NavButton(
            icon: Icons.arrow_back_ios_new_rounded,
            label: 'පෙර',
            onPressed: canGoBack ? onPrevious : null,
            color: Colors.white,
          ),
          const SizedBox(width: 16),

          // Progress dots
          Expanded(
            child: _PageDots(current: currentPage, total: totalPages),
          ),
          const SizedBox(width: 16),

          // Story page: show play button + next (disabled if audio not done)
          if (isStoryPage) ...[
            _NavButton(
              icon: audioPlaying
                  ? Icons.pause_rounded
                  : Icons.volume_up_rounded,
              label: audioPlaying ? 'නතර' : 'ඇසෙමු',
              onPressed: onPlay,
              color: const Color(0xFFFFD54F),
            ),
            const SizedBox(width: 12),
            _NavButton(
              icon: Icons.arrow_forward_ios_rounded,
              label: audioFinished ? 'ඊළඟ' : 'ඇහෙන්නන්',
              onPressed: canGoNext ? onNext : null,
              color: audioFinished
                  ? const Color(0xFF81C784)
                  : Colors.white38,
            ),
          ] else if (isLastPage) ...[
            _NavButton(
              icon: Icons.check_circle_rounded,
              label: 'නිමාවිය',
              onPressed: onClose,
              color: const Color(0xFF81C784),
            ),
          ] else ...[
            _NavButton(
              icon: Icons.arrow_forward_ios_rounded,
              label: 'ඊළඟ',
              onPressed: canGoNext ? onNext : null,
              color: Colors.white,
            ),
          ],
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: enabled ? color : Colors.white24, size: 28),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: enabled ? color : Colors.white24,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(total, (i) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current
                  ? const Color(0xFFFFD54F)
                  : Colors.white38,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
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
      color: const Color(0xFFFFF8E1),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (story.coverImagePath != null)
            Image.asset(
              story.coverImagePath!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _coverPlaceholder(),
            )
          else
            _coverPlaceholder(),
        ],
      ),
    );
  }

  Widget _coverPlaceholder() {
    return Container(
      color: const Color(0xFFE0F2EE),
      child: const Center(
        child: Icon(Icons.menu_book_rounded, size: 100, color: Color(0xFF0D8B6F)),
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
      color: const Color(0xFFFFF8E1),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0D8B6F),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              story.theme,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            story.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1A1A1A),
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          const _CoverStat(icon: Icons.auto_stories_rounded,
              text: 'Early Learning App'),
        ],
      ),
    );
  }
}

class _CoverStat extends StatelessWidget {
  const _CoverStat({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0D8B6F)),
        const SizedBox(width: 8),
        Text(text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey)),
      ],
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      height: 2.0,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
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
    return Container(
      color: color.withValues(alpha: 0.08),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: color),
            ),
            const SizedBox(height: 20),
            Text(
              label,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabPage extends StatelessWidget {
  const _VocabPage({required this.words});
  final List<StoryVocabWord> words;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3F0FF),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'නව වචන',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1565C0),
                ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              itemCount: words.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, i) {
                final w = words[i];
                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        if (w.imagePath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              w.imagePath!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_rounded,
                                size: 36,
                                color: Color(0xFF1565C0),
                              ),
                            ),
                          )
                        else
                          const Icon(Icons.image_rounded,
                              size: 36, color: Color(0xFF1565C0)),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              w.word,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            if (w.meaning != null)
                              Text(w.meaning!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: Colors.grey[600])),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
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
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600),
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
      color: const Color(0xFFF3E5F5),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'මා පසුපස කියමු',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF6A1B9A),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF6A1B9A).withValues(alpha: 0.3), width: 2),
            ),
            child: Text(
              widget.sentence,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF1A1A1A),
                    height: 1.4,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A1B9A),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => setState(() => _playing = !_playing),
                icon: Icon(_playing
                    ? Icons.pause_rounded
                    : Icons.volume_up_rounded),
                label: Text(_playing ? 'නතර' : 'ඇසෙමු'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _recorded ? const Color(0xFF43A047) : Colors.grey,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => setState(() => _recorded = !_recorded),
                icon: Icon(_recorded
                    ? Icons.check_rounded
                    : Icons.mic_rounded),
                label: Text(_recorded ? 'හොඳයි!' : 'කියන්න'),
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
      color: const Color(0xFFFBE9E7),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ගෙදර කාර්යය',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFBF360C),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'දෙමාපියන් සමඟ',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFE65100).withValues(alpha: 0.3),
                      width: 2),
                ),
                child: Text(
                  activity,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.8,
                        color: const Color(0xFF1A1A1A),
                      ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.star_rounded,
                  color: Color(0xFFFF8F00), size: 20),
              const SizedBox(width: 8),
              Text(
                'ඉතා හොඳ! ඔබ කතාව නිමා කළා.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
