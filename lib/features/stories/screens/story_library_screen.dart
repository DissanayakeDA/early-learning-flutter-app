import 'package:flutter/material.dart';

import '../../../core/localization/tr.dart';
import '../../good_habits/screens/good_habits_library_screen.dart';
import '../data/stories_data.dart';
import '../data/stories_progress.dart';
import '../models/story_model.dart';
import 'story_book_screen.dart';
import '../../../core/assets/app_assets.dart';

/// Bright, kid-friendly accent palette cycled across the grid so every cover
/// gets its own pop of colour instead of one repeated brand blue.
const _kCardAccents = [
  Color(0xFFEC407A), // pink
  Color(0xFFFFA726), // orange
  Color(0xFF29B6F6), // sky blue
  Color(0xFF66BB6A), // leaf green
  Color(0xFFAB47BC), // purple
  Color(0xFFFFCA28), // sunny yellow
];

class StoryLibraryScreen extends StatefulWidget {
  const StoryLibraryScreen({super.key});

  @override
  State<StoryLibraryScreen> createState() => _StoryLibraryScreenState();
}

class _StoryLibraryScreenState extends State<StoryLibraryScreen> {
  @override
  void initState() {
    super.initState();
    // Restores which stories the active child has already finished, so the
    // grid can show a "read" badge on those covers.
    loadStoriesProgress().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E9),
      body: Stack(
        children: [
          // Soft decorative blobs behind everything — a little depth and
          // colour without competing with the covers themselves.
          const Positioned(top: -40, right: -30, child: _BgBlob(160, Color(0xFFFFE0B2))),
          const Positioned(top: 170, left: -50, child: _BgBlob(140, Color(0xFFB3E5FC))),
          const Positioned(bottom: -60, right: -40, child: _BgBlob(190, Color(0xFFF8BBD0))),
          Column(
            children: [
              const _GalleryHeader(),
              Expanded(
                child: _StoryCoverGrid(
                  onReturned: () {
                    // A story may have just been finished — refresh badges.
                    loadStoriesProgress().then((_) {
                      if (mounted) setState(() {});
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BgBlob extends StatelessWidget {
  const _BgBlob(this.size, this.color);
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
        child: Row(
          children: [
            // Back button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: const Color(0xFF5C6BC0),
              ),
            ),
            const SizedBox(width: 10),

            // Title pill
            Expanded(
              child: Center(
                // Scales the whole pill down instead of overflowing when the
                // available width is tight (e.g. this screen briefly renders
                // at portrait width right after leaving a landscape-locked
                // story before the header's own layout has a chance to
                // adapt) — without this, the emoji + title + sparkle Row
                // could overflow the pill by a few pixels on narrow screens.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 11),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF7E57C2), Color(0xFF5C6BC0)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF5C6BC0).withValues(alpha: 0.40),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('📖', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Text(
                          tr(context, 'කතා පොත',
                              ta: 'கதை புத்தகம்', en: 'Story book'),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                        ),
                        const SizedBox(width: 6),
                        const Text('✨', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Story count badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFCA28),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFCA28).withValues(alpha: 0.45),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${allStories.length} ${tr(context, 'කතා', ta: 'கதைகள்', en: 'stories')}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Grid ─────────────────────────────────────────────────────────────────────

class _StoryCoverGrid extends StatelessWidget {
  const _StoryCoverGrid({required this.onReturned});

  /// Called after the child returns from a story — the one they just read
  /// may have just been completed, so the caller can refresh badges.
  final VoidCallback onReturned;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide screens (tablets/landscape) get more, shorter cards.
        // Narrow phone portraits get two taller, book-like cards per row.
        final isWide = constraints.maxWidth >= 480;
        final crossAxisCount = isWide ? 3 : 2;
        final childAspectRatio = isWide ? 1.75 : 0.72;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: allStories.length,
          itemBuilder: (context, i) => _StoryCoverCard(
            story: allStories[i],
            accent: _kCardAccents[i % _kCardAccents.length],
            completed: isStoryCompleted(allStories[i].id),
            onReturned: onReturned,
          ),
        );
      },
    );
  }
}

// ─── Story cover card ─────────────────────────────────────────────────────────
// A colour-bordered "sticker book" card: bright accent frame, a star sticker,
// a coloured theme chip and a squeezable read pill — tuned to catch a child's
// eye and make the cover obviously tappable.

class _StoryCoverCard extends StatefulWidget {
  const _StoryCoverCard({
    required this.story,
    required this.accent,
    required this.completed,
    required this.onReturned,
  });

  final StoryModel story;
  final Color accent;
  final bool completed;
  final VoidCallback onReturned;

  @override
  State<_StoryCoverCard> createState() => _StoryCoverCardState();
}

class _StoryCoverCardState extends State<_StoryCoverCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final story = widget.story;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: () => _openBook(context),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.completed
                  ? const Color(0xFFFFD700).withValues(alpha: 0.85)
                  : accent,
              width: widget.completed ? 4 : 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Cover image
                _coverImage(),

                // Dark gradient overlay for text legibility
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.4, 1.0],
                      colors: [Colors.transparent, Color(0xE5000000)],
                    ),
                  ),
                ),

                // Theme chip, top-left, tinted with the card's accent colour
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Text(
                      story.theme.of(context),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

                // Star sticker, top-right — purely decorative sparkle, unless
                // the child has already finished this story, in which case a
                // completed check takes its place (same visual language as
                // Little Explorer's completed activity tiles).
                Positioned(
                  top: 8,
                  right: 8,
                  child: widget.completed
                      ? Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withValues(alpha: 0.35),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.check,
                              color: Colors.white, size: 15),
                        )
                      : Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child:
                              Icon(Icons.star_rounded, color: accent, size: 16),
                        ),
                ),

                // Title
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 38,
                  child: Text(
                    story.title.of(context),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 6,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // "Read" pill in the bottom-right corner only, so the rest
                // of the illustration stays uncovered and visible.
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.55),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_circle_fill_rounded,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          tr(context, 'කියවමු', ta: 'படிப்போம்', en: 'Read'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _coverImage() {
    if (widget.story.coverImagePath == null) return _placeholder();
    return Image(
      image: AppAssets.image(widget.story.coverImagePath!),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [widget.accent.withValues(alpha: 0.55), widget.accent],
        ),
      ),
      child: const Center(
        child: Icon(Icons.menu_book_rounded, size: 48, color: Colors.white),
      ),
    );
  }

  Future<void> _openBook(BuildContext context) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => StoryBookScreen(story: widget.story),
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
    widget.onReturned();
  }
}
